# SPSS2120 – Logic Extraction (step 02, phases 1 and 2)

- **Form:** SPSS2120 – تفاصيل المانفيست (header `VSSL_MFSTS`, query only; details `VSSL_BLS`, `VSSL_CNTNRS`, `VSSL_BL_ITEMS`, `BL_OWNER` = table `BL_OWNERS`)
- **Package:** `SPSS2120` version **004** (004: exception `SYS_INVALID_ROWID`; 003: the BOOLEAN parameters `p_stats` / `p_weight` / `p_export` no longer used inside SQL – ORA-00920 on 12.1.0.2; NUMBER locals `v_<name>_flag`) – `plsql/SPSS2120/spss2120_spec.sql`, `spss2120_body.sql` (NOT COMPILED); version 001
  (phase 1) kept in `rollback/SPSS2120/v001/`
- **Shared packages changed:** `LOV_APX` 008 → **009** (`plsql_templates/lov_apx.sql`; previous version `rollback/LOV_APX/v008/`):
  `LOV_SEA_FRGN_PORTS` renamed to the generic `SEA_FOREIGN_PORTS` (now used by SPSS2110 `LOV_SEA_FRGN_PORTS` and the SPSS2120
  `LOV_BL_FRGN_PORTS`, `LOV_OWNER_FRGN_PORTS`; `scripts/gen_apex_spss2110.py` and its export updated, one line); new
  `LOV_FRAME_AGNTS`, `LOV_BL_OWNERS`, `LOV_VSSL_CNTNRS` (manifest of `P0_PAGE_PK`), `LOV_OIL_BUYERS` (port), `LOV_CNTNR_TYPES`,
  `LOV_SEA_GOODS_TYPES`, `LOV_PKG_TYPES`. Phase 2: `LOV_APX` **010** (009 in `rollback/LOV_APX/v009/`): `LOV_OPEN_MANIFESTS`,
  `LOV_MULTI_CNTNRS`, `LOV_MULTI_BL_ITEMS`. `FORMS_APX` 004 and `SUPPORT_ENTRY` 003 unchanged (SPSS2120 calls
  `SUPPORT_ENTRY.OPEN_DIALOG`).
