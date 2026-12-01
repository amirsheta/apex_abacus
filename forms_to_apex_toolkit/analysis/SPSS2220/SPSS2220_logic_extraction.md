# SPSS2220 – Logic Extraction (step 02)

- **Form:** SPSS2220 (function SPSS6200, enquiry on a transfer voyage), application 203530
- **Package:** `plsql/SPSS2220/spss2220_spec.sql` / `spss2220_body.sql` – `LIB_APX_USR.SPSS2220`, version **002** (001 in `rollback/SPSS2220/v001/`), NOT COMPILED
- **Author / date:** Claude Code, 2026-12-01
- **Inputs:** `analysis/SPSS2220/SPSS2220_inventory.md`, `forms/SPSS/SPSS2220_fmb.xml`, LOV form `LOV_SEA_TRNFR_VYGS`
  (`forms/COMMON/lov_forms`); list dialogs 9007 / 9009 / 9010 already converted (SPSS2120 / SPSS2130)

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | One page 2220 with the header Form region (not editable) and two read-only grids TRNFR_MFSTS / TRNFR_ITEMS | Every block is query only (Update / Delete Allowed = false, detail blocks Insert Allowed = false); the header insert cannot form a voyage (VYG_DT Insert Allowed = false). SPSS2130 layout without the editable grid |
| 2 | The Designer block synchronisation (CGBS$, no Forms relation) becomes SQL joins: TRNFR_MFSTS on the header keys, TRNFR_ITEMS on the manifest selected in the grid (`P2220_TRNFR_MFSTS_ROW_ID`) | Same as SPSS2120 / SPSS2130 ("current record") |
| 3 | The current TRNFR_ITEMS record (keys of the functions) = the row selected in the grid (`P2220_TRNFR_ITEMS_ROW_ID`, ROWID of SHPMTS_TRNFR_ITEMS); `CALL_FUNCTION` reads the keys from that row and checks it belongs to the open voyage | ROWID instead of five page items; the keys never travel through the browser |
| 4 | POST-QUERY look-ups (`CGFK$QRY_TRNFR_MFSTS_TVM_VM_FK`, `CGFK$QRY_TRNFR_ITEMS_STI_VBI_F`) are outer joins of the grid SQL; no package member | display only; Forms kept the row too (message only) |
| 5 | TRNFR_MFSTS.PRE-QUERY `VSSL_MFST_TYPE := 1` = grid filter `x.vssl_mfst_type = 1` | Forms behaviour kept |
| 6 | Functions on the f345 drawer: CD5 / CD10 / CD20 open the existing dialogs 9007 / 9009 / 9010; `TRNFR_TO_LEFT` = page submit SAVE, answered by PRE-UPDATE ("nothing to save", FRM-40401) | EXEC_FUNS COMMIT_FORM in a form that cannot change anything |
| 7 | Port item: Popup LOV `LOV_SD_PORTS` (existing), default = the user's port **P_CURR_PORT_CD** (Forms InitializeValue 30) | User decision 2026-12-01 (deviation D2, package 002) |
| 8 | Search page 222001 = LOV form LOV_SEA_TRNFR_VYGS block TRNFR_VYGS (port NVL(P_SRC_PORT, P_CURR_PORT_CD) – Forms fallback 30, user decision 2026-12-01 – optional voyage number, destination port name) | CALL_VYG_LOV |
| 9 | No new LOV, Text Message, application item or list dialog | everything exists in 203530 |

## 2. Members (12 public)

