import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospitalmanagement/features/hospital_plan/data/plan_provider.dart';
import 'package:hospitalmanagement/features/hospital_plan/domain/hospital_type_equipment.dart';
import 'package:hospitalmanagement/features/hospital_plan/domain/plan_data.dart';
import 'package:hospitalmanagement/features/hospital_plan/domain/plan_engine.dart';
import 'package:hospitalmanagement/features/hospital_plan/domain/plan_state.dart';
import 'package:hospitalmanagement/features/hospital_plan/presentation/create_hospital_plan_page.dart';

void main() {
  group('hospital plan calculations', () {
    test('defaults produce complete ten-year financial projections', () {
      final state = PlanState();
      final model = M(state);

      expect(state.beds, 120);
      expect(state.apb, 600);
      expect(state.util, PD.utilDefaults);
      expect(model.area, 108000);
      expect(model.R, hasLength(10));
      expect(model.C, hasLength(10));
      expect(model.ds, hasLength(10));
      expect(model.bep, hasLength(10));
      expect(model.total, greaterThan(0));
      expect(model.WC.first, greaterThan(0));
      expect(model.Q, isNotEmpty);
      expect(model.tx.first, 0);
      expect(model.th['OPD'], closeTo(274.86, 1e-8));
      expect(model.med, closeTo(3858.43888, 1e-8));
      expect(model.nmT, closeTo(300, 1e-8));
      expect(model.veh, 0);
      expect(model.furn, closeTo(150.729048, 1e-8));
      expect(model.bld, closeTo(5796.97697529456, 1e-8));
      expect(model.pre, closeTo(359.4142937981277, 1e-8));
      expect(model.capex, closeTo(10465.559197092685, 1e-8));
    });

    test('working capital, staffing, and tax follow workbook formulas', () {
      final model = M(PlanState());
      final consumables =
          model.C[0]['Opd']! +
          model.C[0]['Ot']! +
          model.C[0]['Dg']! +
          model.C[0]['Oth']! +
          model.C[0]['Bed']!;

      expect(model.stock[0], closeTo(consumables * 0.10, 1e-8));
      expect(model.WF[0], closeTo(model.C[0]['T']! * 0.10, 1e-8));
      expect(model.iW[0], closeTo(model.WC[0] * 0.12, 1e-8));
      expect(model.iW[1], closeTo(model.WC[1] * 0.12, 1e-8));
      expect(M(PlanState(beds: 96)).staffAnn, closeTo(254.28, 1e-8));
      expect(
        model.tx[1],
        closeTo(model.pbt[1].clamp(0, double.infinity) * 0.3, 1e-8),
      );
    });

    test(
      'average DSCR is weighted by debt service and balance sheet balances',
      () {
        final model = M(PlanState());
        final available = List.generate(
          10,
          (year) =>
              model.pat[year] +
              model.dep[year] +
              model.iT[year] +
              (year == 0 ? 0 : model.iW[year]),
        ).reduce((sum, value) => sum + value);
        final debtService = List.generate(
          10,
          (year) => model.iT[year] + model.rp[year] + model.iW[year],
        ).reduce((sum, value) => sum + value);
        final arithmeticAverage =
            model.ds
                .where((value) => value.isFinite)
                .reduce((sum, value) => sum + value) /
            model.ds.where((value) => value.isFinite).length;

        expect(model.avgDs, closeTo(available / debtService, 1e-10));
        expect(model.avgDs, isNot(closeTo(arithmeticAverage, 1e-6)));

        for (var year = 0; year < 10; year++) {
          final liabilities =
              model.prom2 + model.cum[year] + model.cl[year] + model.bB[year];
          expect(
            model.ta[year],
            closeTo(liabilities, 1e-6),
            reason: 'Year $year',
          );
        }
      },
    );

    test('deselecting a type-specific equipment item reduces med total', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);

      // Pick the first catalog row from the default multi-specialty type
      final state = container.read(planProvider);
      final catalog = PD.equipmentForType(state.hospitalType, state.eq);
      final firstRow = catalog.firstWhere((r) => r.length > 5);
      final key = '${firstRow[0]}|${firstRow[1]}|${firstRow[5]}';

      final before = container.read(planResultProvider).med;
      expect(before, greaterThan(0));

      notifier.toggleEquipment(key);
      final after = container.read(planResultProvider).med;
      expect(after, lessThan(before));
      expect(
        container.read(planProvider).deselectedEquipment.contains(key),
        isTrue,
      );

      // Re-selecting restores the original total
      notifier.toggleEquipment(key);
      expect(container.read(planResultProvider).med, closeTo(before, 1e-8));
      expect(
        container.read(planProvider).deselectedEquipment.contains(key),
        isFalse,
      );
    });

    test('deselecting all items in a service section zeroes its contribution', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);

      final state = container.read(planProvider);
      final catalog = PD.equipmentForType(state.hospitalType, state.eq);
      final activeRows = catalog.where((r) => r.length > 5).toList();

      for (final row in activeRows) {
        notifier.toggleEquipment('${row[0]}|${row[1]}|${row[5]}');
      }

      final result = container.read(planResultProvider);
      expect(result.total.isFinite, isTrue);
      // Every deselected catalog row must contribute 0 cost in eqAll
      final deselected = container.read(planProvider).deselectedEquipment;
      for (final row in result.eqAll) {
        if (row.length < 6) continue;
        final rowKey = '${row[0]}|${row[1]}|${row[5]}';
        if (deselected.contains(rowKey)) {
          expect(
            M.valueOf(row[4]),
            0.0,
            reason: 'Deselected row $rowKey must have 0 cost',
          );
        }
      }
    });

    test('legacy staff rows without a bed-scaling flag still calculate', () {
      final model = M(
        PlanState(
          staff: [
            ['Legacy role', 1.0, 50000.0],
          ],
        ),
      );

      expect(model.staffN, 1);
      expect(model.staffAnn, 6);
    });

    test('saved staff retain their original bed-scaling basis', () {
      final legacy = PlanState.fromMap({
        'beds': 100,
        'staff': [
          ['Legacy nurse', 62, 12000, 1],
        ],
      });
      final current = PlanState.fromMap(PlanState().toMap());

      expect(M(legacy).st.first[1], 62);
      expect(legacy.staff.first[4], 100);
      expect(current.staff.first[4], 96);
      expect(M(PlanState(beds: 96)).st[9][1], 62);
    });

    test('legacy saved equipment and furniture rows remain calculable', () {
      final defaults = PlanState();
      final legacy = PlanState.fromMap({
        'eq': defaults.eq.take(26).toList(),
        'fr': defaults.fr.take(8).toList(),
        'nm': defaults.nm.take(7).toList(),
      });

      expect(M(legacy).med.isFinite, isTrue);
      expect(M(legacy).furn.isFinite, isTrue);
      expect(M(legacy).nmT.isFinite, isTrue);
    });

    test(
      'legacy cost assumptions migrate to the current workbook schedule',
      () {
        final migrated = PlanState.fromMap({
          'nm': [
            ['Nurse Call Consol', 2, 0],
            ['Medical gases, Cylinder & piping', 4, 0],
            ['Computers & other hardware', 4.8, 0],
            ['HIMS & with PACS', 2, 0],
            ['EPBX & biometric', 1.2, 0],
            ['CCTV', 1.75, 0],
            ['Laundry equipment', 1.65, 0],
            ['Kitchen & cafeteria equipment', 4.19, 0],
          ],
          'pre': [
            ['Deposits & approvals', 2],
            ['Insurance', 2.25],
            ['Pre-marketing', 4],
            ['Site office (₹ lakh per month of gestation)', 0.38],
          ],
        });

        expect(migrated.nm, hasLength(1));
        expect(
          migrated.nm.first.first,
          'Health information system and networking',
        );
        expect(migrated.pre, hasLength(PD.pre.length));
        expect(
          migrated.pre.first.first,
          'Operating team recruitment and salaries',
        );
      },
    );

    test('loan schedule and break-even costs match workbook formulas', () {
      final model = M(PlanState());

      expect(model.prom2 + model.debt, closeTo(model.total, 1e-8));
      expect(model.Q, hasLength(40));
      expect(
        model.Q.take(4).every((quarter) => M.valueOf(quarter[3]) == 0),
        isTrue,
      );
      expect(
        model.Q
            .skip(4)
            .fold(0.0, (sum, quarter) => sum + M.valueOf(quarter[3])),
        closeTo(model.debt, 1e-8),
      );
      expect(M.valueOf(model.Q.last[4]), closeTo(0, 1e-8));

      for (var year = 0; year < 10; year++) {
        final expectedVariableCosts =
            model.C[year]['Opd']! +
            model.C[year]['Ot']! +
            model.C[year]['Dg']! +
            model.C[year]['Bed']! +
            model.C[year]['it']! +
            model.C[year]['pr']! +
            model.C[year]['cont']! +
            model.iW[year];
        final expectedFixedCosts =
            model.C[year]['Staff']! +
            model.C[year]['pwr']! +
            model.C[year]['rm']! +
            model.C[year]['tr']! +
            model.C[year]['fd']! +
            model.C[year]['ins']! +
            model.iT[year] +
            model.dep[year];

        expect(model.vc[year], closeTo(expectedVariableCosts, 1e-6));
        expect(model.fc[year], closeTo(expectedFixedCosts, 1e-6));
        if (model.ct[year] > 0) {
          expect(
            model.bep[year],
            closeTo(model.fc[year] / model.ct[year], 1e-10),
            reason: 'Break-even in year $year',
          );
        }
      }
    });

    test('bed count and utilization changes recalculate areas and revenue', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);
      final initial = container.read(planResultProvider);

      notifier.setParam('beds', 200);
      final larger = container.read(planResultProvider);
      expect(larger.area, 180000);
      expect(
        container.read(planProvider).icu,
        closeTo(19.3752 * 200 / 120, 1e-8),
      );
      expect(larger.total, greaterThan(initial.total));

      final revenueAtCurrentUtilization = larger.R[0]['T']!;
      notifier.setUtil(0, 50);
      expect(
        container.read(planResultProvider).R[0]['T']!,
        greaterThan(revenueAtCurrentUtilization),
      );
    });

    test('editable table values recalculate the relevant financial model', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);
      final initialRevenue = container.read(planResultProvider).R[0]['OPD']!;

      notifier.setCell('opd', 0, 2, 900);
      expect(
        container.read(planResultProvider).R[0]['OPD']!,
        greaterThan(initialRevenue),
      );

      final initialCapex = container.read(planResultProvider).total;
      notifier.setCell('fr', 0, 4, 200000);
      expect(
        container.read(planResultProvider).total,
        greaterThan(initialCapex),
      );
    });

    test('permissible and premium FSI combine in land calculations', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);

      notifier.setParam('permissibleFsi', 2);
      notifier.setParam('premiumFsi', 2);

      var state = container.read(planProvider);
      var model = container.read(planResultProvider);
      expect(state.totalFsi, 4);
      expect(model.ldByFAR, closeTo(state.beds * state.apb / 4, 1e-8));

      final saved = PlanState.fromMap({...state.toMap(), 'permissibleFsi': 3});
      final legacySaved = PlanState.fromMap({'fsi': 3});
      expect(saved.permissibleFsi, 3);
      expect(legacySaved.permissibleFsi, 3);

      notifier.setParam('premiumFsi', 4);
      state = container.read(planProvider);
      model = container.read(planResultProvider);
      expect(state.totalFsi, 6);
      expect(model.ldByFAR, closeTo(state.beds * state.apb / 6, 1e-8));
      expect(model.ldPlot, closeTo(model.ldByFAR, 1e-8));
    });

    test('city and financing assumptions flow into project cost and debt', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);
      final initial = container.read(planResultProvider);

      notifier.setCity(6);
      final mumbai = container.read(planResultProvider);
      expect(container.read(planProvider).cityName, 'Mumbai');
      expect(mumbai.bld, greaterThan(initial.bld));
      expect(mumbai.bld, greaterThan(initial.bld));

      notifier.setParam('prom', 35);
      final moreEquity = container.read(planResultProvider);
      expect(moreEquity.prom2, greaterThan(mumbai.prom2));
      expect(moreEquity.debt, lessThan(mumbai.debt));
      notifier.setParam('irc', 18);
      expect(
        container.read(planResultProvider).iT.first,
        greaterThan(moreEquity.iT.first),
      );
    });

    test('service eligibility is enforced after capacity or type changes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);

      notifier.setParam('beds', 200);
      notifier.setService('pet', true);
      expect(container.read(planProvider).sel['pet'], isTrue);
      expect(
        container
            .read(planResultProvider)
            .eqAll
            .any((row) => row[1] == 'PETCT + SPECT'),
        isTrue,
      );

      notifier.setHospitalType('ivf');
      expect(container.read(planProvider).sel['mri'], isFalse);
      expect(container.read(planProvider).sel['ct'], isFalse);
      expect(container.read(planProvider).sel['pet'], isFalse);
      expect(
        container
            .read(planResultProvider)
            .eqAll
            .any((row) => row[1] == 'PETCT + SPECT'),
        isFalse,
      );

      notifier.setService('mri', true);
      expect(container.read(planProvider).sel['mri'], isFalse);
    });

    test('equipment catalog is filtered to each hospital type', () {
      final cardiacEquipment = PD.equipmentForType('cardiac', PD.eq);
      final ivfEquipment = PD.equipmentForType('ivf', PD.eq);

      expect(cardiacEquipment.any((row) => row[5] == 'ot_cardiac'), isTrue);
      expect(ivfEquipment.any((row) => row[5] == 'gynaecology'), isTrue);
      expect(ivfEquipment.any((row) => row[5] == 'ot_cardiac'), isFalse);
      expect(ivfEquipment.length, lessThan(cardiacEquipment.length));
    });

    test('single specialty controls services and workbook equipment', () {
      final state = PlanState(hospitalType: 'single', specialty: 'gastro');
      final services = PD.servicesForType(
        state.hospitalType,
        specialty: state.specialty,
      );
      final equipment = PD.equipmentForType(
        state.hospitalType,
        state.eq,
        specialty: state.specialty,
      );

      expect(services, contains('ERCP'));
      expect(services, contains('GI & Liver Surgery'));
      expect(equipment.any((row) => row[5] == 'endoscopy'), isTrue);
      expect(equipment.any((row) => row[5] == 'ot_general'), isTrue);
      expect(equipment.any((row) => row[5] == 'ot_orthopaedics'), isFalse);
      expect(
        PD.serviceRestriction(
          'linac',
          hospitalType: state.hospitalType,
          beds: state.beds,
          specialty: state.specialty,
        ),
        isNotNull,
      );
      expect(
        PD.serviceRestriction(
          'linac',
          hospitalType: state.hospitalType,
          beds: state.beds,
          specialty: 'oncology',
        ),
        isNull,
      );
      final result = M(state);
      expect(result.eqAll.any((row) => row[1] == 'Gastroscope'), isTrue);
      expect(result.eqAll.any((row) => row[1] == 'Ortho Drill & Saw'), isFalse);

      final restored = PlanState.fromMap(state.toMap());
      expect(restored.specialty, 'gastro');
    });

    test(
      'equipment recommendations follow the selected type and specialty',
      () {
        final cardiac = equipmentRecommendationsForType('cardiac');
        final neuro = equipmentRecommendationsForType(
          'single',
          specialty: 'neuro',
        );
        final orthopaedic = equipmentRecommendationsForType(
          'single',
          specialty: 'orthopaedic',
        );
        final ivf = equipmentRecommendationsForType('ivf');

        expect(
          cardiac.map((item) => item.name),
          contains('EP Recording & 3D Mapping System'),
        );
        expect(
          neuro.map((item) => item.name),
          contains('DSA (Biplane Cath Lab)'),
        );
        expect(
          orthopaedic.map((item) => item.name),
          contains('Orthopaedic Power Tools'),
        );
        expect(
          orthopaedic.map((item) => item.name),
          isNot(contains('DSA (Biplane Cath Lab)')),
        );
        expect(
          ivf.map((item) => item.name),
          contains('IVF Lab (ICSI Workstation, Incubators, Cryo)'),
        );
      },
    );

    test('ICU bed inputs stay synchronized with census-bed distribution', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);
      final nonGdcrCensusBeds =
          container.read(planProvider).beds *
          PD.censusBedShare *
          (1 - PD.gdcrBedShare);

      notifier.setParam('icu', 24);
      final state = container.read(planProvider);
      expect(state.room.first[1], closeTo(24 / nonGdcrCensusBeds, 1e-10));
      expect(
        state.room
                .skip(1)
                .fold<double>(
                  0,
                  (sum, room) => sum + (room[1] as num).toDouble(),
                ) +
            (state.room.first[1] as num).toDouble(),
        closeTo(1, 1e-10),
      );
    });

    test(
      'workbook bed and infrastructure schedules respect type and services',
      () {
        final state = PlanState();
        final censusBeds = state.beds * PD.censusBedShare;
        final nonGdcrCensusBeds = censusBeds * (1 - PD.gdcrBedShare);
        final nonCensusBeds = state.beds - censusBeds;
        final allocatedCensus =
            censusBeds * PD.gdcrBedShare +
            state.room.fold<double>(
              0,
              (allocated, room) =>
                  allocated + nonGdcrCensusBeds * (room[1] as num).toDouble(),
            );
        final allocatedNonCensus = PD.nonCensusBedMix.fold<double>(
          0,
          (allocated, category) =>
              allocated + nonCensusBeds * (category[1] as num).toDouble(),
        );
        final ivfFacilities = PD.infrastructureForType(
          'ivf',
          beds: state.beds,
          selectedServices: state.sel,
        );
        final cardiacFacilities = PD.infrastructureForType(
          'cardiac',
          beds: state.beds,
          selectedServices: state.sel,
        );
        final cardiacWithoutCath = PD.infrastructureForType(
          'cardiac',
          beds: state.beds,
          selectedServices: {...state.sel, 'cath': false},
        );

        expect(allocatedCensus, closeTo(censusBeds, 1e-8));
        expect(allocatedNonCensus, closeTo(nonCensusBeds, 1e-8));
        expect(ivfFacilities.map((row) => row[0]), contains('Ultrasound'));
        expect(
          ivfFacilities.map((row) => row[0]),
          isNot(contains('Major operating rooms')),
        );
        expect(cardiacFacilities.map((row) => row[0]), contains('Cath labs'));
        expect(
          cardiacWithoutCath.map((row) => row[0]),
          isNot(contains('Cath labs')),
        );
      },
    );

    test('every editable catalogue table accepts updates', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);
      const edits = <(String, int, int)>[
        ('opd', 0, 2),
        ('room', 0, 2),
        ('diag', 0, 3),
        ('otc', 0, 2),
        ('staff', 0, 2),
        ('eq', 0, 2),
        ('ad', 0, 1),
        ('nm', 0, 1),
        ('fr', 0, 1),
        ('lump', 0, 1),
        ('pre', 0, 1),
        ('ott', 0, 2),
      ];

      for (final (table, row, column) in edits) {
        notifier.setCell(table, row, column, 123.45);
        expect(container.read(planProvider), isNotNull, reason: table);
        expect(
          container.read(planResultProvider).total.isFinite,
          isTrue,
          reason: table,
        );
      }
    });

    test(
      'capex, revenue, and utilization sensitivity scenarios are dynamic',
      () {
        final state = PlanState();
        final base = M.withSens(state, 1, 1, 1);
        final lowerOccupancy = M.withSens(state, 0.8, 1, 1);
        final higherCapex = M.withSens(state, 1, 1, 1.2);
        final higherTariff = M.withSens(state, 1, 1.1, 1);

        expect(lowerOccupancy.R[4]['T']!, lessThan(base.R[4]['T']!));
        expect(higherCapex.total, greaterThan(base.total));
        expect(higherTariff.R[4]['T']!, greaterThan(base.R[4]['T']!));
        expect(higherTariff.C[4]['T']!, greaterThan(base.C[4]['T']!));
      },
    );

    test('zero bed and zero floor-area edge cases do not crash', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(planProvider.notifier);
      notifier.setParam('beds', 0);
      notifier.setParam('apb', 0);
      notifier.setParam('gc', 0);
      notifier.setParam('sqtr', 0);

      final model = container.read(planResultProvider);
      expect(model.area, 0);
      expect(model.ldPlot, 0);
      expect(model.ldFn, greaterThanOrEqualTo(1));
      expect(model.total.isFinite, isTrue);
    });
  });

  testWidgets('all nine plan tabs render their feature sections', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: CreateHospitalPlanPage())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(NestedScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    const sections = [
      'Project configuration',
      'Revenue projections (₹ lakh)',
      'Staff & salary (per month)',
      'Cost of project',
      'Projected profit & loss',
      'Term loan assumptions',
      'Depreciation by asset class',
      'Debt service coverage',
      'Detailed Project Report',
    ];

    for (var index = 0; index < sections.length; index++) {
      final tab = find.byKey(ValueKey('hospital-plan-tab-$index'));
      await tester.ensureVisible(tab);
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(
        find.textContaining(sections[index]),
        findsWidgets,
        reason: 'Plan tab $index should render its section',
      );
    }
  });

  testWidgets('hospital type search updates the service profile', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: CreateHospitalPlanPage())),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(NestedScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();

    final typeField = find.byKey(const ValueKey('hospital-type-search'));
    await tester.ensureVisible(typeField);
    await tester.enterText(typeField, 'IVF');
    await tester.pumpAndSettle();
    await tester.tap(find.text('IVF').last);
    await tester.pumpAndSettle();

    expect(find.text('Clinical service profile · IVF'), findsOneWidget);
    expect(find.text('Fertility assessment'), findsOneWidget);
    expect(find.text('Emergency & trauma'), findsNothing);
    expect(find.textContaining('IVF ·'), findsOneWidget);
    expect(find.text('Services by hospital type'), findsOneWidget);
    expect(find.text('Advanced medical equipment'), findsOneWidget);
    expect(find.text('Assumptions and planning inputs'), findsOneWidget);

    await tester.ensureVisible(typeField);
    await tester.enterText(typeField, 'Single Specialty');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Single Specialty').last);
    await tester.pumpAndSettle();

    final specialtySelector = find.byKey(
      const ValueKey('single-specialty-selector'),
    );
    await tester.ensureVisible(specialtySelector);
    await tester.tap(specialtySelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Neuro').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Clinical service profile · Single Specialty · Neuro'),
      findsOneWidget,
    );
    expect(find.text('Neuro-intervention'), findsOneWidget);
    final equipmentSearch = find.byKey(
      const ValueKey('equipment-search-field'),
    );
    await tester.ensureVisible(equipmentSearch);
    await tester.enterText(equipmentSearch, 'DSA');
    await tester.pumpAndSettle();
    expect(find.text('DSA (Biplane Cath Lab)'), findsOneWidget);

    final surgeryAssumptions = tester.getTopLeft(
      find.text('Surgery volume and tariff assumptions'),
    );
    final finalOperationalAssumptions = tester.getTopLeft(
      find.text('Operational assumptions — final inputs'),
    );
    expect(finalOperationalAssumptions.dy, greaterThan(surgeryAssumptions.dy));
    expect(find.text('Working days OP / daycare per year'), findsOneWidget);
    expect(find.text('Surgery days / year'), findsOneWidget);
  });
}
