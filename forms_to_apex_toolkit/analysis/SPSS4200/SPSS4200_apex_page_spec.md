# SPSS4200 – APEX Page Specification (step 03)

- **Form:** SPSS4200 (طلبات إعادة التغليف في منطقة الإيداع) → application **203530**, page **4200** (`SPSS4200`) + search page **420001** (`SPSS4200-SEARCH`), page group `SPSS`
- **Package:** `SPSS4200` 001 · **LOV_APX** 026 (new: `LOV_BA_STRG_REQS`, `LOV_BA_STRG_ITEMS`; rollback `rollback/LOV_APX/v025/`) · **Generator:** `scripts/gen_apex_spss4200.py` (cloned from `gen_apex_spss4140.py` + master Form / search page / function DAs of `gen_apex_spss4120.py`, Popup LOV page items of `gen_apex_spss3120.py`, Region Display Selector of `gen_apex_spss3130.py`) · **Export:** `apex/SPSS4200/f345_spss4200.sql` (in `apex/f203530_full.sql`)
- **Caller:** menu (no caller parameters: no PARAMETERS ENTRY process). Opens SPSS4130 / SPSS4140 (functions `OPEN_IN_ITEMS` / `OPEN_OUT_ITEMS`) and the report of `PRINT_REQ`.
- **Author / date:** Claude Code, 2026-12-05 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 4200 | SPSS4200 | normal (template Zatca-Minimal_No_Navigation, class `zf`, protection C) | SPSS4200.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |
| 420001 | SPSS4200_SEARCH | modal (800 × 1800), page 0 SEARCH | LOV form LOV_BA_REPKG_REQS (REPKG_REQ_NBR.KEY-LISTVAL / REPKG_LOV_BUT) |

## 2. Page 4200 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`BA_REPKG_REQS_HERO`) | Static, Hero (title = `P0_MODULE_NAME`) | OLB TITLE |
| 10 | طلب اعادة التغليف (`BA_REPKG_REQS`) | native Form region on BA_REPKG_REQS, key ROWID (`P4200_ROW_ID` = P0_PAGE_PK), `i:u:d` | block BA_REPKG_REQS |
| 15 | التفاصيل (`BA_REPKG_REQS_DETAILS`) | Region Display Selector, Show All, template Tabs Container, shown when P0_PAGE_PK is set (2 detail blocks, no tab canvas – user rule 2026-12-02) | – |
| 20 | صنف التخزين المعاد تغليفه (`BA_STRG_REQ_ITEM2`) | native Form region on BA_STRG_REQ_ITEMS, key ROWID (`P4200_ITEM_ROW_ID`), **fetch only** (saved by `SPSS4200.BA_STRG_REQ_ITEM2_SAVE_ROW`) | block BA_STRG_REQ_ITEM2 |
| 30 | الأصناف الناتجة عن اعادة التغليف (`BA_RPKG_RSLTD_ITEMS`) | editable IG `i:u:d`, 3 rows, sort RSLTD_ITEM_SEQ by report column | block BA_RPKG_RSLTD_ITEMS |

## 3. Items

