# SPSS8305 - APEX page spec (report screen)

Form SPSS8305.fmb (تقرير بجميع طلبات التخزين في الايداع خلال فترة, module 8305, report no. 18-27) -> page 8305, generator
`scripts/gen_apex_spss8305.py` (clone of gen_apex_spss8270.py), package `plsql/SPSS8305` 001, report `SPSS8305_ARD` 001
(`scripts/gen_ard_spss_reports.py`). No search page, no DML, no new LOV (reuses LOV_BA_GDS_ORIGINS, LOV_IMPR);
LOV_APX / FORMS_APX unchanged.

## Layout
| Region | Items |
|---|---|
| Hero (TITLE) | P8305_REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL (hidden) |
| CALLING_PARAMETERS | GOODS_ORIGIN_CD (Select List LOV_BA_GDS_ORIGINS, null = all), IMPR_NBR (Popup LOV LOV_IMPR of P_CURR_PORT_CD, output ARBC_IMPR_NAME -> IMPR_NAME), IMPR_NAME, OWNER_NAME, START_DT, END_DT (Hijri, optional) |

DAs: IMPR_NBR WHEN-VALIDATE-ITEM (SPSS8305.IMPR_NBR_VALIDATION, message 18/220), START_DT / END_DT date check,
REPORT_PRINT (FOS SPSS8305.PRINT_CHECK_VAL -> window.open).

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F4/F5 = CHECK_VAL (SCREEN); PU PRINT_CHECK_VAL (PRINTER, broken ADD_WHERE `IMPR_NBR = )'`) never called | PRINT = CHECK_VAL |
| D2 | P_ADD_WHERE: SQL text with IMPR_NBR / OWNER_NAME concatenated (SQL injection) | two bind parameters of SPSS8305_ARD (4 IMPR_NBR, 5 OWNER_NAME) |
| D3 | owner count: `AND OWNER_NAME LIKE OWNER_NAME` outside EXISTS = local variable vs itself (always true) -> count ignores the owner; report then may be empty | count applies the owner filter (same as report) |
| D4 | GOODS_ORIGIN_CD list item, no initial value in the digest (list element '' = 1) | Select List with null option "-" = every origin (NVL) |
| D5 | no port filter in CHECK_VAL nor the RDF: requests of every port; importer LOV of the user port | kept (needs decision) |
| D6 | dates optional; CF_1 prints "من تاريخ  الى تاريخ" with empty dates | kept as RDF |
| D7 | IMPR_NBR typed or LOV form; WHEN-VALIDATE-ITEM SELECT name | Popup LOV (manual entry allowed), name = Additional Output, validation keeps the check only |
| D8 | PRINT_CHECK_VAL also re-validates the importer | yes (IMPR_NBR_VALIDATION before the count) |

## Trace
WHEN-NEW-FORM-INSTANCE -> process WHEN-NEW-FORM-INSTANCE; GOODS_ORIGINS -> LOV_BA_GDS_ORIGINS; IMPR_NBR KEY-LISTVAL /
LOV_SPMT_AGNT -> Popup LOV; IMPR_NBR WHEN-VALIDATE-ITEM -> IMPR_NBR_VALIDATION; CHECK_VAL -> PRINT_CHECK_VAL;
SPSS8305.rdf -> SPSS8305_ARD (CG$CF_GOODS_ORIGIN, CG$CF_STRG_DIRECTION, CF_1, CF_PORT_NAME).
