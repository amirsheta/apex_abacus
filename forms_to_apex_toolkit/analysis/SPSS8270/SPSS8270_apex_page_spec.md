# SPSS8270 — APEX page spec (2026-12-10)

Form: SPSS8270.fmb — تقرير رحلات نقل إرساليات إلى جمرك آخر (القطار) خلال فترة; report SPSS8270.rdf → SPSS8270_ARD.
Generator: scripts/gen_apex_spss8270.py (clone of gen_apex_spss8260.py). Package SPSS8270 001.

## Layout (page 8270)
| Region | Items |
|---|---|
| HERO | P8270_REPORT (flag), HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL |
| CALLING_PARAMETERS | P8270_P_PORT_CD (Popup LOV LOV_SD_PORTS → P_PORT_NAME), START_DT, END_DT (Hijri) |

Page 0: PRINT / CLEAR / BACK. DA REPORT_PRINT → SPSS8270.PRINT_CHECK_VAL → ardpdf link → new tab.
ARD parameters: 1 P_PORT_CD, 2 START_DT, 3 END_DT ('YYYY-MM-MI'), 4 P_CURR_PORT_CD, 5 P_MODULE_NAME, 6 P_REPORT_NO.

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F4/F5 = CHECK_VAL (DESTYPE SCREEN); PRINT_CHECK_VAL (PRINTER) not called | PRINT button = CHECK_VAL |
| D2 | P_PORT_CD empty, required by WHEN-VALIDATE-ITEM | starts with the user port; check in PRINT_CHECK_VAL |
| D3 | period compared 'RRRR-MM-MI' (year-month-minute) | kept |
| D4 | CHECK_VAL does not send P_CURR_PORT_CD → RDF header port = default 30 | user port sent as header port |
| D5 | P_REPORT_FILE2 (SPSS8280), P_CURR_PORT_CD2, FLAG_DT | not used (RDF ignores them) |
| D6 | count uses inner joins, RDF outer joins | kept (voyage without items → no report) |
| D7 | RDF break groups CG$G_G1 > manifest > BL > item | GROUP BY + COUNT(DISTINCT); letter shown as NBR / SUB |
