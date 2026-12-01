# SPSS3140 – Logic Extraction (step 02)

- **Form:** SPSS3140 – دخول الحاويات - الصادر (export container entry by the gate), application 203530
- **Package:** `plsql/SPSS3140/spss3140_spec.sql` / `spss3140_body.sql` – `LIB_APX_USR.SPSS3140`, version **001**,
  NOT COMPILED (new package, no rollback copy)
- **Shared package:** `plsql_templates/lov_apx.sql` **013** (new `LOV_BA_OUT_REQS`, `LOV_BA_OUT_ITEMS`; 012 kept in
  `rollback/LOV_APX/v012/`)
- **Author / date:** Claude Code, 2026-12-02
- **Inputs:** `analysis/SPSS3140/SPSS3140_inventory.md`, `forms/SPSS/SPSS3140_fmb.xml`, LOV forms `LOV_BA_OUT_REQS`,
  `LOV_BA_OUT_ITEMS_LOA` (`forms/COMMON/lov_forms`; `LOV_BA_OUT_ITEMS` itself is missing)
- **Models:** SPSS3130 (query-only header + grid with a selected row), SPSS3120 (`add_activity`, `sadr_ini`, function
  submit EXECUTE_FUNCTION with a success message), SPSS2400 (Popup LOVs on LOV_APX functions with list columns).

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | One page 3140: static region SEARCH_BLK, query-only Form region VC (key ROWID = P0_PAGE_PK), read-only grid VBI, static region BL_ITEM_ENT | VC is single record / query only, VBI multi record / query only, SEARCH_BLK and BL_ITEM_ENT are control blocks on one canvas |
| 2 | Typing the container number submits EXECUTE_QUERY; PRE_QUERY returns the newest open export container (**D1**); the other records of the query are on the search page 314001 (page 0 SEARCH) | Forms EXECUTE_QUERY shows the first record (ORDER BY MFST_DT DESC); the next records are reached by scrolling |
| 3 | The current VBI record is the row selected in the grid (`P3140_BL_SEQ2`, `P3140_ITEM_SEQ2`, `P3140_DCLTN_AGENT_NBR`); the grid selects its first row on load | EXEC_FUNS / CHECK_BEFORE_INSERT / CALL_OUT_REQ_NBR_LOV read `:VBI.*` of the current record |
| 4 | **D2** – JOIN_EXP_DEC_DATA: `SEARCH_CNTNR_KEY_NEXT_ITEM` returns the statistical declaration of the container into hidden items `P3140_JOIN_*`; the grid shows them on every row and CHECK_BEFORE_INSERT uses the number | Forms assigns them to the current (first) VBI record only |
| 5 | Functions on the f345 drawer: DA `<code> EXECUTE-FUNCTION` sets `P3140_FUNCTION_CODE` and submits EXECUTE_FUNCTION; process EXECUTE-FUNCTION calls `SPSS3140.EXEC_FUNS`, success message = `P3140_FUNCTION_MESSAGE` | DML + messages of the program units (SPSS3120 pattern) |
| 6 | **D5** – DELET_CONTNR_ENTRY deletes the entries of every item of the container | Forms loops `FIRST_RECORD .. :SYSTEM.CURSOR_RECORD` in the cursor block (no GO_BLOCK) with the current VBI keys; the intent is "delete the container entry", symmetric to DO_INSERT (all items) |
| 7 | **D6** – one transaction: the `FORMS_DDL('COMMIT')` / `STANDARD.COMMIT` of CHECK_BEFORE_INSERT, DO_INSERT_IN_BL_IT_ENTRY, SADR_INI, DEL_BL_IT_ENTRY are dropped; a check error raised inside DO_INSERT is shown as is (Forms: the check alert and then the generic 'حدث خطأ أثناء عملية التسجيل') | APEX commits the page once and rolls back on error |
| 8 | Exit request (ENTRY_LOC_CD 4): Popup LOV `LOV_BA_OUT_REQS` on EXIT_REQ_NBR (approved requests of the port [/ importer]); FOS `EXIT_REQ_NBR_VALIDATE_ITEM` sets the date (**D3**: newest date of the number) and checks the delivery-order link; Popup LOV `LOV_BA_OUT_ITEMS` on OUT_ITEM_SEQ (**D4**) | CALL_OUT_REQ_NBR_LOV / CALL_OUT_ITEMS_LOV open two LOV forms and return values through globals |
| 9 | BL_ITEM_ENT PRE-INSERT / POST-INSERT / POST-UPDATE not converted | BL_ITEM_ENT is a non-database block (no base table): Forms never fires them |
| 10 | No new application item, Text Message or list dialog; reused LOV `LOV_BL_ITEM_ENTRY_LOC` (SPSS3120) | ENTRY_TYPE_CD is not on a canvas (hidden, value 1) |

## 2. Members (11 public)

