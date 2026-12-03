| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | VC_HERO | 3140 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `SEARCH_BLK` | BLOCK | SEARCH_BLK (static region) | 3140 | – | MAPPED | control block: SEARCH_CNTNR |
| 262 | `SEARCH_BLK.SEARCH_CNTNR` | ITEM | P3140_SEARCH_CNTNR | 3140 | – | MAPPED |  |
| 265 | `SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM` | TRIGGER | SEARCH_CNTNR KEY-NEXT-ITEM + process EXECUTE-QUERY + SEARCH_CNTNR KEY-NEXT-ITEM | 3140 | SPSS3140.PRE_QUERY / SEARCH_CNTNR_KEY_NEXT_ITEM | MAPPED | Submit EXECUTE_QUERY; JOIN_EXP_DEC_DATA statistical declaration (D2) |
| 266 | `VC` | BLOCK | VC (Form VSSL_CNTNRS, key ROWID, query only) | 3140 | SPSS3140.PRE_QUERY | MAPPED | WHERE CNTNR_MRK LIKE :SEARCH_CNTNR, MFST_TYPE IN (2, 6), CNTNR_STA_CD 0, ORDER BY MFST_DT DESC (first record; the others on page 314001) |
| 267 | `VC.MFST_NBR3` | ITEM | P3140_MFST_NBR3 | 3140 | – | MAPPED |  |
| 268 | `VC.MFST_DT3` | ITEM | P3140_MFST_DT3 | 3140 | – | MAPPED |  |
| 269 | `VC.MFST_TYPE3` | ITEM | P3140_MFST_TYPE3 | 3140 | – | MAPPED |  |
| 270 | `VC.MEAN_MFST_TYPE3` | ITEM | P3140_MEAN_MFST_TYPE3 | 3140 | – | MAPPED |  |
| 271 | `VC.CNTNR_SEQ2` | ITEM | P3140_CNTNR_SEQ2 | 3140 | – | MAPPED |  |
| 272 | `VC.CNTNR_MRK` | ITEM | P3140_CNTNR_MRK | 3140 | – | MAPPED |  |
| 273 | `VC.PORT_CD3` | ITEM | P3140_PORT_CD3 | 3140 | – | MAPPED |  |
| 274 | `VC.L_CNTT_CNTNR_TYPE` | ITEM | P3140_L_CNTT_CNTNR_TYPE | 3140 | – | MAPPED |  |
| 275 | `VC.CNTNR_TYPE_CD` | ITEM | P3140_CNTNR_TYPE_CD | 3140 | – | MAPPED |  |
| 276 | `VC.ON-ERROR` | TRIGGER | – | – | – | DROPPED | query-only blocks: FRM / privilege texts -> FORMS_APX.apex_error_handler |
| 277 | `VC.POST-QUERY` | TRIGGER | POST-QUERY + DA POST-QUERY MESSAGE | 3140 | SPSS3140.POST_QUERY | MAPPED | type meaning, already-out alert, yard times, container type |
| 278 | `VC.PRE-QUERY` | TRIGGER | SPSS3140_SEARCH (314001) | 314001 | – | MAPPED | CGFK$DEFAULT_WHERE QBE on CNTNR_TYPE -> search text of 314001 |
| 280 | `VC.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | – | – | – | DROPPED | no business logic |
| 284 | `VC.MFST_DT3.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check of a query-only item |
| 286 | `VC.MFST_TYPE3.POST-CHANGE` | TRIGGER | POST-QUERY | 3140 | SPSS3140.POST_QUERY | MAPPED | CG_REF_CODES MFST_TYPES meaning |
| 293 | `VBI` | BLOCK | VBI (read-only IG) | 3140 | – | MAPPED | VSSL_BL_ITEMS of the container; selected row = current record (P3140_BL_SEQ2 / ITEM_SEQ2) |
| 294 | `VBI.ACTL_QTY` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 295 | `VBI.ACTL_WGT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 296 | `VBI.DCLTN_DCLTN_STA_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 297 | `VBI.ITEM_SEQ2` | ITEM | VBI column ITEM_SEQ2 | 3140 | – | MAPPED |  |
| 298 | `VBI.BL_SEQ2` | ITEM | VBI column BL_SEQ2 | 3140 | – | MAPPED |  |
| 299 | `VBI.PORT_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 300 | `VBI.MFST_TYPE2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 301 | `VBI.MFST_NBR2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 302 | `VBI.MFST_DT2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 303 | `VBI.L_VB_BL_NBR` | ITEM | VBI column L_VB_BL_NBR | 3140 | – | MAPPED |  |
| 304 | `VBI.L_CTRY_CRTY_ARBC_NAME` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 305 | `VBI.CNTNR_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 306 | `VBI.L_VB_CTRY_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 307 | `VBI.L_FP_PORT_ENG_NAME` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 308 | `VBI.ITEM_GDS_DESC` | ITEM | VBI column ITEM_GDS_DESC | 3140 | – | MAPPED |  |
| 309 | `VBI.DCLTN_DCLTN_NBR` | ITEM | VBI column DCLTN_DCLTN_NBR | 3140 | – | MAPPED |  |
| 310 | `VBI.DCLTN_DCLTN_DT` | ITEM | VBI column DCLTN_DCLTN_DT | 3140 | – | MAPPED |  |
| 311 | `VBI.IMP2_ARBC_IMPR_NAME` | ITEM | VBI column IMP2_ARBC_IMPR_NAME | 3140 | – | MAPPED |  |
| 312 | `VBI.DCLTN_PRINT_CNT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 313 | `VBI.DCLTN_AGENT_NBR` | ITEM | VBI column DCLTN_AGENT_NBR | 3140 | – | MAPPED |  |
| 314 | `VBI.DCLTN_EDI_STA_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 315 | `VBI.L_VB_FRGN_PORT_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 316 | `VBI.L_VB_FRGN_PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 317 | `VBI.L_VB_BL_STG_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 318 | `VBI.L_VB_DCLTN_ISN` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 319 | `VBI.POST-QUERY` | TRIGGER | VBI grid SQL (outer joins VSSL_BLS, DECLARATIONS, IMPORTERS) | 3140 | – | MAPPED | CGFK$QRY_VBI_VBI_VB_FK |
| 320 | `VBI.PRE-QUERY` | TRIGGER | VBI grid search | 3140 | – | MAPPED | QBE on BL_NBR -> IG search |
| 321 | `VBI.ON-ERROR` | TRIGGER | – | – | – | DROPPED | query-only blocks: FRM / privilege texts -> FORMS_APX.apex_error_handler |
| 323 | `VBI.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | – | – | – | DROPPED | no business logic |
| 330 | `VBI.DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check of a query-only item |
| 333 | `BL_ITEM_ENT` | BLOCK | BL_ITEM_ENT (static region) | 3140 | – | MAPPED | non-database control block of EXEC_FUNS ALLOW_CNTNR_ENTRY |
| 334 | `BL_ITEM_ENT.ENTRY_DT` | ITEM | P3140_ENTRY_DT | 3140 | – | MAPPED |  |
| 335 | `BL_ITEM_ENT.ENTRY_LOC_CD` | ITEM | P3140_ENTRY_LOC_CD | 3140 | – | MAPPED |  |
| 336 | `BL_ITEM_ENT.ENTRY_TYPE_CD` | ITEM | P3140_ENTRY_TYPE_CD | 3140 | – | MAPPED |  |
| 337 | `BL_ITEM_ENT.ENTRY_RMRKS` | ITEM | P3140_ENTRY_RMRKS | 3140 | – | MAPPED |  |
| 338 | `BL_ITEM_ENT.OPERATION_YARD_IN` | ITEM | P3140_OPERATION_YARD_IN | 3140 | – | MAPPED |  |
| 339 | `BL_ITEM_ENT.OPERATION_YARD_OUT` | ITEM | P3140_OPERATION_YARD_OUT | 3140 | – | MAPPED |  |
| 340 | `BL_ITEM_ENT.EXIT_REQ_NBR` | ITEM | P3140_EXIT_REQ_NBR | 3140 | – | MAPPED |  |
| 341 | `BL_ITEM_ENT.BTN_LOV` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 342 | `BL_ITEM_ENT.EXIT_REQ_DT` | ITEM | P3140_EXIT_REQ_DT | 3140 | – | MAPPED |  |
| 343 | `BL_ITEM_ENT.OUT_ITEM_SEQ` | ITEM | P3140_OUT_ITEM_SEQ | 3140 | – | MAPPED |  |
| 345 | `BL_ITEM_ENT.POST-INSERT` | TRIGGER | – | – | – | DROPPED | non-database control block: never fires in Forms (SADR_INI is run by EXEC_FUNS) |
| 346 | `BL_ITEM_ENT.POST-UPDATE` | TRIGGER | – | – | – | DROPPED | non-database control block: never fires |
| 347 | `BL_ITEM_ENT.PRE-INSERT` | TRIGGER | – | – | – | DROPPED | non-database control block: never fires in Forms (dead code) |
| 348 | `BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM` | TRIGGER | ENTRY_DT VALIDATION + DA ENTRY_DT WHEN-VALIDATE-ITEM | 3140 | SPSS3140.ENTRY_DT_VALIDATION | MAPPED | HIJDATE.VALID_HIJ_DATE |
| 349 | `BL_ITEM_ENT.ENTRY_LOC_CD.WHEN-LIST-CHANGED` | TRIGGER | ENTRY_LOC_CD WHEN-LIST-CHANGED | 3140 | – | MAPPED | 4: show the exit request items, else hide + clear |
| 351 | `BL_ITEM_ENT.OPERATION_YARD_IN.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | NULL (code commented out) |
| 354 | `BL_ITEM_ENT.OPERATION_YARD_OUT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | NULL (code commented out) |
| 357 | `BL_ITEM_ENT.EXIT_REQ_NBR.KEY-LISTVAL` | TRIGGER | EXIT_REQ_NBR WHEN-VALIDATE-ITEM (Popup LOV P3140_EXIT_REQ_NBR_PK) | 3140 | SPSS3140.EXIT_REQ_NBR_VALIDATE_ITEM | MAPPED | CALL_OUT_REQ_NBR_LOV; :GLOBAL.OUT_REQ_NBR / OUT_REQ_DT = Additional Outputs |
| 358 | `BL_ITEM_ENT.BTN_LOV.WHEN-BUTTON-PRESSED` | TRIGGER | P3140_EXIT_REQ_NBR_PK (Popup LOV button) | 3140 | – | MAPPED | GO_ITEM + LIST_VALUES |
| 361 | `BL_ITEM_ENT.EXIT_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item not entrable |
| 366 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | WHEN-NEW-FORM-INSTANCE | 3140 | SPSS3140.WHEN_NEW_FORM_INSTANCE | MAPPED | ENTRY_DT / ENTRY_TYPE_CD defaults; hidden exit items = DA ENTRY_LOC_CD WHEN-LIST-CHANGED on load; NIB frame code = f345 |
| 369 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | query-only blocks: FRM / privilege texts -> FORMS_APX.apex_error_handler |
| 372 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 3140 | SPSS3140.PRE_DELETE | MAPPED | page 0 DELETE refused |
| 385 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | SPSS3140.ADJ_FUNS | MAPPED | side menu + ADJ_FUNS |
| 396 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 397 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 398 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 399 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 400 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCS (page 0 drawer) | 0 | SPSS3140.EXEC_FUNS | MAPPED | TMPLT dispatch |
| 401 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 402 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 403 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 404 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 405 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 406 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 407 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 408 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 409 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 410 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 411 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_BL_ITEM_ENTRY_LOC (SPSS3120) | – | – | MAPPED | CG_REF_CODES BL_ITEM_ENTRY_LOC; ENTRY_TYPES = hidden ENTRY_TYPE_CD 1 |
| 412 | `CGFK$QRY_VC_VC_CT_FK` | PROGRAM_UNIT | POST-QUERY | 3140 | SPSS3140.POST_QUERY | MAPPED | container type |
| 413 | `CG$SPSS3140_PROD_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 414 | `CGFK$QRY_VBI_VBI_VB_FK` | PROGRAM_UNIT | VBI grid SQL | 3140 | – | MAPPED | BL / declaration / importer |
| 415 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 416 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 417 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 418 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 419 | `SADR_INI` | PROGRAM_UNIT | EXECUTE-FUNCTION | 3140 | SPSS3140.EXEC_FUNS (sadr_ini) | MAPPED | private member (as SPSS3120) |
| 420 | `EXEC_FUNS` | PROGRAM_UNIT | EXECUTE-FUNCTION (+ DA <code> EXECUTE-FUNCTION) | 3140 | SPSS3140.EXEC_FUNS | MAPPED | ALLOW_CNTNR_ENTRY / DELET_CONTNR_ENTRY |
| 421 | `DO_INSERT_IN_BL_IT_ENTRY` | PROGRAM_UNIT | EXECUTE-FUNCTION | 3140 | SPSS3140.EXEC_FUNS (do_insert_in_bl_it_entry) | MAPPED | private member |
| 422 | `DEL_BL_IT_ENTRY` | PROGRAM_UNIT | EXECUTE-FUNCTION | 3140 | SPSS3140.EXEC_FUNS (del_bl_it_entry) | MAPPED | private member; every item of the container (D5) |
| 423 | `CHECK_BEFORE_INSERT` | PROGRAM_UNIT | EXECUTE-FUNCTION | 3140 | SPSS3140.EXEC_FUNS (check_before_insert) | MAPPED | private member (+ check_delivery_order) |
| 424 | `CALL_OUT_REQ_NBR_LOV` | PROGRAM_UNIT | LOV_BA_OUT_REQS (Popup LOV P3140_EXIT_REQ_NBR_PK + Additional Outputs) | 3140 | SPSS3140.EXIT_REQ_NBR_VALIDATE_ITEM | MAPPED | LOV form LOV_BA_OUT_REQS; R = number-Hijri date (UI-LOV-003); then the items Popup LOV opens |
| 425 | `CALL_OUT_ITEMS_LOV` | PROGRAM_UNIT | LOV_BA_OUT_ITEMS (Popup LOV P3140_OUT_ITEM_SEQ) | 3140 | – | MAPPED | LOV form LOV_BA_OUT_ITEMS (MISSING SOURCE, D4) |
| 426 | `ADJ_FUNS` | PROGRAM_UNIT | ADJ_FUNS | 3140 | SPSS3140.ADJ_FUNS | MAPPED | NULL in Forms: every function enabled |
| 427 | `CGDV$VBI_MFST_TYPE2` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 428 | `CGFK$VBI_L_VB_BL_NBR` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 429 | `CGFK$VC_L_CNTT_CNTNR_TYPE` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 430 | `CGFK$VC_MFST_NBR3` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 431 | `CGDV$VC_MEAN_MFST_TYPE3` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 432 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 433 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 434 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 435 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 436 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 437 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 438 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 439 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 440 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 441 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 442 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 443 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 444 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 445 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 446 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 447 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 448 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 449 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 450 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 451 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 452 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 453 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 454 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 455 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | application item of f345 |
| 456 | `P_MODULE_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 457 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 458 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 459 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 460 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 461 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 462 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 462 objects - DROPPED 402, MAPPED 60 (frame items / triggers / guards are listed only in registry/SPSS3140_registry.sql).
