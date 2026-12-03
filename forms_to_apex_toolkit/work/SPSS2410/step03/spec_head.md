# SPSS2410 – APEX Page Specification (step 03)

- **Form:** SPSS2410 (الزيادة والنقص في أصناف البوالص الواردة) → application **203530**, pages **2410** (`SPSS2410`) and **241001** (`SPSS2410_SEARCH`), page group `SPSS`
- **Package:** `SPSS2410` 001 · `LOV_APX` 012 (unchanged) · **Generator:** `scripts/gen_apex_spss2410.py` · **Export:** `apex/SPSS2410/f345_spss2410.sql`
- **Author / date:** Claude Code, 2026-12-01 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2410 | SPSS2410 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS2410.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |
| 241001 | SPSS2410_SEARCH / SPSS2410-SEARCH | modal 1800×800 (page 0 SEARCH) | LOV form LOV_VSSL_BL_ITEMS (ITEM_SEQ.KEY-LISTVAL) |

Caller: SPSS2400 function `OPEN_ITEMS_FRM` (`SPSS2400.CALL_FUNCTION` → `page_url` of the page named SPSS2410: `P2410_MODULE_ID`, `P2410_P_MFST_PORT_CD`, `P2410_P_MFST_TYPE`, `P2410_P_MFST_NBR`, `P2410_P_MFST_DT` (Hijri text), `P2410_P_BL_SEQ`) – no change needed in SPSS2400.

## 2. Page 2410 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`VSSL_BL_ITEMS_HERO`) | Static, Hero | OLB TITLE → `FORMS_APX.HEADER_TITLE` (default «الزيادة والنقص في أصناف البوالص الواردة») |
| 10 | أصناف البوليصة (`VSSL_BL_ITEMS`) | native Form region on VSSL_BL_ITEMS, key ROWID, **not editable** (fetch only; the save is `SAVE_ROW` of the three variance columns), template Interactive Report | block VSSL_BL_ITEMS |

## 3. Items

BL (display, the caller BL): `PORT_CD`, `L_SDP_PORT_NAME`, `MFST_TYPE` (display LOV `LOV_MFST_TYPES`), `MFST_NBR`, `MFST_DT` (Hijri), `L_SHP_VSSL_ARBC_NAME`, `BL_SEQ`, `L_VB_BL_NBR`.
Item: `ITEM_SEQ` (Popup LOV `SPSS2410_MANIFEST_BL_ITEMS` = LOV form LOV_VSSL_BL_ITEMS, manual entry, entrable while no item is open → DA → EXECUTE_QUERY; the LOV form returns only :GLOBAL.ITEM_SEQ, so no Additional Output; its button replaces `BLI_LOV_BUT`), `ITEM_GDS_DESC`, `GDS_TYPE_CD` + `L_SGT_GDS_TYPE_DESC`, `ITEM_MARK`, `CNTNR_SEQ` + `L_VC_CNTNR_MRK`, `L_CNTT_CNTNR_TYPE`, `ACTL_QTY`, `L_PT_PKG_TYPE_DESC`, `ACTL_WGT`.
Variance (entrable once an item is open): `VARIANCE_STA_CD` (Select List `LOV_BL_ITEM_VARIANCE_STATUS`), `VARIANCE_QTY`, `VARIANCE_WT` (decimal Number Fields; locked for types 1 / 3).

Database items not editable = readonly Text Field (CLAUDE.md 4c.3b). Hidden: `ROW_ID`, `PKG_TYPE_CD`, `BL_PNLTY_STA`, `L_VM_SHIP_CD`, `L_VB_BL_STG_CD`, `L_SGT_MARK_REQ`, `L_VC_CNTNR_TYPE_CD`, `ITEM_EXISTS` (N), `MODULE_ID`, `HERO_TITLE`, `HIJRI_DATE_FORMAT`, caller parameters `P_MFST_PORT_CD`, `P_MFST_TYPE`, `P_MFST_NBR`, `P_MFST_DT`, `P_BL_SEQ`.

Search page 241001: hidden `P241001_P_PORT_CD / _P_MFST_TYPE / _P_MFST_NBR / _P_MFST_DT / _P_BL_SEQ` (process PARAMETERS: the BL of page 2410), search text `P241001_SEARCH`; grid columns ITEM_SEQ (link → page 2410, P0_PAGE_PK = URL-safe ROWID, clear cache 2410), ITEM_GDS_DESC, ITEM_MARK, BL_SEQ, L_VB_BL_NBR, CNTNR_SEQ, L_VC_CNTNR_MRK (the LOV form columns). Every item of the BL on opening, no sorting (CLAUDE.md 4c.3b / 3c).

## 4. Page 0 toolbar

`CREATE` refused (D1); `SAVE` updates VARIANCE_STA_CD / QTY / WT of the open item; `DELETE` = delete check + clear the variance (D2); `SEARCH` → 241001; `CLEAR` = KEY-CLRBLK (clears the page cache, D4); `FUNCS` → the f345 drawer (no function of its own: EXEC_FUNS / ADJ_FUNS are NULL).

## 5. Functions

None (PU `EXEC_FUNS` / `ADJ_FUNS` are `NULL`). The drawer shows what SC_SYSTEM_OBJECTS lists for `P2410_MODULE_ID`.

