// Exact port of the D, HD, SP, CN data from Platform.html
class PD {
  // OPD: [specialty, patients/day @100beds, fee ₹, optional volume factor]
  static const opd = [
    ['General Medicine', 52.0, 300.0],
    ['Cardiology', 5.0, 500.0],
    ['Obs & Gynaecology', 29.0, 500.0],
    ['General Surgery', 19.0, 500.0],
    ['Orthopaedic', 26.0, 500.0],
    ['Neurology', 5.0, 500.0],
    ['Oncology', 8.0, 500.0],
    ['Urology / Nephrology', 5.0, 500.0],
    ['ENT', 13.0, 500.0],
    ['Gastroenterology', 10.0, 500.0],
    ['Repeat visits (extra)', 25.0, 200.0, 0.15],
  ];

  // Room: [category, bed share, rate ₹/day]
  static const room = [
    ['ICU', 0.23, 4500.0],
    ['HDU', 0.04, 3500.0],
    ['NICU', 0.03, 4500.0],
    ['General Ward', 0.21, 800.0],
    ['Twin Sharing', 0.28, 1800.0],
    ['Single Room', 0.19, 2500.0],
    ['VIP / Suite', 0.02, 3800.0],
  ];

  // Diag: [test, opd share, ipd share, rate ipd ₹, rate opd ₹]
  static const diag = [
    ['Pathology', 0.20, 0.32, 1000.0, 650.0],
    ['X-ray', 0.12, 0.22, 400.0, 350.0],
    ['Sonography', 0.07, 0.15, 1000.0, 900.0],
    ['CT Scan', 0.0, 0.0, 0.0, 0.0],
    ['MRI', 0.0, 0.0, 0.0, 0.0],
    ['ECG', 0.10, 0.20, 200.0, 200.0],
    ['2D Echo', 0.04, 0.02, 1300.0, 1200.0],
    ['TMT', 0.05, 0.03, 1000.0, 800.0],
  ];

  // OTC: [case type, cases/day @100beds, avg ₹/case]
  static const otc = [
    ['Ortho major', 1.0, 45000.0],
    ['Ortho minor', 1.0, 16000.0],
    ['Onco major', 1.0, 55000.0],
    ['Onco minor', 1.0, 25000.0],
    ['Uro major', 1.0, 24000.0],
    ['Uro minor', 1.0, 15000.0],
    ['Labour OT / C-section', 1.0, 18000.0],
    ['Normal delivery', 2.0, 12000.0],
    ['ENT', 1.0, 12000.0],
    ['Gen surgery major', 1.5, 20000.0],
    ['Gen surgery minor', 2.0, 8000.0],
    ['Laparoscopy', 2.0, 32000.0],
    ['Emergency / trauma minor', 1.0, 5000.0],
  ];