- **Inventory:** `analysis/SPSS2120/SPSS2120_inventory.md` (Forms code quoted in sections 6 and 9)
- **Produced:** 2026-11-30 by Claude Code (phase 1 and phase 2)
- **Rollback:** version 004 → reinstall `rollback/SPSS2120/v003/`; version 003 → `rollback/SPSS2120/v002/`; version 002 → `rollback/SPSS2120/v001/` (phase 1); whole form: `DROP PACKAGE LIB_APX_USR.SPSS2120;
  DROP PUBLIC SYNONYM SPSS2120;` LOV_APX: reinstall `rollback/LOV_APX/v009/lov_apx.sql` (phase 2) or `v008` (phase 1)
  (and regenerate SPSS2110 with `LOV_SEA_FRGN_PORTS` in `gen_apex_spss2110.py` line 254).

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | Two phases (user decision 2026-11-30): version 001 = manifest choice + the four blocks; EXEC_FUNS / ADJ_FUNS and their program units (27 functions) are phase 2 | inventory 15 #2 |
| 2 | Every member of a detail block takes `P_PAGE_PK` (ROWID of the manifest, `P0_PAGE_PK`) and reads the header row with the private `manifest(P_PAGE_PK)`, in place of `:VSSL_MFSTS.*` | dialogs 212002 – 212005 (user decision: lists + modal forms) |
| 3 | `:VSSL_BLS.BL_SEQ` read by the other blocks (current BL) = parameter `P_CURRENT_BL_SEQ` (the selected BL row of page 2120); the private `bl_row` reads the BL | Copy Value From / current record |
| 4 | WHEN-NEW-RECORD-INSTANCE of each block (MAKE_BLOCK_QUERY_ONLY, MAKE_FIELD_ENTRABLE, SET_ITEM_PROPERTY VISIBLE) = `<BLOCK>_NEW_RECORD_INSTANCE`, OUT flags Y / N (`P_INSERT_ALLOWED`, `P_UPDATE_ALLOWED`, `P_DELETE_ALLOWED`, `P_<ITEM>_LOCKED`, `P_<ITEM>_VISIBLE`) | CLAUDE.md §4c 1; one call per page load |
| 5 | PRE-INSERT / PRE-UPDATE / PRE-DELETE / POST-* = `<BLOCK>_PRE_INSERT` … called by the dialog processes before / after the native Form DML; the activity log (`activity_db.add_activity(18, 4 / 5 / 23, …)`) and MAFAME in the same members | CLAUDE.md §5 |
| 6 | PNLTY_STA.WHEN-VALIDATE-ITEM (BL_STA_CD := 11 when PNLTY_STA = 2, else 1) runs in `VSSL_BLS_PRE_INSERT` / `VSSL_BLS_PRE_UPDATE` (`P_BL_STA_CD IN OUT`): BL_STA_CD is a display-only list item, no DA may set it | readonly rule 2026-11-26 |
| 7 | Validation members return the error text (`<ITEM>_VALIDATION`), side effects (names, cleared dependants, flags) are separate `<ITEM>_WHEN_VALIDATE_ITEM` procedures (FOS return items) | CLAUDE.md §4a 2 |
| 8 | `STR.DISPARBMSG(s, n)` → `FORMS_APX.ARABIC_MESSAGE` / `FORM_TRIGGER_FAILURE`; Designer MSGGETTEXT texts = CIC_AMSG Arabic texts (13 'هذا <p1> غير موجود', 5 'لا يمكن حذف %s طالما أن التابع %s موجود', 78 '<p1> يجب إدخاله') | user review 2026-11-29 |
| 9 | DispArbMsg 'ERROR' without RAISE (BARRELS_QTY 18-885) is a message only: APEX alert, the value is kept | Forms behaviour |
| 10 | KEY-DELREC confirmations (FORM.KEY-DELREC, VSSL_CNTNRS one X-ray inspection USR_CONFIRM) and BL_OWNER.PRE-UPDATE 18-283 CONFIRM = native Confirm of the dialog buttons, texts prepared Before Header; PRE-DELETE of a container with more than one inspection is refused in `VSSL_CNTNRS_PRE_DELETE` | no dialog inside a DML trigger |
| 11 | Activity key = `PORT!TYPE!NBR!TO_CHAR(MFST_DT,'YYYY-MM-MI')!seq` exactly as the Forms code (MI = minutes, kept) | keys equal to the Forms rows |
| 12 | No COMMIT / ROLLBACK; `SYNCHRONIZE`, GO_BLOCK, navigation dropped | CLAUDE.md §7 |
| 13 | APEX-only texts (no Forms text: unknown value, no manifest, stage not allowed, choose a BL first, no items tab, delete not allowed) are constants `c_msg_*` flagged in the body | CLAUDE.md §6.6 |
| 14 | Kept with `-- SUGGESTION:` (5): P_MOSAFANEH subquery of PRE_QUERY compares VSSL_MFSTS with itself; BL_NBR / CNTNR_MRK uniqueness only for new records (Designer cursor); agent frame of the current BL in the container rules; ACTL_WGT subtracts the stored weight twice; owner of the current BL used by BL_OWNER rules | CLAUDE.md §6.6 |

## 2. Members (100 public, by section of the spec)

