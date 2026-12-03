# SPSS4120 – APEX Page Specification (step 03)

- **Form:** SPSS4120 (طلبات التخزين في منطقة الإيداع) → application **203530**, pages **4120** (`SPSS4120`) and **412001** (`SPSS4120_SEARCH`), page group `SPSS`
- **Package:** `SPSS4120` 001 · `LOV_APX` 015 · **Generator:** `scripts/gen_apex_spss4120.py` · **Export:** `apex/SPSS4120/f345_spss4120.sql` (in `apex/f203530_full.sql`)
- **Author / date:** Claude Code, 2026-12-02 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 4120 | SPSS4120 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS4120.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1, tab canvas CG$M_TAB_1) |
| 412001 | SPSS4120_SEARCH / SPSS4120-SEARCH | modal 1800×800 (page 0 SEARCH) | LOV form LOV_BA_STRG_REQS (STRG_REQ_NBR.KEY-LISTVAL, REQ_NBR_LOV_BUT, SHOW_STG_REQ_LOV) |

## 2. Page 4120 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`BA_STRG_REQS_HERO`) | Static, Hero | OLB TITLE → `FORMS_APX.HEADER_TITLE` (default «طلبات التخزين في منطقة الإيداع») |
| 10 | طلب التخزين (`BA_STRG_REQS`) | native Form region on BA_STRG_REQS, key ROWID (`P4120_ROW_ID` = P0_PAGE_PK), edit **i:u:d**, Process form | block BA_STRG_REQS |
| 20 | ملكية الطلب والإحالة (`CG_M_TAB_1`) | Tabs Container, template options `#DEFAULT#:t-TabsRegion-mod--simple` (Static ID without `$`, 2026-12-03) | tab canvas CG$M_TAB_1 |
| 20.10 | ملكية الطلب (`BA_OWNERSHIPS`) | native Form region on BA_OWNERSHIPS, key ROWID (`P4120_OWN_ROW_ID`), **fetch only** (saved by `SPSS4120.BA_OWNERSHIPS_SAVE_ROW`), slot Tabs | tab page CG$M_TAB_1_PAGE_1 |
| 20.20 | احالة من جمرك آخر (`EXT_TRNFR_SHPMTS`) | native Form region on EXT_TRNFR_SHPMTS, key ROWID (`P4120_SHPMT_ROW_ID`), **fetch only** (saved by `SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW`); tab shown for GOODS_ORIGIN_CD 3 | tab page CG$M_TAB_1_PAGE_2 |

Why the tab blocks are fetch-only: Forms commits the request and its two single-record details together, inserting or updating each; native Form DML takes the operation from the request (CREATE / SAVE), so a new ownership under an existing request (CHANGE_OWNER) or a first transfer would be an UPDATE of nothing. The SPSS2410 pattern (Initialize form + package SAVE_ROW) keeps one submit = one Forms commit.

## 3. Items

