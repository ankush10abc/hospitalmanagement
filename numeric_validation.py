"""
Numeric validation: compare plan_engine.dart logic against Excel computed values.
Prints PASS/FAIL for every key formula.
"""

# ============================================================
# EXCEL GROUND TRUTH (from cma_validation.txt)
# ============================================================

# --- Capacity Utilization (P&L row 3) ---
xl_util = [0.24, 0.34, 0.45, 0.50, 0.55, 0.60, 0.65, 0.70, 0.75, 0.80]

# --- Inflation row (P&L row 4): 1, 1.05, 1.05, 1.05... ---
# Each year multiplies PREVIOUS by 1.05 → compounding
xl_infl = [1.0, 1.05, 1.05, 1.05, 1.05, 1.05, 1.05, 1.05, 1.05, 1.05]
# Actual inflation factors (cumulative):
xl_infl_cum = [1.0]
for i in range(1, 10):
    xl_infl_cum.append(xl_infl_cum[-1] * xl_infl[i])
print("Inflation cumulative:", [round(x, 6) for x in xl_infl_cum])
# Expected: 1, 1.05, 1.1025, 1.157625, 1.21550625, 1.27628156, 1.34009564, 1.40710042, 1.47745544, 1.55132822

# --- Revenue 100% theoretical (P&L col C) ---
xl_rev_100 = {
    'OPD':   241.8,
    'OT':    1032.0,
    'Diag':  454.0454,
    'Room':  739.49,
    'Pharm': 704.45,
    'Other': 30.4045,
}
xl_rev_total_100 = sum(xl_rev_100.values())
print(f"\nRevenue 100% total: {xl_rev_total_100:.4f} (Excel: 3202.1899)")

# --- P&L Revenue Year 1 (P&L row 6-11, col D) ---
xl_rev_y1 = {
    'OPD':   58.032,
    'OT':    247.68,
    'Diag':  108.970896,
    'Room':  177.4776,
    'Pharm': 169.068,
    'Other': 7.297080,
}
xl_rev_y1_total = sum(xl_rev_y1.values())
print(f"\nRevenue Year 1 total: {xl_rev_y1_total:.6f} (Excel: 768.525576)")

# Verify formula: R[y] = th[k] * util[y] * infl_cum[y]
print("\n--- Revenue formula verification ---")
for k, th in xl_rev_100.items():
    calc = th * xl_util[0] * xl_infl_cum[0]
    xl = xl_rev_y1[k]
    status = "PASS" if abs(calc - xl) < 0.01 else "FAIL"
    print(f"  {k}: calc={calc:.4f} xl={xl:.4f} {status}")

# Year 2
xl_rev_y2 = {
    'OPD':   86.3226,
    'OT':    368.424,
    'Diag':  162.0942,
    'Room':  263.9979,
    'Pharm': 251.4887,
    'Other': 10.8544,
}
print("\n--- Revenue Year 2 verification ---")
for k, th in xl_rev_100.items():
    calc = th * xl_util[1] * xl_infl_cum[1]
    xl = xl_rev_y2[k]
    status = "PASS" if abs(calc - xl) < 0.1 else "FAIL"
    print(f"  {k}: calc={calc:.4f} xl={xl:.4f} {status}")

