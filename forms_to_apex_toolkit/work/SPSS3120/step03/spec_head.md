# SPSS3120 – APEX Page Specification (step 03)

- **Form:** SPSS3120 (إدخال أصناف بوالص الصادر) → application **203530**, pages **3120** (`SPSS3120`), **312001** (`SPSS3120_SEARCH`) and list dialog **9014** (`LOV_BL_ENTRD_ITEMS`), page group `SPSS`
- **Package:** `SPSS3120` 002 (001 in `rollback/SPSS3120/v001/`) · `LOV_APX` 017 (`LOV_MANIFEST_NUMBERS`, `_DATES`, `_BLS`, `_BL_ITEMS`; 016 in `rollback/LOV_APX/v016/`) · **Generator:** `scripts/gen_apex_spss3120.py` · **Export:** `apex/SPSS3120/f345_spss3120.sql`
- **Author / date:** Claude Code, 2026-12-01; 2026-12-02 LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS as Popup LOVs (user request) · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 3120 | SPSS3120 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS3120.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |
| 312001 | SPSS3120_SEARCH / SPSS3120-SEARCH | modal 1800×800 (page 0 SEARCH) | f345 search page: the BL items (D1) |
| 9014 | LOV_BL_ENTRD_ITEMS / LOV-BL-ENTRD-ITEMS | modal 1200×600, read only | LOV form LOV_BL_ENTRD_ITEMS (functions DSP_ITEM_ENTRS / DSP_DT_ENTRS / DSP_BL_ENTRS) |

The module is opened from the menu (no caller passes parameters).

## 2. Page 3120 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`VSSL_BL_ITEMS_HERO`) | Static, Hero | OLB TITLE → `FORMS_APX.HEADER_TITLE` (default «إدخال أصناف بوالص الصادر») |
| 10 | صنف البوليصة (`VSSL_BL_ITEMS`) | native Form region on VSSL_BL_ITEMS, key ROWID = `P0_PAGE_PK`, **not editable** (Update / Delete Allowed = false, POST-RECORD QUERY_STATUS), template Interactive Report | block VSSL_BL_ITEMS |
| 20 | مدخلات صنف البوليصة (`BL_ITEM_ENTRIES`) | editable Interactive Grid on BL_ITEM_ENTRIES of the open item (i:u:d, PL/SQL row save), template Standard, 5 rows; shown while an item is open | block BL_ITEM_ENTRIES (relation CGFK$BIN_VBI_FK) |

## 3. Items

**VSSL_BL_ITEMS** – keys: `PORT_CD` (readonly, = `P_CURR_PORT_CD`) + `L_SDP_PORT_NAME`, `MFST_TYPE` (Select List `LOV_EXPORT_MFST_TYPES` 2 / 6, default 2), `MFST_NBR` (Popup LOV `LOV_MANIFEST_NUMBERS` on the column, R = D = the number, no `_PK` item (user 2026-12-02); the number repeats every year, so no manual entry: typing opens the list searched by the typed text and the user picks the manifest; Additional Outputs MFST_DT → `MFST_DT`, VSSL_ARBC_NAME → `L_SHP_VSSL_ARBC_NAME`; cascading parent `MFST_TYPE`), `MFST_DT` (readonly, Hijri; filled by the output), `L_SHP_VSSL_ARBC_NAME`, `BL_SEQ` (Popup LOV `LOV_MANIFEST_BLS`, typing allowed, cascading parents MFST_TYPE / MFST_NBR / MFST_DT, output BL_NBR → `L_VB_BL_NBR`; DA → EXECUTE_QUERY of the first item), `L_VB_BL_NBR`, declaration `L_DCLTN_DCLTN_NBR` / `_DT` / `_STA_CD` / `L_DCLTN_ST_STA_DESC` (Forms `L_DCLTN_ST_DCLTN_STA_DESC`: the page item name would be 31 bytes), `ITEM_SEQ` (Popup LOV `LOV_MANIFEST_BL_ITEMS`, typing allowed, cascading parent BL_SEQ, outputs description / mark / container seq / container mark; DA → EXECUTE_QUERY); the LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS and the buttons MF_LOV_BUT / BL_LOV_BUT / BLI_LOV_BUT = these Popup LOVs (their columns = the columns of the LOV forms, Items to Submit = the header keys); item data `ITEM_GDS_DESC`, `GDS_TYPE_CD` + `L_SGT_GDS_TYPE_DESC`, `ITEM_MARK`, `CNTNR_SEQ` + `L_VC_CNTNR_MRK`, `L_CNTT_CNTNR_TYPE`, `ACTL_QTY`, `L_PT_PKG_TYPE_DESC`, `ACTL_WGT`; totals `TOT_ENTRD_QTY`, `REST_QTY`, `TOT_ENTRD_WT`, `REST_WT`. Database items not editable = readonly Text Field (CLAUDE.md 4c.3b).