| Member | Source | APEX caller |
|---|---|---|
| `P0_PAGE_PK_CHECK` | f345 key + block WHERE (MFST_TYPE 2 / 6; status not checked, D7) | process P0_PAGE_PK CHECK |
| `WHEN_NEW_FORM_INSTANCE` | FORM.WHEN-NEW-FORM-INSTANCE (ENTRY_DT := CUR_HIJ_DATE, ENTRY_TYPE_CD := 1) | process WHEN-NEW-FORM-INSTANCE |
| `PRE_QUERY` | SEARCH_CNTNR.KEY-NEXT-ITEM + block VC WHERE / ORDER BY | process EXECUTE-QUERY |
| `SEARCH_CNTNR_KEY_NEXT_ITEM` | SEARCH_CNTNR.KEY-NEXT-ITEM (DM-3402 JOIN_EXP_DEC_DATA) | process SEARCH_CNTNR KEY-NEXT-ITEM |
| `POST_QUERY` | VC.POST-QUERY + VC.MFST_TYPE3.POST-CHANGE + CGFK$QRY_VC_VC_CT_FK | process POST-QUERY (+ page-load alert) |
| `PRE_DELETE` | blocks VC / VBI Delete Allowed = false | process PRE-DELETE (page 0 DELETE) |
| `ENTRY_DT_VALIDATION` | BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM | validation ENTRY_DT VALIDATION, DA ENTRY_DT WHEN-VALIDATE-ITEM |
| `EXIT_REQ_NBR_VALIDATE_ITEM` | EXIT_REQ_NBR.KEY-LISTVAL → CALL_OUT_REQ_NBR_LOV (31-byte name: `WHEN_` dropped) | DA EXIT_REQ_NBR WHEN-VALIDATE-ITEM (FOS) |
| `ADJ_FUNS` | PU ADJ_FUNS (NULL) | process ADJ_FUNS → P3140_ADJ_FUNS |
| `EXEC_FUNS` | PU EXEC_FUNS (ALLOW_CNTNR_ENTRY / DELET_CONTNR_ENTRY) | process EXECUTE-FUNCTION |
| `PKG_VERSION` | f345 version block | – |

Private members (program units, Forms names): `check_before_insert` (+ `check_delivery_order`, the WALID ELKATAN
delivery-order block), `do_insert_in_bl_it_entry`, `del_bl_it_entry`, `sadr_ini` (as SPSS3120); helpers `add_activity`,
`container`, `bl_item`, `bl_of_item`, `item_entries`.

## 3. Forms logic not converted (with reason)

| Forms object | Reason |
|---|---|
| Frame triggers (NIB.*, TMPLT, timers, EDI_MSG, WHEN-WINDOW-ACTIVATED, KEY-* guards) | f345 page 0 toolbar, functions drawer, template |
| FORM.PRE-FORM date format / help globals (CGYR$, CGHP$) | APEX session settings / not used |
| BL_ITEM_ENT.PRE-INSERT / POST-INSERT / POST-UPDATE | non-database block: never fired |
| VC.PRE-QUERY / VBI.PRE-QUERY CGFK$DEFAULT_WHERE (QBE on CNTNR_TYPE / BL_NBR) | search text of page 314001 / IG toolbar search |
| MFST_DT3 / DCLTN_DCLTN_DT / EXIT_REQ_DT WHEN-VALIDATE-ITEM (Hijri check) | the items are not entrable |
| OPERATION_YARD_IN / OUT WHEN-VALIDATE-ITEM | `NULL` (code commented out); the items are not on a canvas |
| VC / VBI ON-ERROR | FORMS_APX.apex_error_handler (query-only blocks: no constraint message) |
| Designer LOVs (CGFK$VC_*, CGFK$VBI_*, CGDV$*) | items of query-only / hidden items |
| VBI.POST-QUERY "not found" message (لا يوجد بوليصة بهذا الرقم) | outer joins: an unknown BL leaves the columns empty |

## 4. External calls / grants

`FORMS_APX`, `ACTIVITY_DB.ADD_ACTIVITY` (objects 18-5-40, 18-24-1, 21-1-166), `GNRL.GET_CUSTOMS_SETTING`
(JOIN_EXP_DEC_DATA 27, CNTNR_TIME 18, 24HOURSEXP 21, CNTNR_MOVMENT_DM364 18, LINK_PC_IMPORT 21),
`SEA_SHPMT.CNTNR_MOVMENT`, `EDI_TRG.DATABASE_XML_CREATE`, `LIB_USR.PRTL_NEBRAS_SERVICES.BL_PARTS_APPLIED`.
Grants for LIB_APX_USR: SELECT on VSSL_BL_ITEMS, VSSL_BLS, DECLARATIONS, STATS_DCLTNS, IMPORTERS, CNTNR_TYPES, CG_REF_CODES,
SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, MSG_HDRS, VSSL_CNTNR_INSPCTS, BA_OUT_REQS, BA_OUT_REQS_VW; SELECT / UPDATE on
VSSL_CNTNRS; SELECT / INSERT / DELETE on BL_ITEM_ENTRIES. LOV_APX 013 needs SELECT on BA_OUT_REQS_VW, BA_OUT_ITEMS,
BA_STRG_REQ_ITEMS in the parsing schema.

## 5. Checks run

`scripts/gen_apex_spss3140.py` self-check (problems: none): members and parameter names of every `SPSS3140.` call
against the spec, LOV_APX functions / parameters (`lov_apx.check`), parameters qualified inside SQL
(`parameter_names.unqualified_in_sql`), no BOOLEAN in SQL, no unknown exception, no private function in SQL, FORMS_APX
helper copies / unknown FORMS_APX calls, identifiers ≤ 30 bytes.
