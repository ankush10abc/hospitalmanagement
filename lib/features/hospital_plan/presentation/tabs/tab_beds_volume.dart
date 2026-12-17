import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/plan_provider.dart';
import '../../domain/plan_data.dart';
import '../plan_widgets.dart';

/// Mirrors the "Beds Distribution" and "Volume" sheets from the Surat Excel.
class TabBedsVolume extends ConsumerWidget {
  const TabBedsVolume({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(planProvider);
    final b = s.beds;

    // ── Bed counts (Beds Distribution sheet formulas) ──────────────────────
    // Census Beds = 78% of total  (row: 'Census Beds', col D = 0.78)
    final censusBeds    = b * PD.censusBedShare;          // 93.6 @ 120
    // Non-census Beds = 22% of total  (row: 'Non census Beds', col D = 0.22)
    final nonCensusBeds = b * (1 - PD.censusBedShare);   // 26.4 @ 120
    // GDCR Beds = 10% of census  (row: 'GDCR Beds', col D = 0.10)
    final gdcrBeds      = censusBeds * PD.gdcrBedShare;   //  9.36 @ 120
    // Non-GDCR Beds = 90% of census  (row: 'Non GDCR beds', col D = 0.90)
    final nonGdcrBeds   = censusBeds * (1 - PD.gdcrBedShare); // 84.24 @ 120

    // Census bed mix — % of non-GDCR census beds
    final icuBeds     = nonGdcrBeds * 0.23;  // 19.3752
    final hduBeds     = nonGdcrBeds * 0.04;  //  3.3696
    final nicuBeds    = nonGdcrBeds * 0.03;  //  2.5272
    final generalBeds = nonGdcrBeds * 0.21;  // 17.6904
    final twinBeds    = nonGdcrBeds * 0.28;  // 23.5872
    final singleBeds  = nonGdcrBeds * 0.19;  // 16.0056
    final bmtBeds     = nonGdcrBeds * 0.00;  //  0.0000
    final vipBeds     = nonGdcrBeds * 0.02;  //  1.6848

    // ICU sub-breakdown — % of ICU beds
    final micuBeds  = icuBeds * 0.40;  //  7.7501
    final sicuBeds  = icuBeds * 0.43;  //  8.3313
    final picuBeds  = icuBeds * 0.12;  //  2.3250
    final txIcuBeds = icuBeds * 0.05;  //  0.9688
    final burnBeds  = icuBeds * 0.00;  //  0.0000

    // The workbook's available non-census capacity is total beds less occupied
    // census beds (E46 = E16 - E43). Its non-census operating mix is then
    // calculated from overall occupancy (H48 = H3 * E48, etc.). At 120 beds
    // and the workbook's baseline 32% occupancy this is 26.4 available beds,
    // split by the percentages below.
    final availableNonCensusBeds = b -
        (nonGdcrBeds * s.bor / 100 + gdcrBeds * s.gdcrShare / 100);
    final nonCensusUsageScale = b * s.bor / 100;
    final daycareBeds  = nonCensusUsageScale * 0.20;
    final chemoBeds    = nonCensusUsageScale * 0.12;
    final dialysisBeds = nonCensusUsageScale * 0.10;
    final erBeds       = nonCensusUsageScale * 0.16;
    final recoveryBeds = nonCensusUsageScale * 0.34;
    final ldrBeds      = nonCensusUsageScale * 0.08;
    final nonCensusUsedBeds = daycareBeds + chemoBeds + dialysisBeds +
        erBeds + recoveryBeds + ldrBeds;

    // OPD scale factor (Volume sheet scales linearly with beds)
    final scale = b / 120.0;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
      child: PlanCard(
        children: [
          // ── BEDS DISTRIBUTION ────────────────────────────────────────────
          const SecHead('Beds Distribution'),
          const TipBanner(
            'Source: Surat Excel — "Beds Distribution" sheet. '
            'Census = 78%, Non-census = 22%, GDCR = 10% of census. '
            'All percentages are exact from the workbook.',
          ),

          // Top-level summary
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Kpi('Total beds',              _f(b)),
              _Kpi('Census beds (78%)',        _f(censusBeds)),
              _Kpi('Non-census beds (22%)',    _f(nonCensusBeds)),
              _Kpi('GDCR beds (10% of census)',_f(gdcrBeds)),
              _Kpi('Non-GDCR beds (90% of census)', _f(nonGdcrBeds)),
            ],
          ),
          const SizedBox(height: 12),

          // Census bed mix
          const SecHead('Census Bed Mix — Non-GDCR (% of 84.24 beds @ 120)'),
          FinTable(
            headers: const ['Bed category', '% of non-GDCR census', 'Beds'],
            rows: [
              ["ICU's (total)", '23%', _f(icuBeds)],
              ['HDU',           '4%',  _f(hduBeds)],
              ['NICU',          '3%',  _f(nicuBeds)],
              ['General Ward',  '21%', _f(generalBeds)],
              ['Twin Sharing',  '28%', _f(twinBeds)],
              ['Single Rooms',  '19%', _f(singleBeds)],
              ['BMT Rooms',     '0%',  _f(bmtBeds)],
              ['VIP / Suite',   '2%',  _f(vipBeds)],
            ],
            totals: ['Total non-GDCR census', '100%', _f(nonGdcrBeds)],
          ),
          const SizedBox(height: 8),

          // ICU sub-breakdown
          const SecHead("ICU Sub-Breakdown (% of ICU beds)"),
          FinTable(
            headers: const ['ICU type', '% of ICU', 'Beds'],
            rows: [
              ['MICU',           '40%', _f(micuBeds)],
              ['SICU',           '43%', _f(sicuBeds)],
              ['PICU',           '12%', _f(picuBeds)],
              ['Transplant ICU', '5%',  _f(txIcuBeds)],
              ['Burn ICU',       '0%',  _f(burnBeds)],
            ],
            totals: ["Total ICU's", '100%', _f(icuBeds)],
          ),
          const SizedBox(height: 8),

          // GDCR beds
          const SecHead('GDCR Census Beds'),
          FinTable(
            headers: const ['Category', '% of census', 'Beds'],
            rows: [
              ['GDCR beds', '10%', _f(gdcrBeds)],
            ],
          ),
          const SizedBox(height: 8),

          // Non-census beds
          SecHead('Non-Census Beds Breakup (${_f(availableNonCensusBeds)} available beds)'),
          TipBanner(
            'Available capacity follows the workbook formula: total beds less occupied census beds. '
            'Operating bed counts follow total occupancy and the workbook category shares.',
          ),
          FinTable(
            headers: const ['Bed / facility type', '% of non-census', 'Beds'],
            rows: [
              ['Day care beds (surgery & procedures)', '20%', _f(daycareBeds)],
              ['Chemotherapy beds',                    '12%', _f(chemoBeds)],
              ['Dialysis beds',                        '10%', _f(dialysisBeds)],
              ['ER / Trauma triage beds',              '16%', _f(erBeds)],
              ['Recovery beds (OT, Cath Lab, Endoscopy)', '34%', _f(recoveryBeds)],
              ['Labour / Delivery (LDR)',              '8%',  _f(ldrBeds)],
            ],
            totals: ['Workbook non-census occupied beds', '100%', _f(nonCensusUsedBeds)],
          ),
          const SizedBox(height: 8),

          // Full summary
          const SecHead('Complete Bed Summary'),
          FinTable(
            headers: const ['Category', 'Beds', '% of total'],
            rows: [
              ['Census beds',                _f(censusBeds),    _p(censusBeds, b)],
              ['  Non-GDCR census',          _f(nonGdcrBeds),   _p(nonGdcrBeds, b)],
              ["    ICU's",                  _f(icuBeds),       _p(icuBeds, b)],
              ['      MICU',                 _f(micuBeds),      _p(micuBeds, b)],
              ['      SICU',                 _f(sicuBeds),      _p(sicuBeds, b)],
              ['      PICU',                 _f(picuBeds),      _p(picuBeds, b)],
              ['      Transplant ICU',       _f(txIcuBeds),     _p(txIcuBeds, b)],
              ['    HDU',                    _f(hduBeds),       _p(hduBeds, b)],
              ['    NICU',                   _f(nicuBeds),      _p(nicuBeds, b)],
              ['    General Ward',           _f(generalBeds),   _p(generalBeds, b)],
              ['    Twin Sharing',           _f(twinBeds),      _p(twinBeds, b)],
              ['    Single Rooms',           _f(singleBeds),    _p(singleBeds, b)],
              ['    VIP / Suite',            _f(vipBeds),       _p(vipBeds, b)],
              ['  GDCR census',              _f(gdcrBeds),      _p(gdcrBeds, b)],
              ['Non-census capacity',        _f(availableNonCensusBeds), _p(availableNonCensusBeds, b)],
              ['  Day care',                 _f(daycareBeds),   _p(daycareBeds, b)],
              ['  Chemotherapy',             _f(chemoBeds),     _p(chemoBeds, b)],
              ['  Dialysis',                 _f(dialysisBeds),  _p(dialysisBeds, b)],
              ['  ER / Trauma triage',       _f(erBeds),        _p(erBeds, b)],
              ['  Recovery',                 _f(recoveryBeds),  _p(recoveryBeds, b)],
              ['  Labour / Delivery (LDR)',  _f(ldrBeds),       _p(ldrBeds, b)],
            ],
            totals: ['Total beds', _f(b), '100%'],
          ),

          // ── VOLUME ───────────────────────────────────────────────────────
          const SecHead('Volume — OPD Daily Patient Mix'),
          const TipBanner(
            'Source: Surat Excel — "Volume" sheet, col D "Current Year". '
            'Total = 145.86 patients/day at 120 beds (full capacity). '
            'Scales linearly with bed count.',
          ),
          _OpdTable(scale: scale),

          const SecHead('Volume — Daily Diagnostics'),
          const TipBanner(
            'Source: Surat Excel — "Volume" sheet, "Daily diagnostics" section. '
            'Year-1 (2030) values at 120 beds.',
          ),
          _DiagTable(scale: scale),

          const SecHead('Volume — Key Operating Assumptions'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Kpi('Working days OPD / daycare', '${s.opdd.toStringAsFixed(0)} days/yr'),
              _Kpi('Working days IP',             '${s.bedd.toStringAsFixed(0)} days/yr'),
              _Kpi('Avg length of stay',          '${s.alos.toStringAsFixed(0)} days'),
              _Kpi('Baseline bed occupancy',      '${s.bor.toStringAsFixed(1)}%'),
              _Kpi('GDCR bed share',              '${s.gdcrShare.toStringAsFixed(0)}%'),
              _Kpi('GDCR tariff vs regular',      '${s.gdcrRate.toStringAsFixed(0)}%'),
              _Kpi('Repeat OP consultations',     '30% of total OPD'),
              _Kpi('Surgeries per major OT/day',  '3'),
              _Kpi('Surgeries per daycare OT/day','5'),
              _Kpi('Procedures per cath lab/day', '10'),
              _Kpi('Patients per dialysis machine/day', '3'),
              _Kpi('Daycare volumes per bed/day', '1.2'),
              _Kpi('Chemo volumes per bed/day',   '1.5'),
            ],
          ),
        ],
      ),
    );
  }

  static String _f(double v) => v.toStringAsFixed(1);
  static String _p(double v, double t) =>
      t > 0 ? '${(v / t * 100).toStringAsFixed(1)}%' : '0%';
}

