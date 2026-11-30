# SPSS2150 – APEX Page Specification (step 03)

- **Form:** SPSS2150 (طلبات إغلاق الحاويات) → application **203530**, pages **2150** (`SPSS2150`) and **215001** (`SPSS2150_SEARCH`), page group `SPSS`
- **Package:** `SPSS2150` 001 · **Generator:** `scripts/gen_apex_spss2150.py` · **Export:** `apex/SPSS2150/f345_spss2150.sql`
- **Author / date:** Claude Code, 2026-11-30 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2150 | SPSS2150 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS2150.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |
| 215001 | SPSS2150_SEARCH / SPSS2150-SEARCH | modal 1800×800 (page 0 SEARCH) | PU CALL_ISN_LOV (general LOV form on CNTNR_CLOSING) |

## 2. Page 2150 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`CNTNR_CLOSING_HERO`) | Static, Hero | OLB TITLE → hero title `FORMS_APX.HEADER_TITLE` (default «طلبات إغلاق الحاويات») |
| 10 | طلب إغلاق الحاوية (`CNTNR_CLOSING`) | native Form region on CNTNR_CLOSING, key ROWID, edit operations **u**, template Interactive Report, `zatca-forms cg-form cg-card` | block CNTNR_CLOSING |
| 20 | مستندات طلب اغلاق حاوية (`CNTNR_CLOSING_DOC`) | read-only Interactive Grid, template Standard, `cg-card cg-grid`, shown while a request is open | block CNTNR_CLOSING_DOC |

## 3. Items

| Item | Type | Label | Rule | Source |
|---|---|---|---|---|
| P2150_PORT_CD | Number Field (4) | رمز الجمرك | typed only while no request is open (query key) | CNTNR_CLOSING.PORT_CD |
| P2150_PORT_NAME | Display Only | اسم الجمرك | POST-QUERY / PORT_CD WHEN-VALIDATE-ITEM | non-database |
| P2150_CNTNR_CLOSING_ISN | Number Field (5) | رقم الطلب | query key; typed number → EXECUTE_QUERY | CNTNR_CLOSING.CNTNR_CLOSING_ISN |
| P2150_CNTNR_CLOSING_DT | Text Field (Hijri, placeholder) | تاريخ الطلب | required, Hijri check, updatable (read only while no request) | CNTNR_CLOSING.CNTNR_CLOSING_DT |
| P2150_CNTNR_MRK | readonly Text Field | رقم الحاوية | – | CNTNR_CLOSING.CNTNR_MRK |
| P2150_CLOSING_REQ_STAT | Select List `LOV_CLOSING_REQ_STAT`, default 1 | حالة الطلب | read only unless the stored status is 1 (`CLOSING_REQ_STAT_IS_READ_ONLY`) | CNTNR_CLOSING.CLOSING_REQ_STAT |
| P2150_REP_NBR / REP_NAME | readonly Text Field / Display Only | وكيل الشحن / اسم الوكيل | POST-QUERY | CNTNR_CLOSING.REP_NBR |
| P2150_MFST_NBR / MFST_DT / MFST_TYPE | Display Only | رقم / تاريخ / نوع المانفيست | POST-QUERY (last open manifest of the container) | non-database |
| P2150_REQ_REASON | Text Field (60) | سبب طلب الاغلاق | read only unless stored status 1 | CNTNR_CLOSING.REQ_REASON |
| P2150_REQ_REJECT_REASON | Text Field (60) | سبب رفض الطلب | read only unless stored status 1; locked unless status 3; required for 3 | CNTNR_CLOSING.REQ_REJECT_REASON |
| P2150_ROW_ID, REQUEST_EXISTS (N), RECORD_CHANGED (N), MODULE_ID, HERO_TITLE, HIJRI_DATE_FORMAT | Hidden | – | f345 / flags | – |

