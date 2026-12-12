import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/plan_provider.dart';
import '../../domain/hospital_type_equipment.dart';
import '../../domain/plan_data.dart';
import '../../domain/plan_engine.dart';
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
                    const Text(
                      'Project name',
                      style: TextStyle(fontSize: 11, color: Color(0xFF5D7078)),
                    ),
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
                    const Text(
                      'City (cost index, land norms)',
                      style: TextStyle(fontSize: 11, color: Color(0xFF5D7078)),
                    ),
                    const SizedBox(height: 3),
                    DropdownButtonFormField<int>(
                      initialValue: s.cityIdx,
                      isDense: true,
                      isExpanded: true,
                      decoration: inputDecoration,
                      items: PD.cities
                          .asMap()
                          .entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(
                                e.value[0] as String,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (i) {
                        if (i != null) n.setCity(i);
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 200,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hospital type',
                      style: TextStyle(fontSize: 11, color: Color(0xFF5D7078)),
                    ),
                    const SizedBox(height: 3),
                    Autocomplete<String>(
                      initialValue: TextEditingValue(
                        text: PD.hospitalTypeName(s.hospitalType),
                      ),
                      optionsBuilder: (value) {
                        final query = value.text.trim().toLowerCase();
                        return PD.hospitalTypes
                            .map((type) => type[1])
                            .where(
                              (name) => name.toLowerCase().contains(query),
                            );
                      },
                      onSelected: (name) {
                        final type = PD.hospitalTypes.firstWhere(
                          (type) => type[1] == name,
                        );
                        n.setHospitalType(type[0]);
                      },
                      fieldViewBuilder:
                          (context, controller, focusNode, onFieldSubmitted) =>
                              TextFormField(
                                key: const ValueKey('hospital-type-search'),
                                controller: controller,
                                focusNode: focusNode,
                                style: const TextStyle(fontSize: 13),
                                decoration: inputDecoration.copyWith(
                                  hintText: 'Search hospital type',
                                  suffixIcon: const Icon(
                                    Icons.search,
                                    size: 18,
                                  ),
                                ),
                                onFieldSubmitted: (_) => onFieldSubmitted(),
                              ),
                    ),
                  ],
                ),
              ),
              if (s.hospitalType == 'single')
                SizedBox(
                  width: 200,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Single-specialty focus',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF5D7078),
                        ),
                      ),
                      const SizedBox(height: 3),
                      DropdownButtonFormField<String>(
                        key: const ValueKey('single-specialty-selector'),
                        initialValue: s.specialty,
                        isDense: true,
                        isExpanded: true,
                        decoration: inputDecoration,
                        items: PD.singleSpecialties
                            .map(
                              (specialty) => DropdownMenuItem(
                                value: specialty[0],
                                child: Text(
                                  specialty[1],
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (specialty) {
                          if (specialty != null) {
                            n.setHospitalSpecialty(specialty);
                          }
                        },
                      ),
                    ],
                  ),
                ),
            ],
          ),

          // ── Type-specific services and equipment ───────────────────────
          const SecHead('Step 1 · Select hospital services'),
          _ServicesWidget(),
          const SizedBox(height: 12),
          const SecHead('Step 2 · Medical equipment (from workbook)'),
          _AdvancedEquipmentWidget(),

          const SecHead('Assumptions and planning inputs'),
          const SecHead('Project capacity and area'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              pf('Beds', 'beds', s.beds),
              pf('ICU beds', 'icu', s.icu),
              pf('Superstructure BUA (sq ft / bed)', 'apb', s.apb),
            ],
          ),

          // ── Land norms ─────────────────────────────────────────────────
          const SecHead('Land norms (auto-load per city, editable)'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              pf('Permissible FSI / FAR', 'permissibleFsi', s.permissibleFsi),
              pf('Premium FSI / FAR', 'premiumFsi', s.premiumFsi),
              InputDecorator(
                decoration: inputDecoration.copyWith(
                  labelText: 'Total FSI / FAR',
                  helperText: 'Permissible FSI / FAR + Premium FSI / FAR',
                ),
                child: Text(
                  '${fL(s.totalFsi, d: 2)} = ${fL(s.permissibleFsi, d: 2)} + ${fL(s.premiumFsi, d: 2)}',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              pf('Ground coverage %', 'gc', s.gc),
              pf('Max height (m)', 'hgt', s.hgt),
              pf('Floor-to-floor (m)', 'fh', s.fh),
              pf('Land rate ₹/sq ft', 'lrate', s.lrate),
              pf(
                'Land override ₹ lakh (0=auto, -1=exclude)',
                'landov',
                s.landov,
              ),
            ],
          ),

          // ── Financial inputs ──────────────────────────────────────────
          const SecHead('Finance and tax assumptions'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              pf('Promoter %', 'prom', s.prom),
              pf('Term loan interest %', 'irc', s.irc),
              pf('WC interest %', 'irw', s.irw),
              pf('Loan tenure (yrs)', 'ten', s.ten),
              pf('Moratorium (yrs)', 'mor', s.mor),
              pf('Tax rate %', 'tax', s.tax),
              pf('Revenue inflation %/yr', 'infl', s.infl),
              pf('Salary inflation %/yr', 'sinfl', s.sinfl),
            ],
          ),

          const SecHead('Depreciation assumptions (WDV rates %)'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              pf('Medical', 'dMed', s.dMed),
              pf('Non-medical', 'dNm', s.dNm),
              pf('Vehicles', 'dVeh', s.dVeh),
              pf('Building', 'dBld', s.dBld),
              pf('Furniture', 'dFur', s.dFur),
            ],
          ),

          const SecHead('Workbook construction rates (₹ / sq ft)'),
          FinTable(
            headers: const ['Construction item', 'Workbook rate'],
            rows: PD.workbookConstructionRates
                .map((row) => [row[0].toString(), fL(M.valueOf(row[1]), d: 2)])
                .toList(),
          ),

          // ── Revenue drivers ────────────────────────────────────────────
          const SecHead('Revenue and operating assumptions', apiDriven: true),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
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
            ],
          ),

          // ── Cost ratios ────────────────────────────────────────────────
          const SecHead(
            'Operating cost assumptions (% of revenue)',
            apiDriven: true,
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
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
            ],
          ),

          // ── Capacity utilisation ───────────────────────────────────────
          const SecHead('Annual capacity ramp-up'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (int i = 0; i < 10; i++)
                PField(
                  label: 'Year ${i + 1} occupancy %',
                  value: s.util[i],
                  onChanged: (v) => n.setUtil(i, v),
                ),
            ],
          ),

          // ── OT categories ──────────────────────────────────────────────
          const SecHead('Operating theatre assumptions', apiDriven: true),
          Consumer(
            builder: (_, ref, _) {
              final st = ref.watch(planProvider);
              return EditTable(
                headers: const [
                  'OT type',
                  'Count',
                  'Equip ₹L/OT',
                  'Furn ₹L/OT',
                  'Fit-out ₹L/OT',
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
          const SecHead('Pre-commissioning and operating-deficit assumptions'),
          Consumer(
            builder: (_, ref, _) {
              final state = ref.watch(planProvider);
              final notifier = ref.read(planProvider.notifier);
              return EditTable(
                headers: const ['Workbook cost item', '₹ lakh @120 beds'],
                rows: state.pre,
                editCols: const {1},
                onChanged: (row, column, value) =>
                    notifier.setCell('pre', row, column, value),
                table: 'pre',
                onAdd: () => notifier.addRow('pre'),
                onRemove: (row) => notifier.removeRow('pre', row),
                onTextChanged: (row, column, value) =>
                    notifier.setTextCell('pre', row, column, value),
                textCols: const {0},
                removableFrom: PD.pre.length,
              );
            },
          ),
          const SecHead('Patient volume assumptions — OPD'),
          Consumer(
            builder: (_, ref, _) {
              final state = ref.watch(planProvider);
              final notifier = ref.read(planProvider.notifier);
              return EditTable(
                headers: const ['Specialty', 'Patients/day @100 beds', 'Fee ₹'],
                rows: state.opd.map((row) => row.take(3).toList()).toList(),
                editCols: const {1, 2},
                onChanged: (row, column, value) =>
                    notifier.setCell('opd', row, column, value),
                table: 'opd',
                onAdd: () => notifier.addRow('opd'),
                onRemove: (row) => notifier.removeRow('opd', row),
                onTextChanged: (row, column, value) =>
                    notifier.setTextCell('opd', row, column, value),
                textCols: const {0},
                removableFrom: PD.opd.length,
              );
            },
          ),
          const SecHead('Patient volume assumptions — inpatient room mix'),
          Consumer(
            builder: (_, ref, _) {
              final state = ref.watch(planProvider);
              final notifier = ref.read(planProvider.notifier);
              return EditTable(
                headers: const ['Category', 'Bed share', 'Rate ₹/day'],
                rows: state.room,
                editCols: const {1, 2},
                onChanged: (row, column, value) =>
                    notifier.setCell('room', row, column, value),
                table: 'room',
                onAdd: () => notifier.addRow('room'),
                onRemove: (row) => notifier.removeRow('room', row),
                onTextChanged: (row, column, value) =>
                    notifier.setTextCell('room', row, column, value),
                textCols: const {0},
                removableFrom: PD.room.length,
              );
            },
          ),
          const SecHead('Diagnostic volume and tariff assumptions'),
          Consumer(
            builder: (_, ref, _) {
              final state = ref.watch(planProvider);
              final notifier = ref.read(planProvider.notifier);
              return EditTable(
                headers: const [
                  'Test',
                  'OPD share',
                  'IPD share',
                  'Rate IPD ₹',
                  'Rate OPD ₹',
                ],
                rows: state.diag,
                editCols: const {1, 2, 3, 4},
                onChanged: (row, column, value) =>
                    notifier.setCell('diag', row, column, value),
                table: 'diag',
                onAdd: () => notifier.addRow('diag'),
                onRemove: (row) => notifier.removeRow('diag', row),
                onTextChanged: (row, column, value) =>
                    notifier.setTextCell('diag', row, column, value),
                textCols: const {0},
                removableFrom: PD.diag.length,
              );
            },
          ),
          const SecHead('Surgery volume and tariff assumptions'),
          Consumer(
            builder: (_, ref, _) {
              final state = ref.watch(planProvider);
              final notifier = ref.read(planProvider.notifier);
              return EditTable(
                headers: const [
                  'Case type',
                  'Cases/day @100 beds',
                  'Avg ₹/case',
                ],
                rows: state.otc,
                editCols: const {1, 2},
                onChanged: (row, column, value) =>
                    notifier.setCell('otc', row, column, value),
                table: 'otc',
                onAdd: () => notifier.addRow('otc'),
                onRemove: (row) => notifier.removeRow('otc', row),
                onTextChanged: (row, column, value) =>
                    notifier.setTextCell('otc', row, column, value),
                textCols: const {0},
                removableFrom: PD.otc.length,
              );
            },
          ),
          const SecHead('Operational assumptions — final inputs'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              pf('Gestation (months)', 'gest', s.gest),
              pf('Working days OP / daycare per year', 'opdd', s.opdd),
              pf('Surgery days / year', 'surgd', s.surgd),
              pf('Working days IP per year', 'bedd', s.bedd),
              pf('Average length of stay (days)', 'alos', s.alos),
              pf('Baseline occupied census beds %', 'bor', s.bor),
              pf('GDCR share of census beds %', 'gdcrShare', s.gdcrShare),
              pf('GDCR tariff as % of regular tariff', 'gdcrRate', s.gdcrRate),
            ],
          ),
        ],
      ),
    );
  }
}