  // Staff: [designation, qty @96beds, salary ₹/mo, scales(1=yes)]
  static const staff = [
    ['Pathologist', 0.0, 200000.0, 0],
    ['Radiologist / Sonologist', 0.0, 250000.0, 0],
    ['Senior Surgeon', 1.0, 180000.0, 0],
    ['JR Doctors (Consultants)', 0.0, 40000.0, 0],
    ['Sr. Resident', 1.0, 120000.0, 0],
    ['RMO (Non-MBBS)', 6.0, 40000.0, 1],
    ['Casualty medical officer', 0.0, 25000.0, 1],
    ['Dietician', 0.0, 20000.0, 0],
    ['Nursing Superintendent', 1.0, 30000.0, 0],
    ['Nurses (OT + ward + ICU)', 62.0, 12000.0, 1],
    ['CSSD technician', 0.0, 15000.0, 1],
    ['Lab & Blood bank technician', 2.0, 15000.0, 1],
    ['X-ray technician', 2.0, 15000.0, 1],
    ['Dental X-ray technician', 0.0, 12000.0, 1],
    ['Dialysis technician', 1.0, 20000.0, 0],
    ['OT technicians', 4.0, 18000.0, 1],
    ['CAO', 0.0, 80000.0, 0],
    ['Operations manager', 1.0, 40000.0, 0],
    ['Executive operations', 2.0, 18000.0, 1],
    ['Front office executive', 2.0, 15000.0, 1],
    ['Admission & billing executive', 5.0, 15000.0, 1],
    ['Pharmacists', 2.0, 18000.0, 1],
    ['Supervisor / facility manager', 1.0, 18000.0, 0],
    ['Drivers', 2.0, 15000.0, 0],
    ['Security guards', 2.0, 12000.0, 1],
    ['Housekeeping (ward boys, cleaners)', 14.0, 12000.0, 1],
    ['Lift man', 1.0, 12000.0, 0],
    ['Laundry man', 1.0, 15000.0, 0],
    ['Finance manager', 0.0, 15000.0, 0],
    ['Sr. Accountant', 1.0, 25000.0, 0],
    ['Jr. Accountant', 1.0, 12000.0, 0],
    ['HR manager', 1.0, 30000.0, 0],
    ['Asst. HR manager', 1.0, 15000.0, 0],
    ['HR executive', 0.0, 10000.0, 1],
    ['Marketing manager', 1.0, 35000.0, 0],
    ['Asst. marketing manager', 1.0, 22000.0, 0],
    ['Sr. marketing executive', 1.0, 15000.0, 0],
    ['PRO', 0.0, 12000.0, 1],
    ['TPA / scheme executive', 1.0, 15000.0, 1],
    ['Schemes executive', 0.0, 12000.0, 1],
    ['Biomedical engineer', 0.0, 12000.0, 0],
    ['Assistant biomedical engineer', 0.0, 15000.0, 0],
    ['IT manager', 0.0, 0.0, 0],
    ['IT executive', 0.0, 10000.0, 1],
    ['Carpenter', 0.0, 5000.0, 0],
    ['Plumber', 0.0, 7000.0, 0],
    ['Electrician', 0.0, 7000.0, 0],
  ];

