| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | VSSL_MFSTS_HERO | 3130 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 245 | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | TRIGGER | VSSL_BLS - Save Interactive Grid Data | 3130 | SPSS3130.VSSL_BLS_SAVE_ROW | MAPPED | page 0 SAVE (COMMIT) |
| 261 | `VSSL_MFSTS` | BLOCK | VSSL_MFSTS (Form, key ROWID, query only) | 3130 | – | MAPPED | header, WHERE NVL(:PARAMETER.P_MFST_*), ORDER BY MFST_DT DESC, MFST_NBR DESC; no DML |
| 262 | `VSSL_MFSTS.PORT_CD` | ITEM | P3130_PORT_CD | 3130 | – | MAPPED |  |
| 263 | `VSSL_MFSTS.PORT_NAME` | ITEM | P3130_PORT_NAME | 3130 | – | MAPPED |  |
| 264 | `VSSL_MFSTS.MFST_TYPE` | ITEM | P3130_MFST_TYPE | 3130 | – | MAPPED |  |
| 265 | `VSSL_MFSTS.MFST_NBR` | ITEM | P3130_MFST_NBR | 3130 | – | MAPPED |  |
| 266 | `VSSL_MFSTS.VSSL_BLS_LOV_BUT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 267 | `VSSL_MFSTS.MFST_DT` | ITEM | P3130_MFST_DT | 3130 | – | MAPPED |  |
| 268 | `VSSL_MFSTS.MFST_STG_CD` | ITEM | P3130_MFST_STG_CD | 3130 | – | MAPPED |  |
| 269 | `VSSL_MFSTS.SHIP_CD2` | ITEM | P3130_SHIP_CD2 | 3130 | – | MAPPED |  |
| 270 | `VSSL_MFSTS.VSSL_ARBC_NAME2` | ITEM | P3130_VSSL_ARBC_NAME2 | 3130 | – | MAPPED |  |
| 271 | `VSSL_MFSTS.SHPG_AGNT_NBR2` | ITEM | P3130_SHPG_AGNT_NBR2 | 3130 | – | MAPPED |  |
| 272 | `VSSL_MFSTS.AGNT_ARBC_NAME` | ITEM | P3130_AGNT_ARBC_NAME | 3130 | – | MAPPED |  |
| 273 | `VSSL_MFSTS.VYG_NBR` | ITEM | P3130_VYG_NBR | 3130 | – | MAPPED |  |
| 274 | `VSSL_MFSTS.ARRVL_DT` | ITEM | P3130_ARRVL_DT | 3130 | – | MAPPED |  |
| 275 | `VSSL_MFSTS.UNLD_DT` | ITEM | P3130_UNLD_DT | 3130 | – | MAPPED |  |
| 276 | `VSSL_MFSTS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120) |
| 277 | `VSSL_MFSTS.POST-QUERY` | TRIGGER | POST-QUERY | 3130 | SPSS3130.POST_QUERY | MAPPED | ship / agent / port names |
| 278 | `VSSL_MFSTS.PRE-QUERY` | TRIGGER | EXECUTE-QUERY | 3130 | SPSS3130.PRE_QUERY | MAPPED | EXEC_QRY_NOW globals; MFST_TYPE := 2; CGFK$DEFAULT_WHERE QBE of names -> search text of 313001 |
| 280 | `VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | WHEN-CREATE-RECORD | 3130 | SPSS3130.WHEN_CREATE_RECORD | MAPPED | PORT_CD := P_CURR_PORT_CD + PORT_NAME |
| 282 | `VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM` | TRIGGER | PORT_CD VALIDATION + DA PORT_CD WHEN-VALIDATE-ITEM | 3130 | SPSS3130.PORT_CD_VALIDATION / PORT_CD_WHEN_VALIDATE_ITEM | MAPPED | 18-200; CGUV$ / ship checks of a new manifest not converted (query only) |
| 284 | `VSSL_MFSTS.MFST_NBR.KEY-LISTVAL` | TRIGGER | Popup LOV P3130_MFST_NBR + DA MFST_NBR KEY-NEXT-ITEM | 3130 | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED | CALL_MFSTS_LOV; :GLOBAL.MFST_DT = Additional Output -> EXECUTE_QUERY |
| 285 | `VSSL_MFSTS.MFST_NBR.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | CGUV$CHK_VM_UK warning of a new manifest (query-only header) |
| 286 | `VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM` | TRIGGER | MFST_NBR KEY-NEXT-ITEM (change of MFST_DT) | 3130 | – | MAPPED | Popup LOV without manual entry (a typed number opens the searched list); the chosen manifest -> Submit EXECUTE_QUERY (003: MFST_NBR_WHEN_VALIDATE_ITEM not called) |
| 287 | `VSSL_MFSTS.VSSL_BLS_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | Popup LOV P3130_MFST_NBR | 3130 | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED | button of the Popup LOV |
| 290 | `VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check + CGUV$ of an entered date: MFST_DT is display only |
| 299 | `VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item not entrable |
| 302 | `VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item not entrable |
| 303 | `VSSL_BLS` | BLOCK | VSSL_BLS (editable IG, u) | 3130 | SPSS3130.VSSL_BLS_SAVE_ROW | MAPPED | 4 rows, ORDER BY BL_SEQ (column sort), CGBS$ detail of VSSL_MFSTS; read only when P_QUERY_ONLY = 1 |
| 304 | `VSSL_BLS.PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 305 | `VSSL_BLS.MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 306 | `VSSL_BLS.MFST_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 307 | `VSSL_BLS.BL_SEQ` | ITEM | VSSL_BLS column BL_SEQ | 3130 | – | MAPPED |  |
| 308 | `VSSL_BLS.BL_NBR` | ITEM | VSSL_BLS column BL_NBR | 3130 | – | MAPPED |  |
| 309 | `VSSL_BLS.SHPG_AGNT_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 310 | `VSSL_BLS.OWNER_NBR2` | ITEM | VSSL_BLS column OWNER_NBR2 | 3130 | – | MAPPED |  |
| 311 | `VSSL_BLS.VB_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 312 | `VSSL_BLS.STRG_LOC_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 313 | `VSSL_BLS.STRG_LOC_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 314 | `VSSL_BLS.OWNER_NAME` | ITEM | VSSL_BLS column OWNER_NAME | 3130 | – | MAPPED |  |
| 315 | `VSSL_BLS.BL_SHPMT_GNRL_DESC` | ITEM | VSSL_BLS column BL_SHPMT_GNRL_DESC | 3130 | – | MAPPED |  |
| 316 | `VSSL_BLS.BL_TOT_ITEMS` | ITEM | VSSL_BLS column BL_TOT_ITEMS | 3130 | – | MAPPED |  |
| 317 | `VSSL_BLS.BL_CNTNRS_QTY` | ITEM | VSSL_BLS column BL_CNTNRS_QTY | 3130 | – | MAPPED |  |
| 318 | `VSSL_BLS.BL_TOT_KG_WGT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 319 | `VSSL_BLS.SHPMT_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 320 | `VSSL_BLS.SHPMT_TYPE_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 321 | `VSSL_BLS.BL_STA_CD` | ITEM | VSSL_BLS column BL_STA_CD | 3130 | – | MAPPED |  |
| 322 | `VSSL_BLS.MFST_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 323 | `VSSL_BLS.BL_UNLD_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 324 | `VSSL_BLS.POST-QUERY` | TRIGGER | VSSL_BLS grid SQL (outer join BL_OWNERS) | 3130 | – | MAPPED | OWNER_NAME |
| 325 | `VSSL_BLS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120) |
| 338 | `BL_ITEMS` | BLOCK | BL_ITEMS (read-only IG) | 3130 | – | MAPPED | VSSL_BL_ITEMS of the selected BL (P3130_BL_SEQ), ORDER BY ITEM_SEQ (column sort) |
| 339 | `BL_ITEMS.PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 340 | `BL_ITEMS.MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 341 | `BL_ITEMS.MFST_TYPE2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 342 | `BL_ITEMS.MFST_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 343 | `BL_ITEMS.MFST_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 344 | `BL_ITEMS.BL_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 345 | `BL_ITEMS.ITEM_SEQ` | ITEM | BL_ITEMS column ITEM_SEQ | 3130 | – | MAPPED |  |
| 346 | `BL_ITEMS.ITEM_MARK` | ITEM | BL_ITEMS column ITEM_MARK | 3130 | – | MAPPED |  |
| 347 | `BL_ITEMS.ACTL_QTY` | ITEM | BL_ITEMS column ACTL_QTY | 3130 | – | MAPPED |  |
| 348 | `BL_ITEMS.PKG_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 349 | `BL_ITEMS.L_PT_PKG_TYPE_DESC` | ITEM | BL_ITEMS column L_PT_PKG_TYPE_DESC | 3130 | – | MAPPED |  |
| 350 | `BL_ITEMS.ACTL_WGT` | ITEM | BL_ITEMS column ACTL_WGT | 3130 | – | MAPPED |  |
| 351 | `BL_ITEMS.CNTNR_SEQ` | ITEM | BL_ITEMS column CNTNR_SEQ | 3130 | – | MAPPED |  |
| 352 | `BL_ITEMS.L_VC_CNTNR_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 353 | `BL_ITEMS.L_VC_CNTNR_MRK` | ITEM | BL_ITEMS column L_VC_CNTNR_MRK | 3130 | – | MAPPED |  |
| 354 | `BL_ITEMS.L_CNTT_CNTNR_TYPE` | ITEM | BL_ITEMS column L_CNTT_CNTNR_TYPE | 3130 | – | MAPPED |  |
| 355 | `BL_ITEMS.POST-QUERY` | TRIGGER | BL_ITEMS grid SQL (outer join VSSL_CNTNRS, CNTNR_TYPES) | 3130 | – | MAPPED | container mark / type, unit from PKG_TYPES |
| 356 | `BL_ITEMS.PRE-QUERY` | TRIGGER | BL_ITEMS grid search | 3130 | – | MAPPED | QBE on CNTNR_MRK / PKG_TYPE_DESC -> IG search |
| 357 | `BL_ITEMS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120) |
| 360 | `ENTRS_SUM` | BLOCK | ENTRS_SUM (read-only IG) | 3130 | – | MAPPED | BL_ITEM_ENTRS_SUM_VW of the selected item (P3130_ITEM_SEQ), no ORDER BY |
| 361 | `ENTRS_SUM.PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 362 | `ENTRS_SUM.MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 363 | `ENTRS_SUM.MFST_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 364 | `ENTRS_SUM.MFST_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 365 | `ENTRS_SUM.BL_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 366 | `ENTRS_SUM.ITEM_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) / LOV button of a hidden item / key copied from the master |
| 367 | `ENTRS_SUM.ENTRY_DT` | ITEM | ENTRS_SUM column ENTRY_DT | 3130 | – | MAPPED |  |
| 368 | `ENTRS_SUM.QTY_SUM` | ITEM | ENTRS_SUM column QTY_SUM | 3130 | – | MAPPED |  |
| 369 | `ENTRS_SUM.WT_SUM` | ITEM | ENTRS_SUM column WT_SUM | 3130 | – | MAPPED |  |
| 370 | `ENTRS_SUM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120) |
| 374 | `ENTRS_SUM.ENTRY_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | Hijri check of a typed date: block ENTRS_SUM is query only |
| 377 | `FORM.PRE-FORM` | TRIGGER | P3130_P_QUERY_ONLY / P3130_P_BL_SEQ | 3130 | SPSS3130.IS_QUERY_ONLY | MAPPED | P_QUERY_ONLY = 1: grid columns read only, BLs limited to P_BL_SEQ, no functions; date format / help globals = f345 |
| 378 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS ENTRY / WHEN-CREATE-RECORD | 3130 | SPSS3130.PARAMETERS_ENTRY / WHEN_CREATE_RECORD | MAPPED | caller parameters -> EXECUTE_QUERY; MFST_TYPE 2 (block WHERE, D1); NIB frame code = f345 |
| 381 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120) |
| 384 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 3130 | SPSS3130.PRE_DELETE | MAPPED | page 0 DELETE refused (query only) |
| 385 | `FORM.KEY-F5` | TRIGGER | VSSL_BLS - Save Interactive Grid Data | 3130 | SPSS3130.VSSL_BLS_SAVE_ROW | MAPPED | page 0 SAVE |
| 397 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | SPSS3130.ADJ_FUNS | MAPPED | side menu + ADJ_FUNS |
| 401 | `FORM.ON-CLEAR-DETAILS` | TRIGGER | VSSL_BLS SELECTION CHANGE | 3130 | – | MAPPED | CGBS$.CLEAR_MASTER_DETAIL |
| 402 | `FORM.ON-POPULATE-DETAILS` | TRIGGER | VSSL_BLS / BL_ITEMS SELECTION CHANGE | 3130 | – | MAPPED | CGBS$.QUERY_DETAILS -> refresh BL_ITEMS / ENTRS_SUM |
| 408 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 409 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 410 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 411 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 412 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCS (page 0 drawer) | 0 | SPSS3130.CALL_FUNCTION | MAPPED | TMPLT dispatch |
| 413 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 414 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 415 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 416 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 417 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 418 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 419 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 420 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 421 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 422 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 423 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_MFST_TYPES, LOV_MFST_STATUS, LOV_BL_STATUS | – | – | MAPPED | CG_REF_CODES lists (existing 203530 LOVs) |
| 424 | `CGFK$QRY_VSSL_MFSTS_VM_SHP_FK` | PROGRAM_UNIT | POST-QUERY | 3130 | SPSS3130.POST_QUERY | MAPPED |  |
| 425 | `CGFK$CHK_VSSL_MFSTS_VM_SHP_FK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 426 | `CG$SPSS3130_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 427 | `CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK` | PROGRAM_UNIT | POST-QUERY | 3130 | SPSS3130.POST_QUERY | MAPPED |  |
| 428 | `CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 429 | `CGFK$QRY_VSSL_MFSTS_VM_SDP_FK` | PROGRAM_UNIT | POST-QUERY | 3130 | SPSS3130.POST_QUERY | MAPPED |  |
| 430 | `CGFK$CHK_VSSL_MFSTS_VM_SDP_FK` | PROGRAM_UNIT | PORT_CD VALIDATION | 3130 | SPSS3130.PORT_CD_VALIDATION | MAPPED |  |
| 431 | `CGUV$CHK_VM_UK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 432 | `CGUV$CHK_VM_ARVL_UK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 433 | `CGFK$QRY_VSSL_BLS_VB_BO_FK` | PROGRAM_UNIT | VSSL_BLS grid SQL | 3130 | – | MAPPED | outer join BL_OWNERS |
| 434 | `CGFK$QRY_BL_ITEMS_VBI_VC_FK` | PROGRAM_UNIT | BL_ITEMS grid SQL | 3130 | – | MAPPED | outer join VSSL_CNTNRS |
| 435 | `CGFK$QRY_BL_ITEMS_VBI_PT_FK` | PROGRAM_UNIT | BL_ITEMS grid SQL | 3130 | – | MAPPED | outer join PKG_TYPES |
| 436 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 437 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 438 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 439 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 440 | `EXEC_FUNS` | PROGRAM_UNIT | <code> EXECUTE-FUNCTION | 3130 | SPSS3130.CALL_FUNCTION | MAPPED | CD5 -> 9007, CD10 -> 9009, CD20 -> 9010, TRNFR_TO_LEFT -> Submit SAVE; P_QUERY_ONLY = 1 refused |
| 441 | `CALL_MFSTS_LOV` | PROGRAM_UNIT | SPSS3130_MANIFEST_NUMBERS (Popup LOV P3130_MFST_NBR + Additional Output); page 0 SEARCH 313001 | 3130 | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED | LOV form LOV_VSSL_MFSTS; R = number, cascading parent PORT_CD |
| 442 | `CALL_BL_ITEMS_LOV` | PROGRAM_UNIT | LOV_VSSL_BL_ITEMS (9009, SPSS2130) | 9009 | SPSS3130.CALL_FUNCTION | MAPPED |  |
| 443 | `CALL_BL_DLVRY_LOV` | PROGRAM_UNIT | LOV_BL_DLVRY (9010, SPSS2130) | 9010 | SPSS3130.CALL_FUNCTION | MAPPED |  |
| 444 | `CALL_BL_CNTNRS_LOV` | PROGRAM_UNIT | LOV_BL_CNTNRS (9007, SPSS2120) | 9007 | SPSS3130.CALL_FUNCTION | MAPPED |  |
| 445 | `ADJ_FUNS` | PROGRAM_UNIT | ADJ_FUNS | 3130 | SPSS3130.ADJ_FUNS | MAPPED | P3130_ADJ_FUNS + BL check in CALL_FUNCTION |
| 446 | `CGDV$BL_ITEMS_MFST_TYPE` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 447 | `CGDV$VSSL_BLS_SHPMT_TYPE_CD` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 448 | `CGDV$VSSL_BLS_STRG_LOC_CD` | LOV | – | – | – | DROPPED | LOV of a hidden item |
| 449 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 450 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 451 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 452 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 453 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 454 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 455 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 456 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 457 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 458 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 459 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 460 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 461 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 462 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 463 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 464 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 465 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 466 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 467 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 468 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 469 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 470 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 471 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 472 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | application item of 203530 |
| 473 | `P_MODULE_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 474 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 475 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 476 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 477 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 478 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 479 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 480 | `P_QUERY_ONLY` | PARAMETER | P3130_P_QUERY_ONLY | 3130 | – | MAPPED | page item set by the caller URL (FORM.PRE-FORM) |
| 481 | `P_MFST_PORT_CD` | PARAMETER | P_MFST_PORT_CD | – | – | MAPPED | application item of 203530 |
| 482 | `P_MFST_TYPE` | PARAMETER | – | – | – | DROPPED | default 2, block WHERE MFST_TYPE = 2 (D1) |
| 483 | `P_MFST_NBR` | PARAMETER | P_MFST_NBR | – | – | MAPPED | application item of 203530 |
| 484 | `P_MFST_DT` | PARAMETER | P_MFST_DT | – | – | MAPPED | application item of 203530 |
| 485 | `P_BL_SEQ` | PARAMETER | P3130_P_BL_SEQ | 3130 | – | MAPPED | page item set by the caller URL (FORM.PRE-FORM) |

Totals: 485 objects - DROPPED 407, MAPPED 78 (frame items / triggers / guards are listed only in registry/SPSS3130_registry.sql).
