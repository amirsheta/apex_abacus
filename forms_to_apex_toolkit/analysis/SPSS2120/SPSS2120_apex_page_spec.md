# SPSS2120 – APEX 21.2 Page Specification (step 03, phases 1 and 2)

- **Form:** SPSS2120 (Designer module) – تفاصيل المانفيست: manifest header `VSSL_MFSTS` (query only), details `VSSL_BLS`
  (البوالص), `VSSL_CNTNRS` (الحاويات), `VSSL_BL_ITEMS` (الأصناف), `BL_OWNER` (المالك, table BL_OWNERS)
- **Application:** **203530** (SPSS, built from f345); page group `SPSS` (SPSS1100 export); reuses `LOV_SD_PORTS`, `LOV_COUNTRIES`, `LOV_IMPR`, `LOV_PORT_CONTRACTORS`, `LOV_MFST_TYPES`, `LOV_MFST_STATUS`, `LOV_EDI_STAUS_CODES`; creates 27 LOVs,
  21 Text Messages and 5 application items (§6, §11, §13)
- **Package:** `SPSS2120` **002** (`plsql/SPSS2120/`; 001 = phase 1 in `rollback/SPSS2120/v001/`), logic report
  `analysis/SPSS2120/SPSS2120_logic_extraction.md`; `LOV_APX` **010** (009: 7 new functions, `LOV_SEA_FRGN_PORTS` renamed
  `SEA_FOREIGN_PORTS`; 010: `LOV_OPEN_MANIFESTS`, `LOV_MULTI_CNTNRS`, `LOV_MULTI_BL_ITEMS`); `FORMS_APX` unchanged; the SPSS2110
  list dialog 9003 LOV_VSSL_BLS gets the parameter `P_OWNER_NBR` (generator of SPSS2110)
- **Design data:** `scripts/gen_apex_spss2120.py`; this file is rendered from it by `work/SPSS2120/step03/build_spec.py`,
  the traceability (§14) and `registry/SPSS2120_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-30 by Claude Code (phase 1 and phase 2 the same day).

## 0. Decisions that shape the pages

| # | Decision | Reason / source |
|---|---|---|
| 1 | **Lists + modal forms** (user decision 2026-11-30): page **2120** = query-only manifest header + Tabs Container CG$M_TAB_1 with four **read-only** IGs; the link column of a grid row or an add button opens the modal **Form dialog** of the block: **212002** VSSL_BLS (with the five CG$TAB_1 sub-tabs), **212003** VSSL_CNTNRS, **212004** VSSL_BL_ITEMS, **212005** BL_OWNER. A dialog saves one record (Forms single-record blocks) and closes; page 2120 refreshes its grids | inventory 15 #1 |
| 2 | **Two phases** (user decision 2026-11-30). Phase 1 = manifest choice + the four blocks (queries, validations, LOVs, PRE / POST DML, read-only rules). Phase 2 = the 27 EXEC_FUNS functions (CRCT_*, SUP_*, TRNFR_BL_TO_ANTHR_MFST, RE_EXPORT_BILL, X-ray cancel, BL split, reports), ADJ_FUNS, the DSP_* lists, EDI timer | inventory 15 #2 |
| 3 | Search page **212001** `SPSS2120_SEARCH` (modal 1800×800, every row on opening, CLEAR SEARCH); component ids with the SPSS prefix 8 (`821200…`, `82120010…`, `82120020…` …) because pages 2120 / 212001 exist in 202530 (IMPR2120) | f345 standard §3 |
| 4 | Header VSSL_MFSTS = native Form region, **query only** (no DML process; page 0 DELETE runs `PRE-DELETE`, which refuses); MFST_NBR typed: FOS `MFST_NBR_WHEN_VALIDATE_ITEM` → `Y` Submit `EXECUTE_QUERY`, `M` the search dialog (LOV form LOV_VSSL_MFSTS) | MFST_NBR.KEY-NEXT-ITEM |
| 5 | Manifest key = `P0_PAGE_PK` (ROWID). f345 `SCREEN ENTRY RESET` clears it on entering another page; the dialogs keep it with the After Header process **`G_LAST_PAGE KEEP`** (`:G_LAST_PAGE := 2120`, as IMPR1110 111002) and read the manifest from it (package `manifest(P_PAGE_PK)`) | f345 application process |
| 6 | "Current BL" (`:VSSL_BLS.BL_SEQ`, Copy Value From of VSSL_BL_ITEMS) = the BL row selected in the BL grid: DA `VSSL_BLS SELECTION CHANGE` sets `P2120_BL_SEQ` (session state by an empty FOS) and refreshes the items grid; the dialogs copy it (`CURRENT BL` → `P2120nn_CURRENT_BL_SEQ`). Adding an item without a current BL is refused (`OPEN_DIALOG`, GO_BLOCK('VSSL_BLS') of WHEN-NEW-RECORD-INSTANCE) | VSSL_BL_ITEMS WHERE / WNRI |
| 7 | Layout by manifest type (SETUP_MNSFT_TYPE, DISABLE_PTROL, DISABLE_IMP) = region / item display conditions on MFST_TYPE; labels (CTRY_CD, FRGN_PORT_CD, DLVRY_PORT_CD, APP_NBR, APP_DT) = hidden label items computed Before Header (`&P212002_CTRY_LABEL.`) | SET_ITEM_PROPERTY VISIBLE / PROMPT_TEXT |
| 8 | Record rules (WHEN-NEW-RECORD-INSTANCE: MAKE_BLOCK_QUERY_ONLY, MAKE_FIELD_ENTRABLE, insert / update / delete allowed) = one member `<BLOCK>_NEW_RECORD_INSTANCE` per dialog returning Y / N flags (`INSERT_ALLOWED`, `UPDATE_ALLOWED`, `DELETE_ALLOWED`, `<ITEM>_LOCKED`, `<ITEM>_VISIBLE`); item Read Only conditions and dialog button conditions test them | CLAUDE.md §4c 1 |
| 9 | Add buttons on page 2120 (one per block, region DETAILS_ACTIONS): FOS `SPSS2120.OPEN_DIALOG` checks and returns the dialog URL, one line opens it; shown when `P2120_DETAILS_INSERT = Y` (`DETAILS_INSERT_ALLOWED`: port type 2, EDI manifest of an agent user) | CREATE_RECORD in the block |
| 10 | Caller parameters (SPSS2110 CD20_OPEN_DTLS_FRM) = new application items `P_MFST_PORT_CD`, `P_MFST_NBR`, `P_MFST_DT`, `P_MFST_STAT`, read once by `PARAMETERS ENTRY` (P_MFST_STAT <= 1 → 18-810) and cleared; menu parameter `P_MOSAFANEH` = new application item (menu link). set by SPSS2110 003 `open_module` (inventory 15 #3) | f345 reset clears page items |
| 11 | BL_STA_CD is display only: PNLTY_STA.WHEN-VALIDATE-ITEM (status 11 / 1) runs in `VSSL_BLS_PRE_INSERT` / `PRE_UPDATE` (`P_BL_STA_CD IN OUT`) | readonly rule (no DA sets a Display Only item) |
| 12 | Database items that are not entrable = readonly Text Fields (`readonly_text.py`); entrable rules = Read Only conditions; no Disable / Enable | user rules 2026-11-26 |
| 13 | KEY-DELREC confirmations = Text of `P2120nn_DELETE_CONFIRM` (computed; VSSL_CNTNRS with one X-ray inspection asks the Forms USR_CONFIRM question); BL_OWNER PRE-UPDATE 18-283 confirmation before SAVE when the owner has BLs (`SAVE_CONFIRM`) | STR.DispAlert / DISPARBMSG CONFIRM |
| 14 | No ORDER BY in the IG queries: block ORDER BY → column sorting of the PRIMARY report (`ig_sort.py`) | user request 2026-11-30 |
| 15 | No COMMIT in the package; MAFAME (EDI change capture) switched on in PRE-* and off in POST-* (`DISABLE_MAFAME`) of the same request | CLAUDE.md §7 |
| 16 | JavaScript: one-line actions only – `apex.navigation.redirect` (dialog URL), `apex.navigation.dialog` (search dialog), IG selection Set Value expression, success message after a dialog closes, the oil 18-885 alert condition | CLAUDE.md §4c 2 |
| 17 | **Functions on the drawer of page 2120** (user decision 2026-11-30): the f345 list *Page Functions* matches the page name and fires the events of that page, so the functions run on page 2120, never inside the dialogs. A function works on the rows selected in the grids (`P2120_BL_SEQ`, `P2120_CNTNR_SEQ`, `P2120_ITEM_BL_SEQ` / `P2120_ITEM_SEQ`, `P2120_OWNER_NBR`); the Forms current block (topmost tab, `CURR_BLOCK` of ADJ_FUNS) = the grid clicked last (`P2120_CURRENT_BLOCK`) | inventory 15 #7 |
| 18 | The drawer is filtered at manifest level (`SPSS2120.ADJ_FUNS` → `P2120_ADJ_FUNS`: tabs shown by type, ALLOW_BILL_TRANSFORM, X-ray gate); the record rules of ADJ_FUNS and the checks of EXEC_FUNS run when the function is chosen (`CHECK_FUNCTION`, Forms message; APEX-only «هذه الوظيفة غير متاحة للسجل المختار» for a record ADJ_FUNS disables) | the drawer is built with the page |
| 19 | One DA per code on its custom event: FOS `CHECK_FUNCTION` (returns the Forms CONFIRM question) + one line that confirms and triggers `FUNCTION_CONFIRMED`; DA `FUNCTION CONFIRMED`: FOS `CALL_FUNCTION` → `P2120_CALL_TARGET` = SUBMIT (process `EXECUTE-FUNCTION` → `EXEC_FUNS`), REDIRECT (list dialog, module page, the record dialog in the function mode), `_blank` (ARD report), SUPPORT (dialog 9001), NONE | SPSS2110 phase 2 pattern |
| 20 | Support / correction functions (CRCT_*, SUP_CHNG_*, CD20, CRCT_CNTNR_WT): SUPPORT_ENTRY 9001 first; on its close with a letter (`G_LETTER_NBR`) `CHOSEN_DIALOG` opens the record dialog with `P2120nn_CHOSEN_FUN`; `FUNCTION MODE` opens only the field(s) of the function (`FUNCTION_ITEMS`, `FUNCTION_ONLY` – every editable item's Read Only condition tests them); its SAVE gives PRE-UPDATE the function and the letter (journal, activity 34 / 35 / 48 / 49 / 50 / 63 / 65 / 66, container 4 / 5 / 6, item 25-1 … 25-5, BL 36) | `:<BLOCK>.CHOSEN_FUN`, WHEN-NEW-RECORD-INSTANCE |
| 21 | Functions that need data entered in the record run from the dialog in their mode with their own button: BL_DECOMP (DECOMP_BLS, then one round per new BL with a Checkbox Group of the items – collection `COLLECTION_BL_DECOMP`), CD_04453 (X-ray reason items of the BL / container), TRNFR_BL_TO_ANTHR_MFST / RE_EXPORT_PAYMENT (Popup LOV `LOV_OPEN_MANIFESTS` in place of LOV form LOV_VSSL_MFSTS; RE_EXPORT without a manifest = «للتسديد فقط», the second CONFIRM of the form), CD50 / CD55 (group of items from the new item: Checkbox Group of containers / chassis count), FORCE_SAVE_CNTNR (the save skips CHK_CNTNR_MRK_ENTRY, 18-5-21). CRRCT_CNTNR / CD40_CRCT_BL_UNLD_DT open the record for their correction (`:GLOBAL.CRRCT_CNTNR` 1 / 2, `:GLOBAL.BL_UNLD_DT`) | CALL_FORM of multi-select LOV forms |
| 22 | Display lists: CD10 → **9006** LOV_CNTNR_BLS, CD30 → **9007** LOV_BL_CNTNRS, SHOW_BL_INSTS → **9008** LOV_BL_INSTS (new read-only dialogs, as 9002 – 9005), CD60_DSP_OWNR_BLS / _CNTNRS → **9003** LOV_VSSL_BLS with `P_OWNER_NBR`; modules CD45_OPEN_JRNLS_FRM / OPEN_BL_ACTNS_FRM = the page named like the module (message when not converted); ISSUE / PRINT_SHORT_CERTFY: VSSL_BL_SHORTAGES row, then the ARD report of the module (report TODO) | TMPLT EXECUTE_FUNCTION |
| 23 | The data a function changes in the record and commits (BL_STG_CD, BL_STA_CD, CNTNR_STA_CD) also runs the block PRE-UPDATE of that commit: contractor 18-406, MAFAME, activity 18-4-2 / 18-5-2 (`bl_function_commit` / `cntnr_function_commit`); CRRCT_BL logs 18-4-5 in place of 18-4-2 (`:GLOBAL.BL_CRRCT`) | Forms COMMIT of a changed record |
| 24 | **Forms v19 (XML updated 2026-12-23)**: CG$TAB_1 pages 4 / 5 swapped in the form (tab 4 = المشتري, shown for types 3 / 5 by DISABLE_PTROL; tab 5 = نوع البيان, hidden for type 4) and tab 1 is «بلد الشحن»; HAWKMA: PU VALIDATE_HAWKMA gone, HAWKMA.IS_HAWKAMA_CNTNR_COMPLT per container of the BL items (POST-QUERY flag / BILL_TYPE 3 / 5 = مسافنة; PRE-INSERT, PRE-UPDATE, EXEC_FUNS refuse «لا يمكن إتمام الخدمة البوليصة تحت الإجراء الجمركي»); ENDORSEMENT list from CG_REF_CODES ENDORSEMENT_STATS (`LOV_ENDORSEMENT_STATS`); version badge 19 (form_version.py override removed). Package SPSS2120 007 | Forms v19 diff |
| 25 | **Open (v19)**: new block **MFST_ROUTES** (query-only, canvas CG$PAGE_2 in the Designer window WINDOW, no relation, no GO_BLOCK / button) – not converted until the user decides; **BL_OWNER.OWNER_NBR** is enterable on insert in v19 (KEY-NEXT-ITEM re-queries that owner, PRE-INSERT still numbers it) – dialog 212005 keeps it display only (the grid row link is the APEX way to open an owner) | Forms v19 diff |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| VSSL_MFSTS | base table, single record, master (query only here) | Form region on page 2120 (query only), search IG on 212001 |
| VSSL_BLS | base table, single record, 79 items, tab canvas CG$TAB_1 | read-only IG on 2120 + Form dialog 212002 with Tabs Container |
| VSSL_CNTNRS | base table, single record | read-only IG on 2120 + Form dialog 212003 |
| VSSL_BL_ITEMS | base table, single record, items of the current BL | read-only IG on 2120 + Form dialog 212004 |
| BL_OWNER | base table BL_OWNERS, single record | read-only IG on 2120 + Form dialog 212005 |
| TITLE, EDI_MSG, LSIDE, TOOLBAR, CG$CTRL | OLB / Designer frame | f345 page template, hero, page 0 toolbar, FUNCS drawer (phase 2) |

## 2. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2120 | SPSS2120 / SPSS2120 | Normal, protection C | window CGSO$WINDOW_1 (CG$PAGE_1, CG$M_TAB_1) |
| 212001 | SPSS2120_SEARCH / SPSS2120-SEARCH | Modal 1800×800 | Enter-Query / LOV form LOV_VSSL_MFSTS |

| 212002 | SPSS2120_VSSL_BLS / SPSS2120-VSSL-BLS | Modal 1300×860, Warn on Unsaved Changes | block VSSL_BLS |
| 212003 | SPSS2120_VSSL_CNTNRS / SPSS2120-VSSL-CNTNRS | Modal 1200×720, Warn on Unsaved Changes | block VSSL_CNTNRS |
| 212004 | SPSS2120_VSSL_BL_ITEMS / SPSS2120-VSSL-BL-ITEMS | Modal 1200×760, Warn on Unsaved Changes | block VSSL_BL_ITEMS |
| 212005 | SPSS2120_BL_OWNER / SPSS2120-BL-OWNER | Modal 1100×720, Warn on Unsaved Changes | block BL_OWNER |
| 9006 | LOV_CNTNR_BLS / LOV-CNTNR-BLS | Modal 1000×600, read-only IG + PB_CANCEL | LOV form LOV_CNTNR_BLS (PU DSP_CNTNR_BLS (CD10_DSP_CNTNR_BLS)) |
| 9007 | LOV_BL_CNTNRS / LOV-BL-CNTNRS | Modal 900×600, read-only IG + PB_CANCEL | LOV form LOV_BL_CNTNRS (PU DSP_BL_CNTNRS (CD30_DSP_BL_CNTNRS)) |
| 9008 | LOV_BL_INSTS / LOV-BL-INSTS | Modal 1200×600, read-only IG + PB_CANCEL | LOV form LOV_BL_INSTS (PU CALL_BL_INSTS (SHOW_BL_INSTS)) |

## 3. Regions and grid queries

### Page 2120

| Region (static id) | Parent | Type | Shown when |
|---|---|---|---|
| الهيدر (VSSL_MFSTS_HERO) | – | Static, cg-hero | always |
| المانفيست (VSSL_MFSTS) | – | Form on VSSL_MFSTS, ROWID, query only | always |
| إضافة (DETAILS_ACTIONS) | – | Static (add buttons) | `P0_PAGE_PK` not null |
| تفاصيل المانفيست (CG_M_TAB_1; Forms canvas CG$M_TAB_1) | – | Tabs Container, simple tabs | `P0_PAGE_PK` not null |
| البوالص (VSSL_BLS) | CG_M_TAB_1 | read-only IG, link column → 212002 | `:P2120_MFST_TYPE <> 5` |
| الحاويات (VSSL_CNTNRS) | CG_M_TAB_1 | read-only IG, link column → 212003 | `:P2120_MFST_TYPE <> 3 AND (:P2120_FRAME_CNTNRS > 0 OR :P2120_MFST_TYPE = 5)` |
| الأصناف (VSSL_BL_ITEMS) | CG_M_TAB_1 | read-only IG, link column → 212004 | `:P2120_MFST_TYPE NOT IN (3, 5)` |
| المالك (BL_OWNER) | CG_M_TAB_1 | read-only IG, link column → 212005 | `:P2120_MFST_TYPE NOT IN (3, 5)` |

**VSSL_BLS** – SPSS2120.VSSL_BLS (tab page CG$M_TAB_1_PAGE_1; single-record block - list + dialog 212002; hidden for type 5 - SETUP_MNSFT_TYPE). Page Items to Submit: `P2120_PORT_CD,P2120_MFST_TYPE,P2120_MFST_NBR,P2120_MFST_DT`. Columns: ROW_ID, BL_SEQ (المسلسل), BL_NBR (الرقم الأصلي), VB_TYPE_NAME (نوعها), SHPG_AGNT_NBR (وكيل الشحن), AGNT_ARBC_NAME (اسم الوكيل), OWNR_NM (المالك), BL_SHPMT_GNRL_DESC (الوصف), SHPMT_TYPE_NAME (نوع الارسالية), BL_TOT_ITEMS (عدد الأصناف بالبوليصة), BL_CNTNRS_QTY (عدد الحاويات للبوليصة), BL_TOT_KG_WGT (اجمالي وزن البوليصة), PNLTY_STA_NAME (نقص / زيادة), BL_STG_NAME (المرحلة), BL_STA_NAME (الحالة).

```sql
-- block VSSL_BLS of the manifest (copy-value-from VSSL_MFSTS), ORDER BY BL_SEQ; POST-QUERY names.
SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,   -- URL-safe for the dialog link
       x.bl_seq, x.bl_nbr, typ.rv_meaning AS vb_type_name, x.shpg_agnt_nbr, shag.agnt_arbc_name,
       NVL(bo.owner_name, bo.owner_eng_name) AS ownr_nm, x.bl_shpmt_gnrl_desc, sht.rv_meaning AS shpmt_type_name,
       x.bl_tot_items, x.bl_cntnrs_qty, x.bl_tot_kg_wgt, pst.rv_meaning AS pnlty_sta_name,
       stg.rv_meaning AS bl_stg_name, sta.rv_meaning AS bl_sta_name
  FROM vssl_bls x, shpg_agnts shag, bl_owners bo, cg_ref_codes typ, cg_ref_codes sht, cg_ref_codes pst,
       cg_ref_codes stg, cg_ref_codes sta
 WHERE x.port_cd = :P2120_PORT_CD AND x.mfst_type = :P2120_MFST_TYPE AND x.mfst_nbr = :P2120_MFST_NBR
   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2120_MFST_DT)
   AND shag.shpg_agnt_nbr (+) = x.shpg_agnt_nbr
   AND bo.port_cd (+) = x.port_cd AND bo.mfst_type (+) = x.mfst_type AND bo.mfst_nbr (+) = x.mfst_nbr
   AND bo.mfst_dt (+) = x.mfst_dt AND bo.owner_nbr (+) = x.owner_nbr
   AND typ.rv_domain (+) = 'BL_TYPES' AND typ.rv_low_value (+) = TO_CHAR(x.vb_type)
   AND sht.rv_domain (+) = 'SHPMT_TYPE' AND sht.rv_low_value (+) = TO_CHAR(x.shpmt_type_cd)
   AND pst.rv_domain (+) = 'PNLTY_STATUS' AND pst.rv_low_value (+) = TO_CHAR(x.pnlty_sta)
   AND stg.rv_domain (+) = 'BL_STAGES' AND stg.rv_low_value (+) = TO_CHAR(x.bl_stg_cd)
   AND sta.rv_domain (+) = 'BL_STATUS' AND sta.rv_low_value (+) = TO_CHAR(x.bl_sta_cd)
 ORDER BY x.bl_seq
```

**VSSL_CNTNRS** – SPSS2120.VSSL_CNTNRS (tab page CG$M_TAB_1_PAGE_2; list + dialog 212003; hidden for oil and when the frames have no containers - SETUP_MNSFT_TYPE / CHECK_MFST_CNTNRS). Page Items to Submit: `P2120_PORT_CD,P2120_MFST_TYPE,P2120_MFST_NBR,P2120_MFST_DT,P2120_FRAME_CNTNRS`. Columns: ROW_ID, CNTNR_SEQ (مسلسل الحاوية), CNTNR_MRK (العلامة المميزة), CNTNR_TYPE (نوع الحاوية), SHPG_AGNT_NBR (وكيل الشحن), AGNT_ARBC_NAME (اسم الوكيل), SHPMT_TYPE_NAME (نوع الأرسالية), STRG_LOC_NAME (التخزين), ACTL_TARE_WT (الوزن الفارغ), GOODS_WT (وزن البضاعة).

```sql
-- block VSSL_CNTNRS of the manifest, ORDER BY CNTNR_SEQ; POST-QUERY names.
SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,
       x.cntnr_seq, x.cntnr_mrk, ct.cntnr_type, x.shpg_agnt_nbr, shag.agnt_arbc_name,
       sht.rv_meaning AS shpmt_type_name, loc.rv_meaning AS strg_loc_name, x.actl_tare_wt, x.goods_wt
  FROM vssl_cntnrs x, cntnr_types ct, shpg_agnts shag, cg_ref_codes sht, cg_ref_codes loc
 WHERE x.port_cd = :P2120_PORT_CD AND x.mfst_type = :P2120_MFST_TYPE AND x.mfst_nbr = :P2120_MFST_NBR
   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2120_MFST_DT)
   AND ct.cntnr_type_cd (+) = x.cntnr_type_cd AND shag.shpg_agnt_nbr (+) = x.shpg_agnt_nbr
   AND sht.rv_domain (+) = 'CNTNR_SHPMT_TYPE' AND sht.rv_low_value (+) = TO_CHAR(x.shpmt_type_cd)
   AND loc.rv_domain (+) = 'STRG_LOC' AND loc.rv_low_value (+) = TO_CHAR(x.strg_loc_cd)
 ORDER BY x.cntnr_seq
```

**VSSL_BL_ITEMS** – SPSS2120.VSSL_BL_ITEMS (tab page CG$M_TAB_1_PAGE_3; items of the current BL - WHERE BL_SEQ = NVL(:VSSL_BLS.BL_SEQ, BL_SEQ); list + dialog 212004; hidden for types 3 and 5). Page Items to Submit: `P2120_PORT_CD,P2120_MFST_TYPE,P2120_MFST_NBR,P2120_MFST_DT,P2120_BL_SEQ`. Columns: ROW_ID, BL_SEQ (مسلسل البوليصة), ITEM_SEQ (المسلسل), GDS_TYPE_DESC (نوع البضاعة), ITEM_GDS_DESC (الوصف), PKG_TYPE_DESC (نوع الطرد), ITEM_MARK (علامة/شاسيه), CNTNR_SEQ (حاوية), CNTNR_MRK (علامة الحاوية), REGSTRD_QTY (كمية مسجلة), ACTL_QTY (كمية فعلية), REGSTRD_WT (وزن مسجل), ACTL_WGT (الوزن الفعلي), ITEM_STA_NAME (حالة الصنف).

```sql
-- block VSSL_BL_ITEMS: items of the BL selected in the BL grid (all items when none), ORDER BY BL_SEQ, ITEM_SEQ.
SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,
       x.bl_seq, x.item_seq, sgt.gds_type_desc, x.item_gds_desc, pt.pkg_type_desc, x.item_mark, x.cntnr_seq,
       vc.cntnr_mrk, x.regstrd_qty, x.actl_qty, x.regstrd_wt, x.actl_wgt, ist.rv_meaning AS item_sta_name
  FROM vssl_bl_items x, sea_goods_types sgt, pkg_types pt, vssl_cntnrs vc, cg_ref_codes ist
 WHERE x.port_cd = :P2120_PORT_CD AND x.mfst_type = :P2120_MFST_TYPE AND x.mfst_nbr = :P2120_MFST_NBR
   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2120_MFST_DT)
   AND x.bl_seq = NVL(:P2120_BL_SEQ, x.bl_seq)
   AND sgt.gds_type_cd (+) = x.gds_type_cd AND pt.pkg_type_cd (+) = x.pkg_type_cd
   AND vc.port_cd (+) = x.port_cd AND vc.mfst_type (+) = x.mfst_type AND vc.mfst_nbr (+) = x.mfst_nbr
   AND vc.mfst_dt (+) = x.mfst_dt AND vc.cntnr_seq (+) = x.cntnr_seq
   AND ist.rv_domain (+) = 'BL_ITEM_STATUS' AND ist.rv_low_value (+) = TO_CHAR(x.item_sta_cd)
 ORDER BY x.bl_seq, x.item_seq
```

**BL_OWNER** – SPSS2120.BL_OWNER (base table BL_OWNERS, tab page CG$M_TAB_1_PAGE_4; list + dialog 212005; hidden for types 3, 5). Page Items to Submit: `P2120_PORT_CD,P2120_MFST_TYPE,P2120_MFST_NBR,P2120_MFST_DT`. Columns: ROW_ID, OWNER_NBR (رقم المالك), OWNER_NAME (اسم المالك), OWNER_ENG_NAME (اسمه في EDI), IMPR_NBR (المستورد), ARBC_IMPR_NAME (اسم المستورد), CRTY_ARBC_NAME (بلد التسليم), FP_PORT_CD (ميناء التسليم), CITY_ARB_NAME (مدينة العنوان), TEL_NBR (رقم الهاتف).

```sql
-- block BL_OWNER (BL_OWNERS) of the manifest, ORDER BY OWNER_NBR; POST-QUERY names.
SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,
       x.owner_nbr, x.owner_name, x.owner_eng_name, x.impr_nbr, imp.arbc_impr_name, ctry.crty_arbc_name,
       x.fp_port_cd, ct.city_arb_name, x.tel_nbr
  FROM bl_owners x, importers imp, countries ctry, cities ct
 WHERE x.port_cd = :P2120_PORT_CD AND x.mfst_type = :P2120_MFST_TYPE AND x.mfst_nbr = :P2120_MFST_NBR
   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2120_MFST_DT)
   AND imp.port_cd (+) = x.port_cd AND imp.impr_nbr (+) = x.impr_nbr AND ctry.ctry_cd (+) = x.fp_ctry_cd
   AND ct.ctry_cd (+) = x.ctry_cd AND ct.city_cd (+) = x.city_cd
 ORDER BY x.owner_nbr
```

### Page 212001

Read-only IG `VSSL_MFSTS_SEARCH`, link `MFST_NBR` → page 2120 with `P0_PAGE_PK` = URL-safe ROWID.

```sql
-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).
-- Block VSSL_MFSTS WHERE: MFST_TYPE of the menu, MFST_STG_CD <> 1, P_MOSAFANEH (as SPSS2120.PRE_QUERY); LOV form
-- LOV_VSSL_MFSTS of SHOW_MFST_LOV (ORDER BY MFST_DT DESC, MFST_NBR DESC).
-- No ORDER BY and no grid sorting: the sort over every manifest took too long (user request 2026-11-30, SPSS2110).
SELECT x.*
  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vm.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space
               vm.mfst_nbr, FORMS_APX.HIJRI_TEXT(vm.mfst_dt) AS mfst_dt, vm.port_cd, vm.shpg_agnt_nbr,
               shag.agnt_arbc_name, vm.ship_cd, shp.vssl_arbc_name, stg.rv_meaning AS mfst_stg_name
          FROM vssl_mfsts vm, shpg_agnts shag, ships shp, cg_ref_codes stg
         WHERE vm.mfst_type = NVL(:P_MFST_TYPE, vm.mfst_type)
           AND vm.mfst_stg_cd <> 1
           -- same filters as page 2120 (SPSS2120.PRE_QUERY, 2026-12-23): block WHERE P_MOSAFANEH (Forms subquery
           -- kept as written) and SHOW_MFST_LOV VALIDE_REC (customs user 2 not stage 1, agent 3 not 1 / 4 / 6)
           AND (NVL(:P_MOSAFANEH, 0) = 0 OR EXISTS (SELECT 1 FROM vssl_bls vb WHERE vb.strg_loc_cd = 3))
           AND NOT (NVL(:V_USR_TYPE, 0) = 3 AND vm.mfst_stg_cd IN (4, 6))
           AND shag.shpg_agnt_nbr (+) = vm.shpg_agnt_nbr
           AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd
           AND stg.rv_domain (+) = 'MFST_STATUS' AND stg.rv_low_value (+) = TO_CHAR(vm.mfst_stg_cd)) x
 WHERE (:P212001_SEARCH IS NULL OR INSTR(UPPER(x.mfst_nbr || '|' || x.mfst_dt || '|' || x.port_cd || '|' ||
                   x.shpg_agnt_nbr || '|' || x.agnt_arbc_name || '|' || x.ship_cd || '|' || x.vssl_arbc_name || '|' ||
                   x.mfst_stg_name), UPPER(TRIM(:P212001_SEARCH))) > 0)
```

### Dialogs 212002 – 212005

| Page | Region (static id) | Type | Shown when |
|---|---|---|---|
| 212002 | البوالص (CTRL_BLK) | Static hero: CREATE / SAVE / DELETE / CANCEL | always |
| 212002 | المانفيست (VSSL_MFSTS) | Static: manifest keys of the row | always |
| 212002 | البوالص (VSSL_BLS) | Form on VSSL_BLS, ROWID, i:u:d | always |
| 212002 | تفاصيل البوليصة (CG_TAB_1; Forms canvas CG$TAB_1) | Tabs Container, simple tabs | always |
| 212002 | بلد الشحن (CG_TAB_PAGE_1; Forms tab page CG$TAB_PAGE_1) | Static tab page, Blank with Attributes | always |
| 212002 | اجمالي وزن البوليصة (CG_TAB_PAGE_2; Forms tab page CG$TAB_PAGE_2) | Static tab page, Blank with Attributes | `:P212002_MFST_TYPE <> 3` |
| 212002 | تاريخ التفريغ (CG_TAB_PAGE_3; Forms tab page CG$TAB_PAGE_3) | Static tab page, Blank with Attributes | always |
| 212002 | المشتري (CG_TAB_PAGE_4; Forms tab page CG$TAB_PAGE_4) | Static tab page, Blank with Attributes | `:P212002_MFST_TYPE IN (3, 5)` |
| 212002 | نـوع البيان (CG_TAB_PAGE_5; Forms tab page CG$TAB_PAGE_5) | Static tab page, Blank with Attributes | `:P212002_MFST_TYPE <> 4` |
| 212003 | الحاويات (CTRL_BLK) | Static hero: CREATE / SAVE / DELETE / CANCEL | always |
| 212003 | المانفيست (VSSL_MFSTS) | Static: manifest keys of the row | always |
| 212003 | الحاويات (VSSL_CNTNRS) | Form on VSSL_CNTNRS, ROWID, i:u:d | always |
| 212004 | الأصناف (CTRL_BLK) | Static hero: CREATE / SAVE / DELETE / CANCEL | always |
| 212004 | المانفيست (VSSL_MFSTS) | Static: manifest keys of the row | always |
| 212004 | الأصناف (VSSL_BL_ITEMS) | Form on VSSL_BL_ITEMS, ROWID, i:u:d | always |
| 212005 | المالك (CTRL_BLK) | Static hero: CREATE / SAVE / DELETE / CANCEL | always |
| 212005 | المانفيست (VSSL_MFSTS) | Static: manifest keys of the row | always |
| 212005 | المالك (BL_OWNER) | Form on BL_OWNERS, ROWID, i:u:d | always |

## 4. Items

### Page 2120

| Item | Region | Type | Label | Column | Required | LOV | Read Only when | Shown when | Source |
|---|---|---|---|---|---|---|---|---|---|
| P2120_PORT_CD | VSSL_MFSTS | POPUP_LOV | رمز الجمرك | PORT_CD |  | LOV_SD_PORTS | `:P0_PAGE_PK IS NOT NULL OR NVL(:P_CURR_PORT_CD, 0) <> 34` | – | VSSL_MFSTS.PORT_CD (CGSO$CHAR_ARB_DO Required; INIT_REC: the user's port, entrable for port 34 only) |
| P2120_PORT_NAME | VSSL_MFSTS | DISPLAY_ONLY | اسم الجمرك | – |  | – | – | – | VSSL_MFSTS.PORT_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_MFSTS_VM_SDP_FK / INIT_REC) |
| P2120_MFST_TYPE | VSSL_MFSTS | DISPLAY_ONLY | نوع المانفيست | MFST_TYPE |  | LOV_MFST_TYPES | – | – | VSSL_MFSTS.MFST_TYPE (CGSO$COMBO, CG_REF_CODES MFST_TYPES, not entrable - INIT_FORM; INIT_REC := P_MFST_TYPE) |
| P2120_MFST_NBR | VSSL_MFSTS | NUMBER_FIELD | رقم المانفيست | MFST_NBR |  | – | `:P0_PAGE_PK IS NOT NULL` | – | VSSL_MFSTS.MFST_NBR (CGSO$NUMBER; KEY-NEXT-ITEM queries the manifest; LOV button MFST_LOV_BUT -> LOV_VSSL_MFSTS) |
| P2120_MFST_DT | VSSL_MFSTS | DISPLAY_ONLY | تاريخ المانفيست | MFST_DT |  | – | – | – | VSSL_MFSTS.MFST_DT (CGSO$HDATE_ARB Required, Hijri; KEY-NEXT-ITEM / SHOW_MFST_LOV choose the date) |
| P2120_SHPG_AGNT_NBR | VSSL_MFSTS | DISPLAY_ONLY | الوكيل الملاحي | SHPG_AGNT_NBR |  | – | – | – | VSSL_MFSTS.SHPG_AGNT_NBR (CGSO$CHAR_ARB_DO Required, display only) |
| P2120_AGNT_ARBC_NAME | VSSL_MFSTS | DISPLAY_ONLY | اسم الوكيل | – |  | – | – | – | VSSL_MFSTS.AGNT_ARBC_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK) |
| P2120_SHIP_CD | VSSL_MFSTS | DISPLAY_ONLY | الباخرة | SHIP_CD |  | – | – | – | VSSL_MFSTS.SHIP_CD (CGSO$CHAR_ARB_DO, display only) |
| P2120_L_SHP_VSSL_ARBC_NAME | VSSL_MFSTS | DISPLAY_ONLY | اسم الباخرة | – |  | – | – | – | VSSL_MFSTS.L_SHP_VSSL_ARBC_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_MFSTS_VM_SHP_FK) |

Hidden items: `P2120_ROW_ID`, `P2120_MFST_STG_CD`, `P2120_L_SHP_NTLY_CTRY_CD`, `P2120_MFST_EXISTS` (default N), `P2120_FRAME_CNTNRS` (default 0), `P2120_DETAILS_INSERT` (default N), `P2120_BL_SEQ`, `P2120_CALL_URL`, `P2120_FUNCTION_CODE`, `P2120_FUNCTION_PENDING`, `P2120_FUNCTION_MESSAGE`, `P2120_CONFIRM_TEXT`, `P2120_CALL_TARGET`, `P2120_CNTNR_SEQ`, `P2120_ITEM_BL_SEQ`, `P2120_ITEM_SEQ`, `P2120_OWNER_NBR`, `P2120_CURRENT_BLOCK` (default VSSL_BLS), `P2120_MODULE_ID`, `P2120_HERO_TITLE`, `P2120_HIJRI_DATE_FORMAT`.

### Page 212002 (VSSL_BLS)

| Item | Region | Type | Label | Column | Required | LOV | Read Only when | Shown when | Source |
|---|---|---|---|---|---|---|---|---|---|
| P212002_PORT_CD | CONTEXT | DISPLAY_ONLY | رمز الجمرك | PORT_CD |  | – | – | – | PORT_CD (not displayed in Forms; copy-value-from VSSL_MFSTS.PORT_CD) |
| P212002_MFST_TYPE | CONTEXT | DISPLAY_ONLY | نوع المانفيست | MFST_TYPE |  | LOV_MFST_TYPES | – | – | MFST_TYPE (copy-value-from VSSL_MFSTS.MFST_TYPE) |
| P212002_MFST_NBR | CONTEXT | DISPLAY_ONLY | رقم المانفيست | MFST_NBR |  | – | – | – | MFST_NBR (copy-value-from VSSL_MFSTS.MFST_NBR) |
| P212002_MFST_DT | CONTEXT | DISPLAY_ONLY | تاريخ المانفيست | MFST_DT |  | – | – | – | MFST_DT (copy-value-from VSSL_MFSTS.MFST_DT, Hijri) |
| P212002_BL_SEQ | FORM | DISPLAY_ONLY | المسلسل | BL_SEQ |  | – | – | – | VSSL_BLS.BL_SEQ (CGSO$NUMBER, Update Allowed = false; PRE-INSERT MAX + 1; KEY-LISTVAL LOV_VSSL_BLS = the grid) |
| P212002_VB_TYPE | FORM | SELECT_LIST | نوعها | VB_TYPE | Y | LOV_BL_TYPES | – | – | VSSL_BLS.VB_TYPE (CGSO$POP_DO Required, inherited Enabled = false, never enabled: locked; CG_REF_CODES BL_TYPES, default 1; WHEN-CREATE-RECORD := MFST_TYPE; review 2026-12-10) |
| P212002_BL_NBR | FORM | TEXT_FIELD | الرقم الأصلي | BL_NBR | Y | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.BL_NBR (CGSO$CHAR_EN_CAP Required, 25 characters) |
| P212002_DECOMP_BLS | FORM | NUMBER_FIELD | الفرز | – |  | – | `1 = 1` | `:P212002_DECOMP_VISIBLE = 'Y' OR :P212002_CHOSEN_FUN = 'BL_DECOMP'` | VSSL_BLS.DECOMP_BLS (non-database, default 0; visible for a type 1 BL in correction with several items; entered for the function BL_DECOMP) |
| P212002_SHPG_AGNT_NBR | FORM | POPUP_LOV | وكيل الشحن | SHPG_AGNT_NBR |  | LOV_FRAME_AGNTS | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR NVL(:P212002_AGENT_LOCKED, 'N') = 'Y'` | – | VSSL_BLS.SHPG_AGNT_NBR (CGSO$NUMBER_MD; KEY-LISTVAL CALL_AGNTS_LOV / SEA_SHPMT_CALL_AGNTS_LOV) |
| P212002_AGNT_ARBC_NAME | FORM | DISPLAY_ONLY | اسم الوكيل | – |  | – | – | – | VSSL_BLS.AGNT_ARBC_NAME (non-database; CGFK$QRY_VSSL_BLS_VB_SHAG_FK) |
| P212002_BL_SHPR_NAME | FORM | TEXT_FIELD | شاحن أجنبي | BL_SHPR_NAME |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | `:P212002_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BLS.BL_SHPR_NAME (CGSO$CHAR, hidden for export - SETUP_MNSFT_TYPE) |
| P212002_SHPMT_TYPE_CD | FORM | SELECT_LIST | نوع الارسالية | SHPMT_TYPE_CD |  | LOV_SHPMT_TYPE | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR NVL(:P212002_SHPMT_TYPE_LOCKED, 'N') = 'Y'` | `:P212002_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BLS.SHPMT_TYPE_CD (List Item, CG_REF_CODES SHPMT_TYPE, default 1; fixed once the BL has items) |
| P212002_BL_SHPMT_GNRL_DESC | FORM | TEXTAREA | الوصف | BL_SHPMT_GNRL_DESC | Y | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.BL_SHPMT_GNRL_DESC (CGSO$CHAR_ARB Required; type 3 := بترول) |
| P212002_OWNER_NBR | FORM | POPUP_LOV | المالك | OWNER_NBR |  | LOV_BL_OWNERS | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | `:P212002_MFST_TYPE <> 3` | VSSL_BLS.OWNER_NBR (CGSO$NUMBER; KEY-LISTVAL SHOW_BL_OWNERS; a new owner is added by PRE-INSERT) |
| P212002_OWNR_NM | FORM | TEXT_FIELD | اسم المالك | – |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | `:P212002_MFST_TYPE <> 3` | VSSL_BLS.OWNR_NM (non-database CGSO$CHAR_ARB; owner name of BL_OWNERS / of a new owner) |
| P212002_IMPR_NBR | FORM | POPUP_LOV | رقم المستورد | – |  | LOV_IMPR | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | `:P212002_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BLS.IMPR_NBR (non-database CGSO$NUM_CD; KEY-LISTVAL LOV form LOV_IMPR; importer of the new owner) |
| P212002_ENDORSEMENT | FORM | SELECT_LIST | تجيير | ENDORSEMENT |  | LOV_ENDORSEMENT_STATS | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR NVL(:P212002_ENDORSEMENT_LOCKED, 'N') = 'Y'` | – | VSSL_BLS.ENDORSEMENT (List Item, CG_REF_CODES ENDORSEMENT_STATS since Forms v19, default 0; locked when endorsed and ALLOW_BILL_TRANSFORM = 1 - POST-QUERY) |
| P212002_OPERATION_YARD_IN | FORM | DISPLAY_ONLY | وقت تفريغ البوليصة | OPERATION_YARD_IN |  | – | – | – | VSSL_BLS.OPERATION_YARD_IN (CGSO$GDATE_ARB, Insert / Update Allowed = false) |
| P212002_OPERATION_YARD_OUT | FORM | DISPLAY_ONLY | وقت الخروج من ساحة المشغل | OPERATION_YARD_OUT |  | – | – | – | VSSL_BLS.OPERATION_YARD_OUT (CGSO$GDATE_ARB, Insert / Update Allowed = false) |
| P212002_XRAY_PLC_TRANSFER | FORM | SELECT_LIST | تحويل للأشعة | – |  | LOV_YES_NO | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR NVL(:P212002_XRAY_LOCKED, 'N') = 'Y'` | `:P212002_XRAY_VISIBLE = 'Y' OR :P212002_CHOSEN_FUN = 'CD_04453'` | VSSL_BLS.XRAY_PLC_TRANSFER (non-database, YES_NO, default 1; DO_SET_2_COLS; used by the X-ray functions - phase 2) |
| P212002_DSP_INSPCT_REASONS | FORM | SELECT_LIST | سبب التحويل | – |  | LOV_INSPCT_REASONS | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR NVL(:P212002_XRAY_LOCKED, 'N') = 'Y'` | `:P212002_XRAY_VISIBLE = 'Y' OR :P212002_CHOSEN_FUN = 'CD_04453'` | VSSL_BLS.DSP_INSPCT_REASONS (non-database, INSPCT_REASONS, default 1) |
| P212002_BILL_INSPCT_REASONS | FORM | TEXT_FIELD | تفاصيل سبب التحويل | – |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR NVL(:P212002_XRAY_LOCKED, 'N') = 'Y'` | `:P212002_XRAY_VISIBLE = 'Y' OR :P212002_CHOSEN_FUN = 'CD_04453'` | VSSL_BLS.BILL_INSPCT_REASONS (non-database CGSO$CHAR, no prompt in Forms - APEX label) |
| P212002_SUSP_GOV_FLAG | FORM | DISPLAY_ONLY | حوكمة | – |  | LOV_YES_NO | – | – | VSSL_BLS.SUSP_GOV_FLAG (non-database YES_NO, default 2; POST-QUERY HAWKMA.IS_HAWKAMA_CNTNR_COMPLT of the BL containers - Forms v19) |
| P212002_BILL_TYPE | FORM | DISPLAY_ONLY | نوع البوليصة | – |  | – | – | – | VSSL_BLS.BILL_TYPE (non-database; POST-QUERY: مسافنة / مناطق ايداع) |
| P212002_CTRY_CD | T1 | POPUP_LOV | &P212002_CTRY_LABEL. | CTRY_CD |  | LOV_COUNTRIES | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.CTRY_CD (CGSO$NUMBER_MD; KEY-LISTVAL CALL_CTRY_LOV; prompt بلد التفريغ for export) |
| P212002_CRTY_ARBC_NAME | T1 | DISPLAY_ONLY | اسم الدولة | – |  | – | – | – | VSSL_BLS.CRTY_ARBC_NAME (non-database; CGFK$QRY_VSSL_BLS_VB_FP_FK) |
| P212002_FRGN_PORT_CD | T1 | POPUP_LOV | &P212002_FRGN_PORT_LABEL. | FRGN_PORT_CD | Y | LOV_BL_FRGN_PORTS | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.FRGN_PORT_CD (CGSO$CHAR_EN_UP Required; KEY-LISTVAL CALL_FRGN_PORTS_LOV of CTRY_CD; prompt ميناء التفريغ for export) |
| P212002_PORT_ENG_NAME | T1 | DISPLAY_ONLY | اسم الميناء | – |  | – | – | – | VSSL_BLS.PORT_ENG_NAME (non-database CGSO$CHAR_EN_DO_MLINE) |
| P212002_OIL_UNLD_PORT_STA | T1 | SELECT_LIST | حالة التفريغ | OIL_UNLD_PORT_STA |  | LOV_OIL_UNLD_STAT | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | `:P212002_MFST_TYPE = 3` | VSSL_BLS.OIL_UNLD_PORT_STA (CGSO$COMBO, OIL_UNLD_STAT, default 1; visible for oil only - SETUP_MNSFT_TYPE) |
| P212002_DLVRY_PORT_CD | T1 | POPUP_LOV | &P212002_DLVRY_PORT_LABEL. | DLVRY_PORT_CD |  | LOV_SD_PORTS | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR :P212002_MFST_TYPE = 4` | `:P212002_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BLS.DLVRY_PORT_CD (CGSO$NUMBER; PORTS_LOV; not entrable for type 4 (جمرك المسافنة) - SETUP_MNSFT_TYPE) |
| P212002_PORT_NAME | T1 | DISPLAY_ONLY | اسم الجمرك | – |  | – | – | `:P212002_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BLS.PORT_NAME (non-database; CGFK$QRY_VSSL_BLS_VB_SDP_FK) |
| P212002_PORT_CNTRCTR_CD | T1 | POPUP_LOV | متعهد التفريغ | PORT_CNTRCTR_CD |  | LOV_PORT_CONTRACTORS | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.PORT_CNTRCTR_CD (CGSO$CHAR; required by WHEN-VALIDATE-ITEM / PRE-INSERT 18-406) |
| P212002_PC_PORT_CNTRCTR_ANAME | T1 | DISPLAY_ONLY | اسم المتعهد | – |  | – | – | – | VSSL_BLS.PC_PORT_CNTRCTR_ANAME (non-database; CGFK$QRY_VSSL_BLS_VB_PC_FK) |
| P212002_BL_TOT_KG_WGT | T2 | NUMBER_FIELD | اجمالي وزن البوليصة | BL_TOT_KG_WGT |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.BL_TOT_KG_WGT (CGSO$CHAR_ARB, mask FM9999999999990D09999) |
| P212002_BL_TOT_ITEMS | T2 | NUMBER_FIELD | عدد الأصناف بالبوليصة | BL_TOT_ITEMS |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.BL_TOT_ITEMS (CGSO$CHAR_ARB) |
| P212002_BL_CNTNRS_QTY | T2 | NUMBER_FIELD | عدد الحاويات للبوليصة | BL_CNTNRS_QTY |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.BL_CNTNRS_QTY (CGSO$CHAR_ARB; set by SHPMT_TYPE_CD / BL_TOT_ITEMS) |
| P212002_BL_UNLD_DT | T3 | TEXT_FIELD | تاريخ التفريغ | BL_UNLD_DT |  | – | `1 = 1` | `:P212002_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BLS.BL_UNLD_DT (CGSO$HDATE_ARB, not entrable - opened only by SUP_CHNG_BL_UNLD_DT / CD40_CRCT_BL_UNLD_DT) |
| P212002_STRG_LOC_CD | T3 | SELECT_LIST | موقع التخزين | STRG_LOC_CD |  | LOV_STRG_LOC | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR :P212002_MFST_TYPE = 4` | `:P212002_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BLS.STRG_LOC_CD (CGSO$POP_MD, STRG_LOC, default 0; type 4 := 3, not entrable) |
| P212002_BL_RMRKS | T3 | TEXT_FIELD | ملاحظات | BL_RMRKS |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR NVL(:P212002_RMRKS_LOCKED, 'N') = 'Y'` | – | VSSL_BLS.BL_RMRKS (CGSO$CHAR_ARB; locked for a BL made by the split) |
| P212002_PNLTY_STA | T3 | SELECT_LIST | نقص / زيادة | PNLTY_STA |  | LOV_PNLTY_STATUS | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N') OR NVL(:P212002_PNLTY_STA_LOCKED, 'N') = 'Y'` | `:P212002_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BLS.PNLTY_STA (CGSO$POP_MD, PNLTY_STATUS, default 0; entrable for an agent with excess / shortage BLs) |
| P212002_BL_STG_CD | T3 | DISPLAY_ONLY | المرحلة | BL_STG_CD |  | LOV_BL_STAGES | – | – | VSSL_BLS.BL_STG_CD (List Item CGSO$CHAR_ARB_DO Required, BL_STAGES, default 2) |
| P212002_BL_STA_CD | T3 | DISPLAY_ONLY | الحالة | BL_STA_CD |  | LOV_BL_STATUS | – | – | VSSL_BLS.BL_STA_CD (List Item Required, BL_STATUS, default 1; PNLTY_STA 2 -> 11; status 33 of an agent recomputed) |
| P212002_APP_NBR | T3 | DISPLAY_ONLY | &P212002_APP_NBR_LABEL. | – |  | – | – | `:P212002_BL_STA_CD IN (6, 7, 8, 21)` | VSSL_BLS.APP_NBR (non-database; FILL_LOAD_PERMIT / FILL_STRG_REQ / FILL_VYG) |
| P212002_APP_DT | T3 | DISPLAY_ONLY | &P212002_APP_DT_LABEL. | – |  | – | – | `:P212002_BL_STA_CD IN (6, 7, 8, 21)` | VSSL_BLS.APP_DT (non-database Hijri) |
| P212002_EDI_STA_CD2 | T3 | DISPLAY_ONLY | تبادل بيانات | EDI_STA_CD |  | LOV_EDI_STAUS_CODES | – | – | VSSL_BLS.EDI_STA_CD2 (column EDI_STA_CD, CGSO$POP_DO EDI_STAUS_CODES) |
| P212002_BUYER_NBR | T4 | POPUP_LOV | المشتري | BUYER_NBR |  | LOV_OIL_BUYERS | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.BUYER_NBR (CGSO$NUMBER; LOV form LOV_OIL_BUYERS; required for oil) |
| P212002_BUYER_ARBC_NAME | T4 | DISPLAY_ONLY | اسم المشتري | – |  | – | – | – | VSSL_BLS.BUYER_ARBC_NAME (non-database; CGFK$QRY_VSSL_BLS_VB_OBYR_FK) |
| P212002_BUYER_ENG_NAME | T4 | DISPLAY_ONLY | اسم المشتري/انجليزي | – |  | – | – | – | VSSL_BLS.BUYER_ENG_NAME (non-database) |
| P212002_TONS_QTY | T4 | NUMBER_FIELD | الكمية بالطن | TONS_QTY |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.TONS_QTY (CGSO$NUMBER; > 0 for oil) |
| P212002_CONS_ARBC_NAME | T4 | TEXT_FIELD | المرسل اليه/عربي | CONS_ARBC_NAME |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.CONS_ARBC_NAME (CGSO$CHAR) |
| P212002_BARRELS_QTY | T4 | NUMBER_FIELD | الكمية بالبرميل | BARRELS_QTY |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.BARRELS_QTY (CGSO$NUMBER; 18-885 message for oil) |
| P212002_CONS_ENG_NAME | T4 | TEXT_FIELD | المرسل اليه/انجليزي | CONS_ENG_NAME |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.CONS_ENG_NAME (CGSO$CHAR_EN) |
| P212002_CNCNTRTN_LVL | T4 | NUMBER_FIELD | الكثافة | CNCNTRTN_LVL |  | – | `(:P212002_ROW_ID IS NULL AND :P212002_INSERT_ALLOWED = 'N') OR (:P212002_ROW_ID IS NOT NULL AND :P212002_UPDATE_ALLOWED = 'N')` | – | VSSL_BLS.CNCNTRTN_LVL (CGSO$NUMBER) |
| P212002_DCLTN_STAT_TYPE | T5 | DISPLAY_ONLY | نوع البيان | – |  | – | – | – | VSSL_BLS.DCLTN_STAT_TYPE (non-database; POST-QUERY SHOW_DCLTN / declaration) |
| P212002_DCLTN_STA_DESC | T5 | DISPLAY_ONLY | حالة البيان | – |  | – | – | `:P212002_DCLTN_STA_VISIBLE = 'Y'` | VSSL_BLS.L_DCLTN_ST_DCLTN_STA_DESC (non-database; page item without the L_DCLTN_ST_ prefix: 33 bytes > 30) |
| P212002_DCLTN_ISN | T5 | DISPLAY_ONLY | الرقم المبدئي | DCLTN_ISN |  | – | – | `:P212002_STATS_DCLTN_ISN IS NULL` | VSSL_BLS.DCLTN_ISN (CGSO$CHAR_ARB_DO, column usage SEL) |
| P212002_STATS_DCLTN_ISN | T5 | DISPLAY_ONLY | الرقم المبدئي | STATS_DCLTN_ISN |  | – | – | `:P212002_DCLTN_ISN IS NULL AND :P212002_STATS_DCLTN_ISN IS NOT NULL` | VSSL_BLS.STATS_DCLTN_ISN (CGSO$CHAR_ARB_DO; shown in place of DCLTN_ISN - WHEN-NEW-RECORD-INSTANCE) |
| P212002_DCLTN_NBR | T5 | DISPLAY_ONLY | رقم البيان | – |  | – | – | – | VSSL_BLS.DCLTN_NBR (non-database) |
| P212002_DCLTN_DT | T5 | DISPLAY_ONLY | تاريخه | – |  | – | – | – | VSSL_BLS.DCLTN_DT (non-database Hijri) |
| P212002_DO_NO | T5 | DISPLAY_ONLY | اذن التسليم | – |  | – | – | `:P212002_MFST_TYPE = 1` | VSSL_BLS.DO_NO (non-database; SHOW_DCLTN; visible for type 1 - SETUP_MNSFT_TYPE) |
| P212002_DO_DATE | T5 | DISPLAY_ONLY | تاريخ الاذن | – |  | – | – | `:P212002_MFST_TYPE = 1` | VSSL_BLS.DO_DATE (non-database Hijri) |
| P212002_TARGET_MFST | FUNCTION | POPUP_LOV | المانفيست المنقول إليه | – |  | LOV_OPEN_MANIFESTS | `1 = 1` | `:P212002_CHOSEN_FUN IN ('TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT')` | PU CALL_VSSL_MNFST_LOV (:GLOBAL.MFST_NBR / MFST_DT; RE_EXPORT_PAYMENT: empty = for the payment only) |
| P212002_DECOMP_ITEMS | FUNCTION | CHECKBOX | أصناف البوليصة الناتجة رقم &P212002_DECOMP_STEP. | – |  | LOV_MULTI_BL_ITEMS | `1 = 1` | `:P212002_CHOSEN_FUN = 'BL_DECOMP'` | PU BL_PARTATIONS -> CALL_MULTI_BL_ITEMS_LOV (:GLOBAL.SELECTED_ITEMS of the round) |

Hidden items: `P212002_ROW_ID`, `P212002_HIJRI_DATE_FORMAT`, `P212002_DELETE_CONFIRM`, `P212002_MESSAGE`, `P212002_CHOSEN_FUN`, `P212002_FUNCTION_ITEMS`, `P212002_FUNCTION_ONLY` (default N), `P212002_TARGET_PORT_CD`, `P212002_TARGET_MFST_TYPE`, `P212002_DECOMP_STEP`, `P212002_DECOMP_DONE` (default N), `P212002_UPDATE_ITEMS` (default N), `P212002_ITEMS_DESC_CONFIRM`, `P212002_DEST_PORT_CD`, `P212002_FRGN_PORT_TYPE_CD`, `P212002_SRCE_SITE`, `P212002_EDI_STA_CD`, `P212002_DLVY_EDI_PENDING` (default 0), `P212002_OLD_STRG_LOC_CD`, `P212002_DLVRY_PORT_LABEL`, `P212002_APP_NBR_LABEL`, `P212002_APP_DT_LABEL`, `P212002_CTRY_LABEL`, `P212002_FRGN_PORT_LABEL`, `P212002_MSG_885`, `P212002_INSERT_ALLOWED`, `P212002_UPDATE_ALLOWED`, `P212002_DELETE_ALLOWED`, `P212002_AGENT_LOCKED`, `P212002_SHPMT_TYPE_LOCKED`, `P212002_PNLTY_STA_LOCKED`, `P212002_DECOMP_VISIBLE`, `P212002_RMRKS_LOCKED`, `P212002_DCLTN_STA_VISIBLE`, `P212002_XRAY_VISIBLE`, `P212002_XRAY_LOCKED`, `P212002_ENDORSEMENT_LOCKED`, `P212002_CNTNRS_QTY_LOCKED`.

### Page 212003 (VSSL_CNTNRS)

| Item | Region | Type | Label | Column | Required | LOV | Read Only when | Shown when | Source |
|---|---|---|---|---|---|---|---|---|---|
| P212003_PORT_CD | CONTEXT | DISPLAY_ONLY | رمز الجمرك | PORT_CD |  | – | – | – | PORT_CD (not displayed in Forms; copy-value-from VSSL_MFSTS.PORT_CD) |
| P212003_MFST_TYPE | CONTEXT | DISPLAY_ONLY | نوع المانفيست | MFST_TYPE |  | LOV_MFST_TYPES | – | – | MFST_TYPE (copy-value-from VSSL_MFSTS.MFST_TYPE) |
| P212003_MFST_NBR | CONTEXT | DISPLAY_ONLY | رقم المانفيست | MFST_NBR |  | – | – | – | MFST_NBR (copy-value-from VSSL_MFSTS.MFST_NBR) |
| P212003_MFST_DT | CONTEXT | DISPLAY_ONLY | تاريخ المانفيست | MFST_DT |  | – | – | – | MFST_DT (copy-value-from VSSL_MFSTS.MFST_DT, Hijri) |
| P212003_INSPCT_REASONS_CD | FORM | SELECT_LIST | سبب التحويل للأشعة | INSPCT_REASONS_CD |  | LOV_INSPCT_REASONS | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N') OR NVL(:P212003_INSPCT_LOCKED, 'N') = 'Y'` | `:P212003_INSPCT_VISIBLE = 'Y' OR :P212003_CHOSEN_FUN = 'CD_04453'` | VSSL_CNTNRS.INSPCT_REASONS_CD (List Item INSPCT_REASONS; PRE-RECORD ADJ_1_COL: open while not set) |
| P212003_INSPCT_REASONS | FORM | TEXT_FIELD | تفاصيل السبب | INSPCT_REASONS |  | – | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N') OR NVL(:P212003_INSPCT_LOCKED, 'N') = 'Y'` | `:P212003_INSPCT_VISIBLE = 'Y' OR :P212003_CHOSEN_FUN = 'CD_04453'` | VSSL_CNTNRS.INSPCT_REASONS (CGSO$CHAR, no prompt in Forms - APEX label) |
| P212003_XRAY_RESULT | FORM | DISPLAY_ONLY | نتيجة فحص الأشعة | – |  | – | – | `:P212003_XRAY_RESULT IS NOT NULL` | VSSL_CNTNRS.XRAY_RESULT (non-database; WHEN-NEW-RECORD-INSTANCE: last VSSL_CNTNR_INSPCTS of a transshipment container) |
| P212003_CNTNR_SEQ | FORM | DISPLAY_ONLY | مسلسل الحاوية | CNTNR_SEQ |  | – | – | – | VSSL_CNTNRS.CNTNR_SEQ (CGSO$NUMBER, Update Allowed = false; PRE-INSERT below 5000 / from 5001) |
| P212003_SHPG_AGNT_NBR | FORM | POPUP_LOV | وكيل الشحن | SHPG_AGNT_NBR |  | LOV_FRAME_AGNTS | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N') OR NVL(:P212003_AGENT_LOCKED, 'N') = 'Y'` | – | VSSL_CNTNRS.SHPG_AGNT_NBR (CGSO$NUMBER_MD; KEY-LISTVAL CALL_AGNTS_LOV) |
| P212003_AGNT_ARBC_NAME | FORM | DISPLAY_ONLY | اسم الوكيل | – |  | – | – | – | VSSL_CNTNRS.AGNT_ARBC_NAME (non-database; CGFK$QRY_VSSL_CNTNRS_VC_SHAG_F) |
| P212003_SHPMT_TYPE_CD | FORM | SELECT_LIST | نوع الأرسالية | SHPMT_TYPE_CD |  | LOV_CNTNR_SHPMT_TYPE | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N') OR NVL(:P212003_SHPMT_TYPE_LOCKED, 'N') = 'Y'` | `:P212003_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_CNTNRS.SHPMT_TYPE_CD (List Item CNTNR_SHPMT_TYPE, default 1; type 2 := 5; hidden for export) |
| P212003_TABALE_STA_CD | FORM | DISPLAY_ONLY | حالة الطبالي | TABALE_STA_CD |  | LOV_TABALE_STA | – | – | VSSL_CNTNRS.TABALE_STA_CD (List Item CGSO$CHAR_ARB_DO, TABALE_STA) |
| P212003_CNTNR_MRK | FORM | TEXT_FIELD | العلامة المميزة | CNTNR_MRK | Y | – | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N')` | – | VSSL_CNTNRS.CNTNR_MRK (CGSO$CHAR_CNTNR_MRK Required: AAAA 9999999) |
| P212003_CNTNR_TYPE_CD | FORM | POPUP_LOV | نوع الحاوية | CNTNR_TYPE_CD |  | LOV_CNTNR_TYPES | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N')` | – | VSSL_CNTNRS.CNTNR_TYPE_CD (CGSO$NUMBER_MD; LOV form LOV_CNTNR_TYPES) |
| P212003_CNTNR_TYPE | FORM | DISPLAY_ONLY | اسم النوع | – |  | – | – | – | VSSL_CNTNRS.CNTNR_TYPE (non-database; CGFK$QRY_VSSL_CNTNRS_VC_CT_FK) |
| P212003_ACTL_TARE_WT | FORM | NUMBER_FIELD | الوزن الفارغ | ACTL_TARE_WT |  | – | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N')` | – | VSSL_CNTNRS.ACTL_TARE_WT (CGSO$NUMBER_MD; >= MIN_TARE_WGT of the type) |
| P212003_STRG_LOC_CD | FORM | SELECT_LIST | التخزين | STRG_LOC_CD |  | LOV_STRG_LOC | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N') OR NVL(:P212003_STRG_LOC_LOCKED, 'N') = 'Y' OR :P212003_MFST_TYPE = 4` | `:P212003_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_CNTNRS.STRG_LOC_CD (CGSO$POP_MD STRG_LOC, default 0; type 4 := 3) |
| P212003_GOODS_WT | FORM | NUMBER_FIELD | وزن البضاعة | GOODS_WT |  | – | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N') OR NVL(:P212003_GOODS_WT_LOCKED, 'N') = 'Y'` | – | VSSL_CNTNRS.GOODS_WT (CGSO$NUMBER_MD; > 0, >= weight of the items) |
| P212003_CNTNR_RMRKS | FORM | TEXT_FIELD | ملاحظات | CNTNR_RMRKS |  | – | `(:P212003_ROW_ID IS NULL AND :P212003_INSERT_ALLOWED = 'N') OR (:P212003_ROW_ID IS NOT NULL AND :P212003_UPDATE_ALLOWED = 'N')` | – | VSSL_CNTNRS.CNTNR_RMRKS (CGSO$CHAR_ARB) |
| P212003_EMPTY_BL_SEQ | FORM | DISPLAY_ONLY | مسلسل البوليصة | – |  | – | – | `:P212003_EMPTY_BL_VISIBLE = 'Y'` | VSSL_CNTNRS.EMPTY_BL_SEQ (non-database; BL of an empty container, type 8) |
| P212003_EMPTY_BL_NBR | FORM | DISPLAY_ONLY | الرقم الأصلي | – |  | – | – | `:P212003_EMPTY_BL_VISIBLE = 'Y'` | VSSL_CNTNRS.EMPTY_BL_NBR (non-database) |
| P212003_OPERATION_YARD_IN | FORM | DISPLAY_ONLY | وقت تفريغ الحاوية | OPERATION_YARD_IN |  | – | – | – | VSSL_CNTNRS.OPERATION_YARD_IN (CGSO$GDATE_ARB, Insert / Update Allowed = false) |
| P212003_OPERATION_YARD_OUT | FORM | DISPLAY_ONLY | وقت خروجها من ساحة المشغل | OPERATION_YARD_OUT |  | – | – | – | VSSL_CNTNRS.OPERATION_YARD_OUT (CGSO$GDATE_ARB, Insert / Update Allowed = false) |

Hidden items: `P212003_ROW_ID`, `P212003_HIJRI_DATE_FORMAT`, `P212003_DELETE_CONFIRM`, `P212003_MESSAGE`, `P212003_CHOSEN_FUN`, `P212003_FUNCTION_ITEMS`, `P212003_FUNCTION_ONLY` (default N), `P212003_CURRENT_BL_SEQ`, `P212003_DEST_PORT_CD`, `P212003_CNTNR_STA_CD`, `P212003_MIN_TARE_WGT`, `P212003_INSPECTION_COUNT` (default 0), `P212003_INSERT_ALLOWED`, `P212003_UPDATE_ALLOWED`, `P212003_DELETE_ALLOWED`, `P212003_AGENT_LOCKED`, `P212003_SHPMT_TYPE_LOCKED`, `P212003_STRG_LOC_LOCKED`, `P212003_GOODS_WT_LOCKED`, `P212003_EMPTY_BL_VISIBLE`, `P212003_INSPCT_VISIBLE`, `P212003_INSPCT_LOCKED`.

### Page 212004 (VSSL_BL_ITEMS)

| Item | Region | Type | Label | Column | Required | LOV | Read Only when | Shown when | Source |
|---|---|---|---|---|---|---|---|---|---|
| P212004_PORT_CD | CONTEXT | DISPLAY_ONLY | رمز الجمرك | PORT_CD |  | – | – | – | PORT_CD (not displayed in Forms; copy-value-from VSSL_MFSTS.PORT_CD) |
| P212004_MFST_TYPE | CONTEXT | DISPLAY_ONLY | نوع المانفيست | MFST_TYPE |  | LOV_MFST_TYPES | – | – | MFST_TYPE (copy-value-from VSSL_MFSTS.MFST_TYPE) |
| P212004_MFST_NBR | CONTEXT | DISPLAY_ONLY | رقم المانفيست | MFST_NBR |  | – | – | – | MFST_NBR (copy-value-from VSSL_MFSTS.MFST_NBR) |
| P212004_MFST_DT | CONTEXT | DISPLAY_ONLY | تاريخ المانفيست | MFST_DT |  | – | – | – | MFST_DT (copy-value-from VSSL_MFSTS.MFST_DT, Hijri) |
| P212004_ITEM_BL_SEQ | FORM | DISPLAY_ONLY | مسلسل البوليصة | – |  | – | – | – | VSSL_BL_ITEMS.ITEM_BL_SEQ (non-database CGSO$CHAR_DO; the current BL) |
| P212004_ITEM_BL_NO | FORM | DISPLAY_ONLY | الرقم الأصلي | – |  | – | – | – | VSSL_BL_ITEMS.ITEM_BL_NO (non-database CGSO$CHAR_EN_DO) |
| P212004_ITEM_SEQ | FORM | DISPLAY_ONLY | المسلسل | ITEM_SEQ |  | – | – | – | VSSL_BL_ITEMS.ITEM_SEQ (CGSO$NUMBER, Update Allowed = false; PRE-INSERT MAX + 1 of the BL) |
| P212004_GDS_TYPE_CD | FORM | POPUP_LOV | نوع البضاعة | GDS_TYPE_CD |  | LOV_SEA_GOODS_TYPES | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N')` | – | VSSL_BL_ITEMS.GDS_TYPE_CD (CGSO$NUMBER_MD, default 99; CGFK LOV SEA_GOODS_TYPES) |
| P212004_GDS_TYPE_DESC | FORM | DISPLAY_ONLY | اسم النوع | – |  | – | – | – | VSSL_BL_ITEMS.GDS_TYPE_DESC (non-database; CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT) |
| P212004_ITEM_GDS_DESC | FORM | TEXT_FIELD | الوصف | ITEM_GDS_DESC | Y | – | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N')` | – | VSSL_BL_ITEMS.ITEM_GDS_DESC (CGSO$CHAR_ARB Required; := BL description) |
| P212004_PKG_TYPE_CD | FORM | POPUP_LOV | نوع الطرد | PKG_TYPE_CD |  | LOV_PKG_TYPES | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N') OR NVL(:P212004_MARK_REQUIRED, 'N') = 'Y'` | – | VSSL_BL_ITEMS.PKG_TYPE_CD (CGSO$NUMBER_MD; CGFK LOV PKG_TYPES) |
| P212004_PKG_TYPE_DESC | FORM | DISPLAY_ONLY | اسم الطرد | – |  | – | – | – | VSSL_BL_ITEMS.PKG_TYPE_DESC (non-database; CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_) |
| P212004_ITEM_MARK | FORM | TEXT_FIELD | علامة/شاسيه | ITEM_MARK |  | – | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N')` | – | VSSL_BL_ITEMS.ITEM_MARK (CGSO$CHAR_EN_CAP; required when the goods type needs a mark) |
| P212004_OPERATION_YARD_IN | FORM | DISPLAY_ONLY | وقت تفريغ الصنف | OPERATION_YARD_IN |  | – | – | – | VSSL_BL_ITEMS.OPERATION_YARD_IN (CGSO$GDATE_ARB, Insert / Update Allowed = false) |
| P212004_OPERATION_YARD_OUT | FORM | DISPLAY_ONLY | وقت خروج الحاوية | OPERATION_YARD_OUT |  | – | – | – | VSSL_BL_ITEMS.OPERATION_YARD_OUT (CGSO$GDATE_ARB, Insert / Update Allowed = false) |
| P212004_CNTNR_SEQ | FORM | POPUP_LOV | حاوية | CNTNR_SEQ |  | LOV_VSSL_CNTNRS | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N') OR NVL(:P212004_CNTNR_SEQ_LOCKED, 'N') = 'Y'` | – | VSSL_BL_ITEMS.CNTNR_SEQ (CGSO$NUMBER; not entrable when the BL has no containers) |
| P212004_L_VC_CNTNR_MRK | FORM | TEXT_FIELD | علامة الحاوية | – |  | – | – | – | VSSL_BL_ITEMS.L_VC_CNTNR_MRK (non-database CGSO$CHAR_EN_DO, inherited Enabled = false, never enabled: locked; shown from CNTNR_SEQ - POST-QUERY / CNTNR_SEQ validation; review 2026-12-10) |
| P212004_L_VC_CNTNR_TYPE_CD | FORM | DISPLAY_ONLY | نوعها | – |  | – | – | – | VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD (non-database) |
| P212004_L_CNTT_CNTNR_TYPE | FORM | DISPLAY_ONLY | نوع الحاوية | – |  | – | – | – | VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE (non-database) |
| P212004_REGSTRD_QTY | FORM | NUMBER_FIELD | كمية مسجلة | REGSTRD_QTY |  | – | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N') OR NVL(:P212004_MARK_REQUIRED, 'N') = 'Y'` | – | VSSL_BL_ITEMS.REGSTRD_QTY (CGSO$NUMBER_MD; > 0, no decimals) |
| P212004_ACTL_QTY | FORM | NUMBER_FIELD | كمية فعلية | ACTL_QTY |  | – | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N') OR NVL(:P212004_MARK_REQUIRED, 'N') = 'Y'` | – | VSSL_BL_ITEMS.ACTL_QTY (CGSO$NUMBER_MD; > 0, no decimals) |
| P212004_REGSTRD_WT | FORM | NUMBER_FIELD | وزن مسجل | REGSTRD_WT |  | – | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N')` | – | VSSL_BL_ITEMS.REGSTRD_WT (CGSO$NUMBER_MD, mask FM9999999999990D09999) |
| P212004_ACTL_WGT | FORM | NUMBER_FIELD | الوزن الفعلي | ACTL_WGT |  | – | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N')` | – | VSSL_BL_ITEMS.ACTL_WGT (CGSO$NUMBER_MD; within the BL / container weight) |
| P212004_STRG_LOC_CD | FORM | SELECT_LIST | موقع التخزين | STRG_LOC_CD |  | LOV_STRG_LOC | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N') OR NVL(:P212004_STRG_LOC_LOCKED, 'N') = 'Y'` | `:P212004_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BL_ITEMS.STRG_LOC_CD (CGSO$POP_MD STRG_LOC, default 0; CHK_BL_STRG) |
| P212004_DANGER_STA_CD | FORM | SELECT_LIST | الخطورة | DANGER_STA_CD |  | LOV_DANGER_STATUS | `(:P212004_ROW_ID IS NULL AND :P212004_INSERT_ALLOWED = 'N') OR (:P212004_ROW_ID IS NOT NULL AND :P212004_UPDATE_ALLOWED = 'N')` | `:P212004_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_BL_ITEMS.DANGER_STA_CD (CGSO$POP_MD DANGER_STATUS, default 1) |
| P212004_ITEM_STA_CD | FORM | DISPLAY_ONLY | حالة الصنف | ITEM_STA_CD |  | LOV_BL_ITEM_STATUS | – | – | VSSL_BL_ITEMS.ITEM_STA_CD (List Item CGSO$CHAR_ARB_DO BL_ITEM_STATUS, default 1) |
| P212004_EDI_STA_CD | FORM | DISPLAY_ONLY | تبادل البيانات | EDI_STA_CD |  | LOV_EDI_STAUS_CODES | – | – | VSSL_BL_ITEMS.EDI_STA_CD (CGSO$POP_DO EDI_STAUS_CODES) |
| P212004_SELECTED_CNTNRS | FUNCTION | CHECKBOX | الحاويات | – |  | LOV_MULTI_CNTNRS | `1 = 1` | `:P212004_CHOSEN_FUN = 'CD50_INSRT_CNTNRS_GRP'` | PU CALL_MULTI_CNTNR_LOV (:GLOBAL.SELECTED_CNTNRS) |
| P212004_SH_COUNT | FUNCTION | NUMBER_FIELD | عدد الشاسيهات | – |  | – | `1 = 1` | `:P212004_CHOSEN_FUN = 'CD55_INSRT_CHASIH_GRP'` | VSSL_BL_ITEMS.SH_COUNT (non-database; chassis of the group CD55_INSRT_CHASIH_GRP, ITEM_MARK = #first+step#) |

Hidden items: `P212004_ROW_ID`, `P212004_HIJRI_DATE_FORMAT`, `P212004_DELETE_CONFIRM`, `P212004_MESSAGE`, `P212004_CHOSEN_FUN`, `P212004_FUNCTION_ITEMS`, `P212004_FUNCTION_ONLY` (default N), `P212004_CURRENT_BL_SEQ`, `P212004_BL_SEQ`, `P212004_QTY_BALC`, `P212004_WT_BALC`, `P212004_DEST_PORT_CD`, `P212004_VARIANCE_QTY`, `P212004_VARIANCE_WT`, `P212004_VARIANCE_STA_CD`, `P212004_L_VC_SHPG_AGNT_NBR`, `P212004_ITEM_WT` (default 0), `P212004_MARK_REQUIRED` (default N), `P212004_INSERT_ALLOWED`, `P212004_UPDATE_ALLOWED`, `P212004_DELETE_ALLOWED`, `P212004_CNTNR_SEQ_LOCKED`, `P212004_STRG_LOC_LOCKED`.

### Page 212005 (BL_OWNER)

| Item | Region | Type | Label | Column | Required | LOV | Read Only when | Shown when | Source |
|---|---|---|---|---|---|---|---|---|---|
| P212005_PORT_CD | CONTEXT | DISPLAY_ONLY | رمز الجمرك | PORT_CD |  | – | – | – | PORT_CD (not displayed in Forms; copy-value-from VSSL_MFSTS.PORT_CD) |
| P212005_MFST_TYPE | CONTEXT | DISPLAY_ONLY | نوع المانفيست | MFST_TYPE |  | LOV_MFST_TYPES | – | – | MFST_TYPE (copy-value-from VSSL_MFSTS.MFST_TYPE) |
| P212005_MFST_NBR | CONTEXT | DISPLAY_ONLY | رقم المانفيست | MFST_NBR |  | – | – | – | MFST_NBR (copy-value-from VSSL_MFSTS.MFST_NBR) |
| P212005_MFST_DT | CONTEXT | DISPLAY_ONLY | تاريخ المانفيست | MFST_DT |  | – | – | – | MFST_DT (copy-value-from VSSL_MFSTS.MFST_DT, Hijri) |
| P212005_OWNER_NBR | FORM | DISPLAY_ONLY | رقم المالك | OWNER_NBR |  | – | – | – | BL_OWNER.OWNER_NBR (CGSO$NUMBER_DO; PRE-INSERT below 800 / from 801) |
| P212005_OWNER_NAME | FORM | TEXT_FIELD | اسم المالك | OWNER_NAME |  | – | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.OWNER_NAME (CGSO$CHAR, no prompt in Forms; OWNER_STD_NAME := STR.StrFormat) |
| P212005_OWNER_ENG_NAME | FORM | TEXT_FIELD | اسمه في EDI | OWNER_ENG_NAME |  | – | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.OWNER_ENG_NAME (CGSO$CHAR_EN; := OWNER_NAME when empty) |
| P212005_OWNER_ADRS | FORM | TEXT_FIELD | العنوان | OWNER_ADRS |  | – | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.OWNER_ADRS (CGSO$CHAR) |
| P212005_IMPR_NBR | FORM | POPUP_LOV | المستورد | IMPR_NBR |  | LOV_IMPR | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | `:P212005_MFST_TYPE NOT IN (2, 3, 5)` | BL_OWNER.IMPR_NBR (CGSO$NUMBER; CGFK LOV of the importers; hidden for export - SETUP_MNSFT_TYPE) |
| P212005_ARBC_IMPR_NAME | FORM | DISPLAY_ONLY | اسم المستورد | – |  | – | – | `:P212005_MFST_TYPE NOT IN (2, 3, 5)` | BL_OWNER.ARBC_IMPR_NAME (non-database; CGFK$QRY_BL_OWNER_BO_IMP_FK) |
| P212005_FP_CTRY_CD | FORM | POPUP_LOV | بلد التسليم | FP_CTRY_CD |  | LOV_COUNTRIES | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.FP_CTRY_CD (CGSO$NUMBER; CALL_CTRY_LOV) |
| P212005_CRTY_ARBC_NAME | FORM | DISPLAY_ONLY | اسم الدولة | – |  | – | – | – | BL_OWNER.CRTY_ARBC_NAME (non-database) |
| P212005_FP_PORT_CD | FORM | POPUP_LOV | ميناء التسليم | FP_PORT_CD |  | LOV_OWNER_FRGN_PORTS | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.FP_PORT_CD (CGSO$CHAR_EN_UP; CALL_FRGN_PORTS_LOV of FP_CTRY_CD) |
| P212005_FP_PORT_ENG_NAME | FORM | DISPLAY_ONLY | اسم الميناء | – |  | – | – | – | BL_OWNER.FP_PORT_ENG_NAME (non-database) |
| P212005_CITY_CD | FORM | POPUP_LOV | مدينة العنوان | CITY_CD |  | LOV_OWNER_CITIES | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.CITY_CD (CGSO$NUMBER; CGFK LOV cities of FP_CTRY_CD) |
| P212005_CITY_ARB_NAME | FORM | DISPLAY_ONLY | اسم المدينة | – |  | – | – | – | BL_OWNER.CITY_ARB_NAME (non-database) |
| P212005_TEL_NBR | FORM | TEXT_FIELD | رقم الهاتف | TEL_NBR |  | – | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.TEL_NBR (CGSO$CHAR) |
| P212005_FAX_NBR | FORM | TEXT_FIELD | رقم الفاكس | FAX_NBR |  | – | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.FAX_NBR (CGSO$CHAR) |
| P212005_POB_NBR | FORM | NUMBER_FIELD | صندوق البريد | POB_NBR |  | – | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.POB_NBR (CGSO$NUMBER) |
| P212005_PSTL_NBR | FORM | NUMBER_FIELD | الرمز البريدي | PSTL_NBR |  | – | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.PSTL_NBR (CGSO$NUMBER) |
| P212005_EMAIL_ADDRESS | FORM | TEXT_FIELD | بريد الكتروني | EMAIL_ADDRESS |  | – | `(:P212005_ROW_ID IS NULL AND :P212005_INSERT_ALLOWED = 'N') OR (:P212005_ROW_ID IS NOT NULL AND :P212005_UPDATE_ALLOWED = 'N')` | – | BL_OWNER.EMAIL_ADDRESS (CGSO$CHAR) |

Hidden items: `P212005_ROW_ID`, `P212005_HIJRI_DATE_FORMAT`, `P212005_DELETE_CONFIRM`, `P212005_MESSAGE`, `P212005_CURRENT_BL_SEQ`, `P212005_CTRY_CD`, `P212005_OWNER_STD_NAME`, `P212005_FP_PORT_TYPE_CD`, `P212005_DEST_PORT_CD`, `P212005_BLS_COUNT` (default 0), `P212005_SAVE_CONFIRM`, `P212005_INSERT_ALLOWED`, `P212005_UPDATE_ALLOWED`, `P212005_DELETE_ALLOWED`.

Display Only items that are table columns become readonly Text Fields in the export (`scripts/readonly_text.py`); Number Fields get the class `number_only` except the decimal items BL_TOT_KG_WGT, TONS_QTY, BARRELS_QTY, CNCNTRTN_LVL, ACTL_TARE_WT, GOODS_WT, REGSTRD_WT, ACTL_WGT.

## 5. Buttons

| Page | Button | Action | Condition | Source |
|---|---|---|---|---|
| 2120 | ADD_VSSL_BLS (إضافة بوليصة) | DA `VSSL_BLS CREATE-RECORD` | `:P2120_MFST_TYPE <> 5 AND :P2120_DETAILS_INSERT = 'Y'` | CREATE_RECORD in block VSSL_BLS (tab البوالص) |
| 2120 | ADD_VSSL_CNTNRS (إضافة حاوية) | DA `VSSL_CNTNRS CREATE-RECORD` | `:P2120_MFST_TYPE <> 3 AND (:P2120_FRAME_CNTNRS > 0 OR :P2120_MFST_TYPE = 5) AND :P2120_DETAILS_INSERT = 'Y'` | CREATE_RECORD in block VSSL_CNTNRS |
| 2120 | ADD_VSSL_BL_ITEMS (إضافة صنف للبوليصة المختارة) | DA `VSSL_BL_ITEMS CREATE-RECORD` | `:P2120_MFST_TYPE NOT IN (3, 5) AND :P2120_DETAILS_INSERT = 'Y'` | CREATE_RECORD in block VSSL_BL_ITEMS (items of the current BL) |
| 2120 | ADD_BL_OWNER (إضافة مالك) | DA `BL_OWNER CREATE-RECORD` | `:P2120_MFST_TYPE NOT IN (3, 5) AND :P2120_DETAILS_INSERT = 'Y'` | CREATE_RECORD in block BL_OWNER |
| 212001 | SEARCH / CLEAR | DA refresh / clear | – | search page |
| 212002 | CREATE | Submit CREATE | `ROW_ID IS NULL AND INSERT_ALLOWED = Y` | VSSL_BLS insert |
| 212002 | SAVE | Submit SAVE | `ROW_ID IS NOT NULL AND UPDATE_ALLOWED = Y` | VSSL_BLS update |
| 212002 | DELETE | DA confirm `&P212002_DELETE_CONFIRM.` + Submit DELETE | `ROW_ID IS NOT NULL AND DELETE_ALLOWED = Y` | KEY-DELREC |
| 212002 | CANCEL | DA Cancel Dialog | – | EXIT |
| 212003 | CREATE | Submit CREATE | `ROW_ID IS NULL AND INSERT_ALLOWED = Y` | VSSL_CNTNRS insert |
| 212003 | SAVE | Submit SAVE | `ROW_ID IS NOT NULL AND UPDATE_ALLOWED = Y` | VSSL_CNTNRS update |
| 212003 | DELETE | DA confirm `&P212003_DELETE_CONFIRM.` + Submit DELETE | `ROW_ID IS NOT NULL AND DELETE_ALLOWED = Y` | KEY-DELREC |
| 212003 | CANCEL | DA Cancel Dialog | – | EXIT |
| 212004 | CREATE | Submit CREATE | `ROW_ID IS NULL AND INSERT_ALLOWED = Y` | VSSL_BL_ITEMS insert |
| 212004 | SAVE | Submit SAVE | `ROW_ID IS NOT NULL AND UPDATE_ALLOWED = Y` | VSSL_BL_ITEMS update |
| 212004 | DELETE | DA confirm `&P212004_DELETE_CONFIRM.` + Submit DELETE | `ROW_ID IS NOT NULL AND DELETE_ALLOWED = Y` | KEY-DELREC |
| 212004 | CANCEL | DA Cancel Dialog | – | EXIT |
| 212005 | CREATE | Submit CREATE | `ROW_ID IS NULL AND INSERT_ALLOWED = Y` | BL_OWNER insert |
| 212005 | SAVE | DA confirm 18-283 + Submit | `ROW_ID IS NOT NULL AND UPDATE_ALLOWED = Y` | BL_OWNER update |
| 212005 | DELETE | DA confirm `&P212005_DELETE_CONFIRM.` + Submit DELETE | `ROW_ID IS NOT NULL AND DELETE_ALLOWED = Y` | KEY-DELREC |
| 212005 | CANCEL | DA Cancel Dialog | – | EXIT |

## 6. Shared LOVs (LOV_APX 009)

| LOV | Function call | Columns | Source |
|---|---|---|---|
| LOV_BL_TYPES | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'BL_TYPES')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.VB_TYPE (CG_REF_CODES BL_TYPES) |
| LOV_SHPMT_TYPE | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'SHPMT_TYPE')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.SHPMT_TYPE_CD (CG_REF_CODES SHPMT_TYPE) |
| LOV_OIL_UNLD_STAT | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'OIL_UNLD_STAT')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.OIL_UNLD_PORT_STA (CG_REF_CODES OIL_UNLD_STAT) |
| LOV_YES_NO | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'YES_NO')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.XRAY_PLC_TRANSFER / SUSP_GOV_FLAG (CG_REF_CODES YES_NO) |
| LOV_INSPCT_REASONS | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'INSPCT_REASONS')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.DSP_INSPCT_REASONS / VSSL_CNTNRS.INSPCT_REASONS_CD (CG_REF_CODES INSPCT_REASONS) |
| LOV_STRG_LOC | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'STRG_LOC')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS STRG_LOC_CD of VSSL_BLS / VSSL_CNTNRS / VSSL_BL_ITEMS (CG_REF_CODES STRG_LOC) |
| LOV_PNLTY_STATUS | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'PNLTY_STATUS')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.PNLTY_STA (CG_REF_CODES PNLTY_STATUS) |
| LOV_BL_STAGES | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'BL_STAGES')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.BL_STG_CD (CG_REF_CODES BL_STAGES) |
| LOV_BL_STATUS | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'BL_STATUS')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.BL_STA_CD (CG_REF_CODES BL_STATUS) |
| LOV_CNTNR_SHPMT_TYPE | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'CNTNR_SHPMT_TYPE')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_CNTNRS.SHPMT_TYPE_CD (CG_REF_CODES CNTNR_SHPMT_TYPE) |
| LOV_TABALE_STA | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'TABALE_STA')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_CNTNRS.TABALE_STA_CD (CG_REF_CODES TABALE_STA) |
| LOV_DANGER_STATUS | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'DANGER_STATUS')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BL_ITEMS.DANGER_STA_CD (CG_REF_CODES DANGER_STATUS) |
| LOV_BL_ITEM_STATUS | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'BL_ITEM_STATUS')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BL_ITEMS.ITEM_STA_CD (CG_REF_CODES BL_ITEM_STATUS) |
| LOV_FRAME_AGNTS | `LOV_APX.LOV_FRAME_AGNTS(P_MANIFEST_ITEM => 'P0_PAGE_PK')` | D, AGNT_ARBC_NAME | PU CALL_AGNTS_LOV -> LOV form LOV_FRAME_AGNTS (agents of the frames of the manifest) |
| LOV_BL_OWNERS | `LOV_APX.LOV_BL_OWNERS(P_MANIFEST_ITEM => 'P0_PAGE_PK')` | D, OWNER_NAME, IMPR_NBR | PU SHOW_BL_OWNERS -> LOV form LOV_BL_OWNERS (owners of the manifest) |
| LOV_VSSL_CNTNRS | `LOV_APX.LOV_VSSL_CNTNRS(P_MANIFEST_ITEM => 'P0_PAGE_PK')` | D, CNTNR_MRK, CNTNR_TYPE, SHPG_AGNT_NBR | VSSL_BL_ITEMS.CNTNR_SEQ CGFK$VSSL_BL_ITEMS_CNTNR_SEQ / CALL_MULTI_CNTNR_LOV (containers of the manifest) |
| LOV_OIL_BUYERS | `LOV_APX.LOV_OIL_BUYERS(P_PORT_ITEM => 'P212002_PORT_CD')` | D, BUYER_ARBC_NAME, BUYER_ENG_NAME | VSSL_BLS.BUYER_NBR.KEY-LISTVAL -> LOV form LOV_OIL_BUYERS (P_PORT_CD, P_STATUS 1) |
| LOV_CNTNR_TYPES | `LOV_APX.LOV_CNTNR_TYPES` | D, CNTNR_TYPE, MIN_TARE_WGT | VSSL_CNTNRS.CNTNR_TYPE_CD.KEY-LISTVAL -> LOV form LOV_CNTNR_TYPES |
| LOV_SEA_GOODS_TYPES | `LOV_APX.LOV_SEA_GOODS_TYPES` | D, GDS_TYPE_DESC | VSSL_BL_ITEMS.GDS_TYPE_CD (CGFK$VSSL_BL_ITEMS_GDS_TYPE_CD) |
| LOV_PKG_TYPES | `LOV_APX.LOV_PKG_TYPES` | D, PKG_TYPE_DESC | VSSL_BL_ITEMS.PKG_TYPE_CD (CGFK$VSSL_BL_ITEMS_PKG_TYPE_CD) |
| LOV_BL_FRGN_PORTS | `LOV_APX.SEA_FOREIGN_PORTS(P_COUNTRY_ITEM => 'P212002_CTRY_CD')` | D, PORT_ENG_NAME, PORT_ARBC_NAME, CTRY_CD | VSSL_BLS.FRGN_PORT_CD.KEY-LISTVAL -> PU CALL_FRGN_PORTS_LOV (LOV form LOV_SEA_FRGN_PORTS, country CTRY_CD) |
| LOV_OWNER_FRGN_PORTS | `LOV_APX.SEA_FOREIGN_PORTS(P_COUNTRY_ITEM => 'P212005_FP_CTRY_CD')` | D, PORT_ENG_NAME, PORT_ARBC_NAME, CTRY_CD | BL_OWNER.FP_PORT_CD.KEY-LISTVAL -> PU CALL_FRGN_PORTS_LOV (LOV form LOV_SEA_FRGN_PORTS, country FP_CTRY_CD) |
| LOV_OPEN_MANIFESTS | `LOV_APX.VESSEL_MANIFESTS(P_PORT_ITEM => 'P212002_TARGET_PORT_CD', P_OPEN_ONLY => 'Y', P_MFST_TYPE_ITEM => 'P212002_TARGET_MFST_TYPE')` | D, MFST_NBR, MFST_DT, SHIP_CD, VSSL_ARBC_NAME, VYG_NBR | PU CALL_VSSL_MNFST_LOV(port, type, 1) -> LOV form LOV_VSSL_MFSTS P_OPEN_ONLY (TRNFR_BL_TO_ANTHR_MFST, RE_EXPORT_BILL) |
| LOV_MULTI_CNTNRS | `LOV_APX.LOV_MULTI_CNTNRS(P_MANIFEST_ITEM => 'P0_PAGE_PK', P_BL_SEQ_ITEM => 'P212004_CURRENT_BL_SEQ', P_ITEM_WT_ITEM => 'P212004_ACTL_WGT')` | D, R | PU CALL_MULTI_CNTNR_LOV -> LOV form LOV_MULTI_CNTNRS (CD50_INSRT_CNTNRS_GRP; Checkbox Group) |
| LOV_MULTI_BL_ITEMS | `LOV_APX.LOV_MULTI_BL_ITEMS(P_MANIFEST_ITEM => 'P0_PAGE_PK', P_BL_SEQ_ITEM => 'P212002_BL_SEQ')` | D, R | PU CALL_MULTI_BL_ITEMS_LOV -> LOV form LOV_MULTI_BL_ITEMS (BL_DECOMP / BL_PARTATIONS; Checkbox Group) |
| LOV_OWNER_CITIES | `LOV_APX.CITIES(P_COUNTRY_ITEM => 'P212005_FP_CTRY_CD')` | D, CITY_ARB_NAME | BL_OWNER.CITY_CD.KEY-LISTVAL (CGFK$BL_OWNER_CITY_CD, cities of FP_CTRY_CD) |
| LOV_ENDORSEMENT_STATS | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'ENDORSEMENT_STATS')` | D, R | CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.ENDORSEMENT (CG_REF_CODES ENDORSEMENT_STATS, Forms v19) |

Reused: LOV_SD_PORTS, LOV_COUNTRIES, LOV_IMPR, LOV_PORT_CONTRACTORS, LOV_MFST_TYPES, LOV_MFST_STATUS, LOV_EDI_STAUS_CODES.

## 7. Validations

| Page | Validation | Item | Code | Condition | Source |
|---|---|---|---|---|---|
| 212002 | VSSL_BLS WHEN-VALIDATE-RECORD | – | `RETURN SPSS2120.VSSL_BLS_RECORD_VALIDATION(P_MFST_TYPE => :P212002_MFST_TYPE, P_SHPMT_TYPE_CD => :P212002_SHPMT_TYPE_CD, P_BL_CNTNRS_QTY => :P212002_BL_CNTNRS_QTY, P_BL_TOT_ITEMS => :P212002_BL_TOT_ITEMS, P_BL_UNLD_DT => :P212002_BL_UNLD_DT, P_DLVRY_PORT_CD => :P212002_DLVRY_PORT_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.WHEN-VALIDATE-RECORD + DLVRY_PORT_CD check constraint |
| 212002 | BL_SEQ VALIDATION | BL_SEQ | `RETURN SPSS2120.BL_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, V_USR_TYPE => :V_USR_TYPE, P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR);` | `:REQUEST = 'CREATE'` | VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM (new BL: CHECK_BL_AGNT) |
| 212002 | BL_NBR VALIDATION | BL_NBR | `RETURN SPSS2120.BL_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212002_ROW_ID, P_BL_NBR => :P212002_BL_NBR);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.BL_NBR.WHEN-VALIDATE-ITEM |
| 212002 | VSSL_BLS SHPG_AGNT_NBR VALIDATION | SHPG_AGNT_NBR | `RETURN SPSS2120.BLS_SHPG_AGNT_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212002_ROW_ID, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM |
| 212002 | VSSL_BLS SHPMT_TYPE_CD VALIDATION | SHPMT_TYPE_CD | `RETURN SPSS2120.BLS_SHPMT_TYPE_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_SHPMT_TYPE_CD => :P212002_SHPMT_TYPE_CD, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.SHPMT_TYPE_CD.WHEN-VALIDATE-ITEM |
| 212002 | OWNER_NBR VALIDATION | OWNER_NBR | `RETURN SPSS2120.OWNER_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_OWNER_NBR => :P212002_OWNER_NBR);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.OWNER_NBR.WHEN-VALIDATE-ITEM |
| 212002 | VSSL_BLS IMPR_NBR VALIDATION | IMPR_NBR | `RETURN SPSS2120.BLS_IMPR_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_IMPR_NBR => :P212002_IMPR_NBR);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.IMPR_NBR.WHEN-VALIDATE-ITEM |
| 212002 | FRGN_PORT_CD VALIDATION | FRGN_PORT_CD | `RETURN SPSS2120.FRGN_PORT_CD_VALIDATION(P_CTRY_CD => :P212002_CTRY_CD, P_FRGN_PORT_CD => :P212002_FRGN_PORT_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.FRGN_PORT_CD.WHEN-VALIDATE-ITEM |
| 212002 | BL_TOT_KG_WGT VALIDATION | BL_TOT_KG_WGT | `RETURN SPSS2120.BL_TOT_KG_WGT_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_BL_TOT_KG_WGT => :P212002_BL_TOT_KG_WGT);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.BL_TOT_KG_WGT.WHEN-VALIDATE-ITEM |
| 212002 | BL_TOT_ITEMS VALIDATION | BL_TOT_ITEMS | `RETURN SPSS2120.BL_TOT_ITEMS_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_BL_TOT_ITEMS => :P212002_BL_TOT_ITEMS);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.BL_TOT_ITEMS.WHEN-VALIDATE-ITEM |
| 212002 | BL_CNTNRS_QTY VALIDATION | BL_CNTNRS_QTY | `RETURN SPSS2120.BL_CNTNRS_QTY_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_BL_CNTNRS_QTY => :P212002_BL_CNTNRS_QTY);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.BL_CNTNRS_QTY.WHEN-VALIDATE-ITEM |
| 212002 | VSSL_BLS STRG_LOC_CD VALIDATION | STRG_LOC_CD | `RETURN SPSS2120.BLS_STRG_LOC_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_STRG_LOC_CD => :P212002_STRG_LOC_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.STRG_LOC_CD.WHEN-VALIDATE-ITEM |
| 212002 | VSSL_BLS CTRY_CD VALIDATION | CTRY_CD | `RETURN SPSS2120.BLS_CTRY_CD_VALIDATION(P_CTRY_CD => :P212002_CTRY_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.CTRY_CD.WHEN-VALIDATE-ITEM |
| 212002 | DLVRY_PORT_CD VALIDATION | DLVRY_PORT_CD | `RETURN SPSS2120.DLVRY_PORT_CD_VALIDATION(P_DLVRY_PORT_CD => :P212002_DLVRY_PORT_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.DLVRY_PORT_CD.WHEN-VALIDATE-ITEM |
| 212002 | PORT_CNTRCTR_CD VALIDATION | PORT_CNTRCTR_CD | `RETURN SPSS2120.PORT_CNTRCTR_CD_VALIDATION(P_PORT_CNTRCTR_CD => :P212002_PORT_CNTRCTR_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM |
| 212002 | BUYER_NBR VALIDATION | BUYER_NBR | `RETURN SPSS2120.BUYER_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BUYER_NBR => :P212002_BUYER_NBR);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.BUYER_NBR.WHEN-VALIDATE-ITEM |
| 212002 | TONS_QTY VALIDATION | TONS_QTY | `RETURN SPSS2120.TONS_QTY_VALIDATION(P_MFST_TYPE => :P212002_MFST_TYPE, P_TONS_QTY => :P212002_TONS_QTY);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BLS.TONS_QTY.WHEN-VALIDATE-ITEM |
| 212002 | BL_UNLD_DT VALIDATION | BL_UNLD_DT | `RETURN SPSS2120.BL_UNLD_DT_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_UNLD_DT => :P212002_BL_UNLD_DT, P_CHOSEN_FUN => :P212002_CHOSEN_FUN);` | `:REQUEST IN ('CREATE', 'SAVE') AND :P212002_CHOSEN_FUN IN ('SUP_CHNG_BL_UNLD_DT', 'CD40_CRCT_BL_UNLD_DT')` | VSSL_BLS.BL_UNLD_DT.WHEN-VALIDATE-ITEM (the item is open for SUP_CHNG_BL_UNLD_DT / CD40_CRCT_BL_UNLD_DT) |
| 212003 | VSSL_CNTNRS WHEN-VALIDATE-RECORD | STRG_LOC_CD | `RETURN SPSS2120.CNTNRS_RECORD_VALIDATION(P_SHPMT_TYPE_CD => :P212003_SHPMT_TYPE_CD, P_STRG_LOC_CD => :P212003_STRG_LOC_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_CNTNRS.WHEN-VALIDATE-RECORD + STRG_LOC_CD.WHEN-VALIDATE-ITEM |
| 212003 | CNTNR_SEQ VALIDATION | CNTNR_SEQ | `RETURN SPSS2120.CNTNR_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, V_USR_TYPE => :V_USR_TYPE, P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR);` | `:REQUEST = 'CREATE'` | VSSL_CNTNRS.CNTNR_SEQ.WHEN-VALIDATE-ITEM (new container: CHECK_CNTNR_AGNT) |
| 212003 | VSSL_CNTNRS SHPG_AGNT_NBR VALIDATION | SHPG_AGNT_NBR | `RETURN SPSS2120.CNTNRS_AGNT_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212003_ROW_ID, P_SHPG_AGNT_NBR => :P212003_SHPG_AGNT_NBR);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_CNTNRS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM |
| 212003 | CNTNR_MRK VALIDATION | CNTNR_MRK | `RETURN SPSS2120.CNTNR_MRK_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212003_ROW_ID, P_CNTNR_MRK => :P212003_CNTNR_MRK);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_CNTNRS.CNTNR_MRK.WHEN-VALIDATE-ITEM |
| 212003 | CNTNR_TYPE_CD VALIDATION | CNTNR_TYPE_CD | `RETURN SPSS2120.CNTNR_TYPE_CD_VALIDATION(P_CNTNR_TYPE_CD => :P212003_CNTNR_TYPE_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_CNTNRS.CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM |
| 212003 | ACTL_TARE_WT VALIDATION | ACTL_TARE_WT | `RETURN SPSS2120.ACTL_TARE_WT_VALIDATION(P_CNTNR_TYPE_CD => :P212003_CNTNR_TYPE_CD, P_ACTL_TARE_WT => :P212003_ACTL_TARE_WT);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_CNTNRS.ACTL_TARE_WT.WHEN-VALIDATE-ITEM |
| 212003 | GOODS_WT VALIDATION | GOODS_WT | `RETURN SPSS2120.GOODS_WT_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_SEQ => :P212003_CNTNR_SEQ, P_SHPMT_TYPE_CD => :P212003_SHPMT_TYPE_CD, P_GOODS_WT => :P212003_GOODS_WT);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_CNTNRS.GOODS_WT.WHEN-VALIDATE-ITEM |
| 212004 | ITEM_SEQ VALIDATION | ITEM_SEQ | `RETURN SPSS2120.ITEM_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ);` | `:REQUEST = 'CREATE'` | VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM (new item: more than BL_TOT_ITEMS -> 18-900) |
| 212004 | GDS_TYPE_CD VALIDATION | GDS_TYPE_CD | `RETURN SPSS2120.GDS_TYPE_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_GDS_TYPE_CD => :P212004_GDS_TYPE_CD, P_ITEM_MARK => :P212004_ITEM_MARK);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BL_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM / ITEM_MARK.WHEN-VALIDATE-ITEM (18-891) |
| 212004 | ITEM_MARK REQUIRED | ITEM_MARK | `RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P212004_ITEM_MARK, ITEM_LABEL => 'علامة/شاسيه');` | `:REQUEST IN ('CREATE', 'SAVE') AND :P212004_MARK_REQUIRED = 'Y'` | VSSL_BL_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM SET_ITEM_PROPERTY(ITEM_MARK, REQUIRED, TRUE) |
| 212004 | PKG_TYPE_CD VALIDATION | PKG_TYPE_CD | `RETURN SPSS2120.PKG_TYPE_CD_VALIDATION(P_PKG_TYPE_CD => :P212004_PKG_TYPE_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BL_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM |
| 212004 | VSSL_BL_ITEMS CNTNR_SEQ VALIDATION | CNTNR_SEQ | `RETURN SPSS2120.ITEMS_CNTNR_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_CNTNR_SEQ => :P212004_CNTNR_SEQ);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BL_ITEMS.CNTNR_SEQ.WHEN-VALIDATE-ITEM |
| 212004 | REGSTRD_QTY VALIDATION | REGSTRD_QTY | `RETURN SPSS2120.REGSTRD_QTY_VALIDATION(P_REGSTRD_QTY => :P212004_REGSTRD_QTY);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BL_ITEMS.REGSTRD_QTY.WHEN-VALIDATE-ITEM |
| 212004 | ACTL_QTY VALIDATION | ACTL_QTY | `RETURN SPSS2120.ACTL_QTY_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_ACTL_QTY => :P212004_ACTL_QTY);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BL_ITEMS.ACTL_QTY.WHEN-VALIDATE-ITEM |
| 212004 | REGSTRD_WT VALIDATION | REGSTRD_WT | `RETURN SPSS2120.REGSTRD_WT_VALIDATION(P_REGSTRD_WT => :P212004_REGSTRD_WT);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BL_ITEMS.REGSTRD_WT.WHEN-VALIDATE-ITEM |
| 212004 | ACTL_WGT VALIDATION | ACTL_WGT | `RETURN SPSS2120.ACTL_WGT_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_CNTNR_SEQ => :P212004_CNTNR_SEQ, P_ACTL_WGT => :P212004_ACTL_WGT, P_ITEM_WT => :P212004_ITEM_WT);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BL_ITEMS.ACTL_WGT.WHEN-VALIDATE-ITEM |
| 212004 | VSSL_BL_ITEMS STRG_LOC_CD VALIDATION | STRG_LOC_CD | `RETURN SPSS2120.ITEMS_STRG_LOC_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_STRG_LOC_CD => :P212004_STRG_LOC_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_BL_ITEMS.STRG_LOC_CD.WHEN-VALIDATE-ITEM -> CHK_BL_STRG |
| 212005 | FP_CTRY_CD VALIDATION | FP_CTRY_CD | `RETURN SPSS2120.FP_CTRY_CD_VALIDATION(P_FP_CTRY_CD => :P212005_FP_CTRY_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | BL_OWNER.FP_CTRY_CD.WHEN-VALIDATE-ITEM |
| 212005 | FP_PORT_CD VALIDATION | FP_PORT_CD | `RETURN SPSS2120.FP_PORT_CD_VALIDATION(P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_FP_PORT_CD => :P212005_FP_PORT_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | BL_OWNER.FP_PORT_CD.WHEN-VALIDATE-ITEM |
| 212005 | CITY_CD VALIDATION | CITY_CD | `RETURN SPSS2120.CITY_CD_VALIDATION(P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_CITY_CD => :P212005_CITY_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | BL_OWNER.CITY_CD.WHEN-VALIDATE-ITEM |

## 8. Processes

| Page | Point | Seq | Process | Code | Condition | Source |
|---|---|---|---|---|---|---|
| 2120 | BEFORE_HEADER | 15 | PARAMETERS ENTRY | `SPSS2120.PARAMETERS_ENTRY(P_MFST_PORT_CD => :P_MFST_PORT_CD, P_MFST_NBR => :P_MFST_NBR, P_MFST_DT => :P_MFST_DT, P_MFST_STAT => :P_MFST_STAT, APP_P_MFST_TYPE => :P_MFST_TYPE, P_MOSAFANEH => :P_MOSAFANEH, V_USR_TYPE => :V_USR_TYPE, P_PAGE_PK => :P0_PAGE_PK);` | `:P_MFST_NBR IS NOT NULL` | FORM.WHEN-NEW-FORM-INSTANCE: manifest of the caller (P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT; P_MFST_STAT <= 1 -> 18-810) |
| 2120 | BEFORE_HEADER | 20 | P0_PAGE_PK CHECK | `SPSS2120.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK, APP_P_MFST_TYPE => :P_MFST_TYPE, P_MOSAFANEH => :P_MOSAFANEH, V_USR_TYPE => :V_USR_TYPE);` | – | f345 key (ROWID of VSSL_MFSTS, URL-safe from page 212001; block WHERE MFST_TYPE, MFST_STG_CD <> 1, P_MOSAFANEH) |
| 2120 | BEFORE_HEADER | 30 | WHEN-NEW-FORM-INSTANCE | `SPSS2120.WHEN_NEW_FORM_INSTANCE(V_USR_TYPE => :V_USR_TYPE, P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR);` | – | FORM.WHEN-NEW-FORM-INSTANCE (agent user 18-70) + INIT_FORM |
| 2120 | BEFORE_HEADER | 40 | PARAMETERS | `:P2120_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P2120_MODULE_ID, FORM_NAME => 'SPSS2120');` | – | f345 module id of the Page Functions list |
| 2120 | BEFORE_HEADER | 70 | P0_PAGE_PK | `:P2120_ROW_ID := :P0_PAGE_PK;` | – | f345 (key = ROWID) |
| 2120 | BEFORE_HEADER | 80 | Initialize form | – | – | block VSSL_MFSTS fetch (query only) |
| 2120 | BEFORE_HEADER | 82 | POST-QUERY | `SPSS2120.POST_QUERY(P_PORT_CD => :P2120_PORT_CD, P_MFST_TYPE => :P2120_MFST_TYPE, P_MFST_NBR => :P2120_MFST_NBR, P_MFST_DT => :P2120_MFST_DT, P_SHIP_CD => :P2120_SHIP_CD, P_SHPG_AGNT_NBR => :P2120_SHPG_AGNT_NBR, P_PORT_NAME => :P2120_PORT_NAME, P_AGNT_ARBC_NAME => :P2120_AGNT_ARBC_NAME, P_L_SHP_VSSL_ARBC_NAME => :P2120_L_SHP_VSSL_ARBC_NAME, P_L_SHP_NTLY_CTRY_CD => :P2120_L_SHP_NTLY_CTRY_CD, P_FRAME_CNTNRS => :P2120_FRAME_CNTNRS);` | `:P2120_ROW_ID IS NOT NULL` | VSSL_MFSTS.POST-QUERY + PRE-RECORD CHECK_MFST_CNTNRS |
| 2120 | BEFORE_HEADER | 84 | WHEN-CREATE-RECORD | `SPSS2120.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, APP_P_MFST_TYPE => :P_MFST_TYPE, P_PORT_CD => :P2120_PORT_CD, P_PORT_NAME => :P2120_PORT_NAME, P_MFST_TYPE => :P2120_MFST_TYPE);` | `:P2120_ROW_ID IS NULL` | VSSL_MFSTS.WHEN-CREATE-RECORD -> INIT_REC |
| 2120 | BEFORE_HEADER | 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P2120_MODULE_ID, P_HERO_TITLE => :P2120_HERO_TITLE, DEFAULT_TITLE => 'تفاصيل المانفيست');` | – | f345 hero title (module title) |
| 2120 | AFTER_SUBMIT | 5 | EXECUTE-QUERY | `:P0_PAGE_PK := SPSS2120.PRE_QUERY(P_PORT_CD => :P2120_PORT_CD, P_MFST_TYPE => :P2120_MFST_TYPE, P_MFST_NBR => :P2120_MFST_NBR, P_MOSAFANEH => :P_MOSAFANEH, V_USR_TYPE => :V_USR_TYPE); :P2120_BL_SEQ := NULL;` | `:REQUEST = 'EXECUTE_QUERY'` | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (EXECUTE_QUERY of the manifest) |
| 2120 | AFTER_SUBMIT | 30 | PRE-DELETE | `SPSS2120.PRE_DELETE;` | `:REQUEST = 'DELETE'` | block VSSL_MFSTS Delete Allowed = false (page 0 DELETE) |
| 2120 | AFTER_SUBMIT | 7 | EXECUTE-FUNCTION | `SPSS2120.EXEC_FUNS(FUNCTION_CODE => :P2120_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_MESSAGE => :P2120_FUNCTION_MESSAGE);` | `:REQUEST = 'EXECUTE_FUNCTION'` | PU EXEC_FUNS (data functions; TMPLT EXECUTE_FUNCTION of the Page Functions list) |
| 212001 | BEFORE_HEADER | – | CLEAR SEARCH | Clear Session State | – | standard 3b |
| 212002 | BEFORE_HEADER | 5 | ROW_ID FROM URL | `:P212002_ROW_ID := FORMS_APX.ROWID_FROM_URL(:P212002_ROW_ID);` | `:P212002_ROW_ID IS NOT NULL` | URL-safe ROWID of the grid link (TRANSLATE +/ -> -_, memory rule ROWID links) |
| 212002 | BEFORE_HEADER | 20 | Initialize form | `NATIVE_FORM_INIT` | – | fetch of the row |
| 212002 | BEFORE_HEADER | 30 | VSSL_BLS POST-QUERY | `SPSS2120.VSSL_BLS_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_CURR_PORT_CD => :P_CURR_PORT_CD, P_BL_SEQ => :P212002_BL_SEQ, P_OWNER_NBR => :P212002_OWNER_NBR, P_STRG_LOC_CD => :P212002_STRG_LOC_CD, P_ENDORSEMENT => :P212002_ENDORSEMENT, P_PORT_CNTRCTR_CD => :P212002_PORT_CNTRCTR_CD, P_BL_STA_CD => :P212002_BL_STA_CD, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR, P_DLVRY_PORT_CD => :P212002_DLVRY_PORT_CD, P_BUYER_NBR => :P212002_BUYER_NBR, P_CTRY_CD => :P212002_CTRY_CD, P_FRGN_PORT_CD => :P212002_FRGN_PORT_CD, P_DCLTN_ISN => :P212002_DCLTN_ISN, P_STATS_DCLTN_ISN => :P212002_STATS_DCLTN_ISN, P_OWNR_NM => :P212002_OWNR_NM, P_IMPR_NBR => :P212002_IMPR_NBR, P_SUSP_GOV_FLAG => :P212002_SUSP_GOV_FLAG, P_BILL_TYPE => :P212002_BILL_TYPE, P_DCLTN_STAT_TYPE => :P212002_DCLTN_STAT_TYPE, P_DCLTN_NBR => :P212002_DCLTN_NBR, P_DCLTN_DT => :P212002_DCLTN_DT, P_DO_NO => :P212002_DO_NO, P_DO_DATE => :P212002_DO_DATE, P_DLVRY_PORT_LABEL => :P212002_DLVRY_PORT_LABEL, P_ENDORSEMENT_LOCKED => :P212002_ENDORSEMENT_LOCKED, P_PC_PORT_CNTRCTR_ANAME => :P212002_PC_PORT_CNTRCTR_ANAME, P_APP_NBR => :P212002_APP_NBR, P_APP_DT => :P212002_APP_DT, P_APP_NBR_LABEL => :P212002_APP_NBR_LABEL, P_APP_DT_LABEL => :P212002_APP_DT_LABEL, P_AGNT_ARBC_NAME => :P212002_AGNT_ARBC_NAME, P_PORT_NAME => :P212002_PORT_NAME, P_BUYER_ARBC_NAME => :P212002_BUYER_ARBC_NAME, P_BUYER_ENG_NAME => :P212002_BUYER_ENG_NAME, P_CRTY_ARBC_NAME => :P212002_CRTY_ARBC_NAME, P_PORT_ENG_NAME => :P212002_PORT_ENG_NAME, P_DCLTN_STA_DESC => :P212002_DCLTN_STA_DESC);` | `:P212002_ROW_ID IS NOT NULL` | VSSL_BLS.POST-QUERY |
| 212002 | BEFORE_HEADER | 40 | MANIFEST CONTEXT | `SPSS2120.MANIFEST_CONTEXT(P_PAGE_PK => :P0_PAGE_PK, P_PORT_CD => :P212002_PORT_CD, P_MFST_TYPE => :P212002_MFST_TYPE, P_MFST_NBR => :P212002_MFST_NBR, P_MFST_DT => :P212002_MFST_DT);` | `:P212002_ROW_ID IS NULL` | copy-value-from VSSL_MFSTS.PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT of a new detail row |
| 212002 | BEFORE_HEADER | 50 | VSSL_BLS WHEN-CREATE-RECORD | `SPSS2120.VSSL_BLS_WHEN_CREATE_RECORD(P_PAGE_PK => :P0_PAGE_PK, P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR, P_AGNT_ARBC_NAME => :P212002_AGNT_ARBC_NAME, P_BL_UNLD_DT => :P212002_BL_UNLD_DT, P_DLVRY_PORT_CD => :P212002_DLVRY_PORT_CD, P_PORT_NAME => :P212002_PORT_NAME, P_BL_SHPMT_GNRL_DESC => :P212002_BL_SHPMT_GNRL_DESC, P_VB_TYPE => :P212002_VB_TYPE, P_STRG_LOC_CD => :P212002_STRG_LOC_CD, P_SHPMT_TYPE_CD => :P212002_SHPMT_TYPE_CD);` | `:P212002_ROW_ID IS NULL` | VSSL_BLS.WHEN-CREATE-RECORD |
| 212002 | BEFORE_HEADER | 60 | VSSL_BLS WHEN-NEW-RECORD-INSTANCE | `SPSS2120.VSSL_BLS_NEW_RECORD_INSTANCE(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_BL_STG_CD => :P212002_BL_STG_CD, P_BL_STA_CD => :P212002_BL_STA_CD, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR, P_SHPMT_TYPE_CD => :P212002_SHPMT_TYPE_CD, P_BL_TOT_ITEMS => :P212002_BL_TOT_ITEMS, P_DCLTN_ISN => :P212002_DCLTN_ISN, P_STATS_DCLTN_ISN => :P212002_STATS_DCLTN_ISN, P_BL_RMRKS => :P212002_BL_RMRKS, P_STRG_LOC_CD => :P212002_STRG_LOC_CD, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_JOB_ID => :P_JOB_ID, P_MOSAFANEH => :P_MOSAFANEH, P_INSERT_ALLOWED => :P212002_INSERT_ALLOWED, P_UPDATE_ALLOWED => :P212002_UPDATE_ALLOWED, P_DELETE_ALLOWED => :P212002_DELETE_ALLOWED, P_AGENT_LOCKED => :P212002_AGENT_LOCKED, P_SHPMT_TYPE_LOCKED => :P212002_SHPMT_TYPE_LOCKED, P_PNLTY_STA_LOCKED => :P212002_PNLTY_STA_LOCKED, P_DECOMP_VISIBLE => :P212002_DECOMP_VISIBLE, P_RMRKS_LOCKED => :P212002_RMRKS_LOCKED, P_DCLTN_STA_VISIBLE => :P212002_DCLTN_STA_VISIBLE, P_XRAY_VISIBLE => :P212002_XRAY_VISIBLE, P_XRAY_LOCKED => :P212002_XRAY_LOCKED, P_EDI_STA_CD => :P212002_EDI_STA_CD, P_DLVY_EDI_PENDING => :P212002_DLVY_EDI_PENDING, P_SRCE_SITE => :P212002_SRCE_SITE, P_OLD_STRG_LOC_CD => :P212002_OLD_STRG_LOC_CD);` | – | VSSL_BLS.WHEN-NEW-RECORD-INSTANCE (block / item rules) |
| 212002 | BEFORE_HEADER | 65 | FUNCTION MODE | `SPSS2120.FUNCTION_MODE(P_BLOCK => 'VSSL_BLS', P_CHOSEN_FUN => :P212002_CHOSEN_FUN, P_INSERT_ALLOWED => :P212002_INSERT_ALLOWED, P_UPDATE_ALLOWED => :P212002_UPDATE_ALLOWED, P_DELETE_ALLOWED => :P212002_DELETE_ALLOWED, P_FUNCTION_ITEMS => :P212002_FUNCTION_ITEMS, P_FUNCTION_ONLY => :P212002_FUNCTION_ONLY);` | `:P212002_CHOSEN_FUN IS NOT NULL` | WHEN-NEW-RECORD-INSTANCE CHOSEN_FUN branches (CHANGE_BLOCK_ITEMS_PROPS, :GLOBAL.BL_UNLD_DT / CRRCT_CNTNR) |
| 212002 | BEFORE_HEADER | 66 | TARGET MANIFEST | `:P212002_TARGET_PORT_CD := CASE WHEN :P212002_CHOSEN_FUN = 'RE_EXPORT_PAYMENT' THEN :P_CURR_PORT_CD ELSE :P212002_PORT_CD END; :P212002_TARGET_MFST_TYPE := CASE WHEN :P212002_CHOSEN_FUN = 'RE_EXPORT_PAYMENT' THEN 2 ELSE :P212002_MFST_TYPE END;` | `:P212002_CHOSEN_FUN IN ('TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT')` | CALL_VSSL_MNFST_LOV(:VSSL_BLS.PORT_CD, :VSSL_BLS.MFST_TYPE, 1) / RE_EXPORT_BILL (P_CURR_PORT_CD, 2, 1) |
| 212002 | BEFORE_HEADER | 67 | DECOMP START | `SPSS2120.DECOMP_START(P_DECOMP_STEP => :P212002_DECOMP_STEP);` | `:P212002_CHOSEN_FUN = 'BL_DECOMP' AND :P212002_DECOMP_STEP IS NULL` | PU BL_PARTATIONS (start of the loop: :GLOBAL.SELECTED_ITEMS empty) |
| 212002 | BEFORE_HEADER | 68 | ITEMS DESC CONFIRM | `:P212002_ITEMS_DESC_CONFIRM := FORMS_APX.ARABIC_MESSAGE(18, 279);` | `:P212002_CHOSEN_FUN = 'SUP_CHNG_BL_SHPMT_GNRL_DESC'` | VSSL_BLS.PRE-UPDATE SUP_CHNG_BL_SHPMT_GNRL_DESC: STR.DISPARBMSG(18,279,CONFIRM) text |
| 212002 | BEFORE_HEADER | 70 | LABELS | `:P212002_CTRY_LABEL := CASE WHEN :P212002_MFST_TYPE IN (2, 3, 5) THEN 'بـــلد التفريغ' ELSE 'بـــلد الشـحن' END; :P212002_FRGN_PORT_LABEL := CASE WHEN :P212002_MFST_TYPE IN (2, 3, 5) THEN 'ميناء التفريغ' ELSE 'ميناء الشحن' END; :P212002_DLVRY_PORT_LABEL := NVL(:P212002_DLVRY_PORT_LABEL, CASE WHEN :P212002_MFST_TYPE = 4 THEN 'جمرك المسافنة' ELSE 'جمرك التسليم' END);` | – | SETUP_MNSFT_TYPE SET_ITEM_PROPERTY PROMPT_TEXT (CTRY_CD, FRGN_PORT_CD, DLVRY_PORT_CD) |
| 212002 | BEFORE_HEADER | 80 | MESSAGE 18-885 | `:P212002_MSG_885 := FORMS_APX.ARABIC_MESSAGE(18, 885);` | `:P212002_MFST_TYPE = 3` | VSSL_BLS.BARRELS_QTY.WHEN-VALIDATE-ITEM STR.DISPARBMSG(18,885,ERROR) text (CIC_AMSG table) |
| 212002 | AFTER_HEADER | 10 | G_LAST_PAGE KEEP | `:G_LAST_PAGE := 2120;` | – | f345 reset |
| 212002 | AFTER_SUBMIT | 10 | VSSL_BLS PRE-INSERT | `SPSS2120.VSSL_BLS_PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR, P_PNLTY_STA => :P212002_PNLTY_STA, P_PORT_CNTRCTR_CD => :P212002_PORT_CNTRCTR_CD, P_OWNR_NM => :P212002_OWNR_NM, P_IMPR_NBR => :P212002_IMPR_NBR, P_STRG_LOC_CD => :P212002_STRG_LOC_CD, P_BL_NBR => :P212002_BL_NBR, P_BL_SEQ => :P212002_BL_SEQ, P_OWNER_NBR => :P212002_OWNER_NBR, P_DEST_PORT_CD => :P212002_DEST_PORT_CD, P_FRGN_PORT_TYPE_CD => :P212002_FRGN_PORT_TYPE_CD, P_SHPMT_TYPE_CD => :P212002_SHPMT_TYPE_CD, P_BL_STA_CD => :P212002_BL_STA_CD, P_MESSAGE => :P212002_MESSAGE, P_PORT_TYPE => :P_PORT_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:REQUEST = 'CREATE'` | VSSL_BLS.PRE-INSERT (+ PNLTY_STA.WHEN-VALIDATE-ITEM) |
| 212002 | AFTER_SUBMIT | 15 | BLS FUNCTION | `SPSS2120.BLS_FUNCTION(FUNCTION_CODE => :REQUEST, P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_XRAY_PLC_TRANSFER => :P212002_XRAY_PLC_TRANSFER, P_DSP_INSPCT_REASONS => :P212002_DSP_INSPCT_REASONS, P_BILL_INSPCT_REASONS => :P212002_BILL_INSPCT_REASONS, P_TARGET_MFST => :P212002_TARGET_MFST, P_MOSAFANEH => :P_MOSAFANEH, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_MESSAGE => :P212002_MESSAGE);` | `:REQUEST IN ('CD_04453', 'TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT')` | EXEC_FUN_CD_04453 / TRNFR_BL_TO_ANTHR_MFST / RE_EXPORT_BILL (functions of the dialog) |
| 212002 | AFTER_SUBMIT | 16 | DECOMP NEXT | `SPSS2120.DECOMP_NEXT(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_DECOMP_BLS => :P212002_DECOMP_BLS, P_APP_NBR => :P212002_APP_NBR, P_DECOMP_ITEMS => :P212002_DECOMP_ITEMS, P_DECOMP_STEP => :P212002_DECOMP_STEP, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_DONE => :P212002_DECOMP_DONE, P_MESSAGE => :P212002_MESSAGE);` | `:REQUEST = 'DECOMP_NEXT'` | PU BL_PARTATIONS (CALL_MULTI_BL_ITEMS_LOV round, split after the last round) |
| 212002 | AFTER_SUBMIT | 20 | VSSL_BLS PRE-UPDATE | `SPSS2120.VSSL_BLS_PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212002_ROW_ID, P_BL_SEQ => :P212002_BL_SEQ, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR, P_PNLTY_STA => :P212002_PNLTY_STA, P_PORT_CNTRCTR_CD => :P212002_PORT_CNTRCTR_CD, P_STRG_LOC_CD => :P212002_STRG_LOC_CD, P_OWNR_NM => :P212002_OWNR_NM, P_IMPR_NBR => :P212002_IMPR_NBR, P_OWNER_NBR => :P212002_OWNER_NBR, P_BL_STA_CD => :P212002_BL_STA_CD, P_MESSAGE => :P212002_MESSAGE, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_BL_SHPMT_GNRL_DESC => :P212002_BL_SHPMT_GNRL_DESC, P_CHOSEN_FUN => :P212002_CHOSEN_FUN, P_UPDATE_ITEMS => :P212002_UPDATE_ITEMS, G_PORT_CD => :G_PORT_CD, G_SUPP_TITLE_CD => :G_SUPP_TITLE_CD, G_LETTER_NBR => :G_LETTER_NBR, G_LETTER_DT => :G_LETTER_DT);` | `:REQUEST = 'SAVE'` | VSSL_BLS.PRE-UPDATE (+ PNLTY_STA.WHEN-VALIDATE-ITEM; HAWKMA refusal of Forms v19) |
| 212002 | AFTER_SUBMIT | 30 | VSSL_BLS PRE-DELETE | `SPSS2120.VSSL_BLS_PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:REQUEST = 'DELETE'` | VSSL_BLS.KEY-DELREC + PRE-DELETE + CGRI$CHK_VSSL_BLS |
| 212002 | AFTER_SUBMIT | 40 | Process form | `NATIVE_FORM_DML` | `:REQUEST IN ('CREATE', 'SAVE', 'DELETE')` | DML of the row |
| 212002 | AFTER_SUBMIT | 50 | VSSL_BLS POST-INSERT | `SPSS2120.DISABLE_MAFAME;` | `:REQUEST = 'CREATE'` | VSSL_BLS.POST-INSERT |
| 212002 | AFTER_SUBMIT | 60 | VSSL_BLS POST-UPDATE | `SPSS2120.VSSL_BLS_POST_UPDATE(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_STRG_LOC_CD => :P212002_STRG_LOC_CD, P_SHPMT_TYPE_CD => :P212002_SHPMT_TYPE_CD, P_OLD_STRG_LOC_CD => :P212002_OLD_STRG_LOC_CD);` | `:REQUEST = 'SAVE'` | VSSL_BLS.POST-UPDATE |
| 212002 | AFTER_SUBMIT | 70 | VSSL_BLS POST-DELETE | `SPSS2120.DISABLE_MAFAME;` | `:REQUEST = 'DELETE'` | VSSL_BLS.POST-DELETE |
| 212002 | AFTER_SUBMIT | 90 | Close Dialog | `NATIVE_CLOSE_WINDOW + success message` | `:REQUEST IN ('CREATE', 'SAVE', 'DELETE')` | COMMIT, back to 2120 |
| 212003 | BEFORE_HEADER | 5 | ROW_ID FROM URL | `:P212003_ROW_ID := FORMS_APX.ROWID_FROM_URL(:P212003_ROW_ID);` | `:P212003_ROW_ID IS NOT NULL` | URL-safe ROWID of the grid link (TRANSLATE +/ -> -_, memory rule ROWID links) |
| 212003 | BEFORE_HEADER | 10 | CURRENT BL | `:P212003_CURRENT_BL_SEQ := :P2120_BL_SEQ;` | – | :VSSL_BLS.BL_SEQ = the BL row selected on page 2120 (session state of P2120_BL_SEQ) |
| 212003 | BEFORE_HEADER | 20 | Initialize form | `NATIVE_FORM_INIT` | – | fetch of the row |
| 212003 | BEFORE_HEADER | 30 | VSSL_CNTNRS POST-QUERY | `SPSS2120.VSSL_CNTNRS_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_CURRENT_BL_SEQ => :P212003_CURRENT_BL_SEQ, P_CNTNR_SEQ => :P212003_CNTNR_SEQ, P_SHPG_AGNT_NBR => :P212003_SHPG_AGNT_NBR, P_CNTNR_TYPE_CD => :P212003_CNTNR_TYPE_CD, P_STRG_LOC_CD => :P212003_STRG_LOC_CD, P_AGNT_ARBC_NAME => :P212003_AGNT_ARBC_NAME, P_CNTNR_TYPE => :P212003_CNTNR_TYPE, P_XRAY_RESULT => :P212003_XRAY_RESULT, P_EMPTY_BL_SEQ => :P212003_EMPTY_BL_SEQ, P_EMPTY_BL_NBR => :P212003_EMPTY_BL_NBR, P_INSPECTION_COUNT => :P212003_INSPECTION_COUNT);` | `:P212003_ROW_ID IS NOT NULL` | VSSL_CNTNRS.POST-QUERY + WHEN-NEW-RECORD-INSTANCE XRAY_RESULT / EMPTY_BL_SEQ |
| 212003 | BEFORE_HEADER | 40 | MANIFEST CONTEXT | `SPSS2120.MANIFEST_CONTEXT(P_PAGE_PK => :P0_PAGE_PK, P_PORT_CD => :P212003_PORT_CD, P_MFST_TYPE => :P212003_MFST_TYPE, P_MFST_NBR => :P212003_MFST_NBR, P_MFST_DT => :P212003_MFST_DT);` | `:P212003_ROW_ID IS NULL` | copy-value-from VSSL_MFSTS.PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT of a new detail row |
| 212003 | BEFORE_HEADER | 50 | VSSL_CNTNRS WHEN-CREATE-RECORD | `SPSS2120.VSSL_CNTNRS_WHEN_CREATE_RECORD(P_PAGE_PK => :P0_PAGE_PK, P_CURRENT_BL_SEQ => :P212003_CURRENT_BL_SEQ, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_SHPG_AGNT_NBR => :P212003_SHPG_AGNT_NBR, P_AGNT_ARBC_NAME => :P212003_AGNT_ARBC_NAME, P_STRG_LOC_CD => :P212003_STRG_LOC_CD, P_SHPMT_TYPE_CD => :P212003_SHPMT_TYPE_CD, P_EMPTY_BL_SEQ => :P212003_EMPTY_BL_SEQ, P_EMPTY_BL_NBR => :P212003_EMPTY_BL_NBR);` | `:P212003_ROW_ID IS NULL` | VSSL_CNTNRS.WHEN-CREATE-RECORD |
| 212003 | BEFORE_HEADER | 60 | VSSL_CNTNRS WHEN-NEW-RECORD-INSTANCE | `SPSS2120.CNTNRS_NEW_RECORD_INSTANCE(P_PAGE_PK => :P0_PAGE_PK, P_CURRENT_BL_SEQ => :P212003_CURRENT_BL_SEQ, P_CNTNR_SEQ => :P212003_CNTNR_SEQ, P_SHPG_AGNT_NBR => :P212003_SHPG_AGNT_NBR, P_CNTNR_TYPE_CD => :P212003_CNTNR_TYPE_CD, P_MOSAFANEH => :P_MOSAFANEH, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_INSERT_ALLOWED => :P212003_INSERT_ALLOWED, P_UPDATE_ALLOWED => :P212003_UPDATE_ALLOWED, P_DELETE_ALLOWED => :P212003_DELETE_ALLOWED, P_AGENT_LOCKED => :P212003_AGENT_LOCKED, P_SHPMT_TYPE_LOCKED => :P212003_SHPMT_TYPE_LOCKED, P_STRG_LOC_LOCKED => :P212003_STRG_LOC_LOCKED, P_GOODS_WT_LOCKED => :P212003_GOODS_WT_LOCKED, P_EMPTY_BL_VISIBLE => :P212003_EMPTY_BL_VISIBLE, P_INSPCT_VISIBLE => :P212003_INSPCT_VISIBLE, P_INSPCT_LOCKED => :P212003_INSPCT_LOCKED, P_MIN_TARE_WGT => :P212003_MIN_TARE_WGT);` | – | VSSL_CNTNRS.WHEN-NEW-RECORD-INSTANCE + PRE-RECORD ADJ_1_COL |
| 212003 | BEFORE_HEADER | 65 | FUNCTION MODE | `SPSS2120.FUNCTION_MODE(P_BLOCK => 'VSSL_CNTNRS', P_CHOSEN_FUN => :P212003_CHOSEN_FUN, P_INSERT_ALLOWED => :P212003_INSERT_ALLOWED, P_UPDATE_ALLOWED => :P212003_UPDATE_ALLOWED, P_DELETE_ALLOWED => :P212003_DELETE_ALLOWED, P_FUNCTION_ITEMS => :P212003_FUNCTION_ITEMS, P_FUNCTION_ONLY => :P212003_FUNCTION_ONLY);` | `:P212003_CHOSEN_FUN IS NOT NULL` | WHEN-NEW-RECORD-INSTANCE CHOSEN_FUN branches (CHANGE_BLOCK_ITEMS_PROPS, :GLOBAL.BL_UNLD_DT / CRRCT_CNTNR) |
| 212003 | BEFORE_HEADER | 70 | DELETE CONFIRM | `:P212003_DELETE_CONFIRM := CASE WHEN :P212003_INSPECTION_COUNT = 1 THEN 'سبق اختيار هذه الحاوية للفحص بالأشعة. هل تريد الغاء سجل الاحالة للفحص؟' ELSE 'هل أنت متأكد من عملية الحذف' END;` | – | VSSL_CNTNRS.KEY-DELREC (one X-ray inspection: USR_CONFIRM question; else FORM.KEY-DELREC) |
| 212003 | AFTER_HEADER | 10 | G_LAST_PAGE KEEP | `:G_LAST_PAGE := 2120;` | – | f345 reset |
| 212003 | AFTER_SUBMIT | 10 | VSSL_CNTNRS PRE-INSERT | `SPSS2120.VSSL_CNTNRS_PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_MRK => :P212003_CNTNR_MRK, P_CNTNR_SEQ => :P212003_CNTNR_SEQ, P_DEST_PORT_CD => :P212003_DEST_PORT_CD, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CHOSEN_FUN => :P212003_CHOSEN_FUN);` | `:REQUEST = 'CREATE'` | VSSL_CNTNRS.PRE-INSERT |
| 212003 | AFTER_SUBMIT | 15 | CNTNRS FUNCTION | `SPSS2120.CNTNRS_FUNCTION(FUNCTION_CODE => :REQUEST, P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_SEQ => :P212003_CNTNR_SEQ, P_CURRENT_BL_SEQ => :P212003_CURRENT_BL_SEQ, P_INSPCT_REASONS_CD => :P212003_INSPCT_REASONS_CD, P_INSPCT_REASONS => :P212003_INSPCT_REASONS, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_MESSAGE => :P212003_MESSAGE);` | `:REQUEST = 'CD_04453'` | EXEC_FUN_CD_04453 (X-ray transfer of the container) |
| 212003 | AFTER_SUBMIT | 20 | VSSL_CNTNRS PRE-UPDATE | `SPSS2120.VSSL_CNTNRS_PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212003_ROW_ID, P_CURRENT_BL_SEQ => :P212003_CURRENT_BL_SEQ, P_CNTNR_SEQ => :P212003_CNTNR_SEQ, P_CNTNR_MRK => :P212003_CNTNR_MRK, P_SHPMT_TYPE_CD => :P212003_SHPMT_TYPE_CD, P_EMPTY_BL_SEQ => :P212003_EMPTY_BL_SEQ, P_CNTNR_TYPE => :P212003_CNTNR_TYPE, P_ACTL_TARE_WT => :P212003_ACTL_TARE_WT, P_STRG_LOC_CD => :P212003_STRG_LOC_CD, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CNTNR_TYPE_CD => :P212003_CNTNR_TYPE_CD, P_GOODS_WT => :P212003_GOODS_WT, P_CHOSEN_FUN => :P212003_CHOSEN_FUN, G_PORT_CD => :G_PORT_CD, G_SUPP_TITLE_CD => :G_SUPP_TITLE_CD, G_LETTER_NBR => :G_LETTER_NBR, G_LETTER_DT => :G_LETTER_DT);` | `:REQUEST = 'SAVE'` | VSSL_CNTNRS.PRE-UPDATE |
| 212003 | AFTER_SUBMIT | 30 | VSSL_CNTNRS PRE-DELETE | `SPSS2120.VSSL_CNTNRS_PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, P_CURRENT_BL_SEQ => :P212003_CURRENT_BL_SEQ, P_CNTNR_SEQ => :P212003_CNTNR_SEQ, P_SHPMT_TYPE_CD => :P212003_SHPMT_TYPE_CD, P_SHPG_AGNT_NBR => :P212003_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:REQUEST = 'DELETE'` | VSSL_CNTNRS.KEY-DELREC + PRE-DELETE + CGRI$CHK_VSSL_CNTNRS |
| 212003 | AFTER_SUBMIT | 40 | Process form | `NATIVE_FORM_DML` | `:REQUEST IN ('CREATE', 'SAVE', 'DELETE')` | DML of the row |
| 212003 | AFTER_SUBMIT | 50 | VSSL_CNTNRS POST-INSERT | `SPSS2120.VSSL_CNTNRS_POST_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_CURRENT_BL_SEQ => :P212003_CURRENT_BL_SEQ, P_CNTNR_SEQ => :P212003_CNTNR_SEQ, P_SHPMT_TYPE_CD => :P212003_SHPMT_TYPE_CD, P_CNTNR_TYPE => :P212003_CNTNR_TYPE, P_ACTL_TARE_WT => :P212003_ACTL_TARE_WT, P_STRG_LOC_CD => :P212003_STRG_LOC_CD);` | `:REQUEST = 'CREATE'` | VSSL_CNTNRS.POST-INSERT |
| 212003 | AFTER_SUBMIT | 60 | VSSL_CNTNRS POST-UPDATE | `SPSS2120.VSSL_CNTNRS_POST_UPDATE;` | `:REQUEST = 'SAVE'` | VSSL_CNTNRS.POST-UPDATE |
| 212003 | AFTER_SUBMIT | 70 | VSSL_CNTNRS POST-DELETE | `SPSS2120.DISABLE_MAFAME;` | `:REQUEST = 'DELETE'` | VSSL_CNTNRS.POST-DELETE |
| 212003 | AFTER_SUBMIT | 90 | Close Dialog | `NATIVE_CLOSE_WINDOW + success message` | `:REQUEST IN ('CREATE', 'SAVE', 'DELETE')` | COMMIT, back to 2120 |
| 212004 | BEFORE_HEADER | 5 | ROW_ID FROM URL | `:P212004_ROW_ID := FORMS_APX.ROWID_FROM_URL(:P212004_ROW_ID);` | `:P212004_ROW_ID IS NOT NULL` | URL-safe ROWID of the grid link (TRANSLATE +/ -> -_, memory rule ROWID links) |
| 212004 | BEFORE_HEADER | 10 | CURRENT BL | `:P212004_CURRENT_BL_SEQ := :P2120_BL_SEQ;` | – | :VSSL_BLS.BL_SEQ = the BL row selected on page 2120 (session state of P2120_BL_SEQ) |
| 212004 | BEFORE_HEADER | 20 | Initialize form | `NATIVE_FORM_INIT` | – | fetch of the row |
| 212004 | BEFORE_HEADER | 30 | VSSL_BL_ITEMS POST-QUERY | `SPSS2120.VSSL_BL_ITEMS_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_CNTNR_SEQ => :P212004_CNTNR_SEQ, P_GDS_TYPE_CD => :P212004_GDS_TYPE_CD, P_PKG_TYPE_CD => :P212004_PKG_TYPE_CD, P_ITEM_BL_SEQ => :P212004_ITEM_BL_SEQ, P_ITEM_BL_NO => :P212004_ITEM_BL_NO, P_L_VC_CNTNR_MRK => :P212004_L_VC_CNTNR_MRK, P_L_VC_CNTNR_TYPE_CD => :P212004_L_VC_CNTNR_TYPE_CD, P_L_CNTT_CNTNR_TYPE => :P212004_L_CNTT_CNTNR_TYPE, P_L_VC_SHPG_AGNT_NBR => :P212004_L_VC_SHPG_AGNT_NBR, P_GDS_TYPE_DESC => :P212004_GDS_TYPE_DESC, P_PKG_TYPE_DESC => :P212004_PKG_TYPE_DESC);` | `:P212004_ROW_ID IS NOT NULL` | VSSL_BL_ITEMS.POST-QUERY |
| 212004 | BEFORE_HEADER | 40 | MANIFEST CONTEXT | `SPSS2120.MANIFEST_CONTEXT(P_PAGE_PK => :P0_PAGE_PK, P_PORT_CD => :P212004_PORT_CD, P_MFST_TYPE => :P212004_MFST_TYPE, P_MFST_NBR => :P212004_MFST_NBR, P_MFST_DT => :P212004_MFST_DT);` | `:P212004_ROW_ID IS NULL` | copy-value-from VSSL_MFSTS.PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT of a new detail row |
| 212004 | BEFORE_HEADER | 50 | VSSL_BL_ITEMS WHEN-CREATE-RECORD | `SPSS2120.VSSL_BL_ITEMS_CREATE_RECORD(P_PAGE_PK => :P0_PAGE_PK, P_CURRENT_BL_SEQ => :P212004_CURRENT_BL_SEQ, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_BL_SEQ => :P212004_ITEM_BL_SEQ, P_ITEM_BL_NO => :P212004_ITEM_BL_NO, P_ITEM_GDS_DESC => :P212004_ITEM_GDS_DESC, P_GDS_TYPE_CD => :P212004_GDS_TYPE_CD, P_PKG_TYPE_CD => :P212004_PKG_TYPE_CD, P_ITEM_MARK => :P212004_ITEM_MARK, P_REGSTRD_QTY => :P212004_REGSTRD_QTY, P_ACTL_QTY => :P212004_ACTL_QTY, P_REGSTRD_WT => :P212004_REGSTRD_WT, P_ACTL_WGT => :P212004_ACTL_WGT, P_STRG_LOC_CD => :P212004_STRG_LOC_CD, P_DANGER_STA_CD => :P212004_DANGER_STA_CD, P_STRG_LOC_LOCKED => :P212004_STRG_LOC_LOCKED);` | `:P212004_ROW_ID IS NULL` | VSSL_BL_ITEMS.WHEN-CREATE-RECORD |
| 212004 | BEFORE_HEADER | 60 | VSSL_BL_ITEMS WHEN-NEW-RECORD-INSTANCE | `SPSS2120.BL_ITEMS_NEW_RECORD_INSTANCE(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_ACTL_WGT => :P212004_ACTL_WGT, P_VARIANCE_QTY => :P212004_VARIANCE_QTY, P_VARIANCE_WT => :P212004_VARIANCE_WT, P_VARIANCE_STA_CD => :P212004_VARIANCE_STA_CD, V_USR_TYPE => :V_USR_TYPE, P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_INSERT_ALLOWED => :P212004_INSERT_ALLOWED, P_UPDATE_ALLOWED => :P212004_UPDATE_ALLOWED, P_DELETE_ALLOWED => :P212004_DELETE_ALLOWED, P_CNTNR_SEQ_LOCKED => :P212004_CNTNR_SEQ_LOCKED, P_ITEM_WT => :P212004_ITEM_WT);` | – | VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| 212004 | BEFORE_HEADER | 65 | FUNCTION MODE | `SPSS2120.FUNCTION_MODE(P_BLOCK => 'VSSL_BL_ITEMS', P_CHOSEN_FUN => :P212004_CHOSEN_FUN, P_INSERT_ALLOWED => :P212004_INSERT_ALLOWED, P_UPDATE_ALLOWED => :P212004_UPDATE_ALLOWED, P_DELETE_ALLOWED => :P212004_DELETE_ALLOWED, P_FUNCTION_ITEMS => :P212004_FUNCTION_ITEMS, P_FUNCTION_ONLY => :P212004_FUNCTION_ONLY);` | `:P212004_CHOSEN_FUN IS NOT NULL` | WHEN-NEW-RECORD-INSTANCE CHOSEN_FUN branches (CHANGE_BLOCK_ITEMS_PROPS, :GLOBAL.BL_UNLD_DT / CRRCT_CNTNR) |
| 212004 | AFTER_HEADER | 10 | G_LAST_PAGE KEEP | `:G_LAST_PAGE := 2120;` | – | f345 reset |
| 212004 | AFTER_SUBMIT | 10 | VSSL_BL_ITEMS PRE-INSERT | `SPSS2120.VSSL_BL_ITEMS_PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_GDS_TYPE_CD => :P212004_GDS_TYPE_CD, P_ITEM_MARK => :P212004_ITEM_MARK, P_STRG_LOC_CD => :P212004_STRG_LOC_CD, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_DEST_PORT_CD => :P212004_DEST_PORT_CD, P_CURR_PORT_CD => :P_CURR_PORT_CD);` | `:REQUEST = 'CREATE'` | VSSL_BL_ITEMS.PRE-INSERT |
| 212004 | AFTER_SUBMIT | 15 | BL_ITEMS GROUP INSERT | `SPSS2120.BL_ITEMS_GROUP_INSERT(FUNCTION_CODE => :REQUEST, P_PAGE_PK => :P0_PAGE_PK, P_CURRENT_BL_SEQ => :P212004_CURRENT_BL_SEQ, P_GDS_TYPE_CD => :P212004_GDS_TYPE_CD, P_PKG_TYPE_CD => :P212004_PKG_TYPE_CD, P_ITEM_GDS_DESC => :P212004_ITEM_GDS_DESC, P_ITEM_MARK => :P212004_ITEM_MARK, P_REGSTRD_QTY => :P212004_REGSTRD_QTY, P_ACTL_QTY => :P212004_ACTL_QTY, P_REGSTRD_WT => :P212004_REGSTRD_WT, P_ACTL_WGT => :P212004_ACTL_WGT, P_STRG_LOC_CD => :P212004_STRG_LOC_CD, P_DANGER_STA_CD => :P212004_DANGER_STA_CD, P_ITEM_STA_CD => :P212004_ITEM_STA_CD, P_CNTNR_SEQ => :P212004_CNTNR_SEQ, P_SELECTED_CNTNRS => :P212004_SELECTED_CNTNRS, P_SH_COUNT => :P212004_SH_COUNT, P_CURR_PORT_CD => :P_CURR_PORT_CD, P_MESSAGE => :P212004_MESSAGE);` | `:REQUEST IN ('CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP')` | CD50_INSRT_CNTNRS_GRP / CD55_INSRT_CHASIH_GRP (the item of the dialog is the pattern of the group) |
| 212004 | AFTER_SUBMIT | 20 | VSSL_BL_ITEMS PRE-UPDATE | `SPSS2120.VSSL_BL_ITEMS_PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212004_ROW_ID, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_CNTNR_SEQ => :P212004_CNTNR_SEQ, P_GDS_TYPE_CD => :P212004_GDS_TYPE_CD, P_ITEM_MARK => :P212004_ITEM_MARK, P_REGSTRD_QTY => :P212004_REGSTRD_QTY, P_REGSTRD_WT => :P212004_REGSTRD_WT, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CHOSEN_FUN => :P212004_CHOSEN_FUN, G_PORT_CD => :G_PORT_CD, G_SUPP_TITLE_CD => :G_SUPP_TITLE_CD, G_LETTER_NBR => :G_LETTER_NBR, G_LETTER_DT => :G_LETTER_DT);` | `:REQUEST = 'SAVE'` | VSSL_BL_ITEMS.PRE-UPDATE (+ ACTION_CRCT_ITEM_QTY / _WT) |
| 212004 | AFTER_SUBMIT | 30 | VSSL_BL_ITEMS PRE-DELETE | `SPSS2120.VSSL_BL_ITEMS_PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ);` | `:REQUEST = 'DELETE'` | VSSL_BL_ITEMS.KEY-DELREC + PRE-DELETE |
| 212004 | AFTER_SUBMIT | 40 | Process form | `NATIVE_FORM_DML` | `:REQUEST IN ('CREATE', 'SAVE', 'DELETE')` | DML of the row |
| 212004 | AFTER_SUBMIT | 50 | VSSL_BL_ITEMS POST-INSERT | `SPSS2120.DISABLE_MAFAME;` | `:REQUEST = 'CREATE'` | VSSL_BL_ITEMS.POST-INSERT |
| 212004 | AFTER_SUBMIT | 60 | VSSL_BL_ITEMS POST-UPDATE | `SPSS2120.VSSL_BL_ITEMS_POST_UPDATE;` | `:REQUEST = 'SAVE'` | VSSL_BL_ITEMS.POST-UPDATE |
| 212004 | AFTER_SUBMIT | 70 | VSSL_BL_ITEMS POST-DELETE | `SPSS2120.DISABLE_MAFAME;` | `:REQUEST = 'DELETE'` | VSSL_BL_ITEMS.POST-DELETE |
| 212004 | AFTER_SUBMIT | 90 | Close Dialog | `NATIVE_CLOSE_WINDOW + success message` | `:REQUEST IN ('CREATE', 'SAVE', 'DELETE')` | COMMIT, back to 2120 |
| 212005 | BEFORE_HEADER | 5 | ROW_ID FROM URL | `:P212005_ROW_ID := FORMS_APX.ROWID_FROM_URL(:P212005_ROW_ID);` | `:P212005_ROW_ID IS NOT NULL` | URL-safe ROWID of the grid link (TRANSLATE +/ -> -_, memory rule ROWID links) |
| 212005 | BEFORE_HEADER | 10 | CURRENT BL | `:P212005_CURRENT_BL_SEQ := :P2120_BL_SEQ;` | – | :VSSL_BLS.BL_SEQ = the BL row selected on page 2120 (session state of P2120_BL_SEQ) |
| 212005 | BEFORE_HEADER | 20 | Initialize form | `NATIVE_FORM_INIT` | – | fetch of the row |
| 212005 | BEFORE_HEADER | 30 | BL_OWNER POST-QUERY | `SPSS2120.BL_OWNER_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_OWNER_NBR => :P212005_OWNER_NBR, P_IMPR_NBR => :P212005_IMPR_NBR, P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_FP_PORT_CD => :P212005_FP_PORT_CD, P_FP_PORT_TYPE_CD => :P212005_FP_PORT_TYPE_CD, P_CTRY_CD => :P212005_CTRY_CD, P_CITY_CD => :P212005_CITY_CD, P_ARBC_IMPR_NAME => :P212005_ARBC_IMPR_NAME, P_CRTY_ARBC_NAME => :P212005_CRTY_ARBC_NAME, P_FP_PORT_ENG_NAME => :P212005_FP_PORT_ENG_NAME, P_CITY_ARB_NAME => :P212005_CITY_ARB_NAME, P_BLS_COUNT => :P212005_BLS_COUNT);` | `:P212005_ROW_ID IS NOT NULL` | BL_OWNER.POST-QUERY |
| 212005 | BEFORE_HEADER | 40 | MANIFEST CONTEXT | `SPSS2120.MANIFEST_CONTEXT(P_PAGE_PK => :P0_PAGE_PK, P_PORT_CD => :P212005_PORT_CD, P_MFST_TYPE => :P212005_MFST_TYPE, P_MFST_NBR => :P212005_MFST_NBR, P_MFST_DT => :P212005_MFST_DT);` | `:P212005_ROW_ID IS NULL` | copy-value-from VSSL_MFSTS.PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT of a new detail row |
| 212005 | BEFORE_HEADER | 60 | BL_OWNER WHEN-NEW-RECORD-INSTANCE | `SPSS2120.BL_OWNER_NEW_RECORD_INSTANCE(P_PAGE_PK => :P0_PAGE_PK, P_CURRENT_BL_SEQ => :P212005_CURRENT_BL_SEQ, P_OWNER_NBR => :P212005_OWNER_NBR, V_USR_TYPE => :V_USR_TYPE, P_INSERT_ALLOWED => :P212005_INSERT_ALLOWED, P_UPDATE_ALLOWED => :P212005_UPDATE_ALLOWED, P_DELETE_ALLOWED => :P212005_DELETE_ALLOWED);` | – | BL_OWNER.WHEN-NEW-RECORD-INSTANCE |
| 212005 | BEFORE_HEADER | 70 | SAVE CONFIRM | `:P212005_SAVE_CONFIRM := CASE WHEN :P212005_BLS_COUNT > 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 283) END;` | – | BL_OWNER.PRE-UPDATE STR.DISPARBMSG(18,283,CONFIRM) for an owner with BLs |
| 212005 | AFTER_HEADER | 10 | G_LAST_PAGE KEEP | `:G_LAST_PAGE := 2120;` | – | f345 reset |
| 212005 | AFTER_SUBMIT | 10 | BL_OWNER PRE-INSERT | `SPSS2120.BL_OWNER_PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_FP_PORT_CD => :P212005_FP_PORT_CD, P_CITY_CD => :P212005_CITY_CD, P_OWNER_NAME => :P212005_OWNER_NAME, P_OWNER_NBR => :P212005_OWNER_NBR, P_DEST_PORT_CD => :P212005_DEST_PORT_CD, P_FP_PORT_TYPE_CD => :P212005_FP_PORT_TYPE_CD, P_CTRY_CD => :P212005_CTRY_CD, P_OWNER_STD_NAME => :P212005_OWNER_STD_NAME, P_OWNER_ENG_NAME => :P212005_OWNER_ENG_NAME, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:REQUEST = 'CREATE'` | BL_OWNER.PRE-INSERT |
| 212005 | AFTER_SUBMIT | 20 | BL_OWNER PRE-UPDATE | `SPSS2120.BL_OWNER_PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, P_OWNER_NBR => :P212005_OWNER_NBR, P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_FP_PORT_CD => :P212005_FP_PORT_CD, P_CITY_CD => :P212005_CITY_CD, P_OWNER_NAME => :P212005_OWNER_NAME, P_FP_PORT_TYPE_CD => :P212005_FP_PORT_TYPE_CD, P_CTRY_CD => :P212005_CTRY_CD, P_OWNER_STD_NAME => :P212005_OWNER_STD_NAME, P_OWNER_ENG_NAME => :P212005_OWNER_ENG_NAME, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:REQUEST = 'SAVE'` | BL_OWNER.PRE-UPDATE + OWNER_NAME.WHEN-VALIDATE-ITEM |
| 212005 | AFTER_SUBMIT | 30 | BL_OWNER PRE-DELETE | `SPSS2120.BL_OWNER_PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, P_OWNER_NBR => :P212005_OWNER_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:REQUEST = 'DELETE'` | BL_OWNER.PRE-DELETE |
| 212005 | AFTER_SUBMIT | 40 | Process form | `NATIVE_FORM_DML` | `:REQUEST IN ('CREATE', 'SAVE', 'DELETE')` | DML of the row |
| 212005 | AFTER_SUBMIT | 60 | BL_OWNER POST-UPDATE | `SPSS2120.DISABLE_MAFAME;` | `:REQUEST = 'SAVE'` | BL_OWNER.POST-UPDATE |
| 212005 | AFTER_SUBMIT | 90 | Close Dialog | `NATIVE_CLOSE_WINDOW + success message` | `:REQUEST IN ('CREATE', 'SAVE', 'DELETE')` | COMMIT, back to 2120 |

## 9. Computations

| Page | Item | Expression | Source |
|---|---|---|---|
| 2120 | P2120_HIJRI_DATE_FORMAT | `FORMS_APX.HIJRI_DATE_FORMAT` | format of the Hijri items (default YYYY-MM-MI) |
| 2120 | P2120_DETAILS_INSERT | `SPSS2120.DETAILS_INSERT_ALLOWED(P_PAGE_PK => :P0_PAGE_PK, P_PORT_TYPE => :P_PORT_TYPE, V_USR_TYPE => :V_USR_TYPE)` | insert rule of the detail blocks (P_PORT_TYPE 2, EDI manifest of an agent user) - add buttons |
| 212002 | P212002_HIJRI_DATE_FORMAT | `FORMS_APX.HIJRI_DATE_FORMAT` | Hijri items |
| 212002 | P212002_DELETE_CONFIRM | `'هل أنت متأكد من عملية الحذف'` | KEY-DELREC |
| 212003 | P212003_HIJRI_DATE_FORMAT | `FORMS_APX.HIJRI_DATE_FORMAT` | Hijri items |
| 212004 | P212004_HIJRI_DATE_FORMAT | `FORMS_APX.HIJRI_DATE_FORMAT` | Hijri items |
| 212004 | P212004_DELETE_CONFIRM | `'هل أنت متأكد من عملية الحذف'` | KEY-DELREC |
| 212005 | P212005_HIJRI_DATE_FORMAT | `FORMS_APX.HIJRI_DATE_FORMAT` | Hijri items |
| 212005 | P212005_DELETE_CONFIRM | `'هل أنت متأكد من عملية الحذف'` | KEY-DELREC |

## 10. Dynamic actions

| Page | Dynamic action | Event / element | Actions | Source |
|---|---|---|---|---|
| 2120 | MFST_NBR WHEN-VALIDATE-ITEM | change P2120_MFST_NBR | FOS `SPSS2120.MFST_NBR_WHEN_VALIDATE_ITEM(P_PORT_CD => :P2120_PORT_CD, P_MFST_TYPE => :P2120_MFST_TYPE, P_MFST_NBR => :P2120_MFST_NBR, P_MFST_EXISTS => :P2120_MFST_EXISTS);`; Submit EXECUTE_QUERY when P2120_MFST_EXISTS Y; JS (1 line) when P2120_MFST_EXISTS M | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (COUNT = 1 -> EXECUTE_QUERY; 0 -> 18-710; > 1 -> SHOW_MFST_LOV = search page 212001) |
| 2120 | VSSL_BLS SELECTION CHANGE | NATIVE_IG|REGION TYPE|interactivegridselectionchange 2120:plug:VSSL_BLS | Set Value P2120_BL_SEQ; FOS `NULL;  -- keeps the current BL in session state (dialogs 212003 - 212005)`; Refresh VSSL_BL_ITEMS | current record of VSSL_BLS (:VSSL_BLS.BL_SEQ): VSSL_BL_ITEMS WHERE BL_SEQ = NVL(:VSSL_BLS.BL_SEQ, BL_SEQ) (Copy Value From) |
| 2120 | VSSL_BLS CREATE-RECORD | click 2120:btn:ADD_VSSL_BLS | FOS `SPSS2120.OPEN_DIALOG(P_BLOCK => 'VSSL_BLS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, APP_ID => :APP_ID, P_CALL_URL => :P2120_CALL_URL);`; JS (1 line) | CREATE_RECORD in block VSSL_BLS (tab البوالص) (Forms toolbar INSERT_RECORD in the block) |
| 2120 | VSSL_CNTNRS CREATE-RECORD | click 2120:btn:ADD_VSSL_CNTNRS | FOS `SPSS2120.OPEN_DIALOG(P_BLOCK => 'VSSL_CNTNRS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, APP_ID => :APP_ID, P_CALL_URL => :P2120_CALL_URL);`; JS (1 line) | CREATE_RECORD in block VSSL_CNTNRS (Forms toolbar INSERT_RECORD in the block) |
| 2120 | VSSL_BL_ITEMS CREATE-RECORD | click 2120:btn:ADD_VSSL_BL_ITEMS | FOS `SPSS2120.OPEN_DIALOG(P_BLOCK => 'VSSL_BL_ITEMS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, APP_ID => :APP_ID, P_CALL_URL => :P2120_CALL_URL);`; JS (1 line) | CREATE_RECORD in block VSSL_BL_ITEMS (items of the current BL) (Forms toolbar INSERT_RECORD in the block) |
| 2120 | BL_OWNER CREATE-RECORD | click 2120:btn:ADD_BL_OWNER | FOS `SPSS2120.OPEN_DIALOG(P_BLOCK => 'BL_OWNER', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, APP_ID => :APP_ID, P_CALL_URL => :P2120_CALL_URL);`; JS (1 line) | CREATE_RECORD in block BL_OWNER (Forms toolbar INSERT_RECORD in the block) |
| 2120 | VSSL_CNTNRS SELECTION CHANGE | NATIVE_IG|REGION TYPE|interactivegridselectionchange 2120:plug:VSSL_CNTNRS | Set Value P2120_CNTNR_SEQ | current record of VSSL_CNTNRS (:VSSL_CNTNRS.CNTNR_SEQ of the functions) |
| 2120 | VSSL_BL_ITEMS SELECTION CHANGE | NATIVE_IG|REGION TYPE|interactivegridselectionchange 2120:plug:VSSL_BL_ITEMS | Set Value P2120_ITEM_BL_SEQ; Set Value P2120_ITEM_SEQ | current record of VSSL_BL_ITEMS (:VSSL_BL_ITEMS.BL_SEQ / ITEM_SEQ of the functions) |
| 2120 | BL_OWNER SELECTION CHANGE | NATIVE_IG|REGION TYPE|interactivegridselectionchange 2120:plug:BL_OWNER | Set Value P2120_OWNER_NBR | current record of BL_OWNER (:BL_OWNER.OWNER_NBR of the functions) |
| 2120 | VSSL_BLS CURSOR | click 2120:plug:VSSL_BLS | Set Value P2120_CURRENT_BLOCK | the block of the cursor (ADJ_FUNS CURR_BLOCK / topmost tab page of CG$M_TAB_1) = the grid clicked last |
| 2120 | VSSL_CNTNRS CURSOR | click 2120:plug:VSSL_CNTNRS | Set Value P2120_CURRENT_BLOCK | the block of the cursor (ADJ_FUNS CURR_BLOCK / topmost tab page of CG$M_TAB_1) = the grid clicked last |
| 2120 | VSSL_BL_ITEMS CURSOR | click 2120:plug:VSSL_BL_ITEMS | Set Value P2120_CURRENT_BLOCK | the block of the cursor (ADJ_FUNS CURR_BLOCK / topmost tab page of CG$M_TAB_1) = the grid clicked last |
| 2120 | BL_OWNER CURSOR | click 2120:plug:BL_OWNER | Set Value P2120_CURRENT_BLOCK | the block of the cursor (ADJ_FUNS CURR_BLOCK / topmost tab page of CG$M_TAB_1) = the grid clicked last |
| 2120 | CD25_OPEN_MSTR_FRM EXECUTE-FUNCTION | custom:CD25_OPEN_MSTR_FRM DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD25_OPEN_MSTR_FRM'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD25_OPEN_MSTR_FRM', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD25_OPEN_MSTR_FRM): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | ISSUE_SHORT_CERTFY EXECUTE-FUNCTION | custom:ISSUE_SHORT_CERTFY DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'ISSUE_SHORT_CERTFY'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'ISSUE_SHORT_CERTFY', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (ISSUE_SHORT_CERTFY): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | PRINT_SHORT_CERTFY EXECUTE-FUNCTION | custom:PRINT_SHORT_CERTFY DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'PRINT_SHORT_CERTFY'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'PRINT_SHORT_CERTFY', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (PRINT_SHORT_CERTFY): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD10_DSP_CNTNR_BLS EXECUTE-FUNCTION | custom:CD10_DSP_CNTNR_BLS DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD10_DSP_CNTNR_BLS'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD10_DSP_CNTNR_BLS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD10_DSP_CNTNR_BLS): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRRCT_CNTNR EXECUTE-FUNCTION | custom:CRRCT_CNTNR DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRRCT_CNTNR'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRRCT_CNTNR', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRRCT_CNTNR): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD20_CRCT_CNTNR_MRK EXECUTE-FUNCTION | custom:CD20_CRCT_CNTNR_MRK DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD20_CRCT_CNTNR_MRK'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD20_CRCT_CNTNR_MRK', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD20_CRCT_CNTNR_MRK): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD30_DSP_BL_CNTNRS EXECUTE-FUNCTION | custom:CD30_DSP_BL_CNTNRS DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD30_DSP_BL_CNTNRS'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD30_DSP_BL_CNTNRS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD30_DSP_BL_CNTNRS): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | APPROVE_BL_CRCT EXECUTE-FUNCTION | custom:APPROVE_BL_CRCT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'APPROVE_BL_CRCT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'APPROVE_BL_CRCT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (APPROVE_BL_CRCT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD35_ACPT_SPCL_BL EXECUTE-FUNCTION | custom:CD35_ACPT_SPCL_BL DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD35_ACPT_SPCL_BL'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD35_ACPT_SPCL_BL', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD35_ACPT_SPCL_BL): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | BL_BACK2AGNT EXECUTE-FUNCTION | custom:BL_BACK2AGNT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'BL_BACK2AGNT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'BL_BACK2AGNT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (BL_BACK2AGNT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | BL_REVIW_DATA EXECUTE-FUNCTION | custom:BL_REVIW_DATA DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'BL_REVIW_DATA'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'BL_REVIW_DATA', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (BL_REVIW_DATA): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | SUBMIT_BL EXECUTE-FUNCTION | custom:SUBMIT_BL DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'SUBMIT_BL'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'SUBMIT_BL', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (SUBMIT_BL): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD40_CRCT_BL_UNLD_DT EXECUTE-FUNCTION | custom:CD40_CRCT_BL_UNLD_DT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD40_CRCT_BL_UNLD_DT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD40_CRCT_BL_UNLD_DT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD40_CRCT_BL_UNLD_DT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD45_OPEN_JRNLS_FRM EXECUTE-FUNCTION | custom:CD45_OPEN_JRNLS_FRM DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD45_OPEN_JRNLS_FRM'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD45_OPEN_JRNLS_FRM', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD45_OPEN_JRNLS_FRM): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | DEL_ALL_ITEMS EXECUTE-FUNCTION | custom:DEL_ALL_ITEMS DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'DEL_ALL_ITEMS'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'DEL_ALL_ITEMS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (DEL_ALL_ITEMS): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRRCT_BL EXECUTE-FUNCTION | custom:CRRCT_BL DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRRCT_BL'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRRCT_BL', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRRCT_BL): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | BL_DECOMP EXECUTE-FUNCTION | custom:BL_DECOMP DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'BL_DECOMP'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'BL_DECOMP', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (BL_DECOMP): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD50_INSRT_CNTNRS_GRP EXECUTE-FUNCTION | custom:CD50_INSRT_CNTNRS_GRP DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD50_INSRT_CNTNRS_GRP'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD50_INSRT_CNTNRS_GRP', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD50_INSRT_CNTNRS_GRP): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD55_INSRT_CHASIH_GRP EXECUTE-FUNCTION | custom:CD55_INSRT_CHASIH_GRP DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD55_INSRT_CHASIH_GRP'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD55_INSRT_CHASIH_GRP', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD55_INSRT_CHASIH_GRP): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD60_DSP_OWNR_BLS EXECUTE-FUNCTION | custom:CD60_DSP_OWNR_BLS DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD60_DSP_OWNR_BLS'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD60_DSP_OWNR_BLS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD60_DSP_OWNR_BLS): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD60_DSP_OWNR_CNTNRS EXECUTE-FUNCTION | custom:CD60_DSP_OWNR_CNTNRS DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD60_DSP_OWNR_CNTNRS'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD60_DSP_OWNR_CNTNRS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD60_DSP_OWNR_CNTNRS): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRCT_CNTNR_WT EXECUTE-FUNCTION | custom:CRCT_CNTNR_WT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRCT_CNTNR_WT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRCT_CNTNR_WT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRCT_CNTNR_WT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRCT_BL_WT EXECUTE-FUNCTION | custom:CRCT_BL_WT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRCT_BL_WT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRCT_BL_WT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRCT_BL_WT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRCT_BL_NBR EXECUTE-FUNCTION | custom:CRCT_BL_NBR DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRCT_BL_NBR'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRCT_BL_NBR', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRCT_BL_NBR): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | SUP_CHNG_BL_SHPMT_GNRL_DESC EXECUTE-FUNCTION | custom:SUP_CHNG_BL_SHPMT_GNRL_DESC DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'SUP_CHNG_BL_SHPMT_GNRL_DESC'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'SUP_CHNG_BL_SHPMT_GNRL_DESC', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (SUP_CHNG_BL_SHPMT_GNRL_DESC): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | SUP_CHNG_OWNR_NM EXECUTE-FUNCTION | custom:SUP_CHNG_OWNR_NM DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'SUP_CHNG_OWNR_NM'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'SUP_CHNG_OWNR_NM', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (SUP_CHNG_OWNR_NM): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | SUP_CHNG_BL_UNLD_DT EXECUTE-FUNCTION | custom:SUP_CHNG_BL_UNLD_DT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'SUP_CHNG_BL_UNLD_DT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'SUP_CHNG_BL_UNLD_DT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (SUP_CHNG_BL_UNLD_DT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRCT_ITEM_QTY EXECUTE-FUNCTION | custom:CRCT_ITEM_QTY DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRCT_ITEM_QTY'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRCT_ITEM_QTY', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRCT_ITEM_QTY): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRCT_ITEM_WT EXECUTE-FUNCTION | custom:CRCT_ITEM_WT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRCT_ITEM_WT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRCT_ITEM_WT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRCT_ITEM_WT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CHNG_ITEM_CNTNR EXECUTE-FUNCTION | custom:CHNG_ITEM_CNTNR DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CHNG_ITEM_CNTNR'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CHNG_ITEM_CNTNR', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CHNG_ITEM_CNTNR): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | SUP_CHNG_ITEM_GDS_DESC EXECUTE-FUNCTION | custom:SUP_CHNG_ITEM_GDS_DESC DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'SUP_CHNG_ITEM_GDS_DESC'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'SUP_CHNG_ITEM_GDS_DESC', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (SUP_CHNG_ITEM_GDS_DESC): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | SUP_CHNG_GDS_TYPE_CD EXECUTE-FUNCTION | custom:SUP_CHNG_GDS_TYPE_CD DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'SUP_CHNG_GDS_TYPE_CD'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'SUP_CHNG_GDS_TYPE_CD', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (SUP_CHNG_GDS_TYPE_CD): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | SUP_CHNG_PKG_TYPE_CD EXECUTE-FUNCTION | custom:SUP_CHNG_PKG_TYPE_CD DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'SUP_CHNG_PKG_TYPE_CD'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'SUP_CHNG_PKG_TYPE_CD', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (SUP_CHNG_PKG_TYPE_CD): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRCT_CHASIH EXECUTE-FUNCTION | custom:CRCT_CHASIH DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRCT_CHASIH'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRCT_CHASIH', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRCT_CHASIH): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | SUP_CHNG_CNTNR_TYPE EXECUTE-FUNCTION | custom:SUP_CHNG_CNTNR_TYPE DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'SUP_CHNG_CNTNR_TYPE'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'SUP_CHNG_CNTNR_TYPE', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (SUP_CHNG_CNTNR_TYPE): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | UPDT_ALL_ITEMS_DESC EXECUTE-FUNCTION | custom:UPDT_ALL_ITEMS_DESC DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'UPDT_ALL_ITEMS_DESC'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'UPDT_ALL_ITEMS_DESC', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (UPDT_ALL_ITEMS_DESC): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CANCL_BL_INSTS EXECUTE-FUNCTION | custom:CANCL_BL_INSTS DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CANCL_BL_INSTS'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CANCL_BL_INSTS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CANCL_BL_INSTS): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | RE_EXPORT_PAYMENT EXECUTE-FUNCTION | custom:RE_EXPORT_PAYMENT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'RE_EXPORT_PAYMENT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'RE_EXPORT_PAYMENT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (RE_EXPORT_PAYMENT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | MODIFY_WITH_DCLTN_ATCHD EXECUTE-FUNCTION | custom:MODIFY_WITH_DCLTN_ATCHD DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'MODIFY_WITH_DCLTN_ATCHD'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'MODIFY_WITH_DCLTN_ATCHD', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (MODIFY_WITH_DCLTN_ATCHD): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | TRNFR_BL_TO_ANTHR_MFST EXECUTE-FUNCTION | custom:TRNFR_BL_TO_ANTHR_MFST DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'TRNFR_BL_TO_ANTHR_MFST'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'TRNFR_BL_TO_ANTHR_MFST', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (TRNFR_BL_TO_ANTHR_MFST): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | FORCE_SAVE_CNTNR EXECUTE-FUNCTION | custom:FORCE_SAVE_CNTNR DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'FORCE_SAVE_CNTNR'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'FORCE_SAVE_CNTNR', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (FORCE_SAVE_CNTNR): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | OPEN_BL_ACTNS_FRM EXECUTE-FUNCTION | custom:OPEN_BL_ACTNS_FRM DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'OPEN_BL_ACTNS_FRM'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'OPEN_BL_ACTNS_FRM', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (OPEN_BL_ACTNS_FRM): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRCT_UNLD_PORT EXECUTE-FUNCTION | custom:CRCT_UNLD_PORT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRCT_UNLD_PORT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRCT_UNLD_PORT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRCT_UNLD_PORT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRCT_BL_PNLTY_STAT EXECUTE-FUNCTION | custom:CRCT_BL_PNLTY_STAT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRCT_BL_PNLTY_STAT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRCT_BL_PNLTY_STAT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRCT_BL_PNLTY_STAT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CRCT_SHPMT_TYPE EXECUTE-FUNCTION | custom:CRCT_SHPMT_TYPE DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CRCT_SHPMT_TYPE'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CRCT_SHPMT_TYPE', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CRCT_SHPMT_TYPE): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | SHOW_BL_INSTS EXECUTE-FUNCTION | custom:SHOW_BL_INSTS DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'SHOW_BL_INSTS'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'SHOW_BL_INSTS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (SHOW_BL_INSTS): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CANCEL_BL EXECUTE-FUNCTION | custom:CANCEL_BL DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CANCEL_BL'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CANCEL_BL', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CANCEL_BL): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | UPD_CNTNR_STATUS EXECUTE-FUNCTION | custom:UPD_CNTNR_STATUS DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'UPD_CNTNR_STATUS'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'UPD_CNTNR_STATUS', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (UPD_CNTNR_STATUS): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | DEL_INDORSEMENT EXECUTE-FUNCTION | custom:DEL_INDORSEMENT DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'DEL_INDORSEMENT'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'DEL_INDORSEMENT', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (DEL_INDORSEMENT): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CANCEL_OLD_CNTN EXECUTE-FUNCTION | custom:CANCEL_OLD_CNTN DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CANCEL_OLD_CNTN'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CANCEL_OLD_CNTN', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CANCEL_OLD_CNTN): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD_04453 EXECUTE-FUNCTION | custom:CD_04453 DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD_04453'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD_04453', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD_04453): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | CD_04451 EXECUTE-FUNCTION | custom:CD_04451 DOCUMENT | FOS `:P2120_FUNCTION_CODE := 'CD_04451'; SPSS2120.CHECK_FUNCTION(FUNCTION_CODE => 'CD_04451', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);`; JS (1 line) | TMPLT EXECUTE_FUNCTION (CD_04451): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function |
| 2120 | FUNCTION CONFIRMED | custom:FUNCTION_CONFIRMED DOCUMENT | FOS `SPSS2120.CALL_FUNCTION(FUNCTION_CODE => :P2120_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, APP_ID => :APP_ID, P_CALL_URL => :P2120_CALL_URL, P_CALL_TARGET => :P2120_CALL_TARGET, P_FUNCTION_PENDING => :P2120_FUNCTION_PENDING);`; JS (1 line) | TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit), CALL_FORM of a list / module / SUPPORT_ENTRY / the record in the function mode, REP.Run_Product of a report |
| 2120 | SUPPORT_ENTRY DIALOG CLOSED | apexafterclosedialog DOCUMENT | FOS `SPSS2120.CHOSEN_DIALOG(FUNCTION_CODE => :P2120_FUNCTION_PENDING, P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_CURR_PORT_CD => :P_CURR_PORT_CD, G_LETTER_NBR => :G_LETTER_NBR, APP_ID => :APP_ID, P_CALL_URL => :P2120_CALL_URL);`; JS (1 line) | CALL_FORM(SUPPORT_ENTRY) return of the support functions: :GLOBAL.LETTER_NBR set -> CHOSEN_FUN + GO_ITEM |
| 2120 | DIALOG CLOSED | apexafterclosedialog DOCUMENT | Refresh VSSL_BLS; Refresh VSSL_CNTNRS; Refresh VSSL_BL_ITEMS; Refresh BL_OWNER; JS (1 line) | COMMIT of a detail block: the block lists are queried again (Forms keeps the blocks in step) |
| 212002 | BL_NBR WHEN-VALIDATE-ITEM | change P212002_BL_NBR | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BL_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212002_ROW_ID, P_BL_NBR => :P212002_BL_NBR));` | VSSL_BLS.BL_NBR.WHEN-VALIDATE-ITEM |
| 212002 | VSSL_BLS SHPG_AGNT_NBR WHEN-VALIDATE-ITEM | change P212002_SHPG_AGNT_NBR | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BLS_SHPG_AGNT_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212002_ROW_ID, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD));`; FOS `SPSS2120.BLS_AGNT_WHEN_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR, P_BL_STG_CD => :P212002_BL_STG_CD, P_PORT_TYPE => :P_PORT_TYPE, P_AGNT_ARBC_NAME => :P212002_AGNT_ARBC_NAME, P_PNLTY_STA_LOCKED => :P212002_PNLTY_STA_LOCKED);` | VSSL_BLS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (also after the Popup LOV) |
| 212002 | VSSL_BLS SHPMT_TYPE_CD WHEN-VALIDATE-ITEM | change P212002_SHPMT_TYPE_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BLS_SHPMT_TYPE_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_SHPMT_TYPE_CD => :P212002_SHPMT_TYPE_CD, P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR));`; FOS `SPSS2120.SHPMT_TYPE_WHEN_VALIDATE_ITEM(P_MFST_TYPE => :P212002_MFST_TYPE, P_SHPMT_TYPE_CD => :P212002_SHPMT_TYPE_CD, P_BL_CNTNRS_QTY => :P212002_BL_CNTNRS_QTY, P_CNTNRS_QTY_LOCKED => :P212002_CNTNRS_QTY_LOCKED);` | VSSL_BLS.SHPMT_TYPE_CD.WHEN-VALIDATE-ITEM |
| 212002 | OWNER_NBR WHEN-VALIDATE-ITEM | change P212002_OWNER_NBR | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.OWNER_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_OWNER_NBR => :P212002_OWNER_NBR));`; FOS `SPSS2120.OWNER_NBR_WHEN_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_OWNER_NBR => :P212002_OWNER_NBR, P_OWNR_NM => :P212002_OWNR_NM, P_IMPR_NBR => :P212002_IMPR_NBR);` | VSSL_BLS.OWNER_NBR.WHEN-VALIDATE-ITEM (also after the Popup LOV SHOW_BL_OWNERS) |
| 212002 | OWNR_NM WHEN-VALIDATE-ITEM | change P212002_OWNR_NM | FOS `SPSS2120.OWNR_NM_WHEN_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_OWNR_NM => :P212002_OWNR_NM, P_OWNER_NBR => :P212002_OWNER_NBR, P_CHOSEN_FUN => :P212002_CHOSEN_FUN);` | VSSL_BLS.OWNR_NM.WHEN-VALIDATE-ITEM |
| 212002 | VSSL_BLS IMPR_NBR WHEN-VALIDATE-ITEM | change P212002_IMPR_NBR | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BLS_IMPR_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_IMPR_NBR => :P212002_IMPR_NBR));`; FOS `SPSS2120.IMPR_NBR_WHEN_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_IMPR_NBR => :P212002_IMPR_NBR, P_OWNR_NM => :P212002_OWNR_NM);` | VSSL_BLS.IMPR_NBR.WHEN-VALIDATE-ITEM (also after the Popup LOV LOV_IMPR) |
| 212002 | FRGN_PORT_CD WHEN-VALIDATE-ITEM | change P212002_FRGN_PORT_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.FRGN_PORT_CD_VALIDATION(P_CTRY_CD => :P212002_CTRY_CD, P_FRGN_PORT_CD => :P212002_FRGN_PORT_CD));`; FOS `SPSS2120.FRGN_PORT_WHEN_VALIDATE_ITEM(P_CTRY_CD => :P212002_CTRY_CD, P_FRGN_PORT_CD => :P212002_FRGN_PORT_CD, P_PORT_ENG_NAME => :P212002_PORT_ENG_NAME);` | VSSL_BLS.FRGN_PORT_CD.WHEN-VALIDATE-ITEM |
| 212002 | BL_TOT_KG_WGT WHEN-VALIDATE-ITEM | change P212002_BL_TOT_KG_WGT | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BL_TOT_KG_WGT_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_BL_TOT_KG_WGT => :P212002_BL_TOT_KG_WGT));` | VSSL_BLS.BL_TOT_KG_WGT.WHEN-VALIDATE-ITEM |
| 212002 | BL_TOT_ITEMS WHEN-VALIDATE-ITEM | change P212002_BL_TOT_ITEMS | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BL_TOT_ITEMS_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_BL_TOT_ITEMS => :P212002_BL_TOT_ITEMS));`; FOS `SPSS2120.BL_TOT_ITEMS_VALIDATE_ITEM(P_MFST_TYPE => :P212002_MFST_TYPE, P_SHPMT_TYPE_CD => :P212002_SHPMT_TYPE_CD, P_BL_TOT_ITEMS => :P212002_BL_TOT_ITEMS, P_BL_TOT_KG_WGT => :P212002_BL_TOT_KG_WGT, P_BL_RMRKS => :P212002_BL_RMRKS, P_BL_CNTNRS_QTY => :P212002_BL_CNTNRS_QTY);` | VSSL_BLS.BL_TOT_ITEMS.WHEN-VALIDATE-ITEM |
| 212002 | BL_CNTNRS_QTY WHEN-VALIDATE-ITEM | change P212002_BL_CNTNRS_QTY | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BL_CNTNRS_QTY_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212002_BL_SEQ, P_BL_CNTNRS_QTY => :P212002_BL_CNTNRS_QTY));` | VSSL_BLS.BL_CNTNRS_QTY.WHEN-VALIDATE-ITEM |
| 212002 | VSSL_BLS STRG_LOC_CD WHEN-VALIDATE-ITEM | change P212002_STRG_LOC_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BLS_STRG_LOC_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_STRG_LOC_CD => :P212002_STRG_LOC_CD));` | VSSL_BLS.STRG_LOC_CD.WHEN-VALIDATE-ITEM |
| 212002 | VSSL_BLS CTRY_CD WHEN-VALIDATE-ITEM | change P212002_CTRY_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BLS_CTRY_CD_VALIDATION(P_CTRY_CD => :P212002_CTRY_CD));`; FOS `SPSS2120.BLS_CTRY_WHEN_VALIDATE_ITEM(P_CTRY_CD => :P212002_CTRY_CD, P_CRTY_ARBC_NAME => :P212002_CRTY_ARBC_NAME, P_FRGN_PORT_CD => :P212002_FRGN_PORT_CD, P_PORT_ENG_NAME => :P212002_PORT_ENG_NAME);` | VSSL_BLS.CTRY_CD.WHEN-VALIDATE-ITEM (the foreign port is cleared) |
| 212002 | DLVRY_PORT_CD WHEN-VALIDATE-ITEM | change P212002_DLVRY_PORT_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.DLVRY_PORT_CD_VALIDATION(P_DLVRY_PORT_CD => :P212002_DLVRY_PORT_CD));`; FOS `SPSS2120.DLVRY_PORT_WHEN_VALIDATE_ITEM(P_DLVRY_PORT_CD => :P212002_DLVRY_PORT_CD, P_PORT_NAME => :P212002_PORT_NAME);` | VSSL_BLS.DLVRY_PORT_CD.WHEN-VALIDATE-ITEM |
| 212002 | PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM | change P212002_PORT_CNTRCTR_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.PORT_CNTRCTR_CD_VALIDATION(P_PORT_CNTRCTR_CD => :P212002_PORT_CNTRCTR_CD));`; FOS `SPSS2120.CNTRCTR_WHEN_VALIDATE_ITEM(P_PORT_CNTRCTR_CD => :P212002_PORT_CNTRCTR_CD, P_PC_PORT_CNTRCTR_ANAME => :P212002_PC_PORT_CNTRCTR_ANAME);` | VSSL_BLS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM |
| 212002 | BUYER_NBR WHEN-VALIDATE-ITEM | change P212002_BUYER_NBR | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BUYER_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BUYER_NBR => :P212002_BUYER_NBR));`; FOS `SPSS2120.BUYER_NBR_WHEN_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_BUYER_NBR => :P212002_BUYER_NBR, P_BUYER_ARBC_NAME => :P212002_BUYER_ARBC_NAME, P_BUYER_ENG_NAME => :P212002_BUYER_ENG_NAME);` | VSSL_BLS.BUYER_NBR.WHEN-VALIDATE-ITEM |
| 212002 | BL_UNLD_DT WHEN-VALIDATE-ITEM | change P212002_BL_UNLD_DT | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.BL_UNLD_DT_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_UNLD_DT => :P212002_BL_UNLD_DT, P_CHOSEN_FUN => :P212002_CHOSEN_FUN));` | VSSL_BLS.BL_UNLD_DT.WHEN-VALIDATE-ITEM (date of the manifest unloading, days of MFST_DT_CHK_DAYS) |
| 212002 | TONS_QTY WHEN-VALIDATE-ITEM | change P212002_TONS_QTY | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.TONS_QTY_VALIDATION(P_MFST_TYPE => :P212002_MFST_TYPE, P_TONS_QTY => :P212002_TONS_QTY));` | VSSL_BLS.TONS_QTY.WHEN-VALIDATE-ITEM |
| 212002 | BARRELS_QTY WHEN-VALIDATE-ITEM | change P212002_BARRELS_QTY | ALERT when – $v('P212002_MFST_TYPE') == '3' && !(Number($v('P212002_BARRELS_QTY')) > 0) | VSSL_BLS.BARRELS_QTY.WHEN-VALIDATE-ITEM (oil: STR.DISPARBMSG(18,885,ERROR) without RAISE - message only) |
| 212002 | DELETE / CANCEL WHEN-BUTTON-PRESSED, Hide | click / ready | Confirm + Submit DELETE; Cancel Dialog; hide P0_ACTIONS | KEY-DELREC / EXIT |
| 212003 | VSSL_CNTNRS SHPG_AGNT_NBR WHEN-VALIDATE-ITEM | change P212003_SHPG_AGNT_NBR | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.CNTNRS_AGNT_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212003_ROW_ID, P_SHPG_AGNT_NBR => :P212003_SHPG_AGNT_NBR));`; FOS `SPSS2120.CNTNRS_AGNT_VALIDATE_ITEM(P_SHPG_AGNT_NBR => :P212003_SHPG_AGNT_NBR, P_AGNT_ARBC_NAME => :P212003_AGNT_ARBC_NAME);` | VSSL_CNTNRS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM |
| 212003 | CNTNR_MRK WHEN-VALIDATE-ITEM | change P212003_CNTNR_MRK | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.CNTNR_MRK_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ROW_ID => :P212003_ROW_ID, P_CNTNR_MRK => :P212003_CNTNR_MRK));` | VSSL_CNTNRS.CNTNR_MRK.WHEN-VALIDATE-ITEM |
| 212003 | CNTNR_TYPE_CD WHEN-VALIDATE-ITEM | change P212003_CNTNR_TYPE_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.CNTNR_TYPE_CD_VALIDATION(P_CNTNR_TYPE_CD => :P212003_CNTNR_TYPE_CD));`; FOS `SPSS2120.CNTNR_TYPE_WHEN_VALIDATE_ITEM(P_CNTNR_TYPE_CD => :P212003_CNTNR_TYPE_CD, P_CNTNR_TYPE => :P212003_CNTNR_TYPE, P_ACTL_TARE_WT => :P212003_ACTL_TARE_WT, P_MIN_TARE_WGT => :P212003_MIN_TARE_WGT);` | VSSL_CNTNRS.CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (also after the Popup LOV LOV_CNTNR_TYPES) |
| 212003 | ACTL_TARE_WT WHEN-VALIDATE-ITEM | change P212003_ACTL_TARE_WT | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.ACTL_TARE_WT_VALIDATION(P_CNTNR_TYPE_CD => :P212003_CNTNR_TYPE_CD, P_ACTL_TARE_WT => :P212003_ACTL_TARE_WT));`; FOS `SPSS2120.ACTL_TARE_WT_VALIDATE_ITEM(P_SHPMT_TYPE_CD => :P212003_SHPMT_TYPE_CD, P_ACTL_TARE_WT => :P212003_ACTL_TARE_WT, P_GOODS_WT => :P212003_GOODS_WT);` | VSSL_CNTNRS.ACTL_TARE_WT.WHEN-VALIDATE-ITEM |
| 212003 | VSSL_CNTNRS STRG_LOC_CD WHEN-VALIDATE-ITEM | change P212003_STRG_LOC_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.CNTNRS_RECORD_VALIDATION(P_SHPMT_TYPE_CD => :P212003_SHPMT_TYPE_CD, P_STRG_LOC_CD => :P212003_STRG_LOC_CD));` | VSSL_CNTNRS.STRG_LOC_CD.WHEN-VALIDATE-ITEM |
| 212003 | GOODS_WT WHEN-VALIDATE-ITEM | change P212003_GOODS_WT | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.GOODS_WT_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_SEQ => :P212003_CNTNR_SEQ, P_SHPMT_TYPE_CD => :P212003_SHPMT_TYPE_CD, P_GOODS_WT => :P212003_GOODS_WT));` | VSSL_CNTNRS.GOODS_WT.WHEN-VALIDATE-ITEM |
| 212003 | DELETE / CANCEL WHEN-BUTTON-PRESSED, Hide | click / ready | Confirm + Submit DELETE; Cancel Dialog; hide P0_ACTIONS | KEY-DELREC / EXIT |
| 212004 | GDS_TYPE_CD WHEN-VALIDATE-ITEM | change P212004_GDS_TYPE_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.GDS_TYPE_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_GDS_TYPE_CD => :P212004_GDS_TYPE_CD, P_ITEM_MARK => :P212004_ITEM_MARK));`; FOS `SPSS2120.GDS_TYPE_WHEN_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_GDS_TYPE_CD => :P212004_GDS_TYPE_CD, P_GDS_TYPE_DESC => :P212004_GDS_TYPE_DESC, P_MARK_REQUIRED => :P212004_MARK_REQUIRED, P_PKG_TYPE_CD => :P212004_PKG_TYPE_CD, P_PKG_TYPE_DESC => :P212004_PKG_TYPE_DESC, P_ACTL_QTY => :P212004_ACTL_QTY, P_REGSTRD_QTY => :P212004_REGSTRD_QTY, P_CHOSEN_FUN => :P212004_CHOSEN_FUN);` | VSSL_BL_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM (also after the Popup LOV) |
| 212004 | ITEM_MARK WHEN-VALIDATE-ITEM | change P212004_ITEM_MARK | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.GDS_TYPE_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_GDS_TYPE_CD => :P212004_GDS_TYPE_CD, P_ITEM_MARK => :P212004_ITEM_MARK));` | VSSL_BL_ITEMS.ITEM_MARK.WHEN-VALIDATE-ITEM (18-891) |
| 212004 | PKG_TYPE_CD WHEN-VALIDATE-ITEM | change P212004_PKG_TYPE_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.PKG_TYPE_CD_VALIDATION(P_PKG_TYPE_CD => :P212004_PKG_TYPE_CD));`; FOS `SPSS2120.PKG_TYPE_WHEN_VALIDATE_ITEM(P_PKG_TYPE_CD => :P212004_PKG_TYPE_CD, P_PKG_TYPE_DESC => :P212004_PKG_TYPE_DESC);` | VSSL_BL_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM |
| 212004 | VSSL_BL_ITEMS CNTNR_SEQ WHEN-VALIDATE-ITEM | change P212004_CNTNR_SEQ | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.ITEMS_CNTNR_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_CNTNR_SEQ => :P212004_CNTNR_SEQ));`; FOS `SPSS2120.ITEMS_CNTNR_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_CNTNR_SEQ => :P212004_CNTNR_SEQ, P_L_VC_CNTNR_MRK => :P212004_L_VC_CNTNR_MRK, P_L_VC_CNTNR_TYPE_CD => :P212004_L_VC_CNTNR_TYPE_CD, P_L_CNTT_CNTNR_TYPE => :P212004_L_CNTT_CNTNR_TYPE, P_L_VC_SHPG_AGNT_NBR => :P212004_L_VC_SHPG_AGNT_NBR, P_STRG_LOC_CD => :P212004_STRG_LOC_CD, P_STRG_LOC_LOCKED => :P212004_STRG_LOC_LOCKED);` | VSSL_BL_ITEMS.CNTNR_SEQ.WHEN-VALIDATE-ITEM (also after the Popup LOV) |
| 212004 | L_VC_CNTNR_MRK WHEN-VALIDATE-ITEM | change P212004_L_VC_CNTNR_MRK | FOS `SPSS2120.CNTNR_MRK_WHEN_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_L_VC_CNTNR_MRK => :P212004_L_VC_CNTNR_MRK, P_CNTNR_SEQ => :P212004_CNTNR_SEQ, P_L_VC_CNTNR_TYPE_CD => :P212004_L_VC_CNTNR_TYPE_CD, P_L_CNTT_CNTNR_TYPE => :P212004_L_CNTT_CNTNR_TYPE);` | VSSL_BL_ITEMS.L_VC_CNTNR_MRK.WHEN-VALIDATE-ITEM |
| 212004 | REGSTRD_QTY WHEN-VALIDATE-ITEM | change P212004_REGSTRD_QTY | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.REGSTRD_QTY_VALIDATION(P_REGSTRD_QTY => :P212004_REGSTRD_QTY));`; FOS `SPSS2120.REGSTRD_QTY_VALIDATE_ITEM(P_REGSTRD_QTY => :P212004_REGSTRD_QTY, P_ACTL_QTY => :P212004_ACTL_QTY, P_QTY_BALC => :P212004_QTY_BALC);` | VSSL_BL_ITEMS.REGSTRD_QTY.WHEN-VALIDATE-ITEM |
| 212004 | ACTL_QTY WHEN-VALIDATE-ITEM | change P212004_ACTL_QTY | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.ACTL_QTY_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_ACTL_QTY => :P212004_ACTL_QTY));`; Set Value P212004_QTY_BALC | VSSL_BL_ITEMS.ACTL_QTY.WHEN-VALIDATE-ITEM (QTY_BALC := ACTL_QTY) |
| 212004 | REGSTRD_WT WHEN-VALIDATE-ITEM | change P212004_REGSTRD_WT | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.REGSTRD_WT_VALIDATION(P_REGSTRD_WT => :P212004_REGSTRD_WT));`; FOS `SPSS2120.REGSTRD_WT_VALIDATE_ITEM(P_REGSTRD_WT => :P212004_REGSTRD_WT, P_ACTL_WGT => :P212004_ACTL_WGT, P_WT_BALC => :P212004_WT_BALC);` | VSSL_BL_ITEMS.REGSTRD_WT.WHEN-VALIDATE-ITEM |
| 212004 | ACTL_WGT WHEN-VALIDATE-ITEM | change P212004_ACTL_WGT | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.ACTL_WGT_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_ITEM_SEQ => :P212004_ITEM_SEQ, P_CNTNR_SEQ => :P212004_CNTNR_SEQ, P_ACTL_WGT => :P212004_ACTL_WGT, P_ITEM_WT => :P212004_ITEM_WT));`; Set Value P212004_WT_BALC | VSSL_BL_ITEMS.ACTL_WGT.WHEN-VALIDATE-ITEM (WT_BALC := ACTL_WGT) |
| 212004 | VSSL_BL_ITEMS STRG_LOC_CD WHEN-VALIDATE-ITEM | change P212004_STRG_LOC_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.ITEMS_STRG_LOC_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P212004_BL_SEQ, P_STRG_LOC_CD => :P212004_STRG_LOC_CD));` | VSSL_BL_ITEMS.STRG_LOC_CD.WHEN-VALIDATE-ITEM |
| 212004 | DELETE / CANCEL WHEN-BUTTON-PRESSED, Hide | click / ready | Confirm + Submit DELETE; Cancel Dialog; hide P0_ACTIONS | KEY-DELREC / EXIT |
| 212005 | BL_OWNER IMPR_NBR WHEN-VALIDATE-ITEM | change P212005_IMPR_NBR | FOS `SPSS2120.OWNER_IMPR_WHEN_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_IMPR_NBR => :P212005_IMPR_NBR, P_ARBC_IMPR_NAME => :P212005_ARBC_IMPR_NAME);` | BL_OWNER.IMPR_NBR.WHEN-VALIDATE-ITEM (CGFK$CHK_BL_OWNER_BO_IMP_FK) |
| 212005 | FP_CTRY_CD WHEN-VALIDATE-ITEM | change P212005_FP_CTRY_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.FP_CTRY_CD_VALIDATION(P_FP_CTRY_CD => :P212005_FP_CTRY_CD));`; FOS `SPSS2120.FP_CTRY_WHEN_VALIDATE_ITEM(P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_CRTY_ARBC_NAME => :P212005_CRTY_ARBC_NAME);` | BL_OWNER.FP_CTRY_CD.WHEN-VALIDATE-ITEM |
| 212005 | FP_PORT_CD WHEN-VALIDATE-ITEM | change P212005_FP_PORT_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.FP_PORT_CD_VALIDATION(P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_FP_PORT_CD => :P212005_FP_PORT_CD));`; FOS `SPSS2120.FP_PORT_WHEN_VALIDATE_ITEM(P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_FP_PORT_CD => :P212005_FP_PORT_CD, P_FP_PORT_ENG_NAME => :P212005_FP_PORT_ENG_NAME);` | BL_OWNER.FP_PORT_CD.WHEN-VALIDATE-ITEM |
| 212005 | CITY_CD WHEN-VALIDATE-ITEM | change P212005_CITY_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2120.CITY_CD_VALIDATION(P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_CITY_CD => :P212005_CITY_CD));`; FOS `SPSS2120.CITY_CD_WHEN_VALIDATE_ITEM(P_FP_CTRY_CD => :P212005_FP_CTRY_CD, P_CITY_CD => :P212005_CITY_CD, P_CITY_ARB_NAME => :P212005_CITY_ARB_NAME);` | BL_OWNER.CITY_CD.WHEN-VALIDATE-ITEM |
| 212005 | DELETE / CANCEL WHEN-BUTTON-PRESSED, Hide | click / ready | Confirm + Submit DELETE; Cancel Dialog; hide P0_ACTIONS | KEY-DELREC / EXIT |

## 11. Text Messages (constraint names, f345 error handler)

A constraint whose name another form already uses for its ORA-02292 (delete) text gets the suffix of its error (`VB_OBYR_FK_02291`): `FORMS_APX` 005 `apex_error_handler` looks up `<constraint>_<ORA code>` first, then `<constraint>`; APEX allows one Text Message per name and language (WWV_FLOW_MESSAGES$_UQ).

| Name | Text | Source |
|---|---|---|
| VB_VM_FK | رقم المانفيست غير صحيح | VSSL_BLS.ON-ERROR (ORA-02291) |
| VB_SHAG_FK | لا يوجد وكيل شحن مسجل بهذا الرقم | VSSL_BLS.ON-ERROR (ORA-02291) |
| VB_SDP_FK | لا يوجد جمرك بهذا الرمز | VSSL_BLS.ON-ERROR (ORA-02291) |
| VB_OBYR_FK_02291 | لم يمكن الوصول الى المشتري مسجل بهذا الرقم | VSSL_BLS.ON-ERROR (ORA-02291) |
| VB_MPC_FK | هذا متعهد التفريغ غير موجود | VSSL_BLS.ON-ERROR (ORA-02291, MSGGETTEXT 13) |
| VB_FP_FK | لا يوجد ميناء شحن خارجي بهذا الرمز | VSSL_BLS.ON-ERROR (ORA-02291) |
| VB_DCLTN_FK | لا يوجد بيان استيراد بهذا الرقم | VSSL_BLS.ON-ERROR (ORA-02291) |
| VB_BO_FK | لا يوجد مالك بوليصة بهذا الرقم ضمن المانفيست الحالي | VSSL_BLS.ON-ERROR (ORA-02291) |
| VB_SD_FK | لا يوجد بيان إحصائي بهذا الرقم | VSSL_BLS.ON-ERROR (ORA-02291) |
| VC_VM_FK | لا يوجد مانفيست بهذا الرقم في هذا التاريخ | VSSL_CNTNRS.ON-ERROR (ORA-02291) |
| VC_SHAG_FK | لا يوجد وكيل شحن بهذا الرقم | VSSL_CNTNRS.ON-ERROR (ORA-02291) |
| VC_CT_FK_02291 | لا يوجد نوع حاوية بهذا الرمز | VSSL_CNTNRS.ON-ERROR (ORA-02291) |
| VBI_VC_FK | لا يوجد حاوية بهذا المسلسل | VSSL_BL_ITEMS.ON-ERROR (ORA-02291) |
| VBI_VB_FK | لا يوجد بوليصة بهذا الرقم | VSSL_BL_ITEMS.ON-ERROR (ORA-02291) |
| VBI_SGT_FK_02291 | لا يوجد نوع بضاعة بهذا الرمز | VSSL_BL_ITEMS.ON-ERROR (ORA-02291) |
| VBI_PT_FK | لا يوجد وحدة تعبئة بهذا الرمز | VSSL_BL_ITEMS.ON-ERROR (ORA-02291) |
| BO_IMP_FK | هذا المستــــــورد غير موجود | BL_OWNER.ON-ERROR (ORA-02291, MSGGETTEXT 13) |
| BO_FP_FK | هذا بلــد التسليـم,ميناء التسليم غير موجود | BL_OWNER.ON-ERROR (ORA-02291, MSGGETTEXT 13) |
| BO_CT_FK | لا يوجد مدينة بهذا الرقم | BL_OWNER.ON-ERROR (ORA-02291) |
| SDO_BO_FK | لا يمكن حذف  مالك البوليصة طالما أن التابع اذن التسليم موجود | BL_OWNER.ON-ERROR (ORA-02292, MSGGETTEXT 5) |
| DSD_BO_FK | لا يمكن حذف  مالك البوليصة طالما أن التابع اذن التسليم موجود | BL_OWNER.ON-ERROR (ORA-02292, MSGGETTEXT 5) |

## 12. Navigation

| From | To | How |
|---|---|---|
| menu (P_MFST_TYPE, P_MOSAFANEH) | 2120 | navigation link (TODO menu owner) |
| SPSS2110 CD20_OPEN_DTLS_FRM | 2120 | application items P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT / P_MFST_STAT (set by SPSS2110 003; stage <= 1: 18-810 on 2110) |
| page 0 SEARCH / MFST_NBR (several) | 212001 | f345 search dialog |
| 212001 row link | 2120 | `P0_PAGE_PK` = URL-safe ROWID (decoded by `P0_PAGE_PK CHECK`) |
| 2120 grid link / add button | 212002 – 212005 | modal dialog; `P2120nn_ROW_ID` = URL-safe ROWID (process `ROW_ID FROM URL`) |
| dialog CREATE / SAVE / DELETE | 2120 | Close Dialog → DA `DIALOG CLOSED` refreshes the four grids and shows the message |
| 2120 after EXECUTE_QUERY | 2120 | branch "stay in the form" |

## 13. Application items

| Item | Created by | Source |
|---|---|---|
| P_MFST_PORT_CD | this export | :PARAMETER.P_MFST_PORT_CD (manifest of the caller - SPSS2110 CD20_OPEN_DTLS_FRM; used once) |
| P_MFST_NBR | this export | :PARAMETER.P_MFST_NBR (manifest of the caller; used once) |
| P_MFST_DT | this export | :PARAMETER.P_MFST_DT (manifest of the caller, Hijri text; used once) |
| P_MFST_STAT | this export | :PARAMETER.P_MFST_STAT (stage of the caller's manifest: <= 1 -> 18-810) |
| P_MOSAFANEH | this export | :PARAMETER.P_MOSAFANEH (transshipment menu entry: 1 = manifests with a BL in the transshipment yard, X-ray transfer items; set by the navigation link) |
| P_MFST_TYPE, P_SHPG_AGNT_NBR, P_JOB_ID | SPSS2110 export | menu / login |
| SSO_APP_USER, P_CURR_PORT_CD, P_GLOBAL_V_WS_ID, V_USR_TYPE, P_PORT_TYPE, G_LAST_PAGE | f345 | login / application processes |

## 14. Traceability (Forms object → APEX)

1052 objects: DROPPED 445, MAPPED 604, TODO 3.

| # | Forms object type | Forms object | APEX component | APEX name | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|---|
| 1 | TRIGGER | FORM.KEY-EDIT | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 2 | TRIGGER | FORM.KEY-DUPREC | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 3 | TRIGGER | FORM.PRE-FORM | – | – | – | – | DROPPED | Designer globals (CG$SPSS2120_QA_GLOBALS) / OLB frame |
| 4 | TRIGGER | FORM.WHEN-NEW-FORM-INSTANCE | PROCESS | PARAMETERS ENTRY | 2120 | SPSS2120.PARAMETERS_ENTRY | MAPPED |  |
| 5 | TRIGGER | FORM.WHEN-WINDOW-ACTIVATED | – | – | – | – | DROPPED | window focus |
| 6 | TRIGGER | FORM.KEY-ENTQRY | PAGE | SPSS2120_SEARCH (212001) | 212001 | – | MAPPED | page 0 SEARCH |
| 7 | TRIGGER | FORM.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 8 | TRIGGER | FORM.ON-MESSAGE | – | – | – | – | DROPPED | Forms message filter |
| 9 | TRIGGER | FORM.KEY-CLRBLK | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 10 | TRIGGER | FORM.KEY-DELREC | PROCESS | DELETE CONFIRM | 212003 | SPSS2120.VSSL_CNTNRS | MAPPED |  |
| 11 | TRIGGER | FORM.KEY-F5 | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 12 | TRIGGER | FORM.KEY-F4 | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 13 | TRIGGER | FORM.KEY-NXTREC | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 14 | TRIGGER | FORM.KEY-PRVREC | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 15 | TRIGGER | FORM.KEY-DOWN | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 16 | TRIGGER | FORM.KEY-UP | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 17 | TRIGGER | FORM.KEY-SCRUP | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 18 | TRIGGER | FORM.KEY-SCRDOWN | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 19 | TRIGGER | FORM.KEY-PRINT | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 20 | TRIGGER | FORM.KEY-EXIT | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 21 | TRIGGER | FORM.WHEN-MOUSE-DOWN | – | – | – | – | DROPPED | OLB mouse handling |
| 22 | TRIGGER | FORM.KEY-EXEQRY | PAGE | SPSS2120_SEARCH (212001) | 212001 | – | MAPPED | page 0 SEARCH |
| 23 | TRIGGER | FORM.KEY-F9 | REGION | FUNCS (page 0 drawer, list Page Functions) | 0 | SPSS2120.ADJ_FUNS | MAPPED | phase 2 (2026-11-30): functions drawer of page 2120 (SPSS2120.CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS) |
| 24 | TRIGGER | FORM.WHEN-TIMER-EXPIRED | – | – | – | – | DROPPED | EDI ticker timer (dropped, IMPR1110 decision) |
| 25 | TRIGGER | FORM.KEY-HELP | – | – | – | – | DROPPED | Designer help file |
| 26 | TRIGGER | FORM.WHEN-NEW-BLOCK-INSTANCE | – | – | – | – | DROPPED | navigation between blocks (tabs / dialogs) |
| 27 | TRIGGER | FORM.ON-CLEAR-DETAILS | – | – | – | – | DROPPED | master-detail coordination: the grids query on the manifest key (region SQL) |
| 28 | TRIGGER | FORM.ON-POPULATE-DETAILS | – | – | – | – | DROPPED | idem |
| 29 | TRIGGER | FORM.KEY-CQUERY | PAGE | SPSS2120_SEARCH (212001) | 212001 | – | MAPPED | page 0 SEARCH |
| 30 | TRIGGER | FORM.KEY-CLRREC | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 31 | TRIGGER | FORM.KEY-NXTKEY | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 32 | TRIGGER | FORM.KEY-MENU | REGION | FUNCS (page 0 drawer, list Page Functions) | 0 | SPSS2120.ADJ_FUNS | MAPPED | phase 2 (2026-11-30): functions drawer of page 2120 (SPSS2120.CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS) |
| 33 | TRIGGER | FORM.KEY-CLRFRM | – | – | – | – | DROPPED | Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation) |
| 34 | TRIGGER | FORM.WHEN-TAB-PAGE-CHANGED | – | – | – | – | DROPPED | Forms tab navigation (Tabs Container) |
| 35 | TRIGGER | FORM.POST-DATABASE-COMMIT | PACKAGE | SPSS2120.DISABLE_MAFAME | – | SPSS2120.DISABLE_MAFAME | MAPPED |  |
| 36 | TRIGGER | LSIDE.FN1.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 37 | TRIGGER | LSIDE.FN1.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 38 | TRIGGER | LSIDE.FN1.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 39 | TRIGGER | LSIDE.FN50.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 40 | TRIGGER | LSIDE.FN50.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 41 | TRIGGER | LSIDE.FN50.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 42 | TRIGGER | LSIDE.FN2.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 43 | TRIGGER | LSIDE.FN2.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 44 | TRIGGER | LSIDE.FN2.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 45 | TRIGGER | LSIDE.FN49.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 46 | TRIGGER | LSIDE.FN49.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 47 | TRIGGER | LSIDE.FN49.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 48 | TRIGGER | LSIDE.FN3.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 49 | TRIGGER | LSIDE.FN3.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 50 | TRIGGER | LSIDE.FN3.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 51 | TRIGGER | LSIDE.FN48.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 52 | TRIGGER | LSIDE.FN48.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 53 | TRIGGER | LSIDE.FN48.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 54 | TRIGGER | LSIDE.FN4.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 55 | TRIGGER | LSIDE.FN4.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 56 | TRIGGER | LSIDE.FN4.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 57 | TRIGGER | LSIDE.FN47.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 58 | TRIGGER | LSIDE.FN47.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 59 | TRIGGER | LSIDE.FN47.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 60 | TRIGGER | LSIDE.FN5.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 61 | TRIGGER | LSIDE.FN5.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 62 | TRIGGER | LSIDE.FN5.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 63 | TRIGGER | LSIDE.FN46.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 64 | TRIGGER | LSIDE.FN46.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 65 | TRIGGER | LSIDE.FN46.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 66 | TRIGGER | LSIDE.FN6.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 67 | TRIGGER | LSIDE.FN6.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 68 | TRIGGER | LSIDE.FN6.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 69 | TRIGGER | LSIDE.FN45.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 70 | TRIGGER | LSIDE.FN45.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 71 | TRIGGER | LSIDE.FN45.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 72 | TRIGGER | LSIDE.FN7.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 73 | TRIGGER | LSIDE.FN7.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 74 | TRIGGER | LSIDE.FN7.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 75 | TRIGGER | LSIDE.FN44.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 76 | TRIGGER | LSIDE.FN44.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 77 | TRIGGER | LSIDE.FN44.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 78 | TRIGGER | LSIDE.FN8.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 79 | TRIGGER | LSIDE.FN8.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 80 | TRIGGER | LSIDE.FN8.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 81 | TRIGGER | LSIDE.FN43.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 82 | TRIGGER | LSIDE.FN43.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 83 | TRIGGER | LSIDE.FN43.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 84 | TRIGGER | LSIDE.FN9.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 85 | TRIGGER | LSIDE.FN9.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 86 | TRIGGER | LSIDE.FN9.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 87 | TRIGGER | LSIDE.FN42.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 88 | TRIGGER | LSIDE.FN42.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 89 | TRIGGER | LSIDE.FN42.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 90 | TRIGGER | LSIDE.FN10.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 91 | TRIGGER | LSIDE.FN10.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 92 | TRIGGER | LSIDE.FN10.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 93 | TRIGGER | LSIDE.FN41.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 94 | TRIGGER | LSIDE.FN41.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 95 | TRIGGER | LSIDE.FN41.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 96 | TRIGGER | LSIDE.FN11.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 97 | TRIGGER | LSIDE.FN11.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 98 | TRIGGER | LSIDE.FN11.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 99 | TRIGGER | LSIDE.FN40.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 100 | TRIGGER | LSIDE.FN40.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 101 | TRIGGER | LSIDE.FN40.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 102 | TRIGGER | LSIDE.FN12.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 103 | TRIGGER | LSIDE.FN12.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 104 | TRIGGER | LSIDE.FN12.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 105 | TRIGGER | LSIDE.FN39.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 106 | TRIGGER | LSIDE.FN39.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 107 | TRIGGER | LSIDE.FN39.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 108 | TRIGGER | LSIDE.FN13.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 109 | TRIGGER | LSIDE.FN13.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 110 | TRIGGER | LSIDE.FN13.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 111 | TRIGGER | LSIDE.FN38.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 112 | TRIGGER | LSIDE.FN38.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 113 | TRIGGER | LSIDE.FN38.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 114 | TRIGGER | LSIDE.FN14.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 115 | TRIGGER | LSIDE.FN14.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 116 | TRIGGER | LSIDE.FN14.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 117 | TRIGGER | LSIDE.FN37.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 118 | TRIGGER | LSIDE.FN37.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 119 | TRIGGER | LSIDE.FN37.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 120 | TRIGGER | LSIDE.FN15.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 121 | TRIGGER | LSIDE.FN15.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 122 | TRIGGER | LSIDE.FN15.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 123 | TRIGGER | LSIDE.FN36.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 124 | TRIGGER | LSIDE.FN36.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 125 | TRIGGER | LSIDE.FN36.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 126 | TRIGGER | LSIDE.FN16.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 127 | TRIGGER | LSIDE.FN16.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 128 | TRIGGER | LSIDE.FN16.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 129 | TRIGGER | LSIDE.FN17.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 130 | TRIGGER | LSIDE.FN17.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 131 | TRIGGER | LSIDE.FN17.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 132 | TRIGGER | LSIDE.FN34.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 133 | TRIGGER | LSIDE.FN34.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 134 | TRIGGER | LSIDE.FN34.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 135 | TRIGGER | LSIDE.FN35.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 136 | TRIGGER | LSIDE.FN35.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 137 | TRIGGER | LSIDE.FN35.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 138 | TRIGGER | LSIDE.FN18.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 139 | TRIGGER | LSIDE.FN18.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 140 | TRIGGER | LSIDE.FN18.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 141 | TRIGGER | LSIDE.FN33.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 142 | TRIGGER | LSIDE.FN33.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 143 | TRIGGER | LSIDE.FN33.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 144 | TRIGGER | LSIDE.FN19.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 145 | TRIGGER | LSIDE.FN19.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 146 | TRIGGER | LSIDE.FN19.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 147 | TRIGGER | LSIDE.FN32.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 148 | TRIGGER | LSIDE.FN32.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 149 | TRIGGER | LSIDE.FN32.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 150 | TRIGGER | LSIDE.FN20.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 151 | TRIGGER | LSIDE.FN20.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 152 | TRIGGER | LSIDE.FN20.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 153 | TRIGGER | LSIDE.FN31.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 154 | TRIGGER | LSIDE.FN31.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 155 | TRIGGER | LSIDE.FN31.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 156 | TRIGGER | LSIDE.FN21.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 157 | TRIGGER | LSIDE.FN21.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 158 | TRIGGER | LSIDE.FN21.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 159 | TRIGGER | LSIDE.FN30.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 160 | TRIGGER | LSIDE.FN30.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 161 | TRIGGER | LSIDE.FN30.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 162 | TRIGGER | LSIDE.FN22.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 163 | TRIGGER | LSIDE.FN22.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 164 | TRIGGER | LSIDE.FN22.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 165 | TRIGGER | LSIDE.FN29.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 166 | TRIGGER | LSIDE.FN29.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 167 | TRIGGER | LSIDE.FN29.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 168 | TRIGGER | LSIDE.FN23.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 169 | TRIGGER | LSIDE.FN23.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 170 | TRIGGER | LSIDE.FN23.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 171 | TRIGGER | LSIDE.FN28.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 172 | TRIGGER | LSIDE.FN28.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 173 | TRIGGER | LSIDE.FN28.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 174 | TRIGGER | LSIDE.FN24.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 175 | TRIGGER | LSIDE.FN24.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 176 | TRIGGER | LSIDE.FN24.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 177 | TRIGGER | LSIDE.FN27.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 178 | TRIGGER | LSIDE.FN27.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 179 | TRIGGER | LSIDE.FN27.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 180 | TRIGGER | LSIDE.FN25.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 181 | TRIGGER | LSIDE.FN25.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 182 | TRIGGER | LSIDE.FN25.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 183 | TRIGGER | LSIDE.FN26.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 184 | TRIGGER | LSIDE.FN26.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 185 | TRIGGER | LSIDE.FN26.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 186 | TRIGGER | EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 187 | TRIGGER | TITLE.CGSO$CHAR_ARB_ED.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 188 | TRIGGER | TITLE.CGSO$CHAR_ARB_DO_ENB_Y.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 189 | TRIGGER | TITLE.CGSO$CHAR_ARB_MLINE.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 190 | TRIGGER | TITLE.CGSO$CHAR_ARB.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 191 | TRIGGER | TITLE.CGSO$CHAR_ARB_DO.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 192 | TRIGGER | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 193 | TRIGGER | TOOLBAR.KEY-DOWN | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 194 | TRIGGER | TOOLBAR.KEY-UP | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 195 | TRIGGER | TOOLBAR.KEY-NEXT-ITEM | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 196 | TRIGGER | TOOLBAR.SAVE.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 197 | TRIGGER | TOOLBAR.CLEAR_ALL.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 198 | TRIGGER | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 199 | TRIGGER | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 200 | TRIGGER | TOOLBAR.ENTER.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 201 | TRIGGER | TOOLBAR.EXECUTE.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 202 | TRIGGER | TOOLBAR.REMOVE.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 203 | TRIGGER | TOOLBAR.LIST_VALUE.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 204 | TRIGGER | TOOLBAR.HELP.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 205 | TRIGGER | TOOLBAR.LAST_REC.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 206 | TRIGGER | TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 207 | TRIGGER | TOOLBAR.FIRST_REC.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 208 | TRIGGER | TOOLBAR.PAGE_UP.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 209 | TRIGGER | TOOLBAR.PAGE_DOWN.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 210 | TRIGGER | TOOLBAR.FUN_BUT.WHEN-MOUSE-UP | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 211 | TRIGGER | TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – | – | DROPPED | OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0) |
| 212 | TRIGGER | VSSL_MFSTS.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 213 | TRIGGER | VSSL_MFSTS.POST-QUERY | PROCESS | POST-QUERY | 2120 | SPSS2120.POST_QUERY | MAPPED |  |
| 214 | TRIGGER | VSSL_MFSTS.KEY-HELP | – | – | – | – | DROPPED | Designer help file |
| 215 | TRIGGER | VSSL_MFSTS.PRE-DELETE | – | – | – | – | DROPPED | header VSSL_MFSTS is query only in this form (no insert / update / delete); ENABLE_MAFAME of the detail DML is in their PRE-* members |
| 216 | TRIGGER | VSSL_MFSTS.PRE-INSERT | – | – | – | – | DROPPED | header VSSL_MFSTS is query only in this form (no insert / update / delete); ENABLE_MAFAME of the detail DML is in their PRE-* members |
| 217 | TRIGGER | VSSL_MFSTS.PRE-RECORD | PROCESS | POST-QUERY (CHECK_MFST_CNTNRS) + display conditions (SETUP_MNSFT_TYPE) | 2120 | SPSS2120.POST_QUERY | MAPPED |  |
| 218 | TRIGGER | VSSL_MFSTS.PRE-UPDATE | – | – | – | – | DROPPED | header VSSL_MFSTS is query only in this form (no insert / update / delete); ENABLE_MAFAME of the detail DML is in their PRE-* members |
| 219 | TRIGGER | VSSL_MFSTS.WHEN-CREATE-RECORD | PROCESS | WHEN-CREATE-RECORD | 2120 | SPSS2120.WHEN_CREATE_RECORD | MAPPED |  |
| 220 | TRIGGER | VSSL_MFSTS.NO_SET_FLAG.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 221 | TRIGGER | VSSL_MFSTS.L_SHP_NTLY_CTRY_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 222 | TRIGGER | VSSL_MFSTS.PORT_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 223 | TRIGGER | VSSL_MFSTS.PORT_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 224 | TRIGGER | VSSL_MFSTS.MFST_TYPE.WHEN-VALIDATE-ITEM | REGION | display conditions on MFST_TYPE (SETUP_MNSFT_TYPE) | – | – | MAPPED | MFST_TYPE not entrable; CGUV key check dropped (query only) |
| 225 | TRIGGER | VSSL_MFSTS.MFST_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 226 | TRIGGER | VSSL_MFSTS.MFST_NBR.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | CGUV$CHK_KEYS_ON_VAL_FLD unique key check of a new header (query only) |
| 227 | TRIGGER | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM | PROCESS | EXECUTE-QUERY | 2120 | SPSS2120.PRE_QUERY | MAPPED |  |
| 228 | TRIGGER | VSSL_MFSTS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 229 | TRIGGER | VSSL_MFSTS.MFST_YEAR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 230 | TRIGGER | VSSL_MFSTS.MFST_DT.KEY-LISTVAL | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 231 | TRIGGER | VSSL_MFSTS.MFST_DT.KEY-F4 | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 232 | TRIGGER | VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 233 | TRIGGER | VSSL_MFSTS.MFST_DT.KEY-NEXT-ITEM | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 234 | TRIGGER | VSSL_MFSTS.MFST_G_DT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 235 | TRIGGER | VSSL_MFSTS.SHPG_AGNT_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 236 | TRIGGER | VSSL_MFSTS.AGNT_ARBC_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 237 | TRIGGER | VSSL_MFSTS.SHIP_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 238 | TRIGGER | VSSL_MFSTS.L_SHP_VSSL_ARBC_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 239 | TRIGGER | VSSL_MFSTS.TRNFR_SRCE_PORT_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 240 | TRIGGER | VSSL_MFSTS.EDI_STA_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 241 | TRIGGER | VSSL_MFSTS.EDI_STA_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 242 | TRIGGER | VSSL_BLS.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 243 | TRIGGER | VSSL_BLS.POST-QUERY | PROCESS | VSSL_BLS POST-QUERY | 212002 | SPSS2120.VSSL_BLS_POST_QUERY | MAPPED |  |
| 244 | TRIGGER | VSSL_BLS.PRE-QUERY | – | – | – | – | DROPPED | CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page |
| 245 | TRIGGER | VSSL_BLS.PRE-DELETE | PROCESS | VSSL_BLS PRE-DELETE | 212002 | SPSS2120.VSSL_BLS_PRE_DELETE | MAPPED |  |
| 246 | TRIGGER | VSSL_BLS.KEY-DELREC | PROCESS | VSSL_BLS PRE-DELETE | 212002 | SPSS2120.VSSL_BLS_PRE_DELETE | MAPPED |  |
| 247 | TRIGGER | VSSL_BLS.KEY-HELP | – | – | – | – | DROPPED | Designer help file |
| 248 | TRIGGER | VSSL_BLS.POST-DELETE | PROCESS | VSSL_BLS POST-DELETE | 212002 | SPSS2120.DISABLE_MAFAME | MAPPED |  |
| 249 | TRIGGER | VSSL_BLS.POST-INSERT | PROCESS | VSSL_BLS POST-INSERT | 212002 | SPSS2120.DISABLE_MAFAME | MAPPED |  |
| 250 | TRIGGER | VSSL_BLS.POST-UPDATE | PROCESS | VSSL_BLS POST-UPDATE | 212002 | SPSS2120.VSSL_BLS_POST_UPDATE | MAPPED |  |
| 251 | TRIGGER | VSSL_BLS.PRE-INSERT | PROCESS | VSSL_BLS PRE-INSERT | 212002 | SPSS2120.VSSL_BLS_PRE_INSERT | MAPPED |  |
| 252 | TRIGGER | VSSL_BLS.PRE-UPDATE | PROCESS | ITEMS DESC CONFIRM | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 253 | TRIGGER | VSSL_BLS.WHEN-CLEAR-BLOCK | – | – | – | – | DROPPED | CHOSEN_FUN / RESET_ITEMS: the dialog recomputes its flags on every load |
| 254 | TRIGGER | VSSL_BLS.WHEN-CREATE-RECORD | PROCESS | VSSL_BLS WHEN-CREATE-RECORD | 212002 | SPSS2120.VSSL_BLS_WHEN_CREATE_RECORD | MAPPED |  |
| 255 | TRIGGER | VSSL_BLS.WHEN-NEW-RECORD-INSTANCE | PROCESS | VSSL_BLS WHEN-NEW-RECORD-INSTANCE | 212002 | SPSS2120.VSSL_BLS_NEW_RECORD_INSTANCE | MAPPED |  |
| 256 | TRIGGER | VSSL_BLS.WHEN-VALIDATE-RECORD | VALIDATION | VSSL_BLS WHEN-VALIDATE-RECORD | 212002 | SPSS2120.VSSL_BLS_RECORD_VALIDATION | MAPPED |  |
| 257 | TRIGGER | VSSL_BLS.DLVY_EDI_PENDING.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 258 | TRIGGER | VSSL_BLS.EDI_STA_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 259 | TRIGGER | VSSL_BLS.EDI_STA_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 260 | TRIGGER | VSSL_BLS.BL_SEQ.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 261 | TRIGGER | VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM | VALIDATION | BL_SEQ VALIDATION | 212002 | SPSS2120.BL_SEQ_VALIDATION | MAPPED |  |
| 262 | TRIGGER | VSSL_BLS.BLS_LOV_BUT.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 263 | TRIGGER | VSSL_BLS.BL_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 264 | TRIGGER | VSSL_BLS.BL_NBR.WHEN-VALIDATE-ITEM | VALIDATION | BL_NBR VALIDATION | 212002 | SPSS2120.BL_NBR_VALIDATION | MAPPED |  |
| 265 | TRIGGER | VSSL_BLS.BL_NBR.WHEN-NEW-ITEM-INSTANCE | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 266 | TRIGGER | VSSL_BLS.DECOMP_BLS.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 267 | TRIGGER | VSSL_BLS.SHPG_AGNT_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 268 | TRIGGER | VSSL_BLS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM | VALIDATION | VSSL_BLS SHPG_AGNT_NBR VALIDATION | 212002 | SPSS2120.BLS_SHPG_AGNT_NBR_VALIDATION | MAPPED |  |
| 269 | TRIGGER | VSSL_BLS.SHPG_AGNT_NBR2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 270 | TRIGGER | VSSL_BLS.AGNT_ARBC_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 271 | TRIGGER | VSSL_BLS.BL_SHPMT_GNRL_DESC.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 272 | TRIGGER | VSSL_BLS.SHPMT_TYPE_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 273 | TRIGGER | VSSL_BLS.SHPMT_TYPE_CD.WHEN-VALIDATE-ITEM | VALIDATION | VSSL_BLS SHPMT_TYPE_CD VALIDATION | 212002 | SPSS2120.BLS_SHPMT_TYPE_CD_VALIDATION | MAPPED |  |
| 274 | TRIGGER | VSSL_BLS.OWNER_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 275 | TRIGGER | VSSL_BLS.OWNER_NBR.WHEN-VALIDATE-ITEM | VALIDATION | OWNER_NBR VALIDATION | 212002 | SPSS2120.OWNER_NBR_VALIDATION | MAPPED |  |
| 276 | TRIGGER | VSSL_BLS.OWNER_NBR2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 277 | TRIGGER | VSSL_BLS.OWNR_NM.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 278 | TRIGGER | VSSL_BLS.OWNR_NM.WHEN-VALIDATE-ITEM | DA | OWNR_NM WHEN-VALIDATE-ITEM | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 279 | TRIGGER | VSSL_BLS.IMPR_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 280 | TRIGGER | VSSL_BLS.IMPR_NBR.KEY-NEXT-ITEM | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 281 | TRIGGER | VSSL_BLS.IMPR_NBR.WHEN-VALIDATE-ITEM | VALIDATION | VSSL_BLS IMPR_NBR VALIDATION | 212002 | SPSS2120.BLS_IMPR_NBR_VALIDATION | MAPPED |  |
| 282 | TRIGGER | VSSL_BLS.IMPR_BUT.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 283 | TRIGGER | VSSL_BLS.ENDORSEMENT.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 284 | TRIGGER | VSSL_BLS.ENDORSEMENT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | body commented out in Forms (DM_3568) |
| 285 | TRIGGER | VSSL_BLS.OPERATION_YARD_IN.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 286 | TRIGGER | VSSL_BLS.OPERATION_YARD_IN.KEY-LISTVAL | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 287 | TRIGGER | VSSL_BLS.OPERATION_YARD_IN.KEY-F4 | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 288 | TRIGGER | VSSL_BLS.XRAY_PLC_TRANSFER.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 289 | TRIGGER | VSSL_BLS.XRAY_PLC_TRANSFER.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 290 | TRIGGER | VSSL_BLS.XRAY_PLC_TRANSFER.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 291 | TRIGGER | VSSL_BLS.XRAY_PLC_TRANSFER.WHEN-NEW-ITEM-INSTANCE | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 292 | TRIGGER | VSSL_BLS.DSP_INSPCT_REASONS.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 293 | TRIGGER | VSSL_BLS.DSP_INSPCT_REASONS.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 294 | TRIGGER | VSSL_BLS.DSP_INSPCT_REASONS.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 295 | TRIGGER | VSSL_BLS.DSP_INSPCT_REASONS.WHEN-NEW-ITEM-INSTANCE | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 296 | TRIGGER | VSSL_BLS.BILL_INSPCT_REASONS.POST-TEXT-ITEM | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 297 | TRIGGER | VSSL_BLS.BILL_INSPCT_REASONS.WHEN-NEW-ITEM-INSTANCE | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 298 | TRIGGER | VSSL_BLS.CTRY_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 299 | TRIGGER | VSSL_BLS.CTRY_CD.WHEN-VALIDATE-ITEM | VALIDATION | VSSL_BLS CTRY_CD VALIDATION | 212002 | SPSS2120.BLS_CTRY_CD_VALIDATION | MAPPED |  |
| 300 | TRIGGER | VSSL_BLS.CTRY_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 301 | TRIGGER | VSSL_BLS.CRTY_ARBC_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 302 | TRIGGER | VSSL_BLS.FRGN_PORT_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 303 | TRIGGER | VSSL_BLS.FRGN_PORT_CD.WHEN-VALIDATE-ITEM | VALIDATION | FRGN_PORT_CD VALIDATION | 212002 | SPSS2120.FRGN_PORT_CD_VALIDATION | MAPPED |  |
| 304 | TRIGGER | VSSL_BLS.FRGN_PORT_CD.KEY-NEXT-ITEM | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 305 | TRIGGER | VSSL_BLS.FPORT_BTN.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 306 | TRIGGER | VSSL_BLS.PORT_ENG_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 307 | TRIGGER | VSSL_BLS.DLVRY_PORT_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 308 | TRIGGER | VSSL_BLS.DLVRY_PORT_CD.WHEN-VALIDATE-ITEM | VALIDATION | DLVRY_PORT_CD VALIDATION | 212002 | SPSS2120.DLVRY_PORT_CD_VALIDATION | MAPPED |  |
| 309 | TRIGGER | VSSL_BLS.DLVRY_PORT_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 310 | TRIGGER | VSSL_BLS.PORT_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 311 | TRIGGER | VSSL_BLS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM | VALIDATION | PORT_CNTRCTR_CD VALIDATION | 212002 | SPSS2120.PORT_CNTRCTR_CD_VALIDATION | MAPPED |  |
| 312 | TRIGGER | VSSL_BLS.PORT_CNTRCTR_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 313 | TRIGGER | VSSL_BLS.PC_PORT_CNTRCTR_ANAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 314 | TRIGGER | VSSL_BLS.BL_TOT_KG_WGT.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 315 | TRIGGER | VSSL_BLS.BL_TOT_KG_WGT.WHEN-VALIDATE-ITEM | VALIDATION | BL_TOT_KG_WGT VALIDATION | 212002 | SPSS2120.BL_TOT_KG_WGT_VALIDATION | MAPPED |  |
| 316 | TRIGGER | VSSL_BLS.BL_TOT_ITEMS.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 317 | TRIGGER | VSSL_BLS.BL_TOT_ITEMS.WHEN-VALIDATE-ITEM | VALIDATION | BL_TOT_ITEMS VALIDATION | 212002 | SPSS2120.BL_TOT_ITEMS_VALIDATION | MAPPED |  |
| 318 | TRIGGER | VSSL_BLS.BL_CNTNRS_QTY.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 319 | TRIGGER | VSSL_BLS.BL_CNTNRS_QTY.WHEN-VALIDATE-ITEM | VALIDATION | BL_CNTNRS_QTY VALIDATION | 212002 | SPSS2120.BL_CNTNRS_QTY_VALIDATION | MAPPED |  |
| 320 | TRIGGER | VSSL_BLS.BL_UNLD_DT.KEY-LISTVAL | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 321 | TRIGGER | VSSL_BLS.BL_UNLD_DT.KEY-F4 | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 322 | TRIGGER | VSSL_BLS.BL_UNLD_DT.WHEN-VALIDATE-ITEM | VALIDATION | BL_UNLD_DT VALIDATION | 212002 | SPSS2120.BL_UNLD_DT_VALIDATION | MAPPED |  |
| 323 | TRIGGER | VSSL_BLS.STRG_LOC_CD.WHEN-VALIDATE-ITEM | VALIDATION | VSSL_BLS STRG_LOC_CD VALIDATION | 212002 | SPSS2120.BLS_STRG_LOC_CD_VALIDATION | MAPPED |  |
| 324 | TRIGGER | VSSL_BLS.BL_RMRKS.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 325 | TRIGGER | VSSL_BLS.BL_RMRKS.KEY-NEXT-ITEM | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 326 | TRIGGER | VSSL_BLS.PNLTY_STA.WHEN-VALIDATE-ITEM | PROCESS | VSSL_BLS PRE-INSERT / PRE-UPDATE | 212002 | SPSS2120.VSSL_BLS_PRE_INSERT | MAPPED | BL_STA_CD := 11 / 1 (BL_STA_CD is display only); PNLTY_STA Select List without null |
| 327 | TRIGGER | VSSL_BLS.BL_STG_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 328 | TRIGGER | VSSL_BLS.BL_STA_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 329 | TRIGGER | VSSL_BLS.APP_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 330 | TRIGGER | VSSL_BLS.APP_DT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 331 | TRIGGER | VSSL_BLS.BUYER_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 332 | TRIGGER | VSSL_BLS.BUYER_NBR.WHEN-VALIDATE-ITEM | VALIDATION | BUYER_NBR VALIDATION | 212002 | SPSS2120.BUYER_NBR_VALIDATION | MAPPED |  |
| 333 | TRIGGER | VSSL_BLS.BUYER_NBR2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 334 | TRIGGER | VSSL_BLS.BUYER_ARBC_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 335 | TRIGGER | VSSL_BLS.BUYER_ENG_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 336 | TRIGGER | VSSL_BLS.TONS_QTY.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 337 | TRIGGER | VSSL_BLS.TONS_QTY.WHEN-VALIDATE-ITEM | VALIDATION | TONS_QTY VALIDATION | 212002 | SPSS2120.TONS_QTY_VALIDATION | MAPPED |  |
| 338 | TRIGGER | VSSL_BLS.BARRELS_QTY.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 339 | TRIGGER | VSSL_BLS.BARRELS_QTY.WHEN-VALIDATE-ITEM | DA | BARRELS_QTY WHEN-VALIDATE-ITEM (NATIVE_ALERT 18-885) | 212002 | – | MAPPED | message only, no RAISE |
| 340 | TRIGGER | VSSL_BLS.CONS_ENG_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 341 | TRIGGER | VSSL_BLS.CNCNTRTN_LVL.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 342 | TRIGGER | VSSL_BLS.DCLTN_STAT_TYPE.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 343 | TRIGGER | VSSL_BLS.L_DCLTN_ST_DCLTN_STA_DESC.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 344 | TRIGGER | VSSL_BLS.DCLTN_TYPE_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 345 | TRIGGER | VSSL_BLS.DCLTN_ISN.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 346 | TRIGGER | VSSL_BLS.DCLTN_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 347 | TRIGGER | VSSL_BLS.DCLTN_DT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 348 | TRIGGER | VSSL_BLS.DCLTN_STA_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 349 | TRIGGER | VSSL_BLS.DO_NO.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 350 | TRIGGER | VSSL_BLS.DO_DATE.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 351 | TRIGGER | VSSL_BLS.STATS_DCLTN_ISN.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 352 | TRIGGER | VSSL_BLS.PORT_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 353 | TRIGGER | VSSL_BLS.MFST_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 354 | TRIGGER | VSSL_BLS.OPERATION_YARD_OUT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 355 | TRIGGER | VSSL_BLS.OPERATION_YARD_OUT.KEY-LISTVAL | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 356 | TRIGGER | VSSL_BLS.OPERATION_YARD_OUT.KEY-F4 | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 357 | TRIGGER | VSSL_BLS.SUSP_GOV_FLAG.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 358 | TRIGGER | VSSL_BLS.BILL_TYPE.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 359 | TRIGGER | VSSL_CNTNRS.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 360 | TRIGGER | VSSL_CNTNRS.POST-QUERY | PROCESS | VSSL_CNTNRS POST-QUERY | 212003 | SPSS2120.VSSL_CNTNRS_POST_QUERY | MAPPED |  |
| 361 | TRIGGER | VSSL_CNTNRS.PRE-QUERY | – | – | – | – | DROPPED | CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page |
| 362 | TRIGGER | VSSL_CNTNRS.PRE-DELETE | PROCESS | VSSL_CNTNRS PRE-DELETE (+ DELETE CONFIRM) | 212003 | SPSS2120.VSSL_CNTNRS_PRE_DELETE | MAPPED | one X-ray inspection: confirmation; more: refused |
| 363 | TRIGGER | VSSL_CNTNRS.KEY-DELREC | PROCESS | DELETE CONFIRM | 212003 | SPSS2120.VSSL_CNTNRS | MAPPED |  |
| 364 | TRIGGER | VSSL_CNTNRS.KEY-HELP | – | – | – | – | DROPPED | Designer help file |
| 365 | TRIGGER | VSSL_CNTNRS.POST-DELETE | PROCESS | VSSL_CNTNRS POST-DELETE | 212003 | SPSS2120.DISABLE_MAFAME | MAPPED |  |
| 366 | TRIGGER | VSSL_CNTNRS.POST-INSERT | PROCESS | VSSL_CNTNRS POST-INSERT | 212003 | SPSS2120.VSSL_CNTNRS_POST_INSERT | MAPPED |  |
| 367 | TRIGGER | VSSL_CNTNRS.POST-UPDATE | PROCESS | VSSL_CNTNRS POST-UPDATE | 212003 | SPSS2120.VSSL_CNTNRS_POST_UPDATE | MAPPED |  |
| 368 | TRIGGER | VSSL_CNTNRS.PRE-INSERT | PROCESS | VSSL_CNTNRS PRE-INSERT | 212003 | SPSS2120.VSSL_CNTNRS_PRE_INSERT | MAPPED |  |
| 369 | TRIGGER | VSSL_CNTNRS.PRE-RECORD | PROCESS | VSSL_CNTNRS WHEN-NEW-RECORD-INSTANCE (ADJ_1_COL) | 212003 | SPSS2120.CNTNRS_NEW_RECORD_INSTANCE | MAPPED |  |
| 370 | TRIGGER | VSSL_CNTNRS.PRE-UPDATE | PROCESS | VSSL_CNTNRS PRE-UPDATE | 212003 | SPSS2120.VSSL_CNTNRS_PRE_UPDATE | MAPPED |  |
| 371 | TRIGGER | VSSL_CNTNRS.WHEN-CLEAR-BLOCK | – | – | – | – | DROPPED | idem (+ :GLOBAL.CRRCT_CNTNR of the correction functions, phase 2) |
| 372 | TRIGGER | VSSL_CNTNRS.WHEN-CREATE-RECORD | PROCESS | VSSL_CNTNRS WHEN-CREATE-RECORD | 212003 | SPSS2120.VSSL_CNTNRS_WHEN_CREATE_RECORD | MAPPED |  |
| 373 | TRIGGER | VSSL_CNTNRS.WHEN-NEW-RECORD-INSTANCE | PROCESS | VSSL_CNTNRS WHEN-NEW-RECORD-INSTANCE | 212003 | SPSS2120.CNTNRS_NEW_RECORD_INSTANCE | MAPPED |  |
| 374 | TRIGGER | VSSL_CNTNRS.WHEN-VALIDATE-RECORD | VALIDATION | VSSL_CNTNRS WHEN-VALIDATE-RECORD | 212003 | SPSS2120.CNTNRS_RECORD_VALIDATION | MAPPED |  |
| 375 | TRIGGER | VSSL_CNTNRS.INSPCT_REASONS_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 376 | TRIGGER | VSSL_CNTNRS.INSPCT_REASONS_CD.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 377 | TRIGGER | VSSL_CNTNRS.INSPCT_REASONS_CD.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 378 | TRIGGER | VSSL_CNTNRS.INSPCT_REASONS_CD.WHEN-NEW-ITEM-INSTANCE | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 379 | TRIGGER | VSSL_CNTNRS.INSPCT_REASONS.POST-TEXT-ITEM | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 380 | TRIGGER | VSSL_CNTNRS.INSPCT_REASONS.WHEN-NEW-ITEM-INSTANCE | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 381 | TRIGGER | VSSL_CNTNRS.XRAY_RESULT.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 382 | TRIGGER | VSSL_CNTNRS.DSP_RES_ID.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 383 | TRIGGER | VSSL_CNTNRS.DLVY_EDI_PENDING.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 384 | TRIGGER | VSSL_CNTNRS.BL_EDI_PENDING.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 385 | TRIGGER | VSSL_CNTNRS.CNTNR_SEQ.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 386 | TRIGGER | VSSL_CNTNRS.CNTNR_SEQ.KEY-NEXT-ITEM | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 387 | TRIGGER | VSSL_CNTNRS.CNTNR_SEQ.WHEN-VALIDATE-ITEM | VALIDATION | CNTNR_SEQ VALIDATION | 212003 | SPSS2120.CNTNR_SEQ_VALIDATION | MAPPED |  |
| 388 | TRIGGER | VSSL_CNTNRS.CNTNR_LOV_BUT.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 389 | TRIGGER | VSSL_CNTNRS.SHPG_AGNT_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 390 | TRIGGER | VSSL_CNTNRS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM | VALIDATION | VSSL_CNTNRS SHPG_AGNT_NBR VALIDATION | 212003 | SPSS2120.CNTNRS_AGNT_NBR_VALIDATION | MAPPED |  |
| 391 | TRIGGER | VSSL_CNTNRS.SHPG_AGNT_NBR2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 392 | TRIGGER | VSSL_CNTNRS.AGNT_ARBC_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 393 | TRIGGER | VSSL_CNTNRS.SHPMT_TYPE_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 394 | TRIGGER | VSSL_CNTNRS.SHPMT_TYPE_CD.WHEN-VALIDATE-ITEM | PAGE_ITEM | P212003_SHPMT_TYPE_CD (Select List without null value) | 212003 | – | MAPPED | not null |
| 395 | TRIGGER | VSSL_CNTNRS.TABALE_STA_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 396 | TRIGGER | VSSL_CNTNRS.CNTNR_MRK.WHEN-VALIDATE-ITEM | VALIDATION | CNTNR_MRK VALIDATION | 212003 | SPSS2120.CNTNR_MRK_VALIDATION | MAPPED |  |
| 397 | TRIGGER | VSSL_CNTNRS.CNTNR_MRK.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 398 | TRIGGER | VSSL_CNTNRS.CNTNR_TYPE_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 399 | TRIGGER | VSSL_CNTNRS.CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM | VALIDATION | CNTNR_TYPE_CD VALIDATION | 212003 | SPSS2120.CNTNR_TYPE_CD_VALIDATION | MAPPED |  |
| 400 | TRIGGER | VSSL_CNTNRS.CNTNR_TYPE_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 401 | TRIGGER | VSSL_CNTNRS.CNTNR_TYPE.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 402 | TRIGGER | VSSL_CNTNRS.ACTL_TARE_WT.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 403 | TRIGGER | VSSL_CNTNRS.ACTL_TARE_WT.WHEN-VALIDATE-ITEM | VALIDATION | ACTL_TARE_WT VALIDATION | 212003 | SPSS2120.ACTL_TARE_WT_VALIDATION | MAPPED |  |
| 404 | TRIGGER | VSSL_CNTNRS.STRG_LOC_CD.WHEN-VALIDATE-ITEM | DA | VSSL_CNTNRS STRG_LOC_CD WHEN-VALIDATE-ITEM | 212003 | SPSS2120.VSSL_CNTNRS | MAPPED |  |
| 405 | TRIGGER | VSSL_CNTNRS.GOODS_WT.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 406 | TRIGGER | VSSL_CNTNRS.GOODS_WT.WHEN-VALIDATE-ITEM | VALIDATION | GOODS_WT VALIDATION | 212003 | SPSS2120.GOODS_WT_VALIDATION | MAPPED |  |
| 407 | TRIGGER | VSSL_CNTNRS.PORT_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 408 | TRIGGER | VSSL_CNTNRS.MFST_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 409 | TRIGGER | VSSL_CNTNRS.CNTNR_RMRKS.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 410 | TRIGGER | VSSL_CNTNRS.EMPTY_BL_SEQ.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 411 | TRIGGER | VSSL_CNTNRS.EMPTY_BL_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 412 | TRIGGER | VSSL_CNTNRS.INSPCT_RMRKS.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 413 | TRIGGER | VSSL_CNTNRS.CNTNR_STA_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 414 | TRIGGER | VSSL_CNTNRS.CNTNR_STA_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 415 | TRIGGER | VSSL_CNTNRS.OPERATION_YARD_IN.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 416 | TRIGGER | VSSL_CNTNRS.OPERATION_YARD_IN.KEY-LISTVAL | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 417 | TRIGGER | VSSL_CNTNRS.OPERATION_YARD_IN.KEY-F4 | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 418 | TRIGGER | VSSL_CNTNRS.OPERATION_YARD_OUT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 419 | TRIGGER | VSSL_CNTNRS.OPERATION_YARD_OUT.KEY-LISTVAL | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 420 | TRIGGER | VSSL_CNTNRS.OPERATION_YARD_OUT.KEY-F4 | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 421 | TRIGGER | VSSL_BL_ITEMS.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 422 | TRIGGER | VSSL_BL_ITEMS.POST-QUERY | PROCESS | VSSL_BL_ITEMS POST-QUERY | 212004 | SPSS2120.VSSL_BL_ITEMS_POST_QUERY | MAPPED |  |
| 423 | TRIGGER | VSSL_BL_ITEMS.PRE-QUERY | – | – | – | – | DROPPED | CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page |
| 424 | TRIGGER | VSSL_BL_ITEMS.KEY-DELREC | PROCESS | VSSL_BL_ITEMS PRE-DELETE | 212004 | SPSS2120.VSSL_BL_ITEMS_PRE_DELETE | MAPPED |  |
| 425 | TRIGGER | VSSL_BL_ITEMS.KEY-HELP | – | – | – | – | DROPPED | Designer help file |
| 426 | TRIGGER | VSSL_BL_ITEMS.POST-DELETE | PROCESS | VSSL_BL_ITEMS POST-DELETE | 212004 | SPSS2120.DISABLE_MAFAME | MAPPED |  |
| 427 | TRIGGER | VSSL_BL_ITEMS.POST-INSERT | PROCESS | VSSL_BL_ITEMS POST-INSERT | 212004 | SPSS2120.DISABLE_MAFAME | MAPPED |  |
| 428 | TRIGGER | VSSL_BL_ITEMS.POST-UPDATE | PROCESS | VSSL_BL_ITEMS POST-UPDATE | 212004 | SPSS2120.VSSL_BL_ITEMS_POST_UPDATE | MAPPED |  |
| 429 | TRIGGER | VSSL_BL_ITEMS.PRE-DELETE | PROCESS | VSSL_BL_ITEMS PRE-DELETE | 212004 | SPSS2120.VSSL_BL_ITEMS_PRE_DELETE | MAPPED |  |
| 430 | TRIGGER | VSSL_BL_ITEMS.PRE-INSERT | PROCESS | VSSL_BL_ITEMS PRE-INSERT | 212004 | SPSS2120.VSSL_BL_ITEMS_PRE_INSERT | MAPPED |  |
| 431 | TRIGGER | VSSL_BL_ITEMS.PRE-UPDATE | PROCESS | VSSL_BL_ITEMS PRE-UPDATE | 212004 | SPSS2120.VSSL_BL_ITEMS_PRE_UPDATE | MAPPED |  |
| 432 | TRIGGER | VSSL_BL_ITEMS.WHEN-CLEAR-BLOCK | – | – | – | – | DROPPED | CHOSEN_FUN / RESET_ITEMS: the dialog recomputes its flags on every load |
| 433 | TRIGGER | VSSL_BL_ITEMS.WHEN-CREATE-RECORD | PROCESS | VSSL_BL_ITEMS WHEN-CREATE-RECORD | 212004 | SPSS2120.VSSL_BL_ITEMS_CREATE_RECORD | MAPPED |  |
| 434 | TRIGGER | VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE | PROCESS | VSSL_BL_ITEMS WHEN-NEW-RECORD-INSTANCE | 212004 | SPSS2120.BL_ITEMS_NEW_RECORD_INSTANCE | MAPPED |  |
| 435 | TRIGGER | VSSL_BL_ITEMS.L_VC_SHPG_AGNT_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 436 | TRIGGER | VSSL_BL_ITEMS.ITEM_BL_NO.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 437 | TRIGGER | VSSL_BL_ITEMS.BL_SEQ.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 438 | TRIGGER | VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 439 | TRIGGER | VSSL_BL_ITEMS.ITEM_SEQ.KEY-NEXT-ITEM | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 440 | TRIGGER | VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM | VALIDATION | ITEM_SEQ VALIDATION | 212004 | SPSS2120.ITEM_SEQ_VALIDATION | MAPPED |  |
| 441 | TRIGGER | VSSL_BL_ITEMS.BL_ITEMS_LOV_BUT.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 442 | TRIGGER | VSSL_BL_ITEMS.GDS_TYPE_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 443 | TRIGGER | VSSL_BL_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM | VALIDATION | GDS_TYPE_CD VALIDATION | 212004 | SPSS2120.GDS_TYPE_CD_VALIDATION | MAPPED |  |
| 444 | TRIGGER | VSSL_BL_ITEMS.GDS_TYPE_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 445 | TRIGGER | VSSL_BL_ITEMS.GDS_TYPE_DESC.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 446 | TRIGGER | VSSL_BL_ITEMS.ITEM_GDS_DESC.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 447 | TRIGGER | VSSL_BL_ITEMS.CHASAH.WHEN-BUTTON-PRESSED | DA | <CODE> EXECUTE-FUNCTION (drawer of page 2120) | 2120 | SPSS2120.CALL_FUNCTION | MAPPED | phase 2 (2026-11-30): functions drawer of page 2120 (SPSS2120.CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS) |
| 448 | TRIGGER | VSSL_BL_ITEMS.PKG_TYPE_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 449 | TRIGGER | VSSL_BL_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM | VALIDATION | PKG_TYPE_CD VALIDATION | 212004 | SPSS2120.PKG_TYPE_CD_VALIDATION | MAPPED |  |
| 450 | TRIGGER | VSSL_BL_ITEMS.PKG_TYPE_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 451 | TRIGGER | VSSL_BL_ITEMS.PKG_TYPE_DESC.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 452 | TRIGGER | VSSL_BL_ITEMS.OPERATION_YARD_IN.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 453 | TRIGGER | VSSL_BL_ITEMS.OPERATION_YARD_IN.KEY-LISTVAL | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 454 | TRIGGER | VSSL_BL_ITEMS.OPERATION_YARD_IN.KEY-F4 | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 455 | TRIGGER | VSSL_BL_ITEMS.ITEM_MARK.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 456 | TRIGGER | VSSL_BL_ITEMS.ITEM_MARK.WHEN-VALIDATE-ITEM | DA | ITEM_MARK WHEN-VALIDATE-ITEM | 212004 | SPSS2120.VSSL_BL_ITEMS | MAPPED |  |
| 457 | TRIGGER | VSSL_BL_ITEMS.SH_COUNT.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 458 | TRIGGER | VSSL_BL_ITEMS.OPERATION_YARD_OUT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | Hijri / Gregorian date check of a display-only (not entrable) date item |
| 459 | TRIGGER | VSSL_BL_ITEMS.OPERATION_YARD_OUT.KEY-LISTVAL | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 460 | TRIGGER | VSSL_BL_ITEMS.OPERATION_YARD_OUT.KEY-F4 | PAGE_ITEM | Hijri text item | – | – | MAPPED | calendar of the date item (display only in phase 1) |
| 461 | TRIGGER | VSSL_BL_ITEMS.CNTNR_SEQ.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 462 | TRIGGER | VSSL_BL_ITEMS.CNTNR_SEQ.WHEN-VALIDATE-ITEM | VALIDATION | VSSL_BL_ITEMS CNTNR_SEQ VALIDATION | 212004 | SPSS2120.ITEMS_CNTNR_SEQ_VALIDATION | MAPPED |  |
| 463 | TRIGGER | VSSL_BL_ITEMS.CNTNR_SEQ2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 464 | TRIGGER | VSSL_BL_ITEMS.L_VC_CNTNR_MRK.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 465 | TRIGGER | VSSL_BL_ITEMS.L_VC_CNTNR_MRK.WHEN-VALIDATE-ITEM | DA | L_VC_CNTNR_MRK WHEN-VALIDATE-ITEM | 212004 | SPSS2120.VSSL_BL_ITEMS | MAPPED |  |
| 466 | TRIGGER | VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 467 | TRIGGER | VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 468 | TRIGGER | VSSL_BL_ITEMS.REGSTRD_QTY.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 469 | TRIGGER | VSSL_BL_ITEMS.REGSTRD_QTY.WHEN-VALIDATE-ITEM | VALIDATION | REGSTRD_QTY VALIDATION | 212004 | SPSS2120.REGSTRD_QTY_VALIDATION | MAPPED |  |
| 470 | TRIGGER | VSSL_BL_ITEMS.ACTL_QTY.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 471 | TRIGGER | VSSL_BL_ITEMS.ACTL_QTY.WHEN-VALIDATE-ITEM | VALIDATION | ACTL_QTY VALIDATION | 212004 | SPSS2120.ACTL_QTY_VALIDATION | MAPPED |  |
| 472 | TRIGGER | VSSL_BL_ITEMS.REGSTRD_WT.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 473 | TRIGGER | VSSL_BL_ITEMS.REGSTRD_WT.WHEN-VALIDATE-ITEM | VALIDATION | REGSTRD_WT VALIDATION | 212004 | SPSS2120.REGSTRD_WT_VALIDATION | MAPPED |  |
| 474 | TRIGGER | VSSL_BL_ITEMS.ACTL_WGT.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 475 | TRIGGER | VSSL_BL_ITEMS.ACTL_WGT.WHEN-VALIDATE-ITEM | VALIDATION | ACTL_WGT VALIDATION | 212004 | SPSS2120.ACTL_WGT_VALIDATION | MAPPED |  |
| 476 | TRIGGER | VSSL_BL_ITEMS.STRG_LOC_CD.WHEN-VALIDATE-ITEM | VALIDATION | VSSL_BL_ITEMS STRG_LOC_CD VALIDATION | 212004 | SPSS2120.ITEMS_STRG_LOC_CD_VALIDATION | MAPPED |  |
| 477 | TRIGGER | VSSL_BL_ITEMS.ITEM_STA_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 478 | TRIGGER | VSSL_BL_ITEMS.QTY_BALC.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 479 | TRIGGER | VSSL_BL_ITEMS.WT_BALC.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 480 | TRIGGER | VSSL_BL_ITEMS.PORT_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 481 | TRIGGER | VSSL_BL_ITEMS.MFST_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 482 | TRIGGER | VSSL_BL_ITEMS.VARIANCE_QTY.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 483 | TRIGGER | VSSL_BL_ITEMS.VARIANCE_WT.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 484 | TRIGGER | VSSL_BL_ITEMS.VARIANCE_STA_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 485 | TRIGGER | VSSL_BL_ITEMS.VARIANCE_STA_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 486 | TRIGGER | BL_OWNER.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 487 | TRIGGER | BL_OWNER.POST-QUERY | PROCESS | BL_OWNER POST-QUERY | 212005 | SPSS2120.BL_OWNER_POST_QUERY | MAPPED |  |
| 488 | TRIGGER | BL_OWNER.PRE-QUERY | – | – | – | – | DROPPED | CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page |
| 489 | TRIGGER | BL_OWNER.PRE-INSERT | PROCESS | BL_OWNER PRE-INSERT | 212005 | SPSS2120.BL_OWNER_PRE_INSERT | MAPPED |  |
| 490 | TRIGGER | BL_OWNER.PRE-UPDATE | PROCESS | SAVE CONFIRM | 212005 | SPSS2120.BL_OWNER | MAPPED |  |
| 491 | TRIGGER | BL_OWNER.KEY-DELREC | DA | DELETE WHEN-BUTTON-PRESSED | 212005 | SPSS2120.BL_OWNER | MAPPED |  |
| 492 | TRIGGER | BL_OWNER.KEY-HELP | – | – | – | – | DROPPED | Designer help file |
| 493 | TRIGGER | BL_OWNER.POST-UPDATE | PROCESS | BL_OWNER POST-UPDATE | 212005 | SPSS2120.DISABLE_MAFAME | MAPPED |  |
| 494 | TRIGGER | BL_OWNER.PRE-DELETE | PROCESS | BL_OWNER PRE-DELETE | 212005 | SPSS2120.BL_OWNER_PRE_DELETE | MAPPED |  |
| 495 | TRIGGER | BL_OWNER.WHEN-NEW-RECORD-INSTANCE | PROCESS | BL_OWNER WHEN-NEW-RECORD-INSTANCE | 212005 | SPSS2120.BL_OWNER_NEW_RECORD_INSTANCE | MAPPED |  |
| 496 | TRIGGER | BL_OWNER.BL_EDI_PENDING.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 497 | TRIGGER | BL_OWNER.PORT_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 498 | TRIGGER | BL_OWNER.MFST_TYPE.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 499 | TRIGGER | BL_OWNER.MFST_TYPE2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 500 | TRIGGER | BL_OWNER.MFST_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 501 | TRIGGER | BL_OWNER.OWNER_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 502 | TRIGGER | BL_OWNER.OWNER_NBR.KEY-NEXT-ITEM | – | – | – | – | DROPPED | item navigation / key trigger (APEX item focus; no keyboard scripts) |
| 503 | TRIGGER | BL_OWNER.OWNER_NBR2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 504 | TRIGGER | BL_OWNER.OWNER_NAME.WHEN-VALIDATE-ITEM | PROCESS | BL_OWNER PRE-INSERT / PRE-UPDATE (OWNER_STD_NAME) | 212005 | SPSS2120.BL_OWNER_PRE_INSERT | MAPPED | STR.STRFORMAT |
| 505 | TRIGGER | BL_OWNER.OWNER_ENG_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 506 | TRIGGER | BL_OWNER.IMPR_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 507 | TRIGGER | BL_OWNER.IMPR_NBR.WHEN-VALIDATE-ITEM | DA | BL_OWNER IMPR_NBR WHEN-VALIDATE-ITEM | 212005 | SPSS2120.BL_OWNER | MAPPED |  |
| 508 | TRIGGER | BL_OWNER.IMPR_NBR2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 509 | TRIGGER | BL_OWNER.ARBC_IMPR_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 510 | TRIGGER | BL_OWNER.FP_CTRY_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 511 | TRIGGER | BL_OWNER.FP_CTRY_CD.WHEN-VALIDATE-ITEM | VALIDATION | FP_CTRY_CD VALIDATION | 212005 | SPSS2120.FP_CTRY_CD_VALIDATION | MAPPED |  |
| 512 | TRIGGER | BL_OWNER.FP_CTRY_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 513 | TRIGGER | BL_OWNER.CRTY_ARBC_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 514 | TRIGGER | BL_OWNER.FP_PORT_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 515 | TRIGGER | BL_OWNER.FP_PORT_CD.WHEN-VALIDATE-ITEM | VALIDATION | FP_PORT_CD VALIDATION | 212005 | SPSS2120.FP_PORT_CD_VALIDATION | MAPPED |  |
| 516 | TRIGGER | BL_OWNER.FP_PORT_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 517 | TRIGGER | BL_OWNER.FP_PORT_ENG_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 518 | TRIGGER | BL_OWNER.CTRY_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 519 | TRIGGER | BL_OWNER.CTRY_CD.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | CGFK$WVI_CLR_DEPS_OVF of a hidden item (CTRY_CD := FP_CTRY_CD in PRE-INSERT) |
| 520 | TRIGGER | BL_OWNER.CITY_CD.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 521 | TRIGGER | BL_OWNER.CITY_CD.WHEN-VALIDATE-ITEM | VALIDATION | CITY_CD VALIDATION | 212005 | SPSS2120.CITY_CD_VALIDATION | MAPPED |  |
| 522 | TRIGGER | BL_OWNER.CITY_CD2.WHEN-BUTTON-PRESSED | LOV | Popup LOV of the item (LOV button) | – | – | MAPPED | the Popup LOV icon replaces the LOV button |
| 523 | TRIGGER | BL_OWNER.CITY_ARB_NAME.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 524 | TRIGGER | BL_OWNER.FP_PORT_TYPE_CD.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | CGFK$WVI_CLR_DEPS_OVF of a hidden item (always 1) |
| 525 | TRIGGER | BL_OWNER.POB_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 526 | TRIGGER | BL_OWNER.PSTL_NBR.KEY-LISTVAL | LOV | Popup LOV of the item | – | – | MAPPED | LOV form / Designer LOV -> shared LOV (spec 6) |
| 527 | TRIGGER | MFST_ROUTES.ON-ERROR | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 528 | TRIGGER | MFST_ROUTES.KEY-HELP | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 529 | TRIGGER | MFST_ROUTES.PORT_CD2.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 530 | TRIGGER | MFST_ROUTES.CTRY_CD2.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 531 | TRIGGER | MFST_ROUTES.PORT_TYPE_CD2.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 532 | ITEM | VSSL_MFSTS.NO_SET_FLAG | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 533 | ITEM | VSSL_MFSTS.L_SHP_NTLY_CTRY_CD | PAGE_ITEM | P2120_L_SHP_NTLY_CTRY_CD | 2120 | – | MAPPED |  |
| 534 | ITEM | VSSL_MFSTS.PORT_CD | PAGE_ITEM | P2120_PORT_CD | 2120 | – | MAPPED |  |
| 535 | ITEM | VSSL_MFSTS.PORT_NAME | PAGE_ITEM | P2120_PORT_NAME | 2120 | – | MAPPED |  |
| 536 | ITEM | VSSL_MFSTS.MFST_TYPE | PAGE_ITEM | P2120_MFST_TYPE | 2120 | – | MAPPED |  |
| 537 | ITEM | VSSL_MFSTS.MFST_NBR | PAGE_ITEM | P2120_MFST_NBR | 2120 | – | MAPPED |  |
| 538 | ITEM | VSSL_MFSTS.MFST_LOV_BUT | – | – | – | – | DROPPED | LOV / function button: Popup LOV of the item, or a phase 2 function |
| 539 | ITEM | VSSL_MFSTS.MFST_YEAR | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 540 | ITEM | VSSL_MFSTS.MFST_DT | PAGE_ITEM | P2120_MFST_DT | 2120 | – | MAPPED |  |
| 541 | ITEM | VSSL_MFSTS.MFST_G_DT | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 542 | ITEM | VSSL_MFSTS.MFST_STG_CD | PAGE_ITEM | P2120_MFST_STG_CD | 2120 | – | MAPPED |  |
| 543 | ITEM | VSSL_MFSTS.SHPG_AGNT_NBR | PAGE_ITEM | P2120_SHPG_AGNT_NBR | 2120 | – | MAPPED |  |
| 544 | ITEM | VSSL_MFSTS.AGNT_ARBC_NAME | PAGE_ITEM | P2120_AGNT_ARBC_NAME | 2120 | – | MAPPED |  |
| 545 | ITEM | VSSL_MFSTS.SHIP_CD | PAGE_ITEM | P2120_SHIP_CD | 2120 | – | MAPPED |  |
| 546 | ITEM | VSSL_MFSTS.L_SHP_VSSL_ARBC_NAME | PAGE_ITEM | P2120_L_SHP_VSSL_ARBC_NAME | 2120 | – | MAPPED |  |
| 547 | ITEM | VSSL_MFSTS.VYG_NBR | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 548 | ITEM | VSSL_MFSTS.ARRVL_DT | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 549 | ITEM | VSSL_MFSTS.UNLD_DT | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 550 | ITEM | VSSL_MFSTS.TRNFR_SRCE_PORT_CD | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 551 | ITEM | VSSL_MFSTS.EDI_ACCOUNT_ID | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 552 | ITEM | VSSL_MFSTS.EDI_DOC_REF_NBR | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 553 | ITEM | VSSL_MFSTS.EDI_STA_CD | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 554 | ITEM | VSSL_MFSTS.EDI_STA_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 555 | ITEM | VSSL_BLS.SRCE_SITE | PAGE_ITEM | P212002_SRCE_SITE | 212002 | – | MAPPED |  |
| 556 | ITEM | VSSL_BLS.DLVY_EDI_PENDING | PAGE_ITEM | P212002_DLVY_EDI_PENDING | 212002 | – | MAPPED |  |
| 557 | ITEM | VSSL_BLS.EDI_STA_CD | PAGE_ITEM | P212002_EDI_STA_CD | 212002 | – | MAPPED |  |
| 558 | ITEM | VSSL_BLS.EDI_STA_CD2 | PAGE_ITEM | P212002_EDI_STA_CD2 | 212002 | – | MAPPED |  |
| 559 | ITEM | VSSL_BLS.CHOSEN_FUN | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 560 | ITEM | VSSL_BLS.BL_SEQ | PAGE_ITEM | P2120_BL_SEQ | 2120 | – | MAPPED |  |
| 561 | ITEM | VSSL_BLS.BLS_LOV_BUT | – | – | – | – | DROPPED | LOV / function button: Popup LOV of the item, or a phase 2 function |
| 562 | ITEM | VSSL_BLS.VB_TYPE | PAGE_ITEM | P212002_VB_TYPE | 212002 | – | MAPPED |  |
| 563 | ITEM | VSSL_BLS.BL_NBR | PAGE_ITEM | P212002_BL_NBR | 212002 | – | MAPPED |  |
| 564 | ITEM | VSSL_BLS.DECOMP_BLS | PAGE_ITEM | P212002_DECOMP_BLS | 212002 | – | MAPPED |  |
| 565 | ITEM | VSSL_BLS.SHPG_AGNT_NBR | PAGE_ITEM | P212002_SHPG_AGNT_NBR | 212002 | – | MAPPED |  |
| 566 | ITEM | VSSL_BLS.SHPG_AGNT_NBR2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 567 | ITEM | VSSL_BLS.AGNT_ARBC_NAME | PAGE_ITEM | P212002_AGNT_ARBC_NAME | 212002 | – | MAPPED |  |
| 568 | ITEM | VSSL_BLS.BL_SHPR_NAME | PAGE_ITEM | P212002_BL_SHPR_NAME | 212002 | – | MAPPED |  |
| 569 | ITEM | VSSL_BLS.BL_SHPMT_GNRL_DESC | PAGE_ITEM | P212002_BL_SHPMT_GNRL_DESC | 212002 | – | MAPPED |  |
| 570 | ITEM | VSSL_BLS.SHPMT_TYPE_CD | PAGE_ITEM | P212002_SHPMT_TYPE_CD | 212002 | – | MAPPED |  |
| 571 | ITEM | VSSL_BLS.OWNER_NBR | PAGE_ITEM | P212002_OWNER_NBR | 212002 | – | MAPPED |  |
| 572 | ITEM | VSSL_BLS.OWNER_NBR2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 573 | ITEM | VSSL_BLS.OWNR_NM | PAGE_ITEM | P212002_OWNR_NM | 212002 | – | MAPPED |  |
| 574 | ITEM | VSSL_BLS.IMPR_NBR | PAGE_ITEM | P212002_IMPR_NBR | 212002 | – | MAPPED |  |
| 575 | ITEM | VSSL_BLS.IMPR_BUT | – | – | – | – | DROPPED | LOV / function button: Popup LOV of the item, or a phase 2 function |
| 576 | ITEM | VSSL_BLS.ENDORSEMENT | PAGE_ITEM | P212002_ENDORSEMENT | 212002 | – | MAPPED |  |
| 577 | ITEM | VSSL_BLS.OPERATION_YARD_IN | PAGE_ITEM | P212002_OPERATION_YARD_IN | 212002 | – | MAPPED |  |
| 578 | ITEM | VSSL_BLS.XRAY_PLC_TRANSFER | PAGE_ITEM | P212002_XRAY_PLC_TRANSFER | 212002 | – | MAPPED |  |
| 579 | ITEM | VSSL_BLS.DSP_INSPCT_REASONS | PAGE_ITEM | P212002_DSP_INSPCT_REASONS | 212002 | – | MAPPED |  |
| 580 | ITEM | VSSL_BLS.BILL_INSPCT_REASONS | PAGE_ITEM | P212002_BILL_INSPCT_REASONS | 212002 | – | MAPPED |  |
| 581 | ITEM | VSSL_BLS.CTRY_CD | PAGE_ITEM | P212002_CTRY_CD | 212002 | – | MAPPED |  |
| 582 | ITEM | VSSL_BLS.CTRY_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 583 | ITEM | VSSL_BLS.CRTY_ARBC_NAME | PAGE_ITEM | P212002_CRTY_ARBC_NAME | 212002 | – | MAPPED |  |
| 584 | ITEM | VSSL_BLS.FRGN_PORT_CD | PAGE_ITEM | P212002_FRGN_PORT_CD | 212002 | – | MAPPED |  |
| 585 | ITEM | VSSL_BLS.FPORT_BTN | – | – | – | – | DROPPED | LOV / function button: Popup LOV of the item, or a phase 2 function |
| 586 | ITEM | VSSL_BLS.PORT_ENG_NAME | PAGE_ITEM | P212002_PORT_ENG_NAME | 212002 | – | MAPPED |  |
| 587 | ITEM | VSSL_BLS.OIL_UNLD_PORT_STA | PAGE_ITEM | P212002_OIL_UNLD_PORT_STA | 212002 | – | MAPPED |  |
| 588 | ITEM | VSSL_BLS.DLVRY_PORT_CD | PAGE_ITEM | P212002_DLVRY_PORT_CD | 212002 | – | MAPPED |  |
| 589 | ITEM | VSSL_BLS.DLVRY_PORT_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 590 | ITEM | VSSL_BLS.PORT_NAME | PAGE_ITEM | P212002_PORT_NAME | 212002 | – | MAPPED |  |
| 591 | ITEM | VSSL_BLS.PORT_CNTRCTR_CD | PAGE_ITEM | P212002_PORT_CNTRCTR_CD | 212002 | – | MAPPED |  |
| 592 | ITEM | VSSL_BLS.PORT_CNTRCTR_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 593 | ITEM | VSSL_BLS.PC_PORT_CNTRCTR_ANAME | PAGE_ITEM | P212002_PC_PORT_CNTRCTR_ANAME | 212002 | – | MAPPED |  |
| 594 | ITEM | VSSL_BLS.BL_TOT_KG_WGT | PAGE_ITEM | P212002_BL_TOT_KG_WGT | 212002 | – | MAPPED |  |
| 595 | ITEM | VSSL_BLS.BL_TOT_ITEMS | PAGE_ITEM | P212002_BL_TOT_ITEMS | 212002 | – | MAPPED |  |
| 596 | ITEM | VSSL_BLS.BL_CNTNRS_QTY | PAGE_ITEM | P212002_BL_CNTNRS_QTY | 212002 | – | MAPPED |  |
| 597 | ITEM | VSSL_BLS.BL_UNLD_DT | PAGE_ITEM | P212002_BL_UNLD_DT | 212002 | – | MAPPED |  |
| 598 | ITEM | VSSL_BLS.STRG_LOC_CD | PAGE_ITEM | P212002_STRG_LOC_CD | 212002 | – | MAPPED |  |
| 599 | ITEM | VSSL_BLS.BL_RMRKS | PAGE_ITEM | P212002_BL_RMRKS | 212002 | – | MAPPED |  |
| 600 | ITEM | VSSL_BLS.PNLTY_STA | PAGE_ITEM | P212002_PNLTY_STA | 212002 | – | MAPPED |  |
| 601 | ITEM | VSSL_BLS.BL_STG_CD | PAGE_ITEM | P212002_BL_STG_CD | 212002 | – | MAPPED |  |
| 602 | ITEM | VSSL_BLS.BL_STA_CD | PAGE_ITEM | P212002_BL_STA_CD | 212002 | – | MAPPED |  |
| 603 | ITEM | VSSL_BLS.APP_NBR | PAGE_ITEM | P212002_APP_NBR | 212002 | – | MAPPED |  |
| 604 | ITEM | VSSL_BLS.APP_DT | PAGE_ITEM | P212002_APP_DT | 212002 | – | MAPPED |  |
| 605 | ITEM | VSSL_BLS.EDI_STA_CD2 | PAGE_ITEM | P212002_EDI_STA_CD2 | 212002 | – | MAPPED |  |
| 606 | ITEM | VSSL_BLS.BUYER_NBR | PAGE_ITEM | P212002_BUYER_NBR | 212002 | – | MAPPED |  |
| 607 | ITEM | VSSL_BLS.BUYER_NBR2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 608 | ITEM | VSSL_BLS.BUYER_ARBC_NAME | PAGE_ITEM | P212002_BUYER_ARBC_NAME | 212002 | – | MAPPED |  |
| 609 | ITEM | VSSL_BLS.BUYER_ENG_NAME | PAGE_ITEM | P212002_BUYER_ENG_NAME | 212002 | – | MAPPED |  |
| 610 | ITEM | VSSL_BLS.TONS_QTY | PAGE_ITEM | P212002_TONS_QTY | 212002 | – | MAPPED |  |
| 611 | ITEM | VSSL_BLS.CONS_ARBC_NAME | PAGE_ITEM | P212002_CONS_ARBC_NAME | 212002 | – | MAPPED |  |
| 612 | ITEM | VSSL_BLS.BARRELS_QTY | PAGE_ITEM | P212002_BARRELS_QTY | 212002 | – | MAPPED |  |
| 613 | ITEM | VSSL_BLS.CONS_ENG_NAME | PAGE_ITEM | P212002_CONS_ENG_NAME | 212002 | – | MAPPED |  |
| 614 | ITEM | VSSL_BLS.CNCNTRTN_LVL | PAGE_ITEM | P212002_CNCNTRTN_LVL | 212002 | – | MAPPED |  |
| 615 | ITEM | VSSL_BLS.DCLTN_STAT_TYPE | PAGE_ITEM | P212002_DCLTN_STAT_TYPE | 212002 | – | MAPPED |  |
| 616 | ITEM | VSSL_BLS.L_DCLTN_ST_DCLTN_STA_DESC | PAGE_ITEM | P212002_DCLTN_STA_DESC | 212002 | – | MAPPED |  |
| 617 | ITEM | VSSL_BLS.DCLTN_TYPE_CD | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 618 | ITEM | VSSL_BLS.DCLTN_ISN | PAGE_ITEM | P212002_DCLTN_ISN | 212002 | – | MAPPED |  |
| 619 | ITEM | VSSL_BLS.DCLTN_NBR | PAGE_ITEM | P212002_DCLTN_NBR | 212002 | – | MAPPED |  |
| 620 | ITEM | VSSL_BLS.DCLTN_DT | PAGE_ITEM | P212002_DCLTN_DT | 212002 | – | MAPPED |  |
| 621 | ITEM | VSSL_BLS.DCLTN_STA_CD | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 622 | ITEM | VSSL_BLS.DO_NO | PAGE_ITEM | P212002_DO_NO | 212002 | – | MAPPED |  |
| 623 | ITEM | VSSL_BLS.DO_DATE | PAGE_ITEM | P212002_DO_DATE | 212002 | – | MAPPED |  |
| 624 | ITEM | VSSL_BLS.STATS_DCLTN_ISN | PAGE_ITEM | P212002_STATS_DCLTN_ISN | 212002 | – | MAPPED |  |
| 625 | ITEM | VSSL_BLS.PORT_CD | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 626 | ITEM | VSSL_BLS.MFST_NBR | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 627 | ITEM | VSSL_BLS.MFST_DT | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 628 | ITEM | VSSL_BLS.FRGN_PORT_TYPE_CD | PAGE_ITEM | P212002_FRGN_PORT_TYPE_CD | 212002 | – | MAPPED |  |
| 629 | ITEM | VSSL_BLS.MFST_TYPE | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 630 | ITEM | VSSL_BLS.DEST_PORT_CD | PAGE_ITEM | P212002_DEST_PORT_CD | 212002 | – | MAPPED |  |
| 631 | ITEM | VSSL_BLS.OPERATION_YARD_OUT | PAGE_ITEM | P212002_OPERATION_YARD_OUT | 212002 | – | MAPPED |  |
| 632 | ITEM | VSSL_BLS.SUSP_GOV_FLAG | PAGE_ITEM | P212002_SUSP_GOV_FLAG | 212002 | – | MAPPED |  |
| 633 | ITEM | VSSL_BLS.BILL_TYPE | PAGE_ITEM | P212002_BILL_TYPE | 212002 | – | MAPPED |  |
| 634 | ITEM | VSSL_CNTNRS.INSPCT_REASONS_CD | PAGE_ITEM | P212003_INSPCT_REASONS_CD | 212003 | – | MAPPED |  |
| 635 | ITEM | VSSL_CNTNRS.INSPCT_REASONS | PAGE_ITEM | P212003_INSPCT_REASONS | 212003 | – | MAPPED |  |
| 636 | ITEM | VSSL_CNTNRS.XRAY_RESULT | PAGE_ITEM | P212003_XRAY_RESULT | 212003 | – | MAPPED |  |
| 637 | ITEM | VSSL_CNTNRS.DSP_RES_ID | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 638 | ITEM | VSSL_CNTNRS.DLVY_EDI_PENDING | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 639 | ITEM | VSSL_CNTNRS.BL_EDI_PENDING | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 640 | ITEM | VSSL_CNTNRS.CHOSEN_FUN | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 641 | ITEM | VSSL_CNTNRS.CNTNR_SEQ | PAGE_ITEM | P2120_CNTNR_SEQ | 2120 | – | MAPPED |  |
| 642 | ITEM | VSSL_CNTNRS.CNTNR_LOV_BUT | – | – | – | – | DROPPED | LOV / function button: Popup LOV of the item, or a phase 2 function |
| 643 | ITEM | VSSL_CNTNRS.SHPG_AGNT_NBR | PAGE_ITEM | P212003_SHPG_AGNT_NBR | 212003 | – | MAPPED |  |
| 644 | ITEM | VSSL_CNTNRS.SHPG_AGNT_NBR2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 645 | ITEM | VSSL_CNTNRS.AGNT_ARBC_NAME | PAGE_ITEM | P212003_AGNT_ARBC_NAME | 212003 | – | MAPPED |  |
| 646 | ITEM | VSSL_CNTNRS.SHPMT_TYPE_CD | PAGE_ITEM | P212003_SHPMT_TYPE_CD | 212003 | – | MAPPED |  |
| 647 | ITEM | VSSL_CNTNRS.TABALE_STA_CD | PAGE_ITEM | P212003_TABALE_STA_CD | 212003 | – | MAPPED |  |
| 648 | ITEM | VSSL_CNTNRS.CNTNR_MRK | PAGE_ITEM | P212003_CNTNR_MRK | 212003 | – | MAPPED |  |
| 649 | ITEM | VSSL_CNTNRS.CNTNR_TYPE_CD | PAGE_ITEM | P212003_CNTNR_TYPE_CD | 212003 | – | MAPPED |  |
| 650 | ITEM | VSSL_CNTNRS.CNTNR_TYPE_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 651 | ITEM | VSSL_CNTNRS.CNTNR_TYPE | PAGE_ITEM | P212003_CNTNR_TYPE | 212003 | – | MAPPED |  |
| 652 | ITEM | VSSL_CNTNRS.ACTL_TARE_WT | PAGE_ITEM | P212003_ACTL_TARE_WT | 212003 | – | MAPPED |  |
| 653 | ITEM | VSSL_CNTNRS.STRG_LOC_CD | PAGE_ITEM | P212003_STRG_LOC_CD | 212003 | – | MAPPED |  |
| 654 | ITEM | VSSL_CNTNRS.GOODS_WT | PAGE_ITEM | P212003_GOODS_WT | 212003 | – | MAPPED |  |
| 655 | ITEM | VSSL_CNTNRS.PORT_CD | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 656 | ITEM | VSSL_CNTNRS.MFST_NBR | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 657 | ITEM | VSSL_CNTNRS.MFST_DT | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 658 | ITEM | VSSL_CNTNRS.CNTNR_RMRKS | PAGE_ITEM | P212003_CNTNR_RMRKS | 212003 | – | MAPPED |  |
| 659 | ITEM | VSSL_CNTNRS.EMPTY_BL_SEQ | PAGE_ITEM | P212003_EMPTY_BL_SEQ | 212003 | – | MAPPED |  |
| 660 | ITEM | VSSL_CNTNRS.EMPTY_BL_NBR | PAGE_ITEM | P212003_EMPTY_BL_NBR | 212003 | – | MAPPED |  |
| 661 | ITEM | VSSL_CNTNRS.FIXED_FLAG | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 662 | ITEM | VSSL_CNTNRS.INSPCT_RMRKS | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 663 | ITEM | VSSL_CNTNRS.MFST_TYPE | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 664 | ITEM | VSSL_CNTNRS.DEST_PORT_CD | PAGE_ITEM | P212003_DEST_PORT_CD | 212003 | – | MAPPED |  |
| 665 | ITEM | VSSL_CNTNRS.CNTNR_STA_CD | PAGE_ITEM | P212003_CNTNR_STA_CD | 212003 | – | MAPPED |  |
| 666 | ITEM | VSSL_CNTNRS.CNTNR_STA_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 667 | ITEM | VSSL_CNTNRS.OPERATION_YARD_IN | PAGE_ITEM | P212003_OPERATION_YARD_IN | 212003 | – | MAPPED |  |
| 668 | ITEM | VSSL_CNTNRS.OPERATION_YARD_OUT | PAGE_ITEM | P212003_OPERATION_YARD_OUT | 212003 | – | MAPPED |  |
| 669 | ITEM | VSSL_BL_ITEMS.CHOSEN_FUN | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 670 | ITEM | VSSL_BL_ITEMS.L_VC_SHPG_AGNT_NBR | PAGE_ITEM | P212004_L_VC_SHPG_AGNT_NBR | 212004 | – | MAPPED |  |
| 671 | ITEM | VSSL_BL_ITEMS.ITEM_BL_SEQ | PAGE_ITEM | P212004_ITEM_BL_SEQ | 212004 | – | MAPPED |  |
| 672 | ITEM | VSSL_BL_ITEMS.ITEM_BL_NO | PAGE_ITEM | P212004_ITEM_BL_NO | 212004 | – | MAPPED |  |
| 673 | ITEM | VSSL_BL_ITEMS.BL_SEQ | PAGE_ITEM | P212004_BL_SEQ | 212004 | – | MAPPED |  |
| 674 | ITEM | VSSL_BL_ITEMS.ITEM_SEQ | PAGE_ITEM | P2120_ITEM_SEQ | 2120 | – | MAPPED |  |
| 675 | ITEM | VSSL_BL_ITEMS.BL_ITEMS_LOV_BUT | – | – | – | – | DROPPED | LOV / function button: Popup LOV of the item, or a phase 2 function |
| 676 | ITEM | VSSL_BL_ITEMS.GDS_TYPE_CD | PAGE_ITEM | P212004_GDS_TYPE_CD | 212004 | – | MAPPED |  |
| 677 | ITEM | VSSL_BL_ITEMS.GDS_TYPE_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 678 | ITEM | VSSL_BL_ITEMS.GDS_TYPE_DESC | PAGE_ITEM | P212004_GDS_TYPE_DESC | 212004 | – | MAPPED |  |
| 679 | ITEM | VSSL_BL_ITEMS.ITEM_GDS_DESC | PAGE_ITEM | P212004_ITEM_GDS_DESC | 212004 | – | MAPPED |  |
| 680 | ITEM | VSSL_BL_ITEMS.CHASAH | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 681 | ITEM | VSSL_BL_ITEMS.PKG_TYPE_CD | PAGE_ITEM | P212004_PKG_TYPE_CD | 212004 | – | MAPPED |  |
| 682 | ITEM | VSSL_BL_ITEMS.PKG_TYPE_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 683 | ITEM | VSSL_BL_ITEMS.PKG_TYPE_DESC | PAGE_ITEM | P212004_PKG_TYPE_DESC | 212004 | – | MAPPED |  |
| 684 | ITEM | VSSL_BL_ITEMS.OPERATION_YARD_IN | PAGE_ITEM | P212004_OPERATION_YARD_IN | 212004 | – | MAPPED |  |
| 685 | ITEM | VSSL_BL_ITEMS.ITEM_MARK | PAGE_ITEM | P212004_ITEM_MARK | 212004 | – | MAPPED |  |
| 686 | ITEM | VSSL_BL_ITEMS.SH_COUNT | PAGE_ITEM | P212004_SH_COUNT | 212004 | – | MAPPED |  |
| 687 | ITEM | VSSL_BL_ITEMS.OPERATION_YARD_OUT | PAGE_ITEM | P212004_OPERATION_YARD_OUT | 212004 | – | MAPPED |  |
| 688 | ITEM | VSSL_BL_ITEMS.CNTNR_SEQ | PAGE_ITEM | P212004_CNTNR_SEQ | 212004 | – | MAPPED |  |
| 689 | ITEM | VSSL_BL_ITEMS.CNTNR_SEQ2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 690 | ITEM | VSSL_BL_ITEMS.L_VC_CNTNR_MRK | PAGE_ITEM | P212004_L_VC_CNTNR_MRK | 212004 | – | MAPPED |  |
| 691 | ITEM | VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD | PAGE_ITEM | P212004_L_VC_CNTNR_TYPE_CD | 212004 | – | MAPPED |  |
| 692 | ITEM | VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE | PAGE_ITEM | P212004_L_CNTT_CNTNR_TYPE | 212004 | – | MAPPED |  |
| 693 | ITEM | VSSL_BL_ITEMS.REGSTRD_QTY | PAGE_ITEM | P212004_REGSTRD_QTY | 212004 | – | MAPPED |  |
| 694 | ITEM | VSSL_BL_ITEMS.ACTL_QTY | PAGE_ITEM | P212004_ACTL_QTY | 212004 | – | MAPPED |  |
| 695 | ITEM | VSSL_BL_ITEMS.REGSTRD_WT | PAGE_ITEM | P212004_REGSTRD_WT | 212004 | – | MAPPED |  |
| 696 | ITEM | VSSL_BL_ITEMS.ACTL_WGT | PAGE_ITEM | P212004_ACTL_WGT | 212004 | – | MAPPED |  |
| 697 | ITEM | VSSL_BL_ITEMS.STRG_LOC_CD | PAGE_ITEM | P212004_STRG_LOC_CD | 212004 | – | MAPPED |  |
| 698 | ITEM | VSSL_BL_ITEMS.DANGER_STA_CD | PAGE_ITEM | P212004_DANGER_STA_CD | 212004 | – | MAPPED |  |
| 699 | ITEM | VSSL_BL_ITEMS.ITEM_STA_CD | PAGE_ITEM | P212004_ITEM_STA_CD | 212004 | – | MAPPED |  |
| 700 | ITEM | VSSL_BL_ITEMS.EDI_STA_CD | PAGE_ITEM | P212004_EDI_STA_CD | 212004 | – | MAPPED |  |
| 701 | ITEM | VSSL_BL_ITEMS.QTY_BALC | PAGE_ITEM | P212004_QTY_BALC | 212004 | – | MAPPED |  |
| 702 | ITEM | VSSL_BL_ITEMS.WT_BALC | PAGE_ITEM | P212004_WT_BALC | 212004 | – | MAPPED |  |
| 703 | ITEM | VSSL_BL_ITEMS.PORT_CD | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 704 | ITEM | VSSL_BL_ITEMS.MFST_NBR | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 705 | ITEM | VSSL_BL_ITEMS.MFST_DT | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 706 | ITEM | VSSL_BL_ITEMS.MFST_TYPE | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 707 | ITEM | VSSL_BL_ITEMS.DEST_PORT_CD | PAGE_ITEM | P212004_DEST_PORT_CD | 212004 | – | MAPPED |  |
| 708 | ITEM | VSSL_BL_ITEMS.VARIANCE_QTY | PAGE_ITEM | P212004_VARIANCE_QTY | 212004 | – | MAPPED |  |
| 709 | ITEM | VSSL_BL_ITEMS.VARIANCE_WT | PAGE_ITEM | P212004_VARIANCE_WT | 212004 | – | MAPPED |  |
| 710 | ITEM | VSSL_BL_ITEMS.VARIANCE_STA_CD | PAGE_ITEM | P212004_VARIANCE_STA_CD | 212004 | – | MAPPED |  |
| 711 | ITEM | VSSL_BL_ITEMS.VARIANCE_STA_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 712 | ITEM | BL_OWNER.BL_EDI_PENDING | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 713 | ITEM | BL_OWNER.PORT_CD | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 714 | ITEM | BL_OWNER.MFST_TYPE | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 715 | ITEM | BL_OWNER.MFST_TYPE2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 716 | ITEM | BL_OWNER.MFST_NBR | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 717 | ITEM | BL_OWNER.MFST_DT | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 718 | ITEM | BL_OWNER.OWNER_NBR | PAGE_ITEM | P2120_OWNER_NBR | 2120 | – | MAPPED |  |
| 719 | ITEM | BL_OWNER.OWNER_NBR2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 720 | ITEM | BL_OWNER.OWNER_NAME | PAGE_ITEM | P212005_OWNER_NAME | 212005 | – | MAPPED |  |
| 721 | ITEM | BL_OWNER.OWNER_ENG_NAME | PAGE_ITEM | P212005_OWNER_ENG_NAME | 212005 | – | MAPPED |  |
| 722 | ITEM | BL_OWNER.OWNER_ADRS | PAGE_ITEM | P212005_OWNER_ADRS | 212005 | – | MAPPED |  |
| 723 | ITEM | BL_OWNER.IMPR_NBR | PAGE_ITEM | P212005_IMPR_NBR | 212005 | – | MAPPED |  |
| 724 | ITEM | BL_OWNER.IMPR_NBR2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 725 | ITEM | BL_OWNER.ARBC_IMPR_NAME | PAGE_ITEM | P212005_ARBC_IMPR_NAME | 212005 | – | MAPPED |  |
| 726 | ITEM | BL_OWNER.FP_CTRY_CD | PAGE_ITEM | P212005_FP_CTRY_CD | 212005 | – | MAPPED |  |
| 727 | ITEM | BL_OWNER.FP_CTRY_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 728 | ITEM | BL_OWNER.CRTY_ARBC_NAME | PAGE_ITEM | P212005_CRTY_ARBC_NAME | 212005 | – | MAPPED |  |
| 729 | ITEM | BL_OWNER.FP_PORT_CD | PAGE_ITEM | P212005_FP_PORT_CD | 212005 | – | MAPPED |  |
| 730 | ITEM | BL_OWNER.FP_PORT_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 731 | ITEM | BL_OWNER.FP_PORT_ENG_NAME | PAGE_ITEM | P212005_FP_PORT_ENG_NAME | 212005 | – | MAPPED |  |
| 732 | ITEM | BL_OWNER.CTRY_CD | PAGE_ITEM | P212005_CTRY_CD | 212005 | – | MAPPED |  |
| 733 | ITEM | BL_OWNER.CITY_CTRY_ARBC_NAME | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 734 | ITEM | BL_OWNER.CITY_CD | PAGE_ITEM | P212005_CITY_CD | 212005 | – | MAPPED |  |
| 735 | ITEM | BL_OWNER.CITY_CD2 | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 736 | ITEM | BL_OWNER.CITY_ARB_NAME | PAGE_ITEM | P212005_CITY_ARB_NAME | 212005 | – | MAPPED |  |
| 737 | ITEM | BL_OWNER.OWNER_STD_NAME | PAGE_ITEM | P212005_OWNER_STD_NAME | 212005 | – | MAPPED |  |
| 738 | ITEM | BL_OWNER.FP_PORT_TYPE_CD | PAGE_ITEM | P212005_FP_PORT_TYPE_CD | 212005 | – | MAPPED |  |
| 739 | ITEM | BL_OWNER.FP_PORT_ARBC_NAME | – | – | – | – | DROPPED | not displayed / Designer helper item (CG$ / control) |
| 740 | ITEM | BL_OWNER.TEL_NBR | PAGE_ITEM | P212005_TEL_NBR | 212005 | – | MAPPED |  |
| 741 | ITEM | BL_OWNER.FAX_NBR | PAGE_ITEM | P212005_FAX_NBR | 212005 | – | MAPPED |  |
| 742 | ITEM | BL_OWNER.POB_NBR | PAGE_ITEM | P212005_POB_NBR | 212005 | – | MAPPED |  |
| 743 | ITEM | BL_OWNER.PSTL_NBR | PAGE_ITEM | P212005_PSTL_NBR | 212005 | – | MAPPED |  |
| 744 | ITEM | BL_OWNER.DEST_PORT_CD | PAGE_ITEM | P212005_DEST_PORT_CD | 212005 | – | MAPPED |  |
| 745 | ITEM | BL_OWNER.EMAIL_ADDRESS | PAGE_ITEM | P212005_EMAIL_ADDRESS | 212005 | – | MAPPED |  |
| 746 | ITEM | MFST_ROUTES.PORT_CD | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 747 | ITEM | MFST_ROUTES.PORT_CD2 | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 748 | ITEM | MFST_ROUTES.ROUTE_ISN | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 749 | ITEM | MFST_ROUTES.MFST_TYPE | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 750 | ITEM | MFST_ROUTES.MFST_NBR | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 751 | ITEM | MFST_ROUTES.MFST_DT | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 752 | ITEM | MFST_ROUTES.ORDER_SEQ | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 753 | ITEM | MFST_ROUTES.CTRY_CD | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 754 | ITEM | MFST_ROUTES.CTRY_CD2 | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 755 | ITEM | MFST_ROUTES.FRGN_PORT_CD | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 756 | ITEM | MFST_ROUTES.FRGN_PORT_RMRKS | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 757 | ITEM | MFST_ROUTES.PORT_TYPE_CD | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 758 | ITEM | MFST_ROUTES.PORT_TYPE_CD2 | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 759 | ITEM | MFST_ROUTES.SRCE_SITE | – | – | – | – | DROPPED | Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23) |
| 760 | PROGRAM_UNIT | KEY_CONTROL | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 761 | PROGRAM_UNIT | KEY_CONTROL | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 762 | PROGRAM_UNIT | CHECK_TIMEOUT | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 763 | PROGRAM_UNIT | MOUSE_CLICK | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 764 | PROGRAM_UNIT | TOGGEL_WND | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 765 | PROGRAM_UNIT | PRINT_REPORT | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 766 | PROGRAM_UNIT | EXECUTE_FUNCTION | PROCESS | EXECUTE-FUNCTION | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 767 | PROGRAM_UNIT | TERMINATE_FUN | PACKAGE | FORMS_APX.FORM_TRIGGER_FAILURE in the function members (APEX rolls back) | – | – | MAPPED | declarative APEX |
| 768 | PROGRAM_UNIT | CHECK_EDI_MSG_LOV | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 769 | PROGRAM_UNIT | CHECK_EDI_MSG_TIMER | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 770 | PROGRAM_UNIT | CHECK_EDI_ROLE_ID | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 771 | PROGRAM_UNIT | EDI_MSG_LOV | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 772 | PROGRAM_UNIT | FOR_EDI_MSG | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 773 | PROGRAM_UNIT | RETURN_MSG | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 774 | PROGRAM_UNIT | TURN_MSG | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 775 | PROGRAM_UNIT | WHEN_TIMER_EXPIRED_MSG | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 776 | PROGRAM_UNIT | CG$WHEN_NEW_FORM_INSTANCE | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 777 | PROGRAM_UNIT | CGDV$POPULATE_DYNAMIC_LISTS | LOV | REFERENCE_CODES LOVs (spec 6) | – | – | MAPPED | declarative APEX |
| 778 | PROGRAM_UNIT | CGFK$QRY_VSSL_MFSTS_VM_SHP_FK | PAGE_ITEM | P2120_L_SHP_VSSL_ARBC_NAME | 2120 | SPSS2120.VSSL_MFSTS | MAPPED |  |
| 779 | PROGRAM_UNIT | CGFK$CHK_VSSL_MFSTS_VM_SHP_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 780 | PROGRAM_UNIT | CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK | PAGE_ITEM | P2120_AGNT_ARBC_NAME | 2120 | SPSS2120.VSSL_MFSTS | MAPPED |  |
| 781 | PROGRAM_UNIT | CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 782 | PROGRAM_UNIT | CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2 | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 783 | PROGRAM_UNIT | CGFK$QRY_VSSL_MFSTS_VM_SDP_FK | PAGE_ITEM | P2120_PORT_NAME | 2120 | SPSS2120.VSSL_MFSTS | MAPPED |  |
| 784 | PROGRAM_UNIT | CGFK$CHK_VSSL_MFSTS_VM_SDP_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 785 | PROGRAM_UNIT | CGUV$CHK_VM_UK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 786 | PROGRAM_UNIT | CGUV$CHK_VM_ARVL_UK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 787 | PROGRAM_UNIT | CGFK$CHK_VSSL_BLS_VB_VM_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 788 | PROGRAM_UNIT | CGFK$QRY_VSSL_BLS_VB_SHAG_FK | PAGE_ITEM | P212002_AGNT_ARBC_NAME | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 789 | PROGRAM_UNIT | CGFK$CHK_VSSL_BLS_VB_SHAG_FK | PACKAGE | SPSS2120.BLS_SHPG_AGNT_NBR_VALIDATION | – | SPSS2120.BLS_SHPG_AGNT_NBR_VALIDATION | MAPPED |  |
| 790 | PROGRAM_UNIT | CG$SPSS2120_PROD_GLOBALS | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 791 | PROGRAM_UNIT | CGFK$QRY_VSSL_BLS_VB_SDP_FK | PAGE_ITEM | P212002_PORT_NAME | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 792 | PROGRAM_UNIT | CGFK$CHK_VSSL_BLS_VB_SDP_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 793 | PROGRAM_UNIT | CGSF$CLRLU_VSSL_BLS_VB_SDP_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 794 | PROGRAM_UNIT | CGFK$QRY_VSSL_BLS_VB_PC_FK | PAGE_ITEM | P212002_PC_PORT_CNTRCTR_ANAME | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 795 | PROGRAM_UNIT | CGFK$CHK_VSSL_BLS_VB_PC_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 796 | PROGRAM_UNIT | CGSF$CLRLU_VSSL_BLS_VB_PC_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 797 | PROGRAM_UNIT | CGFK$QRY_VSSL_BLS_VB_OBYR_FK | PAGE_ITEM | P212002_BUYER_ARBC_NAME | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 798 | PROGRAM_UNIT | CGFK$CHK_VSSL_BLS_VB_OBYR_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 799 | PROGRAM_UNIT | CGFK$QRY_VSSL_BLS_VB_FP_FK | PAGE_ITEM | P212002_CRTY_ARBC_NAME | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 800 | PROGRAM_UNIT | CGFK$CHK_VSSL_BLS_VB_FP_FK | PACKAGE | SPSS2120.FRGN_PORT_CD_VALIDATION | – | SPSS2120.FRGN_PORT_CD_VALIDATION | MAPPED |  |
| 801 | PROGRAM_UNIT | CGFK$CHK_VSSL_BLS_VB_BO_FK | PACKAGE | SPSS2120.OWNER_NBR_VALIDATION | – | SPSS2120.OWNER_NBR_VALIDATION | MAPPED |  |
| 802 | PROGRAM_UNIT | CGUV$CHK_VB_BL_NBR_UK | PACKAGE | SPSS2120.BL_NBR_VALIDATION | – | SPSS2120.BL_NBR_VALIDATION | MAPPED |  |
| 803 | PROGRAM_UNIT | CGFK$CHK_VSSL_CNTNRS_VC_VM_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 804 | PROGRAM_UNIT | CGFK$QRY_VSSL_CNTNRS_VC_SHAG_F | PAGE_ITEM | P212003_AGNT_ARBC_NAME | 212003 | SPSS2120.VSSL_CNTNRS | MAPPED |  |
| 805 | PROGRAM_UNIT | CGFK$CHK_VSSL_CNTNRS_VC_SHAG_F | PACKAGE | SPSS2120.CNTNRS_AGNT_NBR_VALIDATION | – | SPSS2120.CNTNRS_AGNT_NBR_VALIDATION | MAPPED |  |
| 806 | PROGRAM_UNIT | CGFK$QRY_VSSL_CNTNRS_VC_CT_FK | PAGE_ITEM | P212003_CNTNR_TYPE | 212003 | SPSS2120.VSSL_CNTNRS | MAPPED |  |
| 807 | PROGRAM_UNIT | CGFK$CHK_VSSL_CNTNRS_VC_CT_FK | PACKAGE | SPSS2120.CNTNR_TYPE_CD_VALIDATION | – | SPSS2120.CNTNR_TYPE_CD_VALIDATION | MAPPED |  |
| 808 | PROGRAM_UNIT | CGUV$CHK_SVCNTNR_UK | PACKAGE | SPSS2120.CNTNR_MRK_VALIDATION | – | SPSS2120.CNTNR_MRK_VALIDATION | MAPPED |  |
| 809 | PROGRAM_UNIT | CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 810 | PROGRAM_UNIT | CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_ | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 811 | PROGRAM_UNIT | CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_ | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 812 | PROGRAM_UNIT | CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT | PAGE_ITEM | P212004_GDS_TYPE_DESC | 212004 | SPSS2120.VSSL_BL_ITEMS | MAPPED |  |
| 813 | PROGRAM_UNIT | CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT | PACKAGE | SPSS2120.GDS_TYPE_CD_VALIDATION | – | SPSS2120.GDS_TYPE_CD_VALIDATION | MAPPED |  |
| 814 | PROGRAM_UNIT | CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_ | PAGE_ITEM | P212004_PKG_TYPE_DESC | 212004 | SPSS2120.VSSL_BL_ITEMS | MAPPED |  |
| 815 | PROGRAM_UNIT | CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_ | PACKAGE | SPSS2120.PKG_TYPE_CD_VALIDATION | – | SPSS2120.PKG_TYPE_CD_VALIDATION | MAPPED |  |
| 816 | PROGRAM_UNIT | CGFK$QRY_BL_OWNER_BO_IMP_FK | PAGE_ITEM | P212005_ARBC_IMPR_NAME | 212005 | SPSS2120.BL_OWNER | MAPPED |  |
| 817 | PROGRAM_UNIT | CGFK$CHK_BL_OWNER_BO_IMP_FK | DA | BL_OWNER IMPR_NBR WHEN-VALIDATE-ITEM | 212005 | SPSS2120.BL_OWNER | MAPPED |  |
| 818 | PROGRAM_UNIT | CGFK$QRY_BL_OWNER_BO_FP_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 819 | PROGRAM_UNIT | CGFK$CHK_BL_OWNER_BO_FP_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 820 | PROGRAM_UNIT | CGSF$CLRLU_BL_OWNER_BO_FP_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 821 | PROGRAM_UNIT | CGFK$QRY_BL_OWNER_BO_CT_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 822 | PROGRAM_UNIT | CGFK$CHK_BL_OWNER_BO_CT_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 823 | PROGRAM_UNIT | CGSF$CLRLU_BL_OWNER_BO_CT_FK | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 824 | PROGRAM_UNIT | CGRI$CHK_VSSL_BLS | PROCESS | VSSL_BLS PRE-DELETE | 212002 | SPSS2120.VSSL_BLS_PRE_DELETE | MAPPED |  |
| 825 | PROGRAM_UNIT | CGRI$CHK_VSSL_CNTNRS | PROCESS | VSSL_CNTNRS PRE-DELETE | 212003 | SPSS2120.VSSL_CNTNRS_PRE_DELETE | MAPPED |  |
| 826 | PROGRAM_UNIT | CGRI$CHK_VSSL_BL_ITEMS | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 827 | PROGRAM_UNIT | CGRI$CHK_BL_OWNERS | PACKAGE | SPSS2120 look-up / key / restrict members | – | – | MAPPED | Designer look-up / unique key / delete-restrict unit (folded into the members that use it) |
| 828 | PROGRAM_UNIT | CGTE$CHECK_CONSTRAINT_VIO | MESSAGE | Text Messages of the constraints (spec 11) | – | – | MAPPED | declarative APEX |
| 829 | PROGRAM_UNIT | CGLY$DISPLAY_CANVASES | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 830 | PROGRAM_UNIT | CGLY$GET_RELATED_CANVASES | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 831 | PROGRAM_UNIT | CGLY$RAISE_CANVAS | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 832 | PROGRAM_UNIT | CGLY$CANVAS_MANAGEMENT | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 833 | PROGRAM_UNIT | CGBS$TOGGLE | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 834 | PROGRAM_UNIT | CGBS$SET_QUERY_MODE | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 835 | PROGRAM_UNIT | CGBS$MESSAGE_QUERY_MODE | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL) |
| 836 | PROGRAM_UNIT | TRNFR_BL_TO_ANTHR_MFST | PROCESS | TARGET MANIFEST | 212002 | SPSS2120.CALL_VSSL_MNFST_LOV | MAPPED |  |
| 837 | PROGRAM_UNIT | SUBMIT_BL | DA | SUBMIT_BL EXECUTE-FUNCTION | 2120 | SPSS2120.TMPLT | MAPPED |  |
| 838 | PROGRAM_UNIT | START_SUPPORT | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 839 | PROGRAM_UNIT | SET_BLOCK_ITEMS | PAGE_ITEM | Read Only conditions (WHEN-NEW-RECORD-INSTANCE flags) | – | – | MAPPED | declarative APEX |
| 840 | PROGRAM_UNIT | SEA_SHPMT_CALL_AGNTS_LOV | PAGE_ITEM | P212002_SHPG_AGNT_NBR | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 841 | PROGRAM_UNIT | RESET_ITEMS | PAGE_ITEM | flags recomputed on every dialog load | – | – | MAPPED | declarative APEX |
| 842 | PROGRAM_UNIT | RESET_BLOCKS | PAGE_ITEM | idem | – | – | MAPPED | declarative APEX |
| 843 | PROGRAM_UNIT | RE_EXPORT_BILL | PROCESS | TARGET MANIFEST | 212002 | SPSS2120.CALL_VSSL_MNFST_LOV | MAPPED |  |
| 844 | PROGRAM_UNIT | INSERT_GROUP_CHECK | PACKAGE | SPSS2120.BL_ITEMS_GROUP_INSERT | – | SPSS2120.BL_ITEMS_GROUP_INSERT | MAPPED |  |
| 845 | PROGRAM_UNIT | INSERT_CHASIH_GROUP | BUTTON | CD55_INSRT_CHASIH_GRP | 212004 | – | MAPPED |  |
| 846 | PROGRAM_UNIT | INIT_FORM | PROCESS | WHEN-NEW-FORM-INSTANCE | 2120 | SPSS2120.WHEN_NEW_FORM_INSTANCE | MAPPED |  |
| 847 | PROGRAM_UNIT | GET_EXCEED_BL | PACKAGE | SPSS2120.BLS_AGNT_WHEN_VALIDATE_ITEM | – | SPSS2120.BLS_AGNT_WHEN_VALIDATE_ITEM | MAPPED |  |
| 848 | PROGRAM_UNIT | GET_ENTRD_WT | PACKAGE | SPSS2120 private item_entries | – | – | MAPPED |  |
| 849 | PROGRAM_UNIT | GET_ENTRD_QTY | PACKAGE | SPSS2120 private item_entries | – | – | MAPPED |  |
| 850 | PROGRAM_UNIT | GET_CNTNR_COUNT | PACKAGE | SPSS2120.BL_ITEMS_GROUP_INSERT (count of the chosen containers) | – | – | MAPPED | declarative APEX |
| 851 | PROGRAM_UNIT | EXEC_FUNS | PROCESS | EXECUTE-FUNCTION | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 852 | PROGRAM_UNIT | EXEC_FUN_CD_04453 | PROCESS | BLS FUNCTION | 212002 | SPSS2120.BLS_FUNCTION | MAPPED |  |
| 853 | PROGRAM_UNIT | EXEC_FUN_CD_04451 | PACKAGE | SPSS2120 private cancel_xray | – | – | MAPPED |  |
| 854 | PROGRAM_UNIT | EDIT_CNTNR_MRK | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 855 | PROGRAM_UNIT | DSP_OWNER_CNTNRS | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 856 | PROGRAM_UNIT | DSP_OWNER_BLS | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 857 | PROGRAM_UNIT | DSP_CNTNR_BLS | PAGE_ITEM | P9006_P_PORT_CD | 9006 | – | MAPPED |  |
| 858 | PROGRAM_UNIT | DSP_BL_CNTNRS | PAGE_ITEM | P9007_P_PORT_CD | 9007 | – | MAPPED |  |
| 859 | PROGRAM_UNIT | DO_SET_2_COLS | PAGE_ITEM | P212002_XRAY_PLC_TRANSFER | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 860 | PROGRAM_UNIT | DISABLE_PTROL | REGION | CG_TAB_PAGE_1 (بلد الشحن) | 212002 | – | MAPPED |  |
| 861 | PROGRAM_UNIT | DISABLE_IMP | REGION | CG_TAB_PAGE_1 (بلد الشحن) | 212002 | – | MAPPED |  |
| 862 | PROGRAM_UNIT | CLEAR_CNTNR_WITH_CASE | PACKAGE | SPSS2120.EXEC_FUNS | – | SPSS2120.EXEC_FUNS | MAPPED |  |
| 863 | PROGRAM_UNIT | CHNG_MFST_STG | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 864 | PROGRAM_UNIT | CHK_UNLD_DT_UPDT | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 865 | PROGRAM_UNIT | CHK_NUMERIC | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 866 | PROGRAM_UNIT | CHK_EXPORT_CNTNR_OPEN | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 867 | PROGRAM_UNIT | CHK_CRCT_ITEM_WT | PACKAGE | SPSS2120 private check_item_correction | – | – | MAPPED |  |
| 868 | PROGRAM_UNIT | CHK_CRCT_ITEM_QTY | PACKAGE | SPSS2120 private check_item_correction | – | – | MAPPED |  |
| 869 | PROGRAM_UNIT | CHK_BL_CNTNRS | PACKAGE | SPSS2120 private bl_containers_error | – | – | MAPPED |  |
| 870 | PROGRAM_UNIT | CHECK_PENALITIES_VSS_BILLS | PACKAGE | SPSS2120.VSSL_BLS_PRE_DELETE | – | SPSS2120.VSSL_BLS_PRE_DELETE | MAPPED |  |
| 871 | PROGRAM_UNIT | CHECK_OP | PACKAGE | SPSS2120 private chassis_pattern_valid | – | – | MAPPED |  |
| 872 | PROGRAM_UNIT | CHECK_ITEM_VALIDTY | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 873 | PROGRAM_UNIT | CHECK_ITEMS_SHACIH | PACKAGE | SPSS2120.BL_ITEMS_GROUP_INSERT | – | SPSS2120.BL_ITEMS_GROUP_INSERT | MAPPED |  |
| 874 | PROGRAM_UNIT | CHECK_ITEMS_DATA | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 875 | PROGRAM_UNIT | CHECK_DCLTN | PACKAGE | SPSS2120.CHECK_FUNCTION | – | SPSS2120.CHECK_FUNCTION | MAPPED |  |
| 876 | PROGRAM_UNIT | CHECK_CAN_CANCEL_XRAY | PACKAGE | SPSS2120 private cancel_xray | – | – | MAPPED |  |
| 877 | PROGRAM_UNIT | CHECK_BL_FEES | PACKAGE | SPSS2120 private bl_fees_paid | – | – | MAPPED |  |
| 878 | PROGRAM_UNIT | CHANGE_BLOCK_ITEMS_PROPS | PROCESS | FUNCTION MODE | 212002 | SPSS2120.FUNCTION_MODE | MAPPED |  |
| 879 | PROGRAM_UNIT | CANCEL_CNTNR_XRAY | PACKAGE | SPSS2120.EXEC_FUNS | – | SPSS2120.EXEC_FUNS | MAPPED |  |
| 880 | PROGRAM_UNIT | CALL_VSSL_MNFST_LOV | PROCESS | TARGET MANIFEST | 212002 | SPSS2120.CALL_VSSL_MNFST_LOV | MAPPED |  |
| 881 | PROGRAM_UNIT | CALL_MULTI_CNTNR_LOV | PAGE_ITEM | P212004_SELECTED_CNTNRS | 212004 | SPSS2120.PU | MAPPED |  |
| 882 | PROGRAM_UNIT | CALL_MULTI_BL_ITEMS_LOV | PROCESS | DECOMP NEXT | 212002 | SPSS2120.DECOMP_NEXT | MAPPED |  |
| 883 | PROGRAM_UNIT | CALL_FRGN_PORTS_LOV | PAGE_ITEM | P212002_FRGN_PORT_CD | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 884 | PROGRAM_UNIT | CALL_CTRY_LOV | PAGE_ITEM | P212002_CTRY_CD | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 885 | PROGRAM_UNIT | CALL_CANCEL_BL | PACKAGE | SPSS2120.EXEC_FUNS | – | SPSS2120.EXEC_FUNS | MAPPED |  |
| 886 | PROGRAM_UNIT | CALL_BL_INSTS | PAGE_ITEM | P9008_P_PORT_CD | 9008 | – | MAPPED |  |
| 887 | PROGRAM_UNIT | CALL_AGNTS_LOV | PAGE_ITEM | P212002_SHPG_AGNT_NBR | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 888 | PROGRAM_UNIT | BLS_IN_CRRCT | PACKAGE | SPSS2120 private bls_in_correction | – | – | MAPPED |  |
| 889 | PROGRAM_UNIT | BL_PARTATIONS | PROCESS | DECOMP START | 212002 | SPSS2120.DECOMP_START | MAPPED |  |
| 890 | PROGRAM_UNIT | BL_DEL_ALL_ITEMS | PACKAGE | SPSS2120.EXEC_FUNS | – | SPSS2120.EXEC_FUNS | MAPPED |  |
| 891 | PROGRAM_UNIT | ADJ_FUNS | DA | VSSL_BLS CURSOR | 2120 | – | MAPPED |  |
| 892 | PROGRAM_UNIT | ADJ_1_COL | PROCESS | VSSL_CNTNRS WHEN-NEW-RECORD-INSTANCE | 212003 | SPSS2120.CNTNRS_NEW_RECORD_INSTANCE | MAPPED |  |
| 893 | PROGRAM_UNIT | ADD_CNTNS_GRP_ITEMS | BUTTON | CD50_INSRT_CNTNRS_GRP | 212004 | – | MAPPED |  |
| 894 | PROGRAM_UNIT | ACTION_CRCT_ITEM_WT | PACKAGE | SPSS2120.VSSL_BL_ITEMS_PRE_UPDATE | – | SPSS2120.VSSL_BL_ITEMS_PRE_UPDATE | MAPPED |  |
| 895 | PROGRAM_UNIT | ACTION_CRCT_ITEM_QTY | PROCESS | VSSL_BL_ITEMS PRE-UPDATE | 212004 | SPSS2120.VSSL_BL_ITEMS_PRE_UPDATE | MAPPED |  |
| 896 | PROGRAM_UNIT | ACCEPT_BL | PACKAGE | SPSS2120.EXEC_FUNS | – | SPSS2120.EXEC_FUNS | MAPPED |  |
| 897 | PROGRAM_UNIT | SETUP_MNSFT_TYPE | PROCESS | LABELS | 212002 | SPSS2120.SETUP_MNSFT_TYPE | MAPPED |  |
| 898 | PROGRAM_UNIT | INIT_REC | PROCESS | WHEN-CREATE-RECORD | 2120 | SPSS2120.WHEN_CREATE_RECORD | MAPPED |  |
| 899 | PROGRAM_UNIT | CHECK_MFST_CNTNRS | PROCESS | POST-QUERY | 2120 | SPSS2120.POST_QUERY | MAPPED |  |
| 900 | PROGRAM_UNIT | SHOW_VSSL_MNFST_LOV | PAGE | SPSS2120_SEARCH (212001) | – | – | MAPPED | declarative APEX |
| 901 | PROGRAM_UNIT | SHOW_MFST_LOV | DA | MFST_NBR WHEN-VALIDATE-ITEM | 2120 | SPSS2120.VSSL_MFSTS | MAPPED |  |
| 902 | PROGRAM_UNIT | MNFST_LOV | PAGE | SPSS2120_SEARCH (212001) | – | – | MAPPED | declarative APEX |
| 903 | PROGRAM_UNIT | SHOW_DCLTN | PAGE_ITEM | P212002_DCLTN_STAT_TYPE | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 904 | PROGRAM_UNIT | GET_OWNER_DLV | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 905 | PROGRAM_UNIT | GET_BL_DCLTN_STATS | PACKAGE | SPSS2120 private delivery_declaration | – | – | MAPPED |  |
| 906 | PROGRAM_UNIT | GET_BL_DCLTN | PACKAGE | SPSS2120 private delivery_declaration | – | – | MAPPED |  |
| 907 | PROGRAM_UNIT | FILL_VYG | PAGE_ITEM | P212002_APP_NBR | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 908 | PROGRAM_UNIT | FILL_STRG_REQ | PAGE_ITEM | P212002_APP_NBR | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 909 | PROGRAM_UNIT | FILL_LOAD_PERMIT | PAGE_ITEM | P212002_APP_NBR | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 910 | PROGRAM_UNIT | FILL_DLVY_ORDER | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 911 | PROGRAM_UNIT | CHECK_BL_AGNT | VALIDATION | BL_SEQ VALIDATION | 212002 | SPSS2120.BL_SEQ_VALIDATION | MAPPED |  |
| 912 | PROGRAM_UNIT | GET_CNT_DCLTN | PROCESS | EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer) | 2120 | SPSS2120.EXEC_FUNS | MAPPED |  |
| 913 | PROGRAM_UNIT | CHECK_CNTNR_BL_STATE | PACKAGE | SPSS2120 private container_bl_state | – | – | MAPPED |  |
| 914 | PROGRAM_UNIT | CHECK_CNTNR_BL_STAGE | PACKAGE | SPSS2120 private container_bl_stage | – | – | MAPPED |  |
| 915 | PROGRAM_UNIT | CHECK_CNTNR_AGNT | VALIDATION | CNTNR_SEQ VALIDATION | 212003 | SPSS2120.CNTNR_SEQ_VALIDATION | MAPPED |  |
| 916 | PROGRAM_UNIT | CHK_BL_STRG | VALIDATION | VSSL_BL_ITEMS STRG_LOC_CD VALIDATION | 212004 | SPSS2120.ITEMS_STRG_LOC_CD_VALIDATION | MAPPED |  |
| 917 | PROGRAM_UNIT | SHOW_BL_OWNERS | DA | OWNER_NBR WHEN-VALIDATE-ITEM | 212002 | SPSS2120.VSSL_BLS | MAPPED |  |
| 918 | PROGRAM_UNIT | CHECK_OWNER_BL_STATE | PACKAGE | SPSS2120.BL_OWNER_NEW_RECORD_INSTANCE | – | SPSS2120.BL_OWNER_NEW_RECORD_INSTANCE | MAPPED |  |
| 919 | RELATION | CGFK$VB_VM_FK | REGION | VSSL_BLS grid SQL (manifest keys) | 2120 | – | MAPPED | dialogs: MANIFEST CONTEXT / CURRENT BL processes |
| 920 | RELATION | CGFK$VC_VM_FK | REGION | VSSL_CNTNRS grid SQL (manifest keys) | 2120 | – | MAPPED | dialogs: MANIFEST CONTEXT / CURRENT BL processes |
| 921 | RELATION | CGFK$VBI_VB_FK | REGION | VSSL_BL_ITEMS grid SQL (BL_SEQ = selected BL, P2120_BL_SEQ) | 2120 | – | MAPPED | dialogs: MANIFEST CONTEXT / CURRENT BL processes |
| 922 | LOV | CGDV$MFST_ROUTES_PORT_TYPE_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 923 | LOV | CGFK$MFST_ROUTES_CTRY_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 924 | LOV | CGFK$MFST_ROUTES_PORT_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 925 | LOV | CGFK$BL_OWNER_CITY_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 926 | LOV | CGFK$BL_OWNER_IMPR_NBR | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 927 | LOV | CGFK$VSSL_BL_ITEMS_PKG_TYPE_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 928 | LOV | CGFK$VSSL_BL_ITEMS_GDS_TYPE_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 929 | LOV | CGFK$VSSL_BL_ITEMS_CNTNR_SEQ | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 930 | LOV | CGFK$VSSL_CNTNRS_CNTNR_TYPE_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 931 | LOV | CGFK$VSSL_CNTNRS_SHPG_AGNT_NBR | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 932 | LOV | CGFK$VSSL_BLS_OWNER_NBR | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 933 | LOV | CGFK$VSSL_BLS_CTRY_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 934 | LOV | CGFK$VSSL_BLS_BUYER_NBR | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 935 | LOV | CGFK$VSSL_BLS_PORT_CNTRCTR_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 936 | LOV | CGFK$VSSL_BLS_DLVRY_PORT_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 937 | LOV | CGFK$VSSL_BLS_SHPG_AGNT_NBR | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 938 | LOV | CGDV$BL_OWNER_MFST_TYPE | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 939 | LOV | CGDV$VSSL_BL_ITEMS_VARIANCE_ST | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 940 | LOV | CGDV$VSSL_CNTNRS_CNTNR_STA_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 941 | LOV | CGDV$VSSL_BLS_EDI_STA_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 942 | LOV | CGDV$VSSL_MFSTS_EDI_STA_CD | – | – | – | – | DROPPED | Designer LOV; replaced by the shared LOVs of spec 6 |
| 943 | RECORD_GROUP | CGDV$PORT_TYPE_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 944 | RECORD_GROUP | CGLT$CVS_DATA | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 945 | RECORD_GROUP | CGFK$MFST_ROUTES_CTRY_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 946 | RECORD_GROUP | CGFK$MFST_ROUTES_PORT_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 947 | RECORD_GROUP | CGFK$BL_OWNER_CITY_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 948 | RECORD_GROUP | CGFK$BL_OWNER_IMPR_NBR | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 949 | RECORD_GROUP | CGFK$VSSL_BL_ITEMS_PKG_TYPE_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 950 | RECORD_GROUP | CGFK$VSSL_BL_ITEMS_GDS_TYPE_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 951 | RECORD_GROUP | CGFK$VSSL_BL_ITEMS_CNTNR_SEQ | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 952 | RECORD_GROUP | CGFK$VSSL_CNTNRS_CNTNR_TYPE_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 953 | RECORD_GROUP | CGFK$VSSL_CNTNRS_SHPG_AGNT_NBR | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 954 | RECORD_GROUP | CGFK$VSSL_BLS_OWNER_NBR | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 955 | RECORD_GROUP | CGFK$VSSL_BLS_CTRY_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 956 | RECORD_GROUP | CGFK$VSSL_BLS_BUYER_NBR | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 957 | RECORD_GROUP | CGFK$VSSL_BLS_PORT_CNTRCTR_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 958 | RECORD_GROUP | CGFK$VSSL_BLS_DLVRY_PORT_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 959 | RECORD_GROUP | CGFK$VSSL_BLS_SHPG_AGNT_NBR | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 960 | RECORD_GROUP | CGDV$MFST_TYPES | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 961 | RECORD_GROUP | CGDV$BL_ITEM_VARIANCE_STATUS | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 962 | RECORD_GROUP | CGDV$CNTNR_STATUS | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 963 | RECORD_GROUP | CGDV$EDI_STAUS_CODES | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 964 | LOV_FORM | LOV_CNTNR_BLS | PAGE | LOV_CNTNR_BLS (9006, read-only dialog) | 9006 | SPSS2120.CALL_FUNCTION | MAPPED | display list of a function (CD10 / CD30 / SHOW_BL_INSTS) |
| 965 | LOV_FORM | LOV_BL_CNTNRS | PAGE | LOV_BL_CNTNRS (9007, read-only dialog) | 9007 | SPSS2120.CALL_FUNCTION | MAPPED | display list of a function (CD10 / CD30 / SHOW_BL_INSTS) |
| 966 | LOV_FORM | LOV_BL_INSTS | PAGE | LOV_BL_INSTS (9008, read-only dialog) | 9008 | SPSS2120.CALL_FUNCTION | MAPPED | display list of a function (CD10 / CD30 / SHOW_BL_INSTS) |
| 967 | LOV_FORM | LOV_MULTI_CNTNRS | LOV | LOV_MULTI_CNTNRS (Checkbox Group P212004_SELECTED_CNTNRS) | – | SPSS2120.CALL_FUNCTION | MAPPED | called by a function (phase 2) |
| 968 | LOV_FORM | LOV_MULTI_BL_ITEMS | LOV | LOV_MULTI_BL_ITEMS (Checkbox Group P212002_DECOMP_ITEMS) | – | SPSS2120.CALL_FUNCTION | MAPPED | called by a function (phase 2) |
| 969 | LOV_FORM | SUPPORT_ENTRY | LOV | SUPPORT_ENTRY (9001, dialog) | – | SPSS2120.CALL_FUNCTION | MAPPED | called by a function (phase 2) |
| 970 | LOV_FORM | LOV_FRAME_AGNTS | LOV | LOV_FRAME_AGNTS | – | – | MAPPED | called LOV form -> shared LOV (LOV_APX 009) |
| 971 | LOV_FORM | LOV_BL_OWNERS | LOV | LOV_BL_OWNERS | – | – | MAPPED | called LOV form -> shared LOV (LOV_APX 009) |
| 972 | LOV_FORM | LOV_VSSL_CNTNRS | LOV | LOV_VSSL_CNTNRS | – | – | MAPPED | called LOV form -> shared LOV (LOV_APX 009) |
| 973 | LOV_FORM | LOV_OIL_BUYERS | LOV | LOV_OIL_BUYERS | – | – | MAPPED | called LOV form -> shared LOV (LOV_APX 009) |
| 974 | LOV_FORM | LOV_CNTNR_TYPES | LOV | LOV_CNTNR_TYPES | – | – | MAPPED | called LOV form -> shared LOV (LOV_APX 009) |
| 975 | LOV_FORM | LOV_SEA_FRGN_PORTS | LOV | LOV_BL_FRGN_PORTS / LOV_OWNER_FRGN_PORTS | – | – | MAPPED | called LOV form -> shared LOV (LOV_APX 009) |
| 976 | LOV_FORM | LOV_IMPR | LOV | LOV_IMPR | – | – | MAPPED | called LOV form -> shared LOV (LOV_APX 009) |
| 977 | LOV_FORM | LOV_VSSL_MFSTS | LOV | SPSS2120_SEARCH (212001) / LOV_OPEN_MANIFESTS (functions) | – | – | MAPPED | called LOV form -> shared LOV (LOV_APX 009) |
| 978 | LOV_FORM | LOV_VSSL_BLS | LOV | VSSL_BLS grid of page 2120 / page 9003 (DSP_OWNER_BLS) | – | – | MAPPED | called LOV form -> shared LOV (LOV_APX 009) |
| 979 | ALERT | CG$ASK_COMMIT | – | – | – | – | DROPPED | OLB alert (ask commit / system error): APEX saves on submit |
| 980 | ALERT | CFG_ASK_COMMIT | – | – | – | – | DROPPED | OLB alert (ask commit / system error): APEX saves on submit |
| 981 | ALERT | CFG_SYSTEM_ERROR | – | – | – | – | DROPPED | OLB alert (ask commit / system error): APEX saves on submit |
| 982 | ALERT | CFG_ERROR | MESSAGE | validation texts / page messages (FORMS_APX) | – | – | MAPPED | STR.DispAlert / DispArbMsg |
| 983 | ALERT | CFG_INFORMATION | MESSAGE | validation texts / page messages (FORMS_APX) | – | – | MAPPED | STR.DispAlert / DispArbMsg |
| 984 | ALERT | CFG_WARNING_A | MESSAGE | validation texts / page messages (FORMS_APX) | – | – | MAPPED | STR.DispAlert / DispArbMsg |
| 985 | ALERT | USR_WARNING_B | MESSAGE | validation texts / page messages (FORMS_APX) | – | – | MAPPED | STR.DispAlert / DispArbMsg |
| 986 | ALERT | USR_WARNING_C | MESSAGE | validation texts / page messages (FORMS_APX) | – | – | MAPPED | STR.DispAlert / DispArbMsg |
| 987 | ALERT | USR_CONFIRM | DA | NATIVE_CONFIRM (DELETE / SAVE of the dialogs) | – | – | MAPPED | 18-283, container X-ray question |
| 988 | ALERT | USR_CONFIRM_B | DA | NATIVE_CONFIRM (DELETE / SAVE of the dialogs) | – | – | MAPPED | 18-283, container X-ray question |
| 989 | PARAMETER | P_SHPG_AGNT_NBR | APP_ITEM | P_SHPG_AGNT_NBR (SPSS2110) | – | – | MAPPED | spec 13 |
| 990 | PARAMETER | P_CTRL_LAST_EXEC_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 991 | PARAMETER | P_BANK_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 992 | PARAMETER | P_BANK_BRNCH_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 993 | PARAMETER | P_BRKR_PORT_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 994 | PARAMETER | P_LIC_TYPE | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 995 | PARAMETER | P_BRKR_NBR | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 996 | PARAMETER | P_CLASS_CD | APP_ITEM | P_CLASS_CD | – | – | MAPPED | spec 13 |
| 997 | PARAMETER | P_JOB_ID | APP_ITEM | P_JOB_ID (SPSS2110) | – | – | MAPPED | spec 13 |
| 998 | PARAMETER | P_CURRENT_ITEM | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 999 | PARAMETER | P_GROUP_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 1000 | PARAMETER | P_USER_TYPE | APP_ITEM | V_USR_TYPE | – | – | MAPPED | spec 13 |
| 1001 | PARAMETER | P_PORT_TYPE | APP_ITEM | P_PORT_TYPE | – | – | MAPPED | spec 13 |
| 1002 | PARAMETER | P_CURR_PORT_CD | APP_ITEM | P_CURR_PORT_CD | – | – | MAPPED | spec 13 |
| 1003 | PARAMETER | P_MODULE_ID | PAGE_ITEM | P2120_MODULE_ID | 2120 | – | MAPPED | spec 13 |
| 1004 | PARAMETER | P_MODULE_NAME | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 1005 | PARAMETER | P_APPLICATION_NAME | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 1006 | PARAMETER | P_USER_ID | APP_ITEM | SSO_APP_USER | – | – | MAPPED | spec 13 |
| 1007 | PARAMETER | P_WS_ID | APP_ITEM | P_GLOBAL_V_WS_ID | – | – | MAPPED | spec 13 |
| 1008 | PARAMETER | P_USER_NAME | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 1009 | PARAMETER | CG$STARTUP_MODE | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 1010 | PARAMETER | DUP_CNTNR_MRK_ALLOW | PAGE_ITEM | P212003_CHOSEN_FUN = FORCE_SAVE_CNTNR | 212003 | SPSS2120.VSSL_CNTNRS_PRE_UPDATE | MAPPED | set to 1 only by FORCE_SAVE_CNTNR |
| 1011 | PARAMETER | MFST_DT_CHK_DAYS | PACKAGE | SPSS2120 private mfst_dt_chk_days | – | – | MAPPED | spec 13 |
| 1012 | PARAMETER | RESET_BLOCKS | PAGE_ITEM | dialog flags | – | – | MAPPED | spec 13 |
| 1013 | PARAMETER | RESET_ITEMS | PAGE_ITEM | dialog flags | – | – | MAPPED | spec 13 |
| 1014 | PARAMETER | P_MFST_PORT_CD | APP_ITEM | P_MFST_PORT_CD (new) | – | – | MAPPED | spec 13 |
| 1015 | PARAMETER | P_MFST_TYPE | APP_ITEM | P_MFST_TYPE (SPSS2110) | – | – | MAPPED | spec 13 |
| 1016 | PARAMETER | P_MFST_NBR | APP_ITEM | P_MFST_NBR (new) | – | – | MAPPED | spec 13 |
| 1017 | PARAMETER | P_MFST_DT | APP_ITEM | P_MFST_DT (new) | – | – | MAPPED | spec 13 |
| 1018 | PARAMETER | P_MFST_STAT | APP_ITEM | P_MFST_STAT (new) | – | – | MAPPED | spec 13 |
| 1019 | PARAMETER | P_BL_SEQ | PAGE_ITEM | P2120_BL_SEQ | 2120 | – | MAPPED | spec 13 |
| 1020 | PARAMETER | P_CRCT_UNLD_PORT | – | – | – | – | DROPPED | not read by the form code (CRCT_UNLD_PORT opens CTRY_CD / FRGN_PORT_CD) |
| 1021 | PARAMETER | P_MOSAFANEH | APP_ITEM | P_MOSAFANEH (new) | – | – | MAPPED | spec 13 |
| 1022 | CANVAS | LSIDE | – | – | – | – | DROPPED | OLB frame canvas |
| 1023 | CANVAS | EDI_MSG | – | – | – | – | DROPPED | OLB frame canvas |
| 1024 | CANVAS | TITLE | – | – | – | – | DROPPED | OLB frame canvas |
| 1025 | CANVAS | TOOLBAR | – | – | – | – | DROPPED | OLB frame canvas |
| 1026 | CANVAS | CG$PAGE_1 | REGION | VSSL_MFSTS + CG$M_TAB_1 (page 2120) | 2120 | – | MAPPED | tab pages -> sub-regions |
| 1027 | CANVAS | CG$M_TAB_1 | REGION | CG$M_TAB_1 (Tabs Container) | 2120 | – | MAPPED | tab pages -> sub-regions |
| 1028 | CANVAS | CG$PAGE_2 | – | – | – | – | DROPPED | OLB frame canvas |
| 1029 | CANVAS | CG$TAB_1 | REGION | CG$TAB_1 (Tabs Container of dialog 212002) | 212002 | – | MAPPED | tab pages -> sub-regions |
| 1030 | WINDOW | CGSO$WINDOW_1 | PAGE | SPSS2120 (+ dialogs 212002 - 212005) | 2120 | – | MAPPED |  |
| 1031 | WINDOW | WINDOW | PAGE | SPSS2120 (+ dialogs 212002 - 212005) | 2120 | – | MAPPED |  |
| 1032 | LIBRARY | OFGTEL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1033 | LIBRARY | OFGMES | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1034 | LIBRARY | OFGHPL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1035 | LIBRARY | CIC_AMSG | MESSAGE | FORMS_APX.ARABIC_MESSAGE / constants / Text Messages | – | – | MAPPED | texts |
| 1036 | LIBRARY | SEC_LIB | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1037 | LIBRARY | CAPTION | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1038 | LIBRARY | OFGBSL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1039 | LIBRARY | CIC_LIB | PACKAGE | FORMS_APX / ACTIVITY_DB / HIJDATE_DB | – | – | MAPPED | STR, ACTIVITY, HIJDATE |
| 1040 | LIBRARY | D2KWUTIL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1041 | LIBRARY | CUSTOMDLL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1042 | LIBRARY | D2KWUTIL_PDF | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1043 | LIBRARY | GETCOMP | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1044 | LIBRARY | OFGTAB | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1045 | LIBRARY | PICKLIST | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1046 | LIBRARY | POS | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1047 | LIBRARY | SCDLL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1048 | LIBRARY | VCDLL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 1049 | EXTERNAL | SPSS2110 CD20_OPEN_DTLS_FRM -> SPSS2120 | APP_ITEM | P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT / P_MFST_STAT | – | SPSS2110.CALL_FUNCTION | MAPPED | SPSS2110 003 open_module sets the application items (stage <= 1: 18-810 on 2110) |
| 1050 | EXTERNAL | report module of ISSUE_SHORT_CERTFY / PRINT_SHORT_CERTFY (FUN_MODULE) | PACKAGE | <REPORT>_ARD | – | SPSS2120.CALL_FUNCTION | TODO | the RDF of the shortage certificate is not in the repository: ARD package to convert |
| 1051 | EXTERNAL | menu entry with P_MOSAFANEH | APP_ITEM | P_MOSAFANEH | – | – | TODO | navigation menu link of 203530 |
| 1052 | EXTERNAL | SEA_SHPMT / ACTIVITY_DB / HIJDATE_DB signatures | PACKAGE | SPSS2120 calls | – | – | TODO | confirm with the DBA before compiling (inventory 15) |


## 15. Functions of the side menu (phase 2)

| # | Code | Block (current record) | Kind | APEX |
|---|---|---|---|---|
| 1 | CD25_OPEN_MSTR_FRM | VSSL_MFSTS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 2 | ISSUE_SHORT_CERTFY | VSSL_BLS | REPORT | shortage certificate + ARD report (`CALL_FUNCTION`) |
| 3 | PRINT_SHORT_CERTFY | VSSL_BLS | REPORT | shortage certificate + ARD report (`CALL_FUNCTION`) |
| 4 | CD10_DSP_CNTNR_BLS | VSSL_CNTNRS | LIST | list dialog (`CALL_FUNCTION`) |
| 5 | CRRCT_CNTNR | VSSL_CNTNRS | DIALOG | record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`) |
| 6 | CD20_CRCT_CNTNR_MRK | VSSL_CNTNRS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 7 | CD30_DSP_BL_CNTNRS | VSSL_BLS | LIST | list dialog (`CALL_FUNCTION`) |
| 8 | APPROVE_BL_CRCT | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 9 | CD35_ACPT_SPCL_BL | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 10 | BL_BACK2AGNT | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 11 | BL_REVIW_DATA | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 12 | SUBMIT_BL | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 13 | CD40_CRCT_BL_UNLD_DT | VSSL_BLS | DIALOG | record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`) |
| 14 | CD45_OPEN_JRNLS_FRM | VSSL_BLS | MODULE | page of the module (`CALL_FUNCTION`) |
| 15 | DEL_ALL_ITEMS | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 16 | CRRCT_BL | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 17 | BL_DECOMP | VSSL_BLS | DIALOG | record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`) |
| 18 | CD50_INSRT_CNTNRS_GRP | VSSL_BL_ITEMS | DIALOG | record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`) |
| 19 | CD55_INSRT_CHASIH_GRP | VSSL_BL_ITEMS | DIALOG | record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`) |
| 20 | CD60_DSP_OWNR_BLS | BL_OWNER | LIST | list dialog (`CALL_FUNCTION`) |
| 21 | CD60_DSP_OWNR_CNTNRS | BL_OWNER | LIST | list dialog (`CALL_FUNCTION`) |
| 22 | CRCT_CNTNR_WT | VSSL_CNTNRS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 23 | CRCT_BL_WT | VSSL_BLS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 24 | CRCT_BL_NBR | VSSL_BLS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 25 | SUP_CHNG_BL_SHPMT_GNRL_DESC | VSSL_BLS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 26 | SUP_CHNG_OWNR_NM | VSSL_BLS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 27 | SUP_CHNG_BL_UNLD_DT | VSSL_BLS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 28 | CRCT_ITEM_QTY | VSSL_BL_ITEMS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 29 | CRCT_ITEM_WT | VSSL_BL_ITEMS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 30 | CHNG_ITEM_CNTNR | VSSL_BL_ITEMS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 31 | SUP_CHNG_ITEM_GDS_DESC | VSSL_BL_ITEMS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 32 | SUP_CHNG_GDS_TYPE_CD | VSSL_BL_ITEMS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 33 | SUP_CHNG_PKG_TYPE_CD | VSSL_BL_ITEMS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 34 | CRCT_CHASIH | VSSL_BL_ITEMS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 35 | SUP_CHNG_CNTNR_TYPE | VSSL_CNTNRS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 36 | UPDT_ALL_ITEMS_DESC | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 37 | CANCL_BL_INSTS | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 38 | RE_EXPORT_PAYMENT | VSSL_BLS | DIALOG | record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`) |
| 39 | MODIFY_WITH_DCLTN_ATCHD | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 40 | TRNFR_BL_TO_ANTHR_MFST | VSSL_BLS | DIALOG | record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`) |
| 41 | FORCE_SAVE_CNTNR | VSSL_CNTNRS | DIALOG | record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`) |
| 42 | OPEN_BL_ACTNS_FRM | VSSL_BLS | MODULE | page of the module (`CALL_FUNCTION`) |
| 43 | CRCT_UNLD_PORT | VSSL_BLS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 44 | CRCT_BL_PNLTY_STAT | VSSL_BLS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 45 | CRCT_SHPMT_TYPE | VSSL_BLS | LETTER | SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open |
| 46 | SHOW_BL_INSTS | VSSL_BLS | LIST | list dialog (`CALL_FUNCTION`) |
| 47 | CANCEL_BL | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 48 | UPD_CNTNR_STATUS | VSSL_CNTNRS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 49 | DEL_INDORSEMENT | VSSL_BLS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 50 | CANCEL_OLD_CNTN | VSSL_CNTNRS | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |
| 51 | CD_04453 | NULL | DIALOG | record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`) |
| 52 | CD_04451 | NULL | RUN | submit `EXECUTE_FUNCTION` → `EXEC_FUNS` |

CD5_TRNFR2REVIEW is never enabled (ADJ_FUNS disables it in every block, its EXEC_FUNS body is commented out). Not converted
(no source / outside the form): the report module of ISSUE / PRINT_SHORT_CERTFY, the journals and BL-actions forms (message
«لم يتم تحويلها إلى APEX بعد» until they are converted), the EDI message ticker (OLB, dropped as in IMPR1110).