  // Eq: [dept, item, unit ₹ lakh, basis(f/bed/icu/ot), factor]
  static const eq = [
    [
      'Operating Theatres',
      'Electrohydraulic Tables (Multipurpose)',
      1.75,
      'f',
      1,
    ],
    [
      'Operating Theatres',
      'Electrohydraulic Tables (With Ortho Attachements)',
      2.25,
      'f',
      1,
    ],
    ['Operating Theatres', 'Labour Tables + Minor OT Table', 0.65, 'f', 2],
    ['Operating Theatres', 'Ceiling Mounted lights[shadowless]', 1.5, 'f', 2],
    [
      'Operating Theatres',
      'Ceiling Mounted lights[shadowless] For Minor OT and Labour',
      1,
      'f',
      2,
    ],
    ['Operating Theatres', 'Anaesthesia machine with Ventilator', 8.5, 'f', 1],
    ['Operating Theatres', 'Boyles appratus', 0.85, 'f', 2],
    [
      'Operating Theatres',
      'Multiparameter Monitor(Multipurpose)',
      0.65,
      'f',
      3,
    ],
    ['Operating Theatres', 'Transport Monitor', 0.65, 'f', 1],
    ['Operating Theatres', 'C-Arm', 10.5, 'f', 1],
    ['Operating Theatres', 'Patient Warming Blanket', 0.075, 'f', 1],
    ['Operating Theatres', 'Electrocautery', 1.75, 'f', 2],
    ['Operating Theatres', 'Syringe Infusion Pump', 0.2, 'f', 3],
    ['Operating Theatres', 'Defibrilator', 2.25, 'f', 2],
    ['Operating Theatres', 'Mobile Light', 0.45, 'f', 1],
    ['Operating Theatres', 'Flash Steriliser (Instrument)', 0.45, 'f', 1],
    ['Operating Theatres', 'Surgical Instrument sets (minor)', 1, 'f', 3],
    ['Operating Theatres', 'Surgical Instrument (major)', 1.75, 'f', 2],
    ['Operating Theatres', 'Surgical Inst.(Ortho)', 2.5, 'f', 2],
    ['Operating Theatres', 'Operating Microscope', 1.5, 'f', 1],
    ['Operating Theatres', 'Harmonic Scalpel', 1.5, 'f', 1],
    ['Operating Theatres', 'OT Pendants', 2.25, 'f', 1],
    ['Operating Theatres', 'OT Sliding Doors manuals', 1, 'f', 1],
    ['Operating Theatres', 'OT wall puffing', 2.5, 'f', 1],
    ['Operating Theatres', 'OT Control Pannels', 1.25, 'f', 1],
    ['Operating Theatres', 'Pass Box', 1.2, 'f', 1],
    ['Operating Theatres', 'Laminar airflow With Heppa Filter', 8, 'f', 1],
    [
      'Intensive Care Units',
      'Bedside Monitors (multiparameter)',
      0.55,
      'f',
      20,
    ],
    ['Intensive Care Units', 'ABG', 2.5, 'f', 1],
    ['Intensive Care Units', 'Central Station', 3.5, 'f', 1],
    ['Intensive Care Units', 'Syringe Infusion Pumps', 0.2, 'f', 16],
    ['Intensive Care Units', 'Pulse Oximeter', 0.04, 'f', 8],
    ['Intensive Care Units', 'Defibrillator/ Monitor / Recorder', 2.25, 'f', 1],
    ['Intensive Care Units', 'External Pacemaker', 1.25, 'f', 1],
    ['Intensive Care Units', 'Ventilator', 9, 'f', 1],
    ['Intensive Care Units', 'Nebulizer', 0.02, 'f', 3],
    ['Intensive Care Units', 'Patients Covers for Burns', 0.2, 'f', 1],
    ['Intensive Care Units', 'Bipap Machine', 0.75, 'f', 1],
    ['Intensive Care Units', 'Baby Warmers', 1.3, 'f', 4],
    ['Intensive Care Units', 'Suction Machines', 0.4, 'f', 2],
    ['Radiology', 'ECG', 1.5, 'f', 1],
    ['Radiology', 'Ultrasound (With Cardiac Probe)', 15, 'f', 1],
    ['Radiology', 'Digital HF X-Ray 300mA', 12, 'f', 1],
    ['General & Interventional Cardiology', 'ECG', 1.5, 'f', 1],
    ['General & Interventional Cardiology', 'TMT', 1.5, 'f', 1],
    ['AKD', 'Dialysis Units', 6.5, 'f', 2],
    ['AKD', 'Reverse Osmosis Plant', 3.25, 'f', 1],
    ['AKD', 'Monitors (ECG, NIBP, SpO2)', 0.65, 'f', 2],
    ['AKD', 'Defibrilator / Monitor / Recorder', 1.75, 'f', 1],
    ['AKD', 'Weighing Scale', 0.1, 'f', 1],
    ['Emergency Department', 'ECG Machine (12 channel)', 1.25, 'f', 1],
    [
      'Emergency Department',
      'Multiparameter Monitor (ECG, NIBP, SpO2)',
      0.65,
      'f',
      3,
    ],
    ['Laboratory & Blood Bank', 'Cell counter', 4.5, 'f', 1],
    ['Laboratory & Blood Bank', 'Chemistry Analyzer', 2.5, 'f', 1],
    ['Laboratory & Blood Bank', 'CentriFuse', 0.08, 'f', 1],
    ['Laboratory & Blood Bank', 'Electrolite Analyzer', 2.25, 'f', 1],
    ['Laboratory & Blood Bank', 'ESR analiser', 0.35, 'f', 1],
    ['Laboratory & Blood Bank', 'Microscope Binoculer', 0.35, 'f', 1],
    ['Laboratory & Blood Bank', 'Urine Analiser 200', 0.35, 'f', 1],
    ['Laboratory & Blood Bank', 'VDRL Rotetor', 0.12, 'f', 1],
    ['Laboratory & Blood Bank', 'Beclerologocal lncubetor', 0.15, 'f', 1],
    ['Laboratory & Blood Bank', 'Set of Laboratory plastic ware', 0.11, 'f', 1],
    ['Laboratory & Blood Bank', 'Refregerator', 0.25, 'f', 1],
    ['Laboratory & Blood Bank', 'Lab Autoclave', 0.32, 'f', 1],
    ['CSSD', 'Steam sterilizer (Horizontal)', 2.35, 'f', 1],
    ['CSSD', 'ETO steriliser', 3.5, 'f', 1],
    ['CSSD', 'Flash Steriliser', 0.75, 'f', 1],
    ['CSSD', 'CSSD furniture & fixtures', 0.45, 'f', 1],
    ['Physiotherapy', 'Dumb-bells, clubs,', 0.05, 'f', 5],
    ['Physiotherapy', 'Clubs', 0.05, 'f', 5],
    ['Physiotherapy', 'Exercise sticks with rack', 0.05, 'f', 5],
    ['Physiotherapy', 'Exercise stairs', 0.05, 'f', 5],
    ['Physiotherapy', 'Parallel bars', 0.05, 'f', 5],
    ['Physiotherapy', 'Shoulder wheel', 0.075, 'f', 5],
    ['Physiotherapy', 'Stair', 0.045, 'f', 2],
    ['Physiotherapy', 'Cruiser', 0.045, 'f', 1],
    ['Physiotherapy', 'Cross walker', 0.05, 'f', 1],
    ['Physiotherapy', 'Step', 0.035, 'f', 1],
    ['Physiotherapy', 'Thera bands', 0.01, 'f', 5],
  ];

