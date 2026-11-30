import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/plan_data.dart';
import '../domain/plan_engine.dart';
import '../domain/plan_state.dart';
import 'dpr_report_data.dart';

Future<Uint8List> buildDprPdf(
  PlanState state,
  M model, {
  DateTime? generatedAt,
}) async {
  final document = pw.Document();
  final sections = buildDprReportSections(state, model);
  final date = generatedAt ?? DateTime.now();
  final dateLabel =
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
  final hospitalType = _hospitalTypeName(state.hospitalType);

  document.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(34),
      build: (context) => pw.Container(
        decoration: pw.BoxDecoration(
          color: PdfColor.fromInt(0xFF12313D),
          borderRadius: pw.BorderRadius.circular(14),
        ),
        padding: const pw.EdgeInsets.all(48),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'HOSPITAL PROJECT REPORT',
                  style: pw.TextStyle(
                    color: PdfColor.fromInt(0xFF91D5CF),
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 1.4,
                  ),
                ),
                pw.Text(
                  'DRAFT',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'DETAILED PROJECT REPORT',
                  style: pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 30,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  state.projectName.trim().isEmpty
                      ? 'Hospital development proposal'
                      : state.projectName.trim(),
                  style: pw.TextStyle(
                    color: PdfColor.fromInt(0xFFBFE9E5),
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  '$hospitalType  |  ${state.cityName}  |  '
                  '${state.beds.toStringAsFixed(0)} beds',
                  style: const pw.TextStyle(
                    color: PdfColors.white,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Estimated project cost',
                      style: const pw.TextStyle(
                        color: PdfColor.fromInt(0xFFB7C9CD),
                        fontSize: 10,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'INR ${(model.total / 100).toStringAsFixed(2)} crore',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.Text(
                  'Prepared $dateLabel  |  Planning and financing draft',
                  style: const pw.TextStyle(
                    color: PdfColor.fromInt(0xFFB7C9CD),
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.fromLTRB(32, 46, 32, 42),
      maxPages: 100,
      header: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 8),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(color: PdfColor.fromInt(0xFFD8E2E5)),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              state.projectName.trim().isEmpty
                  ? 'Hospital project'
                  : state.projectName.trim(),
              style: pw.TextStyle(
                color: PdfColor.fromInt(0xFF12313D),
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              'DETAILED PROJECT REPORT  |  DRAFT',
              style: const pw.TextStyle(
                color: PdfColor.fromInt(0xFF5C7077),
                fontSize: 8,
              ),
            ),
          ],
        ),
      ),
      footer: (context) => pw.Container(
        padding: const pw.EdgeInsets.only(top: 8),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(color: PdfColor.fromInt(0xFFD8E2E5)),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Generated $dateLabel. Validate all assumptions before financing.',
              style: const pw.TextStyle(
                color: PdfColor.fromInt(0xFF5C7077),
                fontSize: 8,
              ),
            ),
            pw.Text(
              'Page ${context.pageNumber}',
              style: const pw.TextStyle(
                color: PdfColor.fromInt(0xFF5C7077),
                fontSize: 8,
              ),
            ),
          ],
        ),
      ),
      build: (context) => [
        for (final section in sections) ..._sectionWidgets(section),
      ],
    ),
  );

  return document.save();
}

List<pw.Widget> _sectionWidgets(DprReportSection section) => [
  pw.Container(
    width: double.infinity,
    margin: const pw.EdgeInsets.only(top: 12, bottom: 6),
    padding: const pw.EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: pw.BoxDecoration(
      color: PdfColor.fromInt(0xFFE7F3F2),
      border: pw.Border(
        left: pw.BorderSide(color: PdfColor.fromInt(0xFF0B7A75), width: 3),
      ),
    ),
    child: pw.Text(
      section.title,
      style: pw.TextStyle(
        color: PdfColor.fromInt(0xFF12313D),
        fontSize: 11,
        fontWeight: pw.FontWeight.bold,
      ),
    ),
  ),
  _table(section.headers, section.rows),
  if (section.note != null && section.note!.isNotEmpty)
    pw.Padding(
      padding: const pw.EdgeInsets.only(top: 4, bottom: 3),
      child: pw.Text(
        section.note!,
        style: const pw.TextStyle(
          color: PdfColor.fromInt(0xFF5C7077),
          fontSize: 7.5,
        ),
      ),
    ),
];

pw.Widget _table(List<String> headers, List<List<String>> rows) {
  final columnWidths = <int, pw.TableColumnWidth>{
    for (var index = 0; index < headers.length; index++)
      index: pw.FlexColumnWidth(index == 0 ? 2 : 1),
  };
  if (headers.length == 5 &&
      (headers[1] == 'Equipment' || headers[1] == 'Item')) {
    columnWidths[1] = const pw.FlexColumnWidth(2.5);
  }

  pw.TableRow tableRow(
    List<String> cells, {
    bool header = false,
    bool shaded = false,
  }) => pw.TableRow(
    decoration: header
        ? pw.BoxDecoration(color: PdfColor.fromInt(0xFF12313D))
        : shaded
        ? pw.BoxDecoration(color: PdfColor.fromInt(0xFFF4F7F8))
        : null,
    children: [
      for (var index = 0; index < headers.length; index++)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          child: pw.Text(
            index < cells.length ? cells[index] : '',
            textAlign: index == 0 ? pw.TextAlign.left : pw.TextAlign.right,
            style: pw.TextStyle(
              color: header ? PdfColors.white : PdfColor.fromInt(0xFF263940),
              fontSize: headers.length > 8 ? 6.5 : 7.5,
              fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ),
    ],
  );

  return pw.Table(
    columnWidths: columnWidths,
    border: pw.TableBorder(
      horizontalInside: const pw.BorderSide(
        color: PdfColor.fromInt(0xFFD8E2E5),
        width: 0.35,
      ),
      bottom: const pw.BorderSide(
        color: PdfColor.fromInt(0xFFD8E2E5),
        width: 0.5,
      ),
    ),
    children: [
      tableRow(headers, header: true),
      for (var index = 0; index < rows.length; index++)
        tableRow(rows[index], shaded: index.isEven),
    ],
  );
}

String _hospitalTypeName(String typeKey) => PD.hospitalTypes.firstWhere(
  (type) => type[0] == typeKey,
  orElse: () => [typeKey, 'Hospital'],
)[1];