| Section | Members | Called by (APEX) |
|---|---|---|
| f345 helpers | `P0_PAGE_PK_CHECK`, `OPEN_DIALOG` (OUT URL of the dialog), `MANIFEST_CONTEXT` (keys of a new detail row), `DISABLE_MAFAME` | processes P0_PAGE_PK CHECK, MANIFEST CONTEXT, POST-INSERT / POST-DELETE; DAs `<BLOCK> CREATE-RECORD` |
| Form level | `WHEN_NEW_FORM_INSTANCE`, `PARAMETERS_ENTRY` | Before Header processes of 2120 |
| VSSL_MFSTS | `MFST_NBR_WHEN_VALIDATE_ITEM`, `PRE_QUERY` (→ ROWID), `POST_QUERY`, `WHEN_CREATE_RECORD`, `DETAILS_INSERT_ALLOWED`, `PRE_DELETE` | page 2120 |
| VSSL_BLS (36) | `VSSL_BLS_POST_QUERY`, `VSSL_BLS_WHEN_CREATE_RECORD`, `VSSL_BLS_NEW_RECORD_INSTANCE`, `VSSL_BLS_RECORD_VALIDATION`, 17 `<ITEM>_VALIDATION`, 10 `<ITEM>_WHEN_VALIDATE_ITEM`, `VSSL_BLS_PRE_INSERT`, `_PRE_UPDATE`, `_POST_UPDATE`, `_PRE_DELETE` | dialog 212002 |
| VSSL_CNTNRS (18) | `VSSL_CNTNRS_POST_QUERY`, `_WHEN_CREATE_RECORD`, `CNTNRS_NEW_RECORD_INSTANCE`, `CNTNRS_RECORD_VALIDATION`, validations / WVIs of CNTNR_SEQ, SHPG_AGNT_NBR, CNTNR_MRK, CNTNR_TYPE_CD, ACTL_TARE_WT, GOODS_WT, `VSSL_CNTNRS_PRE_INSERT`, `_POST_INSERT`, `_PRE_UPDATE`, `_POST_UPDATE`, `_PRE_DELETE` | dialog 212003 |
| VSSL_BL_ITEMS (22) | `VSSL_BL_ITEMS_POST_QUERY`, `_CREATE_RECORD`, `BL_ITEMS_NEW_RECORD_INSTANCE`, validations / WVIs of ITEM_SEQ, GDS_TYPE_CD, PKG_TYPE_CD, CNTNR_SEQ, L_VC_CNTNR_MRK, REGSTRD_QTY, ACTL_QTY, REGSTRD_WT, ACTL_WGT, STRG_LOC_CD, `VSSL_BL_ITEMS_PRE_INSERT`, `_PRE_UPDATE` (+ ACTION_CRCT_ITEM_QTY / _WT), `_POST_UPDATE`, `_PRE_DELETE` | dialog 212004 |
| BL_OWNER (12) | `BL_OWNER_POST_QUERY`, `BL_OWNER_NEW_RECORD_INSTANCE`, validations / WVIs of IMPR_NBR, FP_CTRY_CD, FP_PORT_CD, CITY_CD, `BL_OWNER_PRE_INSERT`, `_PRE_UPDATE`, `_PRE_DELETE` | dialog 212005 |

Private helpers: `yn`, `set_flags`, `msg`, `invalid`, `add_activity`, `hdate`, `manifest`, `manifest_key`, `enable_mafame`,
`port_setting`, `enable_mafame_edi_start`, `customs_setting`, `mfst_dt_chk_days`, look-up names (`port_name`, `agent_name`,
`country_name`, `foreign_port_name`, `contractor_name`), `bl_row`, `frame_row`, `single_frame_agent`, `edi_query_only`,
`exceed_bls`, `frame_edi_activity`, `agent_frame_has_room`, `container_bl_state`, `owner_bl_state`, `bls_in_correction`,
`container_items`, `item_mark_duplicate`, `refuse_if_children`; BLs: `validate_hawkma`, `delivery_declaration`,
`declaration_info`, `bl_frame`, `new_bl_owner`; containers: `container_type`, `empty_container_item`; items: `item_bl`,
`item_entries`, `correct_item_qty`, `correct_item_wt`. Names over 30 bytes were shortened (dropping `WHEN_` or the block part;
the comment keeps the Forms name): `BLS_AGNT_WHEN_VALIDATE_ITEM`, `BL_TOT_ITEMS_VALIDATE_ITEM`, `CNTNRS_AGNT_VALIDATE_ITEM`,
`ACTL_TARE_WT_VALIDATE_ITEM`, `ITEMS_CNTNR_VALIDATE_ITEM`, `REGSTRD_QTY_VALIDATE_ITEM`, `REGSTRD_WT_VALIDATE_ITEM`,
`VSSL_BL_ITEMS_CREATE_RECORD`, `BL_ITEMS_NEW_RECORD_INSTANCE`, `CNTNRS_NEW_RECORD_INSTANCE`.
The page item of `VSSL_BLS.L_DCLTN_ST_DCLTN_STA_DESC` is `P212002_DCLTN_STA_DESC` (parameter `P_DCLTN_STA_DESC`): the full name is 33 bytes.

