| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | BA_STRG_REQS_HERO | 4140 | – | MAPPED | OLB title bar -> f345 hero (P0_MODULE_NAME) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 245 | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data / BA_STRG_CNTNRS - Save Interactive Grid Data | 4140 | – | MAPPED | page 0 SAVE (COMMIT) |
| 261 | `BA_STRG_REQS` | BLOCK | BA_STRG_REQS (Form on BA_STRG_REQS, key ROWID, fetch only) | 4140 | – | MAPPED | master, single record, query only; PRE-QUERY = caller parameters |
| 262 | `BA_STRG_REQS.PORT_CD` | ITEM | P4140_PORT_CD | 4140 | – | MAPPED |  |
| 263 | `BA_STRG_REQS.L_SDP_PORT_NAME` | ITEM | P4140_L_SDP_PORT_NAME | 4140 | – | MAPPED |  |
| 264 | `BA_STRG_REQS.REQ_STA_CD` | ITEM | P4140_REQ_STA_CD | 4140 | – | MAPPED |  |
| 265 | `BA_STRG_REQS.STRG_REQ_NBR` | ITEM | P4140_STRG_REQ_NBR | 4140 | – | MAPPED |  |
| 266 | `BA_STRG_REQS.REQ_NBR_LOV_BUT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 267 | `BA_STRG_REQS.STRG_REQ_DT` | ITEM | P4140_STRG_REQ_DT | 4140 | – | MAPPED |  |
| 268 | `BA_STRG_REQS.OWNER_NAME` | ITEM | P4140_OWNER_NAME | 4140 | – | MAPPED |  |
| 269 | `BA_STRG_REQS.GOODS_ORIGIN_CD` | ITEM | P4140_GOODS_ORIGIN_CD | 4140 | – | MAPPED |  |
| 270 | `BA_STRG_REQS.STRG_DIRECTION_CD` | ITEM | P4140_STRG_DIRECTION_CD | 4140 | – | MAPPED |  |
| 271 | `BA_STRG_REQS.STRG_REQ_RMRKS` | ITEM | P4140_STRG_REQ_RMRKS | 4140 | – | MAPPED |  |
| 272 | `BA_STRG_REQS.TOT_CNTNRS_QTY` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 273 | `BA_STRG_REQS.DCLTN_STATS_ISN` | ITEM | P4140_DCLTN_STATS_ISN | 4140 | – | MAPPED |  |
| 274 | `BA_STRG_REQS.ISN_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 275 | `BA_STRG_REQS.ISN_TYPE2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 276 | `BA_STRG_REQS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 277 | `BA_STRG_REQS.POST-QUERY` | TRIGGER | POST-QUERY | 4140 | SPSS4140.POST_QUERY | MAPPED | port name |
| 279 | `BA_STRG_REQS.PRE-QUERY` | TRIGGER | PARAMETERS ENTRY | 4140 | SPSS4140.PARAMETERS_ENTRY | MAPPED | parameters (the :GLOBAL fallback of the LOV form is dropped, spec D2) |
| 280 | `BA_STRG_REQS.PRE-RECORD` | TRIGGER | – | – | – | DROPPED | L_SDP_PORT_NAME disabled: readonly item |
| 281 | `BA_STRG_REQS.WHEN-CREATE-RECORD` | TRIGGER | PRE-INSERT | 4140 | SPSS4140.PRE_INSERT | MAPPED | a new request cannot be saved here (page 0 CREATE refused, spec D1) |
| 284 | `BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL` | TRIGGER | – | – | – | DROPPED | LOV form LOV_BA_STRG_REQS: request opened by SPSS4120 (spec D2) |
| 285 | `BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | request opened by SPSS4120 (spec D2) |
| 286 | `BA_STRG_REQS.REQ_NBR_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | – | – | – | DROPPED | spec D2 |
| 287 | `BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | item never entered (Insert / Update Allowed = false) |
| 288 | `BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | spec D2 |
| 290 | `BA_STRG_REQS.GOODS_ORIGIN_CD.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | tab pages CG$TAB_PAGE_1..4 not in this form; item not entrable (spec D3) |
| 296 | `BA_STRG_REQ_ITEMS` | BLOCK | BA_STRG_REQ_ITEMS (editable IG i:d in Tabs Container CG$M_TAB_1) | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | tab page CG$M_TAB_1_PAGE_1; custom DML |
| 297 | `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ` | ITEM | grid column STRD_ITEM_SEQ | 4140 | – | MAPPED |  |
| 298 | `BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 299 | `BA_STRG_REQ_ITEMS.MFST_TYPE` | ITEM | grid column MFST_TYPE | 4140 | – | MAPPED |  |
| 300 | `BA_STRG_REQ_ITEMS.MFST_NBR2` | ITEM | grid column MFST_NBR2 | 4140 | – | MAPPED |  |
| 301 | `BA_STRG_REQ_ITEMS.MFST_NBR_LOV` | ITEM | Popup LOV button of MFST_NBR2 | 4140 | – | MAPPED |  |
| 302 | `BA_STRG_REQ_ITEMS.MFST_DT2` | ITEM | grid column MFST_DT2 | 4140 | – | MAPPED |  |
| 303 | `BA_STRG_REQ_ITEMS.VYG_NBR` | ITEM | grid column VYG_NBR | 4140 | – | MAPPED |  |
| 304 | `BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME` | ITEM | grid column VSSL_ARBC_NAME | 4140 | – | MAPPED |  |
| 305 | `BA_STRG_REQ_ITEMS.ARRVL_DT` | ITEM | grid column ARRVL_DT | 4140 | – | MAPPED |  |
| 306 | `BA_STRG_REQ_ITEMS.BL_SEQ2` | ITEM | grid column BL_SEQ2 | 4140 | – | MAPPED |  |
| 307 | `BA_STRG_REQ_ITEMS.BL_SEQ_BTN` | ITEM | Popup LOV button of BL_SEQ2 | 4140 | – | MAPPED |  |
| 308 | `BA_STRG_REQ_ITEMS.BL_NBR` | ITEM | grid column BL_NBR | 4140 | – | MAPPED |  |
| 309 | `BA_STRG_REQ_ITEMS.BL_TOT_ITEMS` | ITEM | grid column BL_TOT_ITEMS | 4140 | – | MAPPED |  |
| 310 | `BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT` | ITEM | grid column BL_TOT_KG_WGT | 4140 | – | MAPPED |  |
| 311 | `BA_STRG_REQ_ITEMS.BL_ITEM_SEQ` | ITEM | grid column BL_ITEM_SEQ | 4140 | – | MAPPED |  |
| 312 | `BA_STRG_REQ_ITEMS.BL_ITEMS_SEQ_BUT` | ITEM | Popup LOV button of BL_ITEM_SEQ | 4140 | – | MAPPED |  |
| 313 | `BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD` | ITEM | grid column VBI_GDS_TYPE_CD | 4140 | – | MAPPED |  |
| 314 | `BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC` | ITEM | grid column VSSL_GDS_TYPE_DESC | 4140 | – | MAPPED |  |
| 315 | `BA_STRG_REQ_ITEMS.ITEM_GDS_DESC` | ITEM | grid column ITEM_GDS_DESC | 4140 | – | MAPPED |  |
| 316 | `BA_STRG_REQ_ITEMS.ITEM_MARK` | ITEM | grid column ITEM_MARK | 4140 | – | MAPPED |  |
| 317 | `BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD` | ITEM | grid column VBI_PKG_TYPE_CD | 4140 | – | MAPPED |  |
| 318 | `BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC` | ITEM | grid column VSSL_PKG_TYPE_DESC | 4140 | – | MAPPED |  |
| 319 | `BA_STRG_REQ_ITEMS.VBI_ACTL_QTY` | ITEM | grid column VBI_ACTL_QTY | 4140 | – | MAPPED |  |
| 320 | `BA_STRG_REQ_ITEMS.VBI_ACTL_WGT` | ITEM | grid column VBI_ACTL_WGT | 4140 | – | MAPPED |  |
| 321 | `BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ` | ITEM | grid column VBI_CNTNR_SEQ | 4140 | – | MAPPED |  |
| 322 | `BA_STRG_REQ_ITEMS.CNTNR_MRK` | ITEM | grid column CNTNR_MRK | 4140 | – | MAPPED |  |
| 323 | `BA_STRG_REQ_ITEMS.TRNFR_SRCE_SAUDI_PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 324 | `BA_STRG_REQ_ITEMS.GDS_DESC` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 325 | `BA_STRG_REQ_ITEMS.PKG_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 326 | `BA_STRG_REQ_ITEMS.ACTL_QTY` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 327 | `BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ` | ITEM | grid column STRD_CNTNR_SEQ | 4140 | – | MAPPED |  |
| 328 | `BA_STRG_REQ_ITEMS.TRNFRD_SHPMT_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 329 | `BA_STRG_REQ_ITEMS.GDS_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 330 | `BA_STRG_REQ_ITEMS.STRD_ITEM_MARK` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 331 | `BA_STRG_REQ_ITEMS.ACTL_WGT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 332 | `BA_STRG_REQ_ITEMS.PKGS_WGT_BALC` | ITEM | BA_STRG_REQ_ITEMS_SAVE_ROW (delete rule) | 4140 | – | MAPPED |  |
| 333 | `BA_STRG_REQ_ITEMS.STRG_REQ_NBR` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4140 | – | MAPPED |  |
| 334 | `BA_STRG_REQ_ITEMS.STRG_REQ_DT` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4140 | – | MAPPED |  |
| 335 | `BA_STRG_REQ_ITEMS.PORT_CD` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4140 | – | MAPPED |  |
| 336 | `BA_STRG_REQ_ITEMS.REPKG_REQ_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 337 | `BA_STRG_REQ_ITEMS.REPKG_REQ_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 338 | `BA_STRG_REQ_ITEMS.STRD_ITEM_RMRKS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 339 | `BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ` | ITEM | grid column NEW_STRD_CNTNR_SEQ | 4140 | – | MAPPED |  |
| 340 | `BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ2` | ITEM | P4140_NEW_CNTNR_SEQ (Popup LOV) | 4140 | – | MAPPED |  |
| 341 | `BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK` | ITEM | grid column L_BSC_CNTNR_MRK | 4140 | – | MAPPED |  |
| 342 | `BA_STRG_REQ_ITEMS.STRD_ITEM_STA` | ITEM | grid column STRD_ITEM_STA | 4140 | – | MAPPED |  |
| 343 | `BA_STRG_REQ_ITEMS.PKGS_QTY_BALC` | ITEM | BA_STRG_REQ_ITEMS_SAVE_ROW (attach = ACTL_QTY) | 4140 | – | MAPPED |  |
| 344 | `BA_STRG_REQ_ITEMS.ON-ERROR` | TRIGGER | SRI_VBI_FK, SRI_TS_FK, SRI_REPRQ_FK, SRI_PT_FK_02291, SRI_CHNG_BSC_FK (+ reused SRI_SGT_FK_02291, SRI_BSC_FK_02291, SRI_BASR_FK_02291, RRI_SRI_FK, OTI_SRI_FK) | – | – | MAPPED | FORMS_APX.apex_error_handler |
| 345 | `BA_STRG_REQ_ITEMS.POST-QUERY` | TRIGGER | BA_STRG_REQ_ITEMS query (outer joins VSSL_*, types, alternate container) | 4140 | – | MAPPED |  |
| 346 | `BA_STRG_REQ_ITEMS.PRE-QUERY` | TRIGGER | – | – | – | DROPPED | query by example on non-base items (IG search) |
| 347 | `BA_STRG_REQ_ITEMS.KEY-DELREC` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | grid row delete |
| 349 | `BA_STRG_REQ_ITEMS.ON-DELETE` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | BL status 33 -> 18-317, DETACH_BL_ITEMS (whole BL), activity 18-4-12 (spec D5) |
| 350 | `BA_STRG_REQ_ITEMS.ON-INSERT` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | ATTCH_BL_ITEMS (whole BL / origin 2: one item), activity 18-4-11 (spec D5) |
| 351 | `BA_STRG_REQ_ITEMS.POST-UPDATE` | TRIGGER | – | – | – | DROPPED | existing rows are not updated (spec D5) |
| 352 | `BA_STRG_REQ_ITEMS.PRE-DELETE` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | :GLOBAL.BL_SEQ of the deleted row |
| 353 | `BA_STRG_REQ_ITEMS.PRE-INSERT` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW | MAPPED | sequence of each attached item |
| 354 | `BA_STRG_REQ_ITEMS.WHEN-NEW-BLOCK-INSTANCE` | TRIGGER | – | – | – | DROPPED | re-query after an attach: the page reloads after SAVE |
| 355 | `BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | grid columns read only + MFST_TYPE default | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_IS_READ_ONLY / BL_ITEM_SEQ_IS_READ_ONLY | MAPPED | REQ_STA_CD 4 / 6; origin 2 -> type 6 (P4140_DEFAULT_MFST_TYPE) |
| 356 | `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL` | TRIGGER | – | – | – | DROPPED | LOV form LOV_BA_STRG_ITEMS (spec D4) |
| 357 | `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | key assigned on insert (display only); SRI_PK message |
| 358 | `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | spec D4 |
| 359 | `BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | – | – | – | DROPPED | spec D4 |
| 360 | `BA_STRG_REQ_ITEMS.MFST_TYPE.WHEN-VALIDATE-ITEM` | TRIGGER | BA_STRG_REQ_ITEMS MFST_TYPE VALIDATION | 4140 | SPSS4140.MFST_TYPE_VALIDATION | MAPPED | spec D10 |
| 361 | `BA_STRG_REQ_ITEMS.MFST_NBR2.KEY-LISTVAL` | TRIGGER | SPSS4140_MANIFEST_NUMBERS (Popup LOV + Additional Outputs) | – | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED | LOV form LOV_VSSL_MFSTS |
| 362 | `BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM` | TRIGGER | BA_STRG_REQ_ITEMS MFST_NBR2 VALIDATION | 4140 | SPSS4140.MFST_NBR2_VALIDATION | MAPPED | REQ_MFST_NUM 18-260 |
| 363 | `BA_STRG_REQ_ITEMS.MFST_NBR_LOV.WHEN-BUTTON-PRESSED` | TRIGGER | SPSS4140_MANIFEST_NUMBERS | – | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED | Popup LOV button |
| 364 | `BA_STRG_REQ_ITEMS.MFST_DT2.WHEN-VALIDATE-ITEM` | TRIGGER | BA_STRG_REQ_ITEMS MFST_DT2 REQUIRED | 4140 | – | MAPPED | set by the Popup LOV (readonly) |
| 367 | `BA_STRG_REQ_ITEMS.ARRVL_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | display value set by the Popup LOV |
| 368 | `BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL` | TRIGGER | LOV_STORAGE_REQUEST_BLS (Popup LOV + Additional Outputs) | – | LOV_APX.LOV_STORAGE_REQUEST_BLS | MAPPED | LOV form LOV_VSSL_BLS (spec D6) |
| 369 | `BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM` | TRIGGER | DA "BA_STRG_REQ_ITEMS BL_SEQ2 WHEN-VALIDATE-ITEM" + validation "BA_STRG_REQ_ITEMS BL_SEQ2 VALIDATION" | 4140 | SPSS4140.BL_SEQ2_WHEN_VALIDATE_ITEM / BL_SEQ2_VALIDATION | MAPPED | IS_BL_VALID + DISP_BL_DATA |
| 370 | `BA_STRG_REQ_ITEMS.BL_SEQ_BTN.WHEN-BUTTON-PRESSED` | TRIGGER | LOV_STORAGE_REQUEST_BLS | – | LOV_APX.LOV_STORAGE_REQUEST_BLS | MAPPED | Popup LOV button |
| 374 | `BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL` | TRIGGER | SPSS4140_BL_ITEMS (Popup LOV) | – | LOV_APX.LOV_MANIFEST_BL_ITEMS | MAPPED | LOV form LOV_VSSL_BL_ITEMS (spec D7) |
| 375 | `BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | DA "BA_STRG_REQ_ITEMS BL_ITEM_SEQ WHEN-VALIDATE-ITEM" + validation "BA_STRG_REQ_ITEMS BL_ITEM_SEQ VALIDATION" | 4140 | SPSS4140.BL_ITEM_SEQ_VALIDATE_ITEM / BL_ITEM_SEQ_VALIDATION | MAPPED | origin 2 item checks (spec D7) |
| 376 | `BA_STRG_REQ_ITEMS.BL_ITEMS_SEQ_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | SPSS4140_BL_ITEMS | – | LOV_APX.LOV_MANIFEST_BL_ITEMS | MAPPED | Popup LOV button |
| 397 | `BA_STRG_REQ_ITEMS.STRG_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 400 | `BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.KEY-LISTVAL` | TRIGGER | P4140_NEW_CNTNR_SEQ (Popup LOV LOV_BA_ALTERNATE_CNTNRS) | 4140 | LOV_APX.LOV_BA_ALTERNATE_CNTNRS | MAPPED | spec D8 |
| 401 | `BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | EXECUTE-FUNCTION | 4140 | SPSS4140.EXEC_FUNS | MAPPED | MV_ITEM_TO_NEW_CNTNR weight check 18-198 (spec D9) |
| 402 | `BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ2.WHEN-BUTTON-PRESSED` | TRIGGER | P4140_NEW_CNTNR_SEQ | 4140 | – | MAPPED | Popup LOV button |
| 405 | `BA_STRG_CNTNRS` | BLOCK | BA_STRG_CNTNRS (editable IG i:u:d in Tabs Container CG$M_TAB_1) | 4140 | SPSS4140.BA_STRG_CNTNRS_SAVE_ROW | MAPPED | tab page CG$M_TAB_1_PAGE_2 |
| 406 | `BA_STRG_CNTNRS.STRD_CNTNR_SEQ` | ITEM | grid column STRD_CNTNR_SEQ | 4140 | – | MAPPED |  |
| 407 | `BA_STRG_CNTNRS.STRD_CNT_LOV_BUT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 408 | `BA_STRG_CNTNRS.VSSL_MFST_NBR` | ITEM | grid column VSSL_MFST_NBR | 4140 | – | MAPPED |  |
| 409 | `BA_STRG_CNTNRS.VSSL_MFST_DT` | ITEM | grid column VSSL_MFST_DT | 4140 | – | MAPPED |  |
| 410 | `BA_STRG_CNTNRS.VSSL_CNTNR_SEQ` | ITEM | grid column VSSL_CNTNR_SEQ | 4140 | – | MAPPED |  |
| 411 | `BA_STRG_CNTNRS.VC_CNTNR_MRK` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 412 | `BA_STRG_CNTNRS.STRD_CNTNR_MRK` | ITEM | grid column STRD_CNTNR_MRK | 4140 | – | MAPPED |  |
| 413 | `BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 414 | `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD` | ITEM | grid column STRD_CNTNR_TYPE_CD | 4140 | – | MAPPED |  |
| 415 | `BA_STRG_CNTNRS.CNTNR_TYPE_LOV_BUT` | ITEM | Popup LOV button of STRD_CNTNR_TYPE_CD | 4140 | – | MAPPED |  |
| 416 | `BA_STRG_CNTNRS.VSSL_CNTNR_TYPE` | ITEM | grid column VSSL_CNTNR_TYPE | 4140 | – | MAPPED |  |
| 417 | `BA_STRG_CNTNRS.VC_ACTL_TARE_WT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 418 | `BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT` | ITEM | grid column STRD_CNTNR_TARE_WGT | 4140 | – | MAPPED |  |
| 419 | `BA_STRG_CNTNRS.VC_GOODS_WT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 420 | `BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT` | ITEM | grid column STRD_CNTNR_GDS_WGT | 4140 | – | MAPPED |  |
| 421 | `BA_STRG_CNTNRS.VC_CNTNR_RMRKS` | ITEM | grid column VC_CNTNR_RMRKS | 4140 | – | MAPPED |  |
| 422 | `BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 423 | `BA_STRG_CNTNRS.VSSL_MFST_TYPE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 424 | `BA_STRG_CNTNRS.TRNFRD_SHPMT_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 425 | `BA_STRG_CNTNRS.TRNFR_SRCE_SAUDI_PORT_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 426 | `BA_STRG_CNTNRS.STRG_REQ_NBR` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4140 | – | MAPPED |  |
| 427 | `BA_STRG_CNTNRS.STRG_REQ_DT` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4140 | – | MAPPED |  |
| 428 | `BA_STRG_CNTNRS.STRD_SEAL_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 429 | `BA_STRG_CNTNRS.STRD_CNTNR_RMRKS` | ITEM | grid column STRD_CNTNR_RMRKS | 4140 | – | MAPPED |  |
| 430 | `BA_STRG_CNTNRS.STRD_CNTNR_STA` | ITEM | grid column STRD_CNTNR_STA | 4140 | – | MAPPED |  |
| 431 | `BA_STRG_CNTNRS.PORT_CD` | ITEM | grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save | 4140 | – | MAPPED |  |
| 432 | `BA_STRG_CNTNRS.ON-ERROR` | TRIGGER | BSC_VC_FK, BSC_TS_FK_02291 (+ reused BSC_CT_FK_02291, BSC_BASR_FK_02291, SRI_BSC_FK) | – | – | MAPPED | FORMS_APX.apex_error_handler |
| 433 | `BA_STRG_CNTNRS.POST-QUERY` | TRIGGER | BA_STRG_CNTNRS query (outer joins CNTNR_TYPES, VSSL_CNTNRS) | 4140 | – | MAPPED |  |
| 434 | `BA_STRG_CNTNRS.PRE-INSERT` | TRIGGER | BA_STRG_CNTNRS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_CNTNRS_SAVE_ROW | MAPPED | STRD_CNTNR_SEQ |
| 435 | `BA_STRG_CNTNRS.PRE-QUERY` | TRIGGER | – | – | – | DROPPED | query by example on a non-base item (IG search) |
| 436 | `BA_STRG_CNTNRS.KEY-DELREC` | TRIGGER | BA_STRG_CNTNRS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_CNTNRS_SAVE_ROW | MAPPED | grid row delete (status 3) |
| 438 | `BA_STRG_CNTNRS.ON-INSERT` | TRIGGER | BA_STRG_CNTNRS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_CNTNRS_SAVE_ROW | MAPPED | only while ADD_NEW_CNTNR is allowed; status 3 |
| 439 | `BA_STRG_CNTNRS.WHEN-NEW-BLOCK-INSTANCE` | TRIGGER | – | – | – | DROPPED | ADJ_FUNS refresh (spec D8) |
| 440 | `BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | grid columns read only per row | 4140 | SPSS4140.BA_STRG_CNTNRS_IS_READ_ONLY | MAPPED | REQ_STA_CD 4 / 6, STRD_CNTNR_STA <> 3 |
| 441 | `BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL` | TRIGGER | – | – | – | DROPPED | re-query of one container (spec D4) |
| 442 | `BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | key assigned by PRE-INSERT (display only); BSC_PK message |
| 443 | `BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | spec D4 |
| 444 | `BA_STRG_CNTNRS.STRD_CNT_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | – | – | – | DROPPED | spec D4 |
| 446 | `BA_STRG_CNTNRS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | display only |
| 448 | `BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM` | TRIGGER | BA_STRG_CNTNRS STRD_CNTNR_MRK VALIDATION | 4140 | SPSS4140.STRD_CNTNR_MRK_VALIDATION | MAPPED |  |
| 451 | `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL` | TRIGGER | LOV_CNTNR_TYPES (Popup LOV column) | – | LOV_APX.LOV_CNTNR_TYPES | MAPPED |  |
| 452 | `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM` | TRIGGER | DA "BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM" + validation | 4140 | SPSS4140.CNTNR_TYPE_CD_VALIDATE_ITEM / STRD_CNTNR_TYPE_CD_VALIDATION | MAPPED |  |
| 453 | `BA_STRG_CNTNRS.CNTNR_TYPE_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | LOV_CNTNR_TYPES | – | LOV_APX.LOV_CNTNR_TYPES | MAPPED | Popup LOV button |
| 457 | `BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM` | TRIGGER | BA_STRG_CNTNRS STRD_CNTNR_TARE_WGT VALIDATION | 4140 | SPSS4140.STRD_CNTNR_TARE_WGT_VALIDATION | MAPPED |  |
| 460 | `BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM` | TRIGGER | BA_STRG_CNTNRS STRD_CNTNR_GDS_WGT VALIDATION | 4140 | SPSS4140.STRD_CNTNR_GDS_WGT_VALIDATION | MAPPED |  |
| 462 | `BA_STRG_CNTNRS.VC_CNTNR_RMRKS.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | display only (MAKE_FIELD_ENTRABLE FALSE) |
| 468 | `BA_STRG_CNTNRS.STRG_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | no business logic |
| 470 | `CG$CTRL` | BLOCK | – | – | – | DROPPED | Designer canvas control block |
| 471 | `CG$CTRL.CG$PAGE_1_LIST` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 472 | `CG$CTRL.CG$WINDOWCGSO$WINDOW_1_PAGE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 473 | `CG$CTRL.CG$LAST_CANVAS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 476 | `FORM.PRE-FORM` | TRIGGER | P4140_HIJRI_DATE_FORMAT | 4140 | – | MAPPED | INIT_FORM / date format; NIB frame dropped |
| 477 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS ENTRY / PARAMETERS / HEADER TITLE | 4140 | SPSS4140.PARAMETERS_ENTRY | MAPPED | EXECUTE_QUERY with the parameters |
| 480 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 483 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 4140 | SPSS4140.PRE_DELETE | MAPPED | page 0 DELETE refused on the header |
| 484 | `FORM.KEY-F5` | TRIGGER | BA_STRG_REQ_ITEMS - Save Interactive Grid Data / BA_STRG_CNTNRS - Save Interactive Grid Data | 4140 | – | MAPPED | page 0 SAVE (COMMIT) |
| 507 | `FORM.WHEN-TAB-PAGE-CHANGED` | TRIGGER | CG$M_TAB_1 (Tabs Container) | 4140 | – | MAPPED | APEX tabs |
| 508 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 509 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 510 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 511 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 512 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | custom-event DAs "<CODE> EXECUTE-FUNCTION" + process EXECUTE-FUNCTION | 4140 | – | MAPPED | TMPLT dispatch -> page 0 FUNCS custom events |
| 513 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 514 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 515 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 516 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 517 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 518 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 519 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 520 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 521 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 522 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 523 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS, LOV_BA_DIRECTION_TYPES, LOV_MFST_TYPES | – | LOV_APX.REFERENCE_CODES | MAPPED | reused |
| 524 | `CGFK$QRY_BA_STRG_REQS_BASR_SDP` | PROGRAM_UNIT | POST-QUERY | 4140 | SPSS4140.POST_QUERY | MAPPED |  |
| 525 | `CGFK$CHK_BA_STRG_REQS_BASR_SDP` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 526 | `CGFK$QRY_BA_STRG_REQ_ITEMS_SRI` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS query | 4140 | – | MAPPED | outer join |
| 527 | `CGFK$CHK_BA_STRG_REQ_ITEMS_SRI` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 528 | `CGFK$CHK_BA_STRG_REQ_ITEMS_2` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 529 | `CGFK$CHK_BA_STRG_REQ_ITEMS_3` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 530 | `CGFK$CHK_BA_STRG_REQ_ITEMS_4` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 531 | `CG$SPSS4140_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 532 | `CGFK$CHK_BA_STRG_REQ_ITEMS_5` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 533 | `CGFK$CHK_BA_STRG_REQ_ITEMS_6` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 534 | `CGUV$CHK_SRI_PK` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 535 | `CGFK$QRY_BA_STRG_CNTNRS_BSC_VC` | PROGRAM_UNIT | BA_STRG_CNTNRS query | 4140 | – | MAPPED | outer join |
| 536 | `CGFK$CHK_BA_STRG_CNTNRS_BSC_VC` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 537 | `CGSF$CLR_BA_STRG_CNTNRS_BSC_VC` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 538 | `CGFK$LKP_BA_STRG_CNTNRS_BSC_VC` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 539 | `CGFK$CHK_BA_STRG_CNTNRS_BSC_TS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 540 | `CGFK$CHK_BA_STRG_CNTNRS_BSC_CT` | PROGRAM_UNIT | BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM | 4140 | SPSS4140.CNTNR_TYPE_CD_VALIDATE_ITEM | MAPPED |  |
| 541 | `CGFK$CHK_BA_STRG_CNTNRS_BSC_BA` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 542 | `CGUV$CHK_BSC_PK` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 543 | `CGRI$CHK_BA_STRG_REQ_ITEMS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 544 | `CGRI$CHK_BA_STRG_CNTNRS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 545 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | SRI_PK_00001 (+ reused BSC_PK) | – | – | MAPPED | ORA-00001 texts |
| 546 | `CGLY$DISPLAY_CANVASES` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 547 | `CGLY$GET_RELATED_CANVASES` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 548 | `CGLY$RAISE_CANVAS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 549 | `CGLY$CANVAS_MANAGEMENT` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 550 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 551 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 552 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 553 | `UPDT_BL_STATUS` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW (updt_bl_status) | MAPPED |  |
| 554 | `SHOW_NEW_CNTNR_LOV` | PROGRAM_UNIT | P4140_NEW_CNTNR_SEQ | 4140 | LOV_APX.LOV_BA_ALTERNATE_CNTNRS | MAPPED |  |
| 555 | `SET_BLOCK_ITEMS` | PROGRAM_UNIT | grid column read-only conditions | 4140 | – | MAPPED |  |
| 556 | `MOVE_ALL_CNTNR_ITEMS` | PROGRAM_UNIT | EXECUTE-FUNCTION | 4140 | SPSS4140.EXEC_FUNS | MAPPED | function MV_ALL_ITEMS_TO_NEW_CNTNR |
| 557 | `INIT_FORM` | PROGRAM_UNIT | – | – | – | DROPPED | navigation / not-entrable header items / :GLOBAL reset |
| 558 | `GET_NEXT_ITEM_SEQ` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4140 | SPSS4140.next_item_seq (private) | MAPPED |  |
| 559 | `GET_NEXT_CNTNR_SEQ` | PROGRAM_UNIT | BA_STRG_CNTNRS - Save Interactive Grid Data | 4140 | SPSS4140.next_cntnr_seq (private) | MAPPED |  |
| 560 | `EXEC_FUNS` | PROGRAM_UNIT | custom-event DAs "<CODE> EXECUTE-FUNCTION" + process EXECUTE-FUNCTION | 4140 | SPSS4140.CHECK_FUNCTION / EXEC_FUNS | MAPPED | 4 functions |
| 561 | `DISP_BL_DATA` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS BL_SEQ2 WHEN-VALIDATE-ITEM | 4140 | SPSS4140.BL_SEQ2_WHEN_VALIDATE_ITEM | MAPPED |  |
| 562 | `DETACH_BL_ITEMS` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW (detach_bl_items) | MAPPED |  |
| 563 | `CNTNR_UNPACK` | PROGRAM_UNIT | EXECUTE-FUNCTION | 4140 | SPSS4140.EXEC_FUNS | MAPPED | function CNTNR_UNPACK |
| 564 | `ATTCH_BL_ITEMS` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS - Save Interactive Grid Data | 4140 | SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW (attach_bl_items) | MAPPED |  |
| 565 | `ADJ_FUNS` | PROGRAM_UNIT | custom-event DAs "<CODE> EXECUTE-FUNCTION" + process EXECUTE-FUNCTION | 4140 | SPSS4140.CHECK_FUNCTION | MAPPED | run-time checks (spec D8) |
| 566 | `INIT_REQ_REC` | PROGRAM_UNIT | – | – | – | DROPPED | never called |
| 567 | `ENABLE_REQ_NBR` | PROGRAM_UNIT | – | – | – | DROPPED | request re-query helper (spec D2) |
| 568 | `SHOW_VSSL_MNFST_LOV` | PROGRAM_UNIT | SPSS4140_MANIFEST_NUMBERS | – | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED |  |
| 569 | `REQ_MFST_NUM` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS MFST_NBR2 VALIDATION | 4140 | SPSS4140.MFST_NBR2_VALIDATION | MAPPED | 18-260 |
| 570 | `MNFST_LOV` | PROGRAM_UNIT | SPSS4140_MANIFEST_NUMBERS | – | LOV_APX.LOV_MANIFEST_NUMBERS | MAPPED |  |
| 571 | `IS_BL_VALID` | PROGRAM_UNIT | BA_STRG_REQ_ITEMS BL_SEQ2 VALIDATION | 4140 | SPSS4140.BL_SEQ2_VALIDATION (bl_error) | MAPPED |  |
| 572 | `SHOW_BA_CNTNR_LOV` | PROGRAM_UNIT | P4140_NEW_CNTNR_SEQ | 4140 | LOV_APX.LOV_BA_ALTERNATE_CNTNRS | MAPPED |  |
| 573 | `CGDV$BA_STRG_CNTNRS_VSSL_MFST_` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 574 | `CGFK$BA_STRG_CNTNRS_STRD_CNTNR` | LOV | LOV_CNTNR_TYPES | – | LOV_APX.LOV_CNTNR_TYPES | MAPPED | Popup LOV grid column |
| 575 | `CGFK$BA_STRG_CNTNRS_VC_CNTNR_R` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 576 | `CGFK$BA_STRG_REQ_ITEMS_NEW_STR` | LOV | LOV_BA_ALTERNATE_CNTNRS | – | LOV_APX.LOV_BA_ALTERNATE_CNTNRS | MAPPED | Popup LOV page item P4140_NEW_CNTNR_SEQ (function DAs) |
| 577 | `CGFK$BA_STRG_REQ_ITEMS_MFST_TY` | LOV | SPSS4140_MANIFEST_NUMBERS / LOV_STORAGE_REQUEST_BLS / SPSS4140_BL_ITEMS | – | LOV_APX | MAPPED | replaced by the Popup LOVs of MFST_NBR2 / BL_SEQ2 / BL_ITEM_SEQ |
| 578 | `CGDV$BA_STRG_REQS_ISN_TYPE` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 579 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 580 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 581 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 582 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 583 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 584 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 585 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 586 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 587 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 588 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 589 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 590 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 591 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 592 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 593 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 594 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 595 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 596 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 597 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 598 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 599 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 600 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 601 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 602 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | f345 session state |
| 603 | `P_MODULE_ID` | PARAMETER | P4140_MODULE_ID | 4140 | – | MAPPED | f345 session state |
| 604 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 605 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 606 | `P_USER_ID` | PARAMETER | SSO_APP_USER | – | – | MAPPED | f345 session state |
| 607 | `P_WS_ID` | PARAMETER | P_GLOBAL_V_WS_ID | – | – | MAPPED | f345 session state |
| 608 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 609 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 610 | `P_PORT_CD` | PARAMETER | P4140_P_PORT_CD | 4140 | – | MAPPED | f345 session state |
| 611 | `P_REQ_DT` | PARAMETER | P4140_P_REQ_DT | 4140 | – | MAPPED | f345 session state |
| 612 | `P_REQ_NBR` | PARAMETER | P4140_P_REQ_NBR | 4140 | – | MAPPED | f345 session state |

Totals: 612 objects - DROPPED 468, MAPPED 144 (frame items / triggers / guards are listed only in registry/SPSS4140_registry.sql).
