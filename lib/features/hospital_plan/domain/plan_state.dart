import 'plan_data.dart';

class PlanState {
  PlanState({
    this.projectName = 'Sunrise Multi Specialty Hospital',
    this.cityIdx = 1,
    this.hospitalType = 'multi',
    this.specialty = 'orthopaedic',
    this.beds = 120,
    this.icu = 19.3752,
    this.apb = 600,
    this.gest = 18,
    this.opdd = 300,
    this.surgd = 300,
    this.bedd = 365,
    this.alos = 4,
    this.bor = 77.8877887788779,
    this.gdcrShare = 10,
    this.gdcrRate = 30,
    this.fsi = 4,
    this.premiumFsi = 0,
    this.gc = 50,
    this.hgt = 45,
    this.fh = 3.6,
    this.lrate = 8000,
    this.landov = -1,
    this.prom = 30,
    this.irc = 12,
    this.irw = 12,
    this.ten = 10,
    this.mor = 1,
    this.tax = 25,
    this.infl = 3.23,
    this.sinfl = 5.5,
    this.dMed = 10,
    this.dNm = 10,
    this.dVeh = 25.89,
    this.dBld = 1.6666666666666667,
    this.dFur = 8.333333333333334,
    this.r1 = 2700,
    this.r2 = 2200,
    this.r3 = 400,
    this.r4 = 400,
    this.sqtr = 250,
    this.trr = 42000,
    this.lift = 8,
    this.lsr = 200,
    this.contp = 1,
    this.consp = 5,
    this.phin = 1500,
    this.phop = 50,
    this.phor = 500,
    this.cant = 20,
    this.trips = 2,
    this.trate = 1200,
    this.v1 = 0,
    this.v2 = 0,
    this.v3 = 0,
    this.gst = 18,
    this.fcont = 5,
    this.cPh = 70,
    this.cOpd = 60,
    this.cOt = 33,
    this.cDg = 50,
    this.cOth = 30,
    this.cBed = 10,
    this.pwr = 2,
    this.rm = 2,
    this.it = 1,
    this.pr = 1,
    this.tr = 1,
    this.mk = 3,
    this.fd = 0.5,
    this.ins = 1,
    this.cont = 0.5,
    this.stf = 75,
    this.wfp = 10,
    this.stk = 10,
    List<double>? util,
    Map<String, bool>? sel,
    Set<String>? selectedServices,
    Set<String>? deselectedEquipment,
    List<List<dynamic>>? opd,
    List<List<dynamic>>? room,
    List<List<dynamic>>? diag,
    List<List<dynamic>>? otc,
    List<List<dynamic>>? staff,
    List<List<dynamic>>? eq,
    List<List<dynamic>>? ad,
    List<List<dynamic>>? nm,
    List<List<dynamic>>? fr,
    List<List<dynamic>>? lump,
    List<List<dynamic>>? pre,
    List<List<dynamic>>? ott,
  }) : util = util ?? List<double>.from(PD.utilDefaults),
       sel = sel ?? {
         'mri': true,
         'ct': true,
         'cath': true,
         'pet': false,
         'linac': false,
         'brachy': false,
         'robot': false,
         'urologyLaser': false,
         'harmonic': false,
       },
       selectedServices = selectedServices ?? const {},
       deselectedEquipment = deselectedEquipment ?? const {},
       opd = opd ?? PD.opd.map((r) => List<dynamic>.from(r)).toList(),
       room = room ?? PD.room.map((r) => List<dynamic>.from(r)).toList(),
       diag = diag ?? PD.diag.map((r) => List<dynamic>.from(r)).toList(),
       otc = otc ?? PD.otc.map((r) => List<dynamic>.from(r)).toList(),
       staff = staff ?? PD.staff.map((r) => List<dynamic>.from(r)).toList(),
       eq = eq ?? PD.eq.map((r) => List<dynamic>.from(r)).toList(),
       ad = ad ?? PD.ad.map((r) => List<dynamic>.from(r)).toList(),
       nm = nm ?? PD.nm.map((r) => List<dynamic>.from(r)).toList(),
       fr = fr ?? PD.fr.map((r) => List<dynamic>.from(r)).toList(),
       lump = lump ?? PD.lump.map((r) => List<dynamic>.from(r)).toList(),
       pre = pre ?? PD.pre.map((r) => List<dynamic>.from(r)).toList(),
       ott = ott ?? PD.ott.map((r) => List<dynamic>.from(r)).toList();