## 3. External calls (TODO: MISSING SOURCE, signatures taken from the Forms calls)

`SEA_SHPMT.ENABLE_MAFAME`, `SEA_SHPMT.DISABLE_MAFAME`, `SEA_SHPMT.CHK_CNTNR_MRK_ENTRY(mark) RETURN NUMBER`,
`GNRL.GET_CUSTOMS_SETTING(name, obj)`; present in `plsql/Shared/`: `ACTIVITY_DB`, `HIJDATE_DB`.
Grants needed by `LIB_APX_USR` (definer rights): SELECT on the tables read by the package (VSSL_MFSTS, MFST_FRAMES, MFST_ROUTES,
SHPG_AGNTS, SHIPS, SD_PORTS, COUNTRIES, FORIEGN_PORTS, CITIES, IMPORTERS, PORT_CONTRACTORS, OIL_BUYERS, CNTNR_TYPES,
SEA_GOODS_TYPES, PKG_TYPES, CG_REF_CODES, SC_PORT_SETTING, DECLARATIONS, DCLTN_STATUS, DCLTN_TYPES, STATS_DCLTNS,
DEC_SEA_CRGO_DTL_LNK, DCLTN_REJ_ITEMS_VSSL, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, DELAY_SEA_DLVY_ITEMS, BL_ITEM_ENTRIES,
BL_OWNER_HIST, BL_FEES_CALC, BL_STRG_FEES, BA_STRG_CNTNRS, BA_STRG_REQ_ITEMS, SEA_BL_ACTNS, SHPMTS_TRNFR_ITEMS,
SHPMTS_TRNFR_MFSTS, TRANSHP_ITEMS, TRNST_SHPMNTS, CNTNR_SEALS, CNTNR_INSPECT_RSNS, VSSL_CNTNR_INSPCTS, XRAY_CNTNR_INSPCTS,
XRAY_PENDING_RESULTS, XRAY_SUSPCT_PRE_GATE, PENALTIES, PENALTY_DTLS, ACTIVITY_TRANSACTIONS); INSERT / UPDATE / DELETE on VSSL_BLS,
VSSL_CNTNRS, VSSL_BL_ITEMS, BL_OWNERS (+ INSERT BL_OWNERS from a BL, UPDATE MFST_FRAMES, SEA_DLVY_ITEMS, BA_STRG_REQ_ITEMS,
DELETE VSSL_CNTNR_INSPCTS); EXECUTE on SEA_SHPMT, GNRL, ACTIVITY_DB, HIJDATE_DB.

## 4. Checks run

`parameter_names.unqualified_in_sql` / `private_functions_in_sql`, `forms_apx_helpers.leftovers` / `unknown_calls`,
≤ 30-byte names and parameters, and the generator self-check (`scripts/gen_apex_spss2120.py`: every `SPSS2120.<member>` the
pages call exists in the spec with those parameter names): **problems: none** (2026-11-30). Not compiled (CLAUDE.md §6.10).

