"""Extract key financial values from Surat 120-bed Excel for validation."""
import openpyxl

wb = openpyxl.load_workbook(
    r'Surat New updated Latest 120 bedswithoutland.xlsx', data_only=True
)

def dump(sheet_name, max_cells=100):
    ws = wb[sheet_name]
    cells = [(c.coordinate, c.value) for row in ws.iter_rows() for c in row if c.value is not None]
    print(f'\n=== {sheet_name} ({len(cells)} cells) ===')
    for coord, val in cells[:max_cells]:
        print(f'  {coord}: {repr(val)}')

for s in wb.sheetnames:
    dump(s, 80)
