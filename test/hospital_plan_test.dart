import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospitalmanagement/features/hospital_plan/data/plan_provider.dart';
import 'package:hospitalmanagement/features/hospital_plan/domain/plan_engine.dart';
import 'package:hospitalmanagement/features/hospital_plan/domain/plan_state.dart';
import 'package:hospitalmanagement/features/hospital_plan/presentation/create_hospital_plan_page.dart';

void main() {
  group('hospital plan calculations', () {
    test('defaults produce complete ten-year financial projections', () {
      final state = PlanState();
      final model = M(state);

      expect(state.beds, 60);
      expect(state.apb, 200);
      expect(state.util, [24, 34, 45, 50, 55, 60, 65, 70, 75, 80]);
      expect(model.area, 12000);
      expect(model.R, hasLength(10));
      expect(model.C, hasLength(10));
      expect(model.ds, hasLength(10));
      expect(model.bep, hasLength(10));
      expect(model.total, greaterThan(0));
      expect(model.WC.first, greaterThan(0));
      expect(model.Q, isNotEmpty);
      expect(model.tx.first, 0);
      expect(model.th['OPD'], closeTo(137.43, 1e-8));
      expect(model.med, closeTo(225.936, 1e-8));
      expect(model.nmT, closeTo(25.908, 1e-8));
      expect(model.veh, closeTo(13.25, 1e-8));
      expect(model.furn, closeTo(48.96567648, 1e-8));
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
              model.iW[year],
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
      expect(larger.area, 40000);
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
      notifier.setCell('fr', 0, 1, 200000);
      expect(
        container.read(planResultProvider).total,
        greaterThan(initialCapex),
      );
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
      expect(mumbai.land, greaterThan(initial.land));

      notifier.setParam('prom', 30);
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
            .any((row) => row[1] == 'PET CT'),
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
            .any((row) => row[1] == 'PET CT'),
        isFalse,
      );

      notifier.setService('mri', true);
      expect(container.read(planProvider).sel['mri'], isFalse);
    });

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

    const sections = [
      'Project configuration',
      'OPD revenue',
      'Staff & salary (per month)',
      'Cost of project',
      'Projected profit & loss',
      'Term loan assumptions',
      'Depreciation by asset class',
      'Debt service coverage',
      'Auto-generated DPR draft',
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
}
