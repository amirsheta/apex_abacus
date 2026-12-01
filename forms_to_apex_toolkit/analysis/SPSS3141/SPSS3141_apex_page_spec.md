# SPSS3141 – APEX page specification (step 03)

| Item | Value |
|---|---|
| Form | SPSS3141 – طلبات إدخال الحاويات إلى الجمرك (block `CNTNRS_IN_OUT_REQUEST`, `WHERE CNTNR_REQ_TYPE = 1`) |
| Application | 203530 (SPSS, built from f345), page group `SPSS` (id 8110000000010, SPSS1100 export) |
| Pages | **3141** `SPSS3141` (main), **314101** `SPSS3141_SEARCH` (modal 1800×800) |
| Ids | shared components base 83141; page components 831410… / 83141010… (SPSS3140 scheme) |
| Package | `SPSS3141` 001; `LOV_APX` 014; `FORMS_APX` 005 |
| Generator | `scripts/gen_apex_spss3141.py` → `apex/SPSS3141/f345_spss3141.sql` (cloned from `gen_apex_spss1900.py`) |
| Author / date | Claude Code, 2026-12-02 – NOT IMPORTED |

## 1. Purpose
A customs user records a request to bring a container into customs (port, representative, container mark / type, request
date), and later approves or rejects it. Approval of an entry request adds the container movement.

## 2. Pages
| Page | Content |
|---|---|
| 3141 | hero `CNTNRS_IN_OUT_REQUEST_HERO` + Form region `CNTNRS_IN_OUT_REQUEST` (template Interactive Report, `zatca-forms cg-form cg-card`, table `CNTNRS_IN_OUT_REQUEST`, key ROWID = `P0_PAGE_PK`, operations `i:u`); page 0 toolbar CREATE / SAVE / DELETE (refused) / SEARCH / CLEAR; branch "stay in the form" |
| 314101 | search text `P314101_SEARCH` + read-only IG of the block query (WHERE `CNTNR_REQ_TYPE = 1`, POST-QUERY names, list meanings), link on `CNTNR_IN_OUT_REQ_ISN` → page 3141 with the URL-safe ROWID; every row on opening, no sorting; `CLEAR SEARCH` process |

## 3. Regions
Only the master block; no detail, no tab page, no drawer function (EXEC_FUNS is empty).

## 4. Items (page 3141, canvas order)
| Item | Type | Column | Required | Read Only | Notes |
|---|---|---|---|---|---|
| `P3141_PORT_CD` | Popup LOV `LOV_SD_PORTS` | PORT_CD | yes | queried record | default `P_CURR_PORT_CD` (process WHEN-CREATE-RECORD, D1) |
| `P3141_DSP_PORT_NAME` | Display Only | – | – | – | POST-QUERY / FOS |
| `P3141_CNTNR_IN_OUT_REQ_ISN` | Text Field `readonly` | CNTNR_IN_OUT_REQ_ISN | – | always | PRE-INSERT sequence |
| `P3141_REP_NBR` | Popup LOV `LOV_REPS` (port = application item `P_CURR_PORT_CD`) | REP_NBR | yes | queried record | |
| `P3141_DSP_REP_NAME` | Display Only | – | – | – | |
| `P3141_CNTNR_MRK` | Text Field (25) | CNTNR_MRK | yes | queried record | |
| `P3141_CNTNER_TYPE_CD` | Popup LOV `LOV_CNTNR_TYPES` | CNTNER_TYPE_CD | yes | queried record | D2 |
| `P3141_DSP_CNTNR_TYPE_NAME` | Display Only | – | – | – | |
| `P3141_CNTNR_REQ_TYPE` | Display Only of `LOV_CNTNR_REQ_TYPE` (Send On Page Submit = Yes), default 1 | CNTNR_REQ_TYPE | – | always (locked) | D3; `PRE_INSERT` sets 1 |
| `P3141_REQ_DATE` | Date Picker (JET), mask `DD-MM-YYYY HH24:MI:SS` | REQ_DATE | yes | queried record | |
| `P3141_REQ_STATUS` | Select List `LOV_IN_OUT_CNTNR_STAT`, default 1 | REQ_STATUS | yes | `SPSS3141.REQ_STATUS_IS_READ_ONLY` | PRE-RECORD |
| `P3141_ROW_ID`, `P3141_MODULE_ID`, `P3141_HERO_TITLE` | Hidden | ROWID / – | | | f345 |

