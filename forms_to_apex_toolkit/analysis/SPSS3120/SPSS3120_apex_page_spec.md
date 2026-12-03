# SPSS3120 – APEX Page Specification (step 03)

- **Form:** SPSS3120 (إدخال أصناف بوالص الصادر) → application **203530**, pages **3120** (`SPSS3120`), **312001** (`SPSS3120_SEARCH`) and list dialog **9014** (`LOV_BL_ENTRD_ITEMS`), page group `SPSS`
- **Package:** `SPSS3120` 002 (001 in `rollback/SPSS3120/v001/`) · `LOV_APX` 017 (`LOV_MANIFEST_NUMBERS`, `_DATES`, `_BLS`, `_BL_ITEMS`; 016 in `rollback/LOV_APX/v016/`) · **Generator:** `scripts/gen_apex_spss3120.py` · **Export:** `apex/SPSS3120/f345_spss3120.sql`
- **Author / date:** Claude Code, 2026-12-01; 2026-12-02 LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS as Popup LOVs (user request) · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 3120 | SPSS3120 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS3120.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |
| 312001 | SPSS3120_SEARCH / SPSS3120-SEARCH | modal 1800×800 (page 0 SEARCH) | f345 search page: the BL items (D1) |
| 9014 | LOV_BL_ENTRD_ITEMS / LOV-BL-ENTRD-ITEMS | modal 1200×600, read only | LOV form LOV_BL_ENTRD_ITEMS (functions DSP_ITEM_ENTRS / DSP_DT_ENTRS / DSP_BL_ENTRS) |

The module is opened from the menu (no caller passes parameters).

## 2. Page 3120 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`VSSL_BL_ITEMS_HERO`) | Static, Hero | OLB TITLE → `FORMS_APX.HEADER_TITLE` (default «إدخال أصناف بوالص الصادر») |
| 10 | صنف البوليصة (`VSSL_BL_ITEMS`) | native Form region on VSSL_BL_ITEMS, key ROWID = `P0_PAGE_PK`, **not editable** (Update / Delete Allowed = false, POST-RECORD QUERY_STATUS), template Interactive Report | block VSSL_BL_ITEMS |
| 20 | مدخلات صنف البوليصة (`BL_ITEM_ENTRIES`) | editable Interactive Grid on BL_ITEM_ENTRIES of the open item (i:u:d, PL/SQL row save), template Standard, 5 rows; shown while an item is open | block BL_ITEM_ENTRIES (relation CGFK$BIN_VBI_FK) |

## 3. Items

**VSSL_BL_ITEMS** – keys: `PORT_CD` (readonly, = `P_CURR_PORT_CD`) + `L_SDP_PORT_NAME`, `MFST_TYPE` (Select List `LOV_EXPORT_MFST_TYPES` 2 / 6, default 2), `MFST_NBR` (Popup LOV `LOV_MANIFEST_NUMBERS` on the column, R = D = the number, no `_PK` item (user 2026-12-02); the number repeats every year, so no manual entry: typing opens the list searched by the typed text and the user picks the manifest; Additional Outputs MFST_DT → `MFST_DT`, VSSL_ARBC_NAME → `L_SHP_VSSL_ARBC_NAME`; cascading parent `MFST_TYPE`), `MFST_DT` (readonly, Hijri; filled by the output), `L_SHP_VSSL_ARBC_NAME`, `BL_SEQ` (Popup LOV `LOV_MANIFEST_BLS`, typing allowed, cascading parents MFST_TYPE / MFST_NBR / MFST_DT, output BL_NBR → `L_VB_BL_NBR`; DA → EXECUTE_QUERY of the first item), `L_VB_BL_NBR`, declaration `L_DCLTN_DCLTN_NBR` / `_DT` / `_STA_CD` / `L_DCLTN_ST_STA_DESC` (Forms `L_DCLTN_ST_DCLTN_STA_DESC`: the page item name would be 31 bytes), `ITEM_SEQ` (Popup LOV `LOV_MANIFEST_BL_ITEMS`, typing allowed, cascading parent BL_SEQ, outputs description / mark / container seq / container mark; DA → EXECUTE_QUERY); the LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS and the buttons MF_LOV_BUT / BL_LOV_BUT / BLI_LOV_BUT = these Popup LOVs (their columns = the columns of the LOV forms, Items to Submit = the header keys); item data `ITEM_GDS_DESC`, `GDS_TYPE_CD` + `L_SGT_GDS_TYPE_DESC`, `ITEM_MARK`, `CNTNR_SEQ` + `L_VC_CNTNR_MRK`, `L_CNTT_CNTNR_TYPE`, `ACTL_QTY`, `L_PT_PKG_TYPE_DESC`, `ACTL_WGT`; totals `TOT_ENTRD_QTY`, `REST_QTY`, `TOT_ENTRD_WT`, `REST_WT`. Database items not editable = readonly Text Field (CLAUDE.md 4c.3b).

Hidden: `ROW_ID`, `PKG_TYPE_CD`, `L_VM_SHIP_CD`, `L_VB_BL_STG_CD`, `L_SGT_MARK_REQ`, `L_VC_CNTNR_TYPE_CD`, `L_VB_STATS_DCLTN_ISN`, `L_VB_DCLTN_ISN`, `PRINT_CNT`, `L_DCLTN_EDI_STA_CD`, `BL_EXISTS` / `ITEM_EXISTS` (N), `ENTRIES_LOCKED` (alert text of MAKE_BLOCK_QUERY_ONLY), `ENTRY_LOC_DEFAULT`, `ENTRY_ROW_ID` (selected grid row), `ENTRY_MESSAGE`, `FUNCTION_CODE`, `CONFIRM_TEXT`, `CALL_URL`, `CALL_TARGET`, `FUNCTION_MESSAGE`, `MODULE_ID`, `HERO_TITLE`, `HIJRI_DATE_FORMAT`.

