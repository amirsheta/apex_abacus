# SPSS3120 – Logic Extraction (step 02)

- **Form:** SPSS3120 (إدخال أصناف بوالص الصادر) → package **`LIB_APX_USR.SPSS3120` 001** (`plsql/SPSS3120/spss3120_spec.sql`, `spss3120_body.sql`) – NOT COMPILED
- **Inputs:** `analysis/SPSS3120/SPSS3120_inventory.md`, `forms/SPSS/SPSS3120_fmb.xml`, LOV forms `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS`, `LOV_VSSL_BL_ITEMS`, `LOV_BL_ENTRD_ITEMS` (`forms/COMMON/lov_forms/`); patterns of SPSS2410 (VSSL_BL_ITEMS look-ups, typed key → EXECUTE_QUERY), SPSS2400 (manifest / BL keys, functions CHECK_FUNCTION → CALL_FUNCTION → EXEC_FUNS, `page_url`, `add_activity`), SPSS2140 (editable grid with PL/SQL row save), SPSS2110 (locked grid = row validation)
- **Shared package change:** none (`LOV_APX` 012 unchanged: the new LOVs use `REFERENCE_CODES`, the export manifest types are a static LOV)
- **Author / date:** Claude Code, 2026-12-01

## 1. Business rules found

| # | Rule | Forms source | Member |
|---|---|---|---|
| R1 | The port is the user's port (`P_CURR_PORT_CD`), not entrable; the manifest type is 2 (صادر بضائع) or 6 (صادر ايداع) | WHEN-NEW-FORM-INSTANCE, VSSL_BL_ITEMS.WHEN-CREATE-RECORD | `WHEN_CREATE_RECORD`, LOV `LOV_EXPORT_MFST_TYPES` |
| R2 | Manifest number: none of the port / type → 18-570; one → its date and vessel; several (no date) → the manifest LOV form | MFST_NBR.WHEN-VALIDATE-ITEM / KEY-LISTVAL, CALL_MFSTS_LOV | `MFST_NBR_VALIDATION`, `MFST_NBR_WHEN_VALIDATE_ITEM` (M → search page, D1) |
| R3 | BL sequence: the BL and its first item (no BL / no item → 18-440) | BL_SEQ.WHEN-VALIDATE-ITEM, DISP_BL_DATA, CALL_MFST_BLS_LOV | `BL_SEQ_VALIDATION`, `BL_SEQ_WHEN_VALIDATE_ITEM` |
| R4 | An item can be worked only when the BL is in review (stage ≥ 4, 18-218), attached to a declaration (18-995) in an allowed state (declaration 2 / 6, statistical 2 / 3 / 4, not for deposit manifests type 6; 18-996) and printed (18-997); else the entries are query only | ITEM_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE | `ITEM_SEQ_VALIDATION` (typed item refused), `WHEN_NEW_RECORD_INSTANCE` → `P3120_ENTRIES_LOCKED` |
| R5 | Entries also locked when the customs setting 24HOURSEXP = 1 and the declaration is not received ('يجب إنهاء استقبال البيان'), or when the declaration is in status 17 with EDI status 2 (18-996) | BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE | `WHEN_NEW_RECORD_INSTANCE` (private `lock_message`) |
| R6 | Totals: entered quantity / weight of the item and the remaining REST = ACTL − entered | DSP_QTYS, DISP_ITEM_DATA | `WHEN_NEW_RECORD_INSTANCE` |
| R7 | Entered quantity ≤ remaining + the stored quantity of the row (18-211), > 0 (18-212); weight ≤ remaining + stored (18-213), > 0 except for customs security P_CLASS_CD 19 (18-214) | ENTRD_QTY / ENTRD_WT.WHEN-VALIDATE-ITEM / WHEN-NEW-ITEM-INSTANCE | `ENTRD_QTY_VALIDATION`, `ENTRD_WT_VALIDATION` |
| R8 | Quantity = remaining → weight = remaining weight; weight = remaining → quantity = remaining; quantity < the item quantity → entry type 2 (طرود); type 1 (full container) → quantity / weight = remaining | ENTRD_QTY / ENTRD_WT / ENTRY_TYPE_CD.WHEN-VALIDATE-ITEM | `ENTRD_QTY_WHEN_VALIDATE_ITEM`, `ENTRD_WT_WHEN_VALIDATE_ITEM`, `ENTRY_TYPE_CD_VALIDATE_ITEM` |
| R9 | The whole remaining weight with another quantity (or the reverse) is refused | BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD | `BL_ENTRIES_VALIDATE_RECORD` |
| R10 | Entry location by user class: 19 → 1 only (not entrable), 22 → 2 / 3 (default 3); otherwise every location, default 1. Without a container on the item the entry type is 2 and not entrable | WHEN-NEW-FORM-INSTANCE, BL_ITEM_ENTRIES.WHEN-CREATE-RECORD | `WHEN_NEW_FORM_INSTANCE` (default), `ENTRY_LOC_CD_VALIDATION` (D3), column Read Only conditions |
| R11 | New entry: ENTRY_DT = today (Hijri), ENTRY_SEQ = MAX + 1 of the item and the day; every insert / update / delete logs ACTIVITY 18-24-1 / 2 / 3 with the key PORT!TYPE!NBR!DT!BL!ITEM!ENTRY_DT!ENTRY_SEQ | PRE-INSERT, PRE-UPDATE, PRE-DELETE | `BL_ITEM_ENTRIES_SAVE_ROW` |
| R12 | After an insert: Tabadul DECINI of a received declaration not yet sent for the BL's port contractor (LINK_PC_IMPORT, BL parts applied) + activity 21-1-166; notice when the item's container must go to the X-ray (inspection action 5, result 9) | POST-INSERT, SADR_INI | `BL_ITEM_ENTRIES_POST_INSERT` (private `sadr_ini`, D5) |
| R13 | ENTR_ALL_BL_ITEMS: after confirm 18-209, one entry (ENTRY_SEQ 1, type 2, location 3, quantity / weight = the item's, remark 'ادخال آلى لجميع طرود البوليصة') for every item of the BL without an entry | PU ENTR_ALL_BL_ITEMS | `EXEC_FUNS` (D4, D6) |
| R14 | DSP_ITEM_ENTRS / DSP_DT_ENTRS / DSP_BL_ENTRS: the entries of the item / of the item on the date of the current entry / of the BL | PU EXEC_FUNS → CALL_ENTRD_ITEMS_LOV | `CALL_FUNCTION` → list dialog 9014 |
| R15 | The BL item itself is never created, changed or deleted here | block properties (Update / Delete Allowed = false, POST-RECORD QUERY_STATUS) | `KEY_DELREC` (refused) |

## 2. Members (spec order)

| Member | Kind | Forms source | APEX caller |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | f345 | Process P0_PAGE_PK CHECK |
| `WHEN_NEW_FORM_INSTANCE` | procedure | FORM.WHEN-NEW-FORM-INSTANCE (ENTRY_LOC_CD list / default) | Process WHEN-NEW-FORM-INSTANCE |
| `PRE_QUERY` | function (ROWID) | EXECUTE_QUERY of the typed keys | Process EXECUTE-QUERY |
| `POST_QUERY` | procedure | VSSL_BL_ITEMS.POST-QUERY (declaration + CGFK$QRY_* ×4) | Process POST-QUERY |
| `WHEN_CREATE_RECORD` | procedure | VSSL_BL_ITEMS.WHEN-CREATE-RECORD | Process WHEN-CREATE-RECORD |
| `WHEN_NEW_RECORD_INSTANCE` | procedure | VSSL_BL_ITEMS + BL_ITEM_ENTRIES WHEN-NEW-RECORD-INSTANCE, DSP_QTYS | Process WHEN-NEW-RECORD-INSTANCE |
| `MFST_NBR_VALIDATION` / `MFST_NBR_WHEN_VALIDATE_ITEM` | function / procedure | MFST_NBR.WHEN-VALIDATE-ITEM | Validation / DA |
| `BL_SEQ_VALIDATION` / `BL_SEQ_WHEN_VALIDATE_ITEM` | function / procedure | BL_SEQ.WHEN-VALIDATE-ITEM, DISP_BL_DATA | Validation / DA |
| `ITEM_SEQ_VALIDATION` / `ITEM_SEQ_WHEN_VALIDATE_ITEM` | function / procedure | ITEM_SEQ.WHEN-VALIDATE-ITEM, DISP_ITEM_DATA | Validation / DA |
| `KEY_DELREC` | procedure | KEY-DELREC on the master (refused) | Process KEY-DELREC |
| `ENTRY_LOC_CD_VALIDATION` | function | WHEN-NEW-FORM-INSTANCE ENTRY_LOC_CD list (D3) | grid validation |
| `ENTRY_TYPE_CD_VALIDATE_ITEM` | procedure | ENTRY_TYPE_CD.WHEN-VALIDATE-ITEM (`_WHEN_VALIDATE_ITEM` > 30 bytes: `WHEN_` dropped) | column DA (native) |
| `ENTRD_QTY_VALIDATION` / `ENTRD_QTY_WHEN_VALIDATE_ITEM` | function / procedure | ENTRD_QTY.WHEN-VALIDATE-ITEM / WHEN-NEW-ITEM-INSTANCE | grid validation / column DA |
| `ENTRD_WT_VALIDATION` / `ENTRD_WT_WHEN_VALIDATE_ITEM` | function / procedure | ENTRD_WT.WHEN-VALIDATE-ITEM / WHEN-NEW-ITEM-INSTANCE | grid validation / column DA |
| `BL_ENTRIES_VALIDATE_RECORD` | function | BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD (36 bytes: `WHEN_` dropped, block part shortened) | grid validation |
| `BL_ITEM_ENTRIES_SAVE_ROW` | procedure | block DML + PRE-INSERT / PRE-UPDATE / PRE-DELETE | IG DML (PL/SQL code) |
| `BL_ITEM_ENTRIES_POST_INSERT` | procedure | POST-INSERT, SADR_INI | Process BL_ITEM_ENTRIES POST-INSERT |
| `CHECK_FUNCTION`, `CALL_FUNCTION`, `EXEC_FUNS` | procedures | TMPLT EXECUTE_FUNCTION, PU EXEC_FUNS, ENTR_ALL_BL_ITEMS, CALL_ENTRD_ITEMS_LOV | DAs `<code> EXECUTE-FUNCTION` / `FUNCTION CONFIRMED`, Process EXECUTE-FUNCTION |

Private helpers: `add_activity` (ACTIVITY_DB with the f345 items, as SPSS2400), `item_row` / `open_item` (open record by ROWID), `entry_key` (activity PKEY, dates in the PRE-FORM session format), `bl_state` (BL + declaration / statistical declaration), `lock_message` (R4 / R5), `entered_totals` (DSP_QTYS), `stored_entry` (`:GLOBAL.LAST_QTY / LAST_WT`), `balance`, `page_url` (as SPSS2400), `sadr_ini`. Package state: `g_inserted_page_pk` (an insert of this request → POST_INSERT).

## 3. Not converted / dropped

- OLB frame (TITLE, TOOLBAR, LSIDE, EDI_MSG, NIB library triggers, timers, versioning), KEY-LISTVAL guards, KEY-HELP, Designer block synchronisation (CGBS$*, ON-CLEAR-DETAILS / ON-POPULATE-DETAILS, KEY-MENU / KEY-NXTKEY / KEY-CQUERY / KEY-CLRREC): the grid is refreshed with the page.
- PRE-QUERY QBE sub-queries on CNTNR_MRK / BL_NBR / GDS_TYPE_DESC / PKG_TYPE_DESC and `CG$SPSS3120_GLOBALS` (no Enter-Query mode: the record is found by its key).
- `CGFK$CHK_*`, `CGUV$CHK_BIN_PK`, `CGFK$CHK_BL_ITEM_ENTRIES_BIN_V` (Designer checks of entered FK values / of the key; the key comes from the open item and the sequence from PRE-INSERT; the database constraints `BIN_PK`, `BIN_VBI_FK` stay – Text Messages).
- `CHK_DCLTN_ATTCH` (only called from commented code), `ADJ_FUNS` (`NULL`), `PRINT_REPORT`, `TERMINATE_FUN` (NIB; the lock replaces it).
- `MAKE_FIELD_ENTRABLE` of ENTRD_QTY / ENTRD_WT in a grid row (the values are checked by the row validations).
- MFST_DT / ENTRY_DT / L_DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM (Hijri check of items that are not typed in APEX).

## 4. Assumptions / TODO

- CIC_AMSG texts 18-209, 211 – 214, 218, 440, 570, 995 – 997 come from the message table at run time (`FORMS_APX.ARABIC_MESSAGE`).
- `GNRL.GET_CUSTOMS_SETTING`, `EDI_TRG.DATABASE_XML_CREATE`, `LIB_USR.PRTL_NEBRAS_SERVICES.BL_PARTS_APPLIED`, `ACTIVITY_DB.ADD_ACTIVITY` are called with the Forms arguments (DB members not in the repository: grants to LIB_APX_USR).
- ENTRD_WT may carry decimals (weight): grid column without the `number_only` class; ENTRD_QTY is a whole number of packages (class `number_only`).
- Deviations D1–D7: page spec §13.