## 5. Application items
None new (`P_CURR_PORT_CD`, `P_PORT_TYPE`, `SSO_APP_USER` are f345 items).

## 6. Shared LOVs
| LOV | Kind | Function |
|---|---|---|
| `LOV_REPS` (new) | Popup, columns D / REP_NAME | `LOV_APX.LOV_REPS(P_PORT_ITEM => 'P_CURR_PORT_CD')` – 2026-12-02: was `P3141_PORT_CD`, changed because SPSS3142 reuses the LOV; same rows, since a new request's port is always `P_CURR_PORT_CD` (D1) |
| `LOV_CNTNR_REQ_TYPE` (new) | Select List | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'CNTNR_REQ_TYPE')` |
| `LOV_IN_OUT_CNTNR_STAT` (new) | Select List | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'IN_OUT_CNTNR_STAT')` |
| `LOV_SD_PORTS`, `LOV_CNTNR_TYPES` | reused (SPSS1900, SPSS2120) | – |

## 7. Validations
`PORT_CD VALIDATION` (new request, CREATE): `SPSS3141.PORT_CD_VALIDATION` – the port must be the user's customs port
(type 1, active), the Forms list condition (D1). Required items: Value Required.

## 8. Processes (order of docs/f345_reference_standard.md §6)
Before Header: `P0_PAGE_PK CHECK` → `PARAMETERS` → `P0_PAGE_PK` → `Initialize form` → `POST-QUERY` (queried) →
`WHEN-CREATE-RECORD` (new: port + name) → `HEADER TITLE`.
After Submit: `PRE-INSERT` (CREATE) → `PRE-UPDATE` (SAVE) → `PRE-DELETE` (DELETE, refused) → `Process form` (CREATE / SAVE,
"تم الحفظ بنجاح") → `P0_PAGE_PK AFTER INSERT`.

## 9. Buttons
Page 0 toolbar only (no form-page button).

## 10. Dynamic actions
| DA | Event | Action |
|---|---|---|
| `PORT_CD KEY-LISTVAL` | change `P3141_PORT_CD` | FOS `SPSS3141.CALL_PORTS_LOV` → `P3141_DSP_PORT_NAME` |
| `REP_NBR KEY-LISTVAL` | change `P3141_REP_NBR` | FOS `SPSS3141.CALL_REP_LOV` → `P3141_DSP_REP_NAME` |
| `CNTNER_TYPE_CD KEY-LISTVAL` | change `P3141_CNTNER_TYPE_CD` | FOS `SPSS3141.CALL_CNTNR_TYPE_LOV` → `P3141_DSP_CNTNR_TYPE_NAME` |
Search page: `SEARCH`, `SEARCH KEY-ENTER`, `CLEAR WHEN-BUTTON-PRESSED`, `Hide` (f345 pattern).

## 11. Text Messages
`COCUSTOMS_PK` (يوجد سجل بنفس القيمه رقم الجمرك,مسلسل الطلب), `COCUSTOMS_REP_FK` (هذا رقم المعقب,رقم الجمرك غير موجود),
`COCUSTOMS_CNTT_FK` (هذا نوع الحاوية غير موجود) – CIC_AMSG texts, raised by `FORMS_APX.apex_error_handler`.

## 12. Navigation
Stay on the record after save (`P0_PAGE_PK` set after insert). No caller, no called form.

