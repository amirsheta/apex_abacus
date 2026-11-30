# SPSS2130 – Logic Extraction (step 02)

- **Form:** SPSS2130 (function SPSS6100 "MAINTAIN OPEN AND LEFT BILLS OF LADING"), application 203530
- **Package:** `plsql/SPSS2130/spss2130_spec.sql` / `spss2130_body.sql` – `LIB_APX_USR.SPSS2130`, version **002** (001 in `rollback/SPSS2130/v001/`), NOT COMPILED
- **Author / date:** Claude Code, 2026-11-30
- **Inputs:** `analysis/SPSS2130/SPSS2130_inventory.md`, `forms/SPSS/SPSS2130_fmb.xml`, LOV forms `LOV_VSSL_MFSTS`,
  `LOV_BL_CNTNRS`, `LOV_VSSL_BL_ITEMS`, `LOV_BL_DLVRY` (`forms/COMMON/lov_forms`)

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | One page 2130 with the header Form region, an **editable grid** VSSL_BLS (update only) and a read-only grid BL_ITEMS | The Forms blocks are multi-record (7 / 5 rows) on one canvas; only three BL columns are updatable (SPSS1600 Form + IG pattern) |
| 2 | Header VSSL_MFSTS is query only | Update / Delete Allowed = false; an insert can never commit (required SHPG_AGNT_NBR2 is not insertable). So the Designer insert checks of PORT_CD / MFST_NBR / MFST_DT (`CGUV$CHK_VM_UK`, `CGUV$CHK_VM_ARVL_UK`, `CGFK$CHK_VSSL_MFSTS_VM_SHP_FK`) are not converted |
| 3 | The Designer block synchronisation (CGBS$, no Forms relation) becomes SQL joins on the header keys; BL_ITEMS shows the BL selected in the grid (`P2130_BL_SEQ`) | Same as SPSS2120 ("current BL") |
| 4 | `OPERATION_YARD_IN` is edited as text in the Forms mask `DD-MM-YYYY HH24:MI:SS` and checked by `OPERATION_YARD_IN_VALIDATION` | No IG date column is used in the project yet; the Forms WHEN-VALIDATE-ITEM body is commented out |
| 5 | Functions on the f345 drawer (SPSS2120 phase 2 pattern): the three LOV forms are read-only list dialogs (9007 reused, 9009 and 9010 new); `TRNFR_TO_LEFT` is a page submit with request SAVE | EXEC_FUNS: CALL_BL_*_LOV, COMMIT_FORM + EXECUTE_QUERY |
| 6 | Deviations from Forms defects (user decisions 2026-11-30): the manifest is queried with the menu type, not the MFST_TYPE 1 of VSSL_MFSTS.PRE-QUERY (typed number and search page; package 002); the unit (وحدة) of the items comes from PKG_TYPES (Forms never fetched it) | user decision |
| 7 | No new LOVs, Text Messages or application items | LOV_MFST_TYPES / LOV_MFST_STATUS / LOV_BL_STATUS, the VB_* messages and P_MFST_* items exist in 203530 |

## 2. Members (14 public)

