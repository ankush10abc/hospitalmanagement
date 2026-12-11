class HospitalTypeEquipment {
  const HospitalTypeEquipment(
    this.name, {
    this.required = true,
    this.specification,
    this.license,
  });

  final String name;
  final bool required;
  final String? specification;
  final String? license;
}

const _commonEquipment = <HospitalTypeEquipment>[
  HospitalTypeEquipment('Digital X-ray (DR)', license: 'AERB'),
  HospitalTypeEquipment('Portable X-ray', license: 'AERB'),
  HospitalTypeEquipment('Ultrasound / Colour Doppler', license: 'PCPNDT'),
  HospitalTypeEquipment('Ventilators'),
  HospitalTypeEquipment('Multipara Monitors'),
  HospitalTypeEquipment('Defibrillators'),
  HospitalTypeEquipment('Crash Carts'),
  HospitalTypeEquipment('Infusion Pumps'),
  HospitalTypeEquipment('Syringe Pumps'),
  HospitalTypeEquipment('Anaesthesia Workstations'),
  HospitalTypeEquipment('OT Tables & Lights'),
  HospitalTypeEquipment('ECG Machine'),
  HospitalTypeEquipment('ABG Analyser'),
  HospitalTypeEquipment('Lab Analysers (Biochemistry, Haematology)'),
  HospitalTypeEquipment('CSSD Autoclaves'),
  HospitalTypeEquipment('Medical Gas Pipeline'),
  HospitalTypeEquipment('ALS Ambulance'),
];

const _multiSpecialityEquipment = <HospitalTypeEquipment>[
  HospitalTypeEquipment('MRI', specification: '1.5T (3T for tertiary)'),
  HospitalTypeEquipment('CT Scan', specification: '128-slice', license: 'AERB'),
  HospitalTypeEquipment(
    'Cath Lab',
    specification: '1 unit, flat-panel',
    license: 'AERB',
  ),
  HospitalTypeEquipment('2D Echo / TEE', license: 'PCPNDT'),
  HospitalTypeEquipment('Mammography', license: 'AERB'),
  HospitalTypeEquipment('C-Arm', license: 'AERB'),
  HospitalTypeEquipment('Modular OT (Laminar Flow)'),
  HospitalTypeEquipment('Laparoscopy Tower'),
  HospitalTypeEquipment('Endoscopy / Colonoscopy Suite'),
  HospitalTypeEquipment('Dialysis Machines + RO Plant'),
  HospitalTypeEquipment('TMT / Holter'),
  HospitalTypeEquipment('PFT Machine'),
  HospitalTypeEquipment('EEG / EMG / NCV'),
  HospitalTypeEquipment('NICU Level III Set-up'),
  HospitalTypeEquipment('Fetal Monitor (CTG)'),
  HospitalTypeEquipment('Blood Bank Equipment'),
  HospitalTypeEquipment('Heart-Lung Machine', required: false),
  HospitalTypeEquipment('IABP', required: false),
  HospitalTypeEquipment('ECMO', required: false),
  HospitalTypeEquipment('Hybrid OT', required: false),
  HospitalTypeEquipment('Lithotripsy (ESWL)', required: false),
  HospitalTypeEquipment('Neuro-navigation', required: false),
  HospitalTypeEquipment('OT Microscope', required: false),
  HospitalTypeEquipment(
    'DEXA (Bone Densitometry)',
    required: false,
    license: 'AERB',
  ),
  HospitalTypeEquipment('PET-CT', required: false, license: 'AERB'),
  HospitalTypeEquipment('LINAC', required: false, license: 'AERB'),
];

