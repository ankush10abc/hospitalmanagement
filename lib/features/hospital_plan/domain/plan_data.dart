import 'excel_equipment_data.dart';
import 'excel_furniture_data.dart';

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

  // Workbook rows: [department, item, unit ₹ lakh, basis, qty @120 beds, group]
  static const eq = excelMedicalEquipment;

  // Ad: [item, ₹ lakh]
  static const ad = [
    ['MRI 1.5T', 1050.0],
    ['CT Scan', 500.0],
    ['Cath Lab', 500.0],
    ['PETCT + SPECT', 1275.0],
    ['Linear accelerator', 1600.0],
    ['Brachy therapy', 300.0],
    ['Surgical robotic system', 1600.0],
    ['Urology laser', 15.0],
    ['Harmonic scalpel', 15.5],
  ];

  static const advancedEquipment = [
    ['mri', 'Radiology'],
    ['ct', 'Radiology'],
    ['cath', 'Cath-Lab'],
    ['pet', 'Nuclear Medicine'],
    ['linac', 'Radiation Oncology'],
    ['brachy', 'Radiation Oncology'],
    ['robot', 'OT Complex'],
    ['urologyLaser', 'OT Complex'],
    ['harmonic', 'OT Complex'],
  ];

  // NM: [item, fixed ₹ lakh, per bed ₹ lakh]
  static const nm = [
    ['Health information system and networking', workbookItInfrastructure, 0.0],
  ];

  // Furniture rows: [department, room, item, qty @120 beds, unit ₹, basis]
  static const fr = excelFurniture;

  // Optional user-added furniture costs; the workbook's furniture schedule
  // already includes its listed furniture and fittings.
  static const lump = [
    ['Custom furniture additions', 0.0],
  ];

  // Pre: [item, ₹ lakh]
  static const pre = [
    ['Operating team recruitment and salaries', 41.79670093252879],
    ['Pre-commissioning marketing', workbookPreMarketing],
    [
      'Initial years operating deficit',
      workbookInitialOperatingDeficitAt120Beds,
    ],
  ];

  static const workbookInfrastructureSchedule = <List<dynamic>>[
    ['Major operating rooms', 4.487705735637609, 'scale', 'ot'],
    ['Daycare operating rooms', 2.0, 'fixed', 'ot'],
    ['C-section OT (future provision)', 0.0, 'fixed', 'maternity'],
    ['A&E procedure / trauma rooms', 3.0, 'fixed', 'emergency'],
    ['Cath labs', 1.0, 'fixed', 'cath'],
    ['Endoscopy rooms', 1.0, 'fixed', 'endoscopy'],
    ['MRI', 1.0, 'fixed', 'mri'],
    ['CT', 1.0, 'fixed', 'ct'],
    ['X-ray including fluoroscopy', 2.0, 'fixed', 'imaging'],
    ['Ultrasound', 2.0, 'fixed', 'ultrasound'],
    ['PET', 1.0, 'fixed', 'pet'],
    ['SPECT', 1.0, 'fixed', 'pet'],
    ['Echo', 1.0, 'fixed', 'cardiac'],
    ['ECG', 2.0, 'fixed', 'diagnostic'],
    ['Stress test', 1.0, 'fixed', 'cardiac'],
    ['BMD', 1.0, 'fixed', 'imaging'],
    ['Mammography', 1.0, 'fixed', 'imaging'],
    ['OPG', 1.0, 'fixed', 'imaging'],
    ['Mobile X-ray', 2.0, 'fixed', 'imaging'],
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

  static const serviceGroups = <String, List<String>>{
    'multi': [
      'Emergency & trauma',
      'Radiology & imaging',
      'OPD clinics',
      'Dialysis',
      'Chemotherapy',
      'Endoscopy',
      'Day care & procedures',
      'Physiotherapy',
      'ICU / HDU',
      'NICU',
      'Cath lab',
      'Mother & child care',
      'Operating theatres',
      'Inpatient wards',
      'Laboratory & blood bank',
      'CSSD',
    ],
    'single': [
      'Emergency & trauma',
      'Radiology & imaging',
      'OPD clinics',
      'Day care & procedures',
      'Physiotherapy',
      'ICU / HDU',
      'Operating theatres',
      'Recovery',
      'Inpatient wards',
      'Laboratory & blood bank',
      'CSSD',
    ],
    'super': [
      'Emergency & trauma',
      'Radiology & imaging',
      'OPD clinics',
      'Dialysis',
      'Chemotherapy',
      'Endoscopy',
      'Day care & procedures',
      'Physiotherapy',
      'ICU / HDU',
      'NICU',
      'Cath lab',
      'Mother & child care',
      'Radiation oncology',
      'Nuclear medicine',
      'Speciality operating theatres',
      'Inpatient wards',
      'Laboratory & blood bank',
      'CSSD',
    ],
    'onco': [
      'Emergency & trauma',
      'Radiology & imaging',
      'Oncology OPD',
      'Chemotherapy',
      'Radiation oncology',
      'Nuclear medicine',
      'Endoscopy',
      'ICU / HDU',
      'Oncology operating theatres',
      'Recovery',
      'Inpatient wards',
      'Laboratory & blood bank',
      'CSSD',
    ],
    'cardiac': [
      'Emergency & trauma',
      'Radiology & imaging',
      'Cardiology OPD & diagnostics',
      'Cath lab',
      'Cardiac operating theatre',
      'ICU / HDU',
      'Recovery',
      'Inpatient wards',
      'Laboratory & blood bank',
      'CSSD',
    ],
    'ortho': [
      'Emergency & trauma',
      'Radiology & imaging',
      'Orthopaedic services',
      'Physiotherapy',
      'ICU / HDU',
      'Orthopaedic operating theatre',
      'Recovery',
      'Inpatient wards',
      'Laboratory & blood bank',
      'CSSD',
    ],
    'wc': [
      'Emergency & trauma',
      'Radiology & imaging',
      'Gynaecology OPD',
      'Mother & child care',
      'NICU',
      'ICU / HDU',
      'Operating theatres',
      'Recovery',
      'Inpatient wards',
      'Laboratory & blood bank',
      'CSSD',
    ],
    'ivf': [
      'Fertility assessment',
      'Ultrasound',
      'Gynaecology OPD',
      'Day care',
      'Laboratory services',
    ],
    'diag': [
      'Radiology & imaging',
      'OPD diagnostics',
      'Laboratory & blood bank',
    ],
    'day': [
      'Emergency & trauma',
      'Radiology & imaging',
      'OPD clinics',
      'Dialysis',
      'Chemotherapy',
      'Endoscopy',
      'Day care & procedures',
      'Physiotherapy',
      'Procedure rooms',
      'Recovery',
      'Laboratory & blood bank',
      'CSSD',
    ],
  };

  static const equipmentGroupsByType = <String, Set<String>>{
    'multi': {
      'emergency',
      'radiology',
      'opd',
      'ophthalmology',
      'ent',
      'oncology_opd',
      'urology',
      'gynaecology',
      'neurology',
      'pulmonology',
      'cardiology',
      'dialysis',
      'chemotherapy',
      'endoscopy',
      'daycare',
      'physiotherapy',
      'icu',
      'nicu',
      'cathlab',
      'maternity',
      'ot_core',
      'ot_ophthalmology',
      'ot_cardiac',
      'ot_urology',
      'ot_neurology',
      'ot_orthopaedics',
      'ot_general',
      'ot_oncology',
      'minor_ot',
      'recovery',
      'wards',
      'laboratory',
      'cssd',
    },
    'single': {
      'emergency',
      'radiology',
      'opd',
      'daycare',
      'physiotherapy',
      'icu',
      'nicu',
      'ot_core',
      'minor_ot',
      'recovery',
      'wards',
      'laboratory',
      'cssd',
    },
    'super': {
      'emergency',
      'radiology',
      'opd',
      'ophthalmology',
      'ent',
      'oncology_opd',
      'urology',
      'gynaecology',
      'neurology',
      'pulmonology',
      'cardiology',
      'dialysis',
      'chemotherapy',
      'endoscopy',
      'daycare',
      'physiotherapy',
      'icu',
      'nicu',
      'cathlab',
      'maternity',
      'ot_core',
      'ot_ophthalmology',
      'ot_cardiac',
      'ot_urology',
      'ot_neurology',
      'ot_orthopaedics',
      'ot_general',
      'ot_oncology',
      'minor_ot',
      'recovery',
      'wards',
      'laboratory',
      'cssd',
    },
    'onco': {
      'emergency',
      'radiology',
      'opd',
      'oncology_opd',
      'chemotherapy',
      'endoscopy',
      'daycare',
      'icu',
      'ot_core',
      'ot_oncology',
      'ot_general',
      'minor_ot',
      'recovery',
      'wards',
      'laboratory',
      'cssd',
    },
    'cardiac': {
      'emergency',
      'radiology',
      'opd',
      'cardiology',
      'icu',
      'cathlab',
      'ot_core',
      'ot_cardiac',
      'ot_general',
      'minor_ot',
      'recovery',
      'wards',
      'laboratory',
      'cssd',
    },
    'ortho': {
      'emergency',
      'radiology',
      'opd',
      'daycare',
      'physiotherapy',
      'icu',
      'ot_core',
      'ot_orthopaedics',
      'ot_general',
      'minor_ot',
      'recovery',
      'wards',
      'laboratory',
      'cssd',
    },
    'wc': {
      'emergency',
      'radiology',
      'opd',
      'gynaecology',
      'maternity',
      'icu',
      'nicu',
      'ot_core',
      'ot_general',
      'minor_ot',
      'recovery',
      'wards',
      'laboratory',
      'cssd',
    },
    'ivf': {'radiology', 'opd', 'gynaecology', 'daycare', 'laboratory'},
    'diag': {'radiology', 'opd', 'cardiology', 'laboratory'},
    'day': {
      'emergency',
      'radiology',
      'opd',
      'dialysis',
      'chemotherapy',
      'endoscopy',
      'daycare',
      'physiotherapy',
      'minor_ot',
      'recovery',
      'laboratory',
      'cssd',
    },
  };

  static String hospitalTypeName(String key) =>
      hospitalTypes.firstWhere((type) => type[0] == key)[1];

  static List<List<dynamic>> equipmentForType(
    String hospitalType,
    List<List<dynamic>> equipment,
  ) {
    final groups =
        equipmentGroupsByType[hospitalType] ?? equipmentGroupsByType['multi']!;
    return equipment.where((row) {
      if (row.length < 6) return true;
      return row[5] == 'general' || groups.contains(row[5]);
    }).toList();
  }

  static List<List<dynamic>> infrastructureForType(
    String hospitalType, {
    required double beds,
    required Map<String, bool> selectedServices,
  }) => workbookInfrastructureSchedule.where((row) {
    final service = row[3] as String;
    switch (service) {
      case 'ot':
        return [
          'multi',
          'single',
          'super',
          'onco',
          'cardiac',
          'ortho',
          'wc',
          'day',
        ].contains(hospitalType);
      case 'maternity':
        return ['multi', 'super', 'wc'].contains(hospitalType);
      case 'emergency':
        return !['ivf', 'diag'].contains(hospitalType);
      case 'cath':
        return selectedServices['cath'] == true &&
            serviceRestriction(
                  'cath',
                  hospitalType: hospitalType,
                  beds: beds,
                ) ==
                null;
      case 'mri':
      case 'ct':
      case 'pet':
        return selectedServices[service] == true &&
            serviceRestriction(
                  service,
                  hospitalType: hospitalType,
                  beds: beds,
                ) ==
                null;
      case 'endoscopy':
        return ['multi', 'super', 'onco', 'day'].contains(hospitalType);
      case 'imaging':
        return !['ivf'].contains(hospitalType);
      case 'ultrasound':
        return true;
      case 'cardiac':
        return ['multi', 'super', 'cardiac', 'diag'].contains(hospitalType);
      case 'diagnostic':
        return !['ivf'].contains(hospitalType);
      default:
        return false;
    }
  }).toList();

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

  static const censusBedShare = 0.78;
  static const gdcrBedShare = 0.10;
  static const nonGdcrIcuShare = 0.23;
  static const nonCensusBedMix = <List<dynamic>>[
    ['Day care beds (surgery and other procedures)', 0.20],
    ['Chemotherapy beds', 0.12],
    ['Dialysis beds', 0.10],
    ['ER / trauma triage beds', 0.16],
    ['Recovery beds (OT, cath lab, endoscopy)', 0.34],
    ['Labour / delivery beds', 0.08],
  ];

  static const workbookConstructionRates = <List<dynamic>>[
    ['Preliminaries and early works', 80.0],
    ['Civil shell and core works', 1600.0],
    ['Finishing works', 400.0],
    ['Loose furniture', 50.0],
    ['Façade works', 150.0],
    ['Electrical works', 380.0],
    ['Public health engineering', 180.0],
    ['STP / WTP', 80.0],
    ['Fire protection', 120.0],
    ['HVAC', 380.0],
    ['Vertical transport', 188.6863373141866],
    ['External development works', 150.0],
    ['Specific / essential packages', 150.0],
  ];
  static const workbookConstructionContingency = 0.03;
  static const workbookConstructionEscalation = 0.075;
  static const workbookConstructionLabourCess = 0.01;
  static const workbookConstructionGst = 0.18;
  static const workbookProfessionalFeeRate = 0.02;
  static const workbookEquipmentPlanningFeeRate = 0.01;
  static const workbookProjectManagementRate = 0.01;
  static const workbookRegulatoryRate = 0.005;
  static const workbookItInfrastructure = 300.0;
  static const workbookPreMarketing = 100.0;
  static const workbookInitialOperatingDeficitAt120Beds = 217.6175928655989;

  /// Returns the reason a service is unavailable, or null when it is allowed.
  /// These are the same capacity and hospital type rules used by Platform.html.
  static String? serviceRestriction(
    String key, {
    required String hospitalType,
    required double beds,
  }) {
    switch (key) {
      case 'mri':
        return beds >= 50 &&
                [
                  'multi',
                  'single',
                  'super',
                  'onco',
                  'cardiac',
                  'ortho',
                  'diag',
                ].contains(hospitalType)
            ? null
            : 'Needs 50+ beds and a diagnostic-capable type';
      case 'ct':
        return [
                  'multi',
                  'single',
                  'super',
                  'onco',
                  'cardiac',
                  'ortho',
                  'diag',
                ].contains(hospitalType) &&
                beds >= 30
            ? null
            : 'Requires a diagnostic-capable type and 30+ beds';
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
      case 'brachy':
        return ['onco', 'super'].contains(hospitalType)
            ? null
            : 'Only oncology or super-speciality';
      case 'robot':
        return ['multi', 'super'].contains(hospitalType)
            ? null
            : 'Only multi-speciality or super-speciality';
      case 'urologyLaser':
        return ['multi', 'single', 'super'].contains(hospitalType)
            ? null
            : 'Only a urology-capable hospital type';
      case 'harmonic':
        return [
              'multi',
              'single',
              'super',
              'onco',
              'ortho',
              'wc',
            ].contains(hospitalType)
            ? null
            : 'Requires an operating-theatre service';
      default:
        return null;
    }
  }
}