**BA_STRG_REQS** – `PORT_CD` (readonly, user's port), `L_SDP_PORT_NAME`, `REQ_STA_CD` (Display Only LOV `LOV_REQUEST_STATUS`, default 1, sent), `STRG_REQ_NBR` (Number; typed on a new record to find a request, read only once open), `STRG_REQ_DT` (Hijri text, today, read only once open), `GOODS_ORIGIN_CD` (Select List `LOV_BA_GDS_ORIGINS`, default 1, read only once open), `STRG_REQ_RMRKS` (Textarea; read only for status 4 / 6). Hidden columns `TOT_CNTNRS_QTY` (0), `STRG_DIRECTION_CD` (1), `OWNER_NAME` (copies of the ownership).

**BA_OWNERSHIPS** – `OWN_SEQ` (readonly), `DIRECTION_CD` (Select List `LOV_BA_DIRECTION_TYPES`, default 1), `OWN_DT` (Hijri, today), `NTLY_CTRY_CD` (Popup LOV `LOV_COUNTRIES`, default 100) + `L_CTRY_CRTY_ARBC_NAME`, `IMPR_NBR` (Popup LOV `LOV_IMPR`, locked unless nationality 100), `OWNERSHIPS_OWNER_NAME` (column OWNER_NAME; locked with an importer, insert only), `BUS_ID_TYPE_CD` (Popup LOV `LOV_BUS_ID_TYPES`) + name, `ID_NBR`, `ID_SUB`, `OWNER_TEL`, `OWNER_ADDRESS`, `BLUID_CD` (non-database Popup LOV `LOV_BA_BUILDING`) + `BLDG_NAME`, `WHSE_CD2` (column WHSE_CD, Popup LOV `LOV_BA_WHOUSE` of the building) + `WHSE_NAME`, `OWN_TRNFR_REF_NBR`, `OWN_TRNFR_REF_DT` (Hijri), `OWN_TRNFR_RMRKS`. All read only when `SPSS4120.BA_OWNERSHIPS_IS_READ_ONLY` (request items, or status 4 / 6, unless a change of owner is being entered).

**EXT_TRNFR_SHPMTS** – `SRCE_SAUDI_PORT_CD` (Popup LOV `LOV_SD_PORTS`, insert only) + `SDP_PORT_NAME2`, `TRNFR_REASON_CD` (Select List `LOV_EXT_SHPMT_TRNFR_REASONS`, default 1), `ORGINAL_MFST_NBR`, `ORIGINAL_MFST_DT` (Hijri, required), `ORGINAL_BL_NBR`, `TRNFR_SHPMTS_OWNER_NAME` (column OWNER_NAME; `P4120_EXT_TRNFR_SHPMTS_OWNER_NAME` > 30 bytes), `SHPMT_GNRL_DESCRPTN`, `REMARKS`.

Hidden: `ROW_ID`, `OWN_ROW_ID`, `SHPMT_ROW_ID`, `STRG_REQ_EXISTS` (N), `OWNERSHIP` (N, = :GLOBAL.OWNERSHIP), `FUNCTION_CODE`, `CONFIRM_TEXT`, `CALL_URL`, `CALL_TARGET`, `FUNCTION_MESSAGE`, `ADJ_FUNS`, `MODULE_ID`, `HERO_TITLE`, `HIJRI_DATE_FORMAT`. Duplicate Forms names: the request keeps the plain name, the detail item gets the (shortened) block: `OWNERSHIPS_OWNER_NAME`, `TRNFR_SHPMTS_OWNER_NAME`.

Search page 412001: hidden `P412001_P_PORT_CD / _P_REQ_NBR` (process PARAMETERS from page 4120: the request port, and the typed number while no request is open), search text `P412001_SEARCH`; grid columns STRG_REQ_NBR (link → page 4120, P0_PAGE_PK = URL-safe ROWID, clear cache 4120), STRG_REQ_DT, OWNER_NAME, GOODS_ORIGIN, STRG_DIRECTION, REQ_STA (meanings of CG_REF_CODES).

## 4. Page 0 toolbar

`CREATE` (no request open) inserts the request + its ownership (+ the transfer for origin 3); `SAVE` updates the request (when not query only) and inserts / updates the ownership and the transfer; `DELETE` deletes the request with its transfer and ownership (D3); `SEARCH` → 412001; `CLEAR` = KEY-CLRBLK / KEY-CLRFRM; `FUNCS` = drawer.

## 5. Functions (f345 drawer, SPSS2400 pattern)

`P4120_ADJ_FUNS` = allow-list from `SPSS4120.ADJ_FUNS`. Each code has a DA `<code> EXECUTE-FUNCTION` (FOS `CHECK_FUNCTION` → confirm text → `apex.message.confirm`) and the common DA `FUNCTION CONFIRMED` (FOS `CALL_FUNCTION` → submit `EXECUTE_FUNCTION` / redirect / new tab).

| Code | Enabled (ADJ_FUNS) | Effect |
|---|---|---|
| TRNFR2REVIEW | status 1 / 3 / 5 and request items | confirm 18-101; status 2, 18-8-5 |
| REJECT_REQ | status 2 | confirm 18-102; status 3, 18-8-6 |
| ACCEPT_REQ | status 2 and request items | confirm 18-103; status 4, 18-8-7 |
| CRRCT_REQ | always (a request open) | confirm 18-215; status 5, 18-8-8 |
| CHANGE_OWNER | a request (status 4 checked: 18-9) | confirm 18-203; `P4120_OWNERSHIP` = Y → empty ownership record; SAVE inserts it (OWN_SEQ + 1, 18-8-4) and copies owner / purpose into the request |
| OPEN_IN_ITEMS / OPEN_OUT_ITEMS | origin ≠ 1 / = 1 | module of the function with P_PORT_CD, P_REQ_NBR, P_REQ_DT |
| UPT_ITEMS_Q_WT | always | module with P_PORT_CD, P_PORT_NAME, P_REQ_STA_CD, P_STRG_REQ_NBR, P_STRG_REQ_DT, P_GOODS_ORIGIN_CD, P_STRG_REQ_RMRKS |
| PRINT_REQ | a request | report of the function (ARD link, TODO: MISSING SOURCE) |

Page Functions rows (SC_SYSTEM_OBJECTS of module SPSS4120) must exist for the codes – administrators.

## 6. Shared components (new)

LOVs `LOV_REQUEST_STATUS`, `LOV_BA_GDS_ORIGINS`, `LOV_BA_DIRECTION_TYPES`, `LOV_EXT_SHPMT_TRNFR_REASONS` (`LOV_APX.REFERENCE_CODES`), `LOV_BUS_ID_TYPES` (`LOV_APX.LOV_BUS_ID_TYPES`), `LOV_BA_BUILDING` (`LOV_APX.LOV_BA_BUILDING`, port `P_CURR_PORT_CD`), `LOV_BA_WHOUSE` (`LOV_APX.LOV_BA_WHOUSE`, port `P_CURR_PORT_CD`, building `P4120_BLUID_CD` – bound to this page). Reused: `LOV_COUNTRIES`, `LOV_IMPR`, `LOV_SD_PORTS`, page group `SPSS`.

## 7. Validations

Request: `STRG_REQ_NBR REQUIRED` / `VALIDATION` (EXECUTE_QUERY, 18-225), `STRG_REQ_DT REQUIRED` / `VALIDATION` (CREATE), `GOODS_ORIGIN_CD REQUIRED` (CREATE). Ownership (CREATE / SAVE while editable): `DIRECTION_CD REQUIRED` / `VALIDATION`, `OWN_DT REQUIRED` / `VALIDATION`, `NTLY_CTRY_CD VALIDATION` (18-204), `IMPR_NBR VALIDATION` (18-220), `OWNERSHIPS_OWNER_NAME REQUIRED` (new ownership), `BUS_ID_TYPE_CD`, `BLUID_CD`, `WHSE_CD2`, `OWN_TRNFR_REF_DT VALIDATION`. Transfer (origin 3 and transfer data): `SRCE_SAUDI_PORT_CD REQUIRED` (D8) / `VALIDATION`, `ORIGINAL_MFST_DT REQUIRED` / `VALIDATION`. Required labels without Value Required, so the EXECUTE_QUERY submit is not blocked (SPSS1600 rule).

## 8. Processes (page 4120)

Before Header: P0_PAGE_PK CHECK → PARAMETERS → P0_PAGE_PK → Initialize form BA_STRG_REQS → POST-QUERY → WHEN-CREATE-RECORD → BA_OWNERSHIPS PRE-QUERY → Initialize form BA_OWNERSHIPS → BA_OWNERSHIPS POST-QUERY → BA_OWNERSHIPS WHEN-CREATE-RECORD → EXT_TRNFR_SHPMTS PRE-QUERY → Initialize form EXT_TRNFR_SHPMTS → EXT_TRNFR_SHPMTS POST-QUERY → ADJ_FUNS → HEADER TITLE.

After Submit: EXECUTE-FUNCTION (EXECUTE_FUNCTION) → EXECUTE-QUERY (EXECUTE_QUERY) → BA_STRG_REQS PRE-INSERT (CREATE) → BA_STRG_REQS PRE-UPDATE (SAVE, request updatable) → BA_STRG_REQS PRE-DELETE (DELETE) → Process form (CREATE / SAVE updatable / DELETE) → P0_PAGE_PK (CREATE) → BA_OWNERSHIPS SAVE_ROW (CREATE / SAVE) → EXT_TRNFR_SHPMTS SAVE_ROW (CREATE / SAVE).

## 10. Dynamic actions (page 4120)

`STRG_REQ_NBR WHEN-VALIDATE-ITEM` (FOS; Y → Submit EXECUTE_QUERY, M → search dialog), `STRG_REQ_DT` / `OWN_DT` / `OWN_TRNFR_REF_DT` / `ORIGINAL_MFST_DT WHEN-VALIDATE-ITEM` (Hijri check), `GOODS_ORIGIN_CD POST-CHANGE` (one line: `$('#EXT_TRNFR_SHPMTS_tab').toggle(...)`, also on load), `DIRECTION_CD WHEN-VALIDATE-ITEM`, `NTLY_CTRY_CD WHEN-VALIDATE-ITEM` + `NTLY_CTRY_CD LOCK` (IMPR_NBR), `IMPR_NBR WHEN-VALIDATE-ITEM` + `IMPR_NBR LOCK` (owner name), `BUS_ID_TYPE_CD` / `BLUID_CD` / `WHSE_CD2` / `SRCE_SAUDI_PORT_CD WHEN-VALIDATE-ITEM` (names), 9 × `<code> EXECUTE-FUNCTION`, `FUNCTION CONFIRMED`.

## 11. Text Messages

From the three ON-ERROR triggers: `BASR_SHAG_FK`, `BASR_SDP_FK`, `REPRQ_BASR_FK`, `BOW_BASR_FK`, `OTRQ_BASR_FK`, `SRI_BASR_FK`, `BSC_BASR_FK` (request); `BOW_IMP_FK`, `BOW_CTRY_FK`, `BOW_BW_FK_02291` (BOW_BW_FK is SPSS1600's), `BOW_BIT_FK`, `BOW_BASR_FK_02291` (ownership); `TS_TM_FK`, `TS_SRC_SDP_FK`, `TS_SDP_FK`, `TS_FP_FK2`, `TS_FP_FK`, `TS_BASR_FK`, `BSC_TS_FK` (transfer). MSGGETTEXT texts from CIC_AMSG (Arabic).

## 12. Branch

After processing: back to page 4120 with the success message (the request stays current; after DELETE, P0_PAGE_PK CHECK clears the key).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Deviation | Reason |
|---|---|---|
| D1 | Source-port list = `LOV_SD_PORTS` (active ports, filtered by `P_PORT_TYPE` as on the other SPSS pages) | Forms PORTS_LOV filters `port_cd = :PARAMETER.P_CURR_PORT_CD`, a parameter SPSS4120 does not pass (an empty list) |
| D2 | Building / warehouse / importer lists use the user's port (`P_CURR_PORT_CD`); the validations use the request port | Forms passes the request port; equal for requests of the user's port (the search lists them by the header port) |
| D3 | DELETE deletes the transfer and the ownership together with the request | Forms relations are non-isolated: the user deletes the details first (KEY-DELREC of each block), then the request |
| D4 | Ownership read only when the request has items **or** status 4 / 6 (except during CHANGE_OWNER) | Forms INIT_OWNER_REC re-enables a request without items in status 4 / 6 when the cursor enters the ownership |
| D5 | Functions need an open request | Forms leaves CRRCT_REQ / UPT_ITEMS_Q_WT enabled on an empty record |
| D6 | `MTHD_SEQ`, `TRNFR_VYG_NBR`, `TRNFR_VYG_DT` of a new transfer stay NULL | as Forms (Designer marks them mandatory – DB default / trigger expected) |
| D7 | APEX texts for silent Forms failures: unknown building, missing owner on insert, an open record on CREATE, a disabled function | Forms raises FORM_TRIGGER_FAILURE / ORA-01403 without a text |
| D8 | `SRCE_SAUDI_PORT_CD` required when the transfer has data | key column (Forms would fail with ORA-01400) |
| D9 | A status function saves only the status (no pending edits) | Forms DO_KEY('COMMIT_FORM') also posts unsaved changes |
| D10 | Only the newest ownership / the first transfer of a request is shown | Forms single-record blocks could scroll to older ownerships |

## 14. Traceability (Forms object → APEX)

