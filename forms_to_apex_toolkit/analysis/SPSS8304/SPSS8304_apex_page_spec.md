# SPSS8304 - APEX page spec (report screen)

Form SPSS8304.fmb (تقرير بوالص مانفيست محالة الى منطقة الإيداع, module 2816) -> page 8304, generator
`scripts/gen_apex_spss8304.py` (clone of gen_apex_spss8191.py), package `plsql/SPSS8304` 001, report
`SPSS8304_ARD` 001 (`scripts/gen_ard_spss_reports.py`). No search page, no DML, LOV_APX / FORMS_APX unchanged.

## Layout
| Region | Items |
|---|---|
| Hero (TITLE) | P8304_REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL (hidden) |
| CALLING_PARAMETERS | PORT (Popup LOV LOV_SD_PORTS + PORT_NAME output; hidden outside head office), MFST_TYPE (Select List LOV_MFST_TYPES, default 1), MFST_NBR (Popup LOV SPSS8304_MANIFESTS, cascade PORT + MFST_TYPE, outputs MFST_DT / VSSL_ARBC_NAME), MFST_DT, VSSL_ARBC_NAME |

DAs: PORT HIDE, PORT WHEN-VALIDATE-ITEM, MFST_TYPE WHEN-LIST-CHANGED (clear number/date), MFST_NBR POST-CHANGE (clear outputs), REPORT_PRINT (FOS SPSS8304.PRINT_CHECK_VAL -> window.open).

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F4/F5 = CHECK_VAL (count + SCREEN); KEY-PRINT runs without count; PU PRINT_CHECK_VAL (other count, MARK_REQ goods) never called | PRINT = CHECK_VAL |
| D2 | PORT List Item; := user port in WHEN-CREATE-RECORD for every user | Popup LOV; empty at head office, user port elsewhere |
| D3 | Form sends the port as P_CURR_PORT_CD; RDF filters NVL(:P_PORT_CD) (never sent -> all ports) | ARD param 1 = port filter, param 5 = user port for the header |
| D4 | MFST_NBR typed + LOV form LOV_VSSL_MFSTS | Popup LOV, no manual entry |
| D5 | CF_1 domain 'SHPMT TYPE' (space) - other reports use SHPMT_TYPE | kept as RDF |
| D6 | STRG_NBR / STRG_DT: TOO_MANY_ROWS unhandled; STRG_DT has no date filter (:MFST_DT = :MFST_DT) | TOO_MANY_ROWS -> NULL; filter kept as RDF |
| D7 | one manifest / one BL per page (maxRecordsPerPage 1) | BLs one after the other |
| D8 | messages: count 0 -> ' لا توجد سجلا ت تحقق المطلوب ' | 'لا توجد سجلات تحقق المطلوب'; empty manifest -> same message |
| D9 | vessel name not in the form | shown from the LOV output |