# --- Staff Cost (P&L row 17) ---
# Excel: C17 = FINAL expenses!E67/100000 = 25428000/100000 = 254.28
# D17 = C17 * 75% = 190.71
# E17 = D17 * 1.075 = 205.01325
xl_staff_ann = 254.28
xl_staff_y1 = 190.71
xl_staff_y2 = 205.01325
print(f"\n--- Staff Cost ---")
print(f"  Annual base: {xl_staff_ann} (Excel: 254.28)")
print(f"  Year 1 (75%): {xl_staff_y1} (Excel: 190.71)")
print(f"  Year 2 (×1.075): {xl_staff_y2} (Excel: 205.01325)")
# Engine: staffAnn * stf/100 * pow(1+sg, y)
# stf=75, sg=0.075
# y=0: 254.28 * 0.75 * 1.0 = 190.71 ✓
# y=1: 254.28 * 0.75 * 1.075 = 205.01325 ✓
calc_y1 = xl_staff_ann * 0.75 * (1.075**0)
calc_y2 = xl_staff_ann * 0.75 * (1.075**1)
print(f"  Engine y1: {calc_y1:.5f} {'PASS' if abs(calc_y1-xl_staff_y1)<0.001 else 'FAIL'}")
print(f"  Engine y2: {calc_y2:.5f} {'PASS' if abs(calc_y2-xl_staff_y2)<0.001 else 'FAIL'}")

# --- Overhead costs (P&L rows 24-32) ---
# Excel: D24 = $C$24 * D13 (power = 2% of total revenue)
# Engine: c['pwr'] = r['T'] * s.pwr/100
xl_rev_y1_total_check = 768.525576
xl_pwr_y1 = 15.37051152  # 2% of 768.525576
calc_pwr = xl_rev_y1_total_check * 0.02
print(f"\n--- Overhead (Power) Year 1 ---")
print(f"  calc={calc_pwr:.8f} xl={xl_pwr_y1:.8f} {'PASS' if abs(calc_pwr-xl_pwr_y1)<0.0001 else 'FAIL'}")

# --- Pharmacy cost (P&L row 18) ---
# Excel: D18 = $C$18 * D10 (pharmacy cost = 70% of pharmacy revenue)
xl_pharm_rev_y1 = 169.068
xl_pharm_cost_y1 = 118.3476  # 70% of 169.068
calc_pharm = xl_pharm_rev_y1 * 0.70
print(f"\n--- Pharmacy Cost Year 1 ---")
print(f"  calc={calc_pharm:.4f} xl={xl_pharm_cost_y1:.4f} {'PASS' if abs(calc_pharm-xl_pharm_cost_y1)<0.001 else 'FAIL'}")

# --- Working Capital (TL&WC rows 72-76) ---
# Excel: D72 = P&L!D34 (total operating cost)
# D73 = D72 * 10% (working funds)
# D74 = SUM(P&L!D19:D23) * 10% (consumables = 10% of variable cost lines)
# D76 = D73 + D74 (total WC)
xl_op_cost_y1 = 592.2566011200001
xl_wf_y1 = 59.225660112  # 10% of op cost
xl_stock_y1 = 19.0975932  # 10% of SUM(D19:D23)
xl_wc_y1 = 78.32325331200002

# SUM(P&L!D19:D23) = OPD + Surgeries + Diagnostics + Other + Beds
xl_var_lines_y1 = 34.8192 + 81.7344 + 54.485448 + 2.1891239999 + 17.74776
print(f"\n--- Working Capital Year 1 ---")
print(f"  Variable lines sum: {xl_var_lines_y1:.6f}")
print(f"  Stock (10%): {xl_var_lines_y1*0.1:.6f} xl={xl_stock_y1:.6f} {'PASS' if abs(xl_var_lines_y1*0.1-xl_stock_y1)<0.001 else 'FAIL'}")
print(f"  WF (10% of op cost): {xl_op_cost_y1*0.1:.6f} xl={xl_wf_y1:.6f} {'PASS' if abs(xl_op_cost_y1*0.1-xl_wf_y1)<0.001 else 'FAIL'}")
print(f"  WC total: {xl_wf_y1+xl_var_lines_y1*0.1:.6f} xl={xl_wc_y1:.6f} {'PASS' if abs(xl_wf_y1+xl_var_lines_y1*0.1-xl_wc_y1)<0.001 else 'FAIL'}")

