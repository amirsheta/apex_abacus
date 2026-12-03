| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | BA_STRG_REQS_HERO | 4130 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 245 | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | TRIGGER | BA_STRG_CNTNRS - Save Interactive Grid Data / BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4130 | – | MAPPED | page 0 SAVE (COMMIT) |
| 261 | `BA_STRG_REQS` | BLOCK | BA_STRG_REQS (Form on BA_STRG_REQS, key ROWID, fetch only) | 4130 | – | MAPPED | master, single record, query only; PRE-QUERY = caller parameters |
| 262 | `BA_STRG_REQS.PORT_CD` | ITEM | P4130_PORT_CD | 4130 | – | MAPPED |  |
| 263 | `BA_STRG_REQS.L_SDP_PORT_NAME` | ITEM | P4130_L_SDP_PORT_NAME | 4130 | – | MAPPED |  |
| 264 | `BA_STRG_REQS.REQ_STA_CD` | ITEM | P4130_REQ_STA_CD | 4130 | – | MAPPED |  |
| 265 | `BA_STRG_REQS.STRG_REQ_NBR` | ITEM | P4130_STRG_REQ_NBR | 4130 | – | MAPPED |  |
| 266 | `BA_STRG_REQS.REQ_NBR_LOV_BUT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 267 | `BA_STRG_REQS.STRG_REQ_DT` | ITEM | P4130_STRG_REQ_DT | 4130 | – | MAPPED |  |
| 268 | `BA_STRG_REQS.OWNER_NAME` | ITEM | P4130_OWNER_NAME | 4130 | – | MAPPED |  |
| 269 | `BA_STRG_REQS.GOODS_ORIGIN_CD` | ITEM | P4130_GOODS_ORIGIN_CD | 4130 | – | MAPPED |  |
| 270 | `BA_STRG_REQS.STRG_DIRECTION_CD` | ITEM | P4130_STRG_DIRECTION_CD | 4130 | – | MAPPED |  |
| 271 | `BA_STRG_REQS.STRG_REQ_RMRKS` | ITEM | P4130_STRG_REQ_RMRKS | 4130 | – | MAPPED |  |
| 272 | `BA_STRG_REQS.TOT_CNTNRS_QTY` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 273 | `BA_STRG_REQS.DCLTN_STATS_ISN` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 274 | `BA_STRG_REQS.ISN_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 275 | `BA_STRG_REQS.ISN_TYPE2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 276 | `BA_STRG_REQS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 277 | `BA_STRG_REQS.POST-QUERY` | TRIGGER | POST-QUERY | 4130 | SPSS4130.POST_QUERY | MAPPED | port name |
| 279 | `BA_STRG_REQS.PRE-QUERY` | TRIGGER | PARAMETERS ENTRY | 4130 | SPSS4130.PARAMETERS_ENTRY | MAPPED | parameters (the :GLOBAL fallback of the LOV form is dropped, spec D2) |
| 280 | `BA_STRG_REQS.PRE-RECORD` | TRIGGER | – | – | – | DROPPED | L_SDP_PORT_NAME disabled: readonly item |
| 281 | `BA_STRG_REQS.WHEN-CREATE-RECORD` | TRIGGER | PRE-INSERT | 4130 | SPSS4130.PRE_INSERT | MAPPED | a new request cannot be saved here (page 0 CREATE refused, spec D1) |
| 284 | `BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL` | TRIGGER | – | – | – | DROPPED | LOV form LOV_BA_STRG_REQS: request opened by SPSS4120 (spec D2) |
| 285 | `BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | request opened by SPSS4120 (spec D2) |
| 286 | `BA_STRG_REQS.REQ_NBR_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | – | – | – | DROPPED | spec D2 |
| 287 | `BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item never entered (Insert / Update Allowed = false) |
| 288 | `BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | spec D2 |
| 290 | `BA_STRG_REQS.GOODS_ORIGIN_CD.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | tab pages CG$TAB_PAGE_1..4 not in this form; item not entrable (spec D3) |
| 296 | `BA_STRG_CNTNRS` | BLOCK | BA_STRG_CNTNRS (editable IG i:d in Tabs Container CG$M_TAB_1) | 4130 | SPSS4130.BA_STRG_CNTNRS_SAVE_ROW | MAPPED | tab page CG$M_TAB_1_PAGE_1 |
| 297 | `BA_STRG_CNTNRS.STRD_CNTNR_SEQ` | ITEM | grid column STRD_CNTNR_SEQ | 4130 | – | MAPPED |  |
| 298 | `BA_STRG_CNTNRS.STRD_CNT_LOV_BUT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 299 | `BA_STRG_CNTNRS.STRD_CNTNR_MRK` | ITEM | grid column STRD_CNTNR_MRK | 4130 | – | MAPPED |  |
| 300 | `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD` | ITEM | grid column STRD_CNTNR_TYPE_CD | 4130 | – | MAPPED |  |
| 301 | `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 302 | `BA_STRG_CNTNRS.STRD_CNTNR_TYPE` | ITEM | grid column STRD_CNTNR_TYPE | 4130 | – | MAPPED |  |
| 303 | `BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT` | ITEM | grid column STRD_CNTNR_TARE_WGT | 4130 | – | MAPPED |  |
| 304 | `BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT` | ITEM | grid column STRD_CNTNR_GDS_WGT | 4130 | – | MAPPED |  |
| 305 | `BA_STRG_CNTNRS.STRD_SEAL_NBR` | ITEM | grid column STRD_SEAL_NBR | 4130 | – | MAPPED |  |
| 306 | `BA_STRG_CNTNRS.STRD_CNTNR_RMRKS` | ITEM | grid column STRD_CNTNR_RMRKS | 4130 | – | MAPPED |  |
| 307 | `BA_STRG_CNTNRS.TRNFRD_SHPMT_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 308 | `BA_STRG_CNTNRS.TRNFR_SRCE_SAUDI_PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 309 | `BA_STRG_CNTNRS.STRG_REQ_NBR` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4130 | – | MAPPED |  |
| 310 | `BA_STRG_CNTNRS.STRG_REQ_DT` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4130 | – | MAPPED |  |
| 311 | `BA_STRG_CNTNRS.PORT_CD` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4130 | – | MAPPED |  |
| 312 | `BA_STRG_CNTNRS.ON-ERROR` | TRIGGER | BSC_CT_FK_02291, BSC_BASR_FK_02291, SRI_BSC_FK | – | – | MAPPED | FORMS_APX.apex_error_handler |
| 313 | `BA_STRG_CNTNRS.POST-QUERY` | TRIGGER | BA_STRG_CNTNRS query (outer join CNTNR_TYPES) | 4130 | – | MAPPED |  |
| 314 | `BA_STRG_CNTNRS.PRE-QUERY` | TRIGGER | – | – | – | DROPPED | query by example on a non-base item (IG search) |
| 315 | `BA_STRG_CNTNRS.KEY-DELREC` | TRIGGER | BA_STRG_CNTNRS - Save Interactive Grid Data | 4130 | SPSS4130.BA_STRG_CNTNRS_SAVE_ROW | MAPPED | grid row delete |
| 317 | `BA_STRG_CNTNRS.PRE-INSERT` | TRIGGER | BA_STRG_CNTNRS - Save Interactive Grid Data | 4130 | SPSS4130.BA_STRG_CNTNRS_SAVE_ROW | MAPPED | STRD_CNTNR_SEQ |
| 318 | `BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | grid columns read only | 4130 | SPSS4130.BA_STRG_CNTNRS_IS_READ_ONLY | MAPPED | REQ_STA_CD 4 / 6 |
| 320 | `BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | key assigned by PRE-INSERT (display only); BSC_PK message |
| 322 | `BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM` | TRIGGER | BA_STRG_CNTNRS STRD_CNTNR_MRK VALIDATION | 4130 | SPSS4130.STRD_CNTNR_MRK_VALIDATION | MAPPED |  |
| 324 | `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL` | TRIGGER | LOV_CNTNR_TYPES (Popup LOV column) | – | LOV_APX.LOV_CNTNR_TYPES | MAPPED | LOV form LOV_CNTNR_TYPES |
| 325 | `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM` | TRIGGER | DA "BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM" + validation | 4130 | SPSS4130.CNTNR_TYPE_CD_VALIDATE_ITEM / STRD_CNTNR_TYPE_CD_VALIDATION | MAPPED |  |
| 329 | `BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM` | TRIGGER | BA_STRG_CNTNRS STRD_CNTNR_TARE_WGT VALIDATION | 4130 | SPSS4130.STRD_CNTNR_TARE_WGT_VALIDATION | MAPPED |  |
| 331 | `BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM` | TRIGGER | BA_STRG_CNTNRS STRD_CNTNR_GDS_WGT VALIDATION | 4130 | SPSS4130.STRD_CNTNR_GDS_WGT_VALIDATION | MAPPED |  |
| 332 | `BA_STRG_CNTNRS.STRD_SEAL_NBR.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 337 | `BA_STRG_REQ_ITEMS` | BLOCK | BA_STRG_REQ_ITEMS (editable IG i:u:d in Tabs Container CG$M_TAB_1) | 4130 | SPSS4130.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | tab page CG$M_TAB_1_PAGE_2 |
| 338 | `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ` | ITEM | grid column STRD_ITEM_SEQ | 4130 | – | MAPPED |  |
| 339 | `BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 340 | `BA_STRG_REQ_ITEMS.GDS_TYPE_CD` | ITEM | grid column GDS_TYPE_CD | 4130 | – | MAPPED |  |
| 341 | `BA_STRG_REQ_ITEMS.GDS_TYPE_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 342 | `BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC` | ITEM | grid column STRG_GDS_TYPE_DESC | 4130 | – | MAPPED |  |
| 343 | `BA_STRG_REQ_ITEMS.TRNFR_SRCE_SAUDI_PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 344 | `BA_STRG_REQ_ITEMS.GDS_DESC` | ITEM | grid column GDS_DESC | 4130 | – | MAPPED |  |
| 345 | `BA_STRG_REQ_ITEMS.STRD_ITEM_MARK` | ITEM | grid column STRD_ITEM_MARK | 4130 | – | MAPPED |  |
| 346 | `BA_STRG_REQ_ITEMS.PKG_TYPE_CD` | ITEM | grid column PKG_TYPE_CD | 4130 | – | MAPPED |  |
| 347 | `BA_STRG_REQ_ITEMS.PKG_TYPE_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 348 | `BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC` | ITEM | grid column STRG_PKG_TYPE_DESC | 4130 | – | MAPPED |  |
| 349 | `BA_STRG_REQ_ITEMS.ACTL_QTY` | ITEM | grid column ACTL_QTY | 4130 | – | MAPPED |  |
| 350 | `BA_STRG_REQ_ITEMS.ACTL_WGT` | ITEM | grid column ACTL_WGT | 4130 | – | MAPPED |  |
| 351 | `BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ` | ITEM | grid column STRD_CNTNR_SEQ | 4130 | – | MAPPED |  |
| 352 | `BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 353 | `BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK` | ITEM | grid column L_BSC_CNTNR_MRK | 4130 | – | MAPPED |  |
| 354 | `BA_STRG_REQ_ITEMS.TRNFRD_SHPMT_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 355 | `BA_STRG_REQ_ITEMS.L_SGT_MARK_REQ` | ITEM | grid column L_SGT_MARK_REQ | 4130 | – | MAPPED |  |
| 356 | `BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 357 | `BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 358 | `BA_STRG_REQ_ITEMS.PKGS_WGT_BALC` | ITEM | BA_STRG_REQ_ITEMS_SAVE_ROW (PRE-INSERT = ACTL_WGT) | 4130 | – | MAPPED |  |
| 359 | `BA_STRG_REQ_ITEMS.STRG_REQ_NBR` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4130 | – | MAPPED |  |
| 360 | `BA_STRG_REQ_ITEMS.STRG_REQ_DT` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4130 | – | MAPPED |  |
| 361 | `BA_STRG_REQ_ITEMS.PORT_CD` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4130 | – | MAPPED |  |
| 362 | `BA_STRG_REQ_ITEMS.REPKG_REQ_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 363 | `BA_STRG_REQ_ITEMS.REPKG_REQ_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 364 | `BA_STRG_REQ_ITEMS.STRD_ITEM_RMRKS` | ITEM | grid column STRD_ITEM_RMRKS | 4130 | – | MAPPED |  |
| 365 | `BA_STRG_REQ_ITEMS.PKGS_QTY_BALC` | ITEM | BA_STRG_REQ_ITEMS_SAVE_ROW (PRE-INSERT = ACTL_QTY) | 4130 | – | MAPPED |  |
| 366 | `BA_STRG_REQ_ITEMS.ON-ERROR` | TRIGGER | SRI_SGT_FK_02291, SRI_PT_FK, SRI_BSC_FK_02291, SRI_BASR_FK_02291, RRI_SRI_FK, OTI_SRI_FK | – | – | MAPPED | FORMS_APX.apex_error_handler |
| 367 | `BA_STRG_REQ_ITEMS.POST-QUERY` | TRIGGER | BA_STRG_REQ_ITEMS query (outer joins) | 4130 | – | MAPPED |  |
| 368 | `BA_STRG_REQ_ITEMS.PRE-QUERY` | TRIGGER | – | – | – | DROPPED | query by example on non-base items (IG search) |
| 369 | `BA_STRG_REQ_ITEMS.KEY-DELREC` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4130 | SPSS4130.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | grid row delete |
| 371 | `BA_STRG_REQ_ITEMS.PRE-DELETE` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4130 | SPSS4130.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | activity 18-9-3 |
| 372 | `BA_STRG_REQ_ITEMS.PRE-INSERT` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4130 | SPSS4130.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | sequence, balances, activity 18-9-1 |
| 373 | `BA_STRG_REQ_ITEMS.PRE-UPDATE` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4130 | SPSS4130.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | activity 18-9-2 |
| 374 | `BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | grid columns read only | 4130 | SPSS4130.BA_STRG_REQ_ITEMS_IS_READ_ONLY | MAPPED | REQ_STA_CD 4 / 6 |
| 375 | `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL` | TRIGGER | – | – | – | DROPPED | LOV form LOV_BA_STRG_ITEMS re-query of one item (spec D4) |
| 376 | `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | key assigned by PRE-INSERT (display only); SRI_PK message |
| 377 | `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | spec D4 |
| 379 | `BA_STRG_REQ_ITEMS.GDS_TYPE_CD.KEY-LISTVAL` | TRIGGER | LOV_SEA_GOODS_TYPES (Popup LOV column) | – | LOV_APX.LOV_SEA_GOODS_TYPES | MAPPED |  |
| 380 | `BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM` | TRIGGER | DA "BA_STRG_REQ_ITEMS GDS_TYPE_CD WHEN-VALIDATE-ITEM" + validation "BA_STRG_REQ_ITEMS GDS_TYPE_CD VALIDATION" | 4130 | SPSS4130.GDS_TYPE_CD_WHEN_VALIDATE_ITEM / GDS_TYPE_CD_VALIDATION / STRD_ITEM_MARK_VALIDATION | MAPPED | MARK_REQ lock at SAVE |
| 385 | `BA_STRG_REQ_ITEMS.STRD_ITEM_MARK.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 386 | `BA_STRG_REQ_ITEMS.PKG_TYPE_CD.KEY-LISTVAL` | TRIGGER | LOV_PKG_TYPES (Popup LOV column) | – | LOV_APX.LOV_PKG_TYPES | MAPPED |  |
| 387 | `BA_STRG_REQ_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM` | TRIGGER | DA "BA_STRG_REQ_ITEMS PKG_TYPE_CD WHEN-VALIDATE-ITEM" + validation "BA_STRG_REQ_ITEMS PKG_TYPE_CD VALIDATION" | 4130 | SPSS4130.PKG_TYPE_CD_WHEN_VALIDATE_ITEM / PKG_TYPE_CD_VALIDATION | MAPPED |  |
| 393 | `BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | DA "BA_STRG_REQ_ITEMS STRD_CNTNR_SEQ WHEN-VALIDATE-ITEM" | 4130 | SPSS4130.STRD_CNTNR_SEQ_VALIDATE_ITEM | MAPPED | warning only in Forms; FK SRI_BSC_FK at SAVE |
| 395 | `BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | display-only item (Insert / Update Allowed = false) |
| 405 | `CG$CTRL` | BLOCK | – | – | – | DROPPED | Designer canvas control block |
| 406 | `CG$CTRL.CG$PAGE_1_LIST` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 407 | `CG$CTRL.CG$WINDOWCGSO$WINDOW_1_PAGE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 408 | `CG$CTRL.CG$LAST_CANVAS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 411 | `FORM.PRE-FORM` | TRIGGER | P4130_HIJRI_DATE_FORMAT | 4130 | – | MAPPED | INIT_FORM / date format; NIB frame dropped |
| 412 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS ENTRY / PARAMETERS / HEADER TITLE | 4130 | SPSS4130.PARAMETERS_ENTRY | MAPPED | EXECUTE_QUERY with the parameters |
| 415 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 418 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 4130 | SPSS4130.PRE_DELETE | MAPPED | page 0 DELETE refused on the header |
| 419 | `FORM.KEY-F5` | TRIGGER | BA_STRG_CNTNRS - Save Interactive Grid Data / BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4130 | – | MAPPED | page 0 SAVE (COMMIT) |
| 442 | `FORM.WHEN-TAB-PAGE-CHANGED` | TRIGGER | CG$M_TAB_1 (Tabs Container) | 4130 | – | MAPPED | APEX tabs |
| 443 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 444 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 445 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 446 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 447 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCS (page 0 drawer) | 0 | – | MAPPED | TMPLT dispatch; EXEC_FUNS is NULL: no function of its own |
| 448 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 449 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 450 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 451 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 452 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 453 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 454 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 455 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 456 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 457 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 458 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS, LOV_BA_DIRECTION_TYPES | – | LOV_APX.REFERENCE_CODES | MAPPED | reused (SPSS4120) |
| 459 | `CGFK$QRY_BA_STRG_REQS_BASR_SDP` | PROGRAM_UNIT | POST-QUERY | 4130 | SPSS4130.POST_QUERY | MAPPED |  |
| 460 | `CGFK$CHK_BA_STRG_REQS_BASR_SDP` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 461 | `CGFK$CHK_BA_STRG_CNTNRS_BSC_TS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 462 | `CGFK$QRY_BA_STRG_CNTNRS_BSC_CT` | PROGRAM_UNIT | BA_STRG_CNTNRS query | 4130 | – | MAPPED | outer join |
| 463 | `CGFK$CHK_BA_STRG_CNTNRS_BSC_CT` | PROGRAM_UNIT | BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM | 4130 | SPSS4130.CNTNR_TYPE_CD_VALIDATE_ITEM | MAPPED |  |
| 464 | `CG$SPSS4130_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 465 | `CGFK$CHK_BA_STRG_CNTNRS_BSC_BA` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 466 | `CGUV$CHK_BSC_PK` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 467 | `CGFK$QRY_BA_STRG_REQ_ITEMS_SRI` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS query | 4130 | – | MAPPED | outer join |
| 468 | `CGFK$CHK_BA_STRG_REQ_ITEMS_SRI` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS GDS_TYPE_CD WHEN-VALIDATE-ITEM | 4130 | SPSS4130.GDS_TYPE_CD_WHEN_VALIDATE_ITEM | MAPPED |  |
| 469 | `CGFK$CHK_BA_STRG_REQ_ITEMS_2` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 470 | `CGFK$QRY_BA_STRG_REQ_ITEMS_2` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS query | 4130 | – | MAPPED | outer join |
| 471 | `CGFK$CHK_BA_STRG_REQ_ITEMS_3` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS PKG_TYPE_CD WHEN-VALIDATE-ITEM | 4130 | SPSS4130.PKG_TYPE_CD_WHEN_VALIDATE_ITEM | MAPPED |  |
| 472 | `CGFK$QRY_BA_STRG_REQ_ITEMS_3` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS query | 4130 | – | MAPPED | outer join |
| 473 | `CGFK$CHK_BA_STRG_REQ_ITEMS_4` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS STRD_CNTNR_SEQ WHEN-VALIDATE-ITEM | 4130 | SPSS4130.STRD_CNTNR_SEQ_VALIDATE_ITEM | MAPPED |  |
| 474 | `CGFK$CHK_BA_STRG_REQ_ITEMS_5` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 475 | `CGUV$CHK_SRI_PK` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 476 | `CGRI$CHK_BA_STRG_CNTNRS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 477 | `CGRI$CHK_BA_STRG_REQ_ITEMS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 478 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | BSC_PK, SRI_PK | – | – | MAPPED | ORA-00001 texts |
| 479 | `CGLY$DISPLAY_CANVASES` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 480 | `CGLY$GET_RELATED_CANVASES` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 481 | `CGLY$RAISE_CANVAS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 482 | `CGLY$CANVAS_MANAGEMENT` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 483 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 484 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 485 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 486 | `INIT_FORM` | PROGRAM_UNIT | – | – | – | DROPPED | navigation / not-entrable header items / :GLOBAL reset |
| 487 | `GET_NEXT_ITEM_SEQ` | PROGRAM_UNIT | – | – | – | DROPPED | never called (PRE-INSERT computes the sequence) |
| 488 | `GET_NEXT_CNTNR_SEQ` | PROGRAM_UNIT | – | – | – | DROPPED | never called (PRE-INSERT computes the sequence) |
| 489 | `EXEC_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL |
| 490 | `ADJ_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL (every module function stays enabled) |
| 491 | `INIT_REQ_REC` | PROGRAM_UNIT | – | – | – | DROPPED | never called |
| 492 | `ENABLE_REQ_NBR` | PROGRAM_UNIT | – | – | – | DROPPED | request re-query helper (spec D2) |
| 493 | `CGDV$BA_STRG_REQS_ISN_TYPE` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 494 | `CGFK$BA_STRG_REQ_ITEMS_STRD_CN` | LOV | LOV_BA_STRG_CNTNRS | – | LOV_APX.LOV_BA_STRG_CNTNRS | MAPPED | Popup LOV grid column |
| 495 | `CGFK$BA_STRG_REQ_ITEMS_PKG_TYP` | LOV | LOV_PKG_TYPES | – | LOV_APX.LOV_PKG_TYPES | MAPPED | Popup LOV grid column |
| 496 | `CGFK$BA_STRG_REQ_ITEMS_GDS_TYP` | LOV | LOV_SEA_GOODS_TYPES | – | LOV_APX.LOV_SEA_GOODS_TYPES | MAPPED | Popup LOV grid column |
| 497 | `CGFK$BA_STRG_CNTNRS_STRD_CNTNR` | LOV | LOV_CNTNR_TYPES | – | LOV_APX.LOV_CNTNR_TYPES | MAPPED | Popup LOV grid column |
| 498 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 499 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 500 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 501 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 502 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 503 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 504 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 505 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 506 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 507 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 508 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 509 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 510 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 511 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 512 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 513 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 514 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 515 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 516 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 517 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 518 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 519 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 520 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 521 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | f345 session state |
| 522 | `P_MODULE_ID` | PARAMETER | P4130_MODULE_ID | 4130 | – | MAPPED | f345 session state |
| 523 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 524 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 525 | `P_USER_ID` | PARAMETER | SSO_APP_USER | – | – | MAPPED | f345 session state |
| 526 | `P_WS_ID` | PARAMETER | P_GLOBAL_V_WS_ID | – | – | MAPPED | f345 session state |
| 527 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 528 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 529 | `P_PORT_CD` | PARAMETER | P4130_P_PORT_CD | 4130 | – | MAPPED | f345 session state |
| 530 | `P_REQ_NBR` | PARAMETER | P4130_P_REQ_NBR | 4130 | – | MAPPED | f345 session state |
| 531 | `P_REQ_DT` | PARAMETER | P4130_P_REQ_DT | 4130 | – | MAPPED | f345 session state |

Totals: 531 objects - DROPPED 433, MAPPED 98 (frame items / triggers / guards are listed only in registry/SPSS4130_registry.sql).