const _singleSpecialityEquipment = <String, List<HospitalTypeEquipment>>{
  'orthopaedic': [
    HospitalTypeEquipment('MRI', specification: '1.5T'),
    HospitalTypeEquipment('CT Scan', license: 'AERB'),
    HospitalTypeEquipment('C-Arm', license: 'AERB'),
    HospitalTypeEquipment('Arthroscopy Tower'),
    HospitalTypeEquipment('DEXA (Bone Densitometry)', license: 'AERB'),
    HospitalTypeEquipment('Modular OT (Laminar Flow)'),
    HospitalTypeEquipment('Orthopaedic Power Tools'),
    HospitalTypeEquipment('Navigation / Robotic System', required: false),
  ],
  'neuro': [
    HospitalTypeEquipment('MRI', specification: '3T'),
    HospitalTypeEquipment('CT Scan', license: 'AERB'),
    HospitalTypeEquipment('DSA (Biplane Cath Lab)', license: 'AERB'),
    HospitalTypeEquipment('Neuro-navigation'),
    HospitalTypeEquipment('OT Microscope'),
    HospitalTypeEquipment('EEG / EMG / NCV'),
    HospitalTypeEquipment('C-Arm', license: 'AERB'),
  ],
  'oncology': [
    HospitalTypeEquipment('PET-CT', license: 'AERB'),
    HospitalTypeEquipment('CT Simulator', license: 'AERB'),
    HospitalTypeEquipment('LINAC', license: 'AERB'),
    HospitalTypeEquipment('Brachytherapy', license: 'AERB'),
    HospitalTypeEquipment('MRI', specification: '1.5T'),
    HospitalTypeEquipment('Mammography', license: 'AERB'),
    HospitalTypeEquipment('Biosafety Cabinet (Chemo Prep)'),
  ],
  'nephro_urology': [
    HospitalTypeEquipment('Dialysis Machines + RO Plant'),
    HospitalTypeEquipment('Lithotripsy (ESWL)'),
    HospitalTypeEquipment('Uro-endoscopy Set'),
    HospitalTypeEquipment('Holmium Laser'),
    HospitalTypeEquipment('CT Scan', license: 'AERB'),
    HospitalTypeEquipment('C-Arm', license: 'AERB'),
  ],
  'gastro': [
    HospitalTypeEquipment('Endoscopy / Colonoscopy Suite'),
    HospitalTypeEquipment('ERCP with Fluoroscopy', license: 'AERB'),
    HospitalTypeEquipment('Endoscopic Ultrasound (EUS)'),
    HospitalTypeEquipment('Fibroscan'),
    HospitalTypeEquipment('Laparoscopy Tower'),
    HospitalTypeEquipment('CT Scan', license: 'AERB'),
    HospitalTypeEquipment('MRI', specification: '1.5T'),
  ],
  'eye': [
    HospitalTypeEquipment('Phacoemulsification System'),
    HospitalTypeEquipment('OT Microscope'),
    HospitalTypeEquipment('OCT'),
    HospitalTypeEquipment('Fundus Camera'),
    HospitalTypeEquipment('Perimeter'),
    HospitalTypeEquipment('YAG Laser'),
    HospitalTypeEquipment('Excimer Laser', required: false),
  ],
};

const _cardiacEquipment = <HospitalTypeEquipment>[
  HospitalTypeEquipment(
    'Cath Lab',
    specification: '1-2 units',
    license: 'AERB',
  ),
  HospitalTypeEquipment(
    'CT Scan',
    specification: '128/256-slice (CT Angiography)',
    license: 'AERB',
  ),
  HospitalTypeEquipment('EP Recording & 3D Mapping System'),
  HospitalTypeEquipment('2D/3D Echo + TEE', license: 'PCPNDT'),
  HospitalTypeEquipment('TMT / Holter'),
  HospitalTypeEquipment('ABPM'),
  HospitalTypeEquipment('Heart-Lung Machine'),
  HospitalTypeEquipment('IABP'),
  HospitalTypeEquipment('ECMO'),
  HospitalTypeEquipment('ACT Machine'),
  HospitalTypeEquipment('Cell Saver'),
  HospitalTypeEquipment('Cardiac OT (Laminar Flow)'),
  HospitalTypeEquipment('C-Arm', license: 'AERB'),
  HospitalTypeEquipment('Temporary Pacemakers'),
  HospitalTypeEquipment('Blood Bank Equipment'),
  HospitalTypeEquipment('Biplane Cath Lab', required: false, license: 'AERB'),
  HospitalTypeEquipment(
    'MRI (Cardiac)',
    required: false,
    specification: '1.5T',
  ),
  HospitalTypeEquipment('Hybrid OT', required: false),
  HospitalTypeEquipment('IVUS / FFR / OCT', required: false),
  HospitalTypeEquipment('Dialysis Machines', required: false),
];

