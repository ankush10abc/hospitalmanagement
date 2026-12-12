import '../domain/plan_data.dart';
import '../domain/plan_engine.dart';
import '../domain/plan_state.dart';
import 'plan_widgets.dart' show fL;

class DprReportSection {
  const DprReportSection({
    required this.title,
    required this.headers,
    required this.rows,
    this.note,
  });

  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final String? note;
}

List<DprReportSection> buildDprReportSections(PlanState state, M model) {
  String number(double value, {int decimals = 2}) =>
      value.isFinite ? fL(value, d: decimals) : 'n/a';
  String amount(double value) =>
      value.isFinite ? 'INR ${fL(value)} lakh' : 'n/a';
  String crore(double value) =>
      value.isFinite ? 'INR ${fL(value / 100)} crore' : 'n/a';
  String percent(double value) => value.isFinite ? '${fL(value)}%' : 'n/a';
  String ratioPercent(double value) =>
      value.isFinite ? '${fL(value * 100, d: 1)}%' : 'n/a';
  String cell(List<dynamic> row, int index, {int decimals = 2}) {
    if (index >= row.length) return '';
    final value = row[index];
    if (value is num) {
      return value.isFinite ? fL(value.toDouble(), d: decimals) : 'n/a';
    }
    return value?.toString() ?? '';
  }

  final hospitalType = PD.hospitalTypes.firstWhere(
    (type) => type[0] == state.hospitalType,
    orElse: () => [state.hospitalType, 'Hospital'],
  )[1];
  const serviceLabels = {
    'mri': 'MRI',
    'ct': 'CT',
    'cath': 'Cath lab',
    'pet': 'PET CT',
    'linac': 'LINAC',
  };
  final selectedServices = state.sel.entries
      .where(
        (entry) =>
            entry.value &&
            serviceLabels.containsKey(entry.key) &&
            PD.serviceRestriction(
                  entry.key,
                  hospitalType: state.hospitalType,
                  beds: state.beds,
                  specialty: state.specialty,
                ) ==
                null,
      )
      .map((entry) => serviceLabels[entry.key]!)
      .toList();
  final years = List.generate(10, (index) => 'Year ${index + 1}');
  final baseMedicalEquipment = model.eqAll.fold<double>(
    0,
    (sum, row) => sum + M.valueOf(row[4]),
  );
  final otFurniture = state.ott.fold<double>(
    0,
    (sum, row) => sum + M.valueOf(row[1]) * M.valueOf(row[3]),
  );
  final liabilities = List.generate(
    10,
    (year) => model.prom2 + model.cum[year] + model.cl[year] + model.bB[year],
  );

  List<String> annualValues(List<double> values) =>
      values.map((value) => number(value)).toList();

  return [
    DprReportSection(
      title: 'Executive summary',
      headers: const ['Indicator', 'Current plan'],
      rows: [
        ['Project name', state.projectName],
        ['Hospital type', hospitalType],
        ['Location', state.cityName],
        ['Bed capacity', '${number(state.beds, decimals: 0)} beds'],
        ['Total project cost', crore(model.total)],
        ['Promoter contribution', crore(model.prom2)],
        ['Indicative term loan', crore(model.debt)],
        ['Year 1 revenue', crore(model.R[0]['T']!)],
        ['Year 5 revenue', crore(model.R[4]['T']!)],
        ['Year 10 revenue', crore(model.R[9]['T']!)],
        ['Year 5 EBITDA margin', ratioPercent(model.eb[4] / model.R[4]['T']!)],
        ['Project IRR (10 years)', ratioPercent(model.pIrr)],
        ['Equity IRR (10 years)', ratioPercent(model.eIrr)],
        [
          'Weighted average DSCR',
          model.avgDs.isFinite ? number(model.avgDs) : 'n/a',
        ],
        ['Payback', model.pb == null ? 'Beyond 10 years' : 'Year ${model.pb}'],
        ['Year 5 break-even revenue', ratioPercent(model.bep[4])],
      ],
    ),
    DprReportSection(
      title: 'Project profile and site planning',
      headers: const ['Parameter', 'Value'],
      rows: [
        ['Project name', state.projectName],
        ['Hospital type', hospitalType],
        ['City / planning norm', state.cityName],
        ['Hospital beds', number(state.beds, decimals: 0)],
        ['ICU beds', number(state.icu, decimals: 0)],
        [
          'Superstructure area per bed',
          '${number(state.apb, decimals: 0)} sq ft',
        ],
        [
          'Basement area per bed',
          '${number(state.apb / 2, decimals: 0)} sq ft',
        ],
        [
          'Total construction BUA including basement',
          '${number(model.area, decimals: 0)} sq ft',
        ],
        [
          'Land required',
          '${number(model.ldPlot, decimals: 0)} sq ft (${number(model.ldPlot / 43560)} acres)',
        ],
        ['Land cost in project', amount(model.land)],
        [
          'Land rate assumption',
          'INR ${number(state.lrate, decimals: 0)} / sq ft',
        ],
        [
          'Land override',
          state.landov < 0
              ? 'Excluded (base workbook is without land)'
              : state.landov > 0
              ? amount(state.landov)
              : 'Not set; calculated from land norms',
        ],
        ['Permissible FSI / FAR', number(state.permissibleFsi)],
        ['Premium FSI / FAR', number(state.premiumFsi)],
        ['Total FSI / FAR', number(state.totalFsi)],
        ['Ground coverage', percent(state.gc)],
        ['Maximum building height', '${number(state.hgt)} m'],
        ['Floor-to-floor height', '${number(state.fh)} m'],
        ['Floors permitted by height', '${model.ldFl}'],
        ['Floors used in site estimate', '${model.ldFn}'],
        ['Governing land constraint', model.ldGov],
      ],
      note: 'Land and floor-area outputs are planning estimates based on the entered norms; confirm local approvals and site conditions.',
    ),
    DprReportSection(
      title: 'Clinical capacity and utilization plan',
      headers: const ['Operating assumption', 'Value'],
      rows: [
        ['Gestation period', '${number(state.gest, decimals: 0)} months'],
        ['OPD operating days / year', number(state.opdd, decimals: 0)],
        ['Surgery operating days / year', number(state.surgd, decimals: 0)],
        ['Bed operating days / year', number(state.bedd, decimals: 0)],
        [
          'Census bed capacity',
          number(state.beds * PD.censusBedShare, decimals: 1),
        ],
        ['GDCR share of census beds', percent(PD.gdcrBedShare * 100)],
        ['Operating theatres', number(model.otTot, decimals: 0)],
        [
          'Selected advanced services',
          selectedServices.isEmpty ? 'None' : selectedServices.join(', '),
        ],
        ...List.generate(
          10,
          (year) => ['Year ${year + 1} utilization', percent(state.util[year])],
        ),
      ],
      note: 'The model applies the utilization ramp and revenue inflation to theoretical annual revenue.',
    ),
    DprReportSection(
      title: 'Hospital-type service profile',
      headers: const ['Service', 'Profile'],
      rows: [
        for (final service in PD.servicesForType(
          state.hospitalType,
          specialty: state.specialty,
        ))
          [service, 'Included for ${PD.hospitalTypeName(state.hospitalType)}'],
      ],
    ),
    DprReportSection(
      title: 'Bed distribution and facility schedule',
      headers: const [
        'Department / facility',
        'Capacity',
        'Planning area / basis',
      ],
      rows: [
        [
          'GDCR census beds',
          number(state.beds * PD.censusBedShare * PD.gdcrBedShare, decimals: 1),
          '${number(state.beds * PD.censusBedShare * PD.gdcrBedShare * state.apb, decimals: 0)} sq ft',
        ],
        for (final room in state.room)
          [
            '${room[0]} (non-GDCR census mix)',
            number(
              state.beds *
                  PD.censusBedShare *
                  (1 - PD.gdcrBedShare) *
                  M.valueOf(room[1]),
              decimals: 1,
            ),
            '${number(state.beds * PD.censusBedShare * (1 - PD.gdcrBedShare) * M.valueOf(room[1]) * state.apb, decimals: 0)} sq ft',
          ],
        for (final category in PD.nonCensusBedMix)
          [
            category[0].toString(),
            number(
              state.beds * (1 - PD.censusBedShare) * M.valueOf(category[1]),
              decimals: 1,
            ),
            '${number(state.beds * (1 - PD.censusBedShare) * M.valueOf(category[1]) * state.apb, decimals: 0)} sq ft',
          ],
        for (final facility in PD.infrastructureForType(
          state.hospitalType,
          beds: state.beds,
          selectedServices: state.sel,
        ))
          [
            facility[0].toString(),
            number(
              M.valueOf(facility[1]) *
                  (facility[2] == 'scale' ? state.beds / 120 : 1),
              decimals: 1,
            ),
            'Workbook schedule',
          ],
      ],
      note: 'Bed mix, superstructure area, basement allowance, and facility counts follow the 120-bed workbook basis and scale with configured capacity.',
    ),
    DprReportSection(
      title: 'OPD revenue drivers',
      headers: const [
        'Specialty',
        'Patients / day',
        'Fee (INR)',
        'Volume factor',
      ],
      rows: state.opd
          .map(
            (row) => [
              cell(row, 0),
              cell(row, 1),
              cell(row, 2),
              row.length > 3 ? percent(M.valueOf(row[3]) * 100) : '100%',
            ],
          )
          .toList(),
    ),
    DprReportSection(
      title: 'Room and bed-mix revenue drivers',
      headers: const ['Room category', 'Bed share', 'Rate / day (INR)'],
      rows: state.room
          .map(
            (row) => [
              cell(row, 0),
              percent(M.valueOf(row.length > 1 ? row[1] : 0) * 100),
              cell(row, 2),
            ],
          )
          .toList(),
    ),
    DprReportSection(
      title: 'Diagnostics revenue drivers',
      headers: const [
        'Test',
        'OPD share',
        'IPD share',
        'IPD rate (INR)',
        'OPD rate (INR)',
      ],
      rows: state.diag
          .map(
            (row) => [
              cell(row, 0),
              percent(M.valueOf(row.length > 1 ? row[1] : 0) * 100),
              percent(M.valueOf(row.length > 2 ? row[2] : 0) * 100),
              cell(row, 3),
              cell(row, 4),
            ],
          )
          .toList(),
      note: 'CT and MRI revenue is included only when the corresponding service is selected and eligible.',
    ),
    DprReportSection(
      title: 'Operating-theatre case assumptions',
      headers: const ['Case type', 'Cases / day', 'Average fee (INR)'],
      rows: state.otc
          .map((row) => [cell(row, 0), cell(row, 1), cell(row, 2)])
          .toList(),
    ),
    DprReportSection(
      title: 'Operating-theatre setup assumptions',
      headers: const [
        'Theatre type',
        'Number',
        'Equipment / theatre',
        'Furniture / theatre',
        'Fit-out / theatre',
      ],
      rows: state.ott
          .map(
            (row) => [
              cell(row, 0),
              cell(row, 1),
              cell(row, 2),
              cell(row, 3),
              cell(row, 4),
            ],
          )
          .toList(),
    ),
    DprReportSection(
      title: 'Pharmacy, ancillary revenue and vehicle assumptions',
      headers: const ['Driver', 'Value'],
      rows: [
        ['Pharmacy revenue per IPD patient / day', 'INR ${number(state.phin)}'],
        ['OPD patients purchasing pharmacy', percent(state.phop)],
        ['Pharmacy revenue per OPD patient', 'INR ${number(state.phor)}'],
        ['Canteen revenue per footfall', 'INR ${number(state.cant)}'],
        ['Ambulance trips per day', number(state.trips)],
        ['Revenue per ambulance trip', 'INR ${number(state.trate)}'],
        ['Standard ambulances', number(state.v1, decimals: 0)],
        ['Cardiac ambulances', number(state.v2, decimals: 0)],
        ['Two-wheelers', number(state.v3, decimals: 0)],
      ],
    ),
    DprReportSection(
      title: 'Revenue projection by stream (INR lakh)',
      headers: ['Revenue stream', ...years],
      rows: [
        [
          'Room / bed',
          ...annualValues(model.R.map((row) => row['Room']!).toList()),
        ],
        ['OPD', ...annualValues(model.R.map((row) => row['OPD']!).toList())],
        [
          'Diagnostics',
          ...annualValues(model.R.map((row) => row['Diag']!).toList()),
        ],
        [
          'Operating theatre',
          ...annualValues(model.R.map((row) => row['OT']!).toList()),
        ],
        [
          'Pharmacy',
          ...annualValues(model.R.map((row) => row['Pharm']!).toList()),
        ],
        [
          'Other',
          ...annualValues(model.R.map((row) => row['Other']!).toList()),
        ],
        [
          'Total revenue',
          ...annualValues(model.R.map((row) => row['T']!).toList()),
        ],
      ],
    ),
    DprReportSection(
      title: 'Project cost and means of finance (INR lakh)',
      headers: const ['Project cost head', 'Amount', 'Share of project cost'],
      rows: [
        ['Land', number(model.land), ratioPercent(model.land / model.total)],
        [
          'Building and site development',
          number(model.bld),
          ratioPercent(model.bld / model.total),
        ],
        [
          'Medical equipment',
          number(model.med),
          ratioPercent(model.med / model.total),
        ],
        [
          'Non-medical equipment',
          number(model.nmT),
          ratioPercent(model.nmT / model.total),
        ],
        ['Vehicles', number(model.veh), ratioPercent(model.veh / model.total)],
        [
          'Furniture and fittings',
          number(model.furn),
          ratioPercent(model.furn / model.total),
        ],
        [
          'Preliminary and pre-operative expenses',
          number(model.pre),
          ratioPercent(model.pre / model.total),
        ],
        [
          'Initial working capital margin',
          number(model.WC[0]),
          ratioPercent(model.WC[0] / model.total),
        ],
        ['Total project cost', number(model.total), '100%'],
        ['Promoter contribution', number(model.prom2), percent(state.prom)],
        ['Indicative term loan', number(model.debt), percent(100 - state.prom)],
      ],
      note: 'The project cost is the modelled estimate and should be reconciled with supplier quotations, land records and lender requirements.',
    ),
    DprReportSection(
      title: 'Building and site-development estimate (INR lakh)',
      headers: const ['Item', 'Quantity', 'Rate', 'Amount'],
      rows: [
        ...model.bl.map(
          (row) => [
            row[0].toString(),
            cell(row, 1),
            cell(row, 2),
            cell(row, 3),
          ],
        ),
        ['Building contingency', '', '', number(model.bCont)],
        ['Consultant fees', '', '', number(model.bCons)],
        ['Total building cost', '', '', number(model.bld)],
      ],
    ),
    DprReportSection(
      title: 'Medical equipment schedule (INR lakh)',
      headers: const [
        'Department',
        'Equipment',
        'Quantity',
        'Unit cost',
        'Amount',
      ],
      rows: [
        ...model.eqAll.map(
          (row) => [
            cell(row, 0),
            cell(row, 1),
            cell(row, 2),
            cell(row, 3),
            cell(row, 4),
          ],
        ),
        [
          'Itemized equipment subtotal',
          '',
          '',
          '',
          number(baseMedicalEquipment),
        ],
        [
          'Workbook tax/add-on adjustment',
          '',
          '',
          '',
          number(model.med - baseMedicalEquipment),
        ],
        ['Medical equipment total', '', '', '', number(model.med)],
      ],
      note: 'Workbook unit rates are entered as listed, with no additional equipment tax or contingency multiplier.',
    ),
    DprReportSection(
      title: 'Advanced equipment catalogue (INR lakh)',
      headers: const ['Equipment', 'Amount', 'Included in project cost'],
      rows: state.ad
          .map(
            (row) => [
              cell(row, 0),
              cell(row, 1),
              model.eqAll.any((equipment) => equipment[1] == row[0])
                  ? 'Yes'
                  : 'No',
            ],
          )
          .toList(),
      note: 'Standard service equipment is included only when its service is selected and eligible; custom advanced equipment is included by the model.',
    ),
    DprReportSection(
      title: 'Non-medical equipment schedule (INR lakh)',
      headers: const ['Item', 'Base amount'],
      rows: [
        ...model.nmRows.map((row) => [row[0].toString(), cell(row, 1)]),
        ['Non-medical total including workbook add-on', number(model.nmT)],
      ],
      note: 'The workbook-based non-medical equipment total applies a 20% add-on to the listed equipment.',
    ),
    DprReportSection(
      title: 'Vehicle and transport schedule (INR lakh)',
      headers: const ['Vehicle type', 'Quantity', 'Unit cost', 'Total'],
      rows: [
        [
          'Standard ambulance',
          number(state.v1, decimals: 0),
          '12.00',
          number(state.v1 * 12),
        ],
        [
          'Cardiac ambulance',
          number(state.v2, decimals: 0),
          '28.00',
          number(state.v2 * 28),
        ],
        [
          'Two-wheeler',
          number(state.v3, decimals: 0),
          '1.25',
          number(state.v3 * 1.25),
        ],
        ['Vehicle total', '', '', number(model.veh)],
      ],
    ),
    DprReportSection(
      title: 'Furniture and fittings schedule (INR lakh)',
      headers: const ['Item', 'Quantity', 'Rate (INR)', 'Amount'],
      rows: [
        ...model.fu.map(
          (row) => [
            row[0].toString(),
            cell(row, 1),
            cell(row, 2, decimals: 0),
            cell(row, 3),
          ],
        ),
        ...state.lump.map(
          (row) => ['Optional addition: ${row[0]}', '', '', cell(row, 1)],
        ),
        ['Operating-theatre furniture', '', '', number(otFurniture)],
        ['Workbook schedule subtotal', '', '', number(model.fBase)],
        [
          'GST / contingency adjustment',
          '',
          '',
          number(model.fGst + model.fCont),
        ],
        ['Furniture total', '', '', number(model.furn)],
      ],
      note: 'Workbook furniture quantities and unit rates are used directly; the listed rates include applicable taxes.',
    ),
    DprReportSection(
      title: 'Preliminary and pre-operative expenses (INR lakh)',
      headers: const ['Expense', 'Entered amount', 'Amount applied'],
      rows: [
        ...state.pre.asMap().entries.map((entry) {
          final index = entry.key;
          final rawAmount = M.valueOf(
            entry.value.length > 1 ? entry.value[1] : 0,
          );
          final scalesWithBeds = index == 0 || index == 2;
          final appliedAmount = index < PD.pre.length
              ? rawAmount * (scalesWithBeds ? state.beds / 120 : 1)
              : rawAmount;
          return [
            cell(entry.value, 0),
            number(rawAmount),
            number(appliedAmount),
          ];
        }),
        ['Preliminary total', '', number(model.pre)],
      ],
    ),
    DprReportSection(
      title: 'Staffing and salary schedule (INR lakh / year)',
      headers: const [
        'Designation',
        'Base qty',
        'Qty basis',
        'Model qty',
        'Salary / month',
        'Annual cost',
      ],
      rows: [
        ...model.st.asMap().entries.map((entry) {
          final row = entry.value;
          final inputRow = entry.key < state.staff.length
              ? state.staff[entry.key]
              : const <dynamic>[];
          final scalesWithBeds =
              inputRow.length > 3 && M.valueOf(inputRow[3]) == 1;
          final basis = scalesWithBeds
              ? inputRow.length > 4
                    ? cell(inputRow, 4, decimals: 0)
                    : '96'
              : 'Fixed';
          return [
            cell(row, 0),
            cell(inputRow, 1, decimals: 0),
            basis,
            cell(row, 1, decimals: 0),
            cell(row, 2, decimals: 0),
            number(M.valueOf(row[1]) * M.valueOf(row[2]) * 12 / 1e5),
          ];
        }),
        [
          'Full-strength staffing total',
          '',
          '',
          number(model.staffN, decimals: 0),
          '',
          number(model.staffAnn),
        ],
      ],
      note:
          'Projected staff cost applies ${percent(state.stf)} of full strength and increases by ${percent(state.sinfl)} per year.',
    ),
    DprReportSection(
      title: 'Financial, technical and operating assumptions',
      headers: const ['Assumption', 'Value'],
      rows: [
        ['Promoter contribution', percent(state.prom)],
        ['Term-loan interest rate', percent(state.irc)],
        ['Working-capital interest rate', percent(state.irw)],
        ['Loan tenure', '${number(state.ten, decimals: 0)} years'],
        ['Moratorium', '${number(state.mor, decimals: 0)} years'],
        ['Tax rate', percent(state.tax)],
        ['Revenue inflation', percent(state.infl)],
        ['Salary inflation', percent(state.sinfl)],
        ['Medical equipment depreciation', percent(state.dMed)],
        ['Non-medical equipment depreciation', percent(state.dNm)],
        ['Vehicle depreciation', percent(state.dVeh)],
        ['Building depreciation', percent(state.dBld)],
        ['Furniture depreciation', percent(state.dFur)],
        ...PD.workbookConstructionRates.map(
          (row) => [
            'Workbook construction: ${row[0]}',
            'INR ${number(M.valueOf(row[1]), decimals: 2)} / sq ft',
          ],
        ),
        [
          'Workbook construction contingency',
          percent(PD.workbookConstructionContingency * 100),
        ],
        [
          'Workbook construction escalation',
          percent(PD.workbookConstructionEscalation * 100),
        ],
        [
          'Workbook labour cess / GST',
          '${percent(PD.workbookConstructionLabourCess * 100)} / ${percent(PD.workbookConstructionGst * 100)}',
        ],
        ['Pharmacy cost ratio', percent(state.cPh)],
        ['OPD cost ratio', percent(state.cOpd)],
        ['Surgery cost ratio', percent(state.cOt)],
        ['Diagnostics cost ratio', percent(state.cDg)],
        ['Other-income cost ratio', percent(state.cOth)],
        ['Bed cost ratio', percent(state.cBed)],
        ['Power and utilities ratio', percent(state.pwr)],
        ['Repairs and maintenance ratio', percent(state.rm)],
        ['IT and communication ratio', percent(state.it)],
        ['Printing and stationery ratio', percent(state.pr)],
        ['Travel ratio', percent(state.tr)],
        ['Marketing ratio', percent(state.mk)],
        ['Staff food ratio', percent(state.fd)],
        ['Insurance ratio', percent(state.ins)],
        ['Contingency operating ratio', percent(state.cont)],
        ['Working funds as share of cash operating costs', percent(state.wfp)],
        ['Consumables stock ratio', percent(state.stk)],
      ],
    ),
    DprReportSection(
      title: 'Projected profit and loss (INR lakh)',
      headers: ['Particulars', ...years],
      rows: [
        [
          'Capacity utilization',
          ...model.U.map((value) => percent(value * 100)),
        ],
        ..._annualRows('Room / bed revenue', model.R, 'Room', number),
        ..._annualRows('OPD revenue', model.R, 'OPD', number),
        ..._annualRows('Diagnostics revenue', model.R, 'Diag', number),
        ..._annualRows('Operating-theatre revenue', model.R, 'OT', number),
        ..._annualRows('Pharmacy revenue', model.R, 'Pharm', number),
        ..._annualRows('Other revenue', model.R, 'Other', number),
        ..._annualRows('Total revenue', model.R, 'T', number),
        ..._annualRows('Staff cost', model.C, 'Staff', number),
        ..._annualRows('Pharmacy cost', model.C, 'Ph', number),
        ..._annualRows('OPD cost', model.C, 'Opd', number),
        ..._annualRows('Surgery cost', model.C, 'Ot', number),
        ..._annualRows('Diagnostics cost', model.C, 'Dg', number),
        ..._annualRows('Other-income cost', model.C, 'Oth', number),
        ..._annualRows('Bed cost', model.C, 'Bed', number),
        ..._annualRows('Power and utilities', model.C, 'pwr', number),
        ..._annualRows('Repairs and maintenance', model.C, 'rm', number),
        ..._annualRows('IT and communication', model.C, 'it', number),
        ..._annualRows('Printing and stationery', model.C, 'pr', number),
        ..._annualRows('Travel', model.C, 'tr', number),
        ..._annualRows('Marketing', model.C, 'mk', number),
        ..._annualRows('Staff food', model.C, 'fd', number),
        ..._annualRows('Insurance', model.C, 'ins', number),
        ..._annualRows('Operating contingency', model.C, 'cont', number),
        ..._annualRows('Total operating costs', model.C, 'T', number),
        ['EBITDA', ...annualValues(model.eb)],
        ['Depreciation', ...annualValues(model.dep)],
        ['Operating profit before interest', ...annualValues(model.pbit)],
        ['Working-capital interest', ...annualValues(model.iW)],
        ['Term-loan interest', ...annualValues(model.iT)],
        ['Profit before tax', ...annualValues(model.pbt)],
        ['Tax', ...annualValues(model.tx)],
        ['Profit after tax', ...annualValues(model.pat)],
        ['Cumulative profit', ...annualValues(model.cum)],
        [
          'EBITDA margin',
          ...List.generate(
            10,
            (year) => ratioPercent(model.eb[year] / model.R[year]['T']!),
          ),
        ],
      ],
      note: 'Year 1 tax is zero as specified in the workbook. The model does not apply loss carry-forward.',
    ),
    DprReportSection(
      title: 'Working capital, loan, cash flow and balance sheet (INR lakh)',
      headers: ['Particulars', ...years],
      rows: [
        ['Working funds', ...annualValues(model.WF)],
        ['Consumables stock', ...annualValues(model.stock)],
        ['Total working capital', ...annualValues(model.WC)],
        ['Bank working-capital borrowing', ...annualValues(model.bB)],
        ['Working-capital interest', ...annualValues(model.iW)],
        ['Term-loan closing balance', ...annualValues(model.cl)],
        ['Principal repayment', ...annualValues(model.rp)],
        ['Term-loan interest', ...annualValues(model.iT)],
        ['Net fixed assets', ...annualValues(model.nfa)],
        [
          'Cash and bank',
          ...annualValues(model.cf.map((row) => row['c']!).toList()),
        ],
        ['Total assets', ...annualValues(model.ta)],
        ['Total liabilities', ...annualValues(liabilities)],
        [
          'Balance-sheet check (assets less liabilities)',
          ...annualValues(
            List.generate(10, (year) => model.ta[year] - liabilities[year]),
          ),
        ],
      ],
    ),
    DprReportSection(
      title: 'Debt service, DSCR and break-even analysis',
      headers: const [
        'Year',
        'DSCR',
        'Term principal',
        'Term interest',
        'WC interest',
        'Break-even revenue',
        'Cash break-even revenue',
      ],
      rows: List.generate(
        10,
        (year) => [
          'Year ${year + 1}',
          model.ds[year].isFinite ? number(model.ds[year]) : 'n/a',
          number(model.rp[year]),
          number(model.iT[year]),
          number(model.iW[year]),
          ratioPercent(model.bep[year]),
          ratioPercent(model.cbep[year]),
        ],
      ),
      note: 'Weighted average DSCR is calculated from total available cash divided by total debt service over the projection period.',
    ),
    DprReportSection(
      title: 'Annual term-loan schedule (INR lakh)',
      headers: const [
        'Year',
        'Opening balance',
        'Principal repayment',
        'Interest',
        'Closing balance',
      ],
      rows: List.generate(
        10,
        (year) => [
          'Year ${year + 1}',
          number(year == 0 ? model.debt : model.cl[year - 1]),
          number(model.rp[year]),
          number(model.iT[year]),
          number(model.cl[year]),
        ],
      ),
    ),
    DprReportSection(
      title: 'Risks and validation before financing',
      headers: const ['Review item', 'Current assessment'],
      rows: [
        if (model.pIrr.isFinite && model.pIrr < 0.12)
          ['Project return', 'Project IRR is below the 12% review threshold.'],
        if (model.avgDs.isFinite && model.avgDs < 1.5)
          ['Debt service', 'Weighted average DSCR is below 1.50.'],
        if (!model.avgDs.isFinite)
          [
            'Debt service',
            'DSCR is not available for the current loan assumptions.',
          ],
        [
          'Market validation',
          'Validate occupancy, tariffs, payer mix, staff costs and service demand.',
        ],
        [
          'Cost validation',
          'Replace planning allowances with land records, construction estimates and vendor quotations.',
        ],
        [
          'Lender review',
          'Confirm repayment terms, tax treatment, working-capital limits and security requirements with the lender.',
        ],
        [
          'Workbook basis',
          'The source workbook contains differing bed-capacity assumptions across sheets; this report uses the entered plan capacity.',
        ],
      ],
      note: 'This is a planning draft, not a sanction, appraisal or professional financial opinion.',
    ),
  ];
}

List<List<String>> _annualRows(
  String label,
  List<Map<String, double>> values,
  String key,
  String Function(double) format,
) => [
  [label, ...values.map((row) => format(row[key] ?? 0))],
];
