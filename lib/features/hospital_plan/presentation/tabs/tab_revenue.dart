import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/plan_provider.dart';
import '../plan_widgets.dart';

class TabRevenue extends ConsumerWidget {
  const TabRevenue({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final model = ref.watch(planResultProvider);
    const streams = <(String, String)>[
      ('Room', 'Inpatient rooms'),
      ('OPD', 'OPD consultations'),
      ('Diag', 'Diagnostics'),
      ('OT', 'Surgery'),
      ('Pharm', 'Pharmacy'),
      ('Other', 'Other operating revenue'),
    ];

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
      child: PlanCard(
        children: [
          const TipBanner(
            'Revenue is recalculated from the capacity, patient-volume, room-mix, and tariff assumptions at the end of the Setup tab.',
          ),
          const SecHead('Revenue projections (₹ lakh)'),
          FinTable(
            headers: const [
              'Revenue stream',
              'Full-capacity annual',
              'Year 1',
              'Year 5',
              'Year 10',
            ],
            rows: [
              for (final (key, label) in streams)
                [
                  label,
                  fL(model.th[key] ?? 0),
                  fL(model.R[0][key] ?? 0),
                  fL(model.R[4][key] ?? 0),
                  fL(model.R[9][key] ?? 0),
                ],
            ],
            totals: [
              'Total revenue',
              fL(
                streams.fold<double>(
                  0,
                  (total, stream) => total + (model.th[stream.$1] ?? 0),
                ),
              ),
              fL(model.R[0]['T']!),
              fL(model.R[4]['T']!),
              fL(model.R[9]['T']!),
            ],
          ),
        ],
      ),
    );
  }
}