class _ServicesWidget extends ConsumerStatefulWidget {
  const _ServicesWidget();

  @override
  ConsumerState<_ServicesWidget> createState() => _ServicesWidgetState();
}

class _ServicesWidgetState extends ConsumerState<_ServicesWidget> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(planProvider);
    final n = ref.read(planProvider.notifier);
    final allItems = PD.serviceItemsForType(s.hospitalType, specialty: s.specialty);
    final query = _query.trim().toLowerCase();
    final items = query.isEmpty
        ? allItems
        : allItems.where((i) => i.name.toLowerCase().contains(query)).toList();
    final selected = s.selectedServices;
    final profile = s.hospitalType == 'single'
        ? '${PD.hospitalTypeName(s.hospitalType)} · ${PD.singleSpecialtyName(s.specialty)}'
        : PD.hospitalTypeName(s.hospitalType);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const ValueKey('service-search-field'),
          decoration: const InputDecoration(
            isDense: true,
            prefixIcon: Icon(Icons.search),
            hintText: 'Search services…',
            border: OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                '$profile · ${selected.length} of ${allItems.length} selected',
                style: const TextStyle(fontSize: 11, color: Color(0xFF5D7078)),
              ),
            ),
            if (selected.isNotEmpty)
              TextButton(
                onPressed: () {
                  for (final item in allItems) {
                    if (selected.contains(item.name)) {
                      n.toggleService(item.name);
                    }
                  }
                },
                child: const Text('Clear all', style: TextStyle(fontSize: 11)),
              ),
            TextButton(
              onPressed: () {
                for (final item in allItems) {
                  if (!selected.contains(item.name)) {
                    n.toggleService(item.name);
                  }
                }
              },
              child: const Text('Select all', style: TextStyle(fontSize: 11)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No services match your search.'),
          ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: items.map((item) {
            final isSelected = selected.contains(item.name);
            return FilterChip(
              label: Text(item.name, style: const TextStyle(fontSize: 11)),
              selected: isSelected,
              onSelected: (_) => n.toggleService(item.name),
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFFE3F2FD),
              checkmarkColor: const Color(0xFF1565C0),
              side: BorderSide(
                color: isSelected
                    ? const Color(0xFF1565C0)
                    : const Color(0xFFDBE4E7),
              ),
              avatar: isSelected
                  ? const Icon(Icons.check_circle, size: 14,
                      color: Color(0xFF1565C0))
                  : Icon(Icons.add_circle_outline, size: 14,
                      color: item.required
                          ? const Color(0xFFB45309)
                          : const Color(0xFF90A4AE)),
              showCheckmark: false,
              tooltip: item.required ? 'Recommended for this type' : 'Optional',
            );
          }).toList(),
        ),
        const SizedBox(height: 4),
        const Text(
          '🟠 Recommended for this hospital type   ⚪ Optional add-on',
          style: TextStyle(fontSize: 10, color: Color(0xFF90A4AE)),
        ),
      ],
    );
  }
}

