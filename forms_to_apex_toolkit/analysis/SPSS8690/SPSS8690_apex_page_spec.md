# SPSS8690 - APEX page spec (report page 8690)

Form SPSS8690.fmb = parameter form of SPSS8690.rdf (حالة تصاريح تحميل المسافنة حسب وكيل الشحن). Generator
`scripts/gen_apex_spss8690.py` (clone of gen_apex_spss8660.py + agent Popup LOV of 8260 + status list), package
`plsql/SPSS8690` 001, ARD `SPSS8690_ARD` (entry SPSS8690 in `scripts/gen_ard_spss_reports.py`, 7 params). LOV_APX unchanged.

## Layout
- Hero: P8690_HERO_TITLE, P8690_P_CURR_PORT_NAME, P8690_REPORT_NO.
- Region CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS, head office only) + P_PORT_NAME; P_SHPG_AGNT_NBR (Popup LOV
  LOV_SHPG_AGNTS, AGNT_ARBC_NAME -> SHMNT_AGNT_NAME); P_STA_CD (Select List 1..5, required, default 1);
  START_DT / END_DT (Hijri, required).
- Page 0: PRINT / CLEAR / BACK; REPORT_PRINT -> SPSS8690.PRINT_CHECK_VAL -> ardpdf link.
- Buttons P_LOV_PORT / LOV_SPMT_AGNT = the Popup LOVs; TOOLBAR ITEM303-307 = page 0 PRINT / CLEAR / BACK (f345).
- TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE = f345 hero / header (P0_MODULE_NAME); labels without tatweel / colon.

## Deviations
| D | Forms | APEX |
|---|-------|------|
| D1 | KEY-F4 PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN), same count | one PRINT_CHECK_VAL, PDF in a new tab |
| D2 | CHECK_VAL count on LOAD_PERMITS only (no join to ships / manifests / countries); status 4: NOT EXISTS REV_COLL_DOC_INSES only on the PYMT_STA_CD 2 branch; RDF applies it to every row | count as CHECK_VAL, ARD as RDF: count > 0 with an empty report possible (needs decision) |
| D3 | head office: empty P_PORT_CD -> count with 99 (no rows); unknown port -> ORA-01403 | 'يجب اختيار الجمرك '; Popup LOV refuses an unknown port |
| D4 | XML P_MODULE_NAME = SPSS8670 text (بوالص تخص وكيل الشحن / مالك على رحلة), does not fit | title 'تقرير حالة تصاريح تحميل المسافنة' (needs decision) |
| D5 | agent LOV form LOV_SHPG_AGNTS with P_AGENT_TYPE 9 / P_AGENT_STATUS 2; unknown agent -> ORA-01403 unhandled | shared LOV LOV_SHPG_AGNTS (as SPSS2110 / 8260); Popup LOV refuses an unknown agent |
| D6 | P_ADD_WHERE SQL text (agent + status) | binds P_PARAMETER4 / 5 in the ARD; agent stays text (no TO_NUMBER) |
| D7 | RDF columns VYG_NBR / ARRVL_DT selected, not printed | not printed (8 columns as the layout) |
| D8 | agent total 'مجموع الأرضيات المستحقة' hidden when 0 / NULL (format triggers) | same |
