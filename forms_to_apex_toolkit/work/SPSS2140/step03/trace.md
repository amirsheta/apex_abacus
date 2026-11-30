| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | CONTROLS_HERO | 2140 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS is NULL) |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `CONTROLS` | BLOCK | CONTROLS (Static Content) | 2140 | – | MAPPED | control block: the container (port, manifest type / number / date, container sequence) |
| 262 | `CONTROLS.PORT_CD` | ITEM | P2140_PORT_CD | 2140 | – | MAPPED |  |
| 263 | `CONTROLS.PORT_NAME` | ITEM | P2140_PORT_NAME | 2140 | – | MAPPED |  |
| 264 | `CONTROLS.MFST_NBR` | ITEM | P2140_MFST_NBR | 2140 | – | MAPPED |  |
| 265 | `CONTROLS.MFST_DT` | ITEM | P2140_MFST_DT | 2140 | – | MAPPED |  |
| 266 | `CONTROLS.MFST_TYPE` | ITEM | P2140_MFST_TYPE | 2140 | – | MAPPED |  |
| 267 | `CONTROLS.CNTNR_SEQ` | ITEM | P2140_CNTNR_SEQ | 2140 | – | MAPPED |  |
| 275 | `CNTNR_SEALS` | BLOCK | CNTNR_SEALS (editable IG, i:u:d) | 2140 | SPSS2140.CNTNR_SEALS_SAVE_ROW | MAPPED | 5 rows; WHERE on the CONTROLS items (deviation D1: Forms had none) |
| 276 | `CNTNR_SEALS.SEAL_NO_DISP` | ITEM | CNTNR_SEALS column SEAL_NO_DISP | 2140 | – | MAPPED |  |
| 277 | `CNTNR_SEALS.PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false): key of the container, set from CONTROLS on insert (CNTNR_SEALS_SAVE_ROW) |
| 278 | `CNTNR_SEALS.MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false): key of the container, set from CONTROLS on insert (CNTNR_SEALS_SAVE_ROW) |
| 279 | `CNTNR_SEALS.MFST_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false): key of the container, set from CONTROLS on insert (CNTNR_SEALS_SAVE_ROW) |
| 280 | `CNTNR_SEALS.MFST_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false): key of the container, set from CONTROLS on insert (CNTNR_SEALS_SAVE_ROW) |
| 281 | `CNTNR_SEALS.CNTNR_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false): key of the container, set from CONTROLS on insert (CNTNR_SEALS_SAVE_ROW) |
| 282 | `CNTNR_SEALS.SEAL_NO` | ITEM | CNTNR_SEALS column SEAL_NO_DISP (query x.seal_no AS seal_no_disp) | 2140 | – | MAPPED |  |
| 283 | `CNTNR_SEALS.STATUS` | ITEM | CNTNR_SEALS column STATUS | 2140 | – | MAPPED |  |
| 284 | `CNTNR_SEALS.SEAL_BY` | ITEM | CNTNR_SEALS column SEAL_BY | 2140 | – | MAPPED |  |
| 285 | `CNTNR_SEALS.NOTE` | ITEM | CNTNR_SEALS column NOTE | 2140 | – | MAPPED |  |
| 286 | `CNTNR_SEALS.ON-ERROR` | TRIGGER | CNTNR_SEALS_FK, CNTNR_SEAL_USR_FK | – | FORMS_APX.apex_error_handler | MAPPED | ORA-02291 texts; other errors -> APEX error |
| 289 | `CNTNR_SEALS.SEAL_NO_DISP.WHEN-VALIDATE-ITEM` | TRIGGER | CNTNR_SEALS - Save Interactive Grid Data | 2140 | SPSS2140.CNTNR_SEALS_SAVE_ROW (seal_no_disp_validate_item) | MAPPED | keys of a new row + SEAL_NO := SEAL_NO_DISP (keys from CONTROLS, deviation D2) |
| 292 | `CNTNR_SEALS.MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | MFST_DT WHEN-VALIDATE-ITEM / validation MFST_DT VALIDATION | 2140 | – | MAPPED | Hijri check moved to the header item P2140_MFST_DT |
| 298 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | WHEN-NEW-FORM-INSTANCE | 2140 | SPSS2140.PARAMETERS_ENTRY | MAPPED | CONTROLS := caller parameters (application items, used once); NIB / CG$ = f345 + LOVs |
| 301 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler |
| 304 | `FORM.KEY-DELREC` | TRIGGER | CNTNR_SEALS row action Delete | 2140 | SPSS2140.CNTNR_SEALS_SAVE_ROW | MAPPED | NIB.KEY_DELREC -> grid row delete, saved with CREATE / SAVE |
| 305 | `FORM.KEY-F5` | TRIGGER | CNTNR_SEALS - Save Interactive Grid Data | 2140 | SPSS2140.CNTNR_SEALS_SAVE_ROW | MAPPED | page 0 CREATE / SAVE (COMMIT) |
| 316 | `FORM.KEY-EXEQRY` | TRIGGER | CONTROLS KEY-EXEQRY | 2140 | – | MAPPED | NIB.KEY_EXEQRY -> refresh of the grid on a CONTROLS change |
| 317 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | – | MAPPED | side menu (ADJ_FUNS is NULL) |
| 320 | `FORM.KEY-CLRFRM` | TRIGGER | CLEAR (page 0) | 0 | – | MAPPED | clear_form + CG$WHEN_NEW_FORM_INSTANCE -> f345 CLEAR |
| 321 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 322 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 323 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 324 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 325 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 326 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 327 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 328 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 329 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 330 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 331 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 332 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 333 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 334 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 335 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | LOV_MFST_TYPES, LOV_CNTNR_SEALS_BY | – | LOV_APX.REFERENCE_CODES | MAPPED | CGDV$POPULATE_DYNAMIC_LISTS |
| 336 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_MFST_TYPES (reused), LOV_CNTNR_SEALS_BY | – | LOV_APX.REFERENCE_CODES | MAPPED | CG_REF_CODES MFST_TYPES / CNTNR_SEALS_BY; CNTNR_SEALS.MFST_TYPE list is a hidden item |
| 337 | `CGFK$CHK_CNTNR_SEALS_CNTNR_SEA` | PROGRAM_UNIT | – | – | – | DROPPED | not used |
| 338 | `CGUV$CHK_CNTNR_SEALS_PK` | PROGRAM_UNIT | – | – | – | DROPPED | not used |
| 339 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | CNTNR_SEALS_PK | – | FORMS_APX.apex_error_handler | MAPPED | ORA-00001 text; ORA-20xxx -> APEX error |
| 340 | `EXEC_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL - no function |
| 341 | `ADJ_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL |
| 342 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 343 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 344 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 345 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 346 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 347 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 348 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 349 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 350 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 351 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 352 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 353 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 354 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 355 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 356 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 357 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 358 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 359 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 360 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 361 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 362 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 363 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 364 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | application item of 203530 |
| 365 | `P_MODULE_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 366 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 367 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 368 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 369 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 370 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 371 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 372 | `P_DISP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 373 | `P_CNTNR_SEQ` | PARAMETER | P_CNTNR_SEQ | – | – | MAPPED | application item of 203530 |
| 374 | `P_MFST_DT` | PARAMETER | P_MFST_DT | – | – | MAPPED | application item of 203530 |
| 375 | `P_MFST_NBR` | PARAMETER | P_MFST_NBR | – | – | MAPPED | application item of 203530 |
| 376 | `P_MFST_TYPE` | PARAMETER | P_MFST_TYPE | – | – | MAPPED | application item of 203530 |
| 377 | `P_PORT_CD` | PARAMETER | P_PORT_CD | – | – | MAPPED | application item of 203530 |

Totals: 377 objects - DROPPED 343, MAPPED 34 (frame items / triggers / guards are listed only in registry/SPSS2140_registry.sql).
