# SPSS8309 - APEX page spec (2026-12-10)

Report screen «تقرير متابعة البضائع المتبقيه بمخازن منطقة الإيداع» (SC_SYSTEM_OBJECTS 4035). Generator
`scripts/gen_apex_spss8309.py` (clone of gen_apex_spss8190.py), package `plsql/SPSS8309` 001, report SPSS8309_ARD 001
(`scripts/gen_ard_spss_reports.py`).

## Layout
| Page 8309 | Content |
|---|---|
| HERO | P8309_REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8309_P_PORT_CD Popup LOV LOV_SD_PORTS (+ Additional Output P8309_P_PORT_NAME), hidden outside head office |
| Page 0 | PRINT / CLEAR / BACK; REPORT_PRINT -> SPSS8309.PRINT_CHECK_VAL -> ardpdf link in a new tab |

ARD parameters: 1 P_CURR_PORT_CD, 2 P_MODULE_NAME, 3 P_REPORT_NO.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (screen) / KEY-F4 PRINT_CHECK_VAL (printer), same count | one PRINT button | done |
| D2 | count filters port NVL(P_PORT_CD, user port); RDF query has no port filter | ARD filters the port as the count | to confirm |
| D3 | RDF inner-joins BA_RPKG_RSLTD_ITEMS (RSLTD_QTY_BALC > 0): a stored item never repackaged is not shown even with PKGS_QTY_BALC > 0 | kept | needs decision |
| D4 | labels «م.تغليف» on the stored item, «م.تخزين» on the resulting item (look swapped) | kept as RDF | to confirm |
| D5 | P_MODULE_NAME default = «تقرير بوالص تخص وكيل الشحن / مالك على رحلة» (copied from another form) | title from SC_SYSTEM_OBJECTS 4035 | done |
| D6 | PU V_MFST_TYPE fills P_MFST_TYPE, not an item of the form, never called | dropped | done |
| D7 | duplicated T7 link conditions / unused 2nd PKG_TYPES columns in the count | written once | done |
| D8 | CG$CF_* raise NO_DATA_FOUND on an unknown code | return NULL | done |
| D9 | RDF without ORDER BY | ORDER BY the break columns | done |
| D10 | head office (99) without a port: count on port 99 = no rows | kept (message) | to confirm |
