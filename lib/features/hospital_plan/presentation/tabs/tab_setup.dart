import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/plan_provider.dart';
import '../../domain/plan_data.dart';
import '../plan_widgets.dart';

class TabSetup extends ConsumerWidget {
  const TabSetup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(planProvider);
    final n = ref.read(planProvider.notifier);

    Widget pf(String label, String key, double val) =>
        PField(label: label, value: val, onChanged: (v) => n.setParam(key, v));

    final inputDecoration = InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFDBE4E7)),
      ),
    );

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
      child: PlanCard(
        children: [
          // ── Project configuration ──────────────────────────────────────
          const SecHead('Project configuration'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 240,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Project name',
                        style: TextStyle(fontSize: 11, color: Color(0xFF5D7078))),
                    const SizedBox(height: 3),
                    TextFormField(
                      initialValue: s.projectName,
                      style: const TextStyle(fontSize: 13),
                      decoration: inputDecoration,
                      onChanged: n.setProjectName,
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 180,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('City (cost index, land norms)',
                        style: TextStyle(fontSize: 11, color: Color(0xFF5D7078))),
                    const SizedBox(height: 3),
                    DropdownButtonFormField<int>(
                      initialValue: s.cityIdx,
                      isDense: true,
                      isExpanded: true,
                      decoration: inputDecoration,
                      items: PD.cities
                          .asMap()
                          .entries
                          .map((e) => DropdownMenuItem(
                                value: e.key,
                                child: Text(e.value[0] as String,
                                    style: const TextStyle(fontSize: 13)),
                              ))
                          .toList(),
                      onChanged: (i) { if (i != null) n.setCity(i); },
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Hospital type',
                        style: TextStyle(fontSize: 11, color: Color(0xFF5D7078))),
                    const SizedBox(height: 3),
                    DropdownButtonFormField<String>(
                      initialValue: s.hospitalType,
                      isDense: true,
                      isExpanded: true,
                      decoration: inputDecoration,
                      items: PD.hospitalTypes
                          .map((t) => DropdownMenuItem(
                                value: t[0],
                                child: Text(t[1],
                                    style: const TextStyle(fontSize: 13)),
                              ))
                          .toList(),
                      onChanged: (v) { if (v != null) n.setHospitalType(v); },
                    ),
                  ],
                ),
              ),
            ],
          ),

          // ── Advanced services ──────────────────────────────────────────
          const SecHead('Services'),
          _ServicesWidget(),
          const SizedBox(height: 12),
          const SecHead('Advanced equipment'),
          _AdvancedEquipmentWidget(),

          // ── Project & area ─────────────────────────────────────────────
          const SecHead('Project & area'),
          Wrap(spacing: 12, runSpacing: 12, children: [
            pf('Beds', 'beds', s.beds),
            pf('ICU beds', 'icu', s.icu),
            pf('Carpet area sq ft / bed', 'apb', s.apb),
          ]),

          const SecHead('Assumptions and financial inputs'),
          Wrap(spacing: 12, runSpacing: 12, children: [
            pf('Gestation (months)', 'gest', s.gest),
            pf('OPD days / year', 'opdd', s.opdd),
            pf('Surgery days / year', 'surgd', s.surgd),
            pf('IP / bed days / year', 'bedd', s.bedd),
            pf('Average length of stay (days)', 'alos', s.alos),
            pf('Census bed share %', 'bor', s.bor),
            pf('GDCR share of census beds %', 'gdcrShare', s.gdcrShare),
            pf('GDCR tariff as % of regular tariff', 'gdcrRate', s.gdcrRate),
          ]),

          // ── Land norms ─────────────────────────────────────────────────
          const SecHead('Land norms (auto-load per city, editable)'),
          Wrap(spacing: 12, runSpacing: 12, children: [
            pf('Permissible FSI / FAR', 'fsi', s.fsi),
            pf('Premium FSI / FAR', 'premiumFsi', s.premiumFsi),
            InputDecorator(
              decoration: inputDecoration.copyWith(labelText: 'Total FSI / FAR'),
              child: Text('${fL(s.totalFsi, d: 2)} = ${fL(s.fsi, d: 2)} + ${fL(s.premiumFsi, d: 2)}', style: const TextStyle(fontSize: 13)),
            ),
            pf('Ground coverage %', 'gc', s.gc),
            pf('Max height (m)', 'hgt', s.hgt),
            pf('Floor-to-floor (m)', 'fh', s.fh),
            pf('Land rate ₹/sq ft', 'lrate', s.lrate),
            pf('Land override ₹ lakh (0=auto, -1=exclude)', 'landov', s.landov),
          ]),

          // ── Finance & tax ──────────────────────────────────────────────
          const SecHead('Finance & tax'),
          Wrap(spacing: 12, runSpacing: 12, children: [
            pf('Promoter %', 'prom', s.prom),
            pf('Term loan interest %', 'irc', s.irc),
            pf('WC interest %', 'irw', s.irw),
            pf('Loan tenure (yrs)', 'ten', s.ten),
            pf('Moratorium (yrs)', 'mor', s.mor),
            pf('Tax rate %', 'tax', s.tax),
            pf('Revenue inflation %/yr', 'infl', s.infl),
            pf('Salary inflation %/yr', 'sinfl', s.sinfl),
          ]),

          // ── Depreciation ───────────────────────────────────────────────
          const SecHead('Depreciation (WDV, income-tax rates %)'),
          Wrap(spacing: 12, runSpacing: 12, children: [
            pf('Medical', 'dMed', s.dMed),
            pf('Non-medical', 'dNm', s.dNm),
            pf('Vehicles', 'dVeh', s.dVeh),
            pf('Building', 'dBld', s.dBld),
            pf('Furniture', 'dFur', s.dFur),
          ]),

          // ── Building rates ─────────────────────────────────────────────
          const SecHead('Building rates (× city index)', apiDriven: true),
          Wrap(spacing: 12, runSpacing: 12, children: [
            pf('RCC ₹/sq ft', 'r1', s.r1),
            pf('Interiors ₹/sq ft', 'r2', s.r2),
            pf('Electrical ₹/sq ft', 'r3', s.r3),
            pf('Plumbing ₹/sq ft', 'r4', s.r4),
            pf('HVAC sq ft/TR', 'sqtr', s.sqtr),
            pf('HVAC ₹/TR', 'trr', s.trr),
            pf('Lift ₹ lakh/unit', 'lift', s.lift),
            pf('Landscaping ₹/sq ft', 'lsr', s.lsr),
            pf('Contingency %', 'contp', s.contp),
            pf('Consultant fees %', 'consp', s.consp),
          ]),

          // ── Revenue drivers ────────────────────────────────────────────
          const SecHead('Revenue drivers', apiDriven: true),
          Wrap(spacing: 12, runSpacing: 12, children: [
            pf('Pharmacy ₹/IPD pt/day', 'phin', s.phin),
            pf('% OPD buying pharmacy', 'phop', s.phop),
            pf('Pharmacy ₹/OPD pt', 'phor', s.phor),
            pf('Canteen ₹/footfall', 'cant', s.cant),
            pf('Ambulance trips/day', 'trips', s.trips),
            pf('₹/ambulance trip', 'trate', s.trate),
            pf('Ambulances (normal)', 'v1', s.v1),
            pf('Ambulances (cardiac)', 'v2', s.v2),
            pf('Two-wheelers', 'v3', s.v3),
            pf('Furniture GST %', 'gst', s.gst),
            pf('Furniture contingency %', 'fcont', s.fcont),
          ]),

          // ── Cost ratios ────────────────────────────────────────────────
          const SecHead('Cost ratios (% of revenue)', apiDriven: true),
          Wrap(spacing: 12, runSpacing: 12, children: [
            pf('Pharmacy cost %', 'cPh', s.cPh),
            pf('OPD cost %', 'cOpd', s.cOpd),
            pf('Surgery cost %', 'cOt', s.cOt),
            pf('Diagnostics cost %', 'cDg', s.cDg),
            pf('Other income cost %', 'cOth', s.cOth),
            pf('Bed cost %', 'cBed', s.cBed),
            pf('Power & utilities %', 'pwr', s.pwr),
            pf('Repairs %', 'rm', s.rm),
            pf('IT %', 'it', s.it),
            pf('Printing %', 'pr', s.pr),
            pf('Travel %', 'tr', s.tr),
            pf('Marketing %', 'mk', s.mk),
            pf('Staff food %', 'fd', s.fd),
            pf('Insurance %', 'ins', s.ins),
            pf('Contingency margin %', 'cont', s.cont),
            pf('Staffing % of full strength', 'stf', s.stf),
            pf('Working funds % of cash opex', 'wfp', s.wfp),
            pf('Consumables stock %', 'stk', s.stk),
          ]),

          // ── Capacity utilisation ───────────────────────────────────────
          const SecHead('Capacity utilisation % per year'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (int i = 0; i < 10; i++)
                PField(
                  label: 'Year ${i + 1}',
                  value: s.util[i],
                  onChanged: (v) => n.setUtil(i, v),
                ),
            ],
          ),

          // ── OT categories ──────────────────────────────────────────────
          const SecHead('OT categories', apiDriven: true),
          Consumer(
            builder: (_, ref, __) {
              final st = ref.watch(planProvider);
              return EditTable(
                headers: const [
                  'OT type', 'Count', 'Equip ₹L/OT', 'Furn ₹L/OT', 'Fit-out ₹L/OT',
                ],
                rows: st.ott,
                editCols: const {1, 2, 3, 4},
                onChanged: (r, c, v) =>
                    ref.read(planProvider.notifier).setCell('ott', r, c, v),
                table: 'ott',
                onAdd: () => ref.read(planProvider.notifier).addRow('ott'),
                onRemove: (r) =>
                    ref.read(planProvider.notifier).removeRow('ott', r),
                onTextChanged: (r, c, v) =>
                    ref.read(planProvider.notifier).setTextCell('ott', r, c, v),
                textCols: const {0},
                removableFrom: PD.ott.length,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ServicesWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(planProvider);
    final services = PD.serviceGroups[s.hospitalType] ?? const <String>[];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Clinical service profile · ${PD.hospitalTypes.firstWhere((t) => t[0] == s.hospitalType)[1]}', style: const TextStyle(fontSize: 12, color: Color(0xFF5D7078))),
      Wrap(spacing: 6, runSpacing: 2, children: services.map((service) => Chip(label: Text(service, style: const TextStyle(fontSize: 11)))).toList()),
    ]);
  }
}