| Member | Source | APEX caller |
|---|---|---|
| `P0_PAGE_PK_CHECK` | f345 key (ROWID of SHPMTS_TRNFR_LETRS) | process P0_PAGE_PK CHECK |
| `WHEN_CREATE_RECORD` | L_STL_SRCE_PORT_CD InitializeValue (P_CURR_PORT_CD instead of 30) + PORT_NAME | process WHEN-CREATE-RECORD |
| `L_STL_SRCE_PORT_CD_VALIDATION` | TRNF_LTRS.L_STL_SRCE_PORT_CD.WHEN-VALIDATE-ITEM (18-200, CGFK SDP) | validation L_STL_SRCE_PORT_CD VALIDATION |
| `SRCE_PORT_CD_VALIDATE_ITEM` | same + PORT_NAME (full name `L_STL_SRCE_PORT_CD_WHEN_VALIDATE_ITEM` > 30 bytes) | DA L_STL_SRCE_PORT_CD WHEN-VALIDATE-ITEM (FOS) |
| `L_STL_VYG_NBR_KEY_NEXT_ITEM` | TRNF_LTRS.L_STL_VYG_NBR.KEY-NEXT-ITEM (count 0 / 1 / > 1) | DA L_STL_VYG_NBR KEY-NEXT-ITEM (FOS) |
| `PRE_QUERY` | KEY-NEXT-ITEM (globals) + TRNF_LTRS.PRE-QUERY | process EXECUTE-QUERY |
| `POST_QUERY` | TRNF_LTRS.POST-QUERY (CGFK$QRY_TRNF_LTRS_TV_SDP_FK) | process POST-QUERY |
| `PRE_UPDATE` | Update Allowed = false (SAVE / TRNFR_TO_LEFT) | process PRE-UPDATE |
| `PRE_DELETE` | Delete Allowed = false | process PRE-DELETE |
| `ADJ_FUNS` | PU ADJ_FUNS | process ADJ_FUNS → P2220_ADJ_FUNS |
| `CALL_FUNCTION` | PU EXEC_FUNS + CALL_BL_CNTNRS_LOV / CALL_BL_ITEMS_LOV / CALL_BL_DLVRY_LOV (+ the container check of ADJ_FUNS) | DA `<code> EXECUTE-FUNCTION` (FOS) |
| `PKG_VERSION` | f345 version block | – |

Private helpers: `port_name`, `page_url` (as SPSS2130).

## 3. Forms logic not converted (with reason)

| Forms object | Reason |
|---|---|
| Frame triggers (NIB.*, TMPLT, timers, EDI_MSG, WHEN-WINDOW-ACTIVATED, KEY-* guards) | f345 page 0 toolbar, functions drawer, template |
| `:GLOBAL.*` set in WHEN-NEW-FORM-INSTANCE (VYG_NBR, VYG_DT, PORT_CD, BLS_DOMAIN, SAVE_TIMER …) | session state of the Forms LOV-form hand-over; APEX passes the ROWID in P0_PAGE_PK |
| Hijri WHEN-VALIDATE-ITEM of VYG_DT / VYG_ARVL_DT / VYG_UNLD_DT / VYG_MFST_DT / VSSL_MFST_DT, calendars KEY-LISTVAL / KEY-F4 | the items are never entrable |
| CGFK$DEFAULT_WHERE (QBE on PORT_NAME / SHPG_AGNT_NBR2 / ITEM_GDS_DESC) | search text of page 222001 / IG search of the grids |
| `ON-ERROR` of the blocks (TV_SDP_FK, privilege texts) | DML errors – no DML in this form |
| TRNFR_ITEMS.POST-QUERY DUPLICATE_TIMER | NIB timer, no business logic in the XML |
| CGDV$POPULATE_DYNAMIC_LISTS (VSSL_MFST_TYPE, VB_TYPE) | lists of hidden items |

## 4. External calls / grants

No external package (only FORMS_APX and APEX_PAGE). Grants for LIB_APX_USR: SELECT on SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS,
SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, SD_PORTS. The grid queries also read VSSL_MFSTS, SHIPS, SHPG_AGNTS, VSSL_CNTNRS, VSSL_BLS,
BL_OWNERS (parsing schema).

## 5. Checks run

`scripts/gen_apex_spss2220.py` self-check (package spec members / parameters, `parameter_names` unqualified / BOOLEAN in SQL /
unknown exceptions, `forms_apx_helpers` leftovers / unknown calls, identifiers ≤ 30 bytes): `problems: none`.
