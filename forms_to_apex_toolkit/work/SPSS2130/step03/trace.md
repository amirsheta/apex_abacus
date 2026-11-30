| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | VSSL_MFSTS_HERO | 2130 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 245 | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | TRIGGER | VSSL_BLS - Save Interactive Grid Data | 2130 | SPSS2130.VSSL_BLS_SAVE_ROW | MAPPED | page 0 SAVE (COMMIT) |
| 261 | `VSSL_MFSTS` | BLOCK | VSSL_MFSTS (Form, key ROWID, query only) | 2130 | – | MAPPED | header, WHERE NVL(:PARAMETER.P_MFST_*), ORDER BY MFST_DT DESC, MFST_NBR DESC; no DML |
| 262 | `VSSL_MFSTS.PORT_CD` | ITEM | P2130_PORT_CD | 2130 | – | MAPPED |  |
| 263 | `VSSL_MFSTS.PORT_NAME` | ITEM | P2130_PORT_NAME | 2130 | – | MAPPED |  |
| 264 | `VSSL_MFSTS.MFST_TYPE` | ITEM | P2130_MFST_TYPE | 2130 | – | MAPPED |  |
| 265 | `VSSL_MFSTS.MFST_NBR` | ITEM | P2130_MFST_NBR | 2130 | – | MAPPED |  |
| 266 | `VSSL_MFSTS.VSSL_BLS_LOV_BUT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 267 | `VSSL_MFSTS.MFST_DT` | ITEM | P2130_MFST_DT | 2130 | – | MAPPED |  |
| 268 | `VSSL_MFSTS.MFST_STG_CD` | ITEM | P2130_MFST_STG_CD | 2130 | – | MAPPED |  |
| 269 | `VSSL_MFSTS.SHIP_CD2` | ITEM | P2130_SHIP_CD2 | 2130 | – | MAPPED |  |
| 270 | `VSSL_MFSTS.VSSL_ARBC_NAME2` | ITEM | P2130_VSSL_ARBC_NAME2 | 2130 | – | MAPPED |  |
| 271 | `VSSL_MFSTS.SHPG_AGNT_NBR2` | ITEM | P2130_SHPG_AGNT_NBR2 | 2130 | – | MAPPED |  |
| 272 | `VSSL_MFSTS.AGNT_ARBC_NAME` | ITEM | P2130_AGNT_ARBC_NAME | 2130 | – | MAPPED |  |
| 273 | `VSSL_MFSTS.VYG_NBR` | ITEM | P2130_VYG_NBR | 2130 | – | MAPPED |  |
| 274 | `VSSL_MFSTS.ARRVL_DT` | ITEM | P2130_ARRVL_DT | 2130 | – | MAPPED |  |
| 275 | `VSSL_MFSTS.UNLD_DT` | ITEM | P2130_UNLD_DT | 2130 | – | MAPPED |  |
| 276 | `VSSL_MFSTS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120) |
| 277 | `VSSL_MFSTS.POST-QUERY` | TRIGGER | POST-QUERY | 2130 | SPSS2130.POST_QUERY | MAPPED | ship / agent / port names |
| 278 | `VSSL_MFSTS.PRE-QUERY` | TRIGGER | EXECUTE-QUERY | 2130 | SPSS2130.PRE_QUERY | MAPPED | EXEC_QRY_NOW globals; MFST_TYPE 1 replaced by the menu type (user decision 2026-11-30); CGFK$DEFAULT_WHERE QBE of names -> search text of 213001 |
| 280 | `VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | WHEN-CREATE-RECORD | 2130 | SPSS2130.WHEN_CREATE_RECORD | MAPPED | PORT_CD := P_CURR_PORT_CD + PORT_NAME |
| 282 | `VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM` | TRIGGER | PORT_CD VALIDATION + DA PORT_CD WHEN-VALIDATE-ITEM | 2130 | SPSS2130.PORT_CD_VALIDATION / PORT_CD_WHEN_VALIDATE_ITEM | MAPPED | 18-200; CGUV$ / ship checks of a new manifest not converted (query only) |
| 284 | `VSSL_MFSTS.MFST_NBR.KEY-LISTVAL` | TRIGGER | SPSS2130_SEARCH (213001) | 213001 | – | MAPPED | CALL_MFSTS_LOV = page 0 SEARCH |
| 285 | `VSSL_MFSTS.MFST_NBR.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | CGUV$CHK_VM_UK warning of a new manifest (query-only header) |
| 286 | `VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM` | TRIGGER | MFST_NBR WHEN-VALIDATE-ITEM | 2130 | SPSS2130.MFST_NBR_WHEN_VALIDATE_ITEM | MAPPED | 0 -> 18-570, 1 -> Submit EXECUTE_QUERY, > 1 -> search 213001 |
| 287 | `VSSL_MFSTS.VSSL_BLS_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | SPSS2130_SEARCH (213001) | 213001 | – | MAPPED | page 0 SEARCH |
| 290 | `VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check + CGUV$ of an entered date: MFST_DT is display only |
| 299 | `VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item not entrable |
| 302 | `VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item not entrable |
| 303 | `VSSL_BLS` | BLOCK | VSSL_BLS (editable IG, u) | 2130 | SPSS2130.VSSL_BLS_SAVE_ROW | MAPPED | 7 rows, ORDER BY BL_SEQ (column sort), CGBS$ detail of VSSL_MFSTS |
| 304 | `VSSL_BLS.PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 305 | `VSSL_BLS.MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 306 | `VSSL_BLS.MFST_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 307 | `VSSL_BLS.BL_SEQ` | ITEM | VSSL_BLS column BL_SEQ | 2130 | – | MAPPED |  |
| 308 | `VSSL_BLS.BL_NBR` | ITEM | VSSL_BLS column BL_NBR | 2130 | – | MAPPED |  |
| 309 | `VSSL_BLS.SHPG_AGNT_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 310 | `VSSL_BLS.OWNER_NBR2` | ITEM | VSSL_BLS column OWNER_NBR2 | 2130 | – | MAPPED |  |
| 311 | `VSSL_BLS.VB_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 312 | `VSSL_BLS.STRG_LOC_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 313 | `VSSL_BLS.STRG_LOC_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 314 | `VSSL_BLS.OWNER_NAME` | ITEM | VSSL_BLS column OWNER_NAME | 2130 | – | MAPPED |  |
| 315 | `VSSL_BLS.BL_SHPMT_GNRL_DESC` | ITEM | VSSL_BLS column BL_SHPMT_GNRL_DESC | 2130 | – | MAPPED |  |
| 316 | `VSSL_BLS.BL_TOT_ITEMS` | ITEM | VSSL_BLS column BL_TOT_ITEMS | 2130 | – | MAPPED |  |
| 317 | `VSSL_BLS.BL_CNTNRS_QTY` | ITEM | VSSL_BLS column BL_CNTNRS_QTY | 2130 | – | MAPPED |  |
| 318 | `VSSL_BLS.BL_TOT_KG_WGT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 319 | `VSSL_BLS.SHPMT_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 320 | `VSSL_BLS.SHPMT_TYPE_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 321 | `VSSL_BLS.BL_STA_CD` | ITEM | VSSL_BLS column BL_STA_CD | 2130 | – | MAPPED |  |
| 322 | `VSSL_BLS.MFST_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 323 | `VSSL_BLS.BL_UNLD_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 324 | `VSSL_BLS.OPERATION_YARD_IN` | ITEM | VSSL_BLS column OPERATION_YARD_IN | 2130 | – | MAPPED |  |
| 325 | `VSSL_BLS.POST-QUERY` | TRIGGER | VSSL_BLS grid SQL (outer join BL_OWNERS) | 2130 | – | MAPPED | OWNER_NAME |
| 326 | `VSSL_BLS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120) |
| 339 | `VSSL_BLS.OPERATION_YARD_IN.WHEN-VALIDATE-ITEM` | TRIGGER | VSSL_BLS OPERATION_YARD_IN VALIDATION | 2130 | SPSS2130.OPERATION_YARD_IN_VALIDATION | MAPPED | body commented out in Forms; format mask check |
| 342 | `BL_ITEMS` | BLOCK | BL_ITEMS (read-only IG) | 2130 | – | MAPPED | VSSL_BL_ITEMS of the selected BL (P2130_BL_SEQ), ORDER BY ITEM_SEQ (column sort) |
| 343 | `BL_ITEMS.PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 344 | `BL_ITEMS.MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 345 | `BL_ITEMS.MFST_TYPE2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 346 | `BL_ITEMS.MFST_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 347 | `BL_ITEMS.MFST_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 348 | `BL_ITEMS.BL_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 349 | `BL_ITEMS.ITEM_SEQ` | ITEM | BL_ITEMS column ITEM_SEQ | 2130 | – | MAPPED |  |
| 350 | `BL_ITEMS.ITEM_MARK` | ITEM | BL_ITEMS column ITEM_MARK | 2130 | – | MAPPED |  |
| 351 | `BL_ITEMS.ACTL_QTY` | ITEM | BL_ITEMS column ACTL_QTY | 2130 | – | MAPPED |  |
| 352 | `BL_ITEMS.PKG_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 353 | `BL_ITEMS.L_PT_PKG_TYPE_DESC` | ITEM | BL_ITEMS column L_PT_PKG_TYPE_DESC | 2130 | – | MAPPED |  |
| 354 | `BL_ITEMS.ACTL_WGT` | ITEM | BL_ITEMS column ACTL_WGT | 2130 | – | MAPPED |  |
| 355 | `BL_ITEMS.CNTNR_SEQ` | ITEM | BL_ITEMS column CNTNR_SEQ | 2130 | – | MAPPED |  |
| 356 | `BL_ITEMS.L_VC_CNTNR_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 357 | `BL_ITEMS.L_VC_CNTNR_MRK` | ITEM | BL_ITEMS column L_VC_CNTNR_MRK | 2130 | – | MAPPED |  |
| 358 | `BL_ITEMS.L_CNTT_CNTNR_TYPE` | ITEM | BL_ITEMS column L_CNTT_CNTNR_TYPE | 2130 | – | MAPPED |  |
| 359 | `BL_ITEMS.POST-QUERY` | TRIGGER | BL_ITEMS grid SQL (outer join VSSL_CNTNRS, CNTNR_TYPES) | 2130 | – | MAPPED | container mark / type; unit from PKG_TYPES (user decision 2026-11-30) |
| 360 | `BL_ITEMS.PRE-QUERY` | TRIGGER | BL_ITEMS grid search | 2130 | – | MAPPED | QBE on CNTNR_MRK / PKG_TYPE_DESC -> IG search |
| 361 | `BL_ITEMS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120) |
| 367 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS ENTRY / WHEN-CREATE-RECORD | 2130 | SPSS2130.PARAMETERS_ENTRY / WHEN_CREATE_RECORD | MAPPED | caller parameters -> EXECUTE_QUERY; MFST_TYPE := NVL(P_MFST_TYPE, 1); NIB frame code = f345 |
| 370 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120) |
| 373 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 2130 | SPSS2130.PRE_DELETE | MAPPED | page 0 DELETE refused (query only) |
| 374 | `FORM.KEY-F5` | TRIGGER | VSSL_BLS - Save Interactive Grid Data | 2130 | SPSS2130.VSSL_BLS_SAVE_ROW | MAPPED | page 0 SAVE |
| 386 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | SPSS2130.ADJ_FUNS | MAPPED | side menu + ADJ_FUNS |
| 390 | `FORM.ON-CLEAR-DETAILS` | TRIGGER | VSSL_BLS SELECTION CHANGE | 2130 | – | MAPPED | CGBS$.CLEAR_MASTER_DETAIL |
| 391 | `FORM.ON-POPULATE-DETAILS` | TRIGGER | VSSL_BLS SELECTION CHANGE | 2130 | – | MAPPED | CGBS$.QUERY_DETAILS -> refresh BL_ITEMS |
| 397 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 398 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 399 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 400 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 401 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCS (page 0 drawer) | 0 | SPSS2130.CALL_FUNCTION | MAPPED | TMPLT dispatch |
| 402 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 403 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 404 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 405 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 406 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 407 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 408 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 409 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 410 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 411 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 412 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_MFST_TYPES, LOV_MFST_STATUS, LOV_BL_STATUS | – | – | MAPPED | CG_REF_CODES lists (existing 203530 LOVs) |
| 413 | `CGFK$QRY_VSSL_MFSTS_VM_SHP_FK` | PROGRAM_UNIT | POST-QUERY | 2130 | SPSS2130.POST_QUERY | MAPPED |  |
| 414 | `CGFK$CHK_VSSL_MFSTS_VM_SHP_FK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 415 | `CG$SPSS2130_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 416 | `CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK` | PROGRAM_UNIT | POST-QUERY | 2130 | SPSS2130.POST_QUERY | MAPPED |  |
| 417 | `CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 418 | `CGFK$QRY_VSSL_MFSTS_VM_SDP_FK` | PROGRAM_UNIT | POST-QUERY | 2130 | SPSS2130.POST_QUERY | MAPPED |  |
| 419 | `CGFK$CHK_VSSL_MFSTS_VM_SDP_FK` | PROGRAM_UNIT | PORT_CD VALIDATION | 2130 | SPSS2130.PORT_CD_VALIDATION | MAPPED |  |
| 420 | `CGUV$CHK_VM_UK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 421 | `CGUV$CHK_VM_ARVL_UK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 422 | `CGFK$QRY_VSSL_BLS_VB_BO_FK` | PROGRAM_UNIT | VSSL_BLS grid SQL | 2130 | – | MAPPED | outer join BL_OWNERS |
| 423 | `CGFK$QRY_BL_ITEMS_VBI_VC_FK` | PROGRAM_UNIT | BL_ITEMS grid SQL | 2130 | – | MAPPED | outer join VSSL_CNTNRS |
| 424 | `CGFK$QRY_BL_ITEMS_VBI_PT_FK` | PROGRAM_UNIT | BL_ITEMS grid SQL | 2130 | – | MAPPED | outer join PKG_TYPES (never called in Forms; user decision 2026-11-30) |
| 425 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 426 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 427 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 428 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 429 | `EXEC_FUNS` | PROGRAM_UNIT | <code> EXECUTE-FUNCTION | 2130 | SPSS2130.CALL_FUNCTION | MAPPED | CD5 -> 9007, CD10 -> 9009, CD20 -> 9010, TRNFR_TO_LEFT -> Submit SAVE |
| 430 | `CALL_MFSTS_LOV` | PROGRAM_UNIT | SPSS2130_SEARCH (213001) | 213001 | – | MAPPED | LOV form LOV_VSSL_MFSTS |
| 431 | `CALL_BL_ITEMS_LOV` | PROGRAM_UNIT | LOV_VSSL_BL_ITEMS (9009) | 9009 | SPSS2130.CALL_FUNCTION | MAPPED |  |
| 432 | `CALL_BL_DLVRY_LOV` | PROGRAM_UNIT | LOV_BL_DLVRY (9010) | 9010 | SPSS2130.CALL_FUNCTION | MAPPED |  |
| 433 | `CALL_BL_CNTNRS_LOV` | PROGRAM_UNIT | LOV_BL_CNTNRS (9007, SPSS2120) | 9007 | SPSS2130.CALL_FUNCTION | MAPPED |  |
| 434 | `ADJ_FUNS` | PROGRAM_UNIT | ADJ_FUNS | 2130 | SPSS2130.ADJ_FUNS | MAPPED | P2130_ADJ_FUNS + BL check in CALL_FUNCTION |
| 435 | `CGDV$BL_ITEMS_MFST_TYPE` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 436 | `CGDV$VSSL_BLS_SHPMT_TYPE_CD` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 437 | `CGDV$VSSL_BLS_STRG_LOC_CD` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 438 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 439 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 440 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 441 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 442 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 443 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 444 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 445 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 446 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 447 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 448 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 449 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 450 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 451 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 452 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 453 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 454 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 455 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 456 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 457 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 458 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 459 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 460 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 461 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | application item of 203530 |
| 462 | `P_MODULE_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 463 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 464 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 465 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 466 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 467 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 468 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 469 | `P_MFST_PORT_CD` | PARAMETER | P_MFST_PORT_CD | – | – | MAPPED | application item of 203530 |
| 470 | `P_MFST_TYPE` | PARAMETER | P_MFST_TYPE | – | – | MAPPED | application item of 203530 |
| 471 | `P_MFST_NBR` | PARAMETER | P_MFST_NBR | – | – | MAPPED | application item of 203530 |
| 472 | `P_MFST_DT` | PARAMETER | P_MFST_DT | – | – | MAPPED | application item of 203530 |

Totals: 472 objects - DROPPED 398, MAPPED 74 (frame items / triggers / guards are listed only in registry/SPSS2130_registry.sql).
