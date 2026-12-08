# SPSS7200 — APEX page spec (load permits of transhipment / بيانات تصاريح تحميل المسافنة)

Source: `work/SPSS7200/digest.txt` (SPSS7200.fmb, `:GLOBAL.current_ver` 5). Target: app 203530 (SPSS), APEX 21.2, DB 12.1.0.2.
Generator: `scripts/gen_apex_spss7200.py` → `apex/SPSS7200/f345_spss7200.sql` (imported through `apex/f203530_full.sql`).
Package: `plsql/SPSS7200/spss7200_spec.sql` / `_body.sql` version 001 (NOT COMPILED). LOV_APX unchanged (031).

## 1. Pages
| Page | Name | Content |
|---|---|---|
| 7200 | SPSS7200 | hero, Form region LOAD_PERMITS (i:u:d, key ROWID), Tabs Container CG_M_TAB_1 |
| 720001 | SPSS7200_SEARCH | permits (LOV form LOV_SEA_LOAD_PERMITS): port of the user, agent user → own permits; one search text |

Module 2299 (SC_SYSTEM_OBJECTS, parent 2261), page group SPSS.

## 2. Layout of page 7200
- **LOAD_PERMITS** (Form region): PORT_CD (Popup LOV_SD_PORTS → SDP_PORT_NAME), SHPG_AGNT_NBR (LOV_SHPG_AGNTS → AGNT_ARBC_NAME),
  MFST_TYPE (static 2 / 5, default 5), MFST_NBR (SPSS7200_MANIFEST_NUMBERS → MFST_DT, ship, arrival, departure), SHIP_CD,
  PERMIT_NBR / PERMIT_DT (read only), PYMT_STA_CD (display), CTRY_CD (LOV_COUNTRIES → CRTY_ARBC_NAME), FRGN_PORT_CD
  (SPSS7200_FOREIGN_PORTS → PORT_ENG_NAME), totals LP_TOT_*, LP_STRG_FEES, DOC_INS_* / EDI_* (shown when present).
- **CG_M_TAB_1** (Tabs Container, shown with a record):
  1. *CG_M_TAB_1_PAGE_1* — add-BL items IN_MFST_TYPE (1 / 4), IN_MFST_NBR (SPSS7200_IMPORT_MANIFESTS), IN_MFST_DT,
     IN_BL_SEQ (SPSS7200_MANIFEST_BLS), button ADD_BL; IG **TRANSHP_ITEMS** (u:d): OUT_CNTNR_SEQ = Popup LOV
     SPSS7200_CONTAINERS with outputs OUT_CNTNR_MRK / OUT_CNTNR_TYPE.
  2. IG **BL_STRG_FEES** (u): EXMTN_DAYS / EXMTN_REASON editable only after STRG_EXMT.
  3. Static **TRNSHP_STRG_WVRS**: collection order, receipt, bank, waiver (display). Tab 3 shown when
     `STORAGE_TABS_VISIBLE` (status 3 / 4 or fees > 0).
- Read only: header items when `P7200_QUERY_ONLY = 'Y'` (MAKE_BLOCK_QUERY_ONLY rules, `RECORD_STATE`); agent / manifest /
  country / port also when `HEADER_LOCKED` (permit has items, until UPDT_PERMIT_HDR). Server repeats every check.

## 3. Processes (order)
Before Header: P0_PAGE_PK CHECK · PARAMETERS · WHEN-NEW-FORM-INSTANCE · FUNCTION STATE RESET · P0_PAGE_PK · CHK_DSP_BANK_RCPT ·
Initialize form · POST-QUERY · TRNSHP_STRG_WVRS POST-QUERY · WHEN-CREATE-RECORD · RECORD STATE · ADJ_FUNS · HEADER TITLE.
After Submit: EXECUTE-FUNCTION · TRANSHP_ITEMS ON-INSERT (ADD_BL) · PRE-INSERT · PRE-UPDATE · PRE-DELETE · Process form ·
POST-DML · P0_PAGE_PK · P0_PAGE_PK CLEAR · TRANSHP_ITEMS / BL_STRG_FEES Save Interactive Grid Data.

## 4. Functions (side drawer, TMPLT EXECUTE_FUNCTION)
DISAPRV_LP, TRNFR_TO_RVIW, WVR_PYMT, CHNG_CNTNR, CNCL_CNTNR_CHNG, RCPT_PYMT, DISP_LP_BLS, DSP_LP_BLS, DSP_LP_BLS_INSTS,
STRG_EXMT, PRINT_LP, PRINT_LP_DETAILS, APPRV_LP, DISCNCT_BL, PRINT_STRG, BACK_FOR_CRRCT, LOAD_ALL_BLS, DISCNCT_ALL_BLS,
ACPTD_LP_DEL_BL, UPDT_PERMIT_HDR. CHECK_FUNCTION (ADJ_FUNS rules + alert text) → confirm → CALL_FUNCTION → submit
EXECUTE_FUNCTION → EXEC_FUNS.

