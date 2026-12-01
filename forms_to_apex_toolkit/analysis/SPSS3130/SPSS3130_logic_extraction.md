# SPSS3130 – Logic Extraction (step 02)

- **Form:** SPSS3130 (function SPSS6100 "MAINTAIN OPEN AND LEFT BILLS OF LADING", export manifests – block WHERE
  `MFST_TYPE = 2`), application 203530
- **Package:** `plsql/SPSS3130/spss3130_spec.sql` / `spss3130_body.sql` – `LIB_APX_USR.SPSS3130`, version **001**,
  NOT COMPILED (new package, no rollback copy)
- **Author / date:** Claude Code, 2026-12-01
- **Inputs:** `analysis/SPSS3130/SPSS3130_inventory.md`, `forms/SPSS/SPSS3130_fmb.xml`, LOV forms `LOV_VSSL_MFSTS`,
  `LOV_BL_CNTNRS`, `LOV_VSSL_BL_ITEMS`, `LOV_BL_DLVRY` (`forms/COMMON/lov_forms`)
- **Model:** package SPSS2130 002 – SPSS2130 is the same Designer function (SPSS6100). Differences of SPSS3130: block
  WHERE `MFST_TYPE = 2` (PRE-QUERY `:= 2`), no `OPERATION_YARD_IN` column, new block `ENTRS_SUM`
  (view `BL_ITEM_ENTRS_SUM_VW`), parameters `P_QUERY_ONLY` / `P_BL_SEQ` (FORM.PRE-FORM), `BL_ITEMS.POST-QUERY` also calls
  `CGFK$QRY_BL_ITEMS_VBI_PT_FK` (unit), `EXEC_FUNS` refuses every function when `P_QUERY_ONLY = 1`.

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | One page 3130 with the header Form region, an **editable grid** VSSL_BLS (update only) and the read-only grids BL_ITEMS and ENTRS_SUM | The Forms blocks are multi-record (4 / 3 / 4 rows) on one canvas; only two BL columns are updatable (SPSS2130 pattern) |
| 2 | Header VSSL_MFSTS is query only | Update / Delete Allowed = false; an insert can never commit (required SHPG_AGNT_NBR2 is not insertable). The Designer insert checks of PORT_CD / MFST_NBR / MFST_DT (`CGUV$CHK_VM_UK`, `CGUV$CHK_VM_ARVL_UK`, `CGFK$CHK_VSSL_MFSTS_VM_SHP_FK`) are not converted |
| 3 | The Designer block synchronisation (CGBS$, no Forms relation) becomes SQL joins on the header keys; BL_ITEMS shows the BL selected in the grid (`P3130_BL_SEQ`), ENTRS_SUM the item selected in BL_ITEMS (`P3130_ITEM_SEQ`) | Same as SPSS2130 one level deeper |
| 4 | **D1** – the manifest type is always 2 (`c_mfst_type`): header, typed number, search page 313001, caller parameters. The application item `P_MFST_TYPE` (set by other menu entries) is not used | Forms: WNFI `MFST_TYPE := NVL(:PARAMETER.P_MFST_TYPE, 1)` with the parameter default 2, but the block WHERE is `MFST_TYPE = 2` and PRE-QUERY sets 2, so only type 2 is ever queried |
| 5 | **D2** – `P_QUERY_ONLY` / `P_BL_SEQ` are hidden page items `P3130_P_QUERY_ONLY` (default 0) / `P3130_P_BL_SEQ` set by the caller URL. `SPSS3130.IS_QUERY_ONLY` = 'Y' makes the grid columns BL_STA_CD / BL_CNTNRS_QTY read only, limits the BL grid to `P_BL_SEQ`, empties the drawer (ADJ_FUNS) and refuses CALL_FUNCTION / the row save | FORM.PRE-FORM: every block QUERY_ONLY + VSSL_BLS DEFAULT_WHERE `BL_SEQ = P_BL_SEQ`; EXEC_FUNS → TMPLT.DISABLE_ALL_FUNS |
| 6 | **D3** – ENTRS_SUM grid key = the entry date (`TO_CHAR(entry_dt, 'YYYYMMDDHH24MISS')`) | the aggregate view has no ROWID |
| 7 | Functions on the f345 drawer (SPSS2130 pattern): the three LOV forms reuse the list dialogs 9007 (SPSS2120), 9009 and 9010 (SPSS2130); `TRNFR_TO_LEFT` is a page submit with request SAVE | EXEC_FUNS: CALL_BL_*_LOV, COMMIT_FORM + EXECUTE_QUERY |
| 8 | No new LOVs, Text Messages, application items or list dialogs | LOV_MFST_TYPES / LOV_MFST_STATUS / LOV_BL_STATUS, the VB_* messages and P_MFST_* items exist in 203530 |

## 2. Members (14 public)

