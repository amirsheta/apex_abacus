# SPSS8804 - APEX page spec (report page 8804)

Form SPSS8804.fmb = parameter form of SPSS8804.rdf (per transfer-voyage arrival day SHPMTS_TRNFR_LETRS.VYG_ARVL_DT:
containers / TEU / cars / general cargo weight / BLs / total weight). Generator `scripts/gen_apex_spss8804.py` (clone of
gen_apex_spss8802.py, same items), package `plsql/SPSS8804` 001, ARD `SPSS8804_ARD` (entry SPSS8804 in
`scripts/gen_ard_spss_reports.py`, 5 params). LOV_APX unchanged (051).

## Layout
- Hero: P8804_HERO_TITLE, P8804_P_CURR_PORT_NAME (PORT_TITLE), P8804_REPORT_NO.
- Region CALLING_PARAMETERS: PORT (Select List LOV_SD_PORTS = PU PORTS, value P_CURR_PORT_CD, hidden outside head office);
  START_DT / END_DT (Hijri, required by CHECK_VAL); P_DCLTN_TYPE (static 0 وارد / 1 صادر, default 0, not sent).
- TOOLBAR ITEM303-307 = page 0 PRINT / CLEAR / BACK; TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE / PORT_TITLE = f345 hero / header.
- Labels without tatweel / colon.

## Deviations
| D | Forms | APEX |
|---|-------|------|
| D1 | KEY-PRINT / KEY-F4 PRINT_CHECK_VAL (PRINTER) and KEY-F5 CHECK_VAL (SCREEN) = same code | one PRINT (ardpdf link) |
| D2 | P_DCLTN_TYPE list shown; only PRINT_CHECK_VAL sends 0, the RDF never reads it | kept for parity, not sent (needs decision) |
| D3 | RDF has no port filter (SRCE_PORT_CD commented out): every port's voyages; port only in the header | copied as is (needs decision: filter STL.SRCE_PORT_CD?) |
| D4 | VYG_ARVL_DT BETWEEN START_DT AND END_DT | end day included to 23:59:59 (to confirm) |
| D5 | CF_TOT_WT sums VB.BL_TOT_KG_WGT once per BL item row (BL weight repeated per item) | copied as is (needs decision) |
| D6 | CHECK_VAL v_count := 1: no row count | kept: no "no records" message |
| D7 | module title (P_MODULE_NAME default) = "إحصائية بالمعاملات المفسوحة" as 8802/8803 | kept; real title from SC menu (to confirm) |
