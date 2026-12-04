import openpyxl, json

wb_val  = openpyxl.load_workbook(r'Final CMA Report calculation sheet.xlsx', data_only=True)
wb_form = openpyxl.load_workbook(r'Final CMA Report calculation sheet.xlsx', data_only=False)

SHEETS = {
    'Assumptions':          (1, 60),
    'COP':                  (1, 60),
    'final revenue model':  (1, 100),
    'FINAL expenses':       (1, 90),
    'P&L':                  (1, 50),
    'Ratios':               (1, 70),
    'BS':                   (1, 35),
    'TL & WC':              (1, 100),
    'Cash Flow':            (1, 35),
    'Depreciation':         (1, 30),
    'Furniture ':           (1, 50),
    'Amulance and Vehicle ':(1, 15),
    'non medical equipment':(1, 45),
}

out = {}
for name, (r1, r2) in SHEETS.items():
    ws_v = wb_val[name]
    ws_f = wb_form[name]
    rows = []
    for rv, rf in zip(ws_v.iter_rows(min_row=r1, max_row=r2),
                      ws_f.iter_rows(min_row=r1, max_row=r2)):
        row_data = []
        has = False
        for cv, cf in zip(rv, rf):
            v = cv.value
            f = cf.value
            formula = f if (isinstance(f, str) and f.startswith('=')) else None
            if v is not None or formula:
                has = True
            row_data.append({'v': v, 'f': formula})
        if has:
            rows.append(row_data)
    out[name] = rows

with open('formulas.json', 'w', encoding='utf-8') as fp:
    json.dump(out, fp, ensure_ascii=False, default=str, indent=1)
print('Done -> formulas.json')
