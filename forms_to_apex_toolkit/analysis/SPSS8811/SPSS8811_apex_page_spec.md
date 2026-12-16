# SPSS8811 - APEX page spec (2026-12-16)

Report screen of SPSS8811.rdf (container marks of the declarations with a sea delivery order). Page 8811, no search
page, no DML. Generator scripts/gen_apex_spss8811.py (clone of gen_apex_spss8801.py), package
plsql/SPSS8811/spss8811_spec/body.sql 001, report SPSS8811_ARD 001 (scripts/gen_ard_spss_reports.py, entry SPSS8811).

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8811_HERO_TITLE, P8811_REPORT_NO, P8811_P_CURR_PORT_NAME, P8811_REPORT, P8811_MODULE_ID, P8811_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8811_P_PORT_CD (Popup LOV LOV_SD_PORTS, name = Additional Output P8811_P_PORT_NAME; hidden outside head office), P8811_P_DCLTN_STA_CD (static list 5 / 4, default 5), P8811_START_DT_COLL_DT / P8811_END_DT_COLL_DT (Hijri, locked unless status 5), P8811_START_DT / P8811_END_DT (Hijri, optional) |

Page 0: PRINT (REPORT_PRINT -> SPSS8811.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR ITEM303-307 = page 0
toolbar; P_LOV_PORT = Popup LOV; TITLE items = hero / f345 shell.

## ARD SPSS8811_ARD (8 params)
1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT, 4 START_DT_COLL_DT, 5 END_DT_COLL_DT ('YYYY-MM-MI'), 6 P_DCLTN_STA_CD,
7 P_MODULE_NAME, 8 P_REPORT_NO. whereord -> 3 branches by text flag (A status <> 5; B empty/5 no payment date;
C empty/5 + COLL_ORDERS). Marks 4 per line (repeating frame across-down), totals V_DCLTN_NBR / V_CNTNR_MRK. Portrait.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (SCREEN) / KEY-F4 PRINT_CHECK_VAL (PRINTER), identical otherwise | one PRINT | closed |
| D2 | P_DCLTN_STA_CD1, P_GRP_ID (+LOV), P_LIC_TYPE, P_LIC_NBR Visible No; sent to the RDF but never read | not converted | to confirm |
| D3 | no port filter in count or RDF; port names the report only | same | to confirm |
| D4 | status Poplist without initial value; empty or 5 -> count needs a payment date (COLL_ORDERS join), else "no rows" | default 5 (client condition needs a value), empty still allowed, same rule | to confirm |
| D5 | P_MODULE_NAME in the XML = "تقرير بوالص تخص وكيل الشحن / مالك على رحلة" (another form's text) | default title "تقرير علامات حاويات البيانات الجمركية" (invented), menu name wins | needs decision |
| D6 | one of the date pair empty -> BETWEEN NULL -> no rows; no end >= start check | same | to confirm |
| D7 | report status 5 without payment date omits COLL_ORDERS, but count already refused it | ARD keeps branch B (unreachable from the page) | closed |
| D8 | COLL_DT compared as TO_CHAR 'YYYY-MM-MI' with Hijri parameter (COLL_DT may be Gregorian) | same as Forms | to confirm |
| D9 | RDF without DISTINCT: a mark repeats per DO item; totals count rows | same | to confirm |
