| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | TRNF_LTRS_HERO | 2220 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 245 | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | TRIGGER | PRE-UPDATE | 2220 | SPSS2220.PRE_UPDATE | MAPPED | page 0 SAVE (COMMIT: nothing to save) |
| 261 | `TRNF_LTRS` | BLOCK | TRNF_LTRS (Form on SHPMTS_TRNFR_LETRS, key ROWID, query only) | 2220 | – | MAPPED | voyage header, ORDER BY VYG_DT DESC, VYG_NBR DESC -> search page 222001; no DML |
| 262 | `TRNF_LTRS.L_STL_SRCE_PORT_CD` | ITEM | P2220_L_STL_SRCE_PORT_CD | 2220 | – | MAPPED |  |
| 263 | `TRNF_LTRS.L_STL_SRCE_PORT_CD2` | ITEM | P2220_L_STL_SRCE_PORT_CD (Popup LOV button) | 2220 | – | MAPPED |  |
| 264 | `TRNF_LTRS.PORT_NAME` | ITEM | P2220_PORT_NAME | 2220 | – | MAPPED |  |
| 265 | `TRNF_LTRS.L_STL_VYG_NBR` | ITEM | P2220_L_STL_VYG_NBR | 2220 | – | MAPPED |  |
| 266 | `TRNF_LTRS.VYG_NBR_LOV` | ITEM | page 0 SEARCH (page 222001) | 2220 | – | MAPPED |  |
| 267 | `TRNF_LTRS.L_STL_VYG_DT` | ITEM | P2220_L_STL_VYG_DT | 2220 | – | MAPPED |  |
| 268 | `TRNF_LTRS.L_STL_VYG_ARVL_DT` | ITEM | P2220_L_STL_VYG_ARVL_DT | 2220 | – | MAPPED |  |
| 269 | `TRNF_LTRS.L_STL_VYG_UNLD_DT` | ITEM | P2220_L_STL_VYG_UNLD_DT | 2220 | – | MAPPED |  |
| 270 | `TRNF_LTRS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts of DML (TV_SDP_FK ...) - no DML in this form |
| 271 | `TRNF_LTRS.POST-QUERY` | TRIGGER | POST-QUERY | 2220 | SPSS2220.POST_QUERY | MAPPED | port name |
| 272 | `TRNF_LTRS.PRE-QUERY` | TRIGGER | EXECUTE-QUERY | 2220 | SPSS2220.PRE_QUERY | MAPPED | EXEC_QRY_NOW globals; CGFK$DEFAULT_WHERE QBE of PORT_NAME -> search text of 222001 |
| 274 | `TRNF_LTRS.L_STL_SRCE_PORT_CD.KEY-LISTVAL` | TRIGGER | P2220_L_STL_SRCE_PORT_CD (Popup LOV LOV_SD_PORTS) | 2220 | – | MAPPED | CALL_PORT_LOV = PORTS_LOV |
| 275 | `TRNF_LTRS.L_STL_SRCE_PORT_CD.WHEN-VALIDATE-ITEM` | TRIGGER | L_STL_SRCE_PORT_CD VALIDATION + DA L_STL_SRCE_PORT_CD WHEN-VALIDATE-ITEM | 2220 | SPSS2220.L_STL_SRCE_PORT_CD_VALIDATION / SRCE_PORT_CD_VALIDATE_ITEM | MAPPED | 18-200 + PORT_NAME |
| 276 | `TRNF_LTRS.L_STL_SRCE_PORT_CD2.WHEN-BUTTON-PRESSED` | TRIGGER | P2220_L_STL_SRCE_PORT_CD (Popup LOV button) | 2220 | – | MAPPED | do_key(LIST_VALUES) |
| 278 | `TRNF_LTRS.L_STL_VYG_NBR.KEY-LISTVAL` | TRIGGER | SPSS2220_SEARCH (222001) | 222001 | – | MAPPED | CALL_VYG_LOV = page 0 SEARCH |
| 279 | `TRNF_LTRS.L_STL_VYG_NBR.KEY-NEXT-ITEM` | TRIGGER | L_STL_VYG_NBR KEY-NEXT-ITEM | 2220 | SPSS2220.L_STL_VYG_NBR_KEY_NEXT_ITEM | MAPPED | 0 -> 18-550, 1 -> Submit EXECUTE_QUERY, > 1 -> search 222001 |
| 280 | `TRNF_LTRS.VYG_NBR_LOV.WHEN-BUTTON-PRESSED` | TRIGGER | SPSS2220_SEARCH (222001) | 222001 | – | MAPPED | page 0 SEARCH |
| 281 | `TRNF_LTRS.L_STL_VYG_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check of an entered date: item not entrable |
| 282 | `TRNF_LTRS.L_STL_VYG_ARVL_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item not entrable |
| 283 | `TRNF_LTRS.L_STL_VYG_UNLD_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item not entrable |
| 284 | `TRNFR_MFSTS` | BLOCK | TRNFR_MFSTS (read-only IG) | 2220 | – | MAPPED | 5 rows, ORDER BY VYG_MFST_NBR (column sort), CGBS$ detail of TRNF_LTRS, VSSL_MFST_TYPE = 1 |
| 285 | `TRNFR_MFSTS.SRCE_PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 286 | `TRNFR_MFSTS.VYG_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 287 | `TRNFR_MFSTS.VYG_NBR2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 288 | `TRNFR_MFSTS.VYG_MFST_NBR` | ITEM | TRNFR_MFSTS column VYG_MFST_NBR | 2220 | – | MAPPED |  |
| 289 | `TRNFR_MFSTS.VYG_MFST_DT` | ITEM | TRNFR_MFSTS column VYG_MFST_DT | 2220 | – | MAPPED |  |
| 290 | `TRNFR_MFSTS.VSSL_MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 291 | `TRNFR_MFSTS.VSSL_MFST_NBR` | ITEM | TRNFR_MFSTS column VSSL_MFST_NBR | 2220 | – | MAPPED |  |
| 292 | `TRNFR_MFSTS.VSSL_MFST_DT` | ITEM | TRNFR_MFSTS column VSSL_MFST_DT | 2220 | – | MAPPED |  |
| 293 | `TRNFR_MFSTS.SHIP_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 294 | `TRNFR_MFSTS.VSSL_ARBC_NAME2` | ITEM | TRNFR_MFSTS column VSSL_ARBC_NAME2 | 2220 | – | MAPPED |  |
| 295 | `TRNFR_MFSTS.VYG_NBR` | ITEM | TRNFR_MFSTS column VYG_NBR | 2220 | – | MAPPED |  |
| 296 | `TRNFR_MFSTS.SHPG_AGNT_NBR2` | ITEM | TRNFR_MFSTS column SHPG_AGNT_NBR2 | 2220 | – | MAPPED |  |
| 297 | `TRNFR_MFSTS.AGNT_ARBC_NAME` | ITEM | TRNFR_MFSTS column AGNT_ARBC_NAME | 2220 | – | MAPPED |  |
| 298 | `TRNFR_MFSTS.UNLD_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 299 | `TRNFR_MFSTS.POST-QUERY` | TRIGGER | TRNFR_MFSTS grid SQL (outer join VSSL_MFSTS, SHIPS, SHPG_AGNTS) | 2220 | – | MAPPED | ship / agent names |
| 300 | `TRNFR_MFSTS.PRE-QUERY` | TRIGGER | TRNFR_MFSTS grid SQL (VSSL_MFST_TYPE = 1) | 2220 | – | MAPPED | QBE on SHPG_AGNT_NBR2 -> IG search |
| 301 | `TRNFR_MFSTS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts of DML (TV_SDP_FK ...) - no DML in this form |
| 306 | `TRNFR_MFSTS.VYG_MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item not entrable |
| 310 | `TRNFR_MFSTS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item not entrable |
| 316 | `TRNFR_ITEMS` | BLOCK | TRNFR_ITEMS (read-only IG) | 2220 | – | MAPPED | items of the selected manifest (P2220_TRNFR_MFSTS_ROW_ID), ORDER BY BL_SEQ (column sort) |
| 317 | `TRNFR_ITEMS.PRCSD_ITEM_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 318 | `TRNFR_ITEMS.BL_SEQ` | ITEM | TRNFR_ITEMS column BL_SEQ | 2220 | – | MAPPED |  |
| 319 | `TRNFR_ITEMS.BL_NBR` | ITEM | TRNFR_ITEMS column BL_NBR | 2220 | – | MAPPED |  |
| 320 | `TRNFR_ITEMS.L_VC_CNTNR_MRK` | ITEM | TRNFR_ITEMS column L_VC_CNTNR_MRK | 2220 | – | MAPPED |  |
| 321 | `TRNFR_ITEMS.L_VBI_ITEM_GDS_DESC` | ITEM | TRNFR_ITEMS column L_VBI_ITEM_GDS_DESC | 2220 | – | MAPPED |  |
| 322 | `TRNFR_ITEMS.L_VBI_GDS_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 323 | `TRNFR_ITEMS.L_VBI_PKG_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 324 | `TRNFR_ITEMS.L_VBI_CNTNR_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 325 | `TRNFR_ITEMS.L_VBI_ITEM_MARK` | ITEM | TRNFR_ITEMS column L_VBI_ITEM_MARK | 2220 | – | MAPPED |  |
| 326 | `TRNFR_ITEMS.SRCE_PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 327 | `TRNFR_ITEMS.MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 328 | `TRNFR_ITEMS.VYG_MFST_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 329 | `TRNFR_ITEMS.VYG_MFST_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 330 | `TRNFR_ITEMS.VSSL_MFST_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 331 | `TRNFR_ITEMS.VSSL_MFST_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 332 | `TRNFR_ITEMS.BL_ITEM_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 333 | `TRNFR_ITEMS.STRG_LOC_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 334 | `TRNFR_ITEMS.VB_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 335 | `TRNFR_ITEMS.VB_BL_CNTNRS_QTY` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 336 | `TRNFR_ITEMS.OWNER_NBR2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 337 | `TRNFR_ITEMS.OWNER_NAME` | ITEM | TRNFR_ITEMS column OWNER_NAME | 2220 | – | MAPPED |  |
| 338 | `TRNFR_ITEMS.SHPG_AGNT_NBR` | ITEM | TRNFR_ITEMS column SHPG_AGNT_NBR | 2220 | – | MAPPED |  |
| 339 | `TRNFR_ITEMS.POST-QUERY` | TRIGGER | TRNFR_ITEMS grid SQL (outer join VSSL_BL_ITEMS, VSSL_CNTNRS, VSSL_BLS, BL_OWNERS) | 2220 | – | MAPPED | DUPLICATE_TIMER (NIB) not converted |
| 340 | `TRNFR_ITEMS.PRE-QUERY` | TRIGGER | TRNFR_ITEMS grid search | 2220 | – | MAPPED | QBE on ITEM_GDS_DESC -> IG search |
| 341 | `TRNFR_ITEMS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts of DML (TV_SDP_FK ...) - no DML in this form |
| 353 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | WHEN-CREATE-RECORD | 2220 | SPSS2220.WHEN_CREATE_RECORD | MAPPED | globals reset (not needed in APEX); NIB frame code = f345 |
| 356 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts of DML (TV_SDP_FK ...) - no DML in this form |
| 359 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 2220 | SPSS2220.PRE_DELETE | MAPPED | page 0 DELETE refused (query only) |
| 360 | `FORM.KEY-F5` | TRIGGER | PRE-UPDATE | 2220 | SPSS2220.PRE_UPDATE | MAPPED | page 0 SAVE: nothing to save |
| 372 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | SPSS2220.ADJ_FUNS | MAPPED | side menu + ADJ_FUNS |
| 376 | `FORM.ON-CLEAR-DETAILS` | TRIGGER | TRNFR_MFSTS SELECTION CHANGE | 2220 | – | MAPPED | CGBS$.CLEAR_MASTER_DETAIL |
| 377 | `FORM.ON-POPULATE-DETAILS` | TRIGGER | TRNFR_MFSTS SELECTION CHANGE | 2220 | – | MAPPED | CGBS$.QUERY_DETAILS -> refresh TRNFR_ITEMS |
| 384 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 385 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 386 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 387 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 388 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCS (page 0 drawer) | 0 | SPSS2220.CALL_FUNCTION | MAPPED | TMPLT dispatch |
| 389 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 390 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 391 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 392 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 393 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 394 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 395 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 396 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 397 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 398 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 399 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | – | – | – | DROPPED | lists of hidden items VSSL_MFST_TYPE / VB_TYPE |
| 400 | `CGFK$QRY_TRNF_LTRS_TV_SDP_FK` | PROGRAM_UNIT | POST-QUERY | 2220 | SPSS2220.POST_QUERY | MAPPED |  |
| 401 | `CGFK$CHK_TRNF_LTRS_TV_SDP_FK` | PROGRAM_UNIT | L_STL_SRCE_PORT_CD VALIDATION | 2220 | SPSS2220.L_STL_SRCE_PORT_CD_VALIDATION | MAPPED |  |
| 402 | `CG$SPSS2220_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 403 | `CGFK$QRY_TRNFR_MFSTS_TVM_VM_FK` | PROGRAM_UNIT | TRNFR_MFSTS grid SQL | 2220 | – | MAPPED | outer joins |
| 404 | `CGFK$QRY_TRNFR_ITEMS_STI_VBI_F` | PROGRAM_UNIT | TRNFR_ITEMS grid SQL | 2220 | – | MAPPED | outer joins |
| 405 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 406 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 407 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 408 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 409 | `EXEC_FUNS` | PROGRAM_UNIT | <code> EXECUTE-FUNCTION | 2220 | SPSS2220.CALL_FUNCTION | MAPPED | CD5 -> 9007, CD10 -> 9009, CD20 -> 9010, TRNFR_TO_LEFT -> Submit SAVE |
| 410 | `CALL_BL_ITEMS_LOV` | PROGRAM_UNIT | LOV_VSSL_BL_ITEMS (9009, SPSS2220) | 9009 | SPSS2220.CALL_FUNCTION | MAPPED |  |
| 411 | `CALL_BL_DLVRY_LOV` | PROGRAM_UNIT | LOV_BL_DLVRY (9010, SPSS2220) | 9010 | SPSS2220.CALL_FUNCTION | MAPPED |  |
| 412 | `CALL_BL_CNTNRS_LOV` | PROGRAM_UNIT | LOV_BL_CNTNRS (9007, SPSS2120) | 9007 | SPSS2220.CALL_FUNCTION | MAPPED |  |
| 413 | `ADJ_FUNS` | PROGRAM_UNIT | ADJ_FUNS | 2220 | SPSS2220.ADJ_FUNS | MAPPED | P2220_ADJ_FUNS + BL / container check in CALL_FUNCTION |
| 414 | `CALL_VYG_LOV` | PROGRAM_UNIT | SPSS2220_SEARCH (222001) | 222001 | – | MAPPED | LOV form LOV_SEA_TRNFR_VYGS (block TRNFR_VYGS) |
| 415 | `CALL_PORT_LOV` | PROGRAM_UNIT | LOV_SD_PORTS | 2220 | – | MAPPED | LOV form PORTS_LOV -> Popup LOV |
| 416 | `CGDV$TRNFR_ITEMS_MFST_TYPE` | LOV | – | – | – | DROPPED | Designer LOV: Popup LOV LOV_SD_PORTS / grids are query only |
| 417 | `CGFK$TRNFR_ITEMS_L_VBI_ITEM_GD` | LOV | – | – | – | DROPPED | Designer LOV: Popup LOV LOV_SD_PORTS / grids are query only |
| 418 | `CGFK$TRNFR_MFSTS_VYG_NBR` | LOV | – | – | – | DROPPED | Designer LOV: Popup LOV LOV_SD_PORTS / grids are query only |
| 419 | `CGFK$TRNF_LTRS_L_STL_SRCE_PORT` | LOV | – | – | – | DROPPED | Designer LOV: Popup LOV LOV_SD_PORTS / grids are query only |
| 420 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 421 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 422 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 423 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 424 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 425 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 426 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 427 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 428 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 429 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 430 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 431 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 432 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 433 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 434 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 435 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 436 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 437 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 438 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 439 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 440 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 441 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 442 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 443 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | application item of 203530 |
| 444 | `P_MODULE_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 445 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 446 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 447 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 448 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 449 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 450 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 450 objects - DROPPED 389, MAPPED 61 (frame items / triggers / guards are listed only in registry/SPSS2220_registry.sql).