  // Ad: [item, ₹ lakh]
  static const ad = [
    ['MRI 1.5T', 1050.0],
    ['MRI 3T', 1100.0],
    ['CT 32 slice', 200.0],
    ['CT 128 slice', 500.0],
    ['Cath Lab', 500.0],
    ['PET-CT + SPECT', 1275.0],
    ['LINAC', 1600.0],
  ];

  // NM: [item, fixed ₹ lakh, per bed ₹ lakh]
  static const nm = [
    ['Nurse Call Consol', 2.0, 0.0],
    ['Medical gases, Cylinder & piping', 4.0, 0.0],
    ['Computers & other hardware', 4.8, 0.0],
    ['HIMS & with PACS', 2.0, 0.0],
    ['EPBX & biometric', 1.2, 0.0],
    ['CCTV', 1.75, 0.0],
    ['Laundry equipment', 1.65, 0.0],
    ['Kitchen & cafeteria equipment', 4.19, 0.0],
  ];

  // Fr: [item, unit rate ₹]
  static const fr = [
    ['ICU hi-lo bed', 79200.0],
    ['Fowler bed (deluxe/single/twin)', 45000.0],
    ['Ward bed', 21600.0],
    ['Casualty bed', 65000.0],
    ['Dialysis chair', 35000.0],
    ['Overbed table', 4500.0],
    ['Relatives couch', 5500.0],
    ['Examination table', 7200.0],
    ['Stretcher with O2 cylinder cage', 17280.0],
    ['Revolving stool', 2016.0],
    ['Bedside locker', 5200.0],
    ['Dressing trolley', 12500.0],
    ['Instrument trolley', 7344.0],
    ['Bedside screen', 3960.0],
    ['Soiled linen trolley', 3096.0],
    ['Wheelchair', 15000.0],
    ['Chair', 3500.0],
    ['Reclining chair', 5040.0],
    ['Cupboard', 8.0],
  ];

  // Lump: [section, fixed ₹ lakh]
  static const lump = [
    ['Office furniture', 5.2],
    ['Pharmacy', 1.57],
    ['Central stores', 2.0],
    ['Medical records & library', 1.33],
    ['Engineering & maintenance', 0.15],
  ];

  // Pre: [item, ₹ lakh]
  static const pre = [
    ['Deposits & approvals', 2.0],
    ['Insurance', 2.25],
    ['Pre-marketing', 4.0],
    ['Site office (₹ lakh per month of gestation)', 0.38],
  ];

