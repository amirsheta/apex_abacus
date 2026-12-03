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

| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `TITLE` | BLOCK | BA_STRG_REQS_HERO | 4120 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 20 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 24 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS, list Page Functions |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `BA_STRG_REQS` | BLOCK | BA_STRG_REQS (Form on BA_STRG_REQS, key ROWID, i:u:d) | 4120 | – | MAPPED | master, single record; query only for REQ_STA_CD 4 / 6 |
| 262 | `BA_STRG_REQS.PORT_CD` | ITEM | P4120_PORT_CD | 4120 | – | MAPPED |  |
| 263 | `BA_STRG_REQS.L_SDP_PORT_NAME` | ITEM | P4120_L_SDP_PORT_NAME | 4120 | – | MAPPED |  |
| 264 | `BA_STRG_REQS.REQ_STA_CD` | ITEM | P4120_REQ_STA_CD | 4120 | – | MAPPED |  |
| 265 | `BA_STRG_REQS.STRG_REQ_NBR` | ITEM | P4120_STRG_REQ_NBR | 4120 | – | MAPPED |  |
| 266 | `BA_STRG_REQS.REQ_NBR_LOV_BUT` | ITEM | page 0 SEARCH (page 412001) | 4120 | – | MAPPED |  |
| 267 | `BA_STRG_REQS.STRG_REQ_DT` | ITEM | P4120_STRG_REQ_DT | 4120 | – | MAPPED |  |
| 268 | `BA_STRG_REQS.GOODS_ORIGIN_CD` | ITEM | P4120_GOODS_ORIGIN_CD | 4120 | – | MAPPED |  |
| 269 | `BA_STRG_REQS.STRG_REQ_RMRKS` | ITEM | P4120_STRG_REQ_RMRKS | 4120 | – | MAPPED |  |
| 270 | `BA_STRG_REQS.TOT_CNTNRS_QTY` | ITEM | P4120_TOT_CNTNRS_QTY | 4120 | – | MAPPED |  |
| 271 | `BA_STRG_REQS.STRG_DIRECTION_CD` | ITEM | P4120_STRG_DIRECTION_CD | 4120 | – | MAPPED |  |
| 272 | `BA_STRG_REQS.OWNER_NAME` | ITEM | P4120_OWNER_NAME | 4120 | – | MAPPED |  |
| 273 | `BA_STRG_REQS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 274 | `BA_STRG_REQS.POST-QUERY` | TRIGGER | POST-QUERY | 4120 | SPSS4120.POST_QUERY | MAPPED | port name |
| 275 | `BA_STRG_REQS.KEY-DELREC` | TRIGGER | BA_STRG_REQS PRE-DELETE | 4120 | SPSS4120.PRE_DELETE | MAPPED | TMPLT.KEY_DELETE_RECORD -> page 0 DELETE (confirm on page 0) |
| 277 | `BA_STRG_REQS.PRE-DELETE` | TRIGGER | BA_STRG_REQS PRE-DELETE | 4120 | SPSS4120.PRE_DELETE | MAPPED | 18-8-3 |
| 278 | `BA_STRG_REQS.PRE-INSERT` | TRIGGER | BA_STRG_REQS PRE-INSERT | 4120 | SPSS4120.PRE_INSERT | MAPPED | number in the fiscal year, owner copy, 18-8-1 |
| 279 | `BA_STRG_REQS.PRE-QUERY` | TRIGGER | EXECUTE-QUERY | 4120 | SPSS4120.PRE_QUERY | MAPPED | :GLOBAL key -> query |
| 280 | `BA_STRG_REQS.PRE-UPDATE` | TRIGGER | BA_STRG_REQS PRE-UPDATE | 4120 | SPSS4120.PRE_UPDATE | MAPPED | 18-8-2 |
| 281 | `BA_STRG_REQS.WHEN-NEW-BLOCK-INSTANCE` | TRIGGER | – | – | – | DROPPED | no business logic |
| 282 | `BA_STRG_REQS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | WHEN-CREATE-RECORD + Read Only conditions + DA GOODS_ORIGIN_CD POST-CHANGE | 4120 | SPSS4120.WHEN_CREATE_RECORD / BA_STRG_REQS_IS_READ_ONLY / BA_OWNERSHIPS_IS_READ_ONLY | MAPPED | INIT_REQ_REC, tab page 2, block operations by REQ_STA_CD |
| 286 | `BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL` | TRIGGER | SPSS4120_SEARCH (412001) | 412001 | – | MAPPED | LOV form LOV_BA_STRG_REQS |
| 287 | `BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM` | TRIGGER | STRG_REQ_NBR WHEN-VALIDATE-ITEM + validation STRG_REQ_NBR VALIDATION | 4120 | SPSS4120.STRG_REQ_NBR_VALIDATION / STRG_REQ_NBR_VALIDATE_ITEM | MAPPED | 18-225; 1 -> EXECUTE_QUERY; > 1 -> 412001 |
| 288 | `BA_STRG_REQS.REQ_NBR_LOV_BUT.WHEN-BUTTON-PRESSED` | TRIGGER | SPSS4120_SEARCH (412001) | 412001 | – | MAPPED | page 0 SEARCH |
| 289 | `BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | STRG_REQ_DT VALIDATION + DA | 4120 | FORMS_APX.HIJRI_DATE_ERROR | MAPPED | Hijri date |
| 290 | `BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | :GLOBAL.Execute_Query_Now is always 0 in this form |
| 292 | `BA_STRG_REQS.GOODS_ORIGIN_CD.POST-CHANGE` | TRIGGER | GOODS_ORIGIN_CD POST-CHANGE | 4120 | – | MAPPED | tab page 2 visible for 3 (one-line JavaScript) |
| 295 | `BA_OWNERSHIPS` | BLOCK | BA_OWNERSHIPS (Form on BA_OWNERSHIPS, key ROWID, fetch only, tab CG$M_TAB_1) | 4120 | SPSS4120.BA_OWNERSHIPS_SAVE_ROW | MAPPED | newest ownership; saved by SAVE_ROW with the request |
| 296 | `BA_OWNERSHIPS.ARBC_IMPR_NAME` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 297 | `BA_OWNERSHIPS.IMP_BUS_ID_TYPE_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 298 | `BA_OWNERSHIPS.BUS_ID` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 299 | `BA_OWNERSHIPS.BUS_ID_BRNCH` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 300 | `BA_OWNERSHIPS.IMPR_TEL_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 301 | `BA_OWNERSHIPS.OWN_SEQ` | ITEM | P4120_OWN_SEQ | 4120 | – | MAPPED |  |
| 302 | `BA_OWNERSHIPS.OWN_SEQ2` | ITEM | P4120_OWN_SEQ (LOV button -> Popup LOV) | 4120 | – | MAPPED |  |
| 303 | `BA_OWNERSHIPS.DIRECTION_CD` | ITEM | P4120_DIRECTION_CD | 4120 | – | MAPPED |  |
| 304 | `BA_OWNERSHIPS.OWN_DT` | ITEM | P4120_OWN_DT | 4120 | – | MAPPED |  |
| 305 | `BA_OWNERSHIPS.NTLY_CTRY_CD` | ITEM | P4120_NTLY_CTRY_CD | 4120 | – | MAPPED |  |
| 306 | `BA_OWNERSHIPS.NTLY_CTRY_CD2` | ITEM | P4120_NTLY_CTRY_CD (LOV button -> Popup LOV) | 4120 | – | MAPPED |  |
| 307 | `BA_OWNERSHIPS.L_CTRY_CRTY_ARBC_NAME` | ITEM | P4120_L_CTRY_CRTY_ARBC_NAME | 4120 | – | MAPPED |  |
| 308 | `BA_OWNERSHIPS.IMPR_NBR` | ITEM | P4120_IMPR_NBR | 4120 | – | MAPPED |  |
| 309 | `BA_OWNERSHIPS.IMPR_NBR2` | ITEM | P4120_IMPR_NBR (LOV button -> Popup LOV) | 4120 | – | MAPPED |  |
| 310 | `BA_OWNERSHIPS.OWNER_NAME` | ITEM | P4120_OWNERSHIPS_OWNER_NAME | 4120 | – | MAPPED |  |
| 311 | `BA_OWNERSHIPS.BUS_ID_TYPE_CD` | ITEM | P4120_BUS_ID_TYPE_CD | 4120 | – | MAPPED |  |
| 312 | `BA_OWNERSHIPS.BUS_ID_TYPE_CD2` | ITEM | P4120_BUS_ID_TYPE_CD (LOV button -> Popup LOV) | 4120 | – | MAPPED |  |
| 313 | `BA_OWNERSHIPS.L_BIT_BUS_ID_TYPE_NAME` | ITEM | P4120_L_BIT_BUS_ID_TYPE_NAME | 4120 | – | MAPPED |  |
| 314 | `BA_OWNERSHIPS.ID_NBR` | ITEM | P4120_ID_NBR | 4120 | – | MAPPED |  |
| 315 | `BA_OWNERSHIPS.ID_SUB` | ITEM | P4120_ID_SUB | 4120 | – | MAPPED |  |
| 316 | `BA_OWNERSHIPS.OWNER_ADDRESS` | ITEM | P4120_OWNER_ADDRESS | 4120 | – | MAPPED |  |
| 317 | `BA_OWNERSHIPS.OWNER_TEL` | ITEM | P4120_OWNER_TEL | 4120 | – | MAPPED |  |
| 318 | `BA_OWNERSHIPS.BLUID_CD` | ITEM | P4120_BLUID_CD | 4120 | – | MAPPED |  |
| 319 | `BA_OWNERSHIPS.BLUID_CD2` | ITEM | P4120_BLUID_CD (LOV button -> Popup LOV) | 4120 | – | MAPPED |  |
| 320 | `BA_OWNERSHIPS.BW_BLDG_CD` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 321 | `BA_OWNERSHIPS.BLDG_NAME` | ITEM | P4120_BLDG_NAME | 4120 | – | MAPPED |  |
| 322 | `BA_OWNERSHIPS.WHSE_CD2` | ITEM | P4120_WHSE_CD2 | 4120 | – | MAPPED |  |
| 323 | `BA_OWNERSHIPS.WHSE_CD22` | ITEM | P4120_WHSE_CD2 (LOV button -> Popup LOV) | 4120 | – | MAPPED |  |
| 324 | `BA_OWNERSHIPS.WHSE_NAME` | ITEM | P4120_WHSE_NAME | 4120 | – | MAPPED |  |
| 325 | `BA_OWNERSHIPS.OWN_TRNFR_REF_NBR` | ITEM | P4120_OWN_TRNFR_REF_NBR | 4120 | – | MAPPED |  |
| 326 | `BA_OWNERSHIPS.OWN_TRNFR_REF_DT` | ITEM | P4120_OWN_TRNFR_REF_DT | 4120 | – | MAPPED |  |
| 327 | `BA_OWNERSHIPS.OWN_TRNFR_RMRKS` | ITEM | P4120_OWN_TRNFR_RMRKS | 4120 | – | MAPPED |  |
| 328 | `BA_OWNERSHIPS.OWNER_STD_NAME` | ITEM | SPSS4120.BA_OWNERSHIPS_SAVE_ROW (set from the request / STR.StrFormat) | 4120 | – | MAPPED |  |
| 329 | `BA_OWNERSHIPS.BW_IMPR_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 330 | `BA_OWNERSHIPS.PORT_CD` | ITEM | SPSS4120.BA_OWNERSHIPS_SAVE_ROW (set from the request / STR.StrFormat) | 4120 | – | MAPPED |  |
| 331 | `BA_OWNERSHIPS.STRG_REQ_NBR` | ITEM | SPSS4120.BA_OWNERSHIPS_SAVE_ROW (set from the request / STR.StrFormat) | 4120 | – | MAPPED |  |
| 332 | `BA_OWNERSHIPS.STRG_REQ_DT` | ITEM | SPSS4120.BA_OWNERSHIPS_SAVE_ROW (set from the request / STR.StrFormat) | 4120 | – | MAPPED |  |
| 333 | `BA_OWNERSHIPS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 334 | `BA_OWNERSHIPS.POST-QUERY` | TRIGGER | BA_OWNERSHIPS POST-QUERY | 4120 | SPSS4120.BA_OWNERSHIPS_POST_QUERY | MAPPED | names; hidden importer look-up items dropped |
| 335 | `BA_OWNERSHIPS.PRE-QUERY` | TRIGGER | BA_OWNERSHIPS PRE-QUERY | 4120 | SPSS4120.BA_OWNERSHIPS_PRE_QUERY | MAPPED | Designer FK criteria of non-table items not needed (no query mode) |
| 337 | `BA_OWNERSHIPS.KEY-DELREC` | TRIGGER | BA_STRG_REQS PRE-DELETE | 4120 | SPSS4120.PRE_DELETE | MAPPED | ownership deleted with the request (D3) |
| 338 | `BA_OWNERSHIPS.PRE-INSERT` | TRIGGER | BA_OWNERSHIPS SAVE_ROW | 4120 | SPSS4120.BA_OWNERSHIPS_SAVE_ROW | MAPPED | OWN_SEQ, OWNER_STD_NAME, 18-8-4 |
| 339 | `BA_OWNERSHIPS.PRE-UPDATE` | TRIGGER | BA_STRG_REQS PRE-UPDATE | 4120 | SPSS4120.PRE_UPDATE | MAPPED | owner / purpose copy into the request |
| 340 | `BA_OWNERSHIPS.WHEN-CREATE-RECORD` | TRIGGER | BA_OWNERSHIPS WHEN-CREATE-RECORD | 4120 | SPSS4120.BA_OWNERSHIPS_CREATE_RECORD / BA_OWNERSHIPS_IS_READ_ONLY | MAPPED | INIT_OWNER_REC |
| 341 | `BA_OWNERSHIPS.WHEN-NEW-BLOCK-INSTANCE` | TRIGGER | – | – | – | DROPPED | no business logic |
| 342 | `BA_OWNERSHIPS.WHEN-NEW-RECORD-INSTANCE` | TRIGGER | Read Only conditions of the ownership items | 4120 | SPSS4120.BA_OWNERSHIPS_IS_READ_ONLY | MAPPED | INIT_OWNER_REC |
| 345 | `BA_OWNERSHIPS.OWN_SEQ.KEY-NEXT-ITEM` | TRIGGER | – | – | – | DROPPED | re-query of the shown ownership |
| 347 | `BA_OWNERSHIPS.DIRECTION_CD.WHEN-VALIDATE-ITEM` | TRIGGER | DIRECTION_CD VALIDATION + DA | 4120 | SPSS4120.DIRECTION_CD_VALIDATION | MAPPED |  |
| 350 | `BA_OWNERSHIPS.OWN_DT.WHEN-VALIDATE-ITEM` | TRIGGER | OWN_DT VALIDATION + DA | 4120 | FORMS_APX.HIJRI_DATE_ERROR | MAPPED |  |
| 351 | `BA_OWNERSHIPS.NTLY_CTRY_CD.KEY-LISTVAL` | TRIGGER | P4120_NTLY_CTRY_CD (Popup LOV LOV_COUNTRIES) | 4120 | – | MAPPED | CALL_CTRY_LOV |
| 352 | `BA_OWNERSHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM` | TRIGGER | NTLY_CTRY_CD VALIDATION + DAs | 4120 | SPSS4120.NTLY_CTRY_CD_VALIDATION / NTLY_CTRY_CD_VALIDATE_ITEM | MAPPED | 18-204; IMPR_NBR lock |
| 355 | `BA_OWNERSHIPS.IMPR_NBR.KEY-LISTVAL` | TRIGGER | P4120_IMPR_NBR (Popup LOV LOV_IMPR) | 4120 | – | MAPPED | LOV form LOV_IMPR |
| 356 | `BA_OWNERSHIPS.IMPR_NBR.WHEN-VALIDATE-ITEM` | TRIGGER | IMPR_NBR VALIDATION + DAs | 4120 | SPSS4120.IMPR_NBR_VALIDATION / IMPR_NBR_WHEN_VALIDATE_ITEM | MAPPED | 18-220; OWNER_NAME lock / required |
| 359 | `BA_OWNERSHIPS.BUS_ID_TYPE_CD.KEY-LISTVAL` | TRIGGER | P4120_BUS_ID_TYPE_CD (Popup LOV LOV_BUS_ID_TYPES) | 4120 | LOV_APX.LOV_BUS_ID_TYPES | MAPPED | LOV form LOV_BUS_ID |
| 360 | `BA_OWNERSHIPS.BUS_ID_TYPE_CD.WHEN-VALIDATE-ITEM` | TRIGGER | BUS_ID_TYPE_CD VALIDATION + DA | 4120 | SPSS4120.BUS_ID_TYPE_CD_VALIDATION / _VALIDATE_ITEM | MAPPED |  |
| 364 | `BA_OWNERSHIPS.BLUID_CD.KEY-LISTVAL` | TRIGGER | P4120_BLUID_CD (Popup LOV LOV_BA_BUILDING) | 4120 | LOV_APX.LOV_BA_BUILDING | MAPPED | LOV form LOV_BA_BUILDING |
| 365 | `BA_OWNERSHIPS.BLUID_CD.WHEN-VALIDATE-ITEM` | TRIGGER | BLUID_CD VALIDATION + DA | 4120 | SPSS4120.BLUID_CD_VALIDATION / BLUID_CD_WHEN_VALIDATE_ITEM | MAPPED |  |
| 368 | `BA_OWNERSHIPS.WHSE_CD2.WHEN-VALIDATE-ITEM` | TRIGGER | WHSE_CD2 VALIDATION + DA | 4120 | SPSS4120.WHSE_CD2_VALIDATION / WHSE_CD2_WHEN_VALIDATE_ITEM | MAPPED |  |
| 369 | `BA_OWNERSHIPS.WHSE_CD2.KEY-LISTVAL` | TRIGGER | P4120_WHSE_CD2 (Popup LOV LOV_BA_WHOUSE) | 4120 | LOV_APX.LOV_BA_WHOUSE | MAPPED | LOV form LOV_BA_WHOUSE |
| 374 | `BA_OWNERSHIPS.OWN_TRNFR_REF_DT.WHEN-VALIDATE-ITEM` | TRIGGER | OWN_TRNFR_REF_DT VALIDATION + DA | 4120 | FORMS_APX.HIJRI_DATE_ERROR | MAPPED |  |
| 381 | `BA_OWNERSHIPS.STRG_REQ_DT.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | hidden key copied from the request |
| 382 | `EXT_TRNFR_SHPMTS` | BLOCK | EXT_TRNFR_SHPMTS (Form on EXT_TRNFR_SHPMTS, key ROWID, fetch only, tab CG$M_TAB_1) | 4120 | SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW | MAPPED | tab shown for GOODS_ORIGIN_CD 3 |
| 383 | `EXT_TRNFR_SHPMTS.SHPMT_STA_CD` | ITEM | SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW (set on insert) | 4120 | – | MAPPED |  |
| 384 | `EXT_TRNFR_SHPMTS.SHPMT_STA_CD2` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 385 | `EXT_TRNFR_SHPMTS.SHPMT_SEQ` | ITEM | SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW (set on insert) | 4120 | – | MAPPED |  |
| 386 | `EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD` | ITEM | P4120_SRCE_SAUDI_PORT_CD | 4120 | – | MAPPED |  |
| 387 | `EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD2` | ITEM | P4120_SRCE_SAUDI_PORT_CD (LOV button -> Popup LOV) | 4120 | – | MAPPED |  |
| 388 | `EXT_TRNFR_SHPMTS.SDP_PORT_NAME2` | ITEM | P4120_SDP_PORT_NAME2 | 4120 | – | MAPPED |  |
| 389 | `EXT_TRNFR_SHPMTS.DEST_SAUDI_PORT_CD` | ITEM | SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW (set on insert) | 4120 | – | MAPPED |  |
| 390 | `EXT_TRNFR_SHPMTS.BA_PORT_CD` | ITEM | SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW (set on insert) | 4120 | – | MAPPED |  |
| 391 | `EXT_TRNFR_SHPMTS.BA_STRG_REQ_DT` | ITEM | SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW (set on insert) | 4120 | – | MAPPED |  |
| 392 | `EXT_TRNFR_SHPMTS.BA_STRG_REQ_NBR` | ITEM | SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW (set on insert) | 4120 | – | MAPPED |  |
| 393 | `EXT_TRNFR_SHPMTS.TRNFR_REASON_CD` | ITEM | P4120_TRNFR_REASON_CD | 4120 | – | MAPPED |  |
| 394 | `EXT_TRNFR_SHPMTS.ORGINAL_MFST_NBR` | ITEM | P4120_ORGINAL_MFST_NBR | 4120 | – | MAPPED |  |
| 395 | `EXT_TRNFR_SHPMTS.ORIGINAL_MFST_DT` | ITEM | P4120_ORIGINAL_MFST_DT | 4120 | – | MAPPED |  |
| 396 | `EXT_TRNFR_SHPMTS.ORGINAL_BL_NBR` | ITEM | P4120_ORGINAL_BL_NBR | 4120 | – | MAPPED |  |
| 397 | `EXT_TRNFR_SHPMTS.OWNER_NAME` | ITEM | P4120_TRNFR_SHPMTS_OWNER_NAME | 4120 | – | MAPPED |  |
| 398 | `EXT_TRNFR_SHPMTS.SHPMT_GNRL_DESCRPTN` | ITEM | P4120_SHPMT_GNRL_DESCRPTN | 4120 | – | MAPPED |  |
| 399 | `EXT_TRNFR_SHPMTS.REMARKS` | ITEM | P4120_REMARKS | 4120 | – | MAPPED |  |
| 400 | `EXT_TRNFR_SHPMTS.MTHD_SEQ` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 401 | `EXT_TRNFR_SHPMTS.TRNFR_VYG_NBR` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 402 | `EXT_TRNFR_SHPMTS.TRNFR_VYG_DT` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 403 | `EXT_TRNFR_SHPMTS.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 404 | `EXT_TRNFR_SHPMTS.POST-QUERY` | TRIGGER | EXT_TRNFR_SHPMTS POST-QUERY | 4120 | SPSS4120.EXT_TRNFR_SHPMTS_POST_QUERY | MAPPED | source port name |
| 405 | `EXT_TRNFR_SHPMTS.PRE-QUERY` | TRIGGER | EXT_TRNFR_SHPMTS PRE-QUERY | 4120 | SPSS4120.EXT_TRNFR_SHPMTS_PRE_QUERY | MAPPED | relation key |
| 406 | `EXT_TRNFR_SHPMTS.PRE-INSERT` | TRIGGER | EXT_TRNFR_SHPMTS SAVE_ROW | 4120 | SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW | MAPPED | SHPMT_SEQ (CGSP derive), destination port |
| 407 | `EXT_TRNFR_SHPMTS.KEY-DELREC` | TRIGGER | BA_STRG_REQS PRE-DELETE | 4120 | SPSS4120.PRE_DELETE | MAPPED | CGRI$CHK_EXT_TRNFR_SHPMTS; deleted with the request (D3) |
| 409 | `EXT_TRNFR_SHPMTS.WHEN-NEW-BLOCK-INSTANCE` | TRIGGER | – | – | – | DROPPED | no business logic |
| 413 | `EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD.KEY-LISTVAL` | TRIGGER | P4120_SRCE_SAUDI_PORT_CD (Popup LOV LOV_SD_PORTS) | 4120 | – | MAPPED | LOV form PORTS_LOV (D1) |
| 414 | `EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD.WHEN-VALIDATE-ITEM` | TRIGGER | SRCE_SAUDI_PORT_CD VALIDATION + DA | 4120 | SPSS4120.SRCE_SAUDI_PORT_CD_VALIDATION / SRCE_SAUDI_PORT_VALIDATE_ITEM | MAPPED |  |
| 423 | `EXT_TRNFR_SHPMTS.ORIGINAL_MFST_DT.WHEN-VALIDATE-ITEM` | TRIGGER | ORIGINAL_MFST_DT VALIDATION + DA | 4120 | FORMS_APX.HIJRI_DATE_ERROR | MAPPED |  |
| 429 | `CG$CTRL` | BLOCK | – | – | – | DROPPED | Designer canvas control block |
| 430 | `CG$CTRL.CG$PAGE_1_LIST` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 431 | `CG$CTRL.CG$WINDOWCGSO$WINDOW_1_PAGE` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 432 | `CG$CTRL.CG$LAST_CANVAS` | ITEM | – | – | – | DROPPED | not displayed (Visible = false) and not used |
| 435 | `FORM.PRE-FORM` | TRIGGER | BA_STRG_REQS WHEN-CREATE-RECORD / Read Only conditions | 4120 | – | MAPPED | PU INIT_FORM (REQ_STA_CD never entrable, :GLOBAL resets) |
| 436 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS / HEADER TITLE | 4120 | – | MAPPED | NIB frame + CG$WHEN_NEW_FORM_INSTANCE (lists = shared LOVs) |
| 439 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | FRM / server texts -> APEX error handling |
| 442 | `FORM.KEY-DELREC` | TRIGGER | BA_STRG_REQS PRE-DELETE | 4120 | SPSS4120.PRE_DELETE | MAPPED | page 0 DELETE |
| 443 | `FORM.KEY-F5` | TRIGGER | Process form / *_SAVE_ROW | 4120 | – | MAPPED | page 0 SAVE (COMMIT) |
| 454 | `FORM.KEY-EXEQRY` | TRIGGER | EXECUTE-QUERY | 4120 | SPSS4120.PRE_QUERY | MAPPED | NIB.KEY_EXEQRY |
| 455 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | SPSS4120.ADJ_FUNS | MAPPED | side menu + ADJ_FUNS |
| 467 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 468 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 469 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 470 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 471 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | FUNCTION CONFIRMED | 4120 | SPSS4120.CALL_FUNCTION | MAPPED | TMPLT dispatch |
| 472 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 473 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 474 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 475 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 476 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 477 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 478 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 479 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 480 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 481 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 482 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS, LOV_BA_DIRECTION_TYPES, LOV_EXT_SHPMT_TRNFR_REASONS | – | LOV_APX.REFERENCE_CODES | MAPPED | CG_REF_CODES lists |
| 483 | `CGFK$QRY_BA_STRG_REQS_BASR_SDP` | PROGRAM_UNIT | POST-QUERY | 4120 | SPSS4120.POST_QUERY | MAPPED |  |
| 484 | `CGFK$CHK_BA_STRG_REQS_BASR_SDP` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 485 | `CGFK$QRY_BA_OWNERSHIPS_BOW_IMP` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 486 | `CGFK$CHK_BA_OWNERSHIPS_BOW_IMP` | PROGRAM_UNIT | IMPR_NBR VALIDATION | 4120 | SPSS4120.IMPR_NBR_VALIDATION | MAPPED |  |
| 487 | `CGFK$QRY_BA_OWNERSHIPS_BOW_CTR` | PROGRAM_UNIT | BA_OWNERSHIPS POST-QUERY | 4120 | SPSS4120.BA_OWNERSHIPS_POST_QUERY | MAPPED |  |
| 488 | `CGFK$CHK_BA_OWNERSHIPS_BOW_CTR` | PROGRAM_UNIT | NTLY_CTRY_CD VALIDATION | 4120 | SPSS4120.NTLY_CTRY_CD_VALIDATION | MAPPED |  |
| 489 | `CG$SPSS4120_GLOBALS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 490 | `CGSF$CLRLU_BA_OWNERSHIPS_BOW_C` | PROGRAM_UNIT | NTLY_CTRY_CD WHEN-VALIDATE-ITEM | 4120 | SPSS4120.NTLY_CTRY_CD_VALIDATE_ITEM | MAPPED | name cleared |
| 491 | `CGFK$QRY_BA_OWNERSHIPS_BOW_BW_` | PROGRAM_UNIT | BA_OWNERSHIPS POST-QUERY | 4120 | SPSS4120.BA_OWNERSHIPS_POST_QUERY | MAPPED |  |
| 492 | `CGFK$CHK_BA_OWNERSHIPS_BOW_BW_` | PROGRAM_UNIT | WHSE_CD2 VALIDATION | 4120 | SPSS4120.WHSE_CD2_VALIDATION | MAPPED |  |
| 493 | `CGFK$QRY_BA_OWNERSHIPS_BOW_BIT` | PROGRAM_UNIT | BA_OWNERSHIPS POST-QUERY | 4120 | SPSS4120.BA_OWNERSHIPS_POST_QUERY | MAPPED |  |
| 494 | `CGFK$CHK_BA_OWNERSHIPS_BOW_BIT` | PROGRAM_UNIT | BUS_ID_TYPE_CD VALIDATION | 4120 | SPSS4120.BUS_ID_TYPE_CD_VALIDATION | MAPPED |  |
| 495 | `CGSF$CLRLU_BA_OWNERSHIPS_BOW_B` | PROGRAM_UNIT | BUS_ID_TYPE_CD WHEN-VALIDATE-ITEM | 4120 | SPSS4120.BUS_ID_TYPE_CD_VALIDATE_ITEM | MAPPED | name cleared |
| 496 | `CGFK$CHK_BA_OWNERSHIPS_BOW_BAS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 497 | `CGFK$QRY_EXT_TRNFR_SHPMTS_TS_S` | PROGRAM_UNIT | EXT_TRNFR_SHPMTS POST-QUERY | 4120 | SPSS4120.EXT_TRNFR_SHPMTS_POST_QUERY | MAPPED |  |
| 498 | `CGFK$CHK_EXT_TRNFR_SHPMTS_TS_S` | PROGRAM_UNIT | SRCE_SAUDI_PORT_CD VALIDATION | 4120 | SPSS4120.SRCE_SAUDI_PORT_CD_VALIDATION | MAPPED |  |
| 499 | `CGFK$CHK_EXT_TRNFR_SHPMTS_T2` | PROGRAM_UNIT | – | – | – | DROPPED | Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB |
| 500 | `CGSP$DERIVE_EXT_TRNFR_SHPMTS_S` | PROGRAM_UNIT | EXT_TRNFR_SHPMTS SAVE_ROW | 4120 | SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW | MAPPED | SHPMT_SEQ = MAX + 1 |
| 501 | `CGRI$CHK_BA_STRG_REQS` | PROGRAM_UNIT | BA_STRG_REQS PRE-DELETE | 4120 | SPSS4120.PRE_DELETE | MAPPED |  |
| 502 | `CGRI$CHK_EXT_TRNFR_SHPMTS` | PROGRAM_UNIT | BA_STRG_REQS PRE-DELETE | 4120 | SPSS4120.PRE_DELETE | MAPPED |  |
| 503 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 504 | `CGLY$DISPLAY_CANVASES` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 505 | `CGLY$GET_RELATED_CANVASES` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 506 | `CGLY$RAISE_CANVAS` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 507 | `CGLY$CANVAS_MANAGEMENT` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 508 | `CGBS$TOGGLE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 509 | `CGBS$SET_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 510 | `CGBS$MESSAGE_QUERY_MODE` | PROGRAM_UNIT | – | – | – | DROPPED | Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container) |
| 511 | `OPEN_IN_ITEMS` | PROGRAM_UNIT | FUNCTION CONFIRMED | 4120 | SPSS4120.CALL_FUNCTION | MAPPED | P_PORT_CD, P_REQ_NBR, P_REQ_DT of the module |
| 512 | `INIT_FORM` | PROGRAM_UNIT | Read Only conditions | 4120 | – | MAPPED | REQ_STA_CD Display Only |
| 513 | `EXEC_FUNS` | PROGRAM_UNIT | EXECUTE-FUNCTION | 4120 | SPSS4120.EXEC_FUNS / CALL_FUNCTION | MAPPED | FUNCS (page 0 drawer) + DA "<code> EXECUTE-FUNCTION" / "FUNCTION CONFIRMED" + process EXECUTE-FUNCTION |
| 514 | `CALL_CTRY_LOV` | PROGRAM_UNIT | LOV_COUNTRIES | – | LOV_APX.LOV_COUNTRIES | MAPPED | reused (SPSS1100) |
| 515 | `ADJ_FUNS` | PROGRAM_UNIT | ADJ_FUNS | 4120 | SPSS4120.ADJ_FUNS | MAPPED | allow-list P4120_ADJ_FUNS |
| 516 | `INIT_REQ_REC` | PROGRAM_UNIT | WHEN-CREATE-RECORD | 4120 | SPSS4120.WHEN_CREATE_RECORD | MAPPED |  |
| 517 | `ENABLE_REQ_NBR` | PROGRAM_UNIT | Read Only conditions | 4120 | – | MAPPED | not called in the form |
| 518 | `ENABLE_BUTTONS` | PROGRAM_UNIT | Read Only conditions | 4120 | SPSS4120.BA_OWNERSHIPS_IS_READ_ONLY | MAPPED | LOV buttons = Popup LOV items |
| 519 | `SHOW_STG_REQ_LOV` | PROGRAM_UNIT | SPSS4120_SEARCH (412001) | 412001 | – | MAPPED | LOV form LOV_BA_STRG_REQS |
| 520 | `INIT_OWNER_REC` | PROGRAM_UNIT | BA_OWNERSHIPS WHEN-CREATE-RECORD | 4120 | SPSS4120.BA_OWNERSHIPS_CREATE_RECORD / BA_OWNERSHIPS_IS_READ_ONLY | MAPPED |  |
| 521 | `CGDV$EXT_TRNFR_SHPMTS_SHPMT_ST` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 522 | `CGFK$EXT_TRNFR_SHPMTS_SRCE_SAU` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 523 | `CGFK$BA_OWNERSHIPS_BUS_ID_TYPE` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 524 | `CGFK$BA_OWNERSHIPS_WHSE_CD2` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 525 | `CGFK$BA_OWNERSHIPS_NTLY_CTRY_C` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 526 | `CGFK$BA_OWNERSHIPS_IMPR_NBR` | LOV | – | – | – | DROPPED | Designer LOV never shown (KEY-LISTVAL guard only) |
| 527 | `CG$ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 528 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 529 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 530 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 531 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 532 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 533 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 534 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 535 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 536 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages / apex.message.confirm |
| 537 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 538 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 539 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 540 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 541 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 542 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 543 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 544 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 545 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 546 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 547 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 548 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 549 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 550 | `P_CURR_PORT_CD` | PARAMETER | P_CURR_PORT_CD | – | – | MAPPED | f345 session state |
| 551 | `P_MODULE_ID` | PARAMETER | P4120_MODULE_ID | 4120 | – | MAPPED | f345 session state |
| 552 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 553 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 554 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 555 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 556 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 557 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 557 objects - DROPPED 420, MAPPED 137 (frame items / triggers / guards are listed only in registry/SPSS4120_registry.sql).
