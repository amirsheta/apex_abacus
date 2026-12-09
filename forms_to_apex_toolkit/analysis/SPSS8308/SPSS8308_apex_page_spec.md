# SPSS8308 - APEX page spec (report screen)

Form SPSS8308.fmb (تقرير حركات التخزين والإخراج بمنطقة الإيداع خلال فترة, module 8308) -> page 8308, generator
`scripts/gen_apex_spss8308.py` (clone of gen_apex_spss8307.py), package `plsql/SPSS8308` 001, report `SPSS8308_ARD` 001
(`scripts/gen_ard_spss_reports.py`). No search page, no DML, no new LOV (reuses LOV_BA_GDS_ORIGINS);
LOV_APX / FORMS_APX unchanged.

## Layout
| Region | Items |
|---|---|
| Hero (TITLE) | P8308_REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL (hidden) |
| CALLING_PARAMETERS | GOODS_ORIGIN_CD (Select List LOV_BA_GDS_ORIGINS, null = all), START_DT, END_DT (Hijri, optional) |

DAs: START_DT / END_DT date check, REPORT_PRINT (FOS SPSS8308.PRINT_CHECK_VAL -> window.open).
Report SPSS8308_ARD parameters: 1 start, 2 end ('YYYY-MM-MI'), 3 goods origin, 4 P_CURR_PORT_CD, 5 module name, 6 report no.
Groups: storage request (owner, origin, direction) > BL (manifest, ship, BL seq / number) > stored item (stored qty,
repackaged qty, out qty, balance) > resulting items of repackaging (+ out qty, balance) > their out requests (Q_1);
out requests of the stored item itself (Q_2: out request, qty / weight, DO, declaration).

## Deviations
| # | Forms / RDF | APEX |
|---|---|---|
| D1 | KEY-F4/F5 = CHECK_VAL (SCREEN); PU PRINT_CHECK_VAL (PRINTER) never called | PRINT = CHECK_VAL |
| D2 | CHECK_VAL: `GOODS_ORIGIN_CD`, `REQ_STA_CD` unqualified | BA_STRG_REQS (as the RDF) |
| D3 | CHECK_VAL count ignores PKG_TYPES; RDF inner-joins it -> empty report possible | count requires the package type |
| D4 | period compared with 'RRRR-MM-MI' (MI = minutes, not day) in form + RDF (4 places) | kept (needs decision) |
| D5 | no port filter in CHECK_VAL nor the RDF | kept (needs decision) |
| D6 | storage-request break on STRG_REQ_NBR + DT only | break also on PORT_CD (two ports with the same number stay apart) |
| D7 | dates optional; CF_1 prints "من تاريخ  الى تاريخ" empty | kept as RDF |
| D8 | link conditions repeated 2-4 times in CG$Q_REPKG_ITEMS / Q_1 / Q_2 | written once |
| D9 | CG$CF_RPKG_QTY_SUM: EXISTS joins BA_REPKG_REQS on PORT_CD + REPKG_REQ_NBR, not REPKG_REQ_DT | kept (needs decision) |
| D10 | balances (الكمية المتبقية) subtract only repackaging / out movements inside the period | kept (to confirm) |
| D11 | RDF formulas raise NO_DATA_FOUND on unknown code | return NULL |
| D12 | RDF has no ORDER BY | ordered by the breaks; out requests by date, number |

## Trace
WHEN-NEW-FORM-INSTANCE -> process WHEN-NEW-FORM-INSTANCE; GOODS_ORIGINS -> LOV_BA_GDS_ORIGINS; CHECK_VAL ->
PRINT_CHECK_VAL; SPSS8308.rdf -> SPSS8308_ARD (CG$CF_GOODS_ORIGIN, CG$CF_STRG_DIRECTION, CG$CF_RPKG_QTY_SUM,
CG$CF_OUT_PKGS_QTY_SUM, CG$CF_QTY_BALANCE, CG$CF_OUT_RPKG_SUM, CG$CF_REPKG_BALANCE, CF_1, CF_PORT_NAME).