class _AdvancedEquipmentWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(planProvider);
    final n = ref.read(planProvider.notifier);
    final equipment = PD.serviceEquipment[s.hospitalType] ?? const <String>[];
    const svcs = [
      ['mri', 'MRI'], ['ct', 'CT Scan'], ['cath', 'Cath Lab'],
      ['pet', 'PET-CT'], ['linac', 'LINAC'],
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 6, runSpacing: 2, children: equipment.map((item) => Chip(label: Text(item, style: const TextStyle(fontSize: 11)))).toList()),
      const Divider(height: 12),
      ...svcs.map((sv) {
        final k = sv[0];
        final label = sv[1];
        final r = PD.serviceRestriction(k, hospitalType: s.hospitalType, beds: s.beds);
        final allowed = r == null;
        return Opacity(
          opacity: allowed ? 1.0 : 0.55,
          child: CheckboxListTile(
            dense: true,
            value: allowed && (s.sel[k] ?? false),
            onChanged: allowed ? (v) => n.setService(k, v ?? false) : null,
            title: Text(label, style: const TextStyle(fontSize: 13)),
            subtitle: Text(
              allowed ? '✅ Allowed' : '🚫 $r',
              style: TextStyle(
                fontSize: 11,
                color: allowed ? const Color(0xFF1A7F4B) : const Color(0xFFB45309),
              ),
            ),
          ),
        );
      }),
    ]);
  }
}