## 5. Phase 2 – the functions of the side menu (version 002, 2026-11-30)

### 5.1 Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | The functions run from the f345 drawer of page 2120 (user decision 2026-11-30) on the rows selected in the grids; the Forms current block = the grid clicked last. Every public function member takes that context (`P_BL_SEQ`, `P_CNTNR_SEQ`, `P_ITEM_BL_SEQ`, `P_ITEM_SEQ`, `P_OWNER_NBR`, `P_CURRENT_BLOCK`, user facts); the private `function_context` reads the rows (`t_function`) | the Page Functions list matches the page name |
| 2 | PU ADJ_FUNS is split: `ADJ_FUNS` = the manifest part (codes of the drawer: tab pages of the type, ALLOW_BILL_TRANSFORM, X-ray gate, inspections, containers); `check_function_rules` = the record part (stage / status / declaration / endorsement / shortage gate / instructions …), refused with an APEX-only text | the drawer is built with the page |
| 3 | PU EXEC_FUNS is split by what a function does: `CHECK_FUNCTION` (its checks + CONFIRM text), `CALL_FUNCTION` (what it opens), `EXEC_FUNS` (data functions, on submit), `CHOSEN_DIALOG` (support functions after SUPPORT_ENTRY), and the dialog members `BLS_FUNCTION`, `CNTNRS_FUNCTION`, `DECOMP_START` / `DECOMP_NEXT`, `BL_ITEMS_GROUP_INSERT` | one member per step, about 80 lines |
| 4 | `:<BLOCK>.CHOSEN_FUN` / `:GLOBAL.BL_UNLD_DT` / `:GLOBAL.BL_CRRCT` / `:GLOBAL.CRRCT_CNTNR` = the dialog item `P2120nn_CHOSEN_FUN` (internal codes `CRRCT_CNTNR1` / `CRRCT_CNTNR2` / `LCL_CRCT_CNTNR_WT` for CRRCT_CNTNR); `FUNCTION_MODE` gives the items the function opens; the PRE-UPDATE members got trailing parameters `P_CHOSEN_FUN` + the letter `G_*` (DEFAULT NULL) and log / journal as the Forms branches | no session state in the package |
| 5 | A function that changes an item of the record and commits also runs the block PRE-UPDATE of that commit: `bl_function_commit` / `cntnr_function_commit` (contractor 18-406, MAFAME, activity 18-4-2 / 18-5-2); CRRCT_BL logs 18-4-5 (`:GLOBAL.BL_CRRCT`) | Forms COMMIT of a changed record |
| 6 | Multi-select LOV forms: LOV_MULTI_CNTNRS = Checkbox Group (`apex_string.split(..., ':')`); LOV_MULTI_BL_ITEMS (one call per new BL in BL_PARTATIONS) = one round per submit of the BL dialog, rounds kept in the collection `COLLECTION_BL_DECOMP` (n001 round, n002 item) | :GLOBAL.SELECTED_CNTNRS / SELECTED_ITEMS |
| 7 | CALL_VSSL_MNFST_LOV = Popup LOV `LOV_OPEN_MANIFESTS` (R = ROWID); RE_EXPORT_BILL's second CONFIRM («هل تريد نقل البوليصة إلى مانفيست صادر؟ للتسديد فقط إضغط لا») = choosing an export manifest or not | one dialog, two answers |
| 8 | The Forms CONFIRM / USR_CONFIRM questions are asked by the page before the function (`P_CONFIRM_TEXT`): 18-279, 18-314, MODIFY_WITH_DCLTN_ATCHD, CANCEL_BL (with its two INFORMATION alerts), PRINT_SHORT_CERTFY (reprint), CD_04451 (USR_WARNING_C), TRNFR / RE_EXPORT (dialog button), SUP_CHNG_BL_SHPMT_GNRL_DESC 18-279 inside PRE-UPDATE (`P_UPDATE_ITEMS`) | no dialog inside a member |
| 9 | Module calls (CD45_OPEN_JRNLS_FRM, OPEN_BL_ACTNS_FRM) and the report of ISSUE / PRINT_SHORT_CERTFY resolve the module of the function in SC_SYSTEM_OBJECTS (`called_module`, as SPSS2110): a page named like the module / `<REPORT>_ARD.ARD_<REPORT>`; `page_url`, `called_module`, `ard_link` are copies of the SPSS2110 private helpers (`-- SUGGESTION` move to FORMS_APX) | TMPLT EXECUTE_FUNCTION |
| 10 | Kept with `-- SUGGESTION:` (Forms behaviour): ACCEPT_BL activity key repeats MFST_DT in place of MFST_NBR; CANCEL_OLD_CNTN container key ends with the BL seq; CANCEL_CNTNR_XRAY key uses MFST_DT without a mask and its "delete" branch clears the whole manifest; INSERT_GROUP_CHECK counts the BL items twice for containers; BL_PARTATIONS loses the items given to no new BL; ADJ_FUNS's support part re-enables CRCT_BL_PNLTY_STAT / CRCT_SHPMT_TYPE; CD_04453 reads the current item / container of other blocks | CLAUDE.md §6.6 |

