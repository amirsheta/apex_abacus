# SPSS4120 – Logic Extraction (step 02)

- **Form:** SPSS4120 (طلبات التخزين في منطقة الإيداع) → package **`LIB_APX_USR.SPSS4120` 001** (`plsql/SPSS4120/spss4120_spec.sql`, `spss4120_body.sql`) – NOT COMPILED
- **Inputs:** `analysis/SPSS4120/SPSS4120_inventory.md`, `forms/SPSS/SPSS4120_fmb.xml`, LOV forms `LOV_BA_STRG_REQS`, `LOV_BA_BUILDING`, `LOV_BA_WHOUSE`, `LOV_BUS_ID`, `PORTS_LOV` (`forms/COMMON/lov_forms/`); patterns of SPSS2400 (functions, two Form regions) / SPSS2410 (fetch-only Form + SAVE_ROW) / SPSS2210 (tabs)
- **Shared package change:** `LOV_APX` 015 – new `LOV_BUS_ID_TYPES`, `LOV_BA_BUILDING(P_PORT_ITEM)`, `LOV_BA_WHOUSE(P_PORT_ITEM, P_BUILDING_ITEM)` (014 in `rollback/LOV_APX/v014/`)
- **Author / date:** Claude Code, 2026-12-02

## 1. Business rules found

