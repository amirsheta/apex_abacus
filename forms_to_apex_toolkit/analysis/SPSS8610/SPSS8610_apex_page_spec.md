# SPSS8610 - APEX page spec (2026-12-15)

Report parameter form of SPSS8610.rdf - تقرير بالبوالص المسافنة الواردة على مانفيست محدد (module 2816).
Model: gen_apex_spss8191.py (same items). Generator scripts/gen_apex_spss8610.py, package plsql/SPSS8610 001,
ARD SPSS8610_ARD (scripts/gen_ard_spss_reports.py, 6 params). LOV SPSS8610_MANIFESTS (LOV_APX.LOV_MANIFEST_NUMBERS),
LOV_SD_PORTS reused. LOV_APX / FORMS_APX unchanged.

## Layout (page 8610)
| Region | Items |
|---|---|
| HERO | P8610_REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL (hidden) |
| CALLING_PARAMETERS | P_PORT_CD (Popup LOV, head office only) + P_PORT_NAME / P_MFST_TYPE (STATIC2 1,4) + P_MFST_NBR (Popup LOV) + START_DT (Additional Output) |

Page 0: PRINT / CLEAR / BACK (report_toolbar.py). PRINT -> FOS SPSS8610.PRINT_CHECK_VAL -> ardpdf link -> new tab.
Buttons P_LOV_PORT / LOV_MFST_NBR = Popup LOVs; TOOLBAR ITEM303-307 = page 0 buttons.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4 PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN), same code | one PRINT (PRINT_CHECK_VAL) | standard |
| D2 | P_MFST_NBR / START_DT typed or from LOV_VSSL_MFSTS | Popup LOV, date = Additional Output (readonly) | rule |
| D3 | KEY-LISTVAL: PORT := :P_PORT_CD only when NULL, else user port (inverted IF) | list on the chosen port (cascade) | decision |
| D4 | head office with empty port counts on 99 (no rows) | port required at head office | confirm |
| D5 | Add_Parameter 'P_CURR_PORT_CD ' (trailing blank) | ARD P_PARAMETER1 = port | confirm |
| D6 | P_MFST_TYPE list 1 / 4 after the manifest | STATIC2 1 / 4, placed before the manifest (cascade parent) | confirm |
| D7 | module 2816 shared with SPSS8150 / 8191 / 8501 | title from P_MODULE_NAME | confirm |
| D8 | count: TRI + LP + VBI + VB only; RDF adds inner L_VM / L_SHP / VM / L_SHP2 | count as Forms, report as RDF | confirm |
| D9 | RDF without ORDER BY | ORDER BY the break keys | standard |
| D10 | TRI.MFST_DT = :START_DT (exact) | compared on the day YYYY-MM-MI | standard |
