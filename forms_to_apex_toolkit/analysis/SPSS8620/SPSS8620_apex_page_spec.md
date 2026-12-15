# SPSS8620 - APEX page spec (2026-12-15)

Report parameter form of SPSS8620.rdf - تقرير بالبوالص المسافنة على مانفيستات الصادر (module 2816).
Model: gen_apex_spss8501.py (port, manifest Popup LOV, Hijri period) + the type list of gen_apex_spss8610.py.
Generator scripts/gen_apex_spss8620.py, package plsql/SPSS8620 001, ARD SPSS8620_ARD (scripts/gen_ard_spss_reports.py,
8 params, same CG$Q_TRNSHPMT_ITEMS as SPSS8610 grouped by export manifest). LOV SPSS8620_MANIFESTS
(LOV_APX.LOV_MANIFEST_NUMBERS), LOV_SD_PORTS reused. LOV_APX / FORMS_APX unchanged.

## Layout (page 8620)
| Region | Items |
|---|---|
| HERO | P8620_REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL (hidden) |
| CALLING_PARAMETERS | P_PORT_CD (Popup LOV, head office only) + P_PORT_NAME / P_MFST_TYPE (STATIC2 2,5) + P_MFST_NBR (Popup LOV) + P_MFST_DT (Additional Output) / START_DT + END_DT (Hijri, optional) |

Page 0: PRINT / CLEAR / BACK. PRINT -> FOS SPSS8620.PRINT_CHECK_VAL -> ardpdf link -> new tab.
Buttons P_LOV_PORT / LOV_MFST_NBR = Popup LOVs; TOOLBAR ITEM303-307 = page 0 buttons.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4 PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN), same code | one PRINT | standard |
| D2 | P_MFST_NBR typed or from LOV_VSSL_MFSTS | Popup LOV, date = Additional Output (readonly) | rule |
| D3 | KEY-LISTVAL: PORT := :P_PORT_CD only when NULL, else user port (inverted IF, as SPSS8610) | list on the chosen port (cascade) | decision |
| D4 | head office with empty port counts on 99 (no rows) | port required at head office | confirm |
| D5 | Add_Parameter 'P_CURR_PORT_CD ' (trailing blank) | ARD P_PARAMETER1 = port | confirm |
| D6 | P_MFST_TYPE filled by V_MFST_TYPE from CG_REF_CODES 2/5, after the manifest | STATIC2 2/5, before the manifest | confirm |
| D7 | module 2816 shared, XML P_MODULE_NAME = SPSS8150 text | title of the form name | decision |
| D8 | count in period mode: LOAD_PERMITS of the port with no type and no TRANSHP_ITEMS; report adds MFST_TYPE IN (2,5) + transshipment joins | count as Forms, report as RDF (count > 0, empty report possible) | confirm |
| D9 | RDF without ORDER BY | ORDER BY the break keys | standard |
| D10 | no manifest and no period = every export manifest of the port | kept | confirm |