# CRITICAL: Engine uses C[y]['T'] * stk/100 for stock
# But Excel uses SUM(P&L!D19:D23) * 10% = variable cost lines only
# C[y]['T'] = total operating cost = 592.26
# SUM(D19:D23) = 190.975932 (variable lines only)
print(f"\n  ENGINE stock formula: C[y]['T'] * stk/100 = {xl_op_cost_y1*0.1:.4f}")
print(f"  EXCEL stock formula: SUM(D19:D23) * 10% = {xl_var_lines_y1*0.1:.4f}")
print(f"  DISCREPANCY: engine gives {xl_op_cost_y1*0.1:.4f}, Excel gives {xl_var_lines_y1*0.1:.4f}")
print(f"  BOTH WF and stock use 10% but of DIFFERENT bases!")

# --- DSCR (Ratios rows 28-43) ---
# Numerator: PAT + dep + iT + iW (but iW=0 in Year 1 per row 30)
# Denominator: iT + rp + iW
xl_pat_y1 = -100.29382169017617
xl_dep_y1 = 102.590435488
xl_iT_y1 = 164.57357068473604
xl_iW_y1_num = 0  # Year 1 iW in numerator = 0 (moratorium)
xl_iW_y1_den = 9.398790397440003  # Year 1 iW in denominator
xl_rp_y1 = 0  # Year 1 repayment = 0 (moratorium)

xl_dscr_num_y1 = xl_pat_y1 + xl_dep_y1 + xl_iT_y1 + xl_iW_y1_num
xl_dscr_den_y1 = xl_iT_y1 + xl_rp_y1 + xl_iW_y1_den
xl_dscr_y1 = xl_dscr_num_y1 / xl_dscr_den_y1
print(f"\n--- DSCR Year 1 ---")
print(f"  Numerator: {xl_dscr_num_y1:.6f}")
print(f"  Denominator: {xl_dscr_den_y1:.6f}")
print(f"  DSCR: {xl_dscr_y1:.6f} (Excel: 0.9591764085085823)")
print(f"  {'PASS' if abs(xl_dscr_y1-0.9591764085085823)<0.0001 else 'FAIL'}")

# --- Project IRR inflows (Ratios row 18) ---
# Excel C18 = P&L!D50 + P&L!D44 + P&L!D38 + P&L!D43
# = PAT + iT + dep + iW
xl_proj_irr_y1 = xl_pat_y1 + xl_iT_y1 + xl_dep_y1 + xl_iW_y1_den
print(f"\n--- Project IRR Year 1 inflow ---")
print(f"  calc={xl_proj_irr_y1:.6f} (Excel: 176.26897487999986)")
print(f"  {'PASS' if abs(xl_proj_irr_y1-176.26897487999986)<0.001 else 'FAIL'}")

# --- Equity IRR inflows (Ratios row 4) ---
# Excel C4 = P&L!D46 + P&L!D38 = PBT + dep (NOT PAT!)
# Wait - let me re-check: C4 = 'P&L'!D46+'P&L'!D38
xl_pbt_y1 = -100.29382169017617  # P&L row 46 = PBT (same as PAT in year 1 since tax=0)
xl_eq_irr_y1 = xl_pbt_y1 + xl_dep_y1
print(f"\n--- Equity IRR Year 1 inflow ---")
print(f"  Excel formula: P&L!D46 + P&L!D38 = PBT + dep")
print(f"  calc={xl_eq_irr_y1:.6f} (Excel: 2.2966137978238237)")
print(f"  {'PASS' if abs(xl_eq_irr_y1-2.2966137978238237)<0.001 else 'FAIL'}")

# Year 2 equity IRR
xl_pbt_y2 = 77.4349029382359
xl_dep_y2 = 92.68004740670001
xl_eq_irr_y2 = xl_pbt_y2 + xl_dep_y2
print(f"  Year 2: PBT+dep={xl_eq_irr_y2:.6f} (Excel: 170.1149503449359)")
print(f"  {'PASS' if abs(xl_eq_irr_y2-170.1149503449359)<0.001 else 'FAIL'}")

