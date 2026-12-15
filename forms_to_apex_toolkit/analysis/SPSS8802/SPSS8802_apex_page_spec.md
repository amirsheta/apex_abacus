# SPSS8802 - APEX page spec (report page 8802)

Form SPSS8802.fmb = parameter form of SPSS8802.rdf (إحصائية بالمعاملات المفسوحة: per clearance day DCLTN_GATE_TRANS.CLRNC_DT,
cleared declarations per type + containers / TEU / BLs / packages / cars / weight). Generator `scripts/gen_apex_spss8802.py`
(clone of gen_apex_spss8660.py), package `plsql/SPSS8802` 001, ARD `SPSS8802_ARD` (entry SPSS8802 in
`scripts/gen_ard_spss_reports.py`, 5 params). LOV_APX unchanged (051).

## Layout
- Hero: P8802_HERO_TITLE, P8802_P_CURR_PORT_NAME (PORT_TITLE), P8802_REPORT_NO.
- Region CALLING_PARAMETERS: PORT (Select List LOV_SD_PORTS = PU PORTS, value P_CURR_PORT_CD, hidden outside head office);
  START_DT / END_DT (Hijri, required by CHECK_VAL); P_DCLTN_TYPE (static Select List 0 وارد / 1 صادر, default 0).
- TOOLBAR ITEM303-307 = page 0 PRINT / CLEAR / BACK; TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE / PORT_TITLE = f345 hero / header.
- Labels without tatweel / colon.

## Deviations
| D | Forms | APEX |
|---|-------|------|
| D1 | KEY-PRINT / KEY-F4 PRINT_CHECK_VAL (PRINTER) and KEY-F5 CHECK_VAL (SCREEN) = same code | one PRINT (ardpdf link) |
| D2 | P_DCLTN_TYPE list shown but CHECK_VAL always sends 0 and the RDF never reads it | item kept for parity, not sent (needs decision: drop or filter) |
| D3 | CHECK_VAL v_count := 1: no row count, the report always runs | kept: no "no records" message |
| D4 | matrix X_G_Cross: rows from CG$Q_DCLTN_GATE_TRAN dates, columns TYPE_NAME (Reports order) | one HTML table, columns COLL_ORDR_CTGRY 1..4 ordered by code, R_1 metrics on the same date row |
| D5 | CLRNC_DT / COLL_DT BETWEEN START_DT AND END_DT (midnight: end day excluded when the column has a time) | end day included to 23:59:59 (to confirm) |
| D6 | CF_1: V_WT1 - V_WT2 + V_WT3 + V_WT4 with NULL parts gives NULL, CS_44 / CS_66 valueIfNull 0 | same arithmetic, NULL shown as 0 |
| D7 | head office: PORT defaults to 99 (all) but every query filters PORT_CD = 99 -> empty report | kept as Forms (needs decision) |