// ── OPD volume table ──────────────────────────────────────────────────────────
class _OpdTable extends StatelessWidget {
  const _OpdTable({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    const rows = PD.suratOpdVolume;
    // total full-capacity patients/day at 120 beds
    final totalBase = rows.fold<double>(0, (s, r) => s + (r[3] as double));

    return FinTable(
      headers: const [
        'No.',
        'Specialty',
        '% share',
        'Patients/day @120 beds',
        'Patients/day (this plan)',
      ],
      rows: rows.map((r) {
        final pct  = r[0] as double;
        final base = r[3] as double;
        return [
          r[1].toString(),
          r[2].toString(),
          pct > 0 ? '${(pct * 100).toStringAsFixed(0)}%' : '—',
          base.toStringAsFixed(2),
          (base * scale).toStringAsFixed(2),
        ];
      }).toList(),
      totals: [
        '',
        'Total OPD',
        '100%',
        totalBase.toStringAsFixed(2),
        (totalBase * scale).toStringAsFixed(2),
      ],
    );
  }
}

// ── Diagnostics volume table ──────────────────────────────────────────────────
class _DiagTable extends StatelessWidget {
  const _DiagTable({required this.scale});
  final double scale;

  @override
  Widget build(BuildContext context) {
    const rows = PD.suratDiagVolume;
    return FinTable(
      headers: const [
        'No.',
        'Diagnostic',
        'YOY growth',
        'Daily vol @120 beds (Yr 1)',
        'Daily vol (this plan)',
      ],
      rows: rows.map((r) {
        final base = r[2] as double;
        final yoy  = r[3] as double;
        return [
          r[0].toString(),
          r[1].toString(),
          '${(yoy * 100).toStringAsFixed(0)}%',
          base.toStringAsFixed(2),
          (base * scale).toStringAsFixed(2),
        ];
      }).toList(),
    );
  }
}

// ── Small KPI chip ────────────────────────────────────────────────────────────
class _Kpi extends StatelessWidget {
  const _Kpi(this.label, this.value);
  final String label, value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4F8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFDBE4E7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: Color(0xFF5D7078))),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF17262B))),
          ],
        ),
      );
}
