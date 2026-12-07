"""
Compute correct expected values for plan_engine.dart tests after formula fixes.
"""

# For 60-bed default state:
# beds=60, icu=0.14*60=8.4 (but room[0][1]=0.14 so icu = 0.14*60 = 8.4)
# Actually icu is passed as s.icu which defaults to... let's check PlanState defaults

# From plan_data.dart defaults:
# beds=60, apb=200, area=12000
# room shares: ICU=0.14, SICU=0.06, NICU=0.04, Deluxe=0.03, Single=0.10, Twin=0.12
#              General=0.20, Ayushman=0.20, Emergency=0.03, DayCare=0.06, Dialysis=0.02

# Furniture calculation (60 beds):
b = 60
room_shares = [0.14, 0.06, 0.04, 0.03, 0.10, 0.12, 0.20, 0.20, 0.03, 0.06, 0.02]
fr_rates = [79200, 45000, 21600, 65000, 35000, 4500, 5500, 7200, 17280, 2016, 5200, 12500, 7344, 3960, 3096, 15000, 3500, 5040, 8]

def mix(i):
    return room_shares[i] * b

# Patient furniture items (same as engine fu list)
fu_items = [
    mix(0)+mix(1)+mix(2),  # ICU hi-lo beds
    mix(3)+mix(4)+mix(5),  # Fowler beds
    mix(6)+mix(7)+mix(9),  # Ward beds (indices 6,7,9)
    mix(8),                 # Casualty beds
    mix(10),                # Dialysis chairs
    mix(0)+mix(1)+mix(2)+mix(3)+mix(4)+mix(5)+mix(8),  # Overbed tables
    mix(3)+mix(4)+mix(5)+mix(6)+mix(7),  # Relatives couches
    6.0,                    # Examination tables
    3.0,                    # Stretchers
    12.0,                   # Revolving stools
    b,                      # Bedside lockers
    4.0,                    # Dressing trolleys
    4.0,                    # Instrument trolleys
    2.0,                    # Bedside screens
    4.0,                    # Soiled linen trolleys
    4.0,                    # Wheelchairs
    mix(3)+mix(4)+mix(5)+10,  # Chairs
    0.0,                    # Reclining chairs
    10.0,                   # Cupboards
]

fu_values = [qty * fr_rates[i] / 1e5 for i, qty in enumerate(fu_items)]
fPatient = sum(fu_values)
print(f"fPatient = {fPatient:.8f}L")

# Lump sections:
lump = [5.2, 1.57, 2.0, 1.33, 0.15]
# lump[0]=office, lump[1]=pharmacy -> EXCLUDED from GST base
# lump[2]=central, lump[3]=medical_rec, lump[4]=eng -> INCLUDED in GST base
fLumpExcluded = lump[0] + lump[1]  # 5.2 + 1.57 = 6.77
fLumpIncluded = lump[2] + lump[3] + lump[4]  # 2.0 + 1.33 + 0.15 = 3.48
print(f"fLumpExcluded (office+pharmacy) = {fLumpExcluded}L")
print(f"fLumpIncluded (central+medical_rec+eng) = {fLumpIncluded}L")

# OT furniture: otFu = sum(ott[i][1] * ott[i][3]) * cityIndex
# Default ott: all furniture rates are 0.0, so otFu = 0
otFu = 0.0

# fBase = fPatient + fLumpIncluded + otFu
fBase = fPatient + fLumpIncluded + otFu
print(f"fBase = {fBase:.8f}L")

# GST = 18%, Contingency = 5%
gst = 0.18
fcont = 0.05
fGst = fBase * gst
fCont = (fBase + fGst) * fcont
furn = fBase + fGst + fCont + fLumpExcluded
print(f"fGst = {fGst:.8f}L")
print(f"fCont = {fCont:.8f}L")
print(f"furn = {furn:.8f}L")

# For 100-bed Excel reference:
b100 = 100
fu_items_100 = [
    (0.14+0.06+0.04)*b100,  # ICU hi-lo
    (0.03+0.10+0.12)*b100,  # Fowler
    (0.20+0.20+0.06)*b100,  # Ward (indices 6,7,9)
    0.03*b100,               # Casualty
    0.02*b100,               # Dialysis
    (0.14+0.06+0.04+0.03+0.10+0.12+0.03)*b100,  # Overbed
    (0.03+0.10+0.12+0.20+0.20)*b100,  # Couches
    6.0, 3.0, 12.0, b100, 4.0, 4.0, 2.0, 4.0, 4.0,
    (0.03+0.10+0.12)*b100+10,  # Chairs
    0.0, 10.0,
]
fu_values_100 = [qty * fr_rates[i] / 1e5 for i, qty in enumerate(fu_items_100)]
fPatient_100 = sum(fu_values_100)
fBase_100 = fPatient_100 + fLumpIncluded
fGst_100 = fBase_100 * gst
fCont_100 = (fBase_100 + fGst_100) * fcont
furn_100 = fBase_100 + fGst_100 + fCont_100 + fLumpExcluded
print(f"\n100-bed furniture:")
print(f"  fPatient_100 = {fPatient_100:.8f}L")
print(f"  fBase_100 = {fBase_100:.8f}L")
print(f"  furn_100 = {furn_100:.8f}L")
print(f"  Excel shows: 72.40210488L")