| # | Rule | Forms source | Member |
|---|---|---|---|
| R1 | A new request gets the user's port, today (Hijri) and the port name; port and status are never typed | INIT_REQ_REC, INIT_FORM | `WHEN_CREATE_RECORD` |
| R2 | A request is found by its number in the port: 0 → 18-225, 1 → query, several → LOV form LOV_BA_STRG_REQS | STRG_REQ_NBR.KEY-NEXT-ITEM / KEY-LISTVAL, PRE-QUERY | `STRG_REQ_NBR_VALIDATION`, `STRG_REQ_NBR_VALIDATE_ITEM`, `PRE_QUERY` |
| R3 | Insert needs the ownership owner name and purpose (copied into OWNER_NAME / STRG_DIRECTION_CD); number = MAX + 1 of the user's port since the fiscal year start (REVENUE.GET_FISCAL_YEAR_START, error text or 'خطأ في احتساب بداية السنة المالية'); activity 18-8-1 | BA_STRG_REQS.PRE-INSERT | `PRE_INSERT` |
| R4 | Update: activity 18-8-2; the request keeps the owner name / purpose of its ownership | BA_STRG_REQS.PRE-UPDATE, BA_OWNERSHIPS.PRE-UPDATE / PRE-INSERT, IMPR_NBR / DIRECTION_CD WHEN-VALIDATE-ITEM | `PRE_UPDATE`, `BA_OWNERSHIPS_SAVE_ROW` |
| R5 | Requests in status 4 (accepted) / 6 (linked to a delivery order) are query only, except during a change of owner | BA_STRG_REQS.WHEN-NEW-RECORD-INSTANCE, EXEC_FUNS | `BA_STRG_REQS_IS_READ_ONLY` |
| R6 | Delete: refused for status 4 / 6 and while BA_REPKG_REQS / BA_OUT_REQS / BA_STRG_REQ_ITEMS / BA_STRG_CNTNRS exist; a transfer with containers (BSC_TS_FK) refuses too; activity 18-8-3 | KEY-DELREC, CGRI$CHK_BA_STRG_REQS, CGRI$CHK_EXT_TRNFR_SHPMTS, PRE-DELETE | `PRE_DELETE` |
| R7 | The ownership shown is the newest (ORDER BY OWN_SEQ DESC, OWN_DT DESC); a request with items has a query-only ownership (insert only during CHANGE_OWNER) | relation, INIT_OWNER_REC | `BA_OWNERSHIPS_PRE_QUERY`, `BA_OWNERSHIPS_IS_READ_ONLY` |
| R8 | New ownership: today, nationality 100; OWN_SEQ = MAX + 1 of the request; OWNER_STD_NAME = STR.StrFormat(OWNER_NAME); a change of owner logs 18-8-4 | INIT_OWNER_REC, BA_OWNERSHIPS.PRE-INSERT | `BA_OWNERSHIPS_CREATE_RECORD`, `BA_OWNERSHIPS_SAVE_ROW` |
| R9 | Purpose against goods origin: origin 1 not export (3); origin 2 not import (1), transhipment (4), temporary entry (5); a request with transhipment BLs (VSSL_BLS.STRG_LOC_CD 3 / 5) must be transhipment | DIRECTION_CD.WHEN-VALIDATE-ITEM | `DIRECTION_CD_VALIDATION` |
| R10 | Nationality must be an active country (18-204); importer number only for nationality 100; importer of the request port (18-220) fills owner name, business id type / number / branch, telephone; owner name typed (and required) only without importer | NTLY_CTRY_CD / IMPR_NBR WHEN-VALIDATE-ITEM | `NTLY_CTRY_CD_*`, `IMPR_NBR_*` |
| R11 | Business id type active (BUS_ID_TYPE_STATUS 1); building / warehouse of the port fill their names | BUS_ID_TYPE_CD / BLUID_CD / WHSE_CD2 WHEN-VALIDATE-ITEM | `BUS_ID_TYPE_CD_*`, `BLUID_CD_*`, `WHSE_CD2_*` |
| R12 | Transfer tab only for origin 3; new transfer: SHPMT_SEQ = MAX + 1 of the source port (after GNRL.GET_SEQUENCE_VALUE 'SEA_EXTRNL_PORT_SHPMT'), destination = user's port, status 1 | GOODS_ORIGIN_CD.POST-CHANGE, EXT_TRNFR_SHPMTS.PRE-INSERT, CGSP$DERIVE_EXT_TRNFR_SHPMTS_S | `EXT_TRNFR_SHPMTS_SAVE_ROW` |
| R13 | Hijri dates valid (HIJDATE.VALID_HIJ_DATE) | STRG_REQ_DT / OWN_DT / OWN_TRNFR_REF_DT / ORIGINAL_MFST_DT WHEN-VALIDATE-ITEM | `FORMS_APX.HIJRI_DATE_ERROR` |
| R14 | Side menu: TRNFR2REVIEW (status 1 / 3 / 5 and items), REJECT_REQ (2), ACCEPT_REQ (2 and items), CRRCT_REQ (always), OPEN_IN_ITEMS (origin ≠ 1), OPEN_OUT_ITEMS (origin 1), CHANGE_OWNER / PRINT_REQ (a request), UPT_ITEMS_Q_WT (always) | PU ADJ_FUNS | `ADJ_FUNS` (`allowed_functions`) |
| R15 | Status functions after STR.DISPARBMSG(18, 101 / 102 / 103 / 215, 'CONFIRM'): status 2 / 3 / 4 / 5 and activity 18-8-5 / 6 / 7 / 8; CHANGE_OWNER needs status 4 (18-9), confirm 18-203, then a new ownership is entered and saved | PU EXEC_FUNS | `CHECK_FUNCTION`, `EXEC_FUNS` |
| R16 | Modules / report of a function with the request key (P_PORT_CD, P_REQ_NBR, P_REQ_DT; UPT_ITEMS_Q_WT also port name, status, origin, remarks) | PU EXEC_FUNS, OPEN_IN_ITEMS, TMPLT EXECUTE_FUNCTION | `CALL_FUNCTION` |

## 2. Members (spec order)

