# SPSS8670 - APEX page spec (report page 8670)

Generator: scripts/gen_apex_spss8670.py (clone of gen_apex_spss8610.py + period START_DT / END_DT). Package plsql/SPSS8670 001,
report SPSS8670_ARD (scripts/gen_ard_spss_reports.py). LOV_APX / FORMS_APX unchanged.

## Layout
| Region | Items (Forms order) |
|---|---|
| HERO | P8670_REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL (hidden) |
| CALLING_PARAMETERS | P_PORT_CD (Popup LOV_SD_PORTS, HQ only) + P_PORT_NAME / P_MFST_TYPE (STATIC2 1,4) + P_MFST_NBR (Popup SPSS8670_MANIFESTS) + P_MFST_DT (output) / START_DT + END_DT (Hijri) |

## Deviations
| D | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4/F5 CHECK_VAL (SCREEN); PRINT_CHECK_VAL (PRINTER) | page 0 PRINT -> PRINT_CHECK_VAL (ardpdf) | standard |
| D2 | P_MFST_NBR / P_MFST_DT typed or from LOV form | Popup LOV, date = Additional Output, no manual entry | rule |
| D3 | manifest LOV port: P_PORT_CD only when NULL (inverted IF) | chosen port | needs decision |
| D4 | HQ empty port -> port 99, no rows | message 'يجب اختيار الجمرك ' | confirm |
| D5 | type used only with a manifest; period = types 1,4 | same | confirm |
| D6 | V_TIT always printed | only in period mode with a date | confirm |
| D7 | RDF no ORDER BY; master break without type | ORDER BY date/type/nbr/BL/item, break with type | confirm |
| D8 | count on VSSL_BLS only; report inner-joins items 3/5, foreign port, BL_STAGES | count as Forms: report can be empty | needs decision |
| D9 | P_MODULE_NAME 'تقرير بوالص تخص وكيل الشحن / مالك على رحلة' does not describe the data | kept | needs decision |
| D10 | P_ADD_WHERE SQL text | binds in SPSS8670_ARD, dates by day 'YYYY-MM-MI' | standard |
