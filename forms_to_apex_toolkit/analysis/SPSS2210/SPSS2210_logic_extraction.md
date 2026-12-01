# SPSS2210 – Logic Extraction (step 02)

- **Form:** SPSS2210 (رحلات نقل البضائع بين الجمارك البحرية والميناء الجاف - transfer voyages), application 203530
- **Package:** `plsql/SPSS2210/spss2210_spec.sql` / `spss2210_body.sql` – `LIB_APX_USR.SPSS2210`, version **002**
  (phases 1 + 2; 001 = phase 1 in `rollback/SPSS2210/v001/`), NOT COMPILED
- **Shared package:** `plsql_templates/lov_apx.sql` – `LIB_APX_USR.LOV_APX` **011** (010 in `rollback/LOV_APX/v010/`):
  `LOV_OPEN_MANIFESTS` renamed `VESSEL_MANIFESTS` with `P_OPEN_ONLY` (now used by SPSS2120 and SPSS2210, CLAUDE.md 4d
  rule 2; the SPSS2120 export was regenerated, one line changed), new `LOV_VSSL_BLS`, `LOV_CNTNRS_MULTI_SEL` (phase 2)
- **Author / date:** Claude Code, 2026-12-01
- **Inputs:** `analysis/SPSS2210/SPSS2210_inventory.md`, `forms/SPSS/SPSS2210_fmb.xml`, LOV forms `LOV_VSSL_MFSTS`,
  `LOV_VSSL_BLS`, `CIC_LIB.pld` (`INTRFACE.MAKE_BLOCK_FULL_OPERATION`)

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | **Two phases** (as SPSS2110 / SPSS2120): phase 1 = the voyage and the four tab blocks with their DML and checks; phase 2 = the 17 side-menu functions (PU ADJ_FUNS / EXEC_FUNS) | size (≈ 2,500 business lines); the functions need the drawer pattern of SPSS2120 phase 2 |
| 2 | Layout of SPSS2120 (user decision 2026-11-30 for single-record detail blocks): page 2210 = editable header Form region + Tabs Container with read-only grids, one modal Form dialog per detail block (221002 / 221003 / 221004) | the detail blocks are single-record layouts |
| 3 | `SHPMTS_TRNFR_ITEMS` has no native DML: dialog 221003 shows the row; CREATE runs `SHPMTS_TRNFR_ITEMS_ON_INSERT` (PRE-INSERT + ON-INSERT ATTCH_BL_ITEMS + CHNG_BL_STATUS + POST-INSERT), DELETE runs `SHPMTS_TRNFR_ITEMS_ON_DELETE` | the Forms ON-INSERT / ON-DELETE replace the row DML by all the items of the BL |
| 4 | Rights of PU CHK_USR_STAT = two flags. `MAKE_BLOCK_FULL_OPERATION(block, insert, update, delete)`: insert is TRUE in every branch; the update of the voyage needs status not in (4, 6, 7) and a manifest employee (user type ≠ 3); the update / delete of the details also allows the shipping agent in status 1 / 3 | read from CIC_LIB.pld; the `VYG_HAS_BL_ATCHD_TO_DCLTN` branch is dead (its call is commented out) |
| 5 | Container tab: control block DUMMY = static region (mark + button `ATTACH_CNTNR` = KEY-NEXT-ITEM); `SHPMTS_TRNFR_ITEMS_CNTNR` = read-only grid, KEY-DELREC = button `DETACH_CNTNR` on the selected row (confirm text from `ITEMS_CNTNR_CONFIRM_TEXT`, one line of JavaScript, then submit) | KEY-DELREC of a query-only block is not a row delete |
| 6 | Vessel manifest of a transfer manifest: typed number (VSSL_MFST_NBR WHEN-VALIDATE-ITEM: one -> date + DISP_MFST_DATA; several -> "choose from the list") or the Popup LOV `LOV_VSSL_MFSTS` on the non-database item `VSSL_MFST_LOV_BUT` (R = ROWID) | the number is not unique without the date |
| 7 | The BL of an items row is chosen in the Popup LOV `LOV_VSSL_BLS` (CALL_MFST_BLS_LOV: open BLs of the vessel manifest for the voyage destination) and checked by `BL_SEQ_VALIDATION` (CHK_VALID_BL) | – |
| 8 | Hijri dates as text in `FORMS_APX.HIJRI_DATE_FORMAT` (Form items with the mask `&P<page>_HIJRI_DATE_FORMAT.`); the activity keys use `YYYY-MM-MI` as SPSS2110 / SPSS2120 | project standard |
| 9 | New application item `P_VYG_OPRTN` (menu parameter); new LOVs `LOV_TRNFR_VYG_STATUS`, `LOV_TRNSPORT_METHOD` (REFERENCE_CODES), `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS`; 12 Text Messages of the ON-ERROR constraint texts (`STI_TVM_FK` has two errors: `STI_TVM_FK` = ORA-02291, `STI_TVM_FK_02292` = ORA-02292, FORMS_APX 005) | – |

