# SPSS2400 – Logic Extraction (step 02)

- **Form:** SPSS2400 (محاضر الزيادة والنقص للبوالص الواردة) → package **`LIB_APX_USR.SPSS2400` 001** (`plsql/SPSS2400/spss2400_spec.sql`, `spss2400_body.sql`) – NOT COMPILED
- **Inputs:** `analysis/SPSS2400/SPSS2400_inventory.md`, `forms/SPSS/SPSS2400_fmb.xml`, LOV forms `LOV_VSSL_BLS`, `LOV_VSSL_MFSTS`, `LOV_COLL_DURTNS` (`forms/COMMON/lov_forms/`); patterns of SPSS2210 (functions) / SPSS2220 (query-only header) / SPSS2150 (Process form)
- **Shared package change:** `LOV_APX` 012 – new `LOV_COLL_DURTNS(P_PORT_ITEM, P_DATE_ITEM)` (011 in `rollback/LOV_APX/v011/`)
- **Author / date:** Claude Code, 2026-12-01

## 1. Business rules found

| # | Rule | Forms source | Member |
|---|---|---|---|
| R1 | A BL is found by port + manifest number (sea manifest type 1) + BL sequence; the port is typed only by a dry-port user (P_PORT_TYPE 2, default port 30), else it is the user's port | VSSL_BLS.WHEN-NEW-RECORD-INSTANCE, PORT_CD2 / MFST_NBR / BL_SEQ WHEN-VALIDATE-ITEM | `WHEN_CREATE_RECORD`, `PORT_CD2_*`, `MFST_NBR_*`, `BL_SEQ_*`, `PRE_QUERY` |
| R2 | A caller passing P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ opens that BL | FORM.WHEN-NEW-FORM-INSTANCE | `WHEN_NEW_FORM_INSTANCE` |
| R3 | The report block is used only for a penalty BL (PNLTY_STA ≠ 0); one report per BL, linked by an action 10 (excess) / 11 (shortage) in SEA_BL_ACTNS | PRE-BLOCK, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE, SEA_BL_ACTN_RPTS.PRE-QUERY, POST-INSERT | `SEA_BL_ACTN_RPTS_PRE_QUERY`, `_PRE_INSERT`, `_POST_INSERT` |
| R4 | New report: number from `GNRL.GET_SEQUENCE_VALUE(port, 'SEA_BL_RPT_SEQ')`, status 1, today (Hijri), type 5 (excess) / 6 (shortage), committee 4, user's port; activities 18-4-15 / 13 and 18-6-1 | PRE-INSERT, WHEN-NEW-RECORD-INSTANCE | `SEA_BL_ACTN_RPTS_NEW_RECORD`, `_PRE_INSERT` |
| R5 | A report is editable only in status 1; otherwise query only, except while a payment is entered (CD15_PAYMT) | POST-QUERY, EXEC_FUNS | `SEA_BL_ACTN_RPTS_IS_READ_ONLY`, `_PRE_UPDATE` |
| R6 | Payment save: receipt, date, bank, branch required (18-155/160/165/170), receipt must exist in BANK_RCPTS (18-3), activity 18-6-5, status 3 | PRE-UPDATE | `SEA_BL_ACTN_RPTS_PRE_UPDATE` |
| R7 | Delete (status 1 only) removes the SEA_BL_ACTNS of the report; activities 18-4-16 / 14 and 18-6-2 | KEY-DELREC, PRE-DELETE | `SEA_BL_ACTN_RPTS_PRE_DELETE` |
| R8 | Report date not in the future (18-175); fees ≥ 0 (18-1); payment date not in the future (18-180) and not before the report date (18-185) | WHEN-VALIDATE-ITEM | `RPT_DT_VALIDATION`, `PNLTY_FEES_VALIDATION`, `REV_DT_VALIDATION` |
| R9 | Side-menu rules (ADJ_FUNS): normal BL → APPLY_EXCESS (status ∉ 5, 25), APPLY_PART_SHORT / APPLY_FULL_SHORT (status ∈ 0, 1, 21); penalty BL → OPEN_ITEMS_FRM, CANCEL_PNLTY (no report action); report → PRNT_RPT, PRNT_PNLTY_RPT (fees > 0), CD5 (status 1), CD10 (status 2, job 1 / 2), CD15 (status 2, fees > 0), CD20 (status 3, job 1) | PU ADJ_FUNS | `ADJ_FUNS` (`allowed_functions`) |
| R10 | Penalty functions: APPLY_EXCESS → PNLTY_STA 1 (+ MFST_FRAMES excess +1 / total −1 in the BL's port), APPLY_FULL_SHORT → PNLTY_STA 2, BL_STA 11 (+ frames, containers CNTNR_STA_CD 2) or 26 in another port, APPLY_PART_SHORT → 3, CANCEL_PNLTY → 0 (frames back; full shortage: BL_STA 1 / 21); activities 18-4-37 … 40 | PU EXEC_FUNS, UPDT_CNTNR_STA_CD | `EXEC_FUNS`, `update_frames`, `updt_cntnr_sta_cd` |
| R11 | Report functions: CD5 → status 2 (18-6-3), CD10 → 1 (18-6-4), CD15 → payment mode, CD20 → receipt fields cleared, status 2 (18-6-6); each asks STR.DISPARBMSG(18, 104 / 106 / 107 / 108 / 234 / 236 / 237 / 238, 'CONFIRM') | PU EXEC_FUNS | `CHECK_FUNCTION` (confirm text), `EXEC_FUNS` |
| R12 | OPEN_ITEMS_FRM / PRNT_PNLTY_RPT open the module / report of the function with P_MFST_PORT_CD, P_MFST_NBR, P_MFST_DT, P_MFST_TYPE, P_BL_SEQ | PU EXEC_FUNS, TMPLT EXECUTE_FUNCTION | `CALL_FUNCTION` |

## 2. Members (spec order)

| Member | Kind | Forms source | APEX caller |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | f345 | Process P0_PAGE_PK CHECK |
| `WHEN_NEW_FORM_INSTANCE` | procedure | FORM.WHEN-NEW-FORM-INSTANCE | Process WHEN-NEW-FORM-INSTANCE |
| `WHEN_CREATE_RECORD` | procedure | VSSL_BLS.WHEN-NEW-RECORD-INSTANCE | Process WHEN-CREATE-RECORD |
| `POST_QUERY` | procedure | VSSL_BLS.POST-QUERY | Process POST-QUERY |
| `PORT_CD2_VALIDATION` / `PORT_CD2_WHEN_VALIDATE_ITEM` | function / procedure | PORT_CD2.WHEN-VALIDATE-ITEM | Validation / DA |
| `MFST_NBR_VALIDATION` / `MFST_NBR_WHEN_VALIDATE_ITEM` | function / procedure | MFST_NBR.WHEN-VALIDATE-ITEM | Validation / DA |
| `BL_SEQ_VALIDATION` / `BL_SEQ_WHEN_VALIDATE_ITEM` | function / procedure | BL_SEQ.WHEN-VALIDATE-ITEM | Validation / DA |
| `PRE_QUERY` | function | VSSL_BLS.PRE-QUERY | Process EXECUTE-QUERY |
| `SEA_BL_ACTN_RPTS_PRE_QUERY` | function | SEA_BL_ACTN_RPTS.PRE-QUERY | Process SEA_BL_ACTN_RPTS PRE-QUERY |
| `SEA_BL_ACTN_RPTS_POST_QUERY` | procedure | SEA_BL_ACTN_RPTS.POST-QUERY | Process SEA_BL_ACTN_RPTS POST-QUERY |
| `SEA_BL_ACTN_RPTS_NEW_RECORD` | procedure | SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE (name > 30 bytes shortened) | Process SEA_BL_ACTN_RPTS WHEN-NEW-RECORD-INSTANCE |
| `SEA_BL_ACTN_RPTS_IS_READ_ONLY` | BOOLEAN function | MAKE_BLOCK_QUERY_ONLY / FULL_OPERATION | Read Only conditions |
| `RPT_DT_VALIDATION`, `PNLTY_FEES_VALIDATION`, `REV_DT_VALIDATION` | functions | item WHEN-VALIDATE-ITEM | Validations / DAs |
| `NEW_BANK_LOV_BUT_PRESSED` | procedure | NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED / CALL_BANK_LOV (name > 30 bytes shortened) | DA NEW_BANK_LOV_BUT WHEN-BUTTON-PRESSED |
| `SEA_BL_ACTN_RPTS_PRE_INSERT` / `_POST_INSERT` / `_PRE_UPDATE` / `_PRE_DELETE` | procedures | block DML triggers | After Submit processes |
| `ADJ_FUNS`, `CHECK_FUNCTION`, `CALL_FUNCTION`, `EXEC_FUNS` | functions / procedures | PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION | Process ADJ_FUNS / EXECUTE-FUNCTION, DAs |

Private helpers: `add_activity` (ACTIVITY_DB, as SPSS2110), `bl_row`, `report_row`, `bl_key`, `report_key` (Forms PKEY with the session date format `YYYY/MM/DD HH24:MI:SS`), `report_actions`, `port_name`, `in_list`, `updt_cntnr_sta_cd`, `update_frames`, `called_module` / `page_url` / `ard_link` (copied from SPSS2210 – SUGGESTION: move to FORMS_APX).

## 3. Not converted / dropped

- OLB frame (TITLE, TOOLBAR, LSIDE, EDI_MSG, NIB library triggers, timers), KEY-LISTVAL guards, KEY-HELP, calendars (KEY-F4).
- Designer `CGFK$CHK_*` / `CGUV$` / `CGRI$` checks of entered values: the checked items are not entrable here (W messages only) or the check is satisfied by PRE-DELETE.
- `CLR_BLK` (CANCEL_PNLTY clears an unsaved report record – nothing to clear in APEX).
- `PRNT_RPT` is `NULL` in EXEC_FUNS (kept as a function that does nothing).

## 4. Assumptions / TODO

- `GNRL.GET_SEQUENCE_VALUE`, `ACTIVITY_DB.ADD_ACTIVITY` signatures as used by the IMPR / SPSS packages (compile check).
- `-- TODO: MISSING SOURCE` the report of PRNT_PNLTY_RPT (`<REPORT>_ARD` package) and the module of OPEN_ITEMS_FRM (APEX page of the module name) – resolved at run time from SC_SYSTEM_OBJECTS.FUN_MODULE.
- `HIJDATE.COMPARE_HIJ_DATES` → plain DATE comparison (both are Hijri dates of the same calendar).
- Deviations D1–D8: page spec §13.
