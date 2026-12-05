# SPSS4200 – Logic Extraction (step 02)

- **Form:** SPSS4200 (طلبات إعادة التغليف في منطقة الإيداع) → package **`LIB_APX_USR.SPSS4200` 001** (`plsql/SPSS4200/spss4200_spec.sql`, `spss4200_body.sql`) – NOT COMPILED
- **Inputs:** `analysis/SPSS4200/SPSS4200_inventory.md`, `forms/SPSS/SPSS4200_fmb.xml`, LOV forms `forms/COMMON/lov_forms/LOV_BA_REPKG_REQS_fmb.xml`, `LOV_BA_STRG_REQS_fmb.xml`, `LOV_BA_STRG_ITEMS_fmb.xml`; patterns of SPSS4120 (master Form, search page, functions) and SPSS4140 (row saves)
- **Shared package change:** `LOV_APX` **026** – new `LOV_BA_STRG_REQS`, `LOV_BA_STRG_ITEMS` (previous version `rollback/LOV_APX/v025/`; 025 was the IMPR1140 change of the same day); `FORMS_APX` unchanged (006)
- **Author / date:** Claude Code, 2026-12-05

## 1. Business rules found

| # | Rule | Forms source | Member |
|---|---|---|---|
| R1 | A new request gets the user's port (entrable only for port NULL / 99) and today's date | BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE | `WHEN_CREATE_RECORD` |
| R2 | Port exists and is active (18-200) | PORT_CD.WHEN-VALIDATE-ITEM, CGFK$CHK_BA_REPKG_REQS_REPRQ_S | `PORT_CD_VALIDATION` |
| R3 | A typed request number: none → 18-285, one → query, more → list | REPKG_REQ_NBR.WHEN-VALIDATE-ITEM, REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE | `REPKG_REQ_NBR_VALIDATION`, `REPKG_REQ_NBR_VALIDATE_ITEM`, `PRE_QUERY` |
| R4 | Request date: valid Hijri, not after today (18-290), not before the storage request date (18-300) | REPKG_REQ_DT.WHEN-VALIDATE-ITEM | `REPKG_REQ_DT_VALIDATION` |
| R5 | Storage request of the port with status 4 (18-305 / 18-310), not after the request date (18-300), not for transhipment (alert text) | STRG_REQ_NBR.WHEN-VALIDATE-ITEM, CALL_STRG_REQ_NBR_LOV | `STRG_REQ_NBR_VALIDATION` |
| R6 | Number = MAX + 1 of the user's port in the fiscal year (REVENUE.GET_FISCAL_YEAR_START); activity 18-10-1 / 2 / 3 on insert / update / delete | PRE-INSERT, PRE-UPDATE, PRE-DELETE | `PRE_INSERT`, `PRE_UPDATE`, `PRE_DELETE` |
| R7 | The request cannot be deleted while items are attached (CGRI 5) or while its items have exit items | KEY-DELREC, CGRI$CHK_BA_REPKG_REQS, WHEN-NEW-RECORD-INSTANCE | `PRE_DELETE` |
| R8 | Editable: status 1 / 3 for user type 3 or job 1 / 2; status 2 for job 1 / 2; a new record | PU SET_REPKG_ORDER_STATUS | `BA_REPKG_REQS_IS_READ_ONLY`, private `request_editable` |
| R9 | The item belongs to the storage request (18-345) and to no other repackaging request (18-340) | STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEM2.POST-QUERY | `STRD_ITEM_SEQ_VALIDATION` |
| R10 | The item is attached while it has results, detached when it has none | POST-QUERY, BA_REPKG_REQS.POST-INSERT, BA_STRG_REQ_ITEM2.PRE-UPDATE, results KEY-DELREC | `BA_STRG_REQ_ITEM2_SAVE_ROW` |
| R11 | Repackaged quantity > 0 (18-315) and ≤ the balance (18-320); the whole balance sets the whole weight | RPKG_QTY.WHEN-VALIDATE-ITEM | `RPKG_QTY_VALIDATION`, `RPKG_QTY_WHEN_VALIDATE_ITEM` |
| R12 | Repackaged weight > 0 (18-330), ≤ the balance (18-335), the whole quantity needs the whole weight (18-6) | RPKG_WGT.WHEN-VALIDATE-ITEM | `RPKG_WGT_VALIDATION` |
| R13 | Package type exists and is active (18-325) | PKG_TYPE_CD.WHEN-VALIDATE-ITEM | `PKG_TYPE_CD_VALIDATION` |
| R14 | A result gets the next sequence and its balances = its quantity / weight; the item balances move with every insert / update / delete | PRE-INSERT, WHEN-VALIDATE-RECORD, WHEN-REMOVE-RECORD | `BA_RPKG_RSLTD_ITEMS_SAVE_ROW` |
| R15 | Results are query only for exit items of the item (18-7), a transhipment BL, a BL of EDI status 4; a result with exit items is neither updated nor deleted (OTI_RRI_FK) | WHEN-NEW-BLOCK-INSTANCE, WHEN-NEW-RECORD-INSTANCE, CGRI$CHK_BA_RPKG_RSLTD_ITEMS | `BA_RPKG_RSLTD_ITEMS_READ_ONLY`, `BA_RPKG_RSLTD_ITEMS_SAVE_ROW` |
| R16 | Functions by status: 1 / 3 → TRNFR2REVIEW, DEL_ALL; 2 → REJECT_REQ, ACCEPT_REQ; 4 → CRRCT_REQ; origin 1 → OPEN_OUT_ITEMS else OPEN_IN_ITEMS; PRINT_REQ always | PU ADJ_FUNS | `ADJ_FUNS`, `CHECK_FUNCTION` |
| R17 | TRNFR2REVIEW (confirm 18-101; the current item has results, else 18-265) → 2 / activity 4; REJECT_REQ (18-102) → 3 / 5; ACCEPT_REQ (18-103, 18-270) books the remaining balances as results → 4 / 7; CRRCT_REQ (18-215) → 2 / 8 | PU EXEC_FUNS, ACCEPT_REQ | `EXEC_FUNS` |
| R18 | DEL_ALL: refused when a result has exit items (18-280); results deleted, quantities / weights back to the item, item detached | PU DEL_ALL_ITEMS_PROC | `EXEC_FUNS` |
| R19 | OPEN_IN_ITEMS / OPEN_OUT_ITEMS open SPSS4130 / SPSS4140 with the storage request; PRINT_REQ runs the report with P_PORT_CD / P_REQ_NBR / P_REQ_DT | PU EXEC_FUNS | `CALL_FUNCTION` |
| R20 | Constraint errors show the Designer texts | ON-ERROR of the three blocks | Text Messages (page spec §11) |