| Member | Kind | Forms source | APEX caller |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | f345 | Process P0_PAGE_PK CHECK |
| `WHEN_CREATE_RECORD` | procedure | WHEN-NEW-RECORD-INSTANCE → INIT_REQ_REC | Process WHEN-CREATE-RECORD |
| `POST_QUERY` | procedure | BA_STRG_REQS.POST-QUERY | Process POST-QUERY |
| `BA_STRG_REQS_IS_READ_ONLY` | BOOLEAN function | WHEN-NEW-RECORD-INSTANCE (Make_Block_Full_Operation) | Read Only / process conditions |
| `STRG_REQ_NBR_VALIDATION` / `STRG_REQ_NBR_VALIDATE_ITEM` | function / procedure | STRG_REQ_NBR.KEY-NEXT-ITEM (name > 30 bytes shortened) | Validation / DA |
| `PRE_QUERY` | function | BA_STRG_REQS.PRE-QUERY | Process EXECUTE-QUERY |
| `PRE_INSERT` / `PRE_UPDATE` / `PRE_DELETE` | procedures | block DML triggers + CGRI$ | After Submit processes |
| `REQUEST_PAGE_PK` | function | f345 key after COMMIT_FORM | Process P0_PAGE_PK |
| `BA_OWNERSHIPS_PRE_QUERY` / `_POST_QUERY` / `_CREATE_RECORD` / `_IS_READ_ONLY` | functions / procedures | relation, POST-QUERY, INIT_OWNER_REC | Before Header processes, Read Only conditions |
| `DIRECTION_CD_VALIDATION`, `NTLY_CTRY_CD_*`, `IMPR_NBR_*`, `BUS_ID_TYPE_CD_*`, `BLUID_CD_*`, `WHSE_CD2_*` | functions / procedures | item WHEN-VALIDATE-ITEM | Validations / DAs |
| `BA_OWNERSHIPS_SAVE_ROW` | procedure | BA_OWNERSHIPS.PRE-INSERT / PRE-UPDATE + default DML | Process BA_OWNERSHIPS SAVE_ROW |
| `EXT_TRNFR_SHPMTS_PRE_QUERY` / `_POST_QUERY`, `SRCE_SAUDI_PORT_CD_VALIDATION` / `SRCE_SAUDI_PORT_VALIDATE_ITEM`, `EXT_TRNFR_SHPMTS_SAVE_ROW` | functions / procedures | relation, POST-QUERY, WHEN-VALIDATE-ITEM, PRE-INSERT + CGSP$ | processes, validation, DA |
| `ADJ_FUNS`, `CHECK_FUNCTION`, `CALL_FUNCTION`, `EXEC_FUNS` | functions / procedures | PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION | Process ADJ_FUNS / EXECUTE-FUNCTION, DAs |

Private helpers: `add_activity` (ACTIVITY_DB, as SPSS2400), `refuse_if_children` (CIC_AMSG 5 text), `request_row`, `open_request`, `request_key` (Forms PKEY with the session date format `YYYY/MM/DD HH24:MI:SS`), `request_items`, `port_name`, `in_list`, `called_module` / `page_url` / `ard_link` (copied from SPSS2400 – SUGGESTION: move to FORMS_APX), `allowed_functions`.

## 3. Not converted / dropped

- OLB frame (TITLE, TOOLBAR, LSIDE, EDI_MSG, NIB library triggers, timers), KEY-LISTVAL guards, KEY-HELP, calendars (KEY-F4), `CG$CTRL` and the Designer canvas / block-synchronisation units (`CGLY$*`, `CGBS$*`).
- Designer PRE-QUERY criteria on non-table items (APEX has no Enter-Query mode) and the `CGFK$CHK_*` checks of keys that are never typed (`_BASR_SDP`, `_BOW_BAS`, `_T2`).
- Hidden importer / warehouse look-up items (`ARBC_IMPR_NAME`, `IMP_BUS_ID_TYPE_CD`, `BUS_ID`, `BUS_ID_BRNCH`, `IMPR_TEL_NBR`, `BW_BLDG_CD`, `BW_IMPR_NBR`): filled by POST-QUERY, never shown or used.
- `OWN_SEQ.KEY-NEXT-ITEM` / `STRG_REQ_DT.KEY-NEXT-ITEM` (re-query of the shown record; :GLOBAL.Execute_Query_Now is always 0).

## 4. Assumptions / TODO

- `-- TODO: MISSING SOURCE REVENUE` (`REVENUE.GET_FISCAL_YEAR_START`, a DB package as in SPSS2110 / 2210); `GNRL.GET_SEQUENCE_VALUE`, `ACTIVITY_DB.ADD_ACTIVITY`, `STR_DB.STRFORMAT(text, 0)` signatures as used by the other SPSS packages (compile check).
- `-- TODO: MISSING SOURCE` the report of PRINT_REQ (`<REPORT>_ARD`) and the modules of OPEN_IN_ITEMS / OPEN_OUT_ITEMS / UPT_ITEMS_Q_WT – resolved at run time from SC_SYSTEM_OBJECTS.FUN_MODULE.
- Deviations D1–D8: page spec §13.