# Verify 100-bed against Excel:
# Excel patient areas = 5495592 INR = 54.95592L
# Excel E10 = central+medical_rec+eng+patient = 200000+133000+15000+5495592 = 5843592
# Excel furn = 5843592 * 1.18 * 1.05 / 100000 = 72.40210488L
xl_e10 = (200000+133000+15000+5495592) / 1e5
xl_furn_100 = xl_e10 * 1.18 * 1.05 + fLumpExcluded
print(f"  Excel verify: {xl_furn_100:.8f}L")
# Note: Excel patient areas (5495592) uses actual bed counts from the sheet
# Our engine computes patient areas dynamically from bed shares

# Medical equipment for 60 beds:
# Engine: med = sum(eqAll) * 1.02 * 1.18
# For 60 beds with default eq (all 'f' basis = fixed quantities):
# The eq catalog has fixed quantities, not bed-scaled
# So med should be same regardless of beds for 'f' basis items
# Let's compute from plan_data.dart eq list
eq_data = [
    # [dept, item, unit_lakh, basis, factor]
    ['OT', 'Electrohydraulic Tables (Multipurpose)', 1.75, 'f', 1],
    ['OT', 'Electrohydraulic Tables (With Ortho)', 2.25, 'f', 1],
    ['OT', 'Labour Tables + Minor OT Table', 0.65, 'f', 2],
    ['OT', 'Ceiling Mounted lights', 1.5, 'f', 2],
    ['OT', 'Ceiling Mounted lights Minor', 1, 'f', 2],
    ['OT', 'Anaesthesia machine', 8.5, 'f', 1],
    ['OT', 'Boyles apparatus', 0.85, 'f', 2],
    ['OT', 'Multiparameter Monitor', 0.65, 'f', 3],
    ['OT', 'Transport Monitor', 0.65, 'f', 1],
    ['OT', 'C-Arm', 10.5, 'f', 1],
    ['OT', 'Patient Warming Blanket', 0.075, 'f', 1],
    ['OT', 'Electrocautery', 1.75, 'f', 2],
    ['OT', 'Syringe Infusion Pump', 0.2, 'f', 3],
    ['OT', 'Defibrillator', 2.25, 'f', 2],
    ['OT', 'Mobile Light', 0.45, 'f', 1],
    ['OT', 'Flash Steriliser', 0.45, 'f', 1],
    ['OT', 'Surgical Instrument sets minor', 1, 'f', 3],
    ['OT', 'Surgical Instrument major', 1.75, 'f', 2],
    ['OT', 'Surgical Inst Ortho', 2.5, 'f', 2],
    ['OT', 'Operating Microscope', 1.5, 'f', 1],
    ['OT', 'Harmonic Scalpel', 1.5, 'f', 1],
    ['OT', 'OT Pendants', 2.25, 'f', 1],
    ['OT', 'OT Sliding Doors', 1, 'f', 1],
    ['OT', 'OT wall puffing', 2.5, 'f', 1],
    ['OT', 'OT Control Panels', 1.25, 'f', 1],
    ['OT', 'Pass Box', 1.2, 'f', 1],
    ['OT', 'Laminar airflow', 8, 'f', 1],
    ['ICU', 'Bedside Monitors', 0.55, 'f', 20],
    ['ICU', 'ABG', 2.5, 'f', 1],
    ['ICU', 'Central Station', 3.5, 'f', 1],
    ['ICU', 'Syringe Infusion Pumps', 0.2, 'f', 16],
    ['ICU', 'Pulse Oximeter', 0.04, 'f', 8],
    ['ICU', 'Defibrillator', 2.25, 'f', 1],
    ['ICU', 'External Pacemaker', 1.25, 'f', 1],
    ['ICU', 'Ventilator', 9, 'f', 1],
    ['ICU', 'Nebulizer', 0.02, 'f', 3],
    ['ICU', 'Patients Covers', 0.2, 'f', 1],
    ['ICU', 'Bipap Machine', 0.75, 'f', 1],
    ['ICU', 'Baby Warmers', 1.3, 'f', 4],
    ['ICU', 'Suction Machines', 0.4, 'f', 2],
    ['Radiology', 'ECG', 1.5, 'f', 1],
    ['Radiology', 'Ultrasound', 15, 'f', 1],
    ['Radiology', 'Digital HF X-Ray', 12, 'f', 1],
    ['Cardiology', 'ECG', 1.5, 'f', 1],
    ['Cardiology', 'TMT', 1.5, 'f', 1],
    ['AKD', 'Dialysis Units', 6.5, 'f', 2],
    ['AKD', 'Reverse Osmosis Plant', 3.25, 'f', 1],
    ['AKD', 'Monitors', 0.65, 'f', 2],
    ['AKD', 'Defibrillator', 1.75, 'f', 1],
    ['AKD', 'Weighing Scale', 0.1, 'f', 1],
    ['Emergency', 'ECG Machine', 1.25, 'f', 1],
    ['Emergency', 'Multiparameter Monitor', 0.65, 'f', 3],
    ['Lab', 'Cell counter', 4.5, 'f', 1],
    ['Lab', 'Chemistry Analyzer', 2.5, 'f', 1],
    ['Lab', 'CentriFuse', 0.08, 'f', 1],
    ['Lab', 'Electrolyte Analyzer', 2.25, 'f', 1],
    ['Lab', 'ESR analyser', 0.35, 'f', 1],
    ['Lab', 'Microscope', 0.35, 'f', 1],
    ['Lab', 'Urine Analyser', 0.35, 'f', 1],
    ['Lab', 'VDRL Rotator', 0.12, 'f', 1],
    ['Lab', 'Bacteriological Incubator', 0.15, 'f', 1],
    ['Lab', 'Lab plastic ware', 0.11, 'f', 1],
    ['Lab', 'Refrigerator', 0.25, 'f', 1],
    ['Lab', 'Lab Autoclave', 0.32, 'f', 1],
    ['CSSD', 'Steam sterilizer', 2.35, 'f', 1],
    ['CSSD', 'ETO steriliser', 3.5, 'f', 1],
    ['CSSD', 'Flash Steriliser', 0.75, 'f', 1],
    ['CSSD', 'CSSD furniture', 0.45, 'f', 1],
    ['Physio', 'Dumb-bells', 0.05, 'f', 5],
    ['Physio', 'Clubs', 0.05, 'f', 5],
    ['Physio', 'Exercise sticks', 0.05, 'f', 5],
    ['Physio', 'Exercise stairs', 0.05, 'f', 5],
    ['Physio', 'Parallel bars', 0.05, 'f', 5],
    ['Physio', 'Shoulder wheel', 0.075, 'f', 5],
    ['Physio', 'Stair', 0.045, 'f', 2],
    ['Physio', 'Cruiser', 0.045, 'f', 1],
    ['Physio', 'Cross walker', 0.05, 'f', 1],
    ['Physio', 'Step', 0.035, 'f', 1],
    ['Physio', 'Thera bands', 0.01, 'f', 5],
]