**Open record / no record (`P0_PAGE_PK`)** – the keys `MFST_TYPE`, `MFST_NBR`, `BL_SEQ`, `ITEM_SEQ` are read only while an item is open (`:P0_PAGE_PK IS NOT NULL`; Forms Update Allowed = false): new keys only after page 0 `CLEAR` (clear cache 0 + 3120 = a new empty record, WHEN-CREATE-RECORD sets PORT_CD, MFST_TYPE 2) or the search page. Every way into 3120 clears its cache (menu / Page Functions `0,<page>`, CLEAR, search link 3120); `P0_PAGE_PK CHECK` nulls a key that is not a VSSL_BL_ITEMS ROWID. With no record: grid hidden, functions refused (no record message), the grid save processes do not run (no false 'saved' message); a cascade refresh clears the child and its Additional Outputs (21.2 popupLov setExtraOut).

Hidden: `ROW_ID`, `PKG_TYPE_CD`, `L_VM_SHIP_CD`, `L_VB_BL_STG_CD`, `L_SGT_MARK_REQ`, `L_VC_CNTNR_TYPE_CD`, `L_VB_STATS_DCLTN_ISN`, `L_VB_DCLTN_ISN`, `PRINT_CNT`, `L_DCLTN_EDI_STA_CD`, `BL_EXISTS` / `ITEM_EXISTS` (N), `ENTRIES_LOCKED` (alert text of MAKE_BLOCK_QUERY_ONLY), `ENTRY_LOC_DEFAULT`, `ENTRY_ROW_ID` (selected grid row), `ENTRY_MESSAGE`, `FUNCTION_CODE`, `CONFIRM_TEXT`, `CALL_URL`, `CALL_TARGET`, `FUNCTION_MESSAGE`, `MODULE_ID`, `HERO_TITLE`, `HIJRI_DATE_FORMAT`.

**BL_ITEM_ENTRIES** (grid columns) – `ROW_ID` (hidden key), `ENTRY_DT` (Hijri text, query only – set by the save), `ENTRY_LOC_CD` (Select List `LOV_BL_ITEM_ENTRY_LOC`, required, default `P3120_ENTRY_LOC_DEFAULT`, read only for P_CLASS_CD 19), `ENTRY_TYPE_CD` (Select List `LOV_ENTRY_TYPES`, required, default 2, read only when the item has no container), `ENTRD_QTY` (required, `number_only`), `ENTRD_WT` (required, decimal, default 0), `ENTRY_RMRKS`. Every editable column is read only while `P3120_ENTRIES_LOCKED` is set. Not shown: the master keys (CopyValueFrom VSSL_BL_ITEMS.* – taken from the open item by the save) and ENTRY_SEQ (PRE-INSERT).

Search page 312001: hidden `P312001_P_PORT_CD / _P_MFST_TYPE / _P_MFST_NBR / _P_MFST_DT / _P_BL_SEQ` (process PARAMETERS from the header of 3120), search text `P312001_SEARCH`; grid columns MFST_NBR, MFST_DT, vessel, BL_SEQ, BL number, ITEM_SEQ (link → page 3120, P0_PAGE_PK = URL-safe ROWID, clear cache 3120), item description, mark, container. Every item of the export manifests of the port and type (narrowed by the typed manifest / date / BL) on opening, no sorting.

List dialog 9014: hidden `P9014_P_PORT_CD … _P_BL_SEQ`, `P9014_P_ITEM_SEQ`, `P9014_P_ENTRY_DT` (page_url of `SPSS3120.CALL_FUNCTION`); grid ITEM_SEQ, item description, item quantity / weight, container, ENTRY_DT, entered quantity / weight; button إغلاق.

## 4. Page 0 toolbar