| Member | Source | APEX caller |
|---|---|---|
| `P0_PAGE_PK_CHECK` | f345 key + block WHERE (P_MFST_TYPE) | process P0_PAGE_PK CHECK |
| `PARAMETERS_ENTRY` | FORM.WHEN-NEW-FORM-INSTANCE (caller parameters → EXECUTE_QUERY) | process PARAMETERS ENTRY |
| `WHEN_CREATE_RECORD` | WNFI MFST_TYPE := NVL(P_MFST_TYPE, 1); VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE | process WHEN-CREATE-RECORD |
| `PORT_CD_VALIDATION` | VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (18-200, CGFK SDP) | validation PORT_CD VALIDATION |
| `PORT_CD_WHEN_VALIDATE_ITEM` | same + PORT_NAME | DA PORT_CD WHEN-VALIDATE-ITEM (FOS) |
| `MFST_NBR_WHEN_VALIDATE_ITEM` | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (count 0 / 1 / > 1) | DA MFST_NBR WHEN-VALIDATE-ITEM (FOS) |
| `PRE_QUERY` | KEY-NEXT-ITEM (MFST_DT) + VSSL_MFSTS.PRE-QUERY (menu type, not 1) + block WHERE | process EXECUTE-QUERY |
| `POST_QUERY` | VSSL_MFSTS.POST-QUERY (CGFK$QRY_VSSL_MFSTS_VM_SHP_FK / _SHAG_FK / _SDP_FK) | process POST-QUERY |
| `PRE_DELETE` | block VSSL_MFSTS Delete Allowed = false | process PRE-DELETE (page 0 DELETE) |
| `BL_CNTNRS_QTY_VALIDATION` | VSSL_BLS.BL_CNTNRS_QTY range -9999 .. 9999 | grid row validation |
| `OPERATION_YARD_IN_VALIDATION` | VSSL_BLS.OPERATION_YARD_IN format mask | grid row validation |
| `VSSL_BLS_SAVE_ROW` | block VSSL_BLS update (TOOLBAR.SAVE / KEY-F5 / TRNFR_TO_LEFT COMMIT) | NATIVE_IG_DML PL/SQL Code |
| `ADJ_FUNS` | PU ADJ_FUNS | process ADJ_FUNS → P2130_ADJ_FUNS |
| `CALL_FUNCTION` | PU EXEC_FUNS + CALL_BL_CNTNRS_LOV / CALL_BL_ITEMS_LOV / CALL_BL_DLVRY_LOV | DA `<code> EXECUTE-FUNCTION` (FOS) |

Private helpers: `manifest`, `port_name`, `page_url` (as SPSS2120).

## 3. Forms logic not converted (with reason)

| Forms object | Reason |
|---|---|
| Frame triggers (NIB.*, TMPLT, timers, EDI_MSG, WHEN-WINDOW-ACTIVATED, KEY-* guards) | f345 page 0 toolbar, functions drawer, template |
| `CGUV$CHK_VM_UK`, `CGUV$CHK_VM_ARVL_UK`, `CGFK$CHK_VSSL_MFSTS_VM_SHP_FK` / `_SHAG_FK` | checks of a new manifest; the header is query only |
| `MFST_DT` / `ARRVL_DT` / `UNLD_DT` WHEN-VALIDATE-ITEM (Hijri check) | the items are display only in practice (not entrable / set by the query) |
| `VSSL_MFSTS.PRE-QUERY` CGFK$DEFAULT_WHERE (QBE on ship / agent / port names) | search text of page 213001 |
| `ON-ERROR` of the three blocks | FORMS_APX.apex_error_handler with the Text Messages `VB_*` of the SPSS2120 export (the updated columns are not in an FK); ORA-01031 privilege texts are DB grants |
| LOV buttons STRG_LOC_CD2 / SHPMT_TYPE_CD2 / MFST_TYPE2 and the CGDV$ LOVs | belong to hidden items |
| OPERATION_YARD_IN KEY-LISTVAL / KEY-F4 (INTRFACE calendar) | typed in the mask |

## 4. External calls / grants

No external package (only FORMS_APX and APEX_PAGE). Grants for LIB_APX_USR: SELECT on VSSL_MFSTS, VSSL_BL_ITEMS,
VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS, SHPG_AGNTS, SHIPS, SD_PORTS; SELECT / UPDATE on VSSL_BLS. The list dialogs read
SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, IMPORTERS (parsing schema).

## 5. Checks run

`scripts/gen_apex_spss2130.py` self-check (problems: none): members and parameter names of every `SPSS2130.` call
against the spec, parameters qualified inside SQL (`parameter_names.unqualified_in_sql`), no BOOLEAN in SQL, no unknown
exception, no private function in SQL, FORMS_APX helper copies / unknown FORMS_APX calls, identifiers ≤ 30 bytes.