Grid CNTNR_CLOSING_DOC: `ROW_ID` (key), `DOC_SEQ` (رقم الملف), `SHOW_DOC_BTN` (link «عرض المستند» → `&DOC_URL.`, new tab),
`DOC_URL` (hidden, `SPSS2150.DOCUMENT_URL(P_CURR_PORT_CD, DOC_PATH)`). Query: the documents of the open request.

Search page 215001: hidden `P215001_P_PORT_CD` (= P2150_PORT_CD, process PARAMETERS), search text `P215001_SEARCH`;
grid columns CNTNR_CLOSING_ISN (link → page 2150 with P0_PAGE_PK = URL-safe ROWID), CNTNR_CLOSING_DT (Hijri text),
CNTNR_MRK, hidden PORT_CD. Every row on opening, no sorting (CLAUDE.md 4c.3b / 3c).

## 4. Page 0 toolbar

`SAVE` (حفظ) saves the open request; `CREATE` and `DELETE` are refused (`PRE_INSERT` / `PRE_DELETE` messages: Insert /
Delete Allowed = false); `SEARCH` → 215001; `CLEAR` = KEY-CLRFRM; `FUNCS` → no function.

## 6. Shared components (new)

LOV `LOV_CLOSING_REQ_STAT` (`LOV_APX.REFERENCE_CODES(P_DOMAIN => 'CLOSING_REQ_STAT')`, no LOV_APX change). No application
item, no Text Message (the FK texts of ON-ERROR are the server message itself).

## 7. Validations (request SAVE, a request open)

| Name | Code |
|---|---|
| CNTNR_CLOSING_DT REQUIRED | `FORMS_APX.REQUIRED_VALIDATION` |
| CNTNR_CLOSING_DT VALIDATION | `SPSS2150.CNTNR_CLOSING_DT_VALIDATION` (FORMS_APX.HIJRI_DATE_ERROR) |
| REQ_REJECT_REASON VALIDATION | `SPSS2150.REQ_REJECT_REASON_VALIDATION` – status 3 needs a reason «يجب إدخال سبب الرفض» |

## 8. Processes (page 2150)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 20 | P0_PAGE_PK CHECK | `SPSS2150.P0_PAGE_PK_CHECK` | – |
| Before Header 40 | PARAMETERS | `FORMS_APX.GET_MODULE_ID` | – |
| Before Header 70 / 80 | P0_PAGE_PK / Initialize form | `:P2150_ROW_ID := :P0_PAGE_PK` / NATIVE_FORM_INIT | – |
| Before Header 82 | POST-QUERY | `SPSS2150.POST_QUERY(...)` | a request open |
| Before Header 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE` | – |
| After Submit 5 | EXECUTE-QUERY | `:P0_PAGE_PK := SPSS2150.PRE_QUERY(...)` | request EXECUTE_QUERY |
| After Submit 10 | PRE-INSERT | `SPSS2150.PRE_INSERT` (refused) | request CREATE |
| After Submit 20 | PRE-UPDATE | `SPSS2150.PRE_UPDATE(...)` (change check, reject-reason rule, container close + movements) | SAVE, request open |
| After Submit 30 | PRE-DELETE | `SPSS2150.PRE_DELETE` (refused) | request DELETE |
| After Submit 40 | Process form | NATIVE_FORM_DML (update), «تم الحفظ بنجاح» | SAVE, request open |
| After Submit 50 | SEND_TO_TABADUL | `SPSS2150.SEND_TO_TABADUL` (message of the Tabadul result) | SAVE and P2150_RECORD_CHANGED = Y |

Computation (Before Header): `P2150_HIJRI_DATE_FORMAT := FORMS_APX.HIJRI_DATE_FORMAT`. Page 215001: `CLEAR SEARCH`, `PARAMETERS`.

## 10. Dynamic actions (page 2150)

| Name | Event | Actions |
|---|---|---|
| PORT_CD WHEN-VALIDATE-ITEM | change of P2150_PORT_CD (not null) | FOS `PORT_CD_WHEN_VALIDATE_ITEM` → P2150_PORT_NAME |
| CNTNR_CLOSING_ISN WHEN-VALIDATE-ITEM | change of P2150_CNTNR_CLOSING_ISN (not null) | FOS `CLOSING_ISN_VALIDATE_ITEM` → P2150_REQUEST_EXISTS; Submit EXECUTE_QUERY (Y) / search dialog (M, one-line JS) |
| CNTNR_CLOSING_DT WHEN-VALIDATE-ITEM | change (not null) | FOS `FORMS_APX.CHECK_ERROR(SPSS2150.CNTNR_CLOSING_DT_VALIDATION(...))` |
| CLOSING_REQ_STAT WHEN-LIST-CHANGED | change + page load; client condition = 3 | TRUE: unlock REQ_REJECT_REASON; FALSE: lock it (lock_items one-line JS, never Disable) |

## 12. Branch

After processing → page 2150 with `#SUCCESS_MSG#` (P0_PAGE_PK kept: Forms stays on the request).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | query on entry: every request of every port, browsed with next / previous record | page opens empty: page 0 SEARCH (215001, every request) or a typed request number |
| D2 | SEND_TO_TABADUL in PRE-UPDATE, before the row is updated | process after "Process form" (only a saved answer is sent); still only for a changed record |
| D3 | `FORMS_DDL('commit')` after every container movement | no commit in the package: the page commits once |
| D4 | Tabadul alert, then the Forms commit message | the Tabadul text is the success message |
| D5 | SHOW_DOC_BTN: HOST `cmd /c start <share path>` | link to the `file:` URL in a new tab – open question O1 |
| – | kept as Forms | CNTNR_CLOSING_DT updatable for every request; each change re-sends the answer to Tabadul |