  // OTT: [type, count, equip ₹L/OT, furn ₹L/OT, fitout ₹L/OT]
  static const ott = [
    ['Modular OT', 2.0, 0.0, 0.0, 0.0],
    ['General OT', 1.0, 0.0, 0.0, 0.0],
    ['Labour OT', 1.0, 0.0, 0.0, 0.0],
    ['Minor OT', 1.0, 0.0, 0.0, 0.0],
    ['Emergency OT', 1.0, 0.0, 0.0, 0.0],
  ];

  // Cities: [name, cost index]
  static const cities = [
    ['Ahmedabad', 1.0],
    ['Surat', 0.95],
    ['Rajkot', 0.9],
    ['Pune', 1.1],
    ['Bengaluru', 1.2],
    ['Delhi NCR', 1.25],
    ['Mumbai', 1.35],
    ['Tier-3 city', 0.8],
  ];

  // City norms: [fsi, gc%, maxH, landRate]
  static const cityNorms = [
    [1.8, 50.0, 45.0, 8000.0],
    [4.0, 50.0, 45.0, 12000.0],
    [1.8, 50.0, 45.0, 5000.0],
    [1.5, 40.0, 40.0, 9000.0],
    [2.0, 50.0, 50.0, 10000.0],
    [2.0, 40.0, 60.0, 15000.0],
    [2.5, 50.0, 70.0, 25000.0],
    [1.5, 50.0, 24.0, 2500.0],
  ];

  static const hospitalTypes = [
    ['multi', 'Multi-Speciality'],
    ['single', 'Single Specialty'],
    ['super', 'Super-Speciality'],
    ['onco', 'Oncology'],
    ['cardiac', 'Cardiac'],
    ['ortho', 'Orthopedic'],
    ['wc', 'C&GO / Women & Child'],
    ['ivf', 'IVF'],
    ['diag', 'Diagnostic Centre'],
    ['day', 'Day Care'],
  ];

  // Type-specific clinical service catalogue. Imaging modalities remain
  // separately selectable because they directly drive equipment CAPEX.
  static const serviceGroups = <String, List<String>>{
    'multi': ['General Medicine', 'Cardiology', 'Orthopaedics', 'Neurology', 'Oncology', 'General Surgery', 'Obstetrics & Gynaecology', 'Paediatrics', 'Urology', 'Gastroenterology', 'Emergency', 'ICU', 'OPD', 'IPD', 'Diagnostics', 'OT', 'Day Care'],
    'single': ['Core speciality OPD', 'Core speciality IPD', 'Diagnostics', 'Emergency', 'ICU', 'Speciality OT', 'Day Care'],
    'super': ['Cardiology', 'CVTS', 'Medical Oncology', 'Surgical Oncology', 'Neurology', 'Neurosurgery', 'Gastroenterology', 'Orthopaedics', 'Transplant', 'Emergency', 'ICU', 'OPD', 'IPD', 'Diagnostics', 'OT', 'Day Care'],
    'onco': ['Medical Oncology', 'Surgical Oncology', 'Radiation Oncology', 'Nuclear Medicine', 'Oncology OPD', 'Oncology IPD', 'Chemotherapy Day Care', 'Emergency', 'ICU', 'Diagnostics', 'OT'],
    'cardiac': ['Cardiology OPD', 'Cardiac diagnostics', 'Cath Lab', 'CVTS', 'Cardiac OT', 'Cardiac ICU', 'Emergency', 'IPD', 'Cardiac Day Care'],
    'ortho': ['Orthopaedics OPD', 'Orthopaedic IPD', 'Trauma & Emergency', 'Imaging', 'Rehabilitation', 'Orthopaedic OT', 'Day Care'],
    'wc': ['Obstetrics OPD', 'Gynaecology OPD', 'Antenatal care', 'Labour & Delivery', 'Neonatal care', 'Paediatrics', 'Fertility services', 'Women & Child IPD', 'Emergency', 'OT', 'Diagnostics'],
    'ivf': ['Fertility assessment', 'IVF / ICSI', 'Andrology', 'Embryology laboratory', 'Day Care', 'Ultrasound', 'Pharmacy'],
    'diag': ['Pathology', 'Biochemistry', 'Microbiology', 'Radiology', 'CT', 'MRI', 'Ultrasound', 'X-ray', 'Mammography', 'Cardiac diagnostics', 'Sample collection'],
    'day': ['Speciality OPD', 'Minor procedures', 'Day surgery', 'Infusion / chemotherapy', 'Dialysis', 'Diagnostics', 'Pharmacy', 'Recovery'],
  };

