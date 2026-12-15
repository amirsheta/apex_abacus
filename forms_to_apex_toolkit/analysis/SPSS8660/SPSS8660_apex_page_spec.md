# SPSS8660 - APEX page spec (report page 8660)

Form SPSS8660.fmb = parameter form of SPSS8660.rdf (تقرير تصاريح تحميل المسافنة). Generator
`scripts/gen_apex_spss8660.py` (clone of gen_apex_spss8650.py, dates required), package `plsql/SPSS8660` 001,
ARD `SPSS8660_ARD` (entry SPSS8660 in `scripts/gen_ard_spss_reports.py`). LOV_APX unchanged.

## Layout
- Hero: P8660_HERO_TITLE, P8660_P_CURR_PORT_NAME, P8660_REPORT_NO.
- Region CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS, name = Additional Output, head office only) + P_PORT_NAME;
  START_DT / END_DT (Hijri, required).
- Page 0: PRINT / CLEAR / BACK; REPORT_PRINT -> SPSS8660.PRINT_CHECK_VAL -> ardpdf link.

## Deviations
| D | Forms | APEX |
|---|-------|------|
| D1 | KEY-F4 PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN), same count | one PRINT_CHECK_VAL, PDF in a new tab |
| D2 | START_DT / END_DT no trigger, START > END not checked | Hijri check by item type; order not checked (as Forms) |
| D3 | head office: empty P_PORT_CD -> count with 99 (no rows); unknown port -> ORA-01403 unhandled | 'يجب اختيار الجمرك '; Popup LOV refuses an unknown port |
| D4 | RDF LP.PERMIT_DT BETWEEN START_DT AND END_DT (END_DT at 00:00 drops the last day); count by day | ARD by day as the count (needs decision) |
| D5 | RDF column order taken from the header texts; B_L_FP_PORT_ENG_NAME text 'البوالص' sits on V_BLS_COUNT | 13 columns + total row (to confirm) |
| D6 | XML P_MODULE_NAME = SPSS8220 text (بوالص وكيل الشحن / مالك على رحلة) | title 'تقرير تصاريح تحميل المسافنة' (needs decision) |
| D7 | V_NAME period text only when START_DT given | kept (dates now always given) |
