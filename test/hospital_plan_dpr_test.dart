import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospitalmanagement/features/hospital_plan/domain/plan_engine.dart';
import 'package:hospitalmanagement/features/hospital_plan/domain/plan_state.dart';
import 'package:hospitalmanagement/features/hospital_plan/presentation/dpr_pdf_builder.dart';
import 'package:hospitalmanagement/features/hospital_plan/presentation/dpr_report_data.dart';
import 'package:hospitalmanagement/features/hospital_plan/presentation/dpr_report_tab.dart';

void main() {
  group('DPR report', () {
    test('report sections reflect the current plan and projections', () {
      final state = PlanState(projectName: 'Northside Hospital', beds: 80);
      final model = M(state);
      final sections = buildDprReportSections(state, model);
      final summary = sections.first;
      final profile = sections.firstWhere(
        (section) => section.title == 'Project profile and site planning',
      );
      final projections = sections.firstWhere(
        (section) => section.title == 'Projected profit and loss (INR lakh)',
      );

      expect(
        summary.rows.any(
          (row) => row[0] == 'Project name' && row[1] == 'Northside Hospital',
        ),
        isTrue,
      );
      expect(
        profile.rows.any((row) => row[0] == 'Hospital beds' && row[1] == '80'),
        isTrue,
      );
      expect(projections.headers, hasLength(11));
      for (final section in sections) {
        expect(
          section.rows.every((row) => row.length == section.headers.length),
          isTrue,
          reason: section.title,
        );
      }
      final yearOneRevenue = projections.rows
          .firstWhere((row) => row[0] == 'Total revenue')[1]
          .replaceAll(',', '');
      expect(double.parse(yearOneRevenue), closeTo(model.R.first['T']!, 0.01));
    });

    test('builds a valid PDF report from the current model', () async {
      final state = PlanState(projectName: 'PDF Test Hospital');
      final bytes = await buildDprPdf(
        state,
        M(state),
        generatedAt: DateTime(2026, 11, 30),
      );

      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
      expect(bytes.length, greaterThan(10000));
    });

    testWidgets('report tab shows the live report and PDF action', (
      tester,
    ) async {
      final state = PlanState(projectName: 'Live Report Hospital');
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DprReportTab(state: state, model: M(state)),
          ),
        ),
      );

      expect(find.text('Detailed Project Report'), findsOneWidget);
      expect(find.text('Save / print PDF'), findsOneWidget);
      expect(find.text('Live Report Hospital'), findsWidgets);
    });
  });
}