  final String projectName, hospitalType, specialty;
  final int cityIdx;
  final double beds, icu, apb, gest, opdd, surgd, bedd, alos, bor,
      gdcrShare, gdcrRate;
  final double fsi, premiumFsi, gc, hgt, fh, lrate, landov;
  double get permissibleFsi => fsi;
  double get totalFsi => permissibleFsi + premiumFsi;
  final double prom, irc, irw, ten, mor, tax, infl, sinfl;
  final double dMed, dNm, dVeh, dBld, dFur;
  final double r1, r2, r3, r4, sqtr, trr, lift, lsr, contp, consp;
  final double phin, phop, phor, cant, trips, trate, v1, v2, v3, gst, fcont;
  final double cPh, cOpd, cOt, cDg, cOth, cBed;
  final double pwr, rm, it, pr, tr, mk, fd, ins, cont, stf, wfp, stk;
  final List<double> util;
  final Map<String, bool> sel;
  /// Services the user has toggled ON for this hospital plan.
  /// Empty by default — nothing is pre-selected.
  final Set<String> selectedServices;
  /// Equipment keys the user has manually unchecked. Key: "dept|item|group".
  final Set<String> deselectedEquipment;
  final List<List<dynamic>> opd, room, diag, otc, staff, eq, ad, nm, fr,
      lump, pre, ott;

  /// Equipment groups derived from currently selected services.
  Set<String> get activeEquipmentGroups =>
      PD.equipmentGroupsForServices(selectedServices);

  Map<String, dynamic> toMap() => {
    'projectName': projectName,
    'cityIdx': cityIdx,
    'hospitalType': hospitalType,
    'specialty': specialty,
    'beds': beds,
    'icu': icu,
    'apb': apb,
    'gest': gest,
    'opdd': opdd,
    'surgd': surgd,
    'bedd': bedd,
    'alos': alos,
    'bor': bor,
    'gdcrShare': gdcrShare,
    'gdcrRate': gdcrRate,
    'permissibleFsi': permissibleFsi,
    'fsi': fsi,
    'premiumFsi': premiumFsi,
    'gc': gc,
    'hgt': hgt,
    'fh': fh,
    'lrate': lrate,
    'landov': landov,
    'prom': prom,
    'irc': irc,
    'irw': irw,
    'ten': ten,
    'mor': mor,
    'tax': tax,
    'infl': infl,
    'sinfl': sinfl,
    'dMed': dMed,
    'dNm': dNm,
    'dVeh': dVeh,
    'dBld': dBld,
    'dFur': dFur,
    'r1': r1,
    'r2': r2,
    'r3': r3,
    'r4': r4,
    'sqtr': sqtr,
    'trr': trr,
    'lift': lift,
    'lsr': lsr,
    'contp': contp,
    'consp': consp,
    'phin': phin,
    'phop': phop,
    'phor': phor,
    'cant': cant,
    'trips': trips,
    'trate': trate,
    'v1': v1,
    'v2': v2,
    'v3': v3,
    'gst': gst,
    'fcont': fcont,
    'cPh': cPh,
    'cOpd': cOpd,
    'cOt': cOt,
    'cDg': cDg,
    'cOth': cOth,
    'cBed': cBed,
    'pwr': pwr,
    'rm': rm,
    'it': it,
    'pr': pr,
    'tr': tr,
    'mk': mk,
    'fd': fd,
    'ins': ins,
    'cont': cont,
    'stf': stf,
    'wfp': wfp,
    'stk': stk,
    'util': util,
    'sel': sel,
    'selectedServices': selectedServices.toList(),
    'deselectedEquipment': deselectedEquipment.toList(),
    'opd': opd,
    'room': room,
    'diag': diag,
    'otc': otc,
    'staff': staff.map((row) {
      final savedRow = List<dynamic>.from(row);
      if (savedRow.length == 3) savedRow.add(0);
      if (savedRow.length == 4) savedRow.add(96.0);
      return savedRow;
    }).toList(),
    'eq': eq,
    'ad': ad,
    'nm': nm,
    'fr': fr,
    'lump': lump,
    'pre': pre,
    'ott': ott,
  };

