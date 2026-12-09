# SPSS7504 – APEX page spec (step 03)

Form SPSS7504 "اختيار الحاويات المطلوب فحصها بالأشعة" (Forms version 23). Modules: 5872 (supervisor), 5932 (group head,
`P_OPRTN_MODE` 2), 6653 (export, `P_DCLTN_MODE` 2). Package `SPSS7504` 001, generator `scripts/gen_apex_spss7504.py`
(cloned from SPSS7502), export `apex/SPSS7504/f345_spss7504.sql`. 2026-12-09.

## 1. Pages
| Page | Name | Content |
|---|---|---|
| 7504 | SPSS7504 | main page (no search page: the declaration key items are the search) |

## 2. Layout of page 7504
1. Hero + `PAGE_MESSAGE` region (SAS / risk alerts of the page load).
2. Form region `DCLTN` (query only, DECLARATIONS, key ROWID = `P0_PAGE_PK`): `PORT_CD4` (Popup LOV_SD_PORTS → name),
   `DCLTN_ISN2`, `DCLTN_TYPE_CD` (1, export mode 3), `DCLTN_NBR`, `DCLTN_DT` (Hijri), status / type / agent, handling
   company `PORT_CNTRCTR_CD` (Popup LOV_PORT_CONTRACTORS → `PORT_CNTRCTR_ANAME`), counts `CNTNR_COUNT` /
   `CNTNR_COUNT2` (+ label) / `TOT_CNTNR_COUNT`. Button `EXECUTE_QUERY` (Enter in the key items submits too).
3. Tabs Container `CG_M_TAB_1` (Forms tab canvas): tab "الوارد" (grids SDO, SEA_DLVY_ITEMS, import mode) and tab "الصادر"
   (grids E_VSSL_BLS, E_VSLL_BL_ITEMS, export mode). The item grids show the columns اشعه (pending tick from
   the collection) / يدوي / وسائل and a link column "اختيار" → `P7504_CNTNR_PK`.
4. Region `CONTAINER` (current container): number, sequence, type, X-ray / manual / live-means marks, remarks
   `INSPCT_RMRKS`, button `TOGGLE_XRAY` (only when `SELECT_ALLOWED = 'Y'`).
5. Region Display Selector `DCLTN_DETAILS` (Show All): grids `VC_INSPCTS` (history of the current container + risk
   message) and `DCLTN_ITEMS`.
6. Page 0 SAVE = `SAVE_SELECTION`; drawer functions (18 codes) = DA `custom:<CODE>` → FOS `CHECK_FUNCTION` → confirm →
   submit `EXECUTE_FUNCTION` → `EXEC_FUNS`.

## 3. Pending ticks (D1)
Collection `COLLECTION_XRAY_SELECTION`: c001 container ROWID, c002 ticked Y/N, c003 tick allowed Y/N, c004 saved Y/N,
c010 declaration ROWID. `SELECTION_INITIALIZE` rebuilds it when the declaration changes (every allowed container
ticked, as the Forms POST-QUERY / AUTO_SELECT_ALL_CNTNR); `SELECTION_APPLY` writes the differences (insert 5/9, and 0/0
when `XRAY_MAKECASE_FLAG = 'N'`; untick deletes the rows) on SAVE and before every function.

## 4. Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | ticks are uncommitted rows of VSSL_CNTNR_INSPCTS | collection, written on SAVE / function | decision of the conversion |
| D2 | LOV_DCLTN.fmx when a number has several declarations | message asking for the date | pending |
| D3 | counts by inspection rows of the items | counts from the collection | pending check |
| D4 | untick deletes every inspection row of the container | kept as in Forms | needs business confirmation |
| D5 | HAND / ISD differ between import and export | kept as in Forms | – |
| D6 | reasons form SPSS7507 | not converted: MANUAL / ISD / CHANGE functions refused until reasons exist | pending |
| D7 | DISPLAY_BL_ROUTES, TRNFR_DCLTN_TO_BANK1/2, DISP/CHNG_MANUAL_RESONS open forms | message "not converted" | pending |
| D8 | PRINT_DEC_CNTNRS report | checks + DECINI message only, no report | pending |
| D9 | LOV_PORT_DSC_AREA.fmx | Popup LOV_PORT_CONTRACTORS; DSCHRG_AREA_CD keeps the SDO value | pending check |
| D10 | CANCEL_XRAY_AFTER_MANUAL; XRAY_AFTER_DOOR | message only; always disabled (as ADJ_FUNS) | as Forms |
| D11 | INTRFACE.FLASH_ALERT | page message | – |

## 5. Admin set-up
Grants to LIB_APX_USR on DECLARATIONS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS,
VSSL_CNTNR_INSPCTS, VSSL_CNTNRS_RISK_MSGS, DCLTN_ITEMS, PORT_CONTRACTORS, GNRL, INTRFACE; module rows 5872 / 5932 / 6653
with their SC_PORT_SETTING parameters P_OPRTN_MODE / P_DCLTN_MODE (application items or page items
`P7504_P_OPRTN_MODE` / `P7504_P_DCLTN_MODE`).