**BL_ITEM_ENTRIES** (grid columns) – `ROW_ID` (hidden key), `ENTRY_DT` (Hijri text, query only – set by the save), `ENTRY_LOC_CD` (Select List `LOV_BL_ITEM_ENTRY_LOC`, required, default `P3120_ENTRY_LOC_DEFAULT`, read only for P_CLASS_CD 19), `ENTRY_TYPE_CD` (Select List `LOV_ENTRY_TYPES`, required, default 2, read only when the item has no container), `ENTRD_QTY` (required, `number_only`), `ENTRD_WT` (required, decimal, default 0), `ENTRY_RMRKS`. Every editable column is read only while `P3120_ENTRIES_LOCKED` is set. Not shown: the master keys (CopyValueFrom VSSL_BL_ITEMS.* – taken from the open item by the save) and ENTRY_SEQ (PRE-INSERT).

Search page 312001: hidden `P312001_P_PORT_CD / _P_MFST_TYPE / _P_MFST_NBR / _P_MFST_DT / _P_BL_SEQ` (process PARAMETERS from the header of 3120), search text `P312001_SEARCH`; grid columns MFST_NBR, MFST_DT, vessel, BL_SEQ, BL number, ITEM_SEQ (link → page 3120, P0_PAGE_PK = URL-safe ROWID, clear cache 3120), item description, mark, container. Every item of the export manifests of the port and type (narrowed by the typed manifest / date / BL) on opening, no sorting.

List dialog 9014: hidden `P9014_P_PORT_CD … _P_BL_SEQ`, `P9014_P_ITEM_SEQ`, `P9014_P_ENTRY_DT` (page_url of `SPSS3120.CALL_FUNCTION`); grid ITEM_SEQ, item description, item quantity / weight, container, ENTRY_DT, entered quantity / weight; button إغلاق.

## 4. Page 0 toolbar

`SAVE` (or `CREATE` while no item is open) saves the grid (insert / update / delete of entries); `DELETE` is refused on the BL item (Delete Allowed = false – an entry is deleted with the grid row action, then SAVE); `SEARCH` → 312001; `CLEAR` = KEY-CLRBLK / KEY-CLRFRM; `FUNCS` → the side-menu functions (§5).

## 5. Functions (f345 drawer, SPSS2400 pattern)

`ADJ_FUNS` is `NULL`: every function is enabled; each needs an open item (CALL_ENTRD_ITEMS_LOV: BL_SEQ not null). Each code has a DA `<code> EXECUTE-FUNCTION` (FOS `CHECK_FUNCTION` → confirm text → `apex.message.confirm`) and the common DA `FUNCTION CONFIRMED` (FOS `CALL_FUNCTION` → dialog 9014 or submit `EXECUTE_FUNCTION`).

| Code | Effect |
|---|---|
| DSP_ITEM_ENTRS | dialog 9014: the entries of the item |
| DSP_DT_ENTRS | dialog 9014: the entries of the item on the date of the selected grid row (no row / unsaved row: every date) |
| DSP_BL_ENTRS | dialog 9014: the entries of every item of the BL |
| ENTR_ALL_BL_ITEMS | confirm 18-209 → process `EXECUTE-FUNCTION` = `EXEC_FUNS`: one entry per item of the BL without an entry (D4, D6) |

## 6. Shared components (new)

LOVs `LOV_EXPORT_MFST_TYPES` (static: 2 مانفيست صادر بضائع, 6 صادر ايداع – the WHEN-NEW-FORM-INSTANCE list), `LOV_ENTRY_TYPES` (`REFERENCE_CODES('ENTRY_TYPES')`), `LOV_BL_ITEM_ENTRY_LOC` (`REFERENCE_CODES('BL_ITEM_ENTRY_LOC')`); Popup LOVs (LOV_APX 017, 021) `LOV_MANIFEST_NUMBERS` (LOV_VSSL_MFSTS: manifests of the port / type, newest first; R = D = MFST_NBR), `LOV_MANIFEST_BLS` (LOV_VSSL_BLS: BLs of the manifest; R = BL_SEQ), `LOV_MANIFEST_BL_ITEMS` (LOV_VSSL_BL_ITEMS: items of the BL; R = ITEM_SEQ). Text Messages `BIN_PK`, `BIN_VBI_FK`. No application item (f345 `P_CURR_PORT_CD`, `P_CLASS_CD`, `SSO_APP_USER`, `P_GLOBAL_V_WS_ID`).

## 7. Validations