# CRITICAL: Engine uses PAT+dep+iW-rp for equity IRR
# Excel uses PBT+dep (= PAT+dep since tax=0 in y1, but different in y2+)
xl_pat_y2 = 54.20443205676513
xl_iW_y2 = 13.036686216192004
xl_rp_y2 = 152.38293581920004
xl_eq_irr_engine_y2 = xl_pat_y2 + xl_dep_y2 + xl_iW_y2 - xl_rp_y2
print(f"\n  ENGINE equity IRR y2: PAT+dep+iW-rp = {xl_eq_irr_engine_y2:.6f}")
print(f"  EXCEL equity IRR y2: PBT+dep = {xl_eq_irr_y2:.6f}")
print(f"  DISCREPANCY: {abs(xl_eq_irr_engine_y2-xl_eq_irr_y2):.4f}")

# --- Payback Period ---
# Excel Ratios B3 = MATCH(TRUE, B5:K5, 0) where B5:K5 = equity IRR flows >= 0
# Excel Cash Flow C31 = MATCH(TRUE, C30:M30, 0) where C30:M30 = closing cash >= 0
xl_eq_flows = [2.2966137978238237, 170.1149503449359, 346.02721100047154,
               426.3068988037112, 505.3320208369028, 583.0084846672945,
               659.2351409296773, 733.9032540564465, 806.8959333124349, 878.0875211573319]
print(f"\n--- Payback Period ---")
print(f"  Excel Ratios B3 = {2} (first year equity flow >= 0)")
print(f"  Equity flows: {[round(x,2) for x in xl_eq_flows]}")
print(f"  Year 1 flow: {xl_eq_flows[0]:.4f} >= 0? {xl_eq_flows[0]>=0}")
# So payback = 1 (first year is already positive)
# But Excel shows B3=2... let me check MATCH(TRUE, B5:K5, 0)
# B5 = B4>=0 = (equity_flow_y1 >= 0) = (2.296 >= 0) = TRUE
# So MATCH(TRUE, B5:K5, 0) = 1 (first match)
# But Excel shows B3=2... 
# Wait - B4 = -COP!B22 = -152.38 (initial outflow)
# So B5 = B4>=0 = (-152.38>=0) = FALSE
# C5 = C4>=0 = (2.296>=0) = TRUE → MATCH returns 2 (position 2 in B5:K5)
print(f"  B4 (initial) = -152.38 → B5=FALSE")
print(f"  C4 (year1 flow) = 2.296 → C5=TRUE → MATCH=2 → Payback=2 years")

# --- Building: HVAC formula ---
# Excel COP C44 = C42/100/2.5 = area/100/2.5 = area/250
# area = 40000 sqft, so TR = 40000/250 = 160
xl_area = 40000
xl_hvac_tr = xl_area / 100 / 2.5
print(f"\n--- HVAC TR ---")
print(f"  Excel: area/100/2.5 = {xl_hvac_tr} TR (Excel shows 160)")
# Engine: area / sqftPerTr where sqftPerTr = 250
xl_hvac_engine = xl_area / 250
print(f"  Engine: area/250 = {xl_hvac_engine} TR {'PASS' if xl_hvac_tr==xl_hvac_engine else 'FAIL'}")

# --- Vehicles ---
# Excel: Normal ambulance 1×12L, Two-wheeler 1×1.25L, Cardiac ambulance 0×28L
# Total = 12 + 1.25 = 13.25L
xl_veh = 13.25
print(f"\n--- Vehicles ---")
print(f"  Excel total: {xl_veh}L")
# Engine: s.v1 * 12 + s.v2 * 28 + s.v3 * 1.25
# Default: v1=1 (normal), v2=0 (cardiac), v3=1 (two-wheeler)
calc_veh = 1*12 + 0*28 + 1*1.25
print(f"  Engine (v1=1,v2=0,v3=1): {calc_veh}L {'PASS' if calc_veh==xl_veh else 'FAIL'}")

