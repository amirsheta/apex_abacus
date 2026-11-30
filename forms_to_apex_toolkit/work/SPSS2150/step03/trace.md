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