  static const serviceEquipment = <String, List<String>>{
    'multi': ['OT & anaesthesia systems', 'ICU ventilators and bedside monitors', 'Digital X-ray, ultrasound and laboratory analysers', 'Emergency resuscitation equipment'],
    'single': ['Speciality-specific procedure and surgical systems', 'Monitoring and resuscitation equipment', 'Core diagnostic equipment'],
    'super': ['Advanced modular OT systems', 'Critical-care ventilators and monitoring', 'Advanced imaging and interventional systems', 'Speciality surgical systems'],
    'onco': ['Linear accelerator (if selected)', 'PET-CT (if selected)', 'CT simulator and radiotherapy planning', 'Chemotherapy infusion systems'],
    'cardiac': ['Cath Lab (if selected)', 'Echo, ECG and stress-test systems', 'Heart-lung machine and cardiac OT systems', 'Cardiac ICU monitoring'],
    'ortho': ['C-arm imaging', 'Orthopaedic power tools', 'Arthroscopy system', 'Rehabilitation equipment'],
    'wc': ['Foetal monitors', 'Neonatal warmers and incubators', 'Labour room and C-section OT systems', 'Ultrasound'],
    'ivf': ['Embryology workstations', 'ICSI micromanipulator', 'Incubators and cryopreservation system', 'Ultrasound'],
    'diag': ['MRI / CT (if selected)', 'Digital X-ray and ultrasound', 'Laboratory analysers', 'PACS and image processing'],
    'day': ['Procedure and recovery monitors', 'Infusion pumps', 'Portable imaging and diagnostics', 'Day surgery instruments'],
  };

  static const utilDefaults = [
    24.807304130769225,
    48.17943190112307,
    58.04631118011173,
    68.05732315234554,
    73.63302046305507,
    77.94973080898615,
    80.33395703001979,
    81.39056024822988,
    81.06864247085113,
    80.81606460136095,
  ];

  /// Returns the reason a service is unavailable, or null when it is allowed.
  /// These are the same capacity and hospital type rules used by Platform.html.
  static String? serviceRestriction(
    String key, {
    required String hospitalType,
    required double beds,
  }) {
    switch (key) {
      case 'mri':
        return beds >= 50 && ['multi', 'single', 'super', 'onco', 'cardiac', 'ortho', 'diag'].contains(hospitalType)
            ? null
            : 'Needs 50+ beds and a diagnostic-capable type';
      case 'ct':
        return ['multi', 'single', 'super', 'onco', 'cardiac', 'ortho', 'diag'].contains(hospitalType) && beds >= 30 ? null : 'Requires a diagnostic-capable type and 30+ beds';
      case 'cath':
        return ['cardiac', 'multi', 'super'].contains(hospitalType) &&
                beds >= 50
            ? null
            : 'Only cardiac/multi/super with 50+ beds';
      case 'pet':
        return beds >= 100 &&
                ['multi', 'super', 'onco', 'diag'].contains(hospitalType)
            ? null
            : 'Workbook base case: 100+ bed multi/super/oncology/diagnostic';
      case 'linac':
        return ['onco', 'super'].contains(hospitalType) ||
                (hospitalType == 'multi' && beds >= 200)
            ? null
            : 'Only oncology/super (or 200+ bed multi)';
      default:
        return null;
    }
  }
}