| Name | Code | When |
|---|---|---|
| MFST_NBR / BL_SEQ / ITEM_SEQ REQUIRED | `FORMS_APX.REQUIRED_VALIDATION` | EXECUTE_QUERY |
| MFST_NBR VALIDATION | `MFST_NBR_VALIDATION` (18-570) | EXECUTE_QUERY |
| BL_SEQ VALIDATION | `BL_SEQ_VALIDATION` (18-440) | EXECUTE_QUERY |
| ITEM_SEQ VALIDATION | `ITEM_SEQ_VALIDATION` (18-218 / 995 / 996 / 997, 18-440) | EXECUTE_QUERY |
| BL_ITEM_ENTRIES LOCKED | `:P3120_ENTRIES_LOCKED` | grid row C / U / D while locked |
| BL_ITEM_ENTRIES ENTRY_LOC_CD / ENTRY_TYPE_CD / ENTRD_QTY / ENTRD_WT REQUIRED | `FORMS_APX.REQUIRED_VALIDATION` | grid row C / U |
| BL_ITEM_ENTRIES ENTRY_LOC_CD VALIDATION | `ENTRY_LOC_CD_VALIDATION` (class list, D3) | grid row C / U |
| BL_ITEM_ENTRIES ENTRD_QTY / ENTRD_WT VALIDATION | 18-211 / 212, 18-213 / 214 | grid row C / U |
| BL_ITEM_ENTRIES WHEN-VALIDATE-RECORD | `BL_ENTRIES_VALIDATE_RECORD` | grid row C / U |

## 8. Processes (page 3120)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 20 / 40 | P0_PAGE_PK CHECK / PARAMETERS | f345 | – |
| 50 | WHEN-NEW-FORM-INSTANCE | `WHEN_NEW_FORM_INSTANCE` (ENTRY_LOC_CD default) | – |
| 70 / 80 | P0_PAGE_PK / Initialize form VSSL_BL_ITEMS | f345 / NATIVE_FORM_INIT | – |
| 82 / 84 | POST-QUERY / WHEN-NEW-RECORD-INSTANCE | names + declaration / totals + lock text | item open |
| 86 | WHEN-CREATE-RECORD | port + name | no item |
| 100 | HEADER TITLE | hero | – |
| After Submit 4 | EXECUTE-FUNCTION | `EXEC_FUNS` | request EXECUTE_FUNCTION |
| 5 | EXECUTE-QUERY | `:P0_PAGE_PK := PRE_QUERY(...)` | request EXECUTE_QUERY |
| 10 | KEY-DELREC | refused | DELETE |
| 110 | BL_ITEM_ENTRIES - Save Interactive Grid Data | `BL_ITEM_ENTRIES_SAVE_ROW` per row, «تم الحفظ بنجاح» | CREATE / SAVE |
| 120 | BL_ITEM_ENTRIES POST-INSERT | `BL_ITEM_ENTRIES_POST_INSERT` (message `&P3120_ENTRY_MESSAGE.`) | CREATE / SAVE |

Computation: `P3120_HIJRI_DATE_FORMAT := FORMS_APX.HIJRI_DATE_FORMAT`. Page 312001: `CLEAR SEARCH`, `PARAMETERS`.

## 10. Dynamic actions (page 3120)

| Name | Event | Actions |
|---|---|---|
| ENTRIES LOCKED | page load, `P3120_ENTRIES_LOCKED` not empty | alert with the text (STR.DISPARBMSG ERROR) |
| BL_ITEM_ENTRIES ENTRY_TYPE_CD / ENTRD_QTY / ENTRD_WT WHEN-VALIDATE-ITEM | change of the column | native Execute Server-side Code (CLAUDE.md 4c.3f) |
| BL_ITEM_ENTRIES SELECTION CHANGE | IG selection change | Set Value `P3120_ENTRY_ROW_ID` |
| `<code>` EXECUTE-FUNCTION (4) / FUNCTION CONFIRMED | custom events of the drawer | FOS CHECK_FUNCTION / CALL_FUNCTION; confirm / dispatch (one-line JS) |

## 11. Text Messages

`BIN_PK` (يوجد سجل سابق بنفس البيانات الرئيسية – CGTE$CHECK_CONSTRAINT_VIO, ORA-00001), `BIN_VBI_FK` (CIC_AMSG 13 – ORA-02291). No other export uses these names.

## 12. Branch

After processing → page 3120 with `#SUCCESS_MSG#` (P0_PAGE_PK kept).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | no search form: the toolbar search is the query mode of VSSL_BL_ITEMS; the three LOV forms (now Popup LOVs) fill the keys | page 0 SEARCH = f345 search page 312001: the BL items of the export manifests of the port and type, narrowed by the typed manifest / BL; picking an item opens it |
| D2 | LOV_BL_ENTRD_ITEMS OK → :GLOBAL.ENTRY_SEQ + re-query of BL_ITEM_ENTRIES | dialog 9014 is display only (the grid already shows every entry of the item) |
| D3 | WHEN-NEW-FORM-INSTANCE shows only location 1 (class 19) or 2 / 3 (class 22) in the ENTRY_LOC_CD list | the list shows every location; the row validation refuses another one (read only for class 19) |
| D4 | ENTR_ALL_BL_ITEMS commits the pending changes first (DO_KEY COMMIT_FORM) | the function does not save pending grid edits: save first (the page warns about unsaved changes) |
| D5 | SADR_INI fails (NO_DATA_FOUND) for a BL with only a statistical declaration; FORMS_DDL('COMMIT') | skipped without a declaration; no COMMIT (APEX commits with the save) |
| D6 | ENTR_ALL_BL_ITEMS logs every automatic entry with the key of the current item / current entry | the key of each inserted entry |
| D7 | the lock checks differ per trigger (ITEM_SEQ / master WHEN-NEW-RECORD-INSTANCE: 218 / 995 / 996 / 997; detail: 24HOURSEXP, 218 / 995 / 996 incl. status 17 + EDI 2) | a typed item is refused by the master checks; an open item (also from the search page) locks the grid by the union of both trigger checks |

JavaScript (CLAUDE.md 4c.2): one-line actions only – 4 confirm actions, the dispatch and the selection Set Value (SPSS2400 / SPSS2220 patterns).