## 2. Members (public)

| Member | Source | APEX caller |
|---|---|---|
| `P0_PAGE_PK_CHECK` | f345 key | process P0_PAGE_PK CHECK (2210) |
| `VOYAGE_CONTEXT` | copy-value-from SHPMTS_TRNFR_LETRS (join conditions) | process VOYAGE CONTEXT (221002, 221004) |
| `OPEN_DIALOG` | CREATE_RECORD in the block of the tab | DA `<BLOCK> CREATE-RECORD` (FOS) |
| `WHEN_CREATE_RECORD` | SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE (P_VYG_OPRTN, FILL_PORT_FLDS) | process WHEN-CREATE-RECORD |
| `CHK_USR_STAT` | PU CHK_USR_STAT | process CHK_USR_STAT |
| `HEADER_UPDATE_VALIDATION` | CHK_USR_STAT update rule of the master | validation SHPMTS_TRNFR_LETRS UPDATE |
| `SRCE_PORT_CD_VALIDATION` / `SRCE_PORT_CD_VALIDATE_ITEM` | SRCE_PORT_CD.WHEN-VALIDATE-ITEM | validation + DA |
| `DEST_PORT_CD_VALIDATION` / `DEST_PORT_CD_VALIDATE_ITEM` | DEST_PORT_CD.WHEN-VALIDATE-ITEM (DISP_DEST_PORT_NM) | validation + DA |
| `VYG_NBR_WHEN_VALIDATE_ITEM` | VYG_NBR.WHEN-VALIDATE-ITEM (0 -> 18-44, 1 -> query, > 1 -> list) | DA |
| `PRE_QUERY` | VYG_NBR + VYG_DT.WHEN-NEW-ITEM-INSTANCE + PRE-QUERY | process EXECUTE-QUERY |
| `VYG_DT_VALIDATION` / `VYG_DT_WHEN_VALIDATE_ITEM` | VYG_DT.WHEN-VALIDATE-ITEM (18-46 error, 18-247 warning) | validation + DA |
| `VYG_UNLD_DT_VALIDATION` | VYG_UNLD_DT.WHEN-VALIDATE-ITEM (18-49) | validation + DA |
| `POST_QUERY` | SHPMTS_TRNFR_LETRS.POST-QUERY + DSP_TOTALS | process POST-QUERY |
| `PRE_INSERT` / `PRE_UPDATE` / `POST_UPDATE` / `PRE_DELETE` | the master DML triggers | processes |
| `MFSTS_NEW_RECORD_INSTANCE` | SHPMTS_TRNFR_MFSTS.WHEN-NEW-RECORD-INSTANCE + CHK_USR_STAT | process (221002) |
| `MFSTS_POST_QUERY` | POST-QUERY / DISP_MFST_DATA | process (221002) |
| `VYG_MFST_NBR_VALIDATION` | VYG_MFST_NBR.WHEN-VALIDATE-ITEM (18-555) | validation |
| `VSSL_MFST_NBR_VALIDATION` / `VSSL_MFST_NBR_VALIDATE_ITEM` | VSSL_MFST_NBR.WHEN-VALIDATE-ITEM (18-51) | validation + DA |
| `VSSL_MFST_LOV_BUT_SELECTED` | VSSL_MFST_LOV_BUT.WHEN-BUTTON-PRESSED | DA (Popup LOV change) |
| `SHPMTS_TRNFR_MFSTS_PRE_INSERT` / `_PRE_UPDATE` / `_PRE_DELETE` | the manifest DML triggers (activity 18-13-n) | processes (221002) |
| `ITEMS_CONTEXT` | WHEN-CREATE-RECORD / WHEN-NEW-RECORD-INSTANCE of SHPMTS_TRNFR_ITEMS | process (221003) |
| `ITEMS_NEW_RECORD_INSTANCE` | CHK_USR_STAT rights of the items | process (221003) |
| `ITEMS_POST_QUERY` | POST-QUERY (CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST) / DISP_BL_DATA / DISP_BL_ITEM_DATA | process + DA (221003) |
| `BL_SEQ_VALIDATION` | BL_SEQ.WHEN-VALIDATE-ITEM -> CHK_VALID_BL | validation + DA |
| `SHPMTS_TRNFR_ITEMS_ON_INSERT` / `_ON_DELETE` | PRE / ON / POST-INSERT, PRE / ON / POST-DELETE | processes (221003) |
| `VAR_CNTNR_MRK_VALIDATION` | DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM | validation + DA |
| `VAR_CNTNR_MRK_KEY_NEXT_ITEM` | DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM | process (request ATTACH_CNTNR) |
| `ITEMS_CNTNR_CONFIRM_TEXT` / `ITEMS_CNTNR_KEY_DELREC` | SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC | DA + process (request DETACH_CNTNR) |
| `TRNFR_MTHDS_PRE_INSERT` | TRNFR_MTHDS.PRE-INSERT (MTHD_SEQ) | process (221004) |

