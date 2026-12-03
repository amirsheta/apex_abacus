| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | BA_STRG_REQS_HERO | 4121 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 245 | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4121 | SPSS4121.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | page 0 SAVE (COMMIT) |
| 261 | `BA_STRG_REQS` | BLOCK | BA_STRG_REQS (Form on BA_STRG_REQS, key ROWID, fetch only) | 4121 | – | MAPPED | master, single record, query only; WHERE = caller parameters |
| 262 | `BA_STRG_REQS.PORT_CD` | ITEM | P4121_PORT_CD | 4121 | – | MAPPED |  |
| 263 | `BA_STRG_REQS.L_SDP_PORT_NAME` | ITEM | P4121_L_SDP_PORT_NAME | 4121 | – | MAPPED |  |
| 264 | `BA_STRG_REQS.L_SDP_PORT_NAME2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 265 | `BA_STRG_REQS.REQ_STA_CD` | ITEM | P4121_REQ_STA_CD | 4121 | – | MAPPED |  |
| 266 | `BA_STRG_REQS.STRG_REQ_NBR` | ITEM | P4121_STRG_REQ_NBR | 4121 | – | MAPPED |  |
| 267 | `BA_STRG_REQS.STRG_REQ_DT` | ITEM | P4121_STRG_REQ_DT | 4121 | – | MAPPED |  |
| 268 | `BA_STRG_REQS.GOODS_ORIGIN_CD` | ITEM | P4121_GOODS_ORIGIN_CD | 4121 | – | MAPPED |  |
| 269 | `BA_STRG_REQS.STRG_REQ_RMRKS` | ITEM | P4121_STRG_REQ_RMRKS | 4121 | – | MAPPED |  |
| 270 | `BA_STRG_REQS.TOT_CNTNRS_QTY` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 271 | `BA_STRG_REQS.STRG_DIRECTION_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 272 | `BA_STRG_REQS.OWNER_NAME` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 273 | `BA_STRG_REQS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 274 | `BA_STRG_REQS.POST-QUERY` | TRIGGER | POST-QUERY | 4121 | SPSS4121.POST_QUERY | MAPPED | port name |
| 280 | `BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL` | TRIGGER | – | – | – | DROPPED | LOV form LOV_BA_STRG_REQS: query fixed to the caller request (spec D2) |
| 281 | `BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | query-only block fixed to the caller request (spec D2) |
| 282 | `BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item never entered (Insert / Update Allowed = false) |
| 283 | `BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | query-only block fixed to the caller request (spec D2) |
| 285 | `BA_STRG_REQS.GOODS_ORIGIN_CD.POST-CHANGE` | TRIGGER | – | – | – | DROPPED | body commented out (NULL) |
| 288 | `BA_STRG_REQ_ITEMS` | BLOCK | BA_STRG_REQ_ITEMS (editable IG, update only) | 4121 | SPSS4121.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | ACTL_QTY / PKGS_QTY_BALC / ACTL_WGT / PKGS_WGT_BALC |
| 289 | `BA_STRG_REQ_ITEMS.PORT_CD` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK) | 4121 | – | MAPPED |  |
| 290 | `BA_STRG_REQ_ITEMS.STRG_REQ_NBR` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK) | 4121 | – | MAPPED |  |
| 291 | `BA_STRG_REQ_ITEMS.STRG_REQ_DT` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK) | 4121 | – | MAPPED |  |
| 292 | `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ` | ITEM | grid column STRD_ITEM_SEQ | 4121 | – | MAPPED |  |
| 293 | `BA_STRG_REQ_ITEMS.ACTL_QTY` | ITEM | grid column ACTL_QTY | 4121 | – | MAPPED |  |
| 294 | `BA_STRG_REQ_ITEMS.PKGS_QTY_BALC` | ITEM | grid column PKGS_QTY_BALC | 4121 | – | MAPPED |  |
| 295 | `BA_STRG_REQ_ITEMS.ACTL_WGT` | ITEM | grid column ACTL_WGT | 4121 | – | MAPPED |  |
| 296 | `BA_STRG_REQ_ITEMS.PKGS_WGT_BALC` | ITEM | grid column PKGS_WGT_BALC | 4121 | – | MAPPED |  |
| 297 | `BA_STRG_REQ_ITEMS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 299 | `CG$CTRL` | BLOCK | – | – | – | DROPPED | Designer canvas control block |
| 300 | `CG$CTRL.CG$PAGE_1_LIST` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 301 | `CG$CTRL.CG$WINDOWCGSO$WINDOW_1_PAGE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 302 | `CG$CTRL.CG$LAST_CANVAS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 306 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS ENTRY / PARAMETERS / HEADER TITLE | 4121 | SPSS4121.PARAMETERS_ENTRY | MAPPED | EXECUTE_QUERY with the parameters; GO_BLOCK items |
| 309 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 312 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 4121 | SPSS4121.PRE_DELETE | MAPPED | page 0 DELETE refused |
| 313 | `FORM.KEY-F5` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4121 | SPSS4121.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | page 0 SAVE (COMMIT) |
| 336 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 337 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 338 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 339 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 340 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCS (page 0 drawer) | 0 | – | MAPPED | TMPLT dispatch; EXEC_FUNS is NULL: no function of its own |
| 341 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 342 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 343 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 344 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 345 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 346 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 347 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 348 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 349 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 350 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 351 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS | – | LOV_APX.REFERENCE_CODES | MAPPED | reused (SPSS4120); STRG_DIRECTION_CD hidden |
| 352 | `CGFK$QRY_BA_STRG_REQS_BASR_SDP` | PROGRAM_UNIT | POST-QUERY | 4121 | SPSS4121.POST_QUERY | MAPPED |  |
| 353 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 354 | `CGLY$DISPLAY_CANVASES` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 355 | `CGLY$GET_RELATED_CANVASES` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 356 | `CGLY$RAISE_CANVAS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 357 | `CGLY$CANVAS_MANAGEMENT` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 358 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 359 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 360 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 361 | `EXEC_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL |
| 362 | `ADJ_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL (every module function stays enabled) |
| 363 | `SHOW_STG_REQ_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | not called; LOV form LOV_BA_STRG_REQS (spec D2) |
| 364 | `CGFK$BA_STRG_REQS_L_SDP_PORT_N` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 365 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 366 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 367 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 368 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 369 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 370 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 371 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 372 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 373 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 374 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 375 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 376 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 377 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 378 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 379 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 380 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 381 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 382 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 383 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 384 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 385 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 386 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 387 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 388 | `P_CURR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 389 | `P_MODULE_ID` | PARAMETER | P4121_MODULE_ID | 4121 | – | MAPPED | f345 session state |
| 390 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 391 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 392 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 393 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 394 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 395 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 396 | `P_STRG_REQ_RMRKS` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 397 | `P_GOODS_ORIGIN_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 398 | `P_STRG_REQ_DT` | PARAMETER | P4121_P_STRG_REQ_DT | 4121 | – | MAPPED | f345 session state |
| 399 | `P_STRG_REQ_NBR` | PARAMETER | P4121_P_STRG_REQ_NBR | 4121 | – | MAPPED | f345 session state |
| 400 | `P_REQ_STA_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 401 | `P_PORT_CD` | PARAMETER | P4121_P_PORT_CD | 4121 | – | MAPPED | f345 session state |
| 402 | `P_PORT_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 402 objects - DROPPED 370, MAPPED 32 (frame items / triggers / guards are listed only in registry/SPSS4121_registry.sql).
