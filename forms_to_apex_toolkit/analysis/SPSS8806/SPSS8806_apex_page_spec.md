# SPSS8806 - APEX page spec (report page 8806)

Form SPSS8806.fmb = parameter form of SPSS8806.rdf (per unloading day VSSL_MFSTS.UNLD_DT of import manifests: TEU
without a printed declaration - yard / deposit / transshipment - and TEU with a printed, not cleared declaration per
DCLTN_STATUS). Generator `scripts/gen_apex_spss8806.py` (clone of gen_apex_spss8804.py + radio P_DATE_SELECT), package
`plsql/SPSS8806` 001, ARD `SPSS8806_ARD` (entry SPSS8806 in `scripts/gen_ard_spss_reports.py`, 7 params). LOV_APX unchanged (052).

## Layout
- Hero: P8806_HERO_TITLE, P8806_P_CURR_PORT_NAME (PORT_TITLE), P8806_REPORT_NO.
- Region CALLING_PARAMETERS: PORT (Select List LOV_SD_PORTS, hidden outside head office); P_DATE_SELECT (Radio 1 إلى تاريخ /
  2 خلال فترة, default 1; change clears the dates; START_DT shown for 2 only); START_DT / END_DT (Hijri); P_DCLTN_TYPE
  (static 0 وارد / 1 صادر, not sent).
- TOOLBAR ITEM303-307 = page 0 PRINT / CLEAR / BACK; TITLE.* = f345 hero / header. Labels without tatweel / colon.

## Deviations
| D | Forms | APEX |
|---|-------|------|
| D1 | KEY-PRINT PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN) = same code | one PRINT (ardpdf link) |
| D2 | P_DCLTN_TYPE list shown, never sent, RDF ignores it | kept for parity, not sent (needs decision) |
| D3 | P_PORT_TYPE (module parameter) = 2 -> RDF AfterPForm reads port 30, header shows the chosen port | copied: application item P_PORT_TYPE sent as P_PARAMETER7 (to confirm) |
| D4 | status columns across = rows of G_TYPE_NAME (DCLTN_STATUS type 1 decoded 1,3..7 / 999) | fixed column set from DCLTN_STATUS + 999 أخرى always (to confirm) |
| D5 | UNLD_DT <= END_DT / BETWEEN START_DT AND END_DT | end day included to 23:59:59 (to confirm) |
| D6 | CHECK_VAL v_count := 1: no row count | kept: no "no records" message |
| D7 | MODULE_NAME: START_DT = END_DT or P_DATE_SELECT 1 -> title + ' بتاريخ ' + START_DT (empty for 1) | copied as is (RDF quirk; needs decision) |
| D8 | P_DATE_SELECT 1 = every unloading day up to END_DT (no lower bound: the whole history) | copied; may be slow (to confirm) |
| D9 | module title "إحصائية بالمعاملات المفسوحة" copied from the form default (same as 8802-8805) | kept; real title from SC menu (to confirm) |