Private members keep the Forms program-unit names: `DSP_TOTALS`, `DISP_MFST_DATA`, `GET_NEXT_TI_SEQ`, `CHNG_BL_STATUS`,
`CHANGE_SPECIFIC_BL_STATUS`, `ATTACH_SPECIFIC_BILL`, `DETACH_SPECIFIC_BL`, `CHK_BL_ATTCHD_VYG`, `GET_CNTNR_ATTACHED_VYG_MSG`,
`DISP_BL_STATUS`; helpers `letter`, `trnfr_manifest`, `port_name`, `add_activity`, `activity_key`, `bl_key`, `rules`, `hdate`.

## 3. Forms logic not converted in phase 1 (with reason)

| Forms object | Reason |
|---|---|
| CHNG_VYG_STA, CHK_VYG_DTLS_EXIST | used only by hidden buttons / not called |
| Frame triggers (NIB.*, TMPLT, timers, EDI_MSG, KEY-* guards, KEY-HELP) | f345 page 0 toolbar, functions drawer, template |
| Hidden buttons MOVE2AGNT, MOV2CSTMS, BACK2AGNT, ACPT_VYG, TRNFR2DEST, RVIW_VSSL | no canvas (never shown) |
| CGFK$DEFAULT_WHERE of the PRE-QUERY triggers (QBE on names) | search text of page 221001 / grid filters |
| CHK_VYG_HAS_BL_DCLTN_ATCH | its only call is commented out |
| BL_ITEMS_LOV_BUT / CALL_BL_ITEMS_LOV (choose another item of the BL) | ON-INSERT attaches every item of the BL anyway; the dialog shows the first item (D4) |
| ON-ERROR of the blocks | Text Messages + FORMS_APX.apex_error_handler; the privilege texts are DB grants |

## 3a. Phase 2 – functions (package 002)