`SAVE` (or `CREATE` while no item is open) saves the grid (insert / update / delete of entries); `DELETE` is refused on the BL item (Delete Allowed = false – an entry is deleted with the grid row action, then SAVE); `SEARCH` → 312001; `CLEAR` = KEY-CLRBLK / KEY-CLRFRM; `FUNCS` → the side-menu functions (§5).

## 5. Functions (f345 drawer, SPSS2400 pattern)

`ADJ_FUNS` is `NULL`: every function is enabled; each needs an open item (CALL_ENTRD_ITEMS_LOV: BL_SEQ not null). Each code has a DA `<code> EXECUTE-FUNCTION` (FOS `CHECK_FUNCTION` → confirm text → `apex.message.confirm`) and the common DA `FUNCTION CONFIRMED` (FOS `CALL_FUNCTION` → dialog 9014 or submit `EXECUTE_FUNCTION`).

| Code | Effect |
|---|---|
| DSP_ITEM_ENTRS | dialog 9014: the entries of the item |
| DSP_DT_ENTRS | dialog 9014: the entries of the item on the date of the selected grid row (no row / unsaved row: every date) |
| DSP_BL_ENTRS | dialog 9014: the entries of every item of the BL |
| ENTR_ALL_BL_ITEMS | confirm 18-209 → process `EXECUTE-FUNCTION` = `EXEC_FUNS`: one entry per item of the BL without an entry (D4, D6) |

## 6. Shared components (new)

LOVs `LOV_EXPORT_MFST_TYPES` (static: 2 مانفيست صادر بضائع, 6 صادر ايداع – the WHEN-NEW-FORM-INSTANCE list), `LOV_ENTRY_TYPES` (`REFERENCE_CODES('ENTRY_TYPES')`), `LOV_BL_ITEM_ENTRY_LOC` (`REFERENCE_CODES('BL_ITEM_ENTRY_LOC')`); Popup LOVs (LOV_APX 017, 021) `LOV_MANIFEST_NUMBERS` (LOV_VSSL_MFSTS: manifests of the port / type, newest first; R = D = MFST_NBR), `LOV_MANIFEST_BLS` (LOV_VSSL_BLS: BLs of the manifest; R = BL_SEQ), `LOV_MANIFEST_BL_ITEMS` (LOV_VSSL_BL_ITEMS: items of the BL; R = ITEM_SEQ). Text Messages `BIN_PK`, `BIN_VBI_FK`. No application item (f345 `P_CURR_PORT_CD`, `P_CLASS_CD`, `SSO_APP_USER`, `P_GLOBAL_V_WS_ID`).

## 7. Validations

| Name | Code | When |
|---|---|---|
| MFST_NBR / BL_SEQ / ITEM_SEQ REQUIRED | `FORMS_APX.REQUIRED_VALIDATION` | EXECUTE_QUERY |
| MFST_NBR VALIDATION | `MFST_NBR_VALIDATION` (18-570) | EXECUTE_QUERY |
| BL_SEQ VALIDATION | `BL_SEQ_VALIDATION` (18-440) | EXECUTE_QUERY |
| ITEM_SEQ VALIDATION | `ITEM_SEQ_VALIDATION` (18-218 / 995 / 996 / 997, 18-440) | EXECUTE_QUERY |
| BL_ITEM_ENTRIES LOCKED | `:P3120_ENTRIES_LOCKED` | grid row C / U / D while locked |
| BL_ITEM_ENTRIES ENTRY_LOC_CD / ENTRY_TYPE_CD / ENTRD_QTY / ENTRD_WT REQUIRED | `FORMS_APX.REQUIRED_VALIDATION` | grid row C / U |
| BL_ITEM_ENTRIES ENTRY_LOC_CD VALIDATION | `ENTRY_LOC_CD_VALIDATION` (class list, D3) | grid row C / U |
| BL_ITEM_ENTRIES ENTRD_QTY / ENTRD_WT VALIDATION | 18-211 / 212, 18-213 / 214 | grid row C / U |
| BL_ITEM_ENTRIES WHEN-VALIDATE-RECORD | `BL_ENTRIES_VALIDATE_RECORD` | grid row C / U |

