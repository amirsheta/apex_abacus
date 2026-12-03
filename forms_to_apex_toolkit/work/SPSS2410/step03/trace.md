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
