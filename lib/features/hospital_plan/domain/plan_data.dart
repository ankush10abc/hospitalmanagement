import 'excel_equipment_data.dart';
import 'excel_furniture_data.dart';

class ServiceItem {
  const ServiceItem(this.name, {this.required = true});
  final String name;
  final bool required;
}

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
  // Bed shares from Surat Excel Beds Distribution sheet
  // "Breakup - non GDCR census bed" — % of non-GDCR census beds
  // ICU 23%, HDU 4%, NICU 3%, General Ward 21%, Twin Sharing 28%, Single 19%, VIP 2%
  static const room = [
    ['ICU',          0.23, 4500.0],
    ['HDU',          0.04, 3500.0],
    ['NICU',         0.03, 4500.0],
    ['General Ward', 0.21,  800.0],
    ['Twin Sharing', 0.28, 1800.0],
    ['Single Room',  0.19, 2500.0],
    ['VIP / Suite',  0.02, 3800.0],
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
    ['general', 'General Hospital'],
    ['single', 'Single Specialty'],
    ['super', 'Super-Speciality'],
    ['onco', 'Oncology'],
    ['cardiac', 'Cardiac'],
    ['ortho', 'Orthopedic'],
    ['wc', 'C&GO / Women & Child'],
    ['ivf', 'IVF'],
    ['diag', 'Diagnostic Centre'],
    ['day', 'Day Care'],
    ['nursing_home', 'Nursing Home'],
    ['dental', 'Dental Clinic'],
    ['eye_hospital', 'Eye Hospital'],
  ];

  static const singleSpecialties = [
    ['orthopaedic', 'Orthopaedic'],
    ['neuro', 'Neuro'],
    ['oncology', 'Oncology'],
    ['nephro_urology', 'Nephro-Urology'],
    ['gastro', 'Gastroenterology'],
    ['eye', 'Eye'],
  ];

  // Maps service name → equipment group tags from excel_equipment_data.dart
  static const serviceEquipmentGroups = <String, List<String>>{
    // Emergency
    '24x7 Emergency & Trauma': ['emergency'],
    '24x7 Emergency & Casualty': ['emergency'],
    'Emergency & Trauma': ['emergency'],
    '24x7 Obstetric & Paediatric Emergency': ['emergency', 'maternity'],
    '24x7 Cardiac Emergency / Chest Pain Unit': ['emergency', 'cardiology'],
    // OPD
    'General Medicine OPD': ['opd'],
    'General Medicine': ['opd'],
    'OPD Clinics': ['opd'],
    'OPD': ['opd'],
    'Advanced Speciality OPD Clinics': ['opd'],
    'Clinical Cardiology OPD': ['opd', 'cardiology'],
    'Orthopaedic OPD': ['opd'],
    // Radiology
    'Radiology & Imaging': ['radiology'],
    'Advanced Radiology & Imaging': ['radiology'],
    'Diagnostic Radiology': ['radiology'],
    'CT & MRI Imaging': ['radiology'],
    'Mammography & Bone Densitometry': ['radiology'],
    'Dental Radiology (OPG / CBCT)': ['radiology'],
    // Specialised OPD
    'Ophthalmology': ['ophthalmology'],
    'ENT': ['ent'],
    'Oncology': ['oncology_opd'],
    'Urology': ['urology'],
    'Obstetrics & Gynaecology': ['gynaecology', 'maternity'],
    'Obstetrics (Normal & C-section, High-risk Pregnancy)': ['gynaecology', 'maternity'],
    'Labour & Delivery (LDR Suites)': ['maternity'],
    'Fetal Medicine': ['gynaecology', 'maternity'],
    'Gynaecology (Laparoscopic, Hysteroscopic)': ['gynaecology'],
    'Neurology & Neurosurgery': ['neurology', 'ot_neurology'],
    'Neurology': ['neurology'],
    'Pulmonology': ['pulmonology'],
    'Cardiology & Cardiac Surgery': ['cardiology', 'cathlab', 'ot_cardiac'],
    'Non-invasive Cardiology (ECG, Echo, TMT, Holter, ABPM)': ['cardiology'],
    'Interventional Cardiology (Angiography, Angioplasty, Pacemaker/ICD/CRT)': ['cathlab'],
    'Electrophysiology & Ablation': ['cathlab'],
    'Cardiothoracic & Vascular Surgery (CABG, Valve Surgery)': ['ot_cardiac'],
    'Endovascular Surgery': ['cathlab', 'ot_cardiac'],
    // Dialysis / Chemo / Endoscopy
    'Nephrology & Dialysis': ['dialysis'],
    'Dialysis': ['dialysis'],
    'Chemotherapy': ['chemotherapy'],
    'Chemotherapy Daycare': ['chemotherapy'],
    'Endoscopy': ['endoscopy'],
    'ERCP': ['endoscopy'],
    'GI & Liver Surgery': ['endoscopy', 'ot_general'],
    'GI Medicine': ['endoscopy'],
    'Gastroenterology & GI Surgery': ['endoscopy', 'ot_general'],
    // ICU / Critical Care
    'ICU / HDU': ['icu'],
    'Critical Care (ICU, CCU, NICU, PICU, HDU)': ['icu', 'nicu'],
    'Critical Care (ICU / HDU)': ['icu'],
    'CCU / ICCU / CTVS ICU': ['icu'],
    'Neonatology (NICU Level II/III)': ['nicu'],
    'PICU': ['nicu'],
    // Cath Lab
    'Cath Lab': ['cathlab'],
    // Maternity / Paediatrics
    'Paediatrics & Neonatology': ['nicu'],
    'Paediatrics': ['nicu'],
    'Paediatric Surgery': ['nicu', 'ot_general'],
    'Vaccination & Well-baby Clinic': ['nicu'],
    // OT
    'General Surgery': ['ot_general', 'ot_core'],
    'General & Laparoscopic Surgery': ['ot_general', 'ot_core'],
    'Operation Theatre': ['ot_core'],
    'Operating Theatre': ['ot_core'],
    'Operating Theatres': ['ot_core'],
    'Orthopaedic Operating Theatres': ['ot_core', 'ot_orthopaedics'],
    'Oncology Operating Theatres': ['ot_core', 'ot_oncology'],
    'Speciality Operating Theatres & Hybrid OT': ['ot_core', 'ot_cardiac', 'ot_neurology', 'ot_orthopaedics', 'ot_oncology'],
    'Ophthalmic OT': ['ot_ophthalmology', 'ot_core'],
    'Cataract Surgery': ['ot_ophthalmology', 'ot_core'],
    'Joint Replacement': ['ot_orthopaedics', 'ot_core'],
    'Arthroscopy': ['ot_orthopaedics', 'ot_core'],
    'Spine Surgery': ['ot_neurology', 'ot_orthopaedics', 'ot_core'],
    'Trauma': ['ot_core', 'ot_orthopaedics'],
    'Neurosurgery': ['ot_neurology', 'ot_core'],
    'Surgical Oncology': ['ot_oncology', 'ot_core'],
    'Radiation Oncology': ['oncology_opd'],
    'Medical Oncology': ['oncology_opd', 'chemotherapy'],
    // Day Care / Physio
    'Day Care & Procedures': ['daycare'],
    'Day Surgery & Procedures': ['daycare'],
    'Minor Operating Theatre': ['minor_ot'],
    'Minor OT': ['minor_ot'],
    'Physiotherapy & Rehabilitation': ['physiotherapy'],
    'Physiotherapy': ['physiotherapy'],
    'Cardiac Rehabilitation': ['physiotherapy'],
    'Recovery': ['recovery'],
    // Lab / Pharmacy / CSSD
    'Laboratory': ['laboratory'],
    'Laboratory & Blood Bank': ['laboratory'],
    'Laboratory Diagnostics': ['laboratory'],
    'Pharmacy': [],
    'Blood Bank': ['laboratory'],
    'Blood Storage Unit': ['laboratory'],
    'Blood Storage': ['laboratory'],
    'CSSD': ['cssd'],
    // Inpatient
    'Inpatient Wards': ['wards'],
    'IPD': ['wards'],
    // Cardiac diagnostics
    'Cardiac Diagnostics (ECG, Echo, TMT, Holter)': ['cardiology'],
    'Heart Failure Clinic': ['cardiology'],
    'Preventive Cardiology': ['cardiology'],
    // Ophthalmology
    'Cataract': ['ot_ophthalmology', 'ot_core'],
    'Retina': ['ot_ophthalmology'],
    'Cornea': ['ot_ophthalmology'],
    'Glaucoma': ['ophthalmology'],
    'Retina Services': ['ot_ophthalmology'],
    'Cornea & External Eye Disease': ['ot_ophthalmology'],
    'Paediatric Ophthalmology & Squint': ['ophthalmology'],
    'Oculoplasty': ['ot_ophthalmology'],
    'Neuro-ophthalmology': ['ophthalmology', 'neurology'],
    'Low Vision & Rehabilitation': ['ophthalmology'],
    'Optical Shop': [],
    // Ultrasound / Follicular
    'Ultrasound & Colour Doppler': ['radiology'],
    'Ultrasound & Follicular Monitoring': ['radiology', 'gynaecology'],
    'Sample Collection & Phlebotomy': ['laboratory'],
    // Dental
    'General Dentistry OPD': ['opd'],
    'Oral Surgery': ['minor_ot'],
    'Orthodontics': ['opd'],
    'Endodontics (Root Canal)': ['opd'],
    'Periodontics': ['opd'],
    'Prosthodontics': ['opd'],
    'Paediatric Dentistry': ['opd'],
    'Dental Laboratory': ['laboratory'],
    // IVF
    'IVF / ICSI': ['gynaecology'],
    'Embryology Laboratory': ['laboratory'],
    'Andrology Laboratory': ['laboratory'],
    'Fertility Assessment': ['gynaecology', 'radiology'],
    'Fertility Counselling': [],
    'Reproductive Medicine / Infertility OPD': ['gynaecology'],
    'Ovulation Induction': ['gynaecology'],
    'Embryo Transfer': ['gynaecology'],
    'Cryopreservation & Cryostorage': ['laboratory'],
    'Day Care & Recovery': ['daycare', 'recovery'],
  };

  // Structured service catalogue with required/optional flags per hospital type
  static const serviceItems = <String, List<ServiceItem>>{
    'multi': [
      ServiceItem('24x7 Emergency & Trauma'),
      ServiceItem('General Medicine'),
      ServiceItem('General & Laparoscopic Surgery'),
      ServiceItem('Cardiology & Cardiac Surgery'),
      ServiceItem('Neurology & Neurosurgery'),
      ServiceItem('Orthopaedics & Joint Replacement'),
      ServiceItem('Gastroenterology & GI Surgery'),
      ServiceItem('Nephrology & Dialysis'),
      ServiceItem('Urology'),
      ServiceItem('Pulmonology'),
      ServiceItem('Obstetrics & Gynaecology'),
      ServiceItem('Paediatrics & Neonatology'),
      ServiceItem('ENT'),
      ServiceItem('Ophthalmology'),
      ServiceItem('Critical Care (ICU, CCU, NICU, PICU, HDU)'),
      ServiceItem('Physiotherapy & Rehabilitation'),
      ServiceItem('Blood Bank'),
      ServiceItem('Radiology & Imaging'),
      ServiceItem('OPD Clinics'),
      ServiceItem('Operating Theatres'),
      ServiceItem('Inpatient Wards'),
      ServiceItem('Laboratory'),
      ServiceItem('Pharmacy'),
      ServiceItem('CSSD'),
      ServiceItem('Oncology', required: false),
      ServiceItem('Dermatology', required: false),
      ServiceItem('Psychiatry', required: false),
      ServiceItem('Health Check-ups', required: false),
      ServiceItem('Day Care & Procedures', required: false),
      ServiceItem('Dental', required: false),
      ServiceItem('Plastic & Reconstructive Surgery', required: false),
      ServiceItem('Rheumatology', required: false),
      ServiceItem('Endocrinology & Diabetology', required: false),
      ServiceItem('Haematology', required: false),
      ServiceItem('Palliative Care', required: false),
      ServiceItem('Robotic Surgery', required: false),
      ServiceItem('Bariatric Surgery', required: false),
      ServiceItem('Transplant Services', required: false),
    ],
    'general': [
      ServiceItem('24x7 Emergency & Casualty'),
      ServiceItem('General Medicine OPD'),
      ServiceItem('General Surgery'),
      ServiceItem('Obstetrics & Gynaecology'),
      ServiceItem('Paediatrics'),
      ServiceItem('Orthopaedics'),
      ServiceItem('ICU / HDU'),
      ServiceItem('Radiology & Imaging'),
      ServiceItem('Laboratory'),
      ServiceItem('Pharmacy'),
      ServiceItem('CSSD'),
      ServiceItem('Inpatient Wards'),
      ServiceItem('Operating Theatre'),
      ServiceItem('Blood Storage Unit'),
      ServiceItem('ENT', required: false),
      ServiceItem('Ophthalmology', required: false),
      ServiceItem('Dermatology', required: false),
      ServiceItem('Physiotherapy', required: false),
      ServiceItem('Dental', required: false),
      ServiceItem('Dialysis', required: false),
      ServiceItem('Endoscopy', required: false),
      ServiceItem('Day Care', required: false),
      ServiceItem('Health Check-ups', required: false),
    ],
    'single': [
      ServiceItem('Emergency & Trauma'),
      ServiceItem('OPD'),
      ServiceItem('IPD'),
      ServiceItem('Operation Theatre'),
      ServiceItem('ICU / HDU'),
      ServiceItem('Radiology & Imaging'),
      ServiceItem('Laboratory'),
      ServiceItem('Pharmacy'),
      ServiceItem('Blood Storage'),
      ServiceItem('CSSD'),
      ServiceItem('Day Care & Procedures', required: false),
      ServiceItem('Physiotherapy', required: false),
      ServiceItem('Recovery', required: false),
    ],
    'super': [
      ServiceItem('24x7 Emergency & Trauma'),
      ServiceItem('Advanced Speciality OPD Clinics'),
      ServiceItem('Advanced Radiology & Imaging'),
      ServiceItem('Cardiology & Cardiac Surgery'),
      ServiceItem('Neurology & Neurosurgery'),
      ServiceItem('Advanced Orthopaedics'),
      ServiceItem('Gastroenterology & GI Surgery'),
      ServiceItem('Nephrology & Dialysis'),
      ServiceItem('Urology'),
      ServiceItem('Medical, Surgical & Radiation Oncology'),
      ServiceItem('Obstetrics & Gynaecology'),
      ServiceItem('Paediatrics & Neonatology'),
      ServiceItem('Pulmonology'),
      ServiceItem('Dialysis'),
      ServiceItem('Chemotherapy'),
      ServiceItem('Endoscopy'),
      ServiceItem('Cath Lab'),
      ServiceItem('Critical Care (ICU, CCU, NICU, PICU, HDU)'),
      ServiceItem('Speciality Operating Theatres & Hybrid OT'),
      ServiceItem('Inpatient Wards'),
      ServiceItem('Laboratory & Blood Bank'),
      ServiceItem('Pharmacy'),
      ServiceItem('CSSD'),
      ServiceItem('Nuclear Medicine', required: false),
      ServiceItem('PET Imaging', required: false),
      ServiceItem('Robotic Surgery', required: false),
      ServiceItem('Transplant Services', required: false),
      ServiceItem('Bariatric Surgery', required: false),
    ],
    'onco': [
      ServiceItem('Emergency & Trauma'),
      ServiceItem('Radiology & Imaging'),
      ServiceItem('Medical Oncology'),
      ServiceItem('Surgical Oncology'),
      ServiceItem('Radiation Oncology'),
      ServiceItem('Chemotherapy Daycare'),
      ServiceItem('Oncology Operating Theatres'),
      ServiceItem('Critical Care (ICU / HDU)'),
      ServiceItem('Inpatient Wards'),
      ServiceItem('Laboratory & Blood Bank'),
      ServiceItem('CSSD'),
      ServiceItem('Haemato-oncology', required: false),
      ServiceItem('Nuclear Medicine', required: false),
      ServiceItem('Endoscopy', required: false),
      ServiceItem('Palliative Care', required: false),
      ServiceItem('Bone Marrow Transplant', required: false),
      ServiceItem('Immunotherapy', required: false),
    ],
    'cardiac': [
      ServiceItem('24x7 Cardiac Emergency / Chest Pain Unit'),
      ServiceItem('Clinical Cardiology OPD'),
      ServiceItem('Non-invasive Cardiology (ECG, Echo, TMT, Holter, ABPM)'),
      ServiceItem('Interventional Cardiology (Angiography, Angioplasty, Pacemaker/ICD/CRT)'),
      ServiceItem('Electrophysiology & Ablation'),
      ServiceItem('Cardiothoracic & Vascular Surgery (CABG, Valve Surgery)'),
      ServiceItem('Endovascular Surgery'),
      ServiceItem('Heart Failure Clinic'),
      ServiceItem('Cardiac Anaesthesia'),
      ServiceItem('CCU / ICCU / CTVS ICU'),
      ServiceItem('Cardiac Rehabilitation'),
      ServiceItem('Preventive Cardiology'),
      ServiceItem('Blood Bank'),
      ServiceItem('Paediatric Cardiology', required: false),
      ServiceItem('Structural Heart Disease', required: false),
      ServiceItem('Heart Transplant', required: false),
      ServiceItem('Ventricular Assist Device (VAD)', required: false),
    ],
    'ortho': [
      ServiceItem('Emergency & Trauma'),
      ServiceItem('Orthopaedic OPD'),
      ServiceItem('Joint Replacement'),
      ServiceItem('Arthroscopy'),
      ServiceItem('Spine Surgery'),
      ServiceItem('Trauma'),
      ServiceItem('Sports Medicine'),
      ServiceItem('Orthopaedic Operating Theatres'),
      ServiceItem('Critical Care (ICU / HDU)'),
      ServiceItem('Radiology & Imaging'),
      ServiceItem('Physiotherapy & Rehabilitation'),
      ServiceItem('Inpatient Wards'),
      ServiceItem('Laboratory & Blood Bank'),
      ServiceItem('CSSD'),
      ServiceItem('Robotic Joint Replacement', required: false),
      ServiceItem('Paediatric Orthopaedics', required: false),
      ServiceItem('Hand & Microsurgery', required: false),
      ServiceItem('Rheumatology', required: false),
    ],
    'wc': [
      ServiceItem('24x7 Obstetric & Paediatric Emergency'),
      ServiceItem('Obstetrics (Normal & C-section, High-risk Pregnancy)'),
      ServiceItem('Labour & Delivery (LDR Suites)'),
      ServiceItem('Fetal Medicine'),
      ServiceItem('Gynaecology (Laparoscopic, Hysteroscopic)'),
      ServiceItem('Paediatrics'),
      ServiceItem('Neonatology (NICU Level II/III)'),
      ServiceItem('PICU'),
      ServiceItem('Paediatric Surgery'),
      ServiceItem('Vaccination & Well-baby Clinic'),
      ServiceItem('Lactation & Antenatal Classes'),
      ServiceItem('Blood Bank'),
      ServiceItem('Radiology & Imaging'),
      ServiceItem('Operating Theatres'),
      ServiceItem('Inpatient Wards'),
      ServiceItem('Laboratory & Blood Bank'),
      ServiceItem('CSSD'),
      ServiceItem('Breast Clinic', required: false),
      ServiceItem('Fertility & IVF', required: false),
      ServiceItem('Gynae-oncology', required: false),
      ServiceItem('Adolescent Health', required: false),
      ServiceItem('Menopause Clinic', required: false),
    ],
    'ivf': [
      ServiceItem('Fertility Assessment'),
      ServiceItem('Fertility Counselling'),
      ServiceItem('Reproductive Medicine / Infertility OPD'),
      ServiceItem('Ovulation Induction'),
      ServiceItem('Ultrasound & Follicular Monitoring'),
      ServiceItem('IVF / ICSI'),
      ServiceItem('Embryology Laboratory'),
      ServiceItem('Andrology Laboratory'),
      ServiceItem('Embryo Transfer'),
      ServiceItem('Cryopreservation & Cryostorage'),
      ServiceItem('Day Care & Recovery'),
      ServiceItem('Donor Egg / Sperm Programme', required: false),
      ServiceItem('Surrogacy Coordination', required: false),
      ServiceItem('Genetic Testing (PGT)', required: false),
    ],
    'diag': [
      ServiceItem('Diagnostic Radiology'),
      ServiceItem('Ultrasound & Colour Doppler'),
      ServiceItem('Laboratory Diagnostics'),
      ServiceItem('Sample Collection & Phlebotomy'),
      ServiceItem('CT & MRI Imaging', required: false),
      ServiceItem('Mammography & Bone Densitometry', required: false),
      ServiceItem('Cardiac Diagnostics (ECG, Echo, TMT, Holter)', required: false),
      ServiceItem('Preventive Health Check-ups', required: false),
      ServiceItem('PET-CT Imaging', required: false),
      ServiceItem('Nuclear Medicine', required: false),
      ServiceItem('Endoscopy', required: false),
      ServiceItem('Pulmonary Function Tests', required: false),
      ServiceItem('Neurophysiology (EEG/EMG/NCV)', required: false),
    ],
    'day': [
      ServiceItem('OPD Clinics'),
      ServiceItem('Day Surgery & Procedures'),
      ServiceItem('Minor Operating Theatre'),
      ServiceItem('Recovery'),
      ServiceItem('Laboratory'),
      ServiceItem('Pharmacy'),
      ServiceItem('CSSD'),
      ServiceItem('Emergency & Trauma', required: false),
      ServiceItem('Dialysis', required: false),
      ServiceItem('Chemotherapy', required: false),
      ServiceItem('Endoscopy', required: false),
      ServiceItem('Infusion Therapy', required: false),
      ServiceItem('Physiotherapy & Rehabilitation', required: false),
      ServiceItem('Diagnostic Imaging', required: false),
    ],
    'nursing_home': [
      ServiceItem('General Medicine OPD'),
      ServiceItem('General Surgery'),
      ServiceItem('Obstetrics & Gynaecology'),
      ServiceItem('Inpatient Wards'),
      ServiceItem('Minor OT'),
      ServiceItem('Laboratory'),
      ServiceItem('Pharmacy'),
      ServiceItem('Paediatrics', required: false),
      ServiceItem('Physiotherapy', required: false),
      ServiceItem('Dental', required: false),
      ServiceItem('Radiology', required: false),
      ServiceItem('Emergency', required: false),
    ],
    'dental': [
      ServiceItem('General Dentistry OPD'),
      ServiceItem('Oral Surgery'),
      ServiceItem('Orthodontics'),
      ServiceItem('Endodontics (Root Canal)'),
      ServiceItem('Periodontics'),
      ServiceItem('Prosthodontics'),
      ServiceItem('Paediatric Dentistry'),
      ServiceItem('Dental Radiology (OPG / CBCT)'),
      ServiceItem('Dental Laboratory'),
      ServiceItem('Implantology', required: false),
      ServiceItem('Cosmetic Dentistry', required: false),
      ServiceItem('Oral Medicine & Pathology', required: false),
      ServiceItem('Maxillofacial Surgery', required: false),
      ServiceItem('Laser Dentistry', required: false),
      ServiceItem('Sleep Dentistry / Sedation', required: false),
    ],
    'eye_hospital': [
      ServiceItem('Cataract Surgery'),
      ServiceItem('Retina Services'),
      ServiceItem('Cornea & External Eye Disease'),
      ServiceItem('Glaucoma'),
      ServiceItem('Paediatric Ophthalmology & Squint'),
      ServiceItem('Oculoplasty'),
      ServiceItem('Neuro-ophthalmology'),
      ServiceItem('Low Vision & Rehabilitation'),
      ServiceItem('Optical Shop'),
      ServiceItem('Ophthalmic OT'),
      ServiceItem('LASIK / Refractive Surgery', required: false),
      ServiceItem('Uvea & Ocular Oncology', required: false),
      ServiceItem('Orbit & Ocular Adnexa', required: false),
      ServiceItem('Contact Lens Clinic', required: false),
      ServiceItem('Diabetic Eye Clinic', required: false),
    ],
  };

  // Legacy flat list accessor (backward compat)
  static const serviceGroups = <String, List<String>>{};


  static const singleSpecialtyServiceItems = <String, List<ServiceItem>>{
    'orthopaedic': [
      ServiceItem('Joint Replacement'),
      ServiceItem('Arthroscopy'),
      ServiceItem('Spine Surgery'),
      ServiceItem('Trauma'),
      ServiceItem('Sports Medicine'),
      ServiceItem('Paediatric Orthopaedics', required: false),
      ServiceItem('Hand & Microsurgery', required: false),
      ServiceItem('Robotic Joint Replacement', required: false),
    ],
    'neuro': [
      ServiceItem('Neurology'),
      ServiceItem('Neurosurgery'),
      ServiceItem('Stroke Unit'),
      ServiceItem('Spine Surgery'),
      ServiceItem('Neuro-intervention'),
      ServiceItem('Epilepsy Monitoring Unit', required: false),
      ServiceItem('Deep Brain Stimulation', required: false),
      ServiceItem('Neuro-rehabilitation', required: false),
    ],
    'oncology': [
      ServiceItem('Medical Oncology'),
      ServiceItem('Surgical Oncology'),
      ServiceItem('Radiation Oncology'),
      ServiceItem('Chemotherapy Daycare'),
      ServiceItem('Haemato-oncology', required: false),
      ServiceItem('Bone Marrow Transplant', required: false),
      ServiceItem('Immunotherapy', required: false),
      ServiceItem('Palliative Care', required: false),
    ],
    'nephro_urology': [
      ServiceItem('Nephrology'),
      ServiceItem('Dialysis'),
      ServiceItem('Endo-urology'),
      ServiceItem('Stone Treatment'),
      ServiceItem('Kidney Transplant', required: false),
      ServiceItem('Andrology', required: false),
      ServiceItem('Paediatric Urology', required: false),
    ],
    'gastro': [
      ServiceItem('GI Medicine'),
      ServiceItem('GI & Liver Surgery'),
      ServiceItem('Endoscopy'),
      ServiceItem('ERCP'),
      ServiceItem('Liver Transplant', required: false),
      ServiceItem('Hepatology', required: false),
      ServiceItem('Bariatric Surgery', required: false),
    ],
    'eye': [
      ServiceItem('Cataract'),
      ServiceItem('Retina'),
      ServiceItem('Cornea'),
      ServiceItem('Glaucoma'),
      ServiceItem('Paediatric Ophthalmology & Squint'),
      ServiceItem('LASIK / Refractive', required: false),
      ServiceItem('Oculoplasty', required: false),
      ServiceItem('Uvea & Ocular Oncology', required: false),
    ],
  };

  // Legacy flat list accessor (backward compat)
  static const singleSpecialtyServices = <String, List<String>>{};

  static const singleSpecialtyEquipmentGroups = <String, Set<String>>{
    'orthopaedic': {'radiology', 'daycare', 'ot_core', 'ot_orthopaedics'},
    'neuro': {'radiology', 'neurology', 'ot_core', 'ot_neurology'},
    'oncology': {
      'radiology',
      'oncology_opd',
      'chemotherapy',
      'daycare',
      'endoscopy',
      'icu',
      'ot_core',
      'ot_oncology',
      'ot_general',
    },
    'nephro_urology': {
      'radiology',
      'dialysis',
      'urology',
      'ot_core',
      'ot_urology',
    },
    'gastro': {'radiology', 'endoscopy', 'ot_core', 'ot_general'},
    'eye': {'radiology', 'ophthalmology', 'ot_core', 'ot_ophthalmology'},
  };

  static const equipmentGroupsByType = <String, Set<String>>{
    'general': {
      'emergency',
      'radiology',
      'opd',
      'gynaecology',
      'icu',
      'ot_core',
      'ot_general',
      'minor_ot',
      'recovery',
      'wards',
      'laboratory',
      'cssd',
    },
    'nursing_home': {
      'radiology',
      'opd',
      'gynaecology',
      'minor_ot',
      'recovery',
      'wards',
      'laboratory',
    },
    'dental': {
      'radiology',
      'opd',
      'dental',
    },
    'eye_hospital': {
      'radiology',
      'opd',
      'ophthalmology',
      'ot_core',
      'ot_ophthalmology',
    },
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

  static String singleSpecialtyName(String key) =>
      singleSpecialties.firstWhere((specialty) => specialty[0] == key)[1];

  /// Returns the set of equipment group tags active for the given selected services.
  static Set<String> equipmentGroupsForServices(Set<String> selectedServices) {
    final groups = <String>{};
    for (final svc in selectedServices) {
      final tags = serviceEquipmentGroups[svc];
      if (tags != null) groups.addAll(tags);
    }
    return groups;
  }

  static List<List<dynamic>> equipmentForType(
    String hospitalType,
    List<List<dynamic>> equipment, {
    String specialty = 'orthopaedic',
    Set<String>? activeGroups,
  }) {
    final groups = activeGroups ??
        {
          ...(equipmentGroupsByType[hospitalType] ??
              equipmentGroupsByType['multi']!),
          if (hospitalType == 'single')
            ...?singleSpecialtyEquipmentGroups[specialty],
        };
    return equipment.where((row) {
      if (row.length < 6) return true;
      return row[5] == 'general' || groups.contains(row[5]);
    }).toList();
  }

  static List<ServiceItem> serviceItemsForType(
    String hospitalType, {
    String specialty = 'orthopaedic',
  }) => [
    ...?serviceItems[hospitalType],
    if (hospitalType == 'single') ...?singleSpecialtyServiceItems[specialty],
  ];

  // Legacy flat list accessor (backward compat)
  static List<String> servicesForType(
    String hospitalType, {
    String specialty = 'orthopaedic',
  }) => serviceItemsForType(hospitalType, specialty: specialty)
      .map((s) => s.name)
      .toList();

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

  // ── Surat Excel: Beds Distribution sheet exact values ──────────────────────
  // Source row: 'Census Beds' → 0.78 of total (93.6 / 120)
  static const censusBedShare = 0.78;
  // Source row: 'GDCR Beds' → 0.10 of census (9.36 / 93.6)
  static const gdcrBedShare = 0.10;
  // Source row: "ICU's" → 0.23 of non-GDCR census (19.3752 / 84.24)
  static const nonGdcrIcuShare = 0.23;

  // Census bed mix — % of non-GDCR census beds (84.24 at 120 beds)
  // Source: "Breakup - non GDCR census bed" section
  // [label, % of non-GDCR census, beds @120]
  static const censusBedMix = <List<dynamic>>[
    ["ICU's",        0.23],  // 19.3752
    ['HDU',           0.04],  //  3.3696
    ['NICU',          0.03],  //  2.5272
    ['General Ward',  0.21],  // 17.6904
    ['Twin Sharing',  0.28],  // 23.5872
    ['Single Rooms',  0.19],  // 16.0056
    ['BMT Rooms',     0.00],  //  0.0000
    ['VIP / Suite',   0.02],  //  1.6848
  ];

  // ICU sub-breakdown — % of total ICU beds (19.3752 at 120 beds)
  // Source: "ICU Breakup" section
  static const icuSubMix = <List<dynamic>>[
    ['MICU',           0.40],  //  7.7501
    ['SICU',           0.43],  //  8.3313
    ['PICU',           0.12],  //  2.3250
    ['Transplant ICU', 0.05],  //  0.9688
    ['Burn ICU',       0.00],  //  0.0000
  ];

  // Non-census bed mix — % of non-census beds (26.4 at 120 beds)
  // Source: "Breakup Non Census beds- available beds" section
  static const nonCensusBedMix = <List<dynamic>>[
    ['Day care beds (surgery and other procedures)', 0.20],  //  5.28
    ['Chemotherapy beds',                            0.12],  //  3.168
    ['Dialysis beds',                                0.10],  //  2.64
    ['ER / Trauma triage beds',                      0.16],  //  4.224
    ['Recovery beds (OT, Cath Lab, Endoscopy)',       0.34],  //  8.976
    ['Labour / Delivery (LDR)',                      0.08],  //  2.112
  ];

  // ── Surat Excel: Volume sheet — OPD daily volumes at 120 beds (full capacity)
  // Source: col D "Current Year" = full-capacity daily patients/day
  // Total = 145.86075 patients/day at 120 beds
  // Format: [% share, no., specialty name, patients/day @120 beds full capacity]
  static const suratOpdVolume = <List<dynamic>>[
    [0.06,  1,  'Cardiology',             8.751645],
    [0.02,  2,  'CVTS',                   2.917215],
    [0.07,  3,  'Medical Oncology',       10.210252500000001],
    [0.03,  4,  'Surgical Oncology',      4.3758225],
    [0.05,  5,  'Neurology',              7.2930375000000005],
    [0.02,  6,  'Neurosurgery',           2.917215],
    [0.06,  7,  'Gastroenterology',       8.751645],
    [0.04,  8,  'Orthopedic',             5.83443],
    [0.00,  9,  'Transplant',             0.0],
    [0.06, 10,  'Urology',                8.751645],
    [0.05, 11,  'Nephrology',             7.2930375000000005],
    [0.03, 12,  'Pediatric Medicine',     4.3758225],
    [0.02, 13,  'Pediatric Surgery',      2.917215],
    [0.07, 14,  'Gynecology',             10.210252500000001],
    [0.04, 15,  'Obstetrics',             5.83443],
    [0.03, 16,  'Reconstructive Surgery', 4.3758225],
    [0.07, 17,  'Endocrinology',          10.210252500000001],
    [0.03, 18,  'Dental',                 4.3758225],
    [0.07, 19,  'General Medicine',       10.210252500000001],
    [0.03, 20,  'Dermatology',            4.3758225],
    [0.03, 21,  'Pulmonary Medicine',     4.3758225],
    [0.05, 22,  'General Surgery',        7.2930375000000005],
    [0.03, 23,  'ENT',                    4.3758225],
    [0.03, 24,  'Ophthalmology',          4.3758225],
    [0.01, 25,  'Psychiatry',             1.4586075],
    [0.00, 26,  'Rehabilitation',         0.0],
  ];

  // ── Surat Excel: Volume sheet — Daily diagnostics (Year-1 / 2030 values)
  // Source: rows under "Daily diagnostics" header
  // Format: [no., diagnostic name, year-1 daily volume @120 beds, YOY growth]
  static const suratDiagVolume = <List<dynamic>>[
    [1, 'MRI',        4.6017316296,        0.04],
    [2, 'CT Scan',    4.6017316296,        0.05],
    [3, 'X-Ray',      7.869012429599999,   0.05],
    [4, 'Ultrasound', 12.483906533279999,  0.05],
    [5, 'PET',        0.0,                 0.05],
    [6, 'SPECT',      0.0,                 0.05],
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
    String specialty = 'orthopaedic',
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
                (hospitalType == 'single' && specialty == 'oncology') ||
                (hospitalType == 'multi' && beds >= 200)
            ? null
            : 'Only oncology/super (or 200+ bed multi)';
      case 'brachy':
        return ['onco', 'super'].contains(hospitalType) ||
                (hospitalType == 'single' && specialty == 'oncology')
            ? null
            : 'Only oncology or super-speciality';
      case 'robot':
        return ['multi', 'super'].contains(hospitalType) ||
                (hospitalType == 'single' && specialty == 'orthopaedic')
            ? null
            : 'Only multi-speciality or super-speciality';
      case 'urologyLaser':
        return ['multi', 'super'].contains(hospitalType) ||
                (hospitalType == 'single' && specialty == 'nephro_urology')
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
