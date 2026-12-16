# SPSS8814 - APEX page spec (2026-12-16)

Report screen "إحصائية بالمعاملات المفسوحة" (form title; RDF title "إحصائية بالمعاملات والبضائع المفسوحة" - the page sends
its hero title as P_MODULE_NAME). SPSS8814.rdf -> SPSS8814_ARD (new). Page 8814, no search page, no DML.
Generator scripts/gen_apex_spss8814.py (clone of gen_apex_spss8813.py: same form), package plsql/SPSS8814/spss8814_spec/body.sql 001.
ARD: entry SPSS8814 in scripts/gen_ard_spss_reports.py (row per gate x clearance day: containers + weight; 5 params).

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8814_HERO_TITLE, P8814_REPORT_NO, P8814_P_CURR_PORT_NAME, P8814_REPORT, P8814_MODULE_ID, P8814_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8814_PORT (Popup LOV LOV_SD_PORTS, name = Additional Output P8814_PORT_NAME; hidden outside head office), P8814_START_DT, P8814_END_DT (Hijri, required) |

Page 0: PRINT (REPORT_PRINT -> SPSS8814.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR buttons ITEM303-307 = page 0 toolbar.
TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE / PORT_TITLE = f345 hero and footer (parity MISSING lines explained here).
CHECK_VAL differs from 8813: it counts DCLTN_GATE_TRANS of :PORT in the period first and runs the report only when > 0;
the report parameter is P_PORT_CD (8813: P_CURR_PORT_CD).

## Report (SPSS8814_ARD)
P_PARAMETER1 P_PORT_CD, 2 / 3 START_DT / END_DT Hijri 'YYYY-MM-MI' (compared as DATE, as the RDF), 4 P_MODULE_NAME, 5 P_REPORT_NO.
Q_2 (DISTINCT CLRNC_DT0, GATE_NBR of the port in the period) breaks into G_GATE_NBR (gate) > G_CLRNC_DT0 (day);
per gate x day: Q_3 container count (SUM_ISN11 -> CS_11, valueIfNull 0) and Q_1 weight (sum_CLRD_WT -> CS_2), both verbatim
with the links GATE_NBR / CLRNC_DT as WHERE. CF_gate_name = PORT_GATES.GATE_NAME (NULL on error). R_1 hides a NULL gate.
Columns البوابة | التاريخ | عدد الحاويات | الوزن; last row الإجمالي (CS_1, CS_3); subtitle CF_date; A4 landscape (main section 792 wide).

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (SCREEN) / KEY-PRINT, KEY-F4 PRINT_CHECK_VAL (PRINTER), same parameters | one PRINT (PDF in a new tab) | to confirm |
| D2 | PORT = List Item from SD_PORTS, default P_CURR_PORT_CD (99 at head office) | Popup LOV LOV_SD_PORTS + name; empty -> 99 | to confirm |
| D3 | no end >= start check | none added | to confirm |
| D4 | RDF CLRNC_DT BETWEEN START_DT AND END_DT (DATE) | same | to confirm |
| D5 | V_COUNT = 0 -> nothing happens, no message | message 'لا يوجد سجلات تحقق المطلوب' | to confirm |
| D6 | P_DCLTN_TYPE (sent 0, unused by the RDF) | not converted | closed |
| D7 | unknown P_CURR_PORT_CD -> ORA-01403 | name empty | suggestion |
| D8 | gate name F_1 printed once per gate frame | gate name repeated on each day row of the gate | to confirm |
| D9 | Q_1 weight: SELECT DISTINCT date, gate, weight + UNION -> two equal weights on one gate/day count once | kept verbatim | to confirm |
| D10 | CS_2 / CS_3 weight have no valueIfNull | empty cell when no weight (counts print 0) | to confirm |
