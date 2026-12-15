# SPSS8805 - APEX page spec (report page 8805)

Form SPSS8805.fmb = parameter form of SPSS8805.rdf (cleared declarations per clearance day DECLARATIONS.CLRNC_DT,
DCLTN_TYPE_CD 1 / 2, of one port and an optional inspection group: containers / without containers / cars / livestock /
totals). Generator `scripts/gen_apex_spss8805.py` (clone of gen_apex_spss8804.py + P_GROUP_ID), package
`plsql/SPSS8805` 001, ARD `SPSS8805_ARD` (entry SPSS8805 in `scripts/gen_ard_spss_reports.py`, 6 params). LOV_APX 052:
new LOV_PORT_DECLARATION_GROUPS (PU GROUPS1), previous version rollback/LOV_APX/v051.

## Layout
- Hero: P8805_HERO_TITLE, P8805_P_CURR_PORT_NAME (PORT_TITLE), P8805_REPORT_NO.
- Region CALLING_PARAMETERS: PORT (Select List LOV_SD_PORTS = PU PORTS, value P_CURR_PORT_CD, hidden outside head office);
  START_DT / END_DT (Hijri, required by CHECK_VAL); P_DCLTN_TYPE (static 0 وارد / 1 صادر, default 0, not sent);
  P_GROUP_ID (Select List LOV_PORT_DECLARATION_GROUPS, cascading on P8805_PORT, empty = every group, sent as P_GROUP_ID).
- TOOLBAR ITEM303-307 = page 0 PRINT / CLEAR / BACK; TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE / PORT_TITLE = f345 hero / header.
- Labels without tatweel / colon (forms_parity label lines).

## Deviations
| D | Forms | APEX |
|---|-------|------|
| D1 | KEY-PRINT / KEY-F4 PRINT_CHECK_VAL (PRINTER) and KEY-F5 CHECK_VAL (SCREEN) = same code | one PRINT (ardpdf link) |
| D2 | P_DCLTN_TYPE list shown; PRINT_CHECK_VAL sends 0, the RDF never reads it (fixed DCLTN_TYPE_CD IN (1,2)) | kept for parity, not sent (needs decision) |
| D3 | CF_TYPICAL_CNTNR_CNT (TEU) has no GROUP_ID filter, the other columns do | copied as is (needs decision: add the group filter?) |
| D4 | CS_CAR_WT_SUM reset = report: the car weight column of a day shows a running total | weight of the day (to confirm) |
| D5 | CLRNC_DT BETWEEN START_DT AND END_DT | end day included to 23:59:59 (to confirm) |
| D6 | P_GROUP_ID list filled once in WHEN-CREATE-RECORD from the user port (:PORT) | Select List cascading on PORT (head office sees the groups of the chosen port) |
| D7 | CHECK_VAL v_count := 1: no row count | kept: no "no records" message |
| D8 | module title (P_MODULE_NAME default) = "إحصائية بالمعاملات المفسوحة" as 8802 | kept; real title from SC menu (to confirm) |
| D9 | HQ (port 99) with PORT left at 99: DECLARATIONS.PORT_CD = 99 = empty report | copied as is (needs decision, as 8802 D7) |
