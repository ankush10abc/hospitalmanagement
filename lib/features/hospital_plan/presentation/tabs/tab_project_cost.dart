import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/plan_provider.dart';
import '../../domain/plan_data.dart';
import '../plan_widgets.dart';

double _n(dynamic v) => v is num ? v.toDouble() : 0.0;

class TabProjectCost extends ConsumerWidget {
  const TabProjectCost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(planResultProvider);
    final s = ref.watch(planProvider);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
      child: PlanCard(
        children: [
          const SecHead('Cost of project'),
          FinTable(
            headers: const ['Head', '₹ lakh', '₹ Cr', '%'],
            rows: [
              _cp('Land', m.land, m.total),
              _cp('Building (civil, MEP, OT fit-out, fees)', m.bld, m.total),
              _cp('Medical equipment', m.med, m.total),
              _cp('Non-medical equipment', m.nmT, m.total),
              _cp('Vehicles', m.veh, m.total),
              _cp('Furniture & fittings', m.furn, m.total),
              _cp('Preliminary & pre-operative', m.pre, m.total),
              _cp('Initial working capital margin', m.WC[0], m.total),
            ],
            totals: [
              'Total project funding requirement',
              fL(m.total),
              fL(m.total / 100),
              '100%',
            ],
          ),

          const SecHead('Means of finance'),
          FinTable(
            headers: const ['Source', '₹ lakh', '%'],
            rows: [
              ['Promoter contribution', fL(m.prom2), '${fL(s.prom, d: 0)}%'],
              ['Bank term loan', fL(m.debt), '${fL(100 - s.prom, d: 0)}%'],
            ],
            totals: ['Total', fL(m.total), '100%'],
          ),

          const SecHead('Land requirement'),
          FinTable(
            headers: const ['Parameter', 'Value'],
            rows: [
              ['Built-up area', '${fL(m.area, d: 0)} sq ft'],
              [
                'Superstructure BUA + basement BUA',
                '${fL(s.beds * s.apb, d: 0)} + ${fL(s.beds * s.apb / 2, d: 0)} sq ft',
              ],
              [
                'Permissible + premium = total FSI / coverage / height',
                '${fL(s.permissibleFsi, d: 2)} + ${fL(s.premiumFsi, d: 2)} = ${fL(s.totalFsi, d: 2)} / ${fL(s.gc, d: 0)}% / ${s.hgt} m',
              ],
              ['Floors permitted', '${m.ldFl}'],
              [
                'Land needed – coverage & height',
                '${fL(m.ldByGC, d: 0)} sq ft',
              ],
              ['Land needed – FSI limit', '${fL(m.ldByFAR, d: 0)} sq ft'],
              ['Governing constraint', m.ldGov],
              [
                'Floors used / footprint',
                '${m.ldFn} / ${fL(m.ldFoot, d: 0)} sq ft',
              ],
            ],
            totals: [
              'Land required',
              '${fL(m.ldPlot, d: 0)} sq ft · ${fL(m.ldPlot / 43560, d: 2)} acres',
            ],
          ),
          Text(
            'Workbook CAPEX before the initial working-capital margin: ₹${fL(m.capex)} lakh. Subsequent working-capital movements are modeled in the Loan & WC section.',
            style: const TextStyle(fontSize: 12, color: Color(0xFF5D7078)),
          ),

          const SecHead('Bed distribution and planning area'),
          FinTable(
            headers: const [
              'Department / bed category',
              'Beds / capacity',
              'Planning area (sq ft)',
            ],
            rows: [
              [
                'GDCR census beds (${fL(PD.gdcrBedShare * 100, d: 0)}% of census capacity)',
                fL(s.beds * PD.censusBedShare * PD.gdcrBedShare, d: 1),
                fL(s.beds * PD.censusBedShare * PD.gdcrBedShare * s.apb, d: 0),
              ],
              for (final room in s.room)
                [
                  '${room[0]} (non-GDCR census mix)',
                  fL(
                    s.beds *
                        PD.censusBedShare *
                        (1 - PD.gdcrBedShare) *
                        _n(room[1]),
                    d: 1,
                  ),
                  fL(
                    s.beds *
                        PD.censusBedShare *
                        (1 - PD.gdcrBedShare) *
                        _n(room[1]) *
                        s.apb,
                    d: 0,
                  ),
                ],
              for (final category in PD.nonCensusBedMix)
                [
                  category[0].toString(),
                  fL(s.beds * (1 - PD.censusBedShare) * _n(category[1]), d: 1),
                  fL(
                    s.beds * (1 - PD.censusBedShare) * _n(category[1]) * s.apb,
                    d: 0,
                  ),
                ],
            ],
            totals: [
              'Total bed capacity / superstructure area',
              fL(s.beds, d: 0),
              '${fL(s.beds * s.apb, d: 0)} sq ft',
            ],
          ),
          Text(
            'Census bed capacity: ${fL(s.beds * PD.censusBedShare, d: 1)}. '
            'Annual IP admissions at the current occupancy and ALOS: ${fL(m.ipAdmissions, d: 0)}.',
            style: const TextStyle(fontSize: 12, color: Color(0xFF5D7078)),
          ),

          const SecHead('OT and diagnostic infrastructure (workbook schedule)'),
          FinTable(
            headers: const ['Facility', 'Workbook quantity'],
            rows: PD
                .infrastructureForType(
                  s.hospitalType,
                  beds: s.beds,
                  selectedServices: s.sel,
                )
                .map((row) {
                  final quantity = row[2] == 'scale'
                      ? _n(row[1]) * s.beds / 120
                      : _n(row[1]);
                  return [row[0].toString(), fL(quantity, d: 1)];
                })
                .toList(),
          ),

          const SecHead('Land & building development'),
          FinTable(
            headers: const ['Item', 'Qty', 'Rate', '₹ lakh'],
            rows: [
              ...m.bl.map(
                (r) => [
                  r[0].toString(),
                  fL(_n(r[1]), d: 0),
                  fL(_n(r[2]), d: 0),
                  fL(_n(r[3])),
                ],
              ),
              [
                'Workbook provisions, escalation, cess and GST',
                '',
                '',
                fL(m.bCont),
              ],
              [
                'Professional fees, PMC and regulatory costs',
                '',
                '',
                fL(m.bCons),
              ],
            ],
            totals: ['Building total', '', '', fL(m.bld)],
          ),
          Text(
            'Cost per sq ft: ₹${fL(m.bld * 1e5 / m.area, d: 0)}. Land: ${fCr(m.land)}.',
            style: const TextStyle(fontSize: 12, color: Color(0xFF5D7078)),
          ),

          const SecHead('Medical equipment'),
          FinTable(
            headers: const ['Dept', 'Item', 'Qty', 'Unit ₹L', '₹ lakh'],
            rows: m.eqAll
                .map(
                  (r) => [
                    r[0].toString(),
                    r[1].toString(),
                    fL(_n(r[2]), d: 0),
                    fL(_n(r[3])),
                    fL(_n(r[4])),
                  ],
                )
                .toList(),
            totals: ['Total', '', '', '', fL(m.med)],
          ),

          const SecHead('Non-medical equipment'),
          FinTable(
            headers: const ['Item', '₹ lakh'],
            rows: m.nmRows.map((r) => [r[0].toString(), fL(_n(r[1]))]).toList(),
            totals: ['Total', fL(m.nmT)],
          ),

          const SecHead('Furniture'),
          FinTable(
            headers: const ['Item', 'Qty', 'Rate ₹', '₹ lakh'],
            rows: [
              ...m.fu.map(
                (r) => [
                  r[0].toString(),
                  fL(_n(r[1]), d: 0),
                  fL(_n(r[2]), d: 0),
                  fL(_n(r[3])),
                ],
              ),
              [
                'OT furniture & lump sections',
                '',
                '',
                fL(m.fBase - m.fu.fold(0.0, (a, r) => a + _n(r[3]))),
              ],
              ['GST', '', '', fL(m.fGst)],
              ['Contingency', '', '', fL(m.fCont)],
            ],
            totals: ['Furniture total', '', '', fL(m.furn)],
          ),

          const SecHead('Pre-operative expenses'),
          FinTable(
            headers: const ['Item', '₹ lakh'],
            rows: s.pre.asMap().entries.map((entry) {
              final scaleWithBeds = entry.key == 0 || entry.key == 2;
              final amount =
                  _n(entry.value[1]) * (scaleWithBeds ? s.beds / 120 : 1);
              return [entry.value[0].toString(), fL(amount)];
            }).toList(),
            totals: ['Total', fL(m.pre)],
          ),

          const SecHead('Manpower'),
          FinTable(
            headers: const ['Designation', 'Qty', 'Salary ₹/mo', '₹ lakh/yr'],
            rows: m.st
                .map(
                  (r) => [
                    r[0].toString(),
                    fL(_n(r[1]), d: 0),
                    fL(_n(r[2]), d: 0),
                    fL(_n(r[1]) * _n(r[2]) * 12 / 1e5),
                  ],
                )
                .toList(),
            totals: [
              'Total (full strength)',
              fL(m.staffN, d: 0),
              '',
              fL(m.staffAnn),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  List<String> _cp(String label, double v, double total) => [
    label,
    fL(v),
    fL(v / 100),
    '${fL(v / total * 100, d: 1)}%',
  ];
}
