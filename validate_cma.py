"""
Comprehensive CMA Excel validation script.
Extracts key values from ALL sheets and prints them for cross-checking
against plan_engine.dart logic.
"""
import openpyxl
from openpyxl.utils import get_column_letter

WB_V = openpyxl.load_workbook('Final CMA Report calculation sheet.xlsx', data_only=True)
WB_F = openpyxl.load_workbook('Final CMA Report calculation sheet.xlsx', data_only=False)

def v(sheet, row, col):
    """Get computed value from sheet."""
    return WB_V[sheet].cell(row, col).value

def f(sheet, row, col):
    """Get formula from sheet."""
    return WB_F[sheet].cell(row, col).value

def dump_range(sheet, r1, r2, label=''):
    ws = WB_V[sheet]
    print(f'\n--- {sheet} {label} rows {r1}-{r2} ---')
    for row in ws.iter_rows(min_row=r1, max_row=r2):
        vals = [(get_column_letter(c.column), c.value) for c in row if c.value is not None]
        if vals:
            print(f'  Row {row[0].row}: {vals}')

def dump_formulas(sheet, r1, r2, label=''):
    ws = WB_F[sheet]
    print(f'\n--- {sheet} FORMULAS {label} rows {r1}-{r2} ---')
    for row in ws.iter_rows(min_row=r1, max_row=r2):
        for c in row:
            if isinstance(c.value, str) and c.value.startswith('='):
                print(f'  {get_column_letter(c.column)}{c.row}: {c.value}')

# ============================================================
# 1. ASSUMPTIONS sheet
# ============================================================
print('\n' + '='*60)
print('ASSUMPTIONS SHEET')
print('='*60)
dump_range('Assumptions', 1, 60)
dump_formulas('Assumptions', 1, 60)

# ============================================================
# 2. COP (Cost of Project)
# ============================================================
print('\n' + '='*60)
print('COP SHEET')
print('='*60)
dump_range('COP', 1, 60)
dump_formulas('COP', 1, 60)

# ============================================================
# 3. FINAL REVENUE MODEL
# ============================================================
print('\n' + '='*60)
print('FINAL REVENUE MODEL')
print('='*60)
dump_range('final revenue model', 1, 100)
dump_formulas('final revenue model', 1, 100)

# ============================================================
# 4. FINAL EXPENSES
# ============================================================
print('\n' + '='*60)
print('FINAL EXPENSES')
print('='*60)
dump_range('FINAL expenses', 1, 90)
dump_formulas('FINAL expenses', 1, 90)

# ============================================================
# 5. P&L
# ============================================================
print('\n' + '='*60)
print('P&L SHEET')
print('='*60)
dump_range('P&L', 1, 50)
dump_formulas('P&L', 1, 50)

# ============================================================
# 6. RATIOS
# ============================================================
print('\n' + '='*60)
print('RATIOS SHEET')
print('='*60)
dump_range('Ratios', 1, 70)
dump_formulas('Ratios', 1, 70)

# ============================================================
# 7. BS (Balance Sheet)
# ============================================================
print('\n' + '='*60)
print('BALANCE SHEET')
print('='*60)
dump_range('BS', 1, 35)
dump_formulas('BS', 1, 35)

# ============================================================
# 8. TL & WC
# ============================================================
print('\n' + '='*60)
print('TL & WC SHEET')
print('='*60)
dump_range('TL & WC', 1, 100)
dump_formulas('TL & WC', 1, 100)

# ============================================================
# 9. CASH FLOW
# ============================================================
print('\n' + '='*60)
print('CASH FLOW SHEET')
print('='*60)
dump_range('Cash Flow', 1, 35)
dump_formulas('Cash Flow', 1, 35)

# ============================================================
# 10. DEPRECIATION
# ============================================================
print('\n' + '='*60)
print('DEPRECIATION SHEET')
print('='*60)
dump_range('Depreciation', 1, 30)
dump_formulas('Depreciation', 1, 30)

# ============================================================
# 11. FURNITURE
# ============================================================
print('\n' + '='*60)
print('FURNITURE SHEET')
print('='*60)
dump_range('Furniture ', 1, 50)
dump_formulas('Furniture ', 1, 50)

# ============================================================
# 12. AMBULANCE AND VEHICLE
# ============================================================
print('\n' + '='*60)
print('AMBULANCE AND VEHICLE SHEET')
print('='*60)
dump_range('Amulance and Vehicle ', 1, 15)
dump_formulas('Amulance and Vehicle ', 1, 15)

# ============================================================
# 13. NON MEDICAL EQUIPMENT
# ============================================================
print('\n' + '='*60)
print('NON MEDICAL EQUIPMENT SHEET')
print('='*60)
dump_range('non medical equipment', 1, 45)
dump_formulas('non medical equipment', 1, 45)

# ============================================================
# 14. MEDICAL EQUIPMENT (if present)
# ============================================================
try:
    dump_range('MEDICAL EQUI.', 1, 80)
    dump_formulas('MEDICAL EQUI.', 1, 80)
except:
    print('\nMEDICAL EQUI. sheet not found or different name')

# ============================================================
# 15. FINAL EQUIPMENT LIST (if present)
# ============================================================
try:
    dump_range('final equipment list', 1, 80)
    dump_formulas('final equipment list', 1, 80)
except:
    print('\nfinal equipment list sheet not found')

print('\n\nDONE')
