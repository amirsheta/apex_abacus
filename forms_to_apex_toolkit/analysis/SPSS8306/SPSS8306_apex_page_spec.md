# SPSS8306 - APEX page spec (report screen)

Form SPSS8306.fmb (تقرير بجميع طلبات إعادة التغليف بمنطقة الايداع خلال فترة, module 8306) -> page 8306, generator
`scripts/gen_apex_spss8306.py` (clone of gen_apex_spss8305.py), package `plsql/SPSS8306` 001, report `SPSS8306_ARD` 001
(`scripts/gen_ard_spss_reports.py`). No search page, no DML, no new LOV (reuses LOV_BA_GDS_ORIGINS);
LOV_APX / FORMS_APX unchanged.

## Layout
| Region | Items |
|---|---|
| Hero (TITLE) | P8306_REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL (hidden) |
| CALLING_PARAMETERS | GOODS_ORIGIN_CD (Select List LOV_BA_GDS_ORIGINS, null = all), START_DT, END_DT (Hijri, optional) |

DAs: START_DT / END_DT date check, REPORT_PRINT (FOS SPSS8306.PRINT_CHECK_VAL -> window.open).
Report SPSS8306_ARD parameters: 1 start, 2 end ('YYYY-MM-MI'), 3 goods origin, 4 P_CURR_PORT_CD, 5 module name, 6 report no.
Groups: repackaging request (+ storage request, owner, direction, origin) > BL > stored item > resulting items.

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F4/F5 = CHECK_VAL (SCREEN); PU PRINT_CHECK_VAL (PRINTER) never called | PRINT = CHECK_VAL |
| D2 | CHECK_VAL: `GOODS_ORIGIN_CD` unqualified | BA_STRG_REQS.GOODS_ORIGIN_CD (as the RDF) |
| D3 | CHECK_VAL count ignores BA_RPKG_RSLTD_ITEMS; RDF inner-joins it -> count > 0 but empty report possible | count requires a resulting item |
| D4 | period compared with 'RRRR-MM-MI' (MI = minutes, not day) in form + RDF | kept as the source (needs decision: 'YYYY-MM-DD' / TRUNC) |
| D5 | no port filter in CHECK_VAL nor the RDF: requests of every port | kept (needs decision) |
| D6 | GOODS_ORIGIN_CD list, null = every origin (NVL) | Select List with null option |
| D7 | dates optional; CF_1 prints "من تاريخ  الى تاريخ" with empty dates | kept as RDF |
| D8 | RDF outer-joins BA_REPKG_REQS (+) but filters REQ_STA_CD = 4 without (+) = inner join | kept (same result) |

## Trace
WHEN-NEW-FORM-INSTANCE -> process WHEN-NEW-FORM-INSTANCE; GOODS_ORIGINS -> LOV_BA_GDS_ORIGINS; CHECK_VAL ->
PRINT_CHECK_VAL; SPSS8306.rdf -> SPSS8306_ARD (CG$CF_GOODS_ORIGIN, CG$CF_STRG_DIRECTION, CF_1, CF_PORT_NAME).
