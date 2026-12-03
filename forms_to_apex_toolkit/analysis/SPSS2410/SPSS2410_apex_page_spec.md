# SPSS2410 – APEX Page Specification (step 03)

- **Form:** SPSS2410 (الزيادة والنقص في أصناف البوالص الواردة) → application **203530**, pages **2410** (`SPSS2410`) and **241001** (`SPSS2410_SEARCH`), page group `SPSS`
- **Package:** `SPSS2410` 001 · `LOV_APX` 012 (unchanged) · **Generator:** `scripts/gen_apex_spss2410.py` · **Export:** `apex/SPSS2410/f345_spss2410.sql`
- **Author / date:** Claude Code, 2026-12-01 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2410 | SPSS2410 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS2410.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |
| 241001 | SPSS2410_SEARCH / SPSS2410-SEARCH | modal 1800×800 (page 0 SEARCH) | LOV form LOV_VSSL_BL_ITEMS (ITEM_SEQ.KEY-LISTVAL) |

Caller: SPSS2400 function `OPEN_ITEMS_FRM` (`SPSS2400.CALL_FUNCTION` → `page_url` of the page named SPSS2410: `P2410_MODULE_ID`, `P2410_P_MFST_PORT_CD`, `P2410_P_MFST_TYPE`, `P2410_P_MFST_NBR`, `P2410_P_MFST_DT` (Hijri text), `P2410_P_BL_SEQ`) – no change needed in SPSS2400.

## 2. Page 2410 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`VSSL_BL_ITEMS_HERO`) | Static, Hero | OLB TITLE → `FORMS_APX.HEADER_TITLE` (default «الزيادة والنقص في أصناف البوالص الواردة») |
| 10 | أصناف البوليصة (`VSSL_BL_ITEMS`) | native Form region on VSSL_BL_ITEMS, key ROWID, **not editable** (fetch only; the save is `SAVE_ROW` of the three variance columns), template Interactive Report | block VSSL_BL_ITEMS |

## 3. Items

BL (display, the caller BL): `PORT_CD`, `L_SDP_PORT_NAME`, `MFST_TYPE` (display LOV `LOV_MFST_TYPES`), `MFST_NBR`, `MFST_DT` (Hijri), `L_SHP_VSSL_ARBC_NAME`, `BL_SEQ`, `L_VB_BL_NBR`.
Item: `ITEM_SEQ` (Popup LOV `SPSS2410_MANIFEST_BL_ITEMS` = LOV form LOV_VSSL_BL_ITEMS, manual entry, entrable while no item is open → DA → EXECUTE_QUERY; the LOV form returns only :GLOBAL.ITEM_SEQ, so no Additional Output; its button replaces `BLI_LOV_BUT`), `ITEM_GDS_DESC`, `GDS_TYPE_CD` + `L_SGT_GDS_TYPE_DESC`, `ITEM_MARK`, `CNTNR_SEQ` + `L_VC_CNTNR_MRK`, `L_CNTT_CNTNR_TYPE`, `ACTL_QTY`, `L_PT_PKG_TYPE_DESC`, `ACTL_WGT`.
Variance (entrable once an item is open): `VARIANCE_STA_CD` (Select List `LOV_BL_ITEM_VARIANCE_STATUS`), `VARIANCE_QTY`, `VARIANCE_WT` (decimal Number Fields; locked for types 1 / 3).

Database items not editable = readonly Text Field (CLAUDE.md 4c.3b). Hidden: `ROW_ID`, `PKG_TYPE_CD`, `BL_PNLTY_STA`, `L_VM_SHIP_CD`, `L_VB_BL_STG_CD`, `L_SGT_MARK_REQ`, `L_VC_CNTNR_TYPE_CD`, `ITEM_EXISTS` (N), `MODULE_ID`, `HERO_TITLE`, `HIJRI_DATE_FORMAT`, caller parameters `P_MFST_PORT_CD`, `P_MFST_TYPE`, `P_MFST_NBR`, `P_MFST_DT`, `P_BL_SEQ`.

