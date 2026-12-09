# SPSS7505 – APEX page spec (step 03)

Form SPSS7505 "استعراض صورة الفحص بالأشعة" (Forms version 13). Modules: 5855 (import, `P_DCLTN_MODE` 1), 6655 (export,
`P_DCLTN_MODE` 2), 10717 (transhipment, "الاستعلام عن الحاويات المحولة للاشعه (مسافنة)"). Functions 9239 / 10718
`SPSS7505F1` (طباعة صورة الفحص بالأشعة) and 9240 / 10719 `SPSS7505F2` (طباعة نتيجة الفحص بالأشعة). Package `SPSS7505` 001,
LOV_APX 033 (new `LOV_XRAY_CNTNRS`), generator `scripts/gen_apex_spss7505.py` (cloned from SPSS7501), export
`apex/SPSS7505/f345_spss7505.sql`. 2026-12-09. The whole form is query only.

## 1. Pages
| Page | Name | Content |
|---|---|---|
| 7505 | SPSS7505 | main page (no search page: the search region is the Forms enter-query of VC) |

## 2. Layout of page 7505
1. Hero + `PAGE_MESSAGE` region (information texts of the page load).
2. Static region `SEARCH_BLK`:
   - `SEARCH_XRAY_CNTNR` Popup LOV `SPSS7505_XRAY_CONTAINERS` = `LOV_APX.LOV_XRAY_CNTNRS` (LOV form LOV_XRAY_CNTNRS,
     R = ROWID of VSSL_CNTNRS); choosing a row submits `EXECUTE_QUERY`.
   - `SEARCH_MANIFEST` Popup LOV `SPSS7505_MANIFESTS` = `LOV_APX.VESSEL_MANIFESTS` (port `P_CURR_PORT_CD`, type
     `P7505_SEARCH_MFST_TYPE` = 2 in export mode, else 1) and `SEARCH_CNTNR_SEQ` Popup LOV `SPSS7505_CONTAINERS` =
     `LOV_APX.LOV_VSSL_CNTNRS` (cascade on the manifest); choosing a container submits `EXECUTE_QUERY`.
   - Button `EXECUTE_QUERY` → validation `CNTNR_SEQ2 VALIDATION` + process `CNTNR_SEQ2 KEY-NEXT-ITEM` → `P0_PAGE_PK`.
3. Form region `VC` (query only, VSSL_CNTNRS, key ROWID = `P0_PAGE_PK`): `MFST_NBR3`, `MFST_DT3` (Hijri), `CNTNR_SEQ2`,
   `CNTNR_MRK`, `L_CNTT_CNTNR_TYPE`, `CNTNR_STATUS` (process `VC POST-QUERY`).
4. Tabs Container `CG_M_TAB_1` (Forms tab canvas): tab "الوارد" (grids `VBI`, `SEA_DLVY_ITEMS`; shown unless
   `P_DCLTN_MODE` = 2) and tab "الصادر" (grid `E_VSSL_BL_ITEMS`; `P_DCLTN_MODE` = 2) - PRE-FORM SET_TAB_PAGE_PROPERTY.
5. Region Display Selector `VC_DETAILS` (Show All): grids `DCLTN_ITEMS` and `XRAY_IMG_BLK`.
6. Drawer functions `SPSS7505F1` / `SPSS7505F2` = DA `custom:<CODE>` → FOS `CHECK_FUNCTION` → `CALL_FUNCTION`
   (message "not converted", D8).

## 3. Caller parameters
`P7505_P_MFST_PORT_CD`, `P_MFST_TYPE`, `P_MFST_NBR`, `P_MFST_DT` (Hijri text), `P_CNTNR_SEQ` (Per Request; process
`PARAMETERS ENTRY` only when all are given) and `P7505_P_DCLTN_ISN` / `P_STATS_ISN` (Per Session; process
`WHEN-NEW-FORM-INSTANCE` + filter of the X-ray list). Module parameters `P7505_P_DCLTN_MODE` (SC_PORT_SETTING) and
`P7505_P_MOSAFANEH` (default 0).

