# SPSS7502 – APEX page specification (step 03)

Form **SPSS7502** – مراجعة وتسجيل نتيجة المعاينة اليدوية لحاويات بيان محدد (manual inspection result of the containers of one
declaration). Author: Claude Code, 2026-12-09. Package `SPSS7502` version 001. Generator `scripts/gen_apex_spss7502.py`.
Export `apex/SPSS7502/f345_spss7502.sql` (imported only through `apex/f203530_full.sql`). Forms version 1 (no `current_ver`).

## 1. Modules and parameters

| Module | P_OPRTN_MODE | P_DCLTN_MODE | Operation |
|---|---|---|---|
| 5549 | 5 | 1 (import) | inspector: manual inspection result (INSPCT_ACTN_CD 2) |
| 5550 | 6 | 1 | supervisor: confirmation of the manual inspection (INSPCT_ACTN_CD 4) |
| 6651 | 5 | 2 (export) | as 5549, export declaration |
| 6652 | 6 | 2 | as 5550, export declaration |

`P7502_P_OPRTN_MODE` / `P_WORK_MODE` / `P_DCLTN_MODE` are set by the process MODULE NAME (Per Session). The caller parameter
`P_DCLTN_ISN` = `P7502_P_DCLTN_ISN` (Per Request; process PARAMETERS ENTRY only when set).

## 2. Page layout (page 7502, no search page)

| Seq | Region (Static ID) | Type | Source |
|---|---|---|---|
| 5 | DCLTN_HERO | hero | TITLE |
| 6 | PAGE_MESSAGE | static, when `P7502_PAGE_MESSAGE` is set | STR.DISPALERT of the page load |
| 10 | DCLTN | native Form, query only, DECLARATIONS key ROWID; key items = the search; button EXECUTE_QUERY | block DCLTN |
| 20 | CG_M_TAB_1 | Tabs Container (Forms tab canvas), when P0_PAGE_PK | CG$M_TAB_1 |
| 20.10 | CG_M_TAB_1_PAGE_1 (import) | read-only grids SDO, SEA_DLVY_ITEMS (link column الفحص) | tab page 1 |
| 20.20 | CG_M_TAB_1_PAGE_2 (export) | read-only grids E_VSSL_BLS, E_VSLL_BL_ITEMS (link column الفحص) | tab page 2 |
| 30 | CONTAINER | static: CNTNR_MRK, CNTNR_SEQ, L_CNTT_CNTNR_TYPE of the chosen container | current item record |
| 40 | VC_INSPCTS | read-only grid, sorted INSPCT_ACTN_SEQ DESC | saved records |
| 60 | VC_INSPCTS_NEW (when INSPECTION_ALLOWED = Y) | static: new record + button SAVE_INSPECTION | new record |

Shared components: static LOVs `LOV_MANUAL_INSPECTION_RESULTS` (0-5, RSTRCT_LIST_VALUES of modes 5/6) and
`LOV_INSPECTION_STATUS` (new); reused `LOV_SD_PORTS` (PORTS_LOV → Popup LOV of PORT_CD4, output PORT_NAME) and
`LOV_INSPECTION_ACTIONS` (SPSS7501). LOV_APX / FORMS_APX unchanged.

## 3. Keys

`P0_PAGE_PK` = ROWID of DECLARATIONS; `P7502_CNTNR_PK` = ROWID of VSSL_CNTNRS (Per Session, set by the link column of the
item grids in URL-safe form). Both are decoded and checked in the Before Header processes `P0_PAGE_PK CHECK` /
`CNTNR_PK CHECK` (the container must belong to the declaration shown).

## 4. Processes

Before Header: 5 PAGE MESSAGE · 10 P0_PAGE_PK CHECK · 15 PARAMETERS · 18 PARAMETERS ENTRY · 20 CNTNR_PK CHECK ·
40 P0_PAGE_PK · 45 Initialize form DCLTN · 47 DCLTN_TYPE_CD DEFAULT (export: 3) · 50 DCLTN POST-QUERY ·
60 CONTAINER POST-QUERY · 70 VC_INSPCTS WHEN-CREATE-RECORD · 110 HEADER TITLE.
After Submit: 10 DCLTN EXECUTE-QUERY · 20 VC_INSPCTS PRE-INSERT · 30 VC_INSPCTS INSERT · 40 INSPECTION CLEAR; branch to 7502.
Validations: PORT_CD4, DCLTN_TYPE_CD, DCLTN_DT (EXECUTE_QUERY); INSPCT_RESULT_CD (SAVE_INSPECTION).
DAs: DCLTN KEY-ENTER, PORT_CD4 / DCLTN_TYPE_CD / INSPCT_RESULT_CD WHEN-VALIDATE-ITEM, SAVE_INSPECTION confirm,
DSP_CNTNR_XRAY_IMG EXECUTE-FUNCTION.

## 5. Deviations

| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | Master-detail: SDO → SEA_DLVY_ITEMS, E_VSSL_BLS → E_VSLL_BL_ITEMS (items of the current master row) | the item grids show the items of every delivery order / BL of the declaration (DO_NBR / BL_SEQ columns) | to confirm at UAT |
| D2 | several declarations of a number → LOV form LOV_DCLTN.fmx | the date DCLTN_DT narrows them, else a message asks for the date / initial number | LOV form not converted |
| D3 | current record of the item block = the container of VC_INSPCTS | link column «فحص» of the item grids sets P7502_CNTNR_PK | – |
| D4 | PRE-INSERT asks the same confirm twice (the second only skips the X-ray call) | one confirm on the SAVE_INSPECTION button | – |
| D5 | XRAYHOST.setEWSResultCall(:VC_INSPCTS.XRAY_SCAN_ID ...) – the scan id of the new record is never set | passed NULL, as Forms; signature of the DB package to be checked (TODO) | **decision needed** |
| D6 | mode 5, XRAY_CNFRM_USR_EXIST = 'N': the second check (last action 3) overrides the first (last action 1); 'Y': no check | kept as Forms (net: allowed only after action 3) | **decision needed** |
| D7 | SET_COLOR / CNTNR_RESULT_COLOR visual attributes | result shown as text (LAST_INSPCT_RESULT column) | – |
| D8 | EXEC_FUNS DSP_CNTNR_XRAY_IMG calls the image form | message "not converted" | form not converted |
| D9 | VC_INSPCTS.PORT_CD = SEA_DLVY_ITEMS.PORT_CD (delivery port) | container key from VSSL_BL_ITEMS / VSSL_CNTNRS (manifest port) | to confirm |
| D10 | DCLTN_TYPE_CD LOV on DCLTN_TYPES (codes only) | Number Field, type name shown after the query | – |

## 6. Administration

Grants listed in the package spec header; X-ray web service ACL for XRAYHOST (as SPSS7501). Menu entries 5549 / 5550 /
6651 / 6652 need `SYS_OS_FILE_NAME = SPSS7502` (already in SC_SYSTEM_OBJECTS).
