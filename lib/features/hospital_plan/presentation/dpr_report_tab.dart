import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../domain/plan_engine.dart';
import '../domain/plan_state.dart';
import 'dpr_pdf_builder.dart';
import 'dpr_report_data.dart';
import 'plan_widgets.dart';

class DprReportTab extends StatefulWidget {
  const DprReportTab({required this.state, required this.model, super.key});

  final PlanState state;
  final M model;

  @override
  State<DprReportTab> createState() => _DprReportTabState();
}

class _DprReportTabState extends State<DprReportTab> {
  bool _exporting = false;

  Future<void> _exportPdf() async {
    setState(() => _exporting = true);
    try {
      final bytes = await buildDprPdf(widget.state, widget.model);
      final fileName = _fileName(widget.state.projectName);
      final printed = await Printing.layoutPdf(
        name: fileName,
        onLayout: (_) async => bytes,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            printed
                ? 'PDF report is ready to save or print.'
                : 'PDF export was cancelled.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not generate the PDF report: $error')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _fileName(String projectName) {
    final safeName = projectName
        .trim()
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return '${safeName.isEmpty ? 'Hospital_Project' : safeName}_DPR.pdf';
  }

  @override
  Widget build(BuildContext context) {
    final sections = buildDprReportSections(widget.state, widget.model);
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
      child: PlanCard(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              const Text(
                'Detailed Project Report',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              FilledButton.icon(
                onPressed: _exporting ? null : _exportPdf,
                icon: _exporting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.picture_as_pdf_outlined),
                label: Text(
                  _exporting ? 'Preparing PDF...' : 'Save / print PDF',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'This report is generated from the current plan inputs and recalculated financial model. Update the assumptions in the other tabs, then export the latest draft.',
            style: TextStyle(fontSize: 12, color: Color(0xFF5D7078)),
          ),
          for (final section in sections) ...[
            SecHead(section.title),
            FinTable(headers: section.headers, rows: section.rows),
            if (section.note != null)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  section.note!,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF5D7078),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