const _womenChildEquipment = <HospitalTypeEquipment>[
  HospitalTypeEquipment(
    'Ultrasound 3D/4D + Colour Doppler',
    specification: 'Multiple units',
    license: 'PCPNDT',
  ),
  HospitalTypeEquipment('Fetal Monitor (CTG)'),
  HospitalTypeEquipment('LDR Beds'),
  HospitalTypeEquipment('Delivery Tables'),
  HospitalTypeEquipment('Infant Radiant Warmers'),
  HospitalTypeEquipment('Incubators'),
  HospitalTypeEquipment('Transport Incubator'),
  HospitalTypeEquipment('Phototherapy Units'),
  HospitalTypeEquipment('Neonatal Ventilators'),
  HospitalTypeEquipment('CPAP / HFNC'),
  HospitalTypeEquipment('Bilirubinometer'),
  HospitalTypeEquipment('NICU Level III Set-up'),
  HospitalTypeEquipment('Fetal & Paediatric Echo', license: 'PCPNDT'),
  HospitalTypeEquipment('Mammography', license: 'AERB'),
  HospitalTypeEquipment('Laparoscopy Tower'),
  HospitalTypeEquipment('Hysteroscopy Tower'),
  HospitalTypeEquipment('Colposcope'),
  HospitalTypeEquipment('Blood Bank Equipment'),
  HospitalTypeEquipment(
    'CT Scan',
    required: false,
    specification: 'Low-dose',
    license: 'AERB',
  ),
  HospitalTypeEquipment('MRI', required: false, specification: '1.5T'),
  HospitalTypeEquipment('C-Arm', required: false, license: 'AERB'),
  HospitalTypeEquipment('Paediatric Endoscopy', required: false),
  HospitalTypeEquipment('Dialysis Machines', required: false),
  HospitalTypeEquipment('Neonatal ECMO', required: false),
  HospitalTypeEquipment(
    'IVF Lab (ICSI Workstation, Incubators, Cryo)',
    required: false,
  ),
];

const _dayCareEquipment = <HospitalTypeEquipment>[
  HospitalTypeEquipment('Endoscopy / Colonoscopy Suite'),
  HospitalTypeEquipment('Laparoscopy Tower'),
  HospitalTypeEquipment('Dialysis Machines + RO Plant'),
  HospitalTypeEquipment('Chemotherapy Infusion Pumps'),
  HospitalTypeEquipment('Recovery Monitors'),
];

List<HospitalTypeEquipment> equipmentRecommendationsForType(
  String hospitalType, {
  String specialty = 'orthopaedic',
}) {
  final specific = switch (hospitalType) {
    'multi' || 'super' => _multiSpecialityEquipment,
    'single' => _singleSpecialityEquipment[specialty] ?? const [],
    'onco' => _singleSpecialityEquipment['oncology']!,
    'cardiac' => _cardiacEquipment,
    'ortho' => _singleSpecialityEquipment['orthopaedic']!,
    'wc' => _womenChildEquipment,
    'ivf' => const [
      HospitalTypeEquipment('IVF Lab (ICSI Workstation, Incubators, Cryo)'),
      HospitalTypeEquipment(
        'Ultrasound 3D/4D + Colour Doppler',
        license: 'PCPNDT',
      ),
      HospitalTypeEquipment('Fetal Monitor (CTG)'),
      HospitalTypeEquipment('Incubators'),
      HospitalTypeEquipment('Cryopreservation & cryostorage equipment'),
    ],
    'diag' => const [
      HospitalTypeEquipment('MRI', specification: '1.5T'),
      HospitalTypeEquipment(
        'CT Scan',
        specification: '128-slice',
        license: 'AERB',
      ),
      HospitalTypeEquipment('Mammography', license: 'AERB'),
      HospitalTypeEquipment('DEXA (Bone Densitometry)', license: 'AERB'),
      HospitalTypeEquipment('TMT / Holter'),
      HospitalTypeEquipment('PFT Machine'),
      HospitalTypeEquipment('EEG / EMG / NCV'),
    ],
    'day' => _dayCareEquipment,
    _ => const <HospitalTypeEquipment>[],
  };
  final seen = <String>{};
  return [
    for (final item in [..._commonEquipment, ...specific])
      if (seen.add(item.name.toLowerCase())) item,
  ];
}