## 2. Members (spec order)

| Member | Kind | Forms source | APEX caller |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | f345 | Process P0_PAGE_PK CHECK |
| `WHEN_CREATE_RECORD`, `POST_QUERY` | procedures | WHEN-NEW-RECORD-INSTANCE, POST-QUERY | Processes |
| `BA_REPKG_REQS_IS_READ_ONLY` | BOOLEAN | SET_REPKG_ORDER_STATUS | read-only condition of REPKG_RMRKS, PRE-UPDATE / PRE-DELETE / Process form conditions |
| `PORT_CD_VALIDATION`, `REPKG_REQ_NBR_VALIDATION`, `REPKG_REQ_DT_VALIDATION`, `STRG_REQ_NBR_VALIDATION` | functions → error text | WHEN-VALIDATE-ITEM | validations + FOS checks |
| `REPKG_REQ_NBR_VALIDATE_ITEM`, `PRE_QUERY` | procedure / function → ROWID | REPKG_REQ_NBR.WHEN-VALIDATE-ITEM | DA + process EXECUTE-QUERY |
| `PRE_INSERT`, `PRE_UPDATE`, `PRE_DELETE`, `REQUEST_PAGE_PK` | procedures / function | PRE-* triggers, POST-INSERT | After Submit processes |
| `BA_STRG_REQ_ITEM2_PRE_QUERY`, `BA_STRG_REQ_ITEM2_POST_QUERY`, `STRD_ITEM_SEQ_VALIDATION`, `BA_STRG_REQ_ITEM2_SAVE_ROW` | | block BA_STRG_REQ_ITEM2 | Before Header / DA / After Submit |
| `BA_RPKG_RSLTD_ITEMS_READ_ONLY` | BOOLEAN | WHEN-NEW-BLOCK / RECORD-INSTANCE | grid column read-only condition (each row) |
| `RPKG_QTY_VALIDATION`, `PKG_TYPE_CD_VALIDATION`, `RPKG_WGT_VALIDATION` | functions → error text | item triggers | grid row validations |
| `RPKG_QTY_WHEN_VALIDATE_ITEM` | procedure | RPKG_QTY.WHEN-VALIDATE-ITEM | column DA (native server code) |
| `BA_RPKG_RSLTD_ITEMS_SAVE_ROW` | procedure | PRE-INSERT, WHEN-VALIDATE-RECORD, WHEN-REMOVE-RECORD, KEY-DELREC | NATIVE_IG_DML PL/SQL Code |
| `ADJ_FUNS`, `CHECK_FUNCTION`, `CALL_FUNCTION`, `EXEC_FUNS` | | PU ADJ_FUNS / EXEC_FUNS / ACCEPT_REQ / DEL_ALL_ITEMS_PROC, TMPLT EXECUTE_FUNCTION | process ADJ_FUNS, function DAs, process EXECUTE-FUNCTION |
| `PKG_VERSION` | function | – | `SELECT SPSS4200.PKG_VERSION FROM dual` |