# OTT default: all 0 equipment rates, so otE = []
# eqAll = otE + cat + adv (no advanced selected by default)
# cat: all 'f' basis, qty = factor
eq_subtotal = sum(row[2] * row[4] for row in eq_data)
print(f"\nEquipment subtotal (60 beds, no OT/advanced): {eq_subtotal:.4f}L")
med = eq_subtotal * 1.02 * 1.18
print(f"med = {med:.8f}L")
print(f"Expected from test: 225.936L (Excel 80-bed value)")
# Note: Excel uses 80 beds with specific OT equipment
# Our engine for 60 beds with default ott (0 equipment rates) gives different value

# Non-medical for 60 beds:
# nm data: all fixed (per-bed = 0)
nm_data = [
    ['Nurse Call', 2.0, 0.0],
    ['Medical gases', 4.0, 0.0],
    ['Computers', 4.8, 0.0],
    ['HIMS', 2.0, 0.0],
    ['EPBX', 1.2, 0.0],
    ['CCTV', 1.75, 0.0],
    ['Laundry', 1.65, 0.0],
    ['Kitchen', 4.19, 0.0],
]
nm_base = sum(row[1] + row[2]*b for row in nm_data)
nmT = nm_base * 1.18 * 1.02
print(f"\nnm_base = {nm_base}L")
print(f"nmT = {nmT:.8f}L")
print(f"Expected from test: 25.908L")
# 17.59 * 1.18 * 1.02 = 21.17... hmm
# Actually nm_base = 2+4+4.8+2+1.2+1.75+1.65+4.19 = 21.59
nm_base2 = 2.0+4.0+4.8+2.0+1.2+1.75+1.65+4.19
print(f"nm_base2 = {nm_base2}")
nmT2 = nm_base2 * 1.18 * 1.02
print(f"nmT2 = {nmT2:.8f}L")

print(f"\n=== SUMMARY OF CORRECT TEST VALUES ===")
print(f"model.med (60 beds, no OT equip): {med:.6f}L")
print(f"model.nmT (60 beds): {nmT2:.6f}L")
print(f"model.furn (60 beds): {furn:.6f}L")
print(f"model.veh: 13.25L (unchanged)")
