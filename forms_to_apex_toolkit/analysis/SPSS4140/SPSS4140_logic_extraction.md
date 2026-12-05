# SPSS4140 – Logic Extraction (step 02)

- **Form:** SPSS4140 (أصناف وحاويات طلب التخزين الواردة من الساحة الجمركية) → package **`LIB_APX_USR.SPSS4140` 001** (`plsql/SPSS4140/spss4140_spec.sql`, `spss4140_body.sql`) – NOT COMPILED
- **Inputs:** `analysis/SPSS4140/SPSS4140_inventory.md`, `forms/SPSS/SPSS4140_fmb.xml`; caller `SPSS4120.CALL_FUNCTION` (`OPEN_OUT_ITEMS`); patterns of SPSS4130 (header by caller parameters, tabs, row saves) and SPSS4120 (side-menu functions)
- **Shared package change:** `LOV_APX` **024** – new `LOV_STORAGE_REQUEST_BLS`, `LOV_BA_ALTERNATE_CNTNRS` (previous version `rollback/LOV_APX/v023/`); `FORMS_APX` unchanged
- **Author / date:** Claude Code, 2026-12-05

## 1. Business rules found

| # | Rule | Forms source | Member |
|---|---|---|---|
| R1 | The form shows the caller's request (`P_PORT_CD` / `P_REQ_NBR` / `P_REQ_DT`) | WHEN-NEW-FORM-INSTANCE, BA_STRG_REQS.PRE-QUERY | `PARAMETERS_ENTRY` |
| R2 | The header is query only and shows the port name | block / item properties, POST-QUERY | `POST_QUERY`, `PRE_INSERT`, `PRE_DELETE` |
| R3 | Request status 4 / 6 makes both detail blocks query only; containers of status <> 3 are read only; BL_ITEM_SEQ entrable only for origin 2 | WHEN-NEW-RECORD-INSTANCE of both blocks | `BA_STRG_REQ_ITEMS_IS_READ_ONLY`, `BL_ITEM_SEQ_IS_READ_ONLY`, `BA_STRG_CNTNRS_IS_READ_ONLY`, private `refuse_when_closed` |
| R4 | Manifest type: origin 2 → 6 only, otherwise 1 / 4 (default 1, origin 2 → 6) | MFST_TYPE.WHEN-VALIDATE-ITEM, WHEN-NEW-RECORD-INSTANCE | `MFST_TYPE_VALIDATION`, computation `P4140_DEFAULT_MFST_TYPE` |
| R5 | Manifest exists (18-570); origin 2: its BLs belong to the request declaration; one manifest of a type per request (18-260) | MFST_NBR2.WHEN-VALIDATE-ITEM, PU REQ_MFST_NUM | `MFST_NBR2_VALIDATION` |
| R6 | The BL is valid for the bonded area: not already stored (18-245), exists (18-255), same owner (18-520), not short-landed / wrong status / not approved / waiting (18-67 / 68 / 69 / 412), storable items, purpose 4 for transhipment BLs, storage location (18-250) | PU IS_BL_VALID | `BL_SEQ2_VALIDATION` (private `bl_error`) |
| R7 | BL choice shows the BL data and its first item (18-240 when missing) | PU DISP_BL_DATA | `BL_SEQ2_WHEN_VALIDATE_ITEM`, private `vbi_values` |
| R8 | Origin 2: the item is not yet stored, is storable (STRG_LOC_CD 1 / 3); every origin: X-ray inspection result or gate entry of its container | BL_ITEM_SEQ.WHEN-VALIDATE-ITEM | `BL_ITEM_SEQ_VALIDATION`, `BL_ITEM_SEQ_VALIDATE_ITEM`, private `bl_item_error` |
| R9 | Insert = attach: every storable item of the BL (origin 2: the item) becomes a request item, its vessel container a request container; BL status 7 / 1, item status 4, balances 0; activity 18-4-11 | ON-INSERT, PU ATTCH_BL_ITEMS, UPDT_BL_STATUS | `BA_STRG_REQ_ITEMS_SAVE_ROW` (private `attach_bl_items`, `updt_bl_status`) |
| R10 | Delete = detach of the whole BL (refused when partly taken out, 18-317 for BL status 33); containers left without items are deleted; activity 18-4-12 | ON-DELETE, PRE-DELETE, PU DETACH_BL_ITEMS | `BA_STRG_REQ_ITEMS_SAVE_ROW` (private `detach_bl_items`) |
| R11 | Container mark format; type exists and is active (18-64) and sets the tare; tare ≥ type minimum (18-66); goods weight ≥ items moved into it (18-198) | container item triggers | `STRD_CNTNR_*_VALIDATION`, `CNTNR_TYPE_CD_VALIDATE_ITEM` |
| R12 | A container is added only through ADD_NEW_CNTNR (items without container or unpacked), with status 3 and the next sequence; only status 3 rows are updated / deleted | ON-INSERT, PRE-INSERT, ADJ_FUNS | `BA_STRG_CNTNRS_SAVE_ROW`, private `new_cntnr_allowed` |
| R13 | CNTNR_UNPACK (container status 1, no item partly taken out – 18-73 / 18-197, confirm 18-72): items and container unpacked, the empty container becomes an item (goods type 11), message 18-71 | PU EXEC_FUNS, CNTNR_UNPACK | `CHECK_FUNCTION`, `EXEC_FUNS` |
| R14 | MV_ALL_ITEMS_TO_NEW_CNTNR (container unpacked, items not moved): items moved to the alternate container when its goods weight allows (18-77 / 18-78) | PU MOVE_ALL_CNTNR_ITEMS | `CHECK_FUNCTION`, `EXEC_FUNS` |
| R15 | MV_ITEM_TO_NEW_CNTNR (item without container or unpacked, not taken out – 18-76, confirm 18-74): item moved when the weight allows (18-198) | PU EXEC_FUNS, NEW_STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM | `CHECK_FUNCTION`, `EXEC_FUNS` |
| R16 | Constraint errors show the Designer texts (FK / PK) | ON-ERROR of both blocks, CGTE$CHECK_CONSTRAINT_VIO | Text Messages (page spec §11) |