class _AdvancedEquipmentWidget extends ConsumerStatefulWidget {
  const _AdvancedEquipmentWidget();

  @override
  ConsumerState<_AdvancedEquipmentWidget> createState() =>
      _AdvancedEquipmentWidgetState();
}

class _AdvancedEquipmentWidgetState
    extends ConsumerState<_AdvancedEquipmentWidget> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(planProvider);
    final n = ref.read(planProvider.notifier);
    final query = _query.trim().toLowerCase();

    // Filter raw equipment (s.eq has group tag at index 5) by selected services
    final activeGroups = s.activeEquipmentGroups;
    final hasSelections = s.selectedServices.isNotEmpty;
    final filteredEq = hasSelections
        ? s.eq.where((row) {
            if (row.length < 6) return false;
            return activeGroups.contains(row[5].toString());
          }).toList()
        : <List<dynamic>>[];
    final equipment = query.isEmpty
        ? filteredEq
        : filteredEq.where((row) =>
            row[0].toString().toLowerCase().contains(query) ||
            row[1].toString().toLowerCase().contains(query)).toList();

    // Advanced priced equipment checkboxes
    final options = PD.advancedEquipment.asMap().entries.where((entry) {
      final item = s.ad[entry.key][0].toString();
      return query.isEmpty ||
          item.toLowerCase().contains(query) ||
          entry.value[0].toString().toLowerCase().contains(query);
    });

    // Type-specific recommendations
    final recommendations = equipmentRecommendationsForType(
      s.hospitalType,
      specialty: s.specialty,
    ).where((item) =>
        query.isEmpty ||
        item.name.toLowerCase().contains(query) ||
        (item.specification?.toLowerCase().contains(query) ?? false) ||
        (item.license?.toLowerCase().contains(query) ?? false)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const ValueKey('equipment-search-field'),
          decoration: const InputDecoration(
            isDense: true,
            prefixIcon: Icon(Icons.search),
            hintText: 'Search equipment by name or department',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 6),

        // ── Medical equipment from Surat xlsx filtered by selected services ──
        if (!hasSelections)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Select services above to see the corresponding medical equipment from the workbook.',
              style: TextStyle(fontSize: 12, color: Color(0xFF5D7078)),
            ),
          )
        else ...[
          Text(
            '${s.hospitalType == 'single' ? '${PD.hospitalTypeName(s.hospitalType)} · ${PD.singleSpecialtyName(s.specialty)}' : PD.hospitalTypeName(s.hospitalType)}'  
            ' · ${equipment.length} equipment items for ${s.selectedServices.length} selected services',
            style: const TextStyle(fontSize: 12, color: Color(0xFF5D7078)),
          ),
          const SizedBox(height: 4),
          if (equipment.isEmpty && query.isNotEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('No equipment matches this search.'),
            ),
          ...equipment.take(50).map((row) => Material(
            color: Colors.white,
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Container(
                width: 6,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF1565C0),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              title: Text(row[1].toString(),
                  style: const TextStyle(fontSize: 12)),
              subtitle: Text(row[0].toString(),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF5D7078))),
              trailing: Text(
                'Qty: ${M.valueOf(row[4]).toStringAsFixed(0)}  ·  ₹${M.valueOf(row[2]).toStringAsFixed(2)}L',
                style: const TextStyle(fontSize: 11),
              ),
            ),
          )),
          if (equipment.length > 50)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                'Showing 50 of ${equipment.length}. Refine search to narrow.',
                style: const TextStyle(fontSize: 11, color: Color(0xFF5D7078)),
              ),
            ),
        ],

        const Divider(height: 16),
        // ── Advanced priced equipment (MRI, CT, Cath Lab etc.) ────────────
        const Text('Advanced / high-value equipment',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        ...options.map((entry) {
          final index = entry.key;
          final key = entry.value[0];
          final department = entry.value[1];
          final label = s.ad[index][0].toString();
          final restriction = PD.serviceRestriction(
            key,
            hospitalType: s.hospitalType,
            beds: s.beds,
            specialty: s.specialty,
          );
          final allowed = restriction == null;
          return Opacity(
            opacity: allowed ? 1.0 : 0.55,
            child: CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: allowed && (s.sel[key] ?? false),
              onChanged: allowed
                  ? (value) => n.setService(key, value ?? false)
                  : null,
              title: Text(label, style: const TextStyle(fontSize: 13)),
              subtitle: Text(
                allowed
                    ? '$department · ₹${M.valueOf(s.ad[index][1]).toStringAsFixed(2)} lakh'
                    : restriction,
                style: TextStyle(
                  fontSize: 11,
                  color: allowed
                      ? const Color(0xFF1A7F4B)
                      : const Color(0xFFB45309),
                ),
              ),
            ),
          );
        }),

        const Divider(height: 16),
        // ── Type-specific equipment recommendations ───────────────────────
        const Text('Type-specific equipment recommendations',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Text(
            'Required and optional items for this hospital type. '
            'CAPEX includes only items with rates in the priced schedule above.',
            style: TextStyle(fontSize: 11, color: Color(0xFF5D7078)),
          ),
        ),
        if (recommendations.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No equipment recommendations match this search.'),
          ),
        ...recommendations.take(40).map((item) => ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            item.required ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 16,
            color: item.required
                ? const Color(0xFF1A7F4B)
                : const Color(0xFF90A4AE),
          ),
          title: Text(item.name, style: const TextStyle(fontSize: 12)),
          subtitle: Text(
            [
              item.required ? 'Required' : 'Optional',
              if (item.specification != null) item.specification!,
              if (item.license != null) '${item.license} licence',
            ].join(' · '),
            style: TextStyle(
              fontSize: 11,
              color: item.required
                  ? const Color(0xFF1A7F4B)
                  : const Color(0xFF90A4AE),
            ),
          ),
        )),
        if (recommendations.length > 40)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              'Showing 40 of ${recommendations.length}.',
              style: const TextStyle(fontSize: 11, color: Color(0xFF5D7078)),
            ),
          ),
      ],
    );
  }
}
