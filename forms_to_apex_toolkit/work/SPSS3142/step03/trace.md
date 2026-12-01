| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS empty) |
| 202 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 206 | `TITLE` | BLOCK | CNTNRS_IN_OUT_REQUEST_HERO | 3142 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `CNTNRS_IN_OUT_REQUEST` | BLOCK | CNTNRS_IN_OUT_REQUEST (Form, key ROWID, i:u) | 3142 | – | MAPPED | WHERE CNTNR_REQ_TYPE = 2 AND PORT_CD = P_CURR_PORT_CD (P0_PAGE_PK CHECK, search page 314201); Delete Allowed = false |
| 262 | `CNTNRS_IN_OUT_REQUEST.PORT_CD` | ITEM | P3142_PORT_CD | 3142 | – | MAPPED |  |
| 263 | `CNTNRS_IN_OUT_REQUEST.BTN_PORT_LOV` | ITEM | Popup LOV button | 3142 | – | MAPPED | LOV button -> Popup LOV icon |
| 264 | `CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME` | ITEM | P3142_DSP_PORT_NAME | 3142 | – | MAPPED |  |
| 265 | `CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN` | ITEM | P3142_CNTNR_IN_OUT_REQ_ISN | 3142 | – | MAPPED |  |
| 266 | `CNTNRS_IN_OUT_REQUEST.REP_NBR` | ITEM | P3142_REP_NBR | 3142 | – | MAPPED |  |
| 267 | `CNTNRS_IN_OUT_REQUEST.BTN_REP_LOV` | ITEM | Popup LOV button | 3142 | – | MAPPED | LOV button -> Popup LOV icon |
| 268 | `CNTNRS_IN_OUT_REQUEST.DSP_REP_NAME` | ITEM | P3142_DSP_REP_NAME | 3142 | – | MAPPED |  |
| 269 | `CNTNRS_IN_OUT_REQUEST.CNTNR_MRK` | ITEM | P3142_CNTNR_MRK | 3142 | – | MAPPED |  |
| 270 | `CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD` | ITEM | P3142_CNTNER_TYPE_CD | 3142 | – | MAPPED |  |
| 271 | `CNTNRS_IN_OUT_REQUEST.BTN_CNTNR_TYPE_LOV` | ITEM | Popup LOV button | 3142 | – | MAPPED | LOV button -> Popup LOV icon |
| 272 | `CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME` | ITEM | P3142_DSP_CNTNR_TYPE_NAME | 3142 | – | MAPPED |  |
| 273 | `CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE` | ITEM | P3142_CNTNR_REQ_TYPE | 3142 | – | MAPPED |  |
| 274 | `CNTNRS_IN_OUT_REQUEST.REQ_DATE` | ITEM | P3142_REQ_DATE | 3142 | – | MAPPED |  |
| 275 | `CNTNRS_IN_OUT_REQUEST.REQ_STATUS` | ITEM | P3142_REQ_STATUS | 3142 | – | MAPPED |  |
| 276 | `CNTNRS_IN_OUT_REQUEST.ON-ERROR` | TRIGGER | COCUSTOMS_REP_FK, COCUSTOMS_CNTT_FK | – | – | MAPPED | FK texts MSGGETTEXT 13 -> SPSS3141 Text Messages, reused (FORMS_APX.apex_error_handler) |
| 277 | `CNTNRS_IN_OUT_REQUEST.PRE-INSERT` | TRIGGER | PRE-INSERT | 3142 | SPSS3142.PRE_INSERT | MAPPED | ISN = GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, CNTNR_IN_OUT_REQ_SEQ) |
| 278 | `CNTNRS_IN_OUT_REQUEST.KEY-DUPREC` | TRIGGER | – | – | – | DROPPED | no Duplicate Record in APEX |
| 280 | `CNTNRS_IN_OUT_REQUEST.POST-QUERY` | TRIGGER | POST-QUERY | 3142 | SPSS3142.POST_QUERY | MAPPED | port / representative / container type names |
| 281 | `CNTNRS_IN_OUT_REQUEST.PRE-RECORD` | TRIGGER | P3142_REQ_STATUS Read Only | 3142 | SPSS3142.REQ_STATUS_IS_READ_ONLY | MAPPED | block not updatable once approved / rejected; PRE_UPDATE refuses too |
| 282 | `CNTNRS_IN_OUT_REQUEST.PRE-UPDATE` | TRIGGER | PRE-UPDATE | 3142 | SPSS3142.PRE_UPDATE | MAPPED | INS_CNTNRS_MOVMENTS when the status changes |
| 283 | `CNTNRS_IN_OUT_REQUEST.PORT_CD.KEY-LISTVAL` | TRIGGER | PORT_CD KEY-LISTVAL | 3142 | SPSS3142.CALL_PORTS_LOV | MAPPED | Popup LOV LOV_SD_PORTS + FOS name; VALIDATION PORT_CD (D1) |
| 284 | `CNTNRS_IN_OUT_REQUEST.PORT_CD.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 288 | `CNTNRS_IN_OUT_REQUEST.REP_NBR.KEY-LISTVAL` | TRIGGER | REP_NBR KEY-LISTVAL | 3142 | SPSS3142.CALL_REP_LOV | MAPPED | Popup LOV LOV_REPS + FOS name |
| 289 | `CNTNRS_IN_OUT_REQUEST.REP_NBR.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 293 | `CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-LISTVAL` | TRIGGER | CNTNER_TYPE_CD KEY-LISTVAL | 3142 | SPSS3142.CALL_CNTNR_TYPE_LOV | MAPPED | Popup LOV LOV_CNTNR_TYPES (active types, D2) + FOS name |
| 294 | `CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 298 | `CNTNRS_IN_OUT_REQUEST.REQ_DATE.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | body commented out (NULL;) |
| 299 | `CNTNRS_IN_OUT_REQUEST.REQ_DATE.KEY-LISTVAL` | TRIGGER | P3142_REQ_DATE (Date Picker) | 3142 | – | MAPPED | calendar |
| 300 | `CNTNRS_IN_OUT_REQUEST.REQ_DATE.KEY-F4` | TRIGGER | P3142_REQ_DATE (Date Picker) | 3142 | – | MAPPED | calendar |
| 305 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS / HEADER TITLE | 3142 | – | MAPPED | frame setup -> f345; CG$WHEN_NEW_FORM_INSTANCE -> shared LOVs |
| 307 | `FORM.KEY-ENTQRY` | TRIGGER | SPSS3142_SEARCH | 314201 | – | MAPPED | Enter-Query -> page 0 SEARCH opens 314201 |
| 308 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | query-only blocks: FRM / privilege texts -> FORMS_APX.apex_error_handler |
| 311 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 3142 | SPSS3142.PRE_DELETE | MAPPED | Delete Allowed = false: page 0 DELETE refused |
| 312 | `FORM.KEY-F5` | TRIGGER | P0 SAVE / CREATE | 0 | – | MAPPED | commit -> page 0 SAVE / CREATE + Process form |
| 323 | `FORM.KEY-EXEQRY` | TRIGGER | SPSS3142_SEARCH | 314201 | – | MAPPED | Execute-Query -> search page / link |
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
| 345 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_CNTNR_REQ_TYPE, LOV_IN_OUT_CNTNR_STAT | – | – | MAPPED | LOV_APX.REFERENCE_CODES (SPSS3141 LOVs, reused) |
| 346 | `CGUI$GET_NEXT_CNTNR_IN_OUT_REQ` | PROGRAM_UNIT | SPSS3142.PRE_INSERT | – | SPSS3142.PRE_INSERT | MAPPED | sequence |
| 347 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | COCUSTOMS_PK | – | – | MAPPED | MSGGETTEXT 6 -> SPSS3141 Text Message, reused |
| 348 | `INS_CNTNRS_MOVMENTS` | PROGRAM_UNIT | SPSS3142.INS_CNTNRS_MOVMENTS | – | SPSS3142.INS_CNTNRS_MOVMENTS | MAPPED | called by PRE_UPDATE (exit request: movement 3 -> 9) |
| 349 | `EXEC_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | empty in Forms (NULL;) |
| 350 | `CALL_REP_LOV` | PROGRAM_UNIT | SPSS3142.CALL_REP_LOV + LOV_REPS | 3142 | SPSS3142.CALL_REP_LOV | MAPPED | LOV_APX.LOV_REPS (SPSS3141 LOV, port P_CURR_PORT_CD, D5) |
| 351 | `CALL_PORTS_LOV` | PROGRAM_UNIT | SPSS3142.CALL_PORTS_LOV + LOV_SD_PORTS | 3142 | SPSS3142.CALL_PORTS_LOV | MAPPED |  |
| 352 | `CALL_GENERAL_LOV` | PROGRAM_UNIT | Popup LOV (APEX built-in) | 3142 | – | MAPPED | generic LOV form -> Popup LOV dialogs |
| 353 | `CALL_CNTNR_TYPE_LOV` | PROGRAM_UNIT | SPSS3142.CALL_CNTNR_TYPE_LOV + LOV_CNTNR_TYPES | 3142 | SPSS3142.CALL_CNTNR_TYPE_LOV | MAPPED |  |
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

Totals: 386 objects - DROPPED 343, MAPPED 43 (frame items / triggers / guards are listed only in registry/SPSS3142_registry.sql).