## 13. Deviations (pending business confirmation)
| # | Forms | APEX | Why |
|---|---|---|---|
| D1 | Port list = only `P_CURR_PORT_CD` (type 1, status 1); a typed code was not checked | port defaults to `P_CURR_PORT_CD`; `PORT_CD VALIDATION` refuses another port on a new request | the shared `LOV_SD_PORTS` lists every active port |
| D2 | Container type list = every `CNTNR_TYPES` row | shared `LOV_CNTNR_TYPES` = active types (`TYPE_STATUS = 1`); a queried inactive type still shows (read only) | reuse of the SPSS2120 LOV, no second copy |
| D3 | Request type enterable on a new record (default 1) though the block shows type 1 only | **default 1, locked** (Display Only of the LOV meaning, sent on submit); `SPSS3141.PRE_INSERT` sets `CNTNR_REQ_TYPE = 1` | **user decision 2026-12-02** – an entry form only creates entry requests (SPSS3142 locked to 2 the same way) |
| D4 | FRM-40200 / FRM-41049 (no Arabic Forms text) | `لا يمكن تعديل الطلب بعد الموافقة عليه أو رفضه` / `لا يمكن حذف طلب الحاوية` | new texts – confirm wording |

## 14. Traceability (from `work/SPSS3141/step03/build_trace.py`, registry `registry/SPSS3141_registry.sql`)

| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS empty) |
| 202 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 206 | `TITLE` | BLOCK | CNTNRS_IN_OUT_REQUEST_HERO | 3141 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `CNTNRS_IN_OUT_REQUEST` | BLOCK | CNTNRS_IN_OUT_REQUEST (Form, key ROWID, i:u) | 3141 | – | MAPPED | WHERE CNTNR_REQ_TYPE = 1 (P0_PAGE_PK CHECK, search page 314101); Delete Allowed = false |
| 262 | `CNTNRS_IN_OUT_REQUEST.PORT_CD` | ITEM | P3141_PORT_CD | 3141 | – | MAPPED |  |
| 263 | `CNTNRS_IN_OUT_REQUEST.BTN_PORT_LOV` | ITEM | Popup LOV button | 3141 | – | MAPPED | LOV button -> Popup LOV icon |
| 264 | `CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME` | ITEM | P3141_DSP_PORT_NAME | 3141 | – | MAPPED |  |
| 265 | `CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN` | ITEM | P3141_CNTNR_IN_OUT_REQ_ISN | 3141 | – | MAPPED |  |
| 266 | `CNTNRS_IN_OUT_REQUEST.REP_NBR` | ITEM | P3141_REP_NBR | 3141 | – | MAPPED |  |
| 267 | `CNTNRS_IN_OUT_REQUEST.BTN_REP_LOV` | ITEM | Popup LOV button | 3141 | – | MAPPED | LOV button -> Popup LOV icon |
| 268 | `CNTNRS_IN_OUT_REQUEST.DSP_REP_NAME` | ITEM | P3141_DSP_REP_NAME | 3141 | – | MAPPED |  |
| 269 | `CNTNRS_IN_OUT_REQUEST.CNTNR_MRK` | ITEM | P3141_CNTNR_MRK | 3141 | – | MAPPED |  |
| 270 | `CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD` | ITEM | P3141_CNTNER_TYPE_CD | 3141 | – | MAPPED |  |
| 271 | `CNTNRS_IN_OUT_REQUEST.BTN_CNTNR_TYPE_LOV` | ITEM | Popup LOV button | 3141 | – | MAPPED | LOV button -> Popup LOV icon |
| 272 | `CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME` | ITEM | P3141_DSP_CNTNR_TYPE_NAME | 3141 | – | MAPPED |  |
| 273 | `CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE` | ITEM | P3141_CNTNR_REQ_TYPE | 3141 | – | MAPPED |  |
| 274 | `CNTNRS_IN_OUT_REQUEST.REQ_DATE` | ITEM | P3141_REQ_DATE | 3141 | – | MAPPED |  |
| 275 | `CNTNRS_IN_OUT_REQUEST.REQ_STATUS` | ITEM | P3141_REQ_STATUS | 3141 | – | MAPPED |  |
| 276 | `CNTNRS_IN_OUT_REQUEST.ON-ERROR` | TRIGGER | COCUSTOMS_REP_FK, COCUSTOMS_CNTT_FK | – | – | MAPPED | FK texts MSGGETTEXT 13 -> Text Messages (FORMS_APX.apex_error_handler) |
| 277 | `CNTNRS_IN_OUT_REQUEST.PRE-INSERT` | TRIGGER | PRE-INSERT | 3141 | SPSS3141.PRE_INSERT | MAPPED | ISN = GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, CNTNR_IN_OUT_REQ_SEQ) |
| 278 | `CNTNRS_IN_OUT_REQUEST.KEY-DUPREC` | TRIGGER | – | – | – | DROPPED | no Duplicate Record in APEX |
| 280 | `CNTNRS_IN_OUT_REQUEST.POST-QUERY` | TRIGGER | POST-QUERY | 3141 | SPSS3141.POST_QUERY | MAPPED | port / representative / container type names |
| 281 | `CNTNRS_IN_OUT_REQUEST.PRE-RECORD` | TRIGGER | P3141_REQ_STATUS Read Only | 3141 | SPSS3141.REQ_STATUS_IS_READ_ONLY | MAPPED | block not updatable once approved / rejected; PRE_UPDATE refuses too |
| 282 | `CNTNRS_IN_OUT_REQUEST.PRE-UPDATE` | TRIGGER | PRE-UPDATE | 3141 | SPSS3141.PRE_UPDATE | MAPPED | INS_CNTNRS_MOVMENTS when the status changes |
| 283 | `CNTNRS_IN_OUT_REQUEST.PORT_CD.KEY-LISTVAL` | TRIGGER | PORT_CD KEY-LISTVAL | 3141 | SPSS3141.CALL_PORTS_LOV | MAPPED | Popup LOV LOV_SD_PORTS + FOS name; VALIDATION PORT_CD (D1) |
| 284 | `CNTNRS_IN_OUT_REQUEST.PORT_CD.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 288 | `CNTNRS_IN_OUT_REQUEST.REP_NBR.KEY-LISTVAL` | TRIGGER | REP_NBR KEY-LISTVAL | 3141 | SPSS3141.CALL_REP_LOV | MAPPED | Popup LOV LOV_REPS + FOS name |
| 289 | `CNTNRS_IN_OUT_REQUEST.REP_NBR.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 293 | `CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-LISTVAL` | TRIGGER | CNTNER_TYPE_CD KEY-LISTVAL | 3141 | SPSS3141.CALL_CNTNR_TYPE_LOV | MAPPED | Popup LOV LOV_CNTNR_TYPES (active types, D2) + FOS name |
| 294 | `CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 298 | `CNTNRS_IN_OUT_REQUEST.REQ_DATE.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | body commented out (NULL;) |
| 299 | `CNTNRS_IN_OUT_REQUEST.REQ_DATE.KEY-LISTVAL` | TRIGGER | P3141_REQ_DATE (Date Picker) | 3141 | – | MAPPED | calendar |
| 300 | `CNTNRS_IN_OUT_REQUEST.REQ_DATE.KEY-F4` | TRIGGER | P3141_REQ_DATE (Date Picker) | 3141 | – | MAPPED | calendar |
| 305 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS / HEADER TITLE | 3141 | – | MAPPED | frame setup -> f345; CG$WHEN_NEW_FORM_INSTANCE -> shared LOVs |
| 307 | `FORM.KEY-ENTQRY` | TRIGGER | SPSS3141_SEARCH | 314101 | – | MAPPED | Enter-Query -> page 0 SEARCH opens 314101 |
| 308 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | query-only blocks: FRM / privilege texts -> FORMS_APX.apex_error_handler |
| 311 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 3141 | SPSS3141.PRE_DELETE | MAPPED | Delete Allowed = false: page 0 DELETE refused |
| 312 | `FORM.KEY-F5` | TRIGGER | P0 SAVE / CREATE | 0 | – | MAPPED | commit -> page 0 SAVE / CREATE + Process form |
| 323 | `FORM.KEY-EXEQRY` | TRIGGER | SPSS3141_SEARCH | 314101 | – | MAPPED | Execute-Query -> search page / link |
| 327 | `FORM.KEY-CLRFRM` | TRIGGER | P0 CLEAR | 0 | – | MAPPED | clear form -> page 0 CLEAR |
| 328 | `KEY_CONTROL` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 329 | `KEY_CONTROL` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 330 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 331 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 332 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 333 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 334 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 335 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 336 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 337 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 338 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 339 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 340 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 341 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 342 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 343 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 344 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 345 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_CNTNR_REQ_TYPE, LOV_IN_OUT_CNTNR_STAT | – | – | MAPPED | LOV_APX.REFERENCE_CODES |
| 346 | `CGUI$GET_NEXT_CNTNR_IN_OUT_REQ` | PROGRAM_UNIT | SPSS3141.PRE_INSERT | – | SPSS3141.PRE_INSERT | MAPPED | sequence |
| 347 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | COCUSTOMS_PK | – | – | MAPPED | MSGGETTEXT 6 -> Text Message |
| 348 | `INS_CNTNRS_MOVMENTS` | PROGRAM_UNIT | SPSS3141.INS_CNTNRS_MOVMENTS | – | SPSS3141.INS_CNTNRS_MOVMENTS | MAPPED | called by PRE_UPDATE |
| 349 | `EXEC_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | empty in Forms (NULL;) |
| 350 | `CALL_REP_LOV` | PROGRAM_UNIT | SPSS3141.CALL_REP_LOV + LOV_REPS | 3141 | SPSS3141.CALL_REP_LOV | MAPPED | LOV_APX.LOV_REPS |
| 351 | `CALL_PORTS_LOV` | PROGRAM_UNIT | SPSS3141.CALL_PORTS_LOV + LOV_SD_PORTS | 3141 | SPSS3141.CALL_PORTS_LOV | MAPPED |  |
| 352 | `CALL_GENERAL_LOV` | PROGRAM_UNIT | Popup LOV (APEX built-in) | 3141 | – | MAPPED | generic LOV form -> Popup LOV dialogs |
| 353 | `CALL_CNTNR_TYPE_LOV` | PROGRAM_UNIT | SPSS3141.CALL_CNTNR_TYPE_LOV + LOV_CNTNR_TYPES | 3141 | SPSS3141.CALL_CNTNR_TYPE_LOV | MAPPED |  |
| 354 | `ADJ_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | empty in Forms (NULL;) |
| 355 | `CGFK$CNTNRS_IN_OUT_REQUEST_POR` | LOV | – | – | – | DROPPED | Designer CGFK LOV -> Popup LOV / shared LOV |
| 356 | `CGFK$CNTNRS_IN_OUT_REQUEST_CNT` | LOV | – | – | – | DROPPED | Designer CGFK LOV -> Popup LOV / shared LOV |
| 357 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 358 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 359 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 360 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 361 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 362 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 363 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 364 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 365 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 366 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 367 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 368 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 369 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 370 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 371 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 372 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 373 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 374 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 375 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 376 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 377 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 378 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 379 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | application item of f345 |
| 380 | `P_MODULE_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 381 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 382 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 383 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 384 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 385 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 386 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 386 objects - DROPPED 343, MAPPED 43 (frame items / triggers / guards are listed only in registry/SPSS3141_registry.sql).
