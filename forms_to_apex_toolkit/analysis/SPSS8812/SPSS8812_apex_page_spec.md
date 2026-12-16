# SPSS8812 - APEX page spec (2026-12-16)

Report screen "إحصائية بالمعاملات المفسوحة" (SPSS8812.rdf -> SPSS8812_ARD, new). Page 8812, no search page, no DML.
Generator scripts/gen_apex_spss8812.py (clone of gen_apex_spss8809.py: same form), package plsql/SPSS8812/spss8812_spec/body.sql 001.
ARD: entry SPSS8812 in scripts/gen_ard_spss_reports.py (matrix day x declaration category, CS_SUM_ISN total row; 5 params).

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8812_HERO_TITLE, P8812_REPORT_NO, P8812_P_CURR_PORT_NAME, P8812_REPORT, P8812_MODULE_ID, P8812_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8812_PORT (Popup LOV LOV_SD_PORTS, name = Additional Output P8812_PORT_NAME; hidden outside head office), P8812_START_DT, P8812_END_DT (Hijri, required) |

Page 0: PRINT (REPORT_PRINT -> SPSS8812.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR buttons ITEM303-307 = page 0 toolbar.
TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE / PORT_TITLE = f345 hero and footer (parity MISSING lines explained here).

## Report (SPSS8812_ARD)
P_PARAMETER1 port, 2 / 3 START_DT / END_DT Hijri 'YYYY-MM-MI' (compared as DATE, as the RDF), 4 P_MODULE_NAME, 5 P_REPORT_NO.
Query CG$Q_DCLTN_GATE_TRAN verbatim; columns = categories found (ordered by TYPE_NAME), rows = CLRNC_DT ascending, last row
الـمـجـمـــــوع (CS_SUM_ISN); subtitle CF_date; landscape.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (SCREEN) / KEY-PRINT, KEY-F4 PRINT_CHECK_VAL (PRINTER), same parameters | one PRINT (PDF in a new tab) | to confirm |
| D2 | PORT = List Item from SD_PORTS, default P_CURR_PORT_CD (99 at head office) | Popup LOV LOV_SD_PORTS + name; empty -> 99; port 99 = RDF filters port_cd = 99 as Forms | to confirm |
| D3 | no end >= start check | none added | to confirm |
| D4 | RDF CLRNC_DT / COLL_DT BETWEEN START_DT AND END_DT (DATE) | same; a time part on the end day is cut at 00:00 | to confirm |
| D5 | P_DCLTN_TYPE (Visible No, PRINT sends 0, unused by the RDF) | not converted | closed |
| D6 | unknown P_CURR_PORT_CD -> ORA-01403 | name empty | suggestion |
| D7 | matrix across frame G_TYPE_NAME (default break order) | columns ordered by TYPE_NAME | to confirm |