## 8. Processes (page 3120)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 20 / 40 | P0_PAGE_PK CHECK / PARAMETERS | f345 | – |
| 50 | WHEN-NEW-FORM-INSTANCE | `WHEN_NEW_FORM_INSTANCE` (ENTRY_LOC_CD default) | – |
| 70 / 80 | P0_PAGE_PK / Initialize form VSSL_BL_ITEMS | f345 / NATIVE_FORM_INIT | – |
| 82 / 84 | POST-QUERY / WHEN-NEW-RECORD-INSTANCE | names + declaration / totals + lock text | item open |
| 86 | WHEN-CREATE-RECORD | port + name | no item |
| 100 | HEADER TITLE | hero | – |
| After Submit 4 | EXECUTE-FUNCTION | `EXEC_FUNS` | request EXECUTE_FUNCTION |
| 5 | EXECUTE-QUERY | `:P0_PAGE_PK := PRE_QUERY(...)` | request EXECUTE_QUERY |
| 10 | KEY-DELREC | refused | DELETE |
| 110 | BL_ITEM_ENTRIES - Save Interactive Grid Data | `BL_ITEM_ENTRIES_SAVE_ROW` per row, «تم الحفظ بنجاح» | CREATE / SAVE |
| 120 | BL_ITEM_ENTRIES POST-INSERT | `BL_ITEM_ENTRIES_POST_INSERT` (message `&P3120_ENTRY_MESSAGE.`) | CREATE / SAVE |

Computation: `P3120_HIJRI_DATE_FORMAT := FORMS_APX.HIJRI_DATE_FORMAT`. Page 312001: `CLEAR SEARCH`, `PARAMETERS`.

## 10. Dynamic actions (page 3120)

| Name | Event | Actions |
|---|---|---|
| ENTRIES LOCKED | page load, `P3120_ENTRIES_LOCKED` not empty | alert with the text (STR.DISPARBMSG ERROR) |
| BL_ITEM_ENTRIES ENTRY_TYPE_CD / ENTRD_QTY / ENTRD_WT WHEN-VALIDATE-ITEM | change of the column | native Execute Server-side Code (CLAUDE.md 4c.3f) |
| BL_ITEM_ENTRIES SELECTION CHANGE | IG selection change | Set Value `P3120_ENTRY_ROW_ID` |
| `<code>` EXECUTE-FUNCTION (4) / FUNCTION CONFIRMED | custom events of the drawer | FOS CHECK_FUNCTION / CALL_FUNCTION; confirm / dispatch (one-line JS) |

## 11. Text Messages

`BIN_PK` (يوجد سجل سابق بنفس البيانات الرئيسية – CGTE$CHECK_CONSTRAINT_VIO, ORA-00001), `BIN_VBI_FK` (CIC_AMSG 13 – ORA-02291). No other export uses these names.

## 12. Branch

After processing → page 3120 with `#SUCCESS_MSG#` (P0_PAGE_PK kept).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | no search form: the toolbar search is the query mode of VSSL_BL_ITEMS; the three LOV forms (now Popup LOVs) fill the keys | page 0 SEARCH = f345 search page 312001: the BL items of the export manifests of the port and type, narrowed by the typed manifest / BL; picking an item opens it |
| D2 | LOV_BL_ENTRD_ITEMS OK → :GLOBAL.ENTRY_SEQ + re-query of BL_ITEM_ENTRIES | dialog 9014 is display only (the grid already shows every entry of the item) |
| D3 | WHEN-NEW-FORM-INSTANCE shows only location 1 (class 19) or 2 / 3 (class 22) in the ENTRY_LOC_CD list | the list shows every location; the row validation refuses another one (read only for class 19) |
| D4 | ENTR_ALL_BL_ITEMS commits the pending changes first (DO_KEY COMMIT_FORM) | the function does not save pending grid edits: save first (the page warns about unsaved changes) |
| D5 | SADR_INI fails (NO_DATA_FOUND) for a BL with only a statistical declaration; FORMS_DDL('COMMIT') | skipped without a declaration; no COMMIT (APEX commits with the save) |
| D6 | ENTR_ALL_BL_ITEMS logs every automatic entry with the key of the current item / current entry | the key of each inserted entry |
| D7 | the lock checks differ per trigger (ITEM_SEQ / master WHEN-NEW-RECORD-INSTANCE: 218 / 995 / 996 / 997; detail: 24HOURSEXP, 218 / 995 / 996 incl. status 17 + EDI 2) | a typed item is refused by the master checks; an open item (also from the search page) locks the grid by the union of both trigger checks |

JavaScript (CLAUDE.md 4c.2): one-line actions only – 4 confirm actions, the dispatch and the selection Set Value (SPSS2400 / SPSS2220 patterns).

## 14. Traceability (Forms object → APEX)

