# SPSS8650 - APEX page spec (report page 8650)

Form SPSS8650.fmb = parameter form of SPSS8650.rdf (تقرير تعهدات إعفاء رسوم أرضية المسافنة). Generator
`scripts/gen_apex_spss8650.py` (clone of gen_apex_spss8620.py minus manifest type / manifest), package
`plsql/SPSS8650` 001, ARD `SPSS8650_ARD` (entry SPSS8650 in `scripts/gen_ard_spss_reports.py`). LOV_APX unchanged.

## Layout
- Hero: P8650_HERO_TITLE, P8650_P_CURR_PORT_NAME, P8650_REPORT_NO.
- Region CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS, name = Additional Output, head office only) + P_PORT_NAME;
  START_DT / END_DT (Hijri, optional).
- Page 0: PRINT / CLEAR / BACK; REPORT_PRINT -> SPSS8650.PRINT_CHECK_VAL -> ardpdf link.

## Deviations
| D | Forms | APEX |
|---|-------|------|
| D1 | KEY-F4 PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN), same count | one PRINT_CHECK_VAL, PDF in a new tab |
| D2 | START_DT / END_DT no trigger, no order check | Hijri date check by item type only; START > END not checked (as Forms) |
| D3 | head office: empty P_PORT_CD -> count with 99 (no rows); unknown port -> NULL, no message | 'يجب اختيار الجمرك '; Popup LOV refuses an unknown port |
| D4 | RDF: LP.PORT_CD and TSW.WVR_STA_CD = 1 commented out (all ports / all statuses); CHECK_VAL count applies both | ARD applies both, as the count (needs decision) |
| D5 | RDF: TSW.PERMIT_DT BETWEEN START_DT AND END_DT OR both empty -> one date only = 0 rows, while the count finds rows | each side separately, by day (needs decision) |
| D6 | XML P_MODULE_NAME = SPSS8150 text (بوالص وكيل الشحن / مالك على رحلة) | title 'تقرير تعهدات إعفاء رسوم أرضية المسافنة' from the RDF content (to confirm) |
| D7 | V_TIT text when only END_DT given: none (START_DT empty); END_DT empty -> 'إلي تاريخ ' blank | kept as RDF |