**BA_REPKG_REQS:** `PORT_CD` (Popup LOV `LOV_SD_PORTS`, manual entry, Additional Output `PORT_NAME:P4200_L_SDP_PORT_NAME`, read only when a request is open or the user's port is not NULL / 99), `L_SDP_PORT_NAME`, `REQ_STA_CD` (`LOV_REQUEST_STATUS`, default 1), `REPKG_REQ_NBR` (Number Field, typed on a new record to find a request), `REPKG_REQ_DT` (Hijri text, today on a new record), `STRG_REQ_NBR` (Popup LOV `SPSS4200_STORAGE_REQUESTS`, no manual entry – the number repeats every year –, cascade `P4200_PORT_CD`, Additional Outputs `STRG_REQ_DT`, `OWNER_NAME`, `GOODS_ORIGIN`, `STRG_DIRECTION`), `STRG_REQ_DT` (Hijri, readonly Text Field), `OWNER_NAME`, `GOODS_ORIGIN`, `STRG_DIRECTION` (non-database, meanings), `REPKG_RMRKS` (Textarea, read only by `BA_REPKG_REQS_IS_READ_ONLY`). Keys read only on a queried request.

**BA_STRG_REQ_ITEM2:** `STRD_ITEM_SEQ` (Popup LOV `SPSS4200_STORAGE_ITEMS`, manual entry, cascade `P4200_PORT_CD,P4200_STRG_REQ_NBR,P4200_STRG_REQ_DT`), `GDS_DESC`, `ACTL_QTY`, `PKG_TYPE_CD`, `PT_PKG_TYPE_DESC` (POST-QUERY), `ACTL_WGT`, `PKGS_QTY_BALC`, `PKGS_WGT_BALC` (readonly Text Fields).

Hidden: `ROW_ID`, `ITEM_ROW_ID` (keys), `REPKG_REQ_EXISTS` (default N), `FUNCTION_CODE`, `CONFIRM_TEXT`, `CALL_URL`, `CALL_TARGET`, `FUNCTION_MESSAGE`, `ADJ_FUNS`, `MODULE_ID` (protection S), `HERO_TITLE`, `HIJRI_DATE_FORMAT`.

**Grid BA_RPKG_RSLTD_ITEMS** (column = Forms item name): `ROW_ID` (key), `RSLTD_ITEM_SEQ` (display), `RSLTD_ITEM_DESC` (required, default `P4200_GDS_DESC`), `RPKG_QTY`, `RSLTD_QTY` (required, integer), `PKG_TYPE_CD` (Popup LOV `LOV_PKG_TYPES`, Additional Output `PKG_TYPE_DESC:L_PT_PKG_TYPE_DESC`), `L_PT_PKG_TYPE_DESC` (output), `RPKG_WGT`, `RSLTD_WGT` (required, decimal). Editable columns read only **per row** by `BA_RPKG_RSLTD_ITEMS_READ_ONLY(P_PAGE_PK, P_ITEM_ROW_ID, P_JOB_ID, P_USER_TYPE, ROW_ID)`. Query joins `ba_strg_req_items sri` on `sri.ROWID = CHARTOROWID(:P4200_ITEM_ROW_ID)`, outer join PKG_TYPES, no ORDER BY.

## 4. Page 0 toolbar

`SAVE` saves the request (Process form), the result rows and then the attach / detach of the item; `CREATE` inserts a new request; `DELETE` deletes the request (refused while items are attached – CGRI); `SEARCH` opens page 420001; `FUNCS` = drawer with the eight functions.

## 5. Functions (page 0 FUNCS → custom event `<CODE>` on document)

| Code | Rule (ADJ_FUNS / CHECK_FUNCTION) | Confirm | Action |
|---|---|---|---|
| `TRNFR2REVIEW` | status 1 / 3; an item chosen | 18-101 | `EXEC_FUNS`: 18-265 when the item has no result; status 2, activity 18-10-4 |
| `REJECT_REQ` | status 2 | 18-102 | status 3, activity 5 |
| `ACCEPT_REQ` | status 2 | 18-103 (+ 18-270 when items keep a balance) | remaining balances become result rows; status 4, activity 7 |
| `CRRCT_REQ` | status 4 | 18-215 | status 2, activity 8 |
| `DEL_ALL` | status 1 / 3; an item chosen | none (as Forms) | 18-280 when a result has exit items; results deleted, balances back, item detached |
| `OPEN_IN_ITEMS` / `OPEN_OUT_ITEMS` | a saved request; origin 1 → OUT, else IN | – | redirect to SPSS4140 / SPSS4130 with `P_PORT_CD`, `P_REQ_NBR`, `P_REQ_DT` of the storage request |
| `PRINT_REQ` | always | – | ARD link (`<REPORT>_ARD`, new tab) |

DAs `<CODE> EXECUTE-FUNCTION`: FOS `CHECK_FUNCTION` → one-line confirm JS → `FUNCTION_CONFIRMED` → FOS `CALL_FUNCTION` → one-line dispatch (SUBMIT `EXECUTE_FUNCTION` / REDIRECT / `_blank`).

## 6. Shared components

New LOVs (LOV_APX 026): `SPSS4200_STORAGE_REQUESTS` = `LOV_APX.LOV_BA_STRG_REQS(P_PORT_ITEM => 'P4200_PORT_CD', P_REQ_STA_CD => '4')`; `SPSS4200_STORAGE_ITEMS` = `LOV_APX.LOV_BA_STRG_ITEMS('P4200_PORT_CD', 'P4200_STRG_REQ_NBR', 'P4200_STRG_REQ_DT')` – both bound to P4200 items (page-specific names). Reused: page group `SPSS`, `LOV_REQUEST_STATUS` (SPSS4120), `LOV_SD_PORTS` (SPSS1900, bound to the application item `P_PORT_TYPE` only), `LOV_PKG_TYPES` (SPSS2120, no item). Application items used: `P_JOB_ID` (SPSS2110), `V_USR_TYPE`, `P_CURR_PORT_CD`, `SSO_APP_USER`, `P_GLOBAL_V_WS_ID` (f345). No new application item.

## 7. Validations

| Name | Code | Condition |
|---|---|---|
| `REPKG_REQ_NBR REQUIRED` / `REPKG_REQ_NBR VALIDATION` | `FORMS_APX.REQUIRED_VALIDATION` / `SPSS4200.REPKG_REQ_NBR_VALIDATION` (18-285) | `EXECUTE_QUERY` |
| `PORT_CD REQUIRED` / `PORT_CD VALIDATION` (18-200) | | `CREATE` |
| `REPKG_REQ_DT REQUIRED` / `REPKG_REQ_DT VALIDATION` (Hijri, 18-290, 18-300) | | `CREATE` |
| `STRG_REQ_NBR REQUIRED` / `STRG_REQ_NBR VALIDATION` (18-305 / 18-310 / 18-300 / transhipment) | | `CREATE` |
| `BA_RPKG_RSLTD_ITEMS <COLUMN> REQUIRED` (6 columns) | `FORMS_APX.REQUIRED_VALIDATION` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')` |
| `BA_RPKG_RSLTD_ITEMS RPKG_QTY / PKG_TYPE_CD / RPKG_WGT VALIDATION` | `SPSS4200.*_VALIDATION` (18-315 / 320, 18-325, 18-330 / 335 / 6) | same |

## 8. Processes (page 4200)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 10 / 20 / 30 | P0_PAGE_PK CHECK / PARAMETERS / P0_PAGE_PK | f345 key (URL-safe ROWID), module id, `P4200_ROW_ID` | – |
| Before Header 40 / 50 / 60 | Initialize form BA_REPKG_REQS / POST-QUERY / WHEN-CREATE-RECORD | `SPSS4200.POST_QUERY`, `WHEN_CREATE_RECORD` | ROW_ID set / new record |
| Before Header 70 / 80 / 90 | BA_STRG_REQ_ITEM2 PRE-QUERY / Initialize form / POST-QUERY | `:P4200_ITEM_ROW_ID := SPSS4200.BA_STRG_REQ_ITEM2_PRE_QUERY(P_PAGE_PK, P_STRD_ITEM_SEQ)` | – |
| Before Header 100 / 110 | ADJ_FUNS / HEADER TITLE | | – |
| After Submit 4 | EXECUTE-FUNCTION | `SPSS4200.EXEC_FUNS(..., P_STRD_ITEM_SEQ, users, P_MESSAGE)` | `EXECUTE_FUNCTION` |
| After Submit 5 | EXECUTE-QUERY | `:P0_PAGE_PK := SPSS4200.PRE_QUERY(P_PORT_CD, P_REPKG_REQ_NBR)` | `EXECUTE_QUERY` |
| After Submit 10 / 20 / 30 | BA_REPKG_REQS PRE-INSERT / PRE-UPDATE / PRE-DELETE | number + activity 1 / activity 2 / CGRI + activity 3 | CREATE / SAVE and not read only / DELETE and not read only |
| After Submit 40 / 50 | Process form / P0_PAGE_PK | native Form DML / `REQUEST_PAGE_PK` | same / CREATE |
| After Submit 110 | BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data | `SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW(...)` | P0_PAGE_PK and ITEM_ROW_ID set, SAVE |
| After Submit 120 | BA_STRG_REQ_ITEM2 SAVE_ROW | attach (has results) / detach (none) | P0_PAGE_PK set, SAVE |

## 9. Computations

`P4200_HIJRI_DATE_FORMAT` := `FORMS_APX.HIJRI_DATE_FORMAT` (Before Header).

## 10. Dynamic actions

| Name | Event | Action |
|---|---|---|
| `REPKG_REQ_NBR WHEN-VALIDATE-ITEM` | change | FOS `REPKG_REQ_NBR_VALIDATE_ITEM` → Submit `EXECUTE_QUERY` (Y) / search dialog (M) |
| `REPKG_REQ_DT WHEN-VALIDATE-ITEM` | change | FOS check `REPKG_REQ_DT_VALIDATION` |
| `STRG_REQ_NBR WHEN-VALIDATE-ITEM` | change | FOS check `STRG_REQ_NBR_VALIDATION` (the values come from the Popup LOV outputs) |
| `STRD_ITEM_SEQ WHEN-VALIDATE-ITEM` | change | FOS check `STRD_ITEM_SEQ_VALIDATION` → Submit `ITEM_QUERY` (the page reloads the chosen item) |
| `BA_RPKG_RSLTD_ITEMS RPKG_QTY WHEN-VALIDATE-ITEM` | column change | native server code `RPKG_QTY_WHEN_VALIDATE_ITEM` → `RPKG_WGT` |
| `<CODE> EXECUTE-FUNCTION` (8) / `FUNCTION CONFIRMED` | custom | see section 5 |

## 11. Text Messages (FORMS_APX 005 `<constraint>_<ORA code>` first)

New: `REPRQ_SDP_FK`, `REPRQ_BASR_FK_02291`, `SRI_REPRQ_FK_02292`, `RRI_SRI_FK_02291`, `RRI_PT_FK`, `OTI_RRI_FK` (the bare `REPRQ_BASR_FK` / `SRI_REPRQ_FK` / `RRI_SRI_FK` exist in another export with another text). Reused with the same text: `SRI_REPRQ_FK` (02291, SPSS4140).

## 12. Branch

After processing: `f?p=&APP_ID.:4200:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#`. Search page link: `f?p=&APP_ID.:4200:&SESSION.::&DEBUG.:4200:P0_PAGE_PK:&ROW_ID.` (URL-safe ROWID).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | APEX | Forms |
|---|---|---|
| D1 | The hidden buttons PRESENT_TO_CUSTOMS / REJECT / ACCEPT / CORRECT / CANCEL_ALL_RSLTD_ITEMS are not generated; the side-menu functions do the same | buttons with Visible = false (PU SHOW_BUTTONS never called) |
| D2 | The item balances `PKGS_QTY_BALC` / `PKGS_WGT_BALC` are moved by the server row save (insert / update / delete of a result, checked again at save); shown read only | WHEN-VALIDATE-RECORD / WHEN-REMOVE-RECORD arithmetic on the screen, saved with the item |
| D3 | The storage item is chosen with a Popup LOV and the page reloads it (submit `ITEM_QUERY`); unsaved grid rows are lost on a change of item | single-record block, EXECUTE_QUERY with :GLOBAL.STRD_ITEM_SEQ |
| D4 | LOV form LOV_BA_REPKG_REQS = search page 420001 (one search text, every request of the port) | LOV form with query criteria |
| D5 | The item / results regions are shown after the request is saved (P0_PAGE_PK) | the details could be typed before the first COMMIT (POST-INSERT attaches the item) |
| D6 | PRINT_REQ builds the ARD link of `<REPORT>_ARD`; the report itself is not converted | REP.Run_Product |
| D7 | Numbering needs `REVENUE.GET_FISCAL_YEAR_START` (DB package, not in the repository); the number is MAX + 1 of the user's port (`P_CURR_PORT_CD`) in the fiscal year as in Forms, even when PORT_CD is another port | same |
| D8 | ACCEPT_REQ: the second confirm 18-270 (remaining balances become results) is added to the first confirm text – one dialog | two alerts |
| D9 | DEL_ALL runs without a confirm and without an activity row, as Forms | same |
| D10 | An item is attached when it has results and detached when it has none, after every SAVE (`BA_STRG_REQ_ITEM2_SAVE_ROW`) | POST-QUERY / POST-INSERT attach, PRE-UPDATE / KEY-DELREC detach |
| D11 | PORT_CD is entrable only on a new record when the user's port is NULL / 99 | WHEN-NEW-RECORD-INSTANCE |
| D12 | Exit items of the item (18-7), a transhipment BL (STRG_LOC_CD 3 / 5), a BL of EDI_STA_CD 4 or a result with exit items make the grid read only and the row save refuses; the Forms alert texts become the read-only state | WHEN-NEW-BLOCK-INSTANCE / WHEN-NEW-RECORD-INSTANCE alerts and query-only block |
| D13 | TRNFR2REVIEW checks the results of the current item only (18-265), as Forms | same |
| D14 | APEX-only texts (no open request, no item chosen, function not available, request already saved) written in Arabic in the package | silent FORM_TRIGGER_FAILURE / disabled menu entries |

## 14. Traceability (Forms object → APEX)

Generated by `work/SPSS4200/step03/build_trace.py` → `registry/SPSS4200_registry.sql` (530 objects: MAPPED 122, DROPPED 408; frame rows only in the registry).

| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | BA_REPKG_REQS_HERO | 4200 | – | MAPPED | OLB title bar -> f345 hero (P0_MODULE_NAME) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `BA_REPKG_REQS` | BLOCK | BA_REPKG_REQS (Form on BA_REPKG_REQS, key ROWID, i:u:d) | 4200 | – | MAPPED | master, single record |
| 262 | `BA_REPKG_REQS.PORT_CD` | ITEM | P4200_PORT_CD | 4200 | – | MAPPED |  |
| 263 | `BA_REPKG_REQS.L_SDP_PORT_NAME` | ITEM | P4200_L_SDP_PORT_NAME | 4200 | – | MAPPED |  |
| 264 | `BA_REPKG_REQS.REQ_STA_CD` | ITEM | P4200_REQ_STA_CD | 4200 | – | MAPPED |  |
| 265 | `BA_REPKG_REQS.REPKG_REQ_NBR` | ITEM | P4200_REPKG_REQ_NBR | 4200 | – | MAPPED |  |
| 266 | `BA_REPKG_REQS.REPKG_LOV_BUT` | ITEM | page 0 SEARCH (page 420001) | 4200 | – | MAPPED |  |
| 267 | `BA_REPKG_REQS.REPKG_REQ_DT` | ITEM | P4200_REPKG_REQ_DT | 4200 | – | MAPPED |  |
| 268 | `BA_REPKG_REQS.PRESENT_TO_CUSTOMS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 269 | `BA_REPKG_REQS.REJECT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 270 | `BA_REPKG_REQS.ACCEPT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 271 | `BA_REPKG_REQS.CORRECT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 272 | `BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 273 | `BA_REPKG_REQS.STRG_REQ_NBR` | ITEM | P4200_STRG_REQ_NBR | 4200 | – | MAPPED |  |
| 274 | `BA_REPKG_REQS.STRG_LOV_BUT` | ITEM | Popup LOV button of P4200_STRG_REQ_NBR | 4200 | – | MAPPED |  |
| 275 | `BA_REPKG_REQS.STRG_REQ_DT` | ITEM | P4200_STRG_REQ_DT | 4200 | – | MAPPED |  |
| 276 | `BA_REPKG_REQS.OWNER_NAME` | ITEM | P4200_OWNER_NAME | 4200 | – | MAPPED |  |
| 277 | `BA_REPKG_REQS.GOODS_ORIGIN_CD` | ITEM | P4200_GOODS_ORIGIN (meaning) | 4200 | – | MAPPED |  |
| 278 | `BA_REPKG_REQS.STRG_DIRECTION_CD` | ITEM | P4200_STRG_DIRECTION (meaning) | 4200 | – | MAPPED |  |
| 279 | `BA_REPKG_REQS.REPKG_RMRKS` | ITEM | P4200_REPKG_RMRKS | 4200 | – | MAPPED |  |
| 280 | `BA_REPKG_REQS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 281 | `BA_REPKG_REQS.POST-QUERY` | TRIGGER | POST-QUERY | 4200 | SPSS4200.POST_QUERY | MAPPED | port name, storage request values |
| 282 | `BA_REPKG_REQS.PRE-QUERY` | TRIGGER | EXECUTE-QUERY | 4200 | SPSS4200.PRE_QUERY | MAPPED | newest request of the number |
| 283 | `BA_REPKG_REQS.KEY-DELREC` | TRIGGER | BA_REPKG_REQS PRE-DELETE | 4200 | SPSS4200.PRE_DELETE | MAPPED | CGRI$CHK_BA_REPKG_REQS (attached items) |
| 285 | `BA_REPKG_REQS.POST-INSERT` | TRIGGER | P0_PAGE_PK | 4200 | SPSS4200.REQUEST_PAGE_PK | MAPPED | the record stays current; item attach after the first save (spec D5) |
| 286 | `BA_REPKG_REQS.PRE-DELETE` | TRIGGER | BA_REPKG_REQS PRE-DELETE | 4200 | SPSS4200.PRE_DELETE | MAPPED | activity 18-10-3 |
| 287 | `BA_REPKG_REQS.PRE-INSERT` | TRIGGER | BA_REPKG_REQS PRE-INSERT | 4200 | SPSS4200.PRE_INSERT | MAPPED | fiscal-year number, activity 18-10-1 (spec D7) |
| 288 | `BA_REPKG_REQS.PRE-UPDATE` | TRIGGER | BA_REPKG_REQS PRE-UPDATE | 4200 | SPSS4200.PRE_UPDATE | MAPPED | activity 18-10-2 |
| 289 | `BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | WHEN-CREATE-RECORD + read-only conditions | 4200 | SPSS4200.WHEN_CREATE_RECORD / BA_REPKG_REQS_IS_READ_ONLY | MAPPED | port of the user (spec D11), SET_REPKG_ORDER_STATUS, exit items |
| 290 | `BA_REPKG_REQS.PORT_CD.KEY-LISTVAL` | TRIGGER | LOV_SD_PORTS (Popup LOV + Additional Output) | – | LOV_APX.LOV_SD_PORTS | MAPPED |  |
| 291 | `BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM` | TRIGGER | PORT_CD VALIDATION | 4200 | SPSS4200.PORT_CD_VALIDATION | MAPPED | 18-200; name = Additional Output |
| 294 | `BA_REPKG_REQS.REPKG_REQ_NBR.KEY-LISTVAL` | TRIGGER | page 420001 (LOV form LOV_BA_REPKG_REQS) | 420001 | – | MAPPED | spec D4 |
| 295 | `BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM` | TRIGGER | DA "REPKG_REQ_NBR WHEN-VALIDATE-ITEM" + validation "REPKG_REQ_NBR VALIDATION" | 4200 | SPSS4200.REPKG_REQ_NBR_VALIDATE_ITEM / REPKG_REQ_NBR_VALIDATION | MAPPED | 18-285; 1 -> EXECUTE_QUERY; more -> search |
| 296 | `BA_REPKG_REQS.REPKG_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | page 420001 (page 0 SEARCH) | 420001 | – | MAPPED | spec D4 |
| 299 | `BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | DA "REPKG_REQ_DT WHEN-VALIDATE-ITEM" + validation "REPKG_REQ_DT VALIDATION" | 4200 | SPSS4200.REPKG_REQ_DT_VALIDATION | MAPPED | Hijri, 18-290, 18-300 |
| 300 | `BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE` | TRIGGER | WHEN-CREATE-RECORD / EXECUTE-QUERY | 4200 | SPSS4200.WHEN_CREATE_RECORD | MAPPED | today; query of the typed number |
| 301 | `BA_REPKG_REQS.PRESENT_TO_CUSTOMS.WHEN-BUTTON-PRESSED` | TRIGGER | – | – | – | DROPPED | hidden button = function TRNFR2REVIEW (spec D1) |
| 302 | `BA_REPKG_REQS.REJECT.WHEN-BUTTON-PRESSED` | TRIGGER | – | – | – | DROPPED | hidden button = function REJECT_REQ (spec D1) |
| 303 | `BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED` | TRIGGER | – | – | – | DROPPED | hidden button = function ACCEPT_REQ (spec D1) |
| 304 | `BA_REPKG_REQS.CORRECT.WHEN-BUTTON-PRESSED` | TRIGGER | – | – | – | DROPPED | hidden button = function CRRCT_REQ (spec D1) |
| 305 | `BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS.WHEN-BUTTON-PRESSED` | TRIGGER | – | – | – | DROPPED | hidden button = function DEL_ALL (spec D1) |
| 306 | `BA_REPKG_REQS.STRG_REQ_NBR.KEY-LISTVAL` | TRIGGER | SPSS4200_STORAGE_REQUESTS (Popup LOV + Additional Outputs) | – | LOV_APX.LOV_BA_STRG_REQS | MAPPED | LOV form LOV_BA_STRG_REQS, status 4 |
| 307 | `BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM` | TRIGGER | DA "STRG_REQ_NBR WHEN-VALIDATE-ITEM" + validation "STRG_REQ_NBR VALIDATION" | 4200 | SPSS4200.STRG_REQ_NBR_VALIDATION | MAPPED | 18-305 / 18-310 / 18-300 / transhipment |
| 308 | `BA_REPKG_REQS.STRG_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | SPSS4200_STORAGE_REQUESTS | – | LOV_APX.LOV_BA_STRG_REQS | MAPPED | Popup LOV button |
| 309 | `BA_REPKG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | STRG_REQ_NBR VALIDATION | 4200 | SPSS4200.STRG_REQ_NBR_VALIDATION | MAPPED | date set by the Popup LOV |
| 314 | `BA_STRG_REQ_ITEM2` | BLOCK | BA_STRG_REQ_ITEM2 (Form on BA_STRG_REQ_ITEMS, fetch only, Region Display Selector) | 4200 | SPSS4200.BA_STRG_REQ_ITEM2_SAVE_ROW | MAPPED | item chosen by STRD_ITEM_SEQ (spec D3) |
| 315 | `BA_STRG_REQ_ITEM2.PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 316 | `BA_STRG_REQ_ITEM2.STRG_REQ_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 317 | `BA_STRG_REQ_ITEM2.STRG_REQ_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 318 | `BA_STRG_REQ_ITEM2.MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 319 | `BA_STRG_REQ_ITEM2.MFST_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 320 | `BA_STRG_REQ_ITEM2.MFST_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 321 | `BA_STRG_REQ_ITEM2.BL_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 322 | `BA_STRG_REQ_ITEM2.BL_ITEM_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 323 | `BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ` | ITEM | P4200_STRD_ITEM_SEQ | 4200 | – | MAPPED |  |
| 324 | `BA_STRG_REQ_ITEM2.STRD_ITEM_LOV` | ITEM | Popup LOV button of P4200_STRD_ITEM_SEQ | 4200 | – | MAPPED |  |
| 325 | `BA_STRG_REQ_ITEM2.GDS_DESC` | ITEM | P4200_GDS_DESC | 4200 | – | MAPPED |  |
| 326 | `BA_STRG_REQ_ITEM2.ACTL_QTY` | ITEM | P4200_ACTL_QTY | 4200 | – | MAPPED |  |
| 327 | `BA_STRG_REQ_ITEM2.PKG_TYPE_CD` | ITEM | P4200_PKG_TYPE_CD | 4200 | – | MAPPED |  |
| 328 | `BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC` | ITEM | P4200_PT_PKG_TYPE_DESC | 4200 | – | MAPPED |  |
| 329 | `BA_STRG_REQ_ITEM2.ACTL_WGT` | ITEM | P4200_ACTL_WGT | 4200 | – | MAPPED |  |
| 330 | `BA_STRG_REQ_ITEM2.PKGS_QTY_BALC` | ITEM | P4200_PKGS_QTY_BALC | 4200 | – | MAPPED |  |
| 331 | `BA_STRG_REQ_ITEM2.PKGS_WGT_BALC` | ITEM | P4200_PKGS_WGT_BALC | 4200 | – | MAPPED |  |
| 332 | `BA_STRG_REQ_ITEM2.STRD_CNTNR_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 333 | `BA_STRG_REQ_ITEM2.GDS_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 334 | `BA_STRG_REQ_ITEM2.REPKG_REQ_NBR` | ITEM | BA_STRG_REQ_ITEM2_SAVE_ROW (attach / detach) | 4200 | – | MAPPED |  |
| 335 | `BA_STRG_REQ_ITEM2.REPKG_REQ_DT` | ITEM | BA_STRG_REQ_ITEM2_SAVE_ROW (attach / detach) | 4200 | – | MAPPED |  |
| 336 | `BA_STRG_REQ_ITEM2.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 337 | `BA_STRG_REQ_ITEM2.POST-QUERY` | TRIGGER | BA_STRG_REQ_ITEM2 POST-QUERY / SAVE_ROW | 4200 | SPSS4200.BA_STRG_REQ_ITEM2_POST_QUERY / BA_STRG_REQ_ITEM2_SAVE_ROW | MAPPED | type name; 18-340; attach (spec D10) |
| 338 | `BA_STRG_REQ_ITEM2.PRE-QUERY` | TRIGGER | BA_STRG_REQ_ITEM2 PRE-QUERY | 4200 | SPSS4200.BA_STRG_REQ_ITEM2_PRE_QUERY | MAPPED | chosen item or the first attached one |
| 340 | `BA_STRG_REQ_ITEM2.PRE-UPDATE` | TRIGGER | BA_STRG_REQ_ITEM2 SAVE_ROW | 4200 | SPSS4200.BA_STRG_REQ_ITEM2_SAVE_ROW | MAPPED | detach an item without results |
| 341 | `BA_STRG_REQ_ITEM2.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | – | – | – | DROPPED | ENABLE_STRD_ITEM: item chosen by the Popup LOV |
| 348 | `BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.KEY-LISTVAL` | TRIGGER | SPSS4200_STORAGE_ITEMS (Popup LOV) | – | LOV_APX.LOV_BA_STRG_ITEMS | MAPPED | LOV form LOV_BA_STRG_ITEMS |
| 349 | `BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | STRD_ITEM_SEQ WHEN-VALIDATE-ITEM | 4200 | SPSS4200.STRD_ITEM_SEQ_VALIDATION | MAPPED | 18-345 + submit ITEM_QUERY |
| 350 | `BA_STRG_REQ_ITEM2.STRD_ITEM_LOV.WHEN-BUTTON-PRESSED` | TRIGGER | SPSS4200_STORAGE_ITEMS | – | LOV_APX.LOV_BA_STRG_ITEMS | MAPPED | Popup LOV button |
| 352 | `BA_STRG_REQ_ITEM2.GDS_DESC.WHEN-NEW-ITEM-INSTANCE` | TRIGGER | STRD_ITEM_SEQ WHEN-VALIDATE-ITEM | 4200 | – | MAPPED | EXECUTE_QUERY of the item = submit ITEM_QUERY (D3) |
| 362 | `BA_RPKG_RSLTD_ITEMS` | BLOCK | BA_RPKG_RSLTD_ITEMS (editable IG i:u:d, Region Display Selector) | 4200 | SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW | MAPPED | 3 rows; balances moved by the row save (D2) |
| 363 | `BA_RPKG_RSLTD_ITEMS.RPKG_WGT2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 364 | `BA_RPKG_RSLTD_ITEMS.RPKG_QTY2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 365 | `BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_STATUS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 366 | `BA_RPKG_RSLTD_ITEMS.PORT_CD` | ITEM | grid query join on the item (P4200_ITEM_ROW_ID); copied by the row save | 4200 | – | MAPPED |  |
| 367 | `BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR` | ITEM | grid query join on the item (P4200_ITEM_ROW_ID); copied by the row save | 4200 | – | MAPPED |  |
| 368 | `BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT` | ITEM | grid query join on the item (P4200_ITEM_ROW_ID); copied by the row save | 4200 | – | MAPPED |  |
| 369 | `BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ` | ITEM | grid query join on the item (P4200_ITEM_ROW_ID); copied by the row save | 4200 | – | MAPPED |  |
| 370 | `BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ` | ITEM | grid column RSLTD_ITEM_SEQ | 4200 | – | MAPPED |  |
| 371 | `BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_DESC` | ITEM | grid column RSLTD_ITEM_DESC | 4200 | – | MAPPED |  |
| 372 | `BA_RPKG_RSLTD_ITEMS.RPKG_QTY` | ITEM | grid column RPKG_QTY | 4200 | – | MAPPED |  |
| 373 | `BA_RPKG_RSLTD_ITEMS.RSLTD_QTY` | ITEM | grid column RSLTD_QTY | 4200 | – | MAPPED |  |
| 374 | `BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD` | ITEM | grid column PKG_TYPE_CD | 4200 | – | MAPPED |  |
| 375 | `BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD2` | ITEM | Popup LOV button of PKG_TYPE_CD | 4200 | – | MAPPED |  |
| 376 | `BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC` | ITEM | grid column L_PT_PKG_TYPE_DESC | 4200 | – | MAPPED |  |
| 377 | `BA_RPKG_RSLTD_ITEMS.RPKG_WGT` | ITEM | grid column RPKG_WGT | 4200 | – | MAPPED |  |
| 378 | `BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC` | ITEM | BA_RPKG_RSLTD_ITEMS_SAVE_ROW (= the result values on insert) | 4200 | – | MAPPED |  |
| 379 | `BA_RPKG_RSLTD_ITEMS.RSLTD_WGT` | ITEM | grid column RSLTD_WGT | 4200 | – | MAPPED |  |
| 380 | `BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC` | ITEM | BA_RPKG_RSLTD_ITEMS_SAVE_ROW (= the result values on insert) | 4200 | – | MAPPED |  |
| 381 | `BA_RPKG_RSLTD_ITEMS.RPKG_RMRKS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 382 | `BA_RPKG_RSLTD_ITEMS.POST-QUERY` | TRIGGER | BA_RPKG_RSLTD_ITEMS query (outer join PKG_TYPES) | 4200 | – | MAPPED |  |
| 383 | `BA_RPKG_RSLTD_ITEMS.PRE-QUERY` | TRIGGER | – | – | – | DROPPED | no business logic |
| 384 | `BA_RPKG_RSLTD_ITEMS.PRE-INSERT` | TRIGGER | BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data | 4200 | SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW | MAPPED | sequence, result balances |
| 385 | `BA_RPKG_RSLTD_ITEMS.KEY-DELREC` | TRIGGER | BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data / BA_STRG_REQ_ITEM2 SAVE_ROW | 4200 | SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW | MAPPED | grid row delete, item detached without results (D10) |
| 386 | `BA_RPKG_RSLTD_ITEMS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 388 | `BA_RPKG_RSLTD_ITEMS.KEY-CLRBLK` | TRIGGER | – | – | – | DROPPED | grid Reset / page reload |
| 389 | `BA_RPKG_RSLTD_ITEMS.KEY-CLRREC` | TRIGGER | – | – | – | DROPPED | grid Reset / page reload |
| 390 | `BA_RPKG_RSLTD_ITEMS.WHEN-NEW-BLOCK-INSTANCE` | TRIGGER | grid columns read only | 4200 | SPSS4200.BA_RPKG_RSLTD_ITEMS_READ_ONLY | MAPPED | 18-7, transhipment BL (D12) |
| 391 | `BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | grid columns read only per row + default | 4200 | SPSS4200.BA_RPKG_RSLTD_ITEMS_READ_ONLY | MAPPED | EDI_STA_CD 4, exit items; RSLTD_ITEM_DESC default P4200_GDS_DESC |
| 392 | `BA_RPKG_RSLTD_ITEMS.WHEN-REMOVE-RECORD` | TRIGGER | BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data | 4200 | SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW | MAPPED | balances back (D2) |
| 393 | `BA_RPKG_RSLTD_ITEMS.WHEN-VALIDATE-RECORD` | TRIGGER | BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data | 4200 | SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW | MAPPED | balance arithmetic (D2) |
| 399 | `BA_RPKG_RSLTD_ITEMS.RPKG_QTY.WHEN-VALIDATE-ITEM` | TRIGGER | DA "BA_RPKG_RSLTD_ITEMS RPKG_QTY WHEN-VALIDATE-ITEM" + validation "BA_RPKG_RSLTD_ITEMS RPKG_QTY VALIDATION" | 4200 | SPSS4200.RPKG_QTY_WHEN_VALIDATE_ITEM / RPKG_QTY_VALIDATION | MAPPED | 18-315 / 18-320 |
| 401 | `BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.KEY-LISTVAL` | TRIGGER | LOV_PKG_TYPES (grid Popup LOV + Additional Output) | – | LOV_APX.LOV_PKG_TYPES | MAPPED |  |
| 402 | `BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM` | TRIGGER | BA_RPKG_RSLTD_ITEMS PKG_TYPE_CD VALIDATION | 4200 | SPSS4200.PKG_TYPE_CD_VALIDATION | MAPPED | 18-325 |
| 403 | `BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD2.WHEN-BUTTON-PRESSED` | TRIGGER | LOV_PKG_TYPES | – | LOV_APX.LOV_PKG_TYPES | MAPPED | Popup LOV button |
| 406 | `BA_RPKG_RSLTD_ITEMS.RPKG_WGT.WHEN-VALIDATE-ITEM` | TRIGGER | BA_RPKG_RSLTD_ITEMS RPKG_WGT VALIDATION | 4200 | SPSS4200.RPKG_WGT_VALIDATION | MAPPED | 18-330 / 18-335 / 18-6 |
| 411 | `FORM.PRE-FORM` | TRIGGER | P4200_HIJRI_DATE_FORMAT | 4200 | – | MAPPED | date format; NIB frame dropped |
| 412 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS / ADJ_FUNS / HEADER TITLE | 4200 | SPSS4200.ADJ_FUNS | MAPPED | module id, side-menu allow-list |
| 414 | `FORM.KEY-ENTQRY` | TRIGGER | page 420001 (search) | 420001 | – | MAPPED | page 0 SEARCH |
| 415 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 418 | `FORM.KEY-DELREC` | TRIGGER | BA_REPKG_REQS PRE-DELETE | 4200 | SPSS4200.PRE_DELETE | MAPPED | page 0 DELETE |
| 419 | `FORM.KEY-F5` | TRIGGER | Process form / BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data | 4200 | – | MAPPED | page 0 SAVE (COMMIT) |
| 430 | `FORM.KEY-EXEQRY` | TRIGGER | EXECUTE-QUERY | 4200 | SPSS4200.PRE_QUERY | MAPPED | REPKG_REQ_NBR typed on a new record |
| 443 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 444 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 445 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 446 | `PRINT_REPORT` | PROGRAM_UNIT | custom-event DAs "<CODE> EXECUTE-FUNCTION" + process EXECUTE-FUNCTION | 4200 | SPSS4200.CALL_FUNCTION | MAPPED | PRINT_REQ ARD link (D6) |
| 447 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | custom-event DAs "<CODE> EXECUTE-FUNCTION" + process EXECUTE-FUNCTION | 4200 | – | MAPPED | TMPLT dispatch -> page 0 FUNCS custom events |
| 448 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 449 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 450 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 451 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 452 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 453 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 454 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 455 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 456 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 457 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 458 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_REQUEST_STATUS; GOODS_ORIGIN / STRG_DIRECTION meanings | – | LOV_APX.REFERENCE_CODES | MAPPED | list items |
| 459 | `CGFK$QRY_BA_REPKG_REQS_REPRQ_S` | PROGRAM_UNIT | POST-QUERY | 4200 | SPSS4200.POST_QUERY | MAPPED | port name |
| 460 | `CGFK$CHK_BA_REPKG_REQS_REPRQ_S` | PROGRAM_UNIT | PORT_CD VALIDATION | 4200 | SPSS4200.PORT_CD_VALIDATION | MAPPED |  |
| 461 | `CG$SPSS4200_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 462 | `CGFK$QRY_BA_REPKG_REQS_REPRQ_B` | PROGRAM_UNIT | POST-QUERY | 4200 | SPSS4200.POST_QUERY | MAPPED | storage request values |
| 463 | `CGFK$CHK_BA_REPKG_REQS_REPRQ_B` | PROGRAM_UNIT | STRG_REQ_NBR VALIDATION | 4200 | SPSS4200.STRG_REQ_NBR_VALIDATION | MAPPED |  |
| 464 | `CGUV$CHK_REPRQ_PK` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 465 | `CGFK$CHK_BA_STRG_REQ_ITEM2_SRI` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 466 | `CGFK$CHK_BA_STRG_REQ_ITEM2_2` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 467 | `CGFK$CHK_BA_STRG_REQ_ITEM2_3` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 468 | `CGFK$QRY_BA_STRG_REQ_ITEM2_SRI` | PROGRAM_UNIT | BA_STRG_REQ_ITEM2 POST-QUERY | 4200 | SPSS4200.BA_STRG_REQ_ITEM2_POST_QUERY | MAPPED |  |
| 469 | `CGFK$CHK_BA_STRG_REQ_ITEM2_4` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 470 | `CGFK$CHK_BA_STRG_REQ_ITEM2_5` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 471 | `CGFK$CHK_BA_STRG_REQ_ITEM2_6` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 472 | `CGUV$CHK_SRI_PK` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 473 | `CGFK$CHK_BA_RPKG_RSLTD_ITEMS_R` | PROGRAM_UNIT | BA_RPKG_RSLTD_ITEMS PKG_TYPE_CD VALIDATION | 4200 | SPSS4200.PKG_TYPE_CD_VALIDATION | MAPPED |  |
| 474 | `CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R` | PROGRAM_UNIT | BA_RPKG_RSLTD_ITEMS query | 4200 | – | MAPPED | outer join |
| 475 | `CGFK$CHK_BA_RPKG_RSLTD_ITEM2` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 476 | `CGUV$CHK_RRI_PK` | PROGRAM_UNIT | – | – | – | DROPPED | key / FK check of a column never entered here (keys set by the server) |
| 477 | `CGSP$DERIVE_BA_RPKG_RSLTD_ITEM` | PROGRAM_UNIT | BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data | 4200 | SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW | MAPPED | RSLTD_ITEM_SEQ |
| 478 | `CGRI$CHK_BA_REPKG_REQS` | PROGRAM_UNIT | BA_REPKG_REQS PRE-DELETE | 4200 | SPSS4200.PRE_DELETE | MAPPED |  |
| 479 | `CGRI$CHK_BA_RPKG_RSLTD_ITEMS` | PROGRAM_UNIT | BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data | 4200 | SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW | MAPPED | OTI_RRI_FK |
| 480 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | generic constraint texts -> FORMS_APX error handler |
| 481 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 482 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 483 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 484 | `SHOW_BUTTONS` | PROGRAM_UNIT | – | – | – | DROPPED | never called; buttons hidden (D1) |
| 485 | `EXEC_FUNS` | PROGRAM_UNIT | custom-event DAs "<CODE> EXECUTE-FUNCTION" + process EXECUTE-FUNCTION | 4200 | SPSS4200.CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS | MAPPED | 8 functions |
| 486 | `ADJ_FUNS` | PROGRAM_UNIT | ADJ_FUNS | 4200 | SPSS4200.ADJ_FUNS | MAPPED | allow-list + run-time check |
| 487 | `SET_REPKG_ORDER_STATUS` | PROGRAM_UNIT | read-only conditions | 4200 | SPSS4200.BA_REPKG_REQS_IS_READ_ONLY / BA_RPKG_RSLTD_ITEMS_READ_ONLY | MAPPED |  |
| 488 | `MAKE_ITEMS_REQUIRED` | PROGRAM_UNIT | REQUIRED validations | 4200 | – | MAPPED |  |
| 489 | `ENABLE_STRG_REQ` | PROGRAM_UNIT | P4200_STRG_REQ_NBR read only on a queried request | 4200 | – | MAPPED |  |
| 490 | `ENABLE_REPKG_REQ` | PROGRAM_UNIT | P4200_REPKG_REQ_NBR / DT read only on a queried request | 4200 | – | MAPPED |  |
| 491 | `DEL_ALL_ITEMS_PROC` | PROGRAM_UNIT | EXECUTE-FUNCTION | 4200 | SPSS4200.EXEC_FUNS | MAPPED | DEL_ALL (D9) |
| 492 | `CALL_STRG_REQ_NBR_LOV` | PROGRAM_UNIT | SPSS4200_STORAGE_REQUESTS | – | LOV_APX.LOV_BA_STRG_REQS | MAPPED |  |
| 493 | `CALL_REPKG_REQ_NBR_LOV` | PROGRAM_UNIT | page 420001 | 420001 | – | MAPPED | search page |
| 494 | `ACCEPT_REQ` | PROGRAM_UNIT | EXECUTE-FUNCTION | 4200 | SPSS4200.EXEC_FUNS | MAPPED | remaining balances booked (D8) |
| 495 | `ENABLE_STRD_ITEM` | PROGRAM_UNIT | – | – | – | DROPPED | item always chosen by the Popup LOV |
| 496 | `CALL_STRD_ITEM_LOV` | PROGRAM_UNIT | SPSS4200_STORAGE_ITEMS | – | LOV_APX.LOV_BA_STRG_ITEMS | MAPPED |  |
| 497 | `CGDV$BA_STRG_REQ_ITEM2_MFST_TY` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 498 | `CGFK$BA_RPKG_RSLTD_ITEMS_PKG_T` | LOV | LOV_PKG_TYPES | – | LOV_APX.LOV_PKG_TYPES | MAPPED | Popup LOV grid column PKG_TYPE_CD |
| 499 | `CGFK$BA_REPKG_REQS_PORT_CD` | LOV | LOV_SD_PORTS | – | LOV_APX.LOV_SD_PORTS | MAPPED | Popup LOV page item P4200_PORT_CD |
| 500 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 501 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 502 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 503 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 504 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 505 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 506 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 507 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 508 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 509 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 510 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 511 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 512 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 513 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 514 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 515 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 516 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 517 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 518 | `P_JOB_ID` | PARAMETER | P_JOB_ID | – | – | MAPPED | f345 session state |
| 519 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 520 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 521 | `P_USER_TYPE` | PARAMETER | V_USR_TYPE | – | – | MAPPED | f345 session state |
| 522 | `P_PORT_TYPE` | PARAMETER | P_PORT_TYPE | – | – | MAPPED | f345 session state |
| 523 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | f345 session state |
| 524 | `P_MODULE_ID` | PARAMETER | P4200_MODULE_ID | 4200 | – | MAPPED | f345 session state |
| 525 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 526 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 527 | `P_USER_ID` | PARAMETER | SSO_APP_USER | – | – | MAPPED | f345 session state |
| 528 | `P_WS_ID` | PARAMETER | P_GLOBAL_V_WS_ID | – | – | MAPPED | f345 session state |
| 529 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 530 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 530 objects - DROPPED 408, MAPPED 122 (frame items / triggers / guards are listed only in registry/SPSS4200_registry.sql).