| Decision | Reason |
|---|---|
| Functions on the f345 drawer of page 2210 (SPSS2120 phase-2 pattern): `ADJ_FUNS` (voyage part) filters the drawer; `CHECK_FUNCTION` re-checks it and adds the block part of ADJ_FUNS (grid clicked last `P2210_CURRENT_BLOCK`, selected manifest / items row), the 18-243 check and the confirm of `CHK_MANY_BLS_CNTNRS`; `CALL_FUNCTION` dispatches; `EXEC_FUNS` runs the data functions on submit | ADJ_FUNS cannot follow the cursor in APEX; the drawer shows the voyage-level list |
| Data functions = `EXEC_FUNS`: new VYG_STA_CD with the PRE-UPDATE / POST-UPDATE MAFAME flags and ACTIVITY 18-12-n (`:GLOBAL.FROM_EXEC_FUNS = 1`: no 18-12-2); TRNFR2DEST / RE_OPEN_* call the DB procedures SET_DEST_PORT_CD, RE_OPEN_VYG_BILLS, RE_OPEN_ADD_VYG_BLS (TODO: MISSING SOURCE) | Forms EXEC_FUNS + COMMIT |
| CHK_MANY_BLS_CNTNRS asks once with every container in one text (Forms: one USR_CONFIRM per container, and per voyage item - duplicates); DISTINCT containers (SUGGESTION) | one confirm before the submit |
| Lists DSP_BLS / DSP_SHRTG_BLS / DSP_CNTNRS / DSP_CHASIH = read-only dialogs 9011 LOV_TRNFR_BLS / 9012 LOV_TRNFR_CNTNRS / 9013 LOV_TRNFR_VEHICLS (queries of the LOV forms; one row per BL / container as their POST-QUERY); `P_SHRTG_BLS` is not a parameter of LOV_TRNFR_BLS, so DSP_SHRTG_BLS shows the same list | as SPSS2120 9006 - 9008 |
| Modules (REVIW_BL, CD45_OPEN_JRNLS_FRM, OPEN_VSSL_DTLS) and reports (PRINT_VYG, PRINT_VYG_MFST, PRINT_TRNMNF) are resolved at run time from SC_SYSTEM_OBJECTS.FUN_MODULE (SYS_TYPE 5 page with the module name / 6 ARD link); REVIW_BL into SPSS2120 sets the application items P_MFST_* (P_MFST_STAT 4) as SPSS2110 003 | TMPLT EXECUTE_FUNCTION |
| DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL (missed in phase 1) = Checkbox Group `P2210_SELECTED_CNTNRS` on `LOV_CNTNRS_MULTI_SEL` + button ATTACH_SELECTED → `ATTACH_BLS_AND_CNTNRS` | LOV form LOV_CNTNRS_MULTI_SEL not in the repository (TODO: MISSING SOURCE): built from its call parameters and the cursor CNTNR_BLS; `:GLOBAL.SELECTED_BLS` (BLs without container) is not offered |

New public members: `ADJ_FUNS`, `CHECK_FUNCTION`, `CALL_FUNCTION`, `EXEC_FUNS`, `ATTACH_BLS_AND_CNTNRS`; private
`allowed_functions`, `in_list`, `item_row`, `check_block`, `CHK_MANY_BLS_CNTNRS`, `called_module`, `page_url`, `ard_link`,
`set_voyage_status`.

## 4. External calls / grants

`ACTIVITY_DB.ADD_ACTIVITY` (as SPSS2120), `SEA_SHPMT.ENABLE_MAFAME` / `DISABLE_MAFAME` / `SET_AME_TRNSFER_DATA` (signature
of SET_AME_TRNSFER_DATA unchecked), `REVENUE.GET_FISCAL_YEAR_START` (TODO: MISSING SOURCE, as SPSS2110), `HIJDATE_DB`
(`HIJ_DATE_DIFF_IN_DAYS`, `COMPARE_HIJ_DATES`), `FORMS_APX`, `APEX_PAGE`. Grants for LIB_APX_USR: SELECT / INSERT / UPDATE on
SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, TRNFR_MTHDS; SELECT / INSERT / DELETE on SHPMTS_TRNFR_ITEMS; SELECT / UPDATE on
VSSL_BLS, VSSL_BL_ITEMS; SELECT on VSSL_MFSTS, VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS, SHPG_AGNTS, SHIPS, SD_PORTS,
SEA_GOODS_TYPES, SC_PORT_SETTING; EXECUTE on the packages above. Phase 2: EXECUTE on the DB procedures SET_DEST_PORT_CD,
RE_OPEN_VYG_BILLS, RE_OPEN_ADD_VYG_BLS (TODO: MISSING SOURCE - called as in Forms); SELECT on SC_SYSTEM_OBJECTS; the APEX
views APEX_APPLICATION_PAGES / _PAGE_ITEMS (public).

## 5. Checks run

`scripts/gen_apex_spss2210.py` self-check (problems: none): members and parameter names of every `SPSS2210.` call against
the spec, parameters qualified inside SQL (`parameter_names.unqualified_in_sql`), no BOOLEAN in SQL, no unknown exception,
no private function in SQL, FORMS_APX helper copies / unknown FORMS_APX calls, identifiers ≤ 30 bytes, LOV_APX functions
and parameters (`lov_apx.check`).