# --- Non-medical equipment ---
# Excel: Grand Total = 1740000, GST 18% = 313200, Contingency 2% = 34800, Total = 2088000
xl_nm_base = 1740000 / 100000  # 17.4L
xl_nm_gst = xl_nm_base * 0.18
xl_nm_cont = xl_nm_base * 0.02
xl_nm_total = xl_nm_base + xl_nm_gst + xl_nm_cont
print(f"\n--- Non-Medical Equipment ---")
print(f"  Base: {xl_nm_base}L, GST: {xl_nm_gst}L, Cont: {xl_nm_cont}L, Total: {xl_nm_total}L")
print(f"  Excel total: 20.88L")
# Engine: nmT = base * 1.18 * 1.02
calc_nm = xl_nm_base * 1.18 * 1.02
print(f"  Engine (base×1.18×1.02): {calc_nm:.4f}L {'PASS' if abs(calc_nm-20.88)<0.01 else 'FAIL'}")

# --- Furniture ---
# Excel Furniture sheet:
# E10 = SUM(E6:E9) = office+pharmacy+central+medical_records+eng + patient_areas
# Wait: E10 = SUM(E6:E9) but E4=office, E5=pharmacy, E6=central, E7=medical_records, E8=eng, E9=patient
# Actually E10 formula is =SUM(E6:E9) which is central+medical_records+eng+patient
# But E4=520000, E5=157000 are NOT in SUM(E6:E9)!
# Let me re-check: E10 = SUM(E6:E9) = E6+E7+E8+E9 = 200000+133000+15000+5495592 = 5843592
# But E4=520000 (office) and E5=157000 (pharmacy) are separate
# E11 = E10 * 0.18 (GST on E10 only)
# E12 = E10 + E11
# E13 = E12 * 0.05 (contingency)
# E14 = E12 + E13
print(f"\n--- Furniture ---")
xl_fu_office = 520000
xl_fu_pharmacy = 157000
xl_fu_central = 200000
xl_fu_medical_rec = 133000
xl_fu_eng = 15000
xl_fu_patient = 5495592
xl_fu_e10 = xl_fu_central + xl_fu_medical_rec + xl_fu_eng + xl_fu_patient  # SUM(E6:E9)
print(f"  E10 = SUM(E6:E9) = {xl_fu_e10} (central+medical_rec+eng+patient)")
print(f"  E4 (office) = {xl_fu_office} NOT in E10!")
print(f"  E5 (pharmacy) = {xl_fu_pharmacy} NOT in E10!")
xl_fu_gst = xl_fu_e10 * 0.18
xl_fu_e12 = xl_fu_e10 + xl_fu_gst
xl_fu_cont = xl_fu_e12 * 0.05
xl_fu_e14 = xl_fu_e12 + xl_fu_cont
xl_fu_total_lakh = xl_fu_e14 / 100000
print(f"  E14 (grand total) = {xl_fu_e14} = {xl_fu_total_lakh:.8f}L")
print(f"  Excel shows: 72.40210488L")
# But wait - E4 and E5 are referenced by formulas E4=D50, E5=D59
# And E10 = SUM(E6:E9) skips E4 and E5!
# So office and pharmacy furniture are NOT included in the GST/contingency calculation?
# Let me verify: 5843592 * 1.18 * 1.05 = 7240210.488 ✓
calc_fu = xl_fu_e10 * 1.18 * 1.05
print(f"  Verify: E10 * 1.18 * 1.05 = {calc_fu} {'PASS' if abs(calc_fu-7240210.488)<1 else 'FAIL'}")
print(f"  CRITICAL: Office (5.2L) and Pharmacy (1.57L) are EXCLUDED from GST/contingency!")
print(f"  Engine includes ALL lump sections in fBase, then applies GST+contingency to ALL")

