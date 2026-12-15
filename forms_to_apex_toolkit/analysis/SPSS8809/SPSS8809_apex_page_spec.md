# SPSS8809 - APEX page spec (2026-12-15)

Report screen "إحصائية بالمعاملات المفسوحة" (SPSS8809.rdf -> SPSS8809_ARD of 2026-12-06). Page 8809, no search page, no DML.
Generator scripts/gen_apex_spss8809.py (clone of gen_apex_spss8808.py), package plsql/SPSS8809/spss8809_spec/body.sql 001.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8809_HERO_TITLE, P8809_REPORT_NO, P8809_P_CURR_PORT_NAME, P8809_REPORT, P8809_MODULE_ID, P8809_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8809_PORT (Popup LOV LOV_SD_PORTS, name = Additional Output P8809_PORT_NAME; hidden outside head office), P8809_START_DT, P8809_END_DT (Hijri, required) |

Page 0: PRINT (REPORT_PRINT -> SPSS8809.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR buttons ITEM303-307 = page 0 toolbar.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (END_DT + 1, SCREEN) / KEY-PRINT, KEY-F4 PRINT_CHECK_VAL (no + 1, PRINTER) | one PRINT, follows CHECK_VAL (+ 1 in SPSS8809_ARD) | to confirm |
| D2 | PORT = List Item from SD_PORTS, default P_CURR_PORT_CD (99 at head office) | Popup LOV LOV_SD_PORTS + name; empty -> 99; port 99 = ARD filters port_cd = 99 as Forms | to confirm |
| D3 | P_DCLTN_TYPE (Visible No, always 0, unused by the RDF) | not converted | closed |
| D4 | no end >= start check | none added | to confirm |
| D5 | unknown P_CURR_PORT_CD -> ORA-01403 | name empty | suggestion |