### 5.2 Members (version 002)

| Member | Called by (APEX) | Source |
|---|---|---|
| `ADJ_FUNS` → code list | process ADJ_FUNS (page 2120, `P2120_ADJ_FUNS`) | PU ADJ_FUNS (manifest part) |
| `CHECK_FUNCTION` (OUT `P_CONFIRM_TEXT`) | DA `<CODE> EXECUTE-FUNCTION` (FOS) | PU ADJ_FUNS record part, EXEC_FUNS checks, CHECK_DCLTN, CHK_CRCT_ITEM_QTY / _WT, CHECK_BL_FEES, CHK_UNLD_DT_UPDT, VALIDATE_HAWKMA |
| `CALL_FUNCTION` (OUT `P_CALL_URL`, `P_CALL_TARGET`, `P_FUNCTION_PENDING`) | DA FUNCTION CONFIRMED (FOS) | TMPLT EXECUTE_FUNCTION, DSP_CNTNR_BLS, DSP_BL_CNTNRS, DSP_OWNER_BLS / _CNTNRS, CALL_BL_INSTS, CHECK_CNTNR_BL_STAGE, PRINT_SHORT_CERTFY DML |
| `EXEC_FUNS` (OUT `P_MESSAGE`) | process EXECUTE-FUNCTION | EXEC_FUNS data codes, ACCEPT_BL, SUBMIT_BL, BL_DEL_ALL_ITEMS, CALL_CANCEL_BL, CLEAR_CNTNR_WITH_CASE, CANCEL_CNTNR_XRAY, CHECK_CAN_CANCEL_XRAY |
| `CHOSEN_DIALOG` | DA SUPPORT_ENTRY DIALOG CLOSED (FOS) | EXEC_FUNS support functions after CALL_FORM('SUPPORT_ENTRY') |
| `FUNCTION_MODE` | process FUNCTION MODE (dialogs 212002 – 212004) | WHEN-NEW-RECORD-INSTANCE CHOSEN_FUN parts, CHANGE_BLOCK_ITEMS_PROPS |
| `BLS_FUNCTION` | process BLS FUNCTION (212002) | EXEC_FUN_CD_04453, TRNFR_BL_TO_ANTHR_MFST, RE_EXPORT_BILL |
| `CNTNRS_FUNCTION` | process CNTNRS FUNCTION (212003) | EXEC_FUN_CD_04453 (containers) |
| `DECOMP_START`, `DECOMP_NEXT` | processes DECOMP START / DECOMP NEXT (212002) | BL_PARTATIONS, CALL_MULTI_BL_ITEMS_LOV |
| `BL_ITEMS_GROUP_INSERT` | process BL_ITEMS GROUP INSERT (212004) | CD50 / CD55, CHECK_ITEMS_DATA, INSERT_GROUP_CHECK, ADD_CNTNS_GRP_ITEMS, CHECK_ITEMS_SHACIH, CHECK_OP, INSERT_CHASIH_GROUP |
| changed: `VSSL_BLS_PRE_UPDATE`, `VSSL_CNTNRS_PRE_INSERT` / `_PRE_UPDATE`, `VSSL_BL_ITEMS_PRE_UPDATE`, `OWNR_NM_WHEN_VALIDATE_ITEM`, `GDS_TYPE_WHEN_VALIDATE_ITEM`, `BL_UNLD_DT_VALIDATION` | dialogs (new trailing parameters, DEFAULT NULL) | the CHOSEN_FUN branches of the block triggers |

