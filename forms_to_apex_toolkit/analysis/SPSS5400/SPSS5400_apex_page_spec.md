# SPSS5400 - APEX page spec (2026-12-16, Claude Code)

Form: SPSS5400.fmb, window "Sea Dlvy Orders" (correction of a delivery order number / date), Forms version 1.
Source digest: `work/SPSS5400/digest.txt`. Generator: `scripts/gen_apex_spss5400.py` (clone of gen_apex_spss5100.py on gen_common).
Package: `plsql/SPSS5400/spss5400_spec.sql` / `_body.sql` version 001. LOV_APX unchanged (060).

## Layout
| Page | Region | Source |
|---|---|---|
| 5400 | hero | TITLE |
| 5400 | Form `SEA_DLVY_ORDERS` (fetch only, Editable u, no DML process) | block SEA_DLVY_ORDERS (CG$PAGE_1 items) |
| 5400 | static `CRRCT_DATA` (shown with a record) | control block CRRCT_DATA |
| 5400 | Tabs Container `CG_TAB_1`: `CG_TAB_PAGE_1` (P_DO_ISS_LOC 3 only), `_2`, `_3` | tab canvas CG$TAB_1 |
| 540001 | search IG (= list of 510001 + block WHERE type 1 + typed DO_NBR) | LOV form LOV_SEA_DLVY_ORDERS (CALL_DO_LOV) |

Keys PORT_CD / SHPG_AGNT_NBR / DO_NBR typed (locked once a record is open; port locked when P_CURR_PORT_CD <> 99, agent
for user type 3). Every other database item is a locked readonly Text Field. LOVs reused: LOV_SD_PORTS, LOV_SHPG_AGNTS,
LOV_DO_ISS_LOC, LOV_DLVY_ORDER_STATUS (none bound to another page's item).

## Function CRRCT_DATA (PU EXEC_FUNS)
1. drawer event `CRRCT_DATA` -> FOS `SPSS5400.CHECK_FUNCTION` (record + correct number / date, 18-408 / 409 / 411) ->
   `SUPPORT_ENTRY.OPEN_DIALOG` (mode 0) -> dialog 9001.
2. `SUPPORT_ENTRY DIALOG CLOSED` -> FOS `SPSS5400.LETTER_CONFIRM_TEXT` -> `apex.message.confirm` -> submit `EXECUTE_FUNCTION`.
3. process `EXECUTE-FUNCTION` -> `SPSS5400.EXEC_FUNS` (journaling, copy order + items, links moved, old order status 5,
   ACTIVITY 18-7-8) -> P0_PAGE_PK = corrected order.

## Deviations (D table)
| # | Forms | APEX | Decision |
|---|---|---|---|
| D1 | Block Insert Allowed (only the keys enterable) | no insert / update / delete at all; toolbar CREATE / SAVE / DELETE do nothing | confirm |
| D2 | DO_LOV_BUT button | page 0 SEARCH (540001); DO_NBR with several orders opens the same dialog | confirm |
| D3 | search page | own page 540001 (page 0 opens `<page>01`, 510001 links to 5100); same SQL + type 1 filter | confirm |
| D4 | WNFI 18-510 (agent inactive) on opening | checked by SHPG_AGNT_NBR DA only; 18-70 stops the page (EXIT_FORM) | confirm |
| D5 | EXEC_FUNS silent RETURN (no record / no correct data) | silent too (nothing happens) | maybe show a message |
| D6 | COMMIT of DCLTN_STA_CD 14 first, then restore on error; ON-ERROR texts | one transaction, rolled back on error with 18-162 + SQLERRM; no Text Messages | confirm |
| D7 | :GLOBAL.PORT_NAME / SUPP_TITLE_NAME of SUPPORT_ENTRY | looked up from G_PORT_CD / G_SUPP_TITLE_CD (SD_PORTS / SUPP_TITLES) | - |
| D8 | CRRCT_DO_NBR maxlength 200 (Number200) | 11 (= DO_NBR) | confirm |
| D9 | non-canvas items (EDI_STA_CD, STATS_DCLTN_ISN, TVM_*, AGNT_STATUS_CD ...) | read from the row in the package, no page item | - |
| D10 | function code | drawer function file name must be `CRRCT_DATA` (SC_SYSTEM_OBJECTS row of the module) | admin |