| Member | Source | APEX caller |
|---|---|---|
| `P0_PAGE_PK_CHECK` | f345 key + block WHERE (MFST_TYPE = 2) | process P0_PAGE_PK CHECK |
| `PARAMETERS_ENTRY` | FORM.WHEN-NEW-FORM-INSTANCE (caller parameters → EXECUTE_QUERY) | process PARAMETERS ENTRY |
| `IS_QUERY_ONLY` | FORM.PRE-FORM / EXEC_FUNS (`P_QUERY_ONLY = 1`) | grid SQL, grid column read-only conditions, ADJ_FUNS, CALL_FUNCTION, VSSL_BLS_SAVE_ROW |
| `WHEN_CREATE_RECORD` | WNFI MFST_TYPE (2, D1); VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE | process WHEN-CREATE-RECORD |
| `PORT_CD_VALIDATION` | VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (18-200, CGFK SDP) | validation PORT_CD VALIDATION |
| `PORT_CD_WHEN_VALIDATE_ITEM` | same + PORT_NAME | DA PORT_CD WHEN-VALIDATE-ITEM (FOS) |
| `MFST_NBR_WHEN_VALIDATE_ITEM` | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (count 0 / 1 / > 1) | DA MFST_NBR WHEN-VALIDATE-ITEM (FOS) |
| `PRE_QUERY` | KEY-NEXT-ITEM (MFST_DT) + VSSL_MFSTS.PRE-QUERY (MFST_TYPE := 2) + block WHERE | process EXECUTE-QUERY |
| `POST_QUERY` | VSSL_MFSTS.POST-QUERY (CGFK$QRY_VSSL_MFSTS_VM_SHP_FK / _SHAG_FK / _SDP_FK) | process POST-QUERY |
| `PRE_DELETE` | block VSSL_MFSTS Delete Allowed = false | process PRE-DELETE (page 0 DELETE) |
| `BL_CNTNRS_QTY_VALIDATION` | VSSL_BLS.BL_CNTNRS_QTY range -9999 .. 9999 | grid row validation |
| `VSSL_BLS_SAVE_ROW` | block VSSL_BLS update (TOOLBAR.SAVE / KEY-F5 / TRNFR_TO_LEFT COMMIT); PRE-FORM query only | NATIVE_IG_DML PL/SQL Code |
| `ADJ_FUNS` | PU ADJ_FUNS + EXEC_FUNS DISABLE_ALL_FUNS | process ADJ_FUNS → P3130_ADJ_FUNS |
| `CALL_FUNCTION` | PU EXEC_FUNS + CALL_BL_CNTNRS_LOV / CALL_BL_ITEMS_LOV / CALL_BL_DLVRY_LOV | DA `<code> EXECUTE-FUNCTION` (FOS) |

Private helpers: `manifest` (type 2 only), `port_name`, `page_url` (as SPSS2130).

## 3. Forms logic not converted (with reason)

| Forms object | Reason |
|---|---|
| Frame triggers (NIB.*, TMPLT, timers, EDI_MSG, WHEN-WINDOW-ACTIVATED, KEY-* guards) | f345 page 0 toolbar, functions drawer, template |
| FORM.PRE-FORM date format / help globals (CGYR$, CGHP$) | APEX session settings / not used |
| `CGUV$CHK_VM_UK`, `CGUV$CHK_VM_ARVL_UK`, `CGFK$CHK_VSSL_MFSTS_VM_SHP_FK` / `_SHAG_FK` | checks of a new manifest; the header is query only |
| `MFST_DT` / `ARRVL_DT` / `UNLD_DT` / `ENTRS_SUM.ENTRY_DT` WHEN-VALIDATE-ITEM (Hijri check) | the items are display only in practice (not entrable / set by the query) |
| `VSSL_MFSTS.PRE-QUERY` / `BL_ITEMS.PRE-QUERY` CGFK$DEFAULT_WHERE (QBE on names) | search text of page 313001 / IG toolbar search |
| `BL_ITEMS.POST-QUERY` "not found" messages 18-740 / 18-208 | outer joins: an unknown container / package type leaves the column empty |
| `ON-ERROR` of the four blocks | FORMS_APX.apex_error_handler with the Text Messages `VB_*` of the SPSS2120 export; ORA-01031 privilege texts are DB grants |
| LOV buttons STRG_LOC_CD2 / SHPMT_TYPE_CD2 / MFST_TYPE2 and the CGDV$ LOVs | belong to hidden items |

## 4. External calls / grants

No external package (only FORMS_APX and APEX_PAGE). Grants for LIB_APX_USR: SELECT on VSSL_MFSTS, VSSL_BL_ITEMS,
VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, BL_OWNERS, BL_ITEM_ENTRS_SUM_VW, SHPG_AGNTS, SHIPS, SD_PORTS; SELECT / UPDATE on
VSSL_BLS. The grid queries run in the parsing schema (same tables + the view).

## 5. Checks run

`scripts/gen_apex_spss3130.py` self-check (problems: none): members and parameter names of every `SPSS3130.` call
against the spec, parameters qualified inside SQL (`parameter_names.unqualified_in_sql`), no BOOLEAN in SQL, no unknown
exception, no private function in SQL, FORMS_APX helper copies / unknown FORMS_APX calls, identifiers ≤ 30 bytes.
