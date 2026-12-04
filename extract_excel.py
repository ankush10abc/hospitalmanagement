import openpyxl, sys

wb = openpyxl.load_workbook(
    r'C:\Users\dell\AndroidStudioProjects\hospitalmanagement\Final CMA Report calculation sheet.xlsx',
    data_only=True
)

sheets_to_dump = [
    'Assumptions', 'COP', 'final revenue model', 'FINAL expenses',
    'P&L', 'Ratios', 'BS', 'TL & WC', 'Cash Flow', 'Depreciation',
    'Furniture ', 'Amulance and Vehicle ', 'non medical equipment',
    'final equipment list', 'MEDICAL EQUI.'
]

out = open('excel_dump.txt', 'w', encoding='utf-8')

for name in sheets_to_dump:
    ws = wb[name]
    out.write(f'\n\n{"="*60}\nSHEET: {name}\n{"="*60}\n')
    for row in ws.iter_rows(min_row=1, max_row=200, values_only=True):
        if any(v is not None for v in row):
            out.write(str(row) + '\n')

out.close()
print("Done. See excel_dump.txt")