## 4. Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | VC is queried in enter-query mode on its own items (MFST_NBR3 / MFST_DT3 / CNTNR_SEQ2) | search region with Popup LOVs; VC fields read-only | decision of the conversion |
| D2 | mark typed in CNTNR_MRK filters LOV_XRAY_CNTNRS; consecutive duplicate marks skipped (PREV_CNT_MARK) | the mark is the Popup LOV search; duplicates of other scans are listed | pending check |
| D3 | caller declaration with X-ray images opens LOV_XRAY_CNTNRS at once | information message; the Popup LOV is filtered by the declaration | pending check |
| D4 | DCLTN_ITEMS / XRAY_IMG_BLK / SEA_DLVY_ITEMS follow the current detail row | grids show the rows of the whole container (every declaration; column رقم البيان added) | decision of the conversion |
| D5 | SHOW_IMAGE reads the file XRAY_IMAGE_PATH (READ_IMAGE_FILE); SHOW_PIC calls SPSS7506 | path / file name / scan id shown; no image, SPSS7506 not converted | **needs decision** (where the image is served from) |
| D6 | module 10717 (transhipment) sets P_MOSAFANEH? no SC_PORT_SETTING row found | `P7505_P_MOSAFANEH` default 0 → the transhipment filter (STRG_LOC_CD 3) never applies | **needs decision** (add row 10717 P_MOSAFANEH = 1) |
| D7 | VC.PRE-QUERY uses :GLOBAL.CNTNR_PORT_CD (set by the caller) | caller `P_MFST_PORT_CD` is the port filter | pending check |
| D8 | CALL_SPSS7505F1 / F2 build a parameter list and run nothing in the XML (TMPLT runs the report) | message "report not converted" | pending (reports) |
| D9 | GET_ORG_DCLTN_STATUS: `ROWNUM = 1 ORDER BY SUSPN_SEQ DESC` (any one suspension row) | kept as in Forms | as Forms – suggestion: latest SUSPN_SEQ |
| D10 | manifest LOV of Forms always type 1 (CALL_VSSL_MNFST_LOV(port, 1)) also in export mode | type 2 in export mode (as KEY-NEXT-ITEM sets P_MFST_TYPE 2) | pending check |

## 5. Admin set-up
Grants to LIB_APX_USR: SELECT on VSSL_CNTNRS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS,
DECLARATIONS, DCLTN_STATUS, DCLTN_SUSPNS, DCLTN_ITEMS, CNTNR_TYPES, CG_REF_CODES, VSSL_CNTNR_INSPCTS,
XRAY_CNTNR_INSPCTS, IMPORTERS, FORIEGN_PORTS, COUNTRIES, MEASURE_UNITS. Compile LOV_APX 033 (rollback v032) and SPSS7505 001.

## 6. Trace (Forms → APEX)
| Forms | APEX |
|---|---|
| FORM.PRE-FORM (tab pages) | conditions of the tab regions |
| FORM.WHEN-NEW-FORM-INSTANCE | processes `PARAMETERS ENTRY`, `WHEN-NEW-FORM-INSTANCE` |
| VC.PRE-QUERY / CNTNR_SEQ2.KEY-NEXT-ITEM / SHOW_CNTNR_LOV / SHOW_VSL_MNFST | `SEARCH_MANIFEST`, `SEARCH_CNTNR_SEQ`, process `CNTNR_SEQ2 KEY-NEXT-ITEM` |
| CNTNR_MRK.KEY-NEXT-ITEM / SHOW_XRAY_CNTNR / PU CALL_LOV_XRAY_CNTNR | `SEARCH_XRAY_CNTNR` + DA `SEARCH_XRAY_CNTNR WHEN-LIST-CHANGED` |
| VC.POST-QUERY, PU GET_CNTNR_STATUS | `SPSS7505.VC_POST_QUERY` |
| VC.ON-POPULATE-DETAILS, *.WHEN-NEW-RECORD-INSTANCE, WHEN-NEW-ITEM-INSTANCE | grid queries (D4) |
| VBI / SEA_DLVY_ITEMS / E_VSSL_BL_ITEMS / DCLTN_ITEMS POST-QUERY | joins of the grid SQL; `SPSS7505.DECLARATION_STATUS_DESC` |
| XRAY_IMG_BLK.POST-QUERY SHOW_IMAGE, SHOW_PIC | columns of `XRAY_IMG_BLK` (D5) |
| PU ADJ_FUNS / EXEC_FUNS / CALL_SPSS7505F1 / F2 | `ADJ_FUNS`, `CHECK_FUNCTION`, `CALL_FUNCTION` (D8) |
| ON-ERROR of the blocks | not needed (no DML) |
| CG$ / CGLY$ / CGBS$ canvas and query-mode units, KEY-* NIB triggers | page 0 toolbar / not needed |