Search page 241001: hidden `P241001_P_PORT_CD / _P_MFST_TYPE / _P_MFST_NBR / _P_MFST_DT / _P_BL_SEQ` (process PARAMETERS: the BL of page 2410), search text `P241001_SEARCH`; grid columns ITEM_SEQ (link → page 2410, P0_PAGE_PK = URL-safe ROWID, clear cache 2410), ITEM_GDS_DESC, ITEM_MARK, BL_SEQ, L_VB_BL_NBR, CNTNR_SEQ, L_VC_CNTNR_MRK (the LOV form columns). Every item of the BL on opening, no sorting (CLAUDE.md 4c.3b / 3c).

## 4. Page 0 toolbar

`CREATE` refused (D1); `SAVE` updates VARIANCE_STA_CD / QTY / WT of the open item; `DELETE` = delete check + clear the variance (D2); `SEARCH` → 241001; `CLEAR` = KEY-CLRBLK (clears the page cache, D4); `FUNCS` → the f345 drawer (no function of its own: EXEC_FUNS / ADJ_FUNS are NULL).

## 5. Functions

None (PU `EXEC_FUNS` / `ADJ_FUNS` are `NULL`). The drawer shows what SC_SYSTEM_OBJECTS lists for `P2410_MODULE_ID`.

## 6. Shared components (new)

LOVs `LOV_BL_ITEM_VARIANCE_STATUS` (`LOV_APX.REFERENCE_CODES(P_DOMAIN => 'BL_ITEM_VARIANCE_STATUS')`), `SPSS2410_MANIFEST_BL_ITEMS` (2026-12-02, Popup LOV of ITEM_SEQ: `LOV_APX.LOV_MANIFEST_BL_ITEMS` of SPSS3120 on the page-2410 items with `P_STORED_ONLY => 'N'` (LOV_APX 019): every item of the BL, as the re-query WHERE of the LOV form and page 241001). Reused: `LOV_MFST_TYPES` (SPSS2110), page group SPSS. No application item, no Text Message.

## 7. Validations

| Name | Code | When |
|---|---|---|
| ITEM_SEQ VALIDATION | `ITEM_SEQ_VALIDATION` (18-219, D3) | EXECUTE_QUERY |
| VARIANCE_STA_CD VALIDATION | `VARIANCE_STA_CD_VALIDATION` (18-221) | SAVE |
| WHEN-VALIDATE-RECORD | `WHEN_VALIDATE_RECORD` (18-222 / 223 / 224 / 226) | SAVE |

## 8. Processes (page 2410)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 20 / 40 / 70 | P0_PAGE_PK CHECK / PARAMETERS / P0_PAGE_PK | f345 (key = ROWID of VSSL_BL_ITEMS) | – |
| 80 | Initialize form VSSL_BL_ITEMS | NATIVE_FORM_INIT | – |
| 82 | POST-QUERY | `POST_QUERY` (names) | item open |
| 84 | CALLER PARAMETERS | `:P2410_PORT_CD := :P2410_P_MFST_PORT_CD` … (5 assignments) | no item open |
| 86 | WHEN-NEW-RECORD-INSTANCE | `WHEN_NEW_RECORD_INSTANCE` (port / vessel / BL number, penalty status) | no item open |
| 100 | HEADER TITLE | hero | – |
| After Submit 5 | EXECUTE-QUERY | `:P0_PAGE_PK := PRE_QUERY(...)` | request EXECUTE_QUERY |
| 10 | PRE-INSERT | `PRE_INSERT` (refused) | CREATE |
| 20 | VSSL_BL_ITEMS UPDATE | `SAVE_ROW`, «تم الحفظ بنجاح» | SAVE |
| 30 / 40 | KEY-DELREC / ON-DELETE | `KEY_DELREC` / `ON_DELETE`, «تم الحفظ بنجاح» | DELETE |

Computation: `P2410_HIJRI_DATE_FORMAT := FORMS_APX.HIJRI_DATE_FORMAT`. Page 241001: `CLEAR SEARCH` (10), `PARAMETERS` (20).

## 10. Dynamic actions (page 2410)