## 2. Members (spec order)

| Member | Kind | Forms source | APEX caller |
|---|---|---|---|
| `PARAMETERS_ENTRY` | function → ROWID | WHEN-NEW-FORM-INSTANCE + PRE-QUERY | Process PARAMETERS ENTRY |
| `POST_QUERY`, `PRE_INSERT`, `PRE_DELETE` | procedures | BA_STRG_REQS | Processes |
| `BA_STRG_REQ_ITEMS_IS_READ_ONLY`, `BL_ITEM_SEQ_IS_READ_ONLY`, `BA_STRG_CNTNRS_IS_READ_ONLY` | BOOLEAN | WHEN-NEW-RECORD-INSTANCE | grid column read-only conditions |
| `MFST_TYPE_VALIDATION`, `MFST_NBR2_VALIDATION`, `BL_SEQ2_VALIDATION`, `BL_ITEM_SEQ_VALIDATION` | functions → error text | item triggers | grid row validations |
| `BL_SEQ2_WHEN_VALIDATE_ITEM`, `BL_ITEM_SEQ_VALIDATE_ITEM` (full name `BL_ITEM_SEQ_WHEN_VALIDATE_ITEM`) | procedures | item side effects | column DAs (native server code) |
| `BA_STRG_REQ_ITEMS_SAVE_ROW` | procedure | ON-INSERT / ON-DELETE | NATIVE_IG_DML PL/SQL Code |
| `STRD_CNTNR_MRK_VALIDATION`, `STRD_CNTNR_TYPE_CD_VALIDATION`, `STRD_CNTNR_TARE_WGT_VALIDATION`, `STRD_CNTNR_GDS_WGT_VALIDATION` | functions → error text | container item triggers | grid row validations |
| `CNTNR_TYPE_CD_VALIDATE_ITEM` | procedure | STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM | column DA |
| `BA_STRG_CNTNRS_SAVE_ROW` | procedure | ON-INSERT / PRE-INSERT / KEY-DELREC | NATIVE_IG_DML PL/SQL Code |
| `CHECK_FUNCTION` | procedure (confirm text) | ADJ_FUNS + EXEC_FUNS checks | FOS of the function DAs |
| `EXEC_FUNS` | procedure (message) | PU EXEC_FUNS, CNTNR_UNPACK, MOVE_ALL_CNTNR_ITEMS | process EXECUTE-FUNCTION |

Private helpers: `request_row`, `request_is_closed`, `refuse_when_closed`, `hijri_date`, `bl_keys`, `add_activity`, `next_item_seq`, `next_cntnr_seq`, `cntnr_row`, `item_row`, `vbi_values`, `bl_error`, `bl_item_error`, `updt_bl_status`, `detach_bl_items`, `attach_bl_items`, `new_cntnr_allowed`, `function_confirm`.

## 3. Not converted / dropped

- OLB frame (TITLE, TOOLBAR, LSIDE, EDI_MSG, NIB triggers, timers), KEY-LISTVAL guards, KEY-HELP, `CG$CTRL`, Designer canvas / block-synchronisation units.
- Request re-query (`STRG_REQ_NBR` KEY-NEXT-ITEM / KEY-LISTVAL, `REQ_NBR_LOV_BUT`, `ENABLE_REQ_NBR`, `INIT_REQ_REC`) – D2; `GOODS_ORIGIN_CD.WHEN-VALIDATE-ITEM` – D3; re-query of one item / container – D4.
- `POST-UPDATE` of items (no update, D5); `WHEN-NEW-BLOCK-INSTANCE` re-query / ADJ_FUNS refresh (page reload, D8).
- Transhipment confirm of IS_BL_VALID (the BL LOV is filtered by purpose) – D6.

## 4. Assumptions / TODO

- The caller passes `P_REQ_DT` as `FORMS_APX.HIJRI_TEXT` (SPSS4120 001).
- Activity key `PORT!MFST_TYPE!MFST_NBR!MFST_DT!BL_SEQ` with the Forms date text `YYYY/MM/DD HH24:MI:SS`.
- Grants for `LIB_APX_USR`: SELECT on BA_STRG_REQS, SD_PORTS, VSSL_MFSTS, BL_OWNERS, CNTNR_TYPES, SEA_GOODS_TYPES, PKG_TYPES, VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, BL_ITEM_ENTRIES; SELECT / UPDATE on VSSL_BLS, VSSL_BL_ITEMS; SELECT / INSERT / UPDATE / DELETE on BA_STRG_REQ_ITEMS, BA_STRG_CNTNRS; EXECUTE on ACTIVITY_DB.
- Deviations D1–D10: page spec §13.