## 5. Shared components
- New LOVs: SPSS7200_MANIFEST_NUMBERS, SPSS7200_IMPORT_MANIFESTS, SPSS7200_MANIFEST_BLS, SPSS7200_CONTAINERS,
  SPSS7200_FOREIGN_PORTS (LOV_APX), static LOV_EXPORT_TRANSHIP_TYPES, LOV_INWARD_TRANSHIP_TYPES, LOV_LOAD_PERMIT_STATUS,
  LOV_LOAD_PERMIT_EDI_STATUS, LOV_WAIVER_STATUS, LOV_LOAD_STATUS. Reused: LOV_SD_PORTS, LOV_SHPG_AGNTS, LOV_COUNTRIES.
- Text Messages (ON-ERROR): LP_VM_FK, LP_SHAG_FK, LP_SDP_FK, LP_FP_FK, TRI_VC_FK, TRI_VBI_FK, TRI_LP_FK (02291),
  TSW_SHAG_FK, TSW_SDP_FK, TSW_LP_FK, BFC_LP_FK, TRI_LP_FK_02292, OBS_LP_FK (suffix by the generator when the name is taken).
- Application items reused: P_MFST_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT, P_SHPG_AGNT_NBR, V_USR_TYPE,
  P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID. No new application item.
- Grants for LIB_APX_USR (definer rights): LOAD_PERMITS, TRANSHP_ITEMS, BL_STRG_FEES, BL_FEES_CALC, TRNSHP_STRG_WVRS,
  VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, SHIPS, BL_OWNERS, SHPG_AGNTS, SD_PORTS, COUNTRIES,
  FORIEGN_PORTS, COLL_ORDERS, COLL_ORDER_DTLS, BANK_BRNCHS, DOC_INSES, BA_STRG_REQ_ITEMS, SEA_GOODS_TYPES, SC_PORT_SETTING;
  packages ACTIVITY_DB, SEA_SHPMT, HIJDATE_DB, GNRL, HAWKMA, REVENUE.

## 6. Deviations
| # | Forms | APEX | Reason |
|---|---|---|---|
| D1 | `:PARAMETER.P_USER_TYPE` | application item `V_USR_TYPE` (agent = 3) | no P_USER_TYPE item in 203530 |
| D2 | PERMIT_NBR KEY-LISTVAL (LOV_SEA_LOAD_PERMITS) | search page 720001 | f345 page 0 SEARCH |
| D3 | ON-INSERT alert 18-149 (all items / choose items) | ADD BL inserts every free item of the BL | no multi-select list form |
| D4 | CHNG_CNTNR (LOV + 18-745 all items of the BL) | OUT_CNTNR_SEQ column per item; CHNG_CNTNR shows a hint; CNCL_CNTNR_CHNG function keeps the BL scope, clearing the column = one item | grid editing |
| D5 | DISCNCT_BL 18-122 / ACPTD_LP_DEL_BL 18-112 item choice | the whole BL (button 1) | no item choice list |
| D6 | DISP_LP_BLS / DSP_LP_BLS / DSP_LP_BLS_INSTS list forms | message: the items grid lists them | list forms not converted |
| D7 | BTN_BLS of BL_STRG_FEES (STOP_CLC_SEA_STRG insert) | not converted | needs decision |
| D8 | PRINT_LP / PRINT_LP_DETAILS / PRINT_STRG reports | activity + NO_INSTS only, message "report not converted" | reports pending |
| D9 | CHK_DSP_BANK_RCPT in POST-QUERY | Before Header process (updates the permit when it is opened) | Forms behaviour kept |
| D10 | header items disabled by WHEN-NEW-RECORD-INSTANCE | read-only conditions QUERY_ONLY / HEADER_LOCKED | declarative |
| D11 | CHK_DSP_BANK_RCPT updates BL_STRG_FEES of every port | port added to the WHERE | SUGGESTION in code |
| D12 | CHK_DSP_BANK_RCPT without a bank branch: TRUE, no message | 18-117 shown, FALSE | SUGGESTION in code |
| D13 | REVENUE.GET_FISCAL_YEAR_START / ALL_BANKS_OFF | called as-is, `-- TODO: MISSING SOURCE REVENUE` | source not in the XML |
| D14 | STRG_EXMT / UPDT_PERMIT_HDR `:GLOBAL.CHOSEN_FUN` | Per Session flags, reset when another permit opens | session state |