## 14. Traceability (Forms object → APEX)

| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | VSSL_BL_ITEMS_HERO | 3120 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 245 | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | TRIGGER | BL_ITEM_ENTRIES - Save Interactive Grid Data | 3120 | SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW | MAPPED | page 0 SAVE (COMMIT) |
| 261 | `VSSL_BL_ITEMS` | BLOCK | VSSL_BL_ITEMS (Form on VSSL_BL_ITEMS, key ROWID, fetch only) | 3120 | – | MAPPED | single record never saved: the typed keys choose the BL item (EXECUTE_QUERY -> P0_PAGE_PK) |
| 262 | `VSSL_BL_ITEMS.L_DCLTN_EDI_STA_CD` | ITEM | P3120_L_DCLTN_EDI_STA_CD | 3120 | – | MAPPED |  |
| 263 | `VSSL_BL_ITEMS.PRINT_CNT` | ITEM | P3120_PRINT_CNT | 3120 | – | MAPPED |  |
| 264 | `VSSL_BL_ITEMS.L_VM_SHIP_CD` | ITEM | P3120_L_VM_SHIP_CD | 3120 | – | MAPPED |  |
| 265 | `VSSL_BL_ITEMS.L_VB_BL_STG_CD` | ITEM | P3120_L_VB_BL_STG_CD | 3120 | – | MAPPED |  |
| 266 | `VSSL_BL_ITEMS.L_SGT_MARK_REQ` | ITEM | P3120_L_SGT_MARK_REQ | 3120 | – | MAPPED |  |
| 267 | `VSSL_BL_ITEMS.PORT_CD` | ITEM | P3120_PORT_CD | 3120 | – | MAPPED |  |
| 268 | `VSSL_BL_ITEMS.PORT_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 269 | `VSSL_BL_ITEMS.L_SDP_PORT_NAME` | ITEM | P3120_L_SDP_PORT_NAME | 3120 | – | MAPPED |  |
| 270 | `VSSL_BL_ITEMS.MFST_TYPE` | ITEM | P3120_MFST_TYPE | 3120 | – | MAPPED |  |
| 271 | `VSSL_BL_ITEMS.MFST_NBR` | ITEM | P3120_MFST_NBR | 3120 | – | MAPPED |  |
| 272 | `VSSL_BL_ITEMS.MF_LOV_BUT` | ITEM | the Popup LOV button of P3120_MFST_NBR | 3120 | – | MAPPED |  |
| 273 | `VSSL_BL_ITEMS.MFST_DT` | ITEM | P3120_MFST_DT | 3120 | – | MAPPED |  |
| 274 | `VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME` | ITEM | P3120_L_SHP_VSSL_ARBC_NAME | 3120 | – | MAPPED |  |
| 275 | `VSSL_BL_ITEMS.BL_SEQ` | ITEM | P3120_BL_SEQ | 3120 | – | MAPPED |  |
| 276 | `VSSL_BL_ITEMS.BL_LOV_BUT` | ITEM | the Popup LOV button of P3120_BL_SEQ | 3120 | – | MAPPED |  |
| 277 | `VSSL_BL_ITEMS.L_VB_BL_NBR` | ITEM | P3120_L_VB_BL_NBR | 3120 | – | MAPPED |  |
| 278 | `VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR` | ITEM | P3120_L_DCLTN_DCLTN_NBR | 3120 | – | MAPPED |  |
| 279 | `VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT` | ITEM | P3120_L_DCLTN_DCLTN_DT | 3120 | – | MAPPED |  |
| 280 | `VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD` | ITEM | P3120_L_DCLTN_DCLTN_STA_CD | 3120 | – | MAPPED |  |
| 281 | `VSSL_BL_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC` | ITEM | P3120_L_DCLTN_ST_STA_DESC | 3120 | – | MAPPED |  |
| 282 | `VSSL_BL_ITEMS.ITEM_SEQ` | ITEM | P3120_ITEM_SEQ | 3120 | – | MAPPED |  |
| 283 | `VSSL_BL_ITEMS.BLI_LOV_BUT` | ITEM | the Popup LOV button of P3120_ITEM_SEQ | 3120 | – | MAPPED |  |
| 284 | `VSSL_BL_ITEMS.ITEM_GDS_DESC` | ITEM | P3120_ITEM_GDS_DESC | 3120 | – | MAPPED |  |
| 285 | `VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN` | ITEM | P3120_L_VB_STATS_DCLTN_ISN | 3120 | – | MAPPED |  |
| 286 | `VSSL_BL_ITEMS.L_VB_DCLTN_ISN` | ITEM | P3120_L_VB_DCLTN_ISN | 3120 | – | MAPPED |  |
| 287 | `VSSL_BL_ITEMS.GDS_TYPE_CD` | ITEM | P3120_GDS_TYPE_CD | 3120 | – | MAPPED |  |
| 288 | `VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC` | ITEM | P3120_L_SGT_GDS_TYPE_DESC | 3120 | – | MAPPED |  |
| 289 | `VSSL_BL_ITEMS.ITEM_MARK` | ITEM | P3120_ITEM_MARK | 3120 | – | MAPPED |  |
| 290 | `VSSL_BL_ITEMS.CNTNR_SEQ` | ITEM | P3120_CNTNR_SEQ | 3120 | – | MAPPED |  |
| 291 | `VSSL_BL_ITEMS.L_VC_CNTNR_MRK` | ITEM | P3120_L_VC_CNTNR_MRK | 3120 | – | MAPPED |  |
| 292 | `VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE` | ITEM | P3120_L_CNTT_CNTNR_TYPE | 3120 | – | MAPPED |  |
| 293 | `VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD` | ITEM | P3120_L_VC_CNTNR_TYPE_CD | 3120 | – | MAPPED |  |
| 294 | `VSSL_BL_ITEMS.ACTL_QTY` | ITEM | P3120_ACTL_QTY | 3120 | – | MAPPED |  |
| 295 | `VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC` | ITEM | P3120_L_PT_PKG_TYPE_DESC | 3120 | – | MAPPED |  |
| 296 | `VSSL_BL_ITEMS.ACTL_WGT` | ITEM | P3120_ACTL_WGT | 3120 | – | MAPPED |  |
| 297 | `VSSL_BL_ITEMS.TOT_ENTRD_QTY` | ITEM | P3120_TOT_ENTRD_QTY | 3120 | – | MAPPED |  |
| 298 | `VSSL_BL_ITEMS.REST_QTY` | ITEM | P3120_REST_QTY | 3120 | – | MAPPED |  |
| 299 | `VSSL_BL_ITEMS.TOT_ENTRD_WT` | ITEM | P3120_TOT_ENTRD_WT | 3120 | – | MAPPED |  |
| 300 | `VSSL_BL_ITEMS.REST_WT` | ITEM | P3120_REST_WT | 3120 | – | MAPPED |  |
| 301 | `VSSL_BL_ITEMS.PKG_TYPE_CD` | ITEM | P3120_PKG_TYPE_CD | 3120 | – | MAPPED |  |
| 302 | `VSSL_BL_ITEMS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 303 | `VSSL_BL_ITEMS.POST-QUERY` | TRIGGER | POST-QUERY | 3120 | SPSS3120.POST_QUERY | MAPPED | declaration + CGFK$QRY_* names |
| 304 | `VSSL_BL_ITEMS.PRE-QUERY` | TRIGGER | – | – | – | DROPPED | QBE sub-queries (no Enter-Query mode) |
| 306 | `VSSL_BL_ITEMS.POST-RECORD` | TRIGGER | – | – | – | DROPPED | QUERY_STATUS: the item is never saved (fetch only) |
| 307 | `VSSL_BL_ITEMS.WHEN-CREATE-RECORD` | TRIGGER | WHEN-CREATE-RECORD | 3120 | SPSS3120.WHEN_CREATE_RECORD | MAPPED | port + name; PORT_CD readonly |
| 308 | `VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | WHEN-NEW-RECORD-INSTANCE | 3120 | SPSS3120.WHEN_NEW_RECORD_INSTANCE | MAPPED | DSP_QTYS + 18-218 / 995 / 996 / 997 -> grid locked |
| 312 | `VSSL_BL_ITEMS.PORT_CD.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Designer FK check (W) of a non-entrable item |
| 315 | `VSSL_BL_ITEMS.MFST_TYPE.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Designer FK check (W message) |
| 316 | `VSSL_BL_ITEMS.MFST_NBR.KEY-LISTVAL` | TRIGGER | Popup LOV P3120_MFST_NBR | 3120 | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED | CALL_MFSTS_LOV; Designer guard dropped |
| 317 | `VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM` | TRIGGER | MFST_NBR VALIDATION + DA MFST_NBR WHEN-VALIDATE-ITEM | 3120 | SPSS3120.MFST_NBR_VALIDATION / MFST_NBR_WHEN_VALIDATE_ITEM | MAPPED | 18-570 at EXECUTE_QUERY; no DA: the Popup LOV P3120_MFST_NBR has no manual entry (chosen row = date / vessel outputs) |
| 318 | `VSSL_BL_ITEMS.MF_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | Popup LOV P3120_MFST_NBR | 3120 | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED | go_item + List_values = the Popup LOV button |
| 319 | `VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check of a readonly item |
| 321 | `VSSL_BL_ITEMS.BL_SEQ.KEY-LISTVAL` | TRIGGER | Popup LOV P3120_BL_SEQ | 3120 | LOV_APX.LOV_MANIFEST_BLS | MAPPED | CALL_MFST_BLS_LOV; Designer guard dropped |
| 322 | `VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | BL_SEQ VALIDATION + DA BL_SEQ WHEN-VALIDATE-ITEM | 3120 | SPSS3120.BL_SEQ_VALIDATION / BL_SEQ_WHEN_VALIDATE_ITEM | MAPPED | DISP_BL_DATA 18-440; first item -> Submit EXECUTE_QUERY |
| 323 | `VSSL_BL_ITEMS.BL_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | Popup LOV P3120_BL_SEQ | 3120 | LOV_APX.LOV_MANIFEST_BLS | MAPPED | go_item + List_values = the Popup LOV button |
| 326 | `VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check of a display item |
| 329 | `VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL` | TRIGGER | Popup LOV P3120_ITEM_SEQ | 3120 | LOV_APX.LOV_MANIFEST_BL_ITEMS | MAPPED | CALL_BL_ITEMS_LOV; Designer guard dropped |
| 330 | `VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | ITEM_SEQ VALIDATION + DA ITEM_SEQ WHEN-VALIDATE-ITEM | 3120 | SPSS3120.ITEM_SEQ_VALIDATION / ITEM_SEQ_WHEN_VALIDATE_ITEM | MAPPED | 18-218 / 995 / 996 / 997 + DISP_ITEM_DATA 18-440; Submit EXECUTE_QUERY |
| 331 | `VSSL_BL_ITEMS.BLI_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | Popup LOV P3120_ITEM_SEQ | 3120 | LOV_APX.LOV_MANIFEST_BL_ITEMS | MAPPED | go_item + List_values = the Popup LOV button |
| 345 | `BL_ITEM_ENTRIES` | BLOCK | BL_ITEM_ENTRIES (editable IG, i:u:d, PL/SQL row save) | 3120 | SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW | MAPPED | detail of the open item (CGFK$BIN_VBI_FK) |
| 346 | `BL_ITEM_ENTRIES.ENTRY_DT` | ITEM | grid column ENTRY_DT | 3120 | – | MAPPED |  |
| 347 | `BL_ITEM_ENTRIES.ENTRY_LOC_CD` | ITEM | grid column ENTRY_LOC_CD | 3120 | – | MAPPED |  |
| 348 | `BL_ITEM_ENTRIES.ENTRY_TYPE_CD` | ITEM | grid column ENTRY_TYPE_CD | 3120 | – | MAPPED |  |
| 349 | `BL_ITEM_ENTRIES.ENTRY_SEQ` | ITEM | BL_ITEM_ENTRIES_SAVE_ROW (key from the open item) | 3120 | – | MAPPED |  |
| 350 | `BL_ITEM_ENTRIES.ENTRD_QTY` | ITEM | grid column ENTRD_QTY | 3120 | – | MAPPED |  |
| 351 | `BL_ITEM_ENTRIES.ENTRD_WT` | ITEM | grid column ENTRD_WT | 3120 | – | MAPPED |  |
| 352 | `BL_ITEM_ENTRIES.ENTRY_RMRKS` | ITEM | grid column ENTRY_RMRKS | 3120 | – | MAPPED |  |
| 353 | `BL_ITEM_ENTRIES.BL_SEQ` | ITEM | BL_ITEM_ENTRIES_SAVE_ROW (key from the open item) | 3120 | – | MAPPED |  |
| 354 | `BL_ITEM_ENTRIES.PORT_CD` | ITEM | BL_ITEM_ENTRIES_SAVE_ROW (key from the open item) | 3120 | – | MAPPED |  |
| 355 | `BL_ITEM_ENTRIES.MFST_NBR` | ITEM | BL_ITEM_ENTRIES_SAVE_ROW (key from the open item) | 3120 | – | MAPPED |  |
| 356 | `BL_ITEM_ENTRIES.MFST_DT` | ITEM | BL_ITEM_ENTRIES_SAVE_ROW (key from the open item) | 3120 | – | MAPPED |  |
| 357 | `BL_ITEM_ENTRIES.MFST_TYPE` | ITEM | BL_ITEM_ENTRIES_SAVE_ROW (key from the open item) | 3120 | – | MAPPED |  |
| 358 | `BL_ITEM_ENTRIES.MFST_TYPE2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 359 | `BL_ITEM_ENTRIES.ITEM_SEQ` | ITEM | BL_ITEM_ENTRIES_SAVE_ROW (key from the open item) | 3120 | – | MAPPED |  |
| 360 | `BL_ITEM_ENTRIES.ON-ERROR` | TRIGGER | BIN_VBI_FK, BIN_PK | – | – | MAPPED | Text Messages (FORMS_APX.apex_error_handler); FRM-40508/9/10 rights = f345 privileges |
| 362 | `BL_ITEM_ENTRIES.POST-DELETE` | TRIGGER | – | – | – | DROPPED | DSP_QTYS: totals shown again after the branch |
| 363 | `BL_ITEM_ENTRIES.POST-INSERT` | TRIGGER | BL_ITEM_ENTRIES POST-INSERT | 3120 | SPSS3120.BL_ITEM_ENTRIES_POST_INSERT | MAPPED | SADR_INI DECINI + X-ray notice (D5) |
| 364 | `BL_ITEM_ENTRIES.POST-UPDATE` | TRIGGER | – | – | – | DROPPED | DSP_QTYS: totals shown again after the branch |
| 365 | `BL_ITEM_ENTRIES.PRE-DELETE` | TRIGGER | BL_ITEM_ENTRIES - Save Interactive Grid Data | 3120 | SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW | MAPPED | activity 18-24-3 |
| 366 | `BL_ITEM_ENTRIES.PRE-INSERT` | TRIGGER | BL_ITEM_ENTRIES - Save Interactive Grid Data | 3120 | SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW | MAPPED | ENTRY_DT, ENTRY_SEQ, activity 18-24-1 |
| 367 | `BL_ITEM_ENTRIES.PRE-UPDATE` | TRIGGER | BL_ITEM_ENTRIES - Save Interactive Grid Data | 3120 | SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW | MAPPED | activity 18-24-2 |
| 368 | `BL_ITEM_ENTRIES.WHEN-CREATE-RECORD` | TRIGGER | ENTRY_LOC_CD / ENTRY_TYPE_CD defaults + Read Only conditions | 3120 | – | MAPPED | class 19 / no container |
| 369 | `BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | WHEN-NEW-RECORD-INSTANCE + validation BL_ITEM_ENTRIES LOCKED | 3120 | SPSS3120.WHEN_NEW_RECORD_INSTANCE | MAPPED | 24HOURSEXP, status 17 / EDI 2 -> grid locked + alert |
| 370 | `BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD` | TRIGGER | BL_ITEM_ENTRIES WHEN-VALIDATE-RECORD | 3120 | SPSS3120.BL_ENTRIES_VALIDATE_RECORD | MAPPED | grid row |
| 371 | `BL_ITEM_ENTRIES.ENTRY_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | ENTRY_DT is set by the save |
| 372 | `BL_ITEM_ENTRIES.ENTRY_TYPE_CD.WHEN-VALIDATE-ITEM` | TRIGGER | BL_ITEM_ENTRIES ENTRY_TYPE_CD WHEN-VALIDATE-ITEM | 3120 | SPSS3120.ENTRY_TYPE_CD_VALIDATE_ITEM | MAPPED | native Execute Server-side Code on the column |
| 375 | `BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-NEW-ITEM-INSTANCE` | TRIGGER | BL_ITEM_ENTRIES ENTRD_QTY VALIDATION | 3120 | SPSS3120.ENTRD_QTY_VALIDATION | MAPPED | :GLOBAL.LAST_QTY = stored value of the row |
| 376 | `BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-VALIDATE-ITEM` | TRIGGER | BL_ITEM_ENTRIES ENTRD_QTY VALIDATION + column DA | 3120 | SPSS3120.ENTRD_QTY_VALIDATION / ENTRD_QTY_WHEN_VALIDATE_ITEM | MAPPED | 18-211 / 212 |
| 378 | `BL_ITEM_ENTRIES.ENTRD_WT.WHEN-NEW-ITEM-INSTANCE` | TRIGGER | BL_ITEM_ENTRIES ENTRD_WT VALIDATION | 3120 | SPSS3120.ENTRD_WT_VALIDATION | MAPPED | :GLOBAL.LAST_WT = stored value of the row |
| 379 | `BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM` | TRIGGER | BL_ITEM_ENTRIES ENTRD_WT VALIDATION + column DA | 3120 | SPSS3120.ENTRD_WT_VALIDATION / ENTRD_WT_WHEN_VALIDATE_ITEM | MAPPED | 18-213 / 214 |
| 387 | `CGFK$BIN_VBI_FK` | RELATION | BL_ITEM_ENTRIES query (vssl_bl_items ROWID = P0_PAGE_PK) | 3120 | – | MAPPED | master-detail: grid rows of the open item, keys from the item in SAVE_ROW |
| 391 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | WHEN-NEW-FORM-INSTANCE + WHEN-CREATE-RECORD | 3120 | SPSS3120.WHEN_NEW_FORM_INSTANCE / WHEN_CREATE_RECORD | MAPPED | MFST_TYPE list 2 / 6 (LOV_EXPORT_MFST_TYPES), port, ENTRY_LOC_CD list by P_CLASS_CD (D3) |
| 394 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 396 | `FORM.KEY-CLRBLK` | TRIGGER | P0 CLEAR | 0 | – | MAPPED | f345 page 0 CLEAR (clear cache of 3120) |
| 397 | `FORM.KEY-DELREC` | TRIGGER | KEY-DELREC | 3120 | SPSS3120.KEY_DELREC | MAPPED | page 0 DELETE refused on the item; entries deleted in the grid |
| 398 | `FORM.KEY-F5` | TRIGGER | BL_ITEM_ENTRIES - Save Interactive Grid Data | 3120 | SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW | MAPPED | page 0 SAVE (NIB.KEY_F5 COMMIT) |
| 409 | `FORM.KEY-EXEQRY` | TRIGGER | EXECUTE-QUERY | 3120 | SPSS3120.PRE_QUERY | MAPPED | NIB.KEY_EXEQRY |
| 410 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | – | MAPPED | side menu |
| 414 | `FORM.ON-CLEAR-DETAILS` | TRIGGER | BL_ITEM_ENTRIES query | 3120 | – | MAPPED | page reload |
| 415 | `FORM.ON-POPULATE-DETAILS` | TRIGGER | BL_ITEM_ENTRIES query | 3120 | – | MAPPED | grid query of the open item |
| 420 | `FORM.KEY-CLRFRM` | TRIGGER | P0 CLEAR | 0 | – | MAPPED | f345 page 0 CLEAR |
| 421 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 422 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 423 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 424 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 425 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCTION CONFIRMED | 3120 | SPSS3120.CALL_FUNCTION | MAPPED | TMPLT dispatch |
| 426 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 427 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 428 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 429 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 430 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 431 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 432 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 433 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 434 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 435 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 436 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_EXPORT_MFST_TYPES, LOV_BL_ITEM_ENTRY_LOC, LOV_ENTRY_TYPES | – | LOV_APX.REFERENCE_CODES | MAPPED | CG_REF_CODES MFST_TYPES / BL_ITEM_ENTRY_LOC / ENTRY_TYPES |
| 437 | `CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_` | PROGRAM_UNIT | POST-QUERY | 3120 | SPSS3120.POST_QUERY | MAPPED |  |
| 438 | `CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 439 | `CG$SPSS3120_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer DEFAULT_WHERE holder (no QBE) |
| 440 | `CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_` | PROGRAM_UNIT | POST-QUERY | 3120 | SPSS3120.POST_QUERY | MAPPED |  |
| 441 | `CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 442 | `CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT` | PROGRAM_UNIT | POST-QUERY | 3120 | SPSS3120.POST_QUERY | MAPPED |  |
| 443 | `CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 444 | `CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_` | PROGRAM_UNIT | POST-QUERY | 3120 | SPSS3120.POST_QUERY | MAPPED |  |
| 445 | `CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 446 | `CGFK$CHK_BL_ITEM_ENTRIES_BIN_V` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 447 | `CGUV$CHK_BIN_PK` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 448 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | BIN_PK | – | – | MAPPED | ORA-00001 text (apex_error_handler) |
| 449 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 450 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 451 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 452 | `SADR_INI` | PROGRAM_UNIT | BL_ITEM_ENTRIES POST-INSERT | 3120 | SPSS3120.BL_ITEM_ENTRIES_POST_INSERT (sadr_ini) | MAPPED | DECINI; FORMS_DDL COMMIT dropped (D5) |
| 453 | `EXEC_FUNS` | PROGRAM_UNIT | EXECUTE-FUNCTION | 3120 | SPSS3120.EXEC_FUNS / CALL_FUNCTION | MAPPED | FUNCS (page 0 drawer) + DA "<code> EXECUTE-FUNCTION" / "FUNCTION CONFIRMED" |
| 454 | `ENTR_ALL_BL_ITEMS` | PROGRAM_UNIT | EXECUTE-FUNCTION | 3120 | SPSS3120.EXEC_FUNS | MAPPED | D4, D6 |
| 455 | `DSP_QTYS` | PROGRAM_UNIT | WHEN-NEW-RECORD-INSTANCE | 3120 | SPSS3120.WHEN_NEW_RECORD_INSTANCE | MAPPED | totals |
| 456 | `DISP_ITEM_DATA` | PROGRAM_UNIT | POST-QUERY / ITEM_SEQ VALIDATION | 3120 | SPSS3120.POST_QUERY / ITEM_SEQ_VALIDATION | MAPPED | the item is fetched by the Form region |
| 457 | `DISP_BL_DATA` | PROGRAM_UNIT | POST-QUERY / BL_SEQ WHEN-VALIDATE-ITEM | 3120 | SPSS3120.POST_QUERY / BL_SEQ_WHEN_VALIDATE_ITEM | MAPPED | BL + declaration + first item |
| 458 | `CHK_DCLTN_ATTCH` | PROGRAM_UNIT | – | – | – | DROPPED | called only from commented code |
| 459 | `CALL_MFSTS_LOV` | PROGRAM_UNIT | LOV_MANIFEST_NUMBERS (Popup LOV P3120_MFST_NBR + Additional Outputs, cascading MFST_TYPE) | 3120 | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED | LOV form -> Popup LOV; :GLOBAL values = Additional Outputs of the chosen row (no second lookup) |
| 460 | `CALL_MFST_BLS_LOV` | PROGRAM_UNIT | LOV_MANIFEST_BLS (Popup LOV P3120_BL_SEQ) | 3120 | LOV_APX.LOV_MANIFEST_BLS | MAPPED | LOV form -> Popup LOV; :GLOBAL values = Additional Outputs of the chosen row (no second lookup) |
| 461 | `CALL_ENTRD_ITEMS_LOV` | PROGRAM_UNIT | LOV_BL_ENTRD_ITEMS (9014) | 9014 | SPSS3120.CALL_FUNCTION | MAPPED | DSP_ITEM_ENTRS / DSP_DT_ENTRS / DSP_BL_ENTRS |
| 462 | `CALL_BL_ITEMS_LOV` | PROGRAM_UNIT | LOV_MANIFEST_BL_ITEMS (Popup LOV P3120_ITEM_SEQ) | 3120 | LOV_APX.LOV_MANIFEST_BL_ITEMS | MAPPED | LOV form -> Popup LOV; :GLOBAL values = Additional Outputs of the chosen row (no second lookup) |
| 463 | `ADJ_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | NULL (every function enabled) |
| 464 | `DSP_ITEM_ENTRS` | FUNCTION | DSP_ITEM_ENTRS EXECUTE-FUNCTION | 3120 | SPSS3120.CHECK_FUNCTION / CALL_FUNCTION | MAPPED | side-menu function (PU EXEC_FUNS) |
| 465 | `DSP_DT_ENTRS` | FUNCTION | DSP_DT_ENTRS EXECUTE-FUNCTION | 3120 | SPSS3120.CHECK_FUNCTION / CALL_FUNCTION | MAPPED | side-menu function (PU EXEC_FUNS) |
| 466 | `DSP_BL_ENTRS` | FUNCTION | DSP_BL_ENTRS EXECUTE-FUNCTION | 3120 | SPSS3120.CHECK_FUNCTION / CALL_FUNCTION | MAPPED | side-menu function (PU EXEC_FUNS) |
| 467 | `ENTR_ALL_BL_ITEMS` | FUNCTION | ENTR_ALL_BL_ITEMS EXECUTE-FUNCTION | 3120 | SPSS3120.CHECK_FUNCTION / CALL_FUNCTION | MAPPED | side-menu function (PU EXEC_FUNS) |
| 468 | `CGDV$BL_ITEM_ENTRIES_MFST_TYPE` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 469 | `CGFK$VSSL_BL_ITEMS_PORT_CD` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 470 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 471 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 472 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 473 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 474 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 475 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 476 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 477 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 478 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 479 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 480 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 481 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 482 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 483 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 484 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 485 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 486 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 487 | `P_CLASS_CD` | PARAMETER | P_CLASS_CD | – | – | MAPPED | f345 session state |
| 488 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 489 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 490 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 491 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 492 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 493 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | f345 session state |
| 494 | `P_MODULE_ID` | PARAMETER | P3120_MODULE_ID | 3120 | – | MAPPED | f345 session state |
| 495 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 496 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 497 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 498 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 499 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 500 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 500 objects - DROPPED 383, MAPPED 117 (frame items / triggers / guards are listed only in registry/SPSS3120_registry.sql).
