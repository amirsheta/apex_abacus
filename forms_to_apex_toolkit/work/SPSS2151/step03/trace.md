| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS is NULL) |
| 202 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 206 | `TITLE` | BLOCK | CNTNRS_MOVMENTS_HERO | 2151 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `CNTNRS_MOVMENTS` | BLOCK | CNTNRS_MOVMENTS (read-only IG, Requires Filter) | 2151 | – | MAPPED | 10 rows, query only (Insert / Update / Delete Allowed = false); ORDER BY = report sorting |
| 262 | `CNTNRS_MOVMENTS.PORT_CD` | ITEM | CNTNRS_MOVMENTS column PORT_CD | 2151 | – | MAPPED |  |
| 263 | `CNTNRS_MOVMENTS.BTN_PORTS_LOV` | ITEM | – | – | – | DROPPED | LOV button -> grid column filter |
| 264 | `CNTNRS_MOVMENTS.DSP_PORT_NAME` | ITEM | CNTNRS_MOVMENTS column DSP_PORT_NAME | 2151 | – | MAPPED |  |
| 265 | `CNTNRS_MOVMENTS.CNTNR_MOV_ISN` | ITEM | CNTNRS_MOVMENTS column CNTNR_MOV_ISN | 2151 | – | MAPPED |  |
| 266 | `CNTNRS_MOVMENTS.CNTNR_MRK` | ITEM | CNTNRS_MOVMENTS column CNTNR_MRK | 2151 | – | MAPPED |  |
| 267 | `CNTNRS_MOVMENTS.CNTNR_TYPE_CD` | ITEM | CNTNRS_MOVMENTS column CNTNR_TYPE_CD | 2151 | – | MAPPED |  |
| 268 | `CNTNRS_MOVMENTS.MOVING_TIME` | ITEM | CNTNRS_MOVMENTS column MOVING_TIME | 2151 | – | MAPPED |  |
| 269 | `CNTNRS_MOVMENTS.CNTNR_LOC` | ITEM | CNTNRS_MOVMENTS column CNTNR_LOC (Select List LOV_CNTNR_LOC) | 2151 | – | MAPPED |  |
| 270 | `CNTNRS_MOVMENTS.RESOURCE_REC` | ITEM | CNTNRS_MOVMENTS column RESOURCE_REC (Select List LOV_CNTNR_RESOURCES) | 2151 | – | MAPPED |  |
| 271 | `CNTNRS_MOVMENTS.ON-ERROR` | TRIGGER | – | – | FORMS_APX.apex_error_handler | DROPPED | query only block |
| 273 | `CNTNRS_MOVMENTS.POST-QUERY` | TRIGGER | CNTNRS_MOVMENTS column DSP_PORT_NAME (LEFT JOIN SD_PORTS) | 2151 | – | MAPPED | port name of SD_PORTS |
| 274 | `CNTNRS_MOVMENTS.PORT_CD.KEY-LISTVAL` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | CALL_PORTS_LOV in query mode -> column filter PORT_CD |
| 275 | `CNTNRS_MOVMENTS.PORT_CD.KEY-NEXT-ITEM` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | LOV on an empty port -> column filter PORT_CD |
| 276 | `CNTNRS_MOVMENTS.BTN_PORTS_LOV.WHEN-BUTTON-PRESSED` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | port LOV button -> column filter PORT_CD |
| 281 | `CNTNRS_MOVMENTS.MOVING_TIME.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | commented out in Forms (body NULL) |
| 282 | `CNTNRS_MOVMENTS.MOVING_TIME.KEY-LISTVAL` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | INTRFACE.DISP_CALENDAR G -> date filter of MOVING_TIME |
| 283 | `CNTNRS_MOVMENTS.MOVING_TIME.KEY-F4` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | calendar -> date filter of MOVING_TIME |
| 289 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS / HEADER TITLE | 2151 | – | MAPPED | NIB / CG$WHEN_NEW_FORM_INSTANCE: lists (LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES); no query on entry |
| 291 | `FORM.KEY-ENTQRY` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | ENTER_QUERY -> grid search / filters |
| 292 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler |
| 294 | `FORM.KEY-CLRBLK` | TRIGGER | CLEAR (page 0) | 0 | – | MAPPED | clear_block -> f345 CLEAR / grid RESET |
| 295 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 2151 | SPSS2151.PRE_DELETE | MAPPED | Delete Allowed = false |
| 296 | `FORM.KEY-F5` | TRIGGER | PRE-INSERT / PRE-UPDATE | 2151 | SPSS2151.PRE_INSERT, SPSS2151.PRE_UPDATE | MAPPED | COMMIT of a query-only block -> page 0 CREATE / SAVE refused |
| 307 | `FORM.KEY-EXEQRY` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | EXECUTE_QUERY -> grid search / filters (Requires Filter, D1) |
| 308 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | – | MAPPED | side menu (ADJ_FUNS is NULL) |
| 311 | `FORM.KEY-CLRFRM` | TRIGGER | CLEAR (page 0) | 0 | – | MAPPED | clear_form -> f345 CLEAR |
| 312 | `KEY_CONTROL` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 313 | `KEY_CONTROL` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 314 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 315 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 316 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 317 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 318 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 319 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 320 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 321 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 322 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 323 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 324 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 325 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 326 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 327 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 328 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES | – | LOV_APX.REFERENCE_CODES | MAPPED | CGDV$POPULATE_DYNAMIC_LISTS |
| 329 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES | – | LOV_APX.REFERENCE_CODES | MAPPED | CG_REF_CODES CNTNR_LOC / CNTNR_RESOURCES |
| 330 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 331 | `EXEC_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL - no function |
| 332 | `CALL_PORTS_LOV` | PROGRAM_UNIT | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | general LOV form of the ports -> column filter PORT_CD |
| 333 | `CALL_GENERAL_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | general LOV form (CALL_FORM) -> grid filters |
| 334 | `ADJ_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL |
| 335 | `CGFK$CNTNRS_MOVMENTS_CNTNR_TYP` | LOV | – | – | – | DROPPED | Designer LOV CGFK$ (type codes) -> column filter CNTNR_TYPE_CD |
| 336 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 337 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 338 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 339 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 340 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 341 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 342 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 343 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 344 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 345 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 346 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 347 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 348 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 349 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 350 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 351 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 352 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 353 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 354 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 355 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 356 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 357 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 358 | `P_CURR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 359 | `P_MODULE_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 360 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 361 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 362 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 363 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 364 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 365 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 365 objects - DROPPED 336, MAPPED 29 (frame items / triggers / guards are listed only in registry/SPSS2151_registry.sql).