  factory PlanState.fromMap(Map<String, dynamic> map) {
    final defaults = PlanState();
    double number(String key, double fallback) =>
        (map[key] as num?)?.toDouble() ?? fallback;
    List<List<dynamic>> rows(String key, List<List<dynamic>> fallback) {
      final value = map[key];
      if (value is! List) {
        return fallback.map((row) => List<dynamic>.from(row)).toList();
      }
      final parsed = value
          .whereType<List>()
          .map((row) =>
              row.map((cell) => cell is num ? cell.toDouble() : cell).toList())
          .toList();
      if (key == 'eq' &&
          parsed.isNotEmpty &&
          parsed.first.length > 1 &&
          parsed.first[1] != PD.eq.first[1]) {
        return fallback.map((row) => List<dynamic>.from(row)).toList();
      }
      if (key == 'fr' &&
          parsed.isNotEmpty &&
          (parsed.first.length < 6 ||
              parsed.first.first != PD.fr.first.first)) {
        return fallback.map((row) => List<dynamic>.from(row)).toList();
      }
      if (key == 'nm' &&
          parsed.isNotEmpty &&
          parsed.first.first == 'Nurse Call Consol') {
        return [
          ...fallback.map((row) => List<dynamic>.from(row)),
          ...parsed.skip(8).map((row) => List<dynamic>.from(row)),
        ];
      }
      if (key == 'pre' &&
          parsed.isNotEmpty &&
          parsed.first.first == 'Deposits & approvals') {
        return [
          ...fallback.map((row) => List<dynamic>.from(row)),
          ...parsed.skip(4).map((row) => List<dynamic>.from(row)),
        ];
      }
      if (key == 'ad' && parsed.length > 1 && parsed[1][0] != PD.ad[1][0]) {
        return [
          ...fallback.map((row) => List<dynamic>.from(row)),
          ...parsed.skip(7).map((row) => List<dynamic>.from(row)),
        ];
      }
      if (key == 'staff') {
        for (final row in parsed) {
          if (row.length == 3) {
            row..add(0)..add(100.0);
          } else if (row.length == 4) {
            row.add(100.0);
          }
        }
      }
      if (parsed.length < fallback.length) {
        parsed.addAll(
          fallback.skip(parsed.length).map((row) => List<dynamic>.from(row)),
        );
      }
      if (key == 'opd') {
        for (final row in parsed) {
          if (row.isNotEmpty &&
              row.first == 'Repeat visits (extra)' &&
              row.length == 3) {
            row.add(0.15);
          }
        }
      }
      return parsed;
    }

    final rawUtil = map['util'];
    final rawSel = map['sel'];
    // Support both old key name and new key name
    final rawSvc = map['selectedServices'] ?? map['selectedOptionalServices'];
    return PlanState(
      projectName: map['projectName'] as String? ?? defaults.projectName,
      cityIdx: ((map['cityIdx'] as num?)?.toInt() ?? defaults.cityIdx)
          .clamp(0, 7)
          .toInt(),
      hospitalType:
          PD.hospitalTypes.any((t) => t[0] == map['hospitalType'])
          ? map['hospitalType'] as String
          : defaults.hospitalType,
      specialty:
          PD.singleSpecialties.any((t) => t[0] == map['specialty'])
          ? map['specialty'] as String
          : defaults.specialty,
      beds: number('beds', defaults.beds),
      icu: number('icu', defaults.icu),
      apb: number('apb', defaults.apb),
      gest: number('gest', defaults.gest),
      opdd: number('opdd', defaults.opdd),
      surgd: number('surgd', defaults.surgd),
      bedd: number('bedd', defaults.bedd),
      alos: number('alos', defaults.alos),
      bor: number('bor', defaults.bor),
      gdcrShare: number('gdcrShare', defaults.gdcrShare),
      gdcrRate: number('gdcrRate', defaults.gdcrRate),
      fsi: number('permissibleFsi', number('fsi', defaults.fsi)),
      premiumFsi: number('premiumFsi', defaults.premiumFsi),
      gc: number('gc', defaults.gc),
      hgt: number('hgt', defaults.hgt),
      fh: number('fh', defaults.fh),
      lrate: number('lrate', defaults.lrate),
      landov: number('landov', defaults.landov),
      prom: number('prom', defaults.prom),
      irc: number('irc', defaults.irc),
      irw: number('irw', defaults.irw),
      ten: number('ten', defaults.ten),
      mor: number('mor', defaults.mor),
      tax: number('tax', defaults.tax),
      infl: number('infl', defaults.infl),
      sinfl: number('sinfl', defaults.sinfl),
      dMed: number('dMed', defaults.dMed),
      dNm: number('dNm', defaults.dNm),
      dVeh: number('dVeh', defaults.dVeh),
      dBld: number('dBld', defaults.dBld),
      dFur: number('dFur', defaults.dFur),
      r1: number('r1', defaults.r1),
      r2: number('r2', defaults.r2),
      r3: number('r3', defaults.r3),
      r4: number('r4', defaults.r4),
      sqtr: number('sqtr', defaults.sqtr),
      trr: number('trr', defaults.trr),
      lift: number('lift', defaults.lift),
      lsr: number('lsr', defaults.lsr),
      contp: number('contp', defaults.contp),
      consp: number('consp', defaults.consp),
      phin: number('phin', defaults.phin),
      phop: number('phop', defaults.phop),
      phor: number('phor', defaults.phor),
      cant: number('cant', defaults.cant),
      trips: number('trips', defaults.trips),
      trate: number('trate', defaults.trate),
      v1: number('v1', defaults.v1),
      v2: number('v2', defaults.v2),
      v3: number('v3', defaults.v3),
      gst: number('gst', defaults.gst),
      fcont: number('fcont', defaults.fcont),
      cPh: number('cPh', defaults.cPh),
      cOpd: number('cOpd', defaults.cOpd),
      cOt: number('cOt', defaults.cOt),
      cDg: number('cDg', defaults.cDg),
      cOth: number('cOth', defaults.cOth),
      cBed: number('cBed', defaults.cBed),
      pwr: number('pwr', defaults.pwr),
      rm: number('rm', defaults.rm),
      it: number('it', defaults.it),
      pr: number('pr', defaults.pr),
      tr: number('tr', defaults.tr),
      mk: number('mk', defaults.mk),
      fd: number('fd', defaults.fd),
      ins: number('ins', defaults.ins),
      cont: number('cont', defaults.cont),
      stf: number('stf', defaults.stf),
      wfp: number('wfp', defaults.wfp),
      stk: number('stk', defaults.stk),
      util: rawUtil is List
          ? rawUtil.map((v) => (v as num).toDouble()).toList()
          : defaults.util,
      sel: rawSel is Map
          ? rawSel.map((k, v) => MapEntry(k.toString(), v == true))
          : defaults.sel,
      selectedServices: rawSvc is List
          ? rawSvc.map((e) => e.toString()).toSet()
          : defaults.selectedServices,
      deselectedEquipment: map['deselectedEquipment'] is List
          ? (map['deselectedEquipment'] as List).map((e) => e.toString()).toSet()
          : defaults.deselectedEquipment,
      opd: rows('opd', defaults.opd),
      room: rows('room', defaults.room),
      diag: rows('diag', defaults.diag),
      otc: rows('otc', defaults.otc),
      staff: rows('staff', defaults.staff),
      eq: rows('eq', defaults.eq),
      ad: rows('ad', defaults.ad),
      nm: rows('nm', defaults.nm),
      fr: rows('fr', defaults.fr),
      lump: rows('lump', defaults.lump),
      pre: rows('pre', defaults.pre),
      ott: rows('ott', defaults.ott),
    );
  }