Private helpers: `add_activity`, `refuse_if_children`, `request_row`, `open_request`, `item_row`, `result_row`, `request_key`, `port_name`, `in_list`, `storage_item`, `item_results`, `out_items`, `bl_status`, `request_editable`, `called_module`, `page_url`, `ard_link`, `allowed_functions`, `balance_items`, `page_item`.

## 3. Not converted / dropped

- OLB frame (TITLE, TOOLBAR, LSIDE, EDI_MSG, NIB triggers, timers), KEY-LISTVAL guards, KEY-HELP, Designer key / FK checks of columns never entered (CGUV$ / CGFK$CHK of the item block).
- Hidden buttons PRESENT_TO_CUSTOMS / REJECT / ACCEPT / CORRECT / CANCEL_ALL_RSLTD_ITEMS and PU SHOW_BUTTONS (D1).
- KEY-CLRBLK / KEY-CLRREC of the results (grid Reset / page reload); ENABLE_STRD_ITEM (Popup LOV).

## 4. Assumptions / TODO

- `REVENUE.GET_FISCAL_YEAR_START(date, error OUT)` signature as SPSS4120 (TODO: MISSING SOURCE).
- Activity key `PORT_CD!REPKG_REQ_NBR!REPKG_REQ_DT` with the Forms date text `YYYY/MM/DD HH24:MI:SS`; subject 10.
- `P_USER_TYPE` = application item `V_USR_TYPE`; `JOB_ID` = `P_JOB_ID`.
- The ACCEPT_REQ results take `PKG_TYPE_CD` / `GDS_DESC` of the storage item (Forms cursor C).
- On a result update the result balances `RSLTD_QTY_BALC` / `RSLTD_WGT_BALC` are left unchanged (set only by PRE-INSERT, as Forms).
- Grants for `LIB_APX_USR`: SELECT on SD_PORTS, BA_STRG_REQS, BA_OUT_ITEMS, VSSL_BLS, PKG_TYPES, CG_REF_CODES, SC_SYSTEM_OBJECTS, SC_PORT_SETTING; SELECT / INSERT / UPDATE / DELETE on BA_REPKG_REQS, BA_RPKG_RSLTD_ITEMS; SELECT / UPDATE on BA_STRG_REQ_ITEMS; EXECUTE on REVENUE, ACTIVITY_DB.
- Deviations D1–D14: page spec §13.