JavaScript (CLAUDE.md 4c.2): 3 one-line actions – search dialog (as SPSS2130) and lock / unlock (lock_items).

## 14. Traceability (Forms object → APEX)

| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | CNTNR_CLOSING_HERO | 2150 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS is NULL) |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `CNTNR_CLOSING` | BLOCK | CNTNR_CLOSING (Form region, update only) | 2150 | – | MAPPED | single record, key ROWID = P0_PAGE_PK; Insert / Delete Allowed = false |
| 262 | `CNTNR_CLOSING.UPD_REASON_FLAG` | ITEM | – | – | – | DROPPED | LOV button -> page 0 SEARCH / no LOV (item not updatable), hidden join key, or UPD_REASON_FLAG (not needed) |
| 263 | `CNTNR_CLOSING.PORT_CD` | ITEM | P2150_PORT_CD | 2150 | – | MAPPED |  |
| 264 | `CNTNR_CLOSING.PORT_LOV_BTN` | ITEM | – | – | – | DROPPED | LOV button -> page 0 SEARCH / no LOV (item not updatable), hidden join key, or UPD_REASON_FLAG (not needed) |
| 265 | `CNTNR_CLOSING.PORT_NAME` | ITEM | P2150_PORT_NAME | 2150 | – | MAPPED |  |
| 266 | `CNTNR_CLOSING.CNTNR_CLOSING_ISN` | ITEM | P2150_CNTNR_CLOSING_ISN | 2150 | – | MAPPED |  |
| 267 | `CNTNR_CLOSING.ISN_LOV_BTN` | ITEM | – | – | – | DROPPED | LOV button -> page 0 SEARCH / no LOV (item not updatable), hidden join key, or UPD_REASON_FLAG (not needed) |
| 268 | `CNTNR_CLOSING.CNTNR_CLOSING_DT` | ITEM | P2150_CNTNR_CLOSING_DT | 2150 | – | MAPPED |  |
| 269 | `CNTNR_CLOSING.CNTNR_MRK` | ITEM | P2150_CNTNR_MRK | 2150 | – | MAPPED |  |
| 270 | `CNTNR_CLOSING.CLOSING_REQ_STAT` | ITEM | P2150_CLOSING_REQ_STAT | 2150 | – | MAPPED |  |
| 271 | `CNTNR_CLOSING.REP_NBR` | ITEM | P2150_REP_NBR | 2150 | – | MAPPED |  |
| 272 | `CNTNR_CLOSING.REP_LOV_BTN` | ITEM | – | – | – | DROPPED | LOV button -> page 0 SEARCH / no LOV (item not updatable), hidden join key, or UPD_REASON_FLAG (not needed) |
| 273 | `CNTNR_CLOSING.REP_NAME` | ITEM | P2150_REP_NAME | 2150 | – | MAPPED |  |
| 274 | `CNTNR_CLOSING.MFST_NBR` | ITEM | P2150_MFST_NBR | 2150 | – | MAPPED |  |
| 275 | `CNTNR_CLOSING.MFST_DT` | ITEM | P2150_MFST_DT | 2150 | – | MAPPED |  |
| 276 | `CNTNR_CLOSING.MFST_TYPE` | ITEM | P2150_MFST_TYPE | 2150 | – | MAPPED |  |
| 277 | `CNTNR_CLOSING.REQ_REASON` | ITEM | P2150_REQ_REASON | 2150 | – | MAPPED |  |
| 278 | `CNTNR_CLOSING.REQ_REJECT_REASON` | ITEM | P2150_REQ_REJECT_REASON | 2150 | – | MAPPED |  |
| 279 | `CNTNR_CLOSING.ON-ERROR` | TRIGGER | – | – | FORMS_APX.apex_error_handler | DROPPED | FK texts = server message; ORA-01031 texts -> APEX error |
| 281 | `CNTNR_CLOSING.POST-QUERY` | TRIGGER | POST-QUERY | 2150 | SPSS2150.POST_QUERY | MAPPED | PORT_NAME, REP_NAME, last open manifest of the container |
| 282 | `CNTNR_CLOSING.PRE-INSERT` | TRIGGER | PRE-INSERT | 2150 | SPSS2150.PRE_INSERT | MAPPED | Insert Allowed = false: the UPD_VSSL_CNTNRS call is unreachable; CREATE refused |
| 283 | `CNTNR_CLOSING.PRE-RECORD` | TRIGGER | P2150_CLOSING_REQ_STAT / REQ_REASON / REQ_REJECT_REASON | 2150 | SPSS2150.*_IS_READ_ONLY + DA CLOSING_REQ_STAT WHEN-LIST-CHANGED (page load) | MAPPED | DO_RECORD_UN_UPDATABLE + DIS_ENA_REJECT_REASON |
| 284 | `CNTNR_CLOSING.PRE-UPDATE` | TRIGGER | PRE-UPDATE / SEND_TO_TABADUL | 2150 | SPSS2150.PRE_UPDATE, SPSS2150.SEND_TO_TABADUL | MAPPED | Tabadul after Process form (deviation D2), no FORMS_DDL commit (D3) |
| 287 | `CNTNR_CLOSING.PORT_CD.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 288 | `CNTNR_CLOSING.PORT_CD.WHEN-VALIDATE-ITEM` | TRIGGER | PORT_CD WHEN-VALIDATE-ITEM | 2150 | SPSS2150.PORT_CD_WHEN_VALIDATE_ITEM | MAPPED | PORT_NAME of a typed key |
| 291 | `CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-LISTVAL` | TRIGGER | 215001 SPSS2150_SEARCH | 215001 | – | MAPPED | CALL_ISN_LOV -> page 0 SEARCH |
| 292 | `CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-NEXT-ITEM` | TRIGGER | CNTNR_CLOSING_ISN WHEN-VALIDATE-ITEM | 2150 | SPSS2150.CLOSING_ISN_VALIDATE_ITEM | MAPPED | typed number -> EXECUTE_QUERY / search page |
| 293 | `CNTNR_CLOSING.ISN_LOV_BTN.WHEN-BUTTON-PRESSED` | TRIGGER | 215001 SPSS2150_SEARCH | 215001 | – | MAPPED | page 0 SEARCH |
| 296 | `CNTNR_CLOSING.CNTNR_CLOSING_DT.WHEN-VALIDATE-ITEM` | TRIGGER | CNTNR_CLOSING_DT WHEN-VALIDATE-ITEM / validation CNTNR_CLOSING_DT VALIDATION | 2150 | SPSS2150.CNTNR_CLOSING_DT_VALIDATION | MAPPED | Hijri check |
| 299 | `CNTNR_CLOSING.CLOSING_REQ_STAT.WHEN-LIST-CHANGED` | TRIGGER | CLOSING_REQ_STAT WHEN-LIST-CHANGED | 2150 | – | MAPPED | DIS_ENA_REJECT_REASON: lock / unlock REQ_REJECT_REASON |
| 301 | `CNTNR_CLOSING.REP_NBR.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 302 | `CNTNR_CLOSING.REP_NBR.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | only for a record not queried (no insert): unreachable; REP_NAME by POST-QUERY |
| 308 | `CNTNR_CLOSING.MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | display-only non-database item |
| 310 | `CNTNR_CLOSING_DOC` | BLOCK | CNTNR_CLOSING_DOC (read-only IG) | 2150 | – | MAPPED | 5 rows; Designer JOIN CONDITION PORT_CD / CNTNR_CLOSING_ISN |
| 311 | `CNTNR_CLOSING_DOC.PORT_CD` | ITEM | – | – | – | DROPPED | LOV button -> page 0 SEARCH / no LOV (item not updatable), hidden join key, or UPD_REASON_FLAG (not needed) |
| 312 | `CNTNR_CLOSING_DOC.CNTNR_CLOSING_ISN` | ITEM | – | – | – | DROPPED | LOV button -> page 0 SEARCH / no LOV (item not updatable), hidden join key, or UPD_REASON_FLAG (not needed) |
| 313 | `CNTNR_CLOSING_DOC.DOC_SEQ` | ITEM | CNTNR_CLOSING_DOC column DOC_SEQ | 2150 | – | MAPPED |  |
| 314 | `CNTNR_CLOSING_DOC.SHOW_DOC_BTN` | ITEM | CNTNR_CLOSING_DOC column SHOW_DOC_BTN | 2150 | – | MAPPED |  |
| 315 | `CNTNR_CLOSING_DOC.DOC_PATH` | ITEM | CNTNR_CLOSING_DOC column DOC_URL (SPSS2150.DOCUMENT_URL of DOC_PATH) | 2150 | – | MAPPED |  |
| 316 | `CNTNR_CLOSING_DOC.ON-ERROR` | TRIGGER | – | – | FORMS_APX.apex_error_handler | DROPPED | query only block |
| 320 | `CNTNR_CLOSING_DOC.SHOW_DOC_BTN.WHEN-BUTTON-PRESSED` | TRIGGER | CNTNR_CLOSING_DOC column SHOW_DOC_BTN (link) | 2150 | SPSS2150.DOCUMENT_URL | MAPPED | OPEN_FROM_DOS -> file: URL (open question O1) |
| 325 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | Initialize form / HEADER TITLE | 2150 | – | MAPPED | NIB / CG$WHEN_NEW_FORM_INSTANCE: lists (LOV_CLOSING_REQ_STAT), query on entry -> search page (D1) |
| 327 | `FORM.KEY-ENTQRY` | TRIGGER | 215001 SPSS2150_SEARCH | 215001 | – | MAPPED | ENTER_QUERY -> page 0 SEARCH |
| 328 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler |
| 331 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 2150 | SPSS2150.PRE_DELETE | MAPPED | Delete Allowed = false |
| 332 | `FORM.KEY-F5` | TRIGGER | Process form | 2150 | – | MAPPED | page 0 SAVE (COMMIT) |
| 343 | `FORM.KEY-EXEQRY` | TRIGGER | EXECUTE-QUERY | 2150 | SPSS2150.PRE_QUERY | MAPPED | typed key -> query |
| 344 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | – | MAPPED | side menu (ADJ_FUNS is NULL) |
| 354 | `FORM.KEY-CLRFRM` | TRIGGER | CLEAR (page 0) | 0 | – | MAPPED | clear_form -> f345 CLEAR |
| 355 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 356 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 357 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 358 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 359 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 360 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 361 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 362 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 363 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 364 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 365 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 366 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 367 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 368 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 369 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | LOV_CLOSING_REQ_STAT | – | LOV_APX.REFERENCE_CODES | MAPPED | CGDV$POPULATE_DYNAMIC_LISTS |
| 370 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_CLOSING_REQ_STAT | – | LOV_APX.REFERENCE_CODES | MAPPED | CG_REF_CODES CLOSING_REQ_STAT |
| 371 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 372 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 373 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 374 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 375 | `UPD_VSSL_CNTNRS` | PROGRAM_UNIT | PRE-UPDATE | 2150 | SPSS2150.PRE_UPDATE (upd_vssl_cntnrs) | MAPPED | reject reason rule, container close, movements DM-364B |
| 376 | `SET_VERSION` | PROGRAM_UNIT | – | – | – | DROPPED | :GLOBAL.current_ver (Forms version check) |
| 377 | `SEND_TO_TABADUL` | PROGRAM_UNIT | SEND_TO_TABADUL | 2150 | SPSS2150.SEND_TO_TABADUL | MAPPED | SEA_SHPMT.CNTNR_CLOSE_RESPONSE + FORMS_APX.MESSAGE |
| 378 | `OPEN_FROM_DOS` | PROGRAM_UNIT | SPSS2150.DOCUMENT_URL | 2150 | SPSS2150.DOCUMENT_URL | MAPPED | HOST start -> file: URL link (O1) |
| 379 | `EXEC_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL - no function |
| 380 | `DO_RECORD_UN_UPDATABLE` | PROGRAM_UNIT | P2150_CLOSING_REQ_STAT / REQ_REASON / REQ_REJECT_REASON | 2150 | SPSS2150.CLOSING_REQ_STAT_IS_READ_ONLY / REQ_REASON_IS_READ_ONLY / REQ_REJECT_REASON_IS_READ_ONLY | MAPPED | stored status <> 1 -> read only |
| 381 | `DIS_ENA_REJECT_REASON` | PROGRAM_UNIT | CLOSING_REQ_STAT WHEN-LIST-CHANGED + validation REQ_REJECT_REASON VALIDATION | 2150 | SPSS2150.REQ_REJECT_REASON_VALIDATION | MAPPED | status 3: open + required |
| 382 | `CALL_STATS_VHCL_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | never called |
| 383 | `CALL_REP_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | REP_NBR not insertable / updatable |
| 384 | `CALL_PORTS_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | PORT_CD not updatable; port typed as query key |
| 385 | `CALL_ISN_LOV` | PROGRAM_UNIT | 215001 SPSS2150_SEARCH | 215001 | – | MAPPED | LOV of the requests |
| 386 | `CALL_GENERAL_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | general LOV form -> search page 215001 |
| 387 | `CALL_DCLTN_VHCL_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | never called |
| 388 | `ADJ_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL |
| 389 | `CGFK$CNTNR_CLOSING_PORT_CD` | LOV | – | – | – | DROPPED | Designer LOV CGFK$ not used (KEY-LISTVAL calls CALL_PORTS_LOV) |
| 390 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 391 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 392 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 393 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 394 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 395 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 396 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 397 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 398 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 399 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 400 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 401 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 402 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 403 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 404 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 405 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 406 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 407 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 408 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 409 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 410 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 411 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 412 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 413 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | application item of 203530 |
| 414 | `P_MODULE_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 415 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 416 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 417 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 418 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 419 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 420 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 420 objects - DROPPED 372, MAPPED 48 (frame items / triggers / guards are listed only in registry/SPSS2150_registry.sql).