  double get cityIndex => (PD.cities[cityIdx][1] as num).toDouble();
  String get cityName => PD.cities[cityIdx][0] as String;

  PlanState copyWith({
    String? projectName,
    String? hospitalType,
    String? specialty,
    int? cityIdx,
    double? beds,
    double? icu,
    double? apb,
    double? gest,
    double? opdd,
    double? surgd,
    double? bedd,
    double? alos,
    double? bor,
    double? gdcrShare,
    double? gdcrRate,
    double? fsi,
    double? permissibleFsi,
    double? premiumFsi,
    double? gc,
    double? hgt,
    double? fh,
    double? lrate,
    double? landov,
    double? prom,
    double? irc,
    double? irw,
    double? ten,
    double? mor,
    double? tax,
    double? infl,
    double? sinfl,
    double? dMed,
    double? dNm,
    double? dVeh,
    double? dBld,
    double? dFur,
    double? r1,
    double? r2,
    double? r3,
    double? r4,
    double? sqtr,
    double? trr,
    double? lift,
    double? lsr,
    double? contp,
    double? consp,
    double? phin,
    double? phop,
    double? phor,
    double? cant,
    double? trips,
    double? trate,
    double? v1,
    double? v2,
    double? v3,
    double? gst,
    double? fcont,
    double? cPh,
    double? cOpd,
    double? cOt,
    double? cDg,
    double? cOth,
    double? cBed,
    double? pwr,
    double? rm,
    double? it,
    double? pr,
    double? tr,
    double? mk,
    double? fd,
    double? ins,
    double? cont,
    double? stf,
    double? wfp,
    double? stk,
    List<double>? util,
    Map<String, bool>? sel,
    Set<String>? selectedServices,
    Set<String>? deselectedEquipment,
    List<List<dynamic>>? opd,
    List<List<dynamic>>? room,
    List<List<dynamic>>? diag,
    List<List<dynamic>>? otc,
    List<List<dynamic>>? staff,
    List<List<dynamic>>? eq,
    List<List<dynamic>>? ad,
    List<List<dynamic>>? nm,
    List<List<dynamic>>? fr,
    List<List<dynamic>>? lump,
    List<List<dynamic>>? pre,
    List<List<dynamic>>? ott,
  }) => PlanState(
    projectName: projectName ?? this.projectName,
    hospitalType: hospitalType ?? this.hospitalType,
    specialty: specialty ?? this.specialty,
    cityIdx: cityIdx ?? this.cityIdx,
    beds: beds ?? this.beds,
    icu: icu ?? this.icu,
    apb: apb ?? this.apb,
    gest: gest ?? this.gest,
    opdd: opdd ?? this.opdd,
    surgd: surgd ?? this.surgd,
    bedd: bedd ?? this.bedd,
    alos: alos ?? this.alos,
    bor: bor ?? this.bor,
    gdcrShare: gdcrShare ?? this.gdcrShare,
    gdcrRate: gdcrRate ?? this.gdcrRate,
    fsi: permissibleFsi ?? fsi ?? this.fsi,
    premiumFsi: premiumFsi ?? this.premiumFsi,
    gc: gc ?? this.gc,
    hgt: hgt ?? this.hgt,
    fh: fh ?? this.fh,
    lrate: lrate ?? this.lrate,
    landov: landov ?? this.landov,
    prom: prom ?? this.prom,
    irc: irc ?? this.irc,
    irw: irw ?? this.irw,
    ten: ten ?? this.ten,
    mor: mor ?? this.mor,
    tax: tax ?? this.tax,
    infl: infl ?? this.infl,
    sinfl: sinfl ?? this.sinfl,
    dMed: dMed ?? this.dMed,
    dNm: dNm ?? this.dNm,
    dVeh: dVeh ?? this.dVeh,
    dBld: dBld ?? this.dBld,
    dFur: dFur ?? this.dFur,
    r1: r1 ?? this.r1,
    r2: r2 ?? this.r2,
    r3: r3 ?? this.r3,
    r4: r4 ?? this.r4,
    sqtr: sqtr ?? this.sqtr,
    trr: trr ?? this.trr,
    lift: lift ?? this.lift,
    lsr: lsr ?? this.lsr,
    contp: contp ?? this.contp,
    consp: consp ?? this.consp,
    phin: phin ?? this.phin,
    phop: phop ?? this.phop,
    phor: phor ?? this.phor,
    cant: cant ?? this.cant,
    trips: trips ?? this.trips,
    trate: trate ?? this.trate,
    v1: v1 ?? this.v1,
    v2: v2 ?? this.v2,
    v3: v3 ?? this.v3,
    gst: gst ?? this.gst,
    fcont: fcont ?? this.fcont,
    cPh: cPh ?? this.cPh,
    cOpd: cOpd ?? this.cOpd,
    cOt: cOt ?? this.cOt,
    cDg: cDg ?? this.cDg,
    cOth: cOth ?? this.cOth,
    cBed: cBed ?? this.cBed,
    pwr: pwr ?? this.pwr,
    rm: rm ?? this.rm,
    it: it ?? this.it,
    pr: pr ?? this.pr,
    tr: tr ?? this.tr,
    mk: mk ?? this.mk,
    fd: fd ?? this.fd,
    ins: ins ?? this.ins,
    cont: cont ?? this.cont,
    stf: stf ?? this.stf,
    wfp: wfp ?? this.wfp,
    stk: stk ?? this.stk,
    util: util ?? List<double>.from(this.util),
    sel: sel ?? Map<String, bool>.from(this.sel),
    selectedServices: selectedServices ?? Set<String>.from(this.selectedServices),
    deselectedEquipment: deselectedEquipment ?? Set<String>.from(this.deselectedEquipment),
    opd: opd ?? this.opd.map((r) => List<dynamic>.from(r)).toList(),
    room: room ?? this.room.map((r) => List<dynamic>.from(r)).toList(),
    diag: diag ?? this.diag.map((r) => List<dynamic>.from(r)).toList(),
    otc: otc ?? this.otc.map((r) => List<dynamic>.from(r)).toList(),
    staff: staff ?? this.staff.map((r) => List<dynamic>.from(r)).toList(),
    eq: eq ?? this.eq.map((r) => List<dynamic>.from(r)).toList(),
    ad: ad ?? this.ad.map((r) => List<dynamic>.from(r)).toList(),
    nm: nm ?? this.nm.map((r) => List<dynamic>.from(r)).toList(),
    fr: fr ?? this.fr.map((r) => List<dynamic>.from(r)).toList(),
    lump: lump ?? this.lump.map((r) => List<dynamic>.from(r)).toList(),
    pre: pre ?? this.pre.map((r) => List<dynamic>.from(r)).toList(),
    ott: ott ?? this.ott.map((r) => List<dynamic>.from(r)).toList(),
  );
}