## 6. Shared components (new)

LOVs `LOV_BL_ITEM_VARIANCE_STATUS` (`LOV_APX.REFERENCE_CODES(P_DOMAIN => 'BL_ITEM_VARIANCE_STATUS')`), `SPSS2410_MANIFEST_BL_ITEMS` (2026-12-02, Popup LOV of ITEM_SEQ: `LOV_APX.LOV_MANIFEST_BL_ITEMS` of SPSS3120 on the page-2410 items with `P_STORED_ONLY => 'N'` (LOV_APX 019): every item of the BL, as the re-query WHERE of the LOV form and page 241001). Reused: `LOV_MFST_TYPES` (SPSS2110), page group SPSS. No application item, no Text Message.

## 7. Validations

| Name | Code | When |
|---|---|---|
| ITEM_SEQ VALIDATION | `ITEM_SEQ_VALIDATION` (18-219, D3) | EXECUTE_QUERY |
| VARIANCE_STA_CD VALIDATION | `VARIANCE_STA_CD_VALIDATION` (18-221) | SAVE |
| WHEN-VALIDATE-RECORD | `WHEN_VALIDATE_RECORD` (18-222 / 223 / 224 / 226) | SAVE |

## 8. Processes (page 2410)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 20 / 40 / 70 | P0_PAGE_PK CHECK / PARAMETERS / P0_PAGE_PK | f345 (key = ROWID of VSSL_BL_ITEMS) | – |
| 80 | Initialize form VSSL_BL_ITEMS | NATIVE_FORM_INIT | – |
| 82 | POST-QUERY | `POST_QUERY` (names) | item open |
| 84 | CALLER PARAMETERS | `:P2410_PORT_CD := :P2410_P_MFST_PORT_CD` … (5 assignments) | no item open |
| 86 | WHEN-NEW-RECORD-INSTANCE | `WHEN_NEW_RECORD_INSTANCE` (port / vessel / BL number, penalty status) | no item open |
| 100 | HEADER TITLE | hero | – |
| After Submit 5 | EXECUTE-QUERY | `:P0_PAGE_PK := PRE_QUERY(...)` | request EXECUTE_QUERY |
| 10 | PRE-INSERT | `PRE_INSERT` (refused) | CREATE |
| 20 | VSSL_BL_ITEMS UPDATE | `SAVE_ROW`, «تم الحفظ بنجاح» | SAVE |
| 30 / 40 | KEY-DELREC / ON-DELETE | `KEY_DELREC` / `ON_DELETE`, «تم الحفظ بنجاح» | DELETE |

Computation: `P2410_HIJRI_DATE_FORMAT := FORMS_APX.HIJRI_DATE_FORMAT`. Page 241001: `CLEAR SEARCH` (10), `PARAMETERS` (20).

## 10. Dynamic actions (page 2410)

| Name | Event | Actions |
|---|---|---|
| ITEM_SEQ WHEN-VALIDATE-ITEM | change (not null) | FOS → ITEM_EXISTS; Submit EXECUTE_QUERY when Y |
| VARIANCE_STA_CD WHEN-VALIDATE-ITEM | change (not null) | FOS → VARIANCE_QTY, VARIANCE_WT (18-221; copy for 1 / 3) |
| VARIANCE_STA_CD LOCK | change + page load | lock QTY / WT for 1 / 3, unlock otherwise (one-line JS of `lock_items.py`, JavaScript client conditions) |
| VARIANCE_QTY / VARIANCE_WT WHEN-VALIDATE-ITEM | change (not null) | FOS `FORMS_APX.CHECK_ERROR(...)` |

## 11. Text Messages

None. VSSL_BL_ITEMS.ON-ERROR maps FK violations (VBI_VC_FK, VBI_VB_FK, VBI_SGT_FK, VBI_PT_FK) of columns this page never writes and delete violations of a delete it never issues.

## 12. Branch

After processing → page 2410 with `#SUCCESS_MSG#` (P0_PAGE_PK kept).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | the block allows an insert; a new record carries only the query keys (every other column is display only) | CREATE refused («لا يمكن إضافة صنف جديد للبوليصة من هذه الشاشة») |
| D2 | ON-DELETE sets VARIANCE_STA_CD / QTY / WT to NULL instead of the DELETE – Forms posts nothing, the database is unchanged | DELETE (after the CGRI$ check) clears the three variance columns; the BL item stays |
| D3 | ITEM_SEQ check `COUNT(*) < 0` never fails; an unknown item gives FRM-40301 | 18-219 when the item is not in the BL |
| D4 | KEY-CLRBLK / KEY-CLRFRM keep the module parameters (a new record shows the caller BL again) | page 0 CLEAR clears the page cache with the caller parameters: the page shows no BL (reopen from SPSS2400); the search dialog and a saved / queried item keep the BL |
| D5 | after a variance-type change Forms locks QTY / WT only for that record visit; a queried type 1 / 3 record leaves them entrable (WHEN-VALIDATE-RECORD refuses another value) | locked on page load too for types 1 / 3 |

JavaScript (CLAUDE.md 4c.2): one-line actions only – search dialog and lock / unlock.

## 14. Traceability (Forms object → APEX)

Generated by `work/SPSS2410/step03/build_trace.py` (also writes `registry/SPSS2410_registry.sql`).

