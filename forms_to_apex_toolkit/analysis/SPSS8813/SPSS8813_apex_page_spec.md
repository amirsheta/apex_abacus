# SPSS8813 - APEX page spec (2026-12-16)

Report screen "إحصائية بالمعاملات المفسوحة" (SPSS8813.rdf -> SPSS8813_ARD, new). Page 8813, no search page, no DML.
Generator scripts/gen_apex_spss8813.py (clone of gen_apex_spss8812.py: same form), package plsql/SPSS8813/spss8813_spec/body.sql 001.
ARD: entry SPSS8813 in scripts/gen_ard_spss_reports.py (row per clearance day, 6 counts, CS_1..CS_6 total row; 5 params).

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8813_HERO_TITLE, P8813_REPORT_NO, P8813_P_CURR_PORT_NAME, P8813_REPORT, P8813_MODULE_ID, P8813_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8813_PORT (Popup LOV LOV_SD_PORTS, name = Additional Output P8813_PORT_NAME; hidden outside head office), P8813_START_DT, P8813_END_DT (Hijri, required) |

Page 0: PRINT (REPORT_PRINT -> SPSS8813.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR buttons ITEM303-307 = page 0 toolbar.
TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE / PORT_TITLE = f345 hero and footer (parity MISSING lines explained here).

## Report (SPSS8813_ARD)
P_PARAMETER1 port, 2 / 3 START_DT / END_DT Hijri 'YYYY-MM-MI' (compared as DATE, as the RDF), 4 P_MODULE_NAME, 5 P_REPORT_NO.
Q_2 (DISTINCT CLRNC_DT of the port in the period) = rows ascending; per day Q_3 containers, Q_4 typical containers
(20 ft = 1 else 2), Q_5 BLs, Q_7 cars, CF_1 packages (SUM_ISN44) + weight in tons (SUM_ISN66), all verbatim with the link
CLRNC_DTnn = CLRNC_DT0 as WHERE; columns التاريخ | عدد الحاويات | النمطية | البوالص | الطرود | السيارات | الوزن بالطن;
last row الـمـجـمـــــوع (CS_1..CS_6); subtitle CF_date; landscape.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (SCREEN) / KEY-PRINT, KEY-F4 PRINT_CHECK_VAL (PRINTER), same parameters | one PRINT (PDF in a new tab) | to confirm |
| D2 | PORT = List Item from SD_PORTS, default P_CURR_PORT_CD (99 at head office) | Popup LOV LOV_SD_PORTS + name; empty -> 99; port 99 = RDF filters port_cd = 99 as Forms | to confirm |
| D3 | no end >= start check | none added | to confirm |
| D4 | RDF CLRNC_DT BETWEEN START_DT AND END_DT (DATE) | same; a time part on the end day is cut at 00:00 | to confirm |
| D5 | P_DCLTN_TYPE (Visible No, PRINT sends 0, unused by the RDF) | not converted | closed |
| D6 | unknown P_CURR_PORT_CD -> ORA-01403 | name empty | suggestion |
| D7 | CF_1: V_WT1 - V_WT2 + V_WT3 + V_WT4 (any part NULL -> NULL -> printed 0 by valueIfNull) | kept verbatim | to confirm |
| D8 | Q_4 / Q_5 / Q_7 take MIN(CLRNC_DT) over all gate rows (not the period), the day of first clearance | kept verbatim | to confirm |
| D9 | RDF runs 5 linked queries + CF_1 per day (heavy on long periods) | same, one loop per day | suggestion |
