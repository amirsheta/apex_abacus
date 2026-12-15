# SPSS8803 - APEX page spec (report page 8803)

Form SPSS8803.fmb = parameter form of SPSS8803.rdf (per arrival day VSSL_MFSTS.ARRVL_DT of one manifest type: containers /
TEU / reefers / cars / general cargo weight / BLs / total weight). Generator `scripts/gen_apex_spss8803.py` (clone of
gen_apex_spss8802.py + MFST_TYPE), package `plsql/SPSS8803` 001, ARD `SPSS8803_ARD` (entry SPSS8803 in
`scripts/gen_ard_spss_reports.py`, 6 params). LOV_APX unchanged (051).

## Layout
- Hero: P8803_HERO_TITLE, P8803_P_CURR_PORT_NAME (PORT_TITLE), P8803_REPORT_NO.
- Region CALLING_PARAMETERS: PORT (Select List LOV_SD_PORTS, value P_CURR_PORT_CD, hidden outside head office);
  START_DT / END_DT (Hijri, required by CHECK_VAL); P_DCLTN_TYPE (static 0 وارد / 1 صادر, default 0, not sent);
  MFST_TYPE (static 1..5, default 1, sent as P_MFST_TYPE = ARD parameter 6).
- TOOLBAR ITEM303-307 = page 0 PRINT / CLEAR / BACK; TITLE.* = f345 hero / header. Labels without tatweel / colon.

## Deviations
| D | Forms | APEX |
|---|-------|------|
| D1 | KEY-PRINT / KEY-F4 PRINT_CHECK_VAL (PRINTER) and KEY-F5 CHECK_VAL (SCREEN) = same code | one PRINT (ardpdf link) |
| D2 | P_DCLTN_TYPE list shown, never sent, RDF does not read it | kept for parity, not sent (needs decision) |
| D3 | RDF CF_WT / CF_TOT_WT filter VM.MFST_TYPE = 1 (fixed), not P_MFST_TYPE | copied as is: weights are of type 1 whatever type is chosen (needs decision) |
| D4 | ARRVL_DT BETWEEN START_DT AND END_DT | end day included to 23:59:59 (to confirm) |
| D5 | head office: PORT defaults 99, queries filter PORT_CD = 99 -> empty report | kept as Forms (needs decision) |
| D6 | P_MODULE_NAME = 'إحصائية بالمعاملات المفسوحة' (same text as SPSS8802) though the report is about manifests | kept (title from MODULE NAME process; needs decision) |
| D7 | v_count := 1, no count | report always runs |
| D8 | RDF columns by x position; counts NULL; weight mask NNN0D000 | date first then RDF left-to-right order; counts NVL 0; weights 3 decimals, empty when NULL |