New private helpers: `add_activity_object`, `journaling_on`, `change_bl_owner`, `bl_function_save`, `cntnr_row`, `item_row`,
`function_context`, `function_block`, `function_kind`, `bl_dlvy_edi_pending`, `cntnr_edi_pending`, `check_bl_pending`,
`check_edi_agent`, `check_bl_agent`, `check_declaration`, `require_record`, `bl_shortage_count`, `bl_fees_paid`,
`check_item_correction`, `check_function_record`, `bl_shortage_gate`, `bl_instructions`, `xray_function_allowed`,
`check_function_rules`, `check_function_data`, `bl_function_commit`, `cntnr_function_commit`, `bl_containers_error`,
`accept_bl`, `submit_bl`, `cancel_bl_instructions`, `cancel_bl`, `cancel_xray`, `xray_transfer_container`, `xray_reason_error`,
`target_manifest`, `copy_frame_count`, `copy_bl`, `bl_partitions`, `chassis_pattern_valid`, `chassis_mark`, `page_url`,
`called_module`, `ard_link`, `dialog_url`, `record_rowid`, `container_bl_stage`, `shortage_certificate`.

### 5.3 External calls and grants (phase 2)

TODO: MISSING SOURCE `SEA_SHPMT.REVIEW_MFST_DATA`, `REVIEW_BL_DATA`, `CHNG_BL_STG`, `READJUST_MFST_STAGE`, `ACCEPT_SPECIAL_BL`,
`CHK_CNTNR_CONTENTS`, `CAN_UPDATE_BL_OWNER`, `UPDATE_BL_DLVY_OWNER`; `REVENUE.GET_FISCAL_YEAR_START` (signatures from the Forms
calls). Grants: SELECT on VSSL_BL_SHORTAGES (+ INSERT, UPDATE), SC_SYSTEM_OBJECTS, CSTMS_INSTS, SZD_REPORTS, DCLTN_GATE_TRANS,
DCLTN_DLVY_STRGS, DCLTN_STRGS, COLL_ORDERS, LOAD_PERMITS; INSERT on VSSL_CNTNR_INSPCTS, BL_ITEM_ENTRIES, MFST_FRAMES; UPDATE on
BA_STRG_CNTNRS; EXECUTE on REVENUE, SUPPORT_ENTRY; APEX views APEX_APPLICATION_PAGES / _PAGE_ITEMS and APEX_COLLECTION (as SPSS2110).
TODO: the RDF of the shortage certificate (report module of ISSUE / PRINT_SHORT_CERTFY) is not in the repository – its ARD
package is missing; `VSSL_BL_SHORTAGES.USR_ISSUE` gets the user id (Forms: `:PARAMETER.P_USER_NAME`).

### 5.4 Checks run (phase 2)

`parameter_names.unqualified_in_sql` / `private_functions_in_sql` (after `qualify_sql`), `forms_apx_helpers.leftovers` /
`unknown_calls`, ≤ 30-byte names, private subprograms defined before use, declarations before the first subprogram body, and the
generator self-check (every `SPSS2120.<member>` call of the pages with its parameter names): **problems: none**. Not compiled.