| Name | Event | Actions |
|---|---|---|
| ITEM_SEQ WHEN-VALIDATE-ITEM | change (not null) | FOS → ITEM_EXISTS; Submit EXECUTE_QUERY when Y |
| VARIANCE_STA_CD WHEN-VALIDATE-ITEM | change (not null) | FOS → VARIANCE_QTY, VARIANCE_WT (18-221; copy for 1 / 3) |
| VARIANCE_STA_CD LOCK | change + page load | lock QTY / WT for 1 / 3, unlock otherwise (one-line JS of `lock_items.py`, JavaScript client conditions) |
| VARIANCE_QTY / VARIANCE_WT WHEN-VALIDATE-ITEM | change (not null) | FOS `FORMS_APX.CHECK_ERROR(...)` |

## 11. Text Messages

None. VSSL_BL_ITEMS.ON-ERROR maps FK violations (VBI_VC_FK, VBI_VB_FK, VBI_SGT_FK, VBI_PT_FK) of columns this page never writes and delete violations of a delete it never issues.

## 12. Branch

After processing → page 2410 with `#SUCCESS_MSG#` (P0_PAGE_PK kept).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | the block allows an insert; a new record carries only the query keys (every other column is display only) | CREATE refused («لا يمكن إضافة صنف جديد للبوليصة من هذه الشاشة») |
| D2 | ON-DELETE sets VARIANCE_STA_CD / QTY / WT to NULL instead of the DELETE – Forms posts nothing, the database is unchanged | DELETE (after the CGRI$ check) clears the three variance columns; the BL item stays |
| D3 | ITEM_SEQ check `COUNT(*) < 0` never fails; an unknown item gives FRM-40301 | 18-219 when the item is not in the BL |
| D4 | KEY-CLRBLK / KEY-CLRFRM keep the module parameters (a new record shows the caller BL again) | page 0 CLEAR clears the page cache with the caller parameters: the page shows no BL (reopen from SPSS2400); the search dialog and a saved / queried item keep the BL |
| D5 | after a variance-type change Forms locks QTY / WT only for that record visit; a queried type 1 / 3 record leaves them entrable (WHEN-VALIDATE-RECORD refuses another value) | locked on page load too for types 1 / 3 |

JavaScript (CLAUDE.md 4c.2): one-line actions only – search dialog and lock / unlock.

## 14. Traceability (Forms object → APEX)

Generated by `work/SPSS2410/step03/build_trace.py` (also writes `registry/SPSS2410_registry.sql`).

| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | VSSL_BL_ITEMS_HERO | 2410 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS NULL) |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 245 | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | TRIGGER | VSSL_BL_ITEMS UPDATE | 2410 | SPSS2410.SAVE_ROW | MAPPED | page 0 SAVE (COMMIT) |
| 261 | `VSSL_BL_ITEMS` | BLOCK | VSSL_BL_ITEMS (Form on VSSL_BL_ITEMS, key ROWID, fetch only) | 2410 | – | MAPPED | single record; saved by SPSS2410.SAVE_ROW (VARIANCE_STA_CD / QTY / WT) |
| 262 | `VSSL_BL_ITEMS.L_VM_SHIP_CD` | ITEM | P2410_L_VM_SHIP_CD | 2410 | – | MAPPED |  |
| 263 | `VSSL_BL_ITEMS.L_VB_BL_STG_CD` | ITEM | P2410_L_VB_BL_STG_CD | 2410 | – | MAPPED |  |
| 264 | `VSSL_BL_ITEMS.L_SGT_MARK_REQ` | ITEM | P2410_L_SGT_MARK_REQ | 2410 | – | MAPPED |  |
| 265 | `VSSL_BL_ITEMS.PORT_CD` | ITEM | P2410_PORT_CD | 2410 | – | MAPPED |  |
| 266 | `VSSL_BL_ITEMS.L_SDP_PORT_NAME` | ITEM | P2410_L_SDP_PORT_NAME | 2410 | – | MAPPED |  |
| 267 | `VSSL_BL_ITEMS.MFST_TYPE` | ITEM | P2410_MFST_TYPE | 2410 | – | MAPPED |  |
| 268 | `VSSL_BL_ITEMS.MFST_NBR` | ITEM | P2410_MFST_NBR | 2410 | – | MAPPED |  |
| 269 | `VSSL_BL_ITEMS.MFST_DT` | ITEM | P2410_MFST_DT | 2410 | – | MAPPED |  |
| 270 | `VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME` | ITEM | P2410_L_SHP_VSSL_ARBC_NAME | 2410 | – | MAPPED |  |
| 271 | `VSSL_BL_ITEMS.BL_SEQ` | ITEM | P2410_BL_SEQ | 2410 | – | MAPPED |  |
| 272 | `VSSL_BL_ITEMS.L_VB_BL_NBR` | ITEM | P2410_L_VB_BL_NBR | 2410 | – | MAPPED |  |
| 273 | `VSSL_BL_ITEMS.ITEM_SEQ` | ITEM | P2410_ITEM_SEQ | 2410 | – | MAPPED |  |
| 274 | `VSSL_BL_ITEMS.BLI_LOV_BUT` | ITEM | button of the Popup LOV P2410_ITEM_SEQ | 2410 | – | MAPPED |  |
| 275 | `VSSL_BL_ITEMS.ITEM_GDS_DESC` | ITEM | P2410_ITEM_GDS_DESC | 2410 | – | MAPPED |  |
| 276 | `VSSL_BL_ITEMS.BL_PNLTY_STA` | ITEM | P2410_BL_PNLTY_STA | 2410 | – | MAPPED |  |
| 277 | `VSSL_BL_ITEMS.GDS_TYPE_CD` | ITEM | P2410_GDS_TYPE_CD | 2410 | – | MAPPED |  |
| 278 | `VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC` | ITEM | P2410_L_SGT_GDS_TYPE_DESC | 2410 | – | MAPPED |  |
| 279 | `VSSL_BL_ITEMS.ITEM_MARK` | ITEM | P2410_ITEM_MARK | 2410 | – | MAPPED |  |
| 280 | `VSSL_BL_ITEMS.CNTNR_SEQ` | ITEM | P2410_CNTNR_SEQ | 2410 | – | MAPPED |  |
| 281 | `VSSL_BL_ITEMS.L_VC_CNTNR_MRK` | ITEM | P2410_L_VC_CNTNR_MRK | 2410 | – | MAPPED |  |
| 282 | `VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE` | ITEM | P2410_L_CNTT_CNTNR_TYPE | 2410 | – | MAPPED |  |
| 283 | `VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD` | ITEM | P2410_L_VC_CNTNR_TYPE_CD | 2410 | – | MAPPED |  |
| 284 | `VSSL_BL_ITEMS.ACTL_QTY` | ITEM | P2410_ACTL_QTY | 2410 | – | MAPPED |  |
| 285 | `VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC` | ITEM | P2410_L_PT_PKG_TYPE_DESC | 2410 | – | MAPPED |  |
| 286 | `VSSL_BL_ITEMS.ACTL_WGT` | ITEM | P2410_ACTL_WGT | 2410 | – | MAPPED |  |
| 287 | `VSSL_BL_ITEMS.VARIANCE_STA_CD` | ITEM | P2410_VARIANCE_STA_CD | 2410 | – | MAPPED |  |
| 288 | `VSSL_BL_ITEMS.VARIANCE_QTY` | ITEM | P2410_VARIANCE_QTY | 2410 | – | MAPPED |  |
| 289 | `VSSL_BL_ITEMS.VARIANCE_WT` | ITEM | P2410_VARIANCE_WT | 2410 | – | MAPPED |  |
| 290 | `VSSL_BL_ITEMS.PKG_TYPE_CD` | ITEM | P2410_PKG_TYPE_CD | 2410 | – | MAPPED |  |
| 291 | `VSSL_BL_ITEMS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FK / delete texts of columns this page never posts; FRM-40508/9/10 rights = f345 privileges |
| 292 | `VSSL_BL_ITEMS.POST-QUERY` | TRIGGER | POST-QUERY | 2410 | SPSS2410.POST_QUERY | MAPPED | CGFK$QRY_* names |
| 293 | `VSSL_BL_ITEMS.PRE-QUERY` | TRIGGER | EXECUTE-QUERY + CALLER PARAMETERS | 2410 | SPSS2410.PRE_QUERY | MAPPED | caller BL + :GLOBAL.ITEM_SEQ -> ROWID; QBE sub-queries not needed |
| 294 | `VSSL_BL_ITEMS.KEY-DELREC` | TRIGGER | KEY-DELREC | 2410 | SPSS2410.KEY_DELREC | MAPPED | CGRI$CHK_VSSL_BL_ITEMS |
| 296 | `VSSL_BL_ITEMS.ON-DELETE` | TRIGGER | ON-DELETE | 2410 | SPSS2410.ON_DELETE | MAPPED | variance cleared (D2) |
| 297 | `VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | CALLER PARAMETERS + WHEN-NEW-RECORD-INSTANCE | 2410 | SPSS2410.WHEN_NEW_RECORD_INSTANCE | MAPPED | keys from the parameters, names, variance items read only |
| 298 | `VSSL_BL_ITEMS.WHEN-VALIDATE-RECORD` | TRIGGER | WHEN-VALIDATE-RECORD | 2410 | SPSS2410.WHEN_VALIDATE_RECORD | MAPPED | 18-222 / 223 / 224 / 226 at SAVE |
| 305 | `VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check of a display-only item |
| 309 | `VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL` | TRIGGER | Popup LOV P2410_ITEM_SEQ | 2410 | LOV_APX.LOV_MANIFEST_BL_ITEMS | MAPPED | LOV form LOV_VSSL_BL_ITEMS (:GLOBAL.ITEM_SEQ only); page 0 SEARCH = 241001 |
| 310 | `VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | ITEM_SEQ VALIDATION + DA ITEM_SEQ WHEN-VALIDATE-ITEM | 2410 | SPSS2410.ITEM_SEQ_VALIDATION / ITEM_SEQ_WHEN_VALIDATE_ITEM | MAPPED | 18-219 (D3); Submit EXECUTE_QUERY |
| 311 | `VSSL_BL_ITEMS.BLI_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | Popup LOV P2410_ITEM_SEQ | 2410 | LOV_APX.LOV_MANIFEST_BL_ITEMS | MAPPED | button of the Popup LOV |
| 325 | `VSSL_BL_ITEMS.VARIANCE_STA_CD.WHEN-NEW-ITEM-INSTANCE` | TRIGGER | ITEM_SEQ WHEN-VALIDATE-ITEM (Submit EXECUTE_QUERY) | 2410 | – | MAPPED | :GLOBAL.ITEM_SEQ -> EXECUTE_QUERY |
| 326 | `VSSL_BL_ITEMS.VARIANCE_STA_CD.WHEN-VALIDATE-ITEM` | TRIGGER | VARIANCE_STA_CD VALIDATION + DA VARIANCE_STA_CD WHEN-VALIDATE-ITEM / LOCK | 2410 | SPSS2410.VARIANCE_STA_CD_VALIDATION / VARIANCE_STA_CD_VALIDATE_ITEM | MAPPED | 18-221; full variance copies ACTL_* |
| 328 | `VSSL_BL_ITEMS.VARIANCE_QTY.WHEN-VALIDATE-ITEM` | TRIGGER | VARIANCE_QTY WHEN-VALIDATE-ITEM | 2410 | SPSS2410.VARIANCE_QTY_VALIDATION | MAPPED | 18-222 / 223 |
| 330 | `VSSL_BL_ITEMS.VARIANCE_WT.WHEN-VALIDATE-ITEM` | TRIGGER | VARIANCE_WT WHEN-VALIDATE-ITEM | 2410 | SPSS2410.VARIANCE_WT_VALIDATION | MAPPED | 18-224 / 226 |
| 338 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 340 | `FORM.KEY-CLRBLK` | TRIGGER | P0 CLEAR | 0 | – | MAPPED | f345 page 0 CLEAR (clear cache of 2410, D4) |
| 341 | `FORM.KEY-DELREC` | TRIGGER | KEY-DELREC | 2410 | SPSS2410.KEY_DELREC | MAPPED | page 0 DELETE (NIB.KEY_DELREC) |
| 342 | `FORM.KEY-F5` | TRIGGER | VSSL_BL_ITEMS UPDATE | 2410 | SPSS2410.SAVE_ROW | MAPPED | page 0 SAVE (NIB.KEY_F5 COMMIT) |
| 353 | `FORM.KEY-EXEQRY` | TRIGGER | EXECUTE-QUERY | 2410 | SPSS2410.PRE_QUERY | MAPPED | NIB.KEY_EXEQRY |
| 357 | `FORM.KEY-CLRFRM` | TRIGGER | P0 CLEAR | 0 | – | MAPPED | f345 page 0 CLEAR |
| 358 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 359 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 360 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 361 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 362 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCS (page 0 drawer) | 0 | – | MAPPED | TMPLT dispatch = f345 drawer |
| 363 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 364 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 365 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 366 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 367 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 368 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 369 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 370 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 371 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 372 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 373 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_MFST_TYPES, LOV_BL_ITEM_VARIANCE_STATUS | – | LOV_APX.REFERENCE_CODES | MAPPED | CG_REF_CODES MFST_TYPES / BL_ITEM_VARIANCE_STATUS |
| 374 | `CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_` | PROGRAM_UNIT | POST-QUERY | 2410 | SPSS2410.POST_QUERY | MAPPED |  |
| 375 | `CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 376 | `CG$SPSS2410_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer DEFAULT_WHERE holder (no QBE) |
| 377 | `CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_` | PROGRAM_UNIT | POST-QUERY | 2410 | SPSS2410.POST_QUERY | MAPPED |  |
| 378 | `CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 379 | `CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT` | PROGRAM_UNIT | POST-QUERY | 2410 | SPSS2410.POST_QUERY | MAPPED |  |
| 380 | `CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 381 | `CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_` | PROGRAM_UNIT | POST-QUERY | 2410 | SPSS2410.POST_QUERY | MAPPED |  |
| 382 | `CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 383 | `CGRI$CHK_VSSL_BL_ITEMS` | PROGRAM_UNIT | KEY-DELREC | 2410 | SPSS2410.KEY_DELREC | MAPPED | 10 dependent tables |
| 384 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 385 | `EXEC_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | NULL (no function) |
| 386 | `ADJ_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | NULL (no function) |
| 387 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 388 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 389 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 390 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 391 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 392 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 393 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 394 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 395 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 396 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 397 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 398 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 399 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 400 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 401 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 402 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 403 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 404 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 405 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 406 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 407 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 408 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 409 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | f345 session state |
| 410 | `P_MODULE_ID` | PARAMETER | P2410_MODULE_ID | 2410 | – | MAPPED | f345 session state |
| 411 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 412 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 413 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 414 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 415 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 416 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 417 | `P_MFST_PORT_CD` | PARAMETER | P2410_P_MFST_PORT_CD | 2410 | – | MAPPED | caller parameter (page_url P2410_P_*) |
| 418 | `P_MFST_TYPE` | PARAMETER | P2410_P_MFST_TYPE | 2410 | – | MAPPED | caller parameter (page_url P2410_P_*) |
| 419 | `P_MFST_NBR` | PARAMETER | P2410_P_MFST_NBR | 2410 | – | MAPPED | caller parameter (page_url P2410_P_*) |
| 420 | `P_MFST_DT` | PARAMETER | P2410_P_MFST_DT | 2410 | – | MAPPED | caller parameter (page_url P2410_P_*) |
| 421 | `P_BL_SEQ` | PARAMETER | P2410_P_BL_SEQ | 2410 | – | MAPPED | caller parameter (page_url P2410_P_*) |

Totals: 421 objects - DROPPED 355, MAPPED 66 (frame items / triggers / guards are listed only in registry/SPSS2410_registry.sql).