# What does engine compute?
# fBase = patient_fu + ALL_lump + otFu
# For 100 beds, patient_fu ≈ 5495592/100000 = 54.95592L (but engine uses different bed mix)
# lump = 5.2 + 1.57 + 2.0 + 1.33 + 0.15 = 10.25L
# fGst = fBase * 18%
# fCont = (fBase + fGst) * 5%
# Engine applies GST+contingency to ALL including office+pharmacy
# Excel applies GST+contingency only to central+medical_rec+eng+patient (E6:E9)

# --- Pre-operative expenses ---
# Excel FINAL expenses C77 = 15.09L
# C76 = C73 + C74 + C75 = deposits + pre-marketing + site_office
# C73 = C83 = deposits+approvals = 200000+225000 = 425000 (2.0L + 2.25L)
# C74 = pre-marketing = 400000 (4.0L)
# C75 = site office = 684000 (6.84L)
# Total = 425000 + 400000 + 684000 = 1509000 = 15.09L
xl_pre = 15.09
xl_pre_deposits = 2.0 + 2.25  # 4.25L (deposits + insurance)
xl_pre_marketing = 4.0
xl_pre_site = 6.84  # 18 months × 0.38L/month
print(f"\n--- Pre-operative Expenses ---")
print(f"  Deposits+Insurance: {xl_pre_deposits}L")
print(f"  Pre-marketing: {xl_pre_marketing}L")
print(f"  Site office (18mo × 0.38): {xl_pre_site}L")
print(f"  Total: {xl_pre_deposits+xl_pre_marketing+xl_pre_site}L (Excel: {xl_pre}L)")
# Engine: pre = pre[0][1] + pre[1][1] + pre[2][1] + pre[3][1]*gest + custom
# pre[0]=deposits=2.0, pre[1]=insurance=2.25, pre[2]=pre-marketing=4.0, pre[3]=site=0.38
# gest=18 months
calc_pre = 2.0 + 2.25 + 4.0 + 0.38*18
print(f"  Engine: 2.0+2.25+4.0+0.38×18 = {calc_pre}L {'PASS' if abs(calc_pre-xl_pre)<0.01 else 'FAIL'}")

print("\n\n=== SUMMARY OF CRITICAL ISSUES ===")
print("""
1. EQUITY IRR FORMULA - CRITICAL BUG:
   Excel: Equity IRR flows = PBT + dep (P&L row 46 + P&L row 38)
   Engine: PAT + dep + iW - rp
   These differ because Excel uses PBT (before tax) not PAT (after tax)
   Year 2: Excel=170.11, Engine=54.20+92.68+13.04-152.38 = 7.54 → WRONG

2. STOCK (CONSUMABLES) FORMULA - CRITICAL BUG:
   Excel TL&WC D74 = SUM(P&L!D19:D23) * 10%
   = (OPD_cost + Surgery_cost + Diag_cost + Other_cost + Bed_cost) * 10%
   = 190.975932 * 10% = 19.0975932L ✓
   Engine: C[y]['T'] * stk/100 = 592.26 * 10% = 59.23L → WRONG (too high)
   
   Working Funds: Excel D73 = D72 * 10% = total_op_cost * 10% ✓ (engine correct)
   Stock: Excel D74 = SUM(P&L!D19:D23) * 10% (variable cost lines only)

3. FURNITURE GST/CONTINGENCY - MINOR DISCREPANCY:
   Excel applies GST(18%) + Contingency(5%) only to E10 = SUM(E6:E9)
   = central_stores + medical_records + eng + patient_areas (excludes office+pharmacy)
   Engine applies GST+contingency to ALL lump sections including office+pharmacy
   
4. PAYBACK PERIOD - LOGIC DIFFERENCE:
   Excel Ratios: MATCH(TRUE, B5:K5) where flows include initial outflow at B4
   B4=-152.38 (negative), C4=2.296 (positive) → MATCH=2 (year 1 is positive)
   Engine: cumulative equity flows crossing zero → gives year 1 (pbYear=1)
   Excel shows payback=2 but means "year 1 of operations" (position 2 in array)
""")
