# SPSS2110 – APEX 21.2 Page Specification (step 03, phases 1 and 2)

- **Form:** SPSS2110 (Designer module, version 6 of 19-06-2025) – vessel manifest المانفيست: header `VSSL_MFSTS`, details
  `MFST_FRAMES` (المحتويات), `VSSL_PSNGR_STATS` (الركاب), `MFST_ROUTES` (مسار الرحلة), `MFST_PCS` (متعهدوا التفريغ)
- **Application:** **203530** (SPSS, built from f345); page group `SPSS` (SPSS1100 export); reuses `LOV_SD_PORTS`,
  `LOV_COUNTRIES`; creates 9 LOVs and 8 application items (§6, §13)
- **Package:** `SPSS2110` **004** (`plsql/SPSS2110/`), logic report `analysis/SPSS2110/SPSS2110_logic_extraction.md`;
  `LOV_APX` raised to **008** (4 new functions); `FORMS_APX` / `SUPPORT_ENTRY` unchanged; ARD reports `SPSS8115_ARD`,
  `SPSS8116_ARD`, `SPSS8680_ARD` (`scripts/gen_ard_spss_reports.py`)
- **Design data:** `scripts/gen_apex_spss2110.py`; this file is rendered from it by `work/SPSS2110/step03/build_spec.py`,
  the traceability (§14) and `registry/SPSS2110_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-29 (phase 1), 2026-11-30 (phase 2), reviewed 2026-12-03 by Claude Code.

## 0. Decisions that shape the page

| # | Decision | Reason / source |
|---|---|---|
| 1 | Main page **2110** `SPSS2110`, search page **211001** `SPSS2110_SEARCH` (modal 1800×800); component ids with the SPSS prefix 8 (`821100…` page 2110, `82110010…` page 211001) because pages 2110 / 211001 exist in 202530 (IMPR2110) | f345 standard §3; id uniqueness per instance |
| 2 | **Two phases** (user decision 2026-11-29). Phase 1 = header, 4 grids, validations, LOVs, stage functions and SUPPORT_ENTRY functions; phase 2 (2026-11-30) = penalty / excess-BL functions, display lists, reports, module calls (decisions 15 – 20) | inventory 15 #2 |
| 3 | Master VSSL_MFSTS = native **Form** region, key ROWID (= `P0_PAGE_PK`), `i:u` (Delete Allowed = false; page 0 DELETE runs `PRE-DELETE`, which refuses); tab canvas CG$TAB_1 = Tabs Container with three tab-page sub-regions holding Form-region items | block properties |
| 4 | Details = four **editable IGs** in the Tabs Container CG$M_TAB_1, shown once the manifest is stored; IG DML Target Type PL/SQL Code, one `<BLOCK>_SAVE_ROW` call per row (IMPR1140 / SPSS1600 pattern). Block-level "query only" rules = flags `P2110_<BLOCK>_LOCKED` + row validation `<BLOCK> LOCKED` refusing added / deleted rows | WHEN-NEW-RECORD-INSTANCE of every block |
| 5 | The manifest type comes from the new application item **`P_MFST_TYPE`** (one navigation entry per type) and `P_TRNFRD_MFST`; the agent of a shipping-agent user from **`P_SHPG_AGNT_NBR`**, job from **`P_JOB_ID`** (set at login – TODO) | user decision 2026-11-29, inventory 15 #1 |
| 6 | The Forms property changes (MAKE_BLOCK_QUERY_ONLY, MAKE_FIELD_ENTRABLE, CHANGE_BLOCK_ITEMS_PROPS / RESET_ITEMS) = one server function `SPSS2110.ITEM_IS_READ_ONLY` used by the Read Only condition of every header item, with the flags `P2110_HEADER_LOCKED`, `P2110_CHOSEN_FUN`, `P2110_CHANGE_ACTIVITY` computed Before Header | CLAUDE.md §4c 1; the rules change only on page load (functions submit the page) |
| 7 | Functions = f345 Page Functions list filtered by `P2110_ADJ_FUNS` (`SPSS2110.ADJ_FUNS`); each phase-1 code has a DA on its custom event: Set Value `P2110_FUNCTION_CODE` + Submit `EXECUTE_FUNCTION` → process `EXECUTE-FUNCTION` (`SPSS2110.EXEC_FUNS`). SUP_CHNG_UNLD_DT / SUP_CHNG_DPTR_DT / SUP_RETURN_TO_MNFST open the SUPPORT_ENTRY dialog 9001 first (IMPR1110 pattern); on close the function runs, and goes on only when `G_LETTER_NBR` is set | TMPLT EXECUTE_FUNCTION, CALL_FORM SUPPORT_ENTRY |
| 8 | Support functions: `CHOSEN_FUN` opens only its item(s); the next SAVE logs activity 18-1-8 … 12 / 20 (+ DB_JOURNAL for unloading / departure dates) and clears it (`POST-UPDATE`) | VSSL_MFSTS.PRE-UPDATE / WHEN-NEW-RECORD-INSTANCE |
| 9 | VSSL_MFSTS.PRE-INSERT's "MFST_PCS required" check runs in the stage functions CD5 / CD10 / CD50 instead (the header is stored before its grids) | user decision 2026-11-29, inventory 15 #3 (`-- SUGGESTION` in the package) |
| 10 | MFST_NBR = Popup LOV `SPSS2110_MANIFEST_NUMBERS` (`LOV_APX.LOV_MANIFEST_NUMBERS`, cascade PORT_CD) in place of the LOV form LOV_VSSL_MFSTS: no manual entry (the number repeats every year; typing opens the list searched by it), `:GLOBAL.MFST_DT` = Additional Output; DA `MFST_NBR KEY-NEXT-ITEM` on the change of MFST_DT submits `EXECUTE_QUERY` only when a number was chosen and no record is open (the date typed for a new manifest does not query); `PRE_QUERY` uses the date. Review 2026-12-03 (user decision 2026-12-02, as SPSS3130) | MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL, CALL_MFSTS_LOV |
| 11 | Hijri dates (MFST_DT, ARRVL_DT, UNLD_DT, DPTR_DT) = Text Fields with the f345 Hijri picker, mask `&P2110_HIJRI_DATE_FORMAT.`; the grids carry MFST_DT as Hijri text (`FORMS_APX.HIJRI_TEXT`) and the package converts back | IMPR1110 decision §5 |
| 12 | The activity keys use the Forms session date format `YYYY/MM/DD HH24:MI:SS` (PRE-FORM NLS_DATE_FORMAT) so POST-QUERY / ADJ_FUNS find the Forms rows in ACTIVITY_TRANSACTIONS | package constant `c_key_date_format` |
| 13 | 203530 had no `G_PORT_CD`, `G_SUPP_TITLE_CD`, `G_LETTER_NBR`, `G_LETTER_DT` (created by IMPR1110 in 202530 only) although page 9001 writes them: this export creates them | gap found in step 04 |
| 14 | JavaScript: one-line actions only – `apex.navigation.redirect` (SUPPORT_ENTRY dialog, list / module URL), `window.open` (ARD report), `apex.message.confirm` (agent in the text), `apex.navigation.dialog` (search dialog), the IG selection Set Value expression; the f345 Enter-key condition and the dialog-closed condition – as IMPR1110 | CLAUDE.md §4c 2 |
| 15 | Display / module / report functions do not submit: FOS `SPSS2110.CALL_FUNCTION` checks as EXEC_FUNS did and returns `P2110_CALL_URL` + `P2110_CALL_TARGET`; one line opens it (REDIRECT = page or dialog, `_blank` = ARD PDF) | EXEC_FUNS / TMPLT EXECUTE_FUNCTION |
| 16 | The four LOV forms called by CALL_FORM (LOV_VSSL_CNTNRS, LOV_VSSL_BLS, LOV_SEA_MFST_LOG, LOV_SEA_LOAD_PERMITS) = read-only modal dialogs **9002 – 9005** named after the LOV form (as 9001 SUPPORT_ENTRY), items = the parameters SPSS2110 sends; later callers reuse them and add their parameters | CALL_CNTNRS_LOV, CALL_BLS_LOV, CALL_MFST_ERRS_LOV, CALL_LOAD_PERMITS_LOV |
| 17 | Module calls (CD20 → SPSS2120, CD35, DSP_MFST_STAT, DSP_BLS_DTLS): the target is the module of the function in `SC_SYSTEM_OBJECTS` (`FUN_MODULE` = TMPLT MID), opened as the APEX page with that name (f345 Page Functions rule) with its items `P<page>_MODULE_ID`, `P<page>_P_MFST_PORT_CD` … that exist; not converted yet → message. MOD_CALL_BACK (re-query after CD20) = page 2110 reloads on return | TMPLT EXECUTE_FUNCTION |
| 18 | Reports: PRINT_* → ARD report of the function's report module (standard 13-b / 13-c, as IMPR2110): spss8115 unload permit, spss8116 travel permit, spss8680 transshipped items (pairs from the report contents – UAT) | REP.Run_Product |
| 19 | "Cursor in MFST_FRAMES" (ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS, CD40 / CD45 agent filter) = the contents row the user selected: DA `MFST_FRAMES SELECTION CHANGE` sets `P2110_FRAME_AGNT_NBR` (the grid does not select its first row by itself); the confirmation names the agent, or the manifest when none is selected. ADJ_FUNS tests at manifest level (the drawer is built with the page) | :GLOBAL.CURR_BLOCK / :MFST_FRAMES.SHPG_AGNT_NBR |
| 20 | No COMMIT in the package: ACCPT_TRNSFR_BLS (Forms commits each accepted BL, then shows the invalid list as ERROR) shows the list as the page message so the accepted BLs are saved; penalties of APPROVE_EXCESS_BLS are part of the page commit | CLAUDE.md §7 |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| VSSL_MFSTS | base table, single record, insert / update, master | Form region + tab sub-regions on page 2110, search IG on 211001 |
| MFST_FRAMES, VSSL_PSNGR_STATS, MFST_ROUTES, MFST_PCS | base table, 4 records, insert / update / delete, details | editable IGs in Tabs Container CG$M_TAB_1 |
| TITLE, EDI_MSG, LSIDE, TOOLBAR, CG$CTRL | OLB / Designer frame | f345 page template, hero, page 0 toolbar, FUNCS drawer |

## 2. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2110 | SPSS2110 / SPSS2110 | Normal, protection C, Warn on Unsaved Changes | window CGSO$WINDOW_1 |
| 211001 | SPSS2110_SEARCH / SPSS2110-SEARCH | Modal 1800×800 | Enter-Query / Execute-Query |
| 9002 – 9005 | LOV_VSSL_CNTNRS, LOV_VSSL_BLS, LOV_SEA_MFST_LOG, LOV_SEA_LOAD_PERMITS (alias with `-`) | Modal, read-only IG + PB_CANCEL | LOV forms of CALL_*_LOV (§3) |

## 3. Regions and grid queries

| Region (static id) | Parent | Type | Shown when |
|---|---|---|---|
| الهيدر (VSSL_MFSTS_HERO) | – | Static, cg-hero | always |
| المانفيست (VSSL_MFSTS) | – | Form on VSSL_MFSTS, ROWID, i:u | always |
| بيانات المانفيست (CG$TAB_1) | – | Tabs Container | always |
| وسيلة النقل (CG$TAB_PAGE_1) | CG$TAB_1 | Static (Form items) | always |
| البترول (CG$TAB_PAGE_2) | CG$TAB_1 | Static (Form items) | `:P2110_MFST_TYPE = 3` |
| بيانات التبادل الإلكتروني (CG$TAB_PAGE_3) | CG$TAB_1 | Static (Form items) | `:P2110_EDI_ACCOUNT_ID IS NOT NULL` |
| تفاصيل المانفيست (CG$M_TAB_1) | – | Tabs Container | `P0_PAGE_PK` is not null |
| المحتويات (MFST_FRAMES) | CG$M_TAB_1 | editable IG i:u:d, 4 rows | always |
| الركاب (VSSL_PSNGR_STATS) | CG$M_TAB_1 | editable IG i:u:d, 4 rows | `:P2110_MFST_TYPE = 1` |
| مسار الرحلة (MFST_ROUTES) | CG$M_TAB_1 | editable IG i:u:d, 4 rows | always |
| متعهدوا التفريغ (MFST_PCS) | CG$M_TAB_1 | editable IG i:u:d, 4 rows | always |

MFST_FRAMES grid query (Page Items to Submit `P2110_PORT_CD,P2110_MFST_TYPE,P2110_MFST_NBR,P2110_MFST_DT`):

```sql
-- block MFST_FRAMES of the header; POST-QUERY CGFK$QRY_MFST_FRAMES_MF_SHAG_F (agent name) + DSP_RGSTRD_BLS_CNTS.
SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.port_cd, x.mfst_type, x.mfst_nbr, FORMS_APX.HIJRI_TEXT(x.mfst_dt) AS mfst_dt,
       x.shpg_agnt_nbr, shag.agnt_arbc_name, x.agnt_tot_bls, x.excess_bls, x.shortage_bls,
       (SELECT COUNT(vb.bl_seq) FROM vssl_bls vb WHERE vb.port_cd = x.port_cd AND vb.mfst_type = x.mfst_type
           AND vb.mfst_nbr = x.mfst_nbr AND vb.mfst_dt = x.mfst_dt AND vb.shpg_agnt_nbr = x.shpg_agnt_nbr) AS actl_rgstrd_bls,
       x.agnt_tot_cntnrs,
       (SELECT COUNT(vc.cntnr_seq) FROM vssl_cntnrs vc WHERE vc.port_cd = x.port_cd AND vc.mfst_type = x.mfst_type
           AND vc.mfst_nbr = x.mfst_nbr AND vc.mfst_dt = x.mfst_dt AND vc.shpg_agnt_nbr = x.shpg_agnt_nbr) AS actl_rgstrd_cntnrs,
       x.agnt_tot_ldprmts, x.edi_sta_cd
  FROM mfst_frames x, shpg_agnts shag
 WHERE x.port_cd = :P2110_PORT_CD AND x.mfst_type = :P2110_MFST_TYPE AND x.mfst_nbr = :P2110_MFST_NBR
   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2110_MFST_DT)
   AND shag.shpg_agnt_nbr (+) = x.shpg_agnt_nbr
```

VSSL_PSNGR_STATS grid query (Page Items to Submit `P2110_PORT_CD,P2110_MFST_TYPE,P2110_MFST_NBR,P2110_MFST_DT`):

```sql
-- block VSSL_PSNGR_STATS of the header; POST-QUERY CGFK$QRY_VSSL_PSNGR_STATS_VPSS (country name).
SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.port_cd, x.mfst_type, x.mfst_nbr, FORMS_APX.HIJRI_TEXT(x.mfst_dt) AS mfst_dt,
       x.stat_seq, x.ctry_cd, ctry.crty_arbc_name, x.visa_type_cd, x.psngrs_count
  FROM vssl_psngr_stats x, countries ctry
 WHERE x.port_cd = :P2110_PORT_CD AND x.mfst_type = :P2110_MFST_TYPE AND x.mfst_nbr = :P2110_MFST_NBR
   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2110_MFST_DT)
   AND ctry.ctry_cd (+) = x.ctry_cd
```

MFST_ROUTES grid query (Page Items to Submit `P2110_PORT_CD,P2110_MFST_TYPE,P2110_MFST_NBR,P2110_MFST_DT`):

```sql
-- block MFST_ROUTES of the header: WHERE MFST_ROUTES.BL_SEQ IS NULL, ORDER BY ORDER_SEQ;
-- POST-QUERY CGFK$QRY_MFST_ROUTES_MR_FP_FK (port and country names).
SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.port_cd, x.mfst_type, x.mfst_nbr, FORMS_APX.HIJRI_TEXT(x.mfst_dt) AS mfst_dt,
       x.order_seq, x.ctry_cd, ctry.crty_arbc_name, x.frgn_port_cd, fp.port_eng_name AS fp_port_eng_name,
       x.frgn_port_rmrks, x.route_isn
  FROM mfst_routes x, foriegn_ports fp, countries ctry
 WHERE x.port_cd = :P2110_PORT_CD AND x.mfst_type = :P2110_MFST_TYPE AND x.mfst_nbr = :P2110_MFST_NBR
   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2110_MFST_DT)
   AND x.bl_seq IS NULL
   AND fp.port_cd (+) = x.frgn_port_cd AND fp.ctry_cd (+) = x.ctry_cd AND fp.port_type_cd (+) = x.port_type_cd
   AND ctry.ctry_cd (+) = x.ctry_cd
 ORDER BY x.order_seq
```

MFST_PCS grid query (Page Items to Submit `P2110_PORT_CD,P2110_MFST_TYPE,P2110_MFST_NBR,P2110_MFST_DT`):

```sql
-- block MFST_PCS of the header; POST-QUERY CGFK$QRY_MFST_PCS_MPC_PC_FK (contractor name).
SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.port_cd, x.mfst_type, x.mfst_nbr, FORMS_APX.HIJRI_TEXT(x.mfst_dt) AS mfst_dt,
       x.port_cntrctr_cd, l_pc.port_cntrctr_aname AS l_pc_port_cntrctr_aname, x.pc_rmrks
  FROM mfst_pcs x, port_contractors l_pc
 WHERE x.port_cd = :P2110_PORT_CD AND x.mfst_type = :P2110_MFST_TYPE AND x.mfst_nbr = :P2110_MFST_NBR
   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2110_MFST_DT)
   AND l_pc.port_cntrctr_cd (+) = x.port_cntrctr_cd
```

Search grid query (211001):

```sql
-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).
-- Block VSSL_MFSTS: WHERE PORT_CD = NVL(:PARAMETER.P_MFST_PORT_CD, PORT_CD) AND MFST_TYPE = NVL(:PARAMETER.P_MFST_TYPE,
-- MFST_TYPE) ..., ORDER BY MFST_DT DESC, MFST_NBR DESC; POST-QUERY names (agent, ship).
-- No ORDER BY and no grid sorting: the sort over every manifest took too long (user request 2026-11-30).
SELECT x.*
  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vm.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space
               vm.mfst_nbr, FORMS_APX.HIJRI_TEXT(vm.mfst_dt) AS mfst_dt, vm.port_cd, vm.shpg_agnt_nbr,
               shag.agnt_arbc_name, vm.ship_cd, shp.vssl_arbc_name, vm.vyg_nbr, stg.rv_meaning AS mfst_stg_name
          FROM vssl_mfsts vm, shpg_agnts shag, ships shp, cg_ref_codes stg
         WHERE vm.mfst_type = NVL(:P_MFST_TYPE, 1)   -- :PARAMETER.P_MFST_TYPE, Initial Value 1
           AND shag.shpg_agnt_nbr (+) = vm.shpg_agnt_nbr
           AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd
           AND stg.rv_domain (+) = 'MFST_STATUS' AND stg.rv_low_value (+) = TO_CHAR(vm.mfst_stg_cd)) x
 WHERE (:P211001_SEARCH IS NULL OR INSTR(UPPER(x.mfst_nbr || '|' || x.mfst_dt || '|' || x.port_cd || '|' ||
                   x.shpg_agnt_nbr || '|' || x.agnt_arbc_name || '|' || x.ship_cd || '|' || x.vssl_arbc_name || '|' ||
                   x.vyg_nbr || '|' || x.mfst_stg_name), UPPER(TRIM(:P211001_SEARCH))) > 0)
```

Dialog 9002 `LOV_VSSL_CNTNRS` – قائمة الحاويـــات, called by PU CALL_CNTNRS_LOV (CD40_DSP_MFST_CNTNRS; P_SHPG_AGNT_NBR when CURR_BLOCK = MFST_FRAMES); items `P9002_P_PORT_CD`, `P9002_P_MFST_TYPE`, `P9002_P_MFST_NBR`, `P9002_P_MFST_DT`, `P9002_P_SHPG_AGNT_NBR`; region VSSLCNTR (read-only IG):

```sql
SELECT ROWIDTOCHAR(vc.ROWID) AS row_id, vc.cntnr_seq, vc.cntnr_mrk, l_cntt.cntnr_type AS l_cntt_cntnr_type,
       l_shag.agnt_arbc_name AS l_shag_agnt_arbc_name
  FROM vssl_cntnrs vc, cntnr_types l_cntt, shpg_agnts l_shag
 WHERE vc.port_cd = :P9002_P_PORT_CD AND vc.mfst_type = :P9002_P_MFST_TYPE AND vc.mfst_nbr = :P9002_P_MFST_NBR
   AND vc.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P9002_P_MFST_DT)
   AND vc.shpg_agnt_nbr LIKE NVL(:P9002_P_SHPG_AGNT_NBR, vc.shpg_agnt_nbr)
   AND vc.shpmt_type_cd IS NOT NULL      -- LIKE NVL(:PARAMETER.P_SHPMT_TYPE, SHPMT_TYPE_CD), not sent
   AND vc.strg_loc_cd IS NOT NULL        -- LIKE NVL(:PARAMETER.P_STRG_LOC_CD, STRG_LOC_CD), not sent
   AND l_cntt.cntnr_type_cd (+) = vc.cntnr_type_cd
   AND l_shag.shpg_agnt_nbr (+) = vc.shpg_agnt_nbr
 ORDER BY vc.cntnr_seq
```

Dialog 9003 `LOV_VSSL_BLS` – قائمة البـــوالص, called by PU CALL_BLS_LOV (CD45_DSP_MFST_BLS; P_SHPG_AGNT_NBR when CURR_BLOCK = MFST_FRAMES); SPSS2120 DSP_OWNER_BLS / DSP_OWNER_CNTNRS (P_OWNER_NBR, added 2026-11-30); items `P9003_P_PORT_CD`, `P9003_P_MFST_TYPE`, `P9003_P_MFST_NBR`, `P9003_P_MFST_DT`, `P9003_P_SHPG_AGNT_NBR`, `P9003_P_OWNER_NBR`; region LOV_VSSL_BLS (read-only IG):

```sql
SELECT ROWIDTOCHAR(vb.ROWID) AS row_id, vb.bl_seq, vb.bl_nbr, l_bo.owner_name AS l_bo_owner_name,
       l_bo.owner_eng_name AS l_bo_owner_eng_name, vb.bl_cntnrs_qty, vb.bl_tot_items,
       l_shag.agnt_arbc_name AS l_shag_agnt_arbc_name
  FROM vssl_bls vb, bl_owners l_bo, shpg_agnts l_shag
 WHERE vb.port_cd = :P9003_P_PORT_CD AND vb.mfst_type = :P9003_P_MFST_TYPE AND vb.mfst_nbr = :P9003_P_MFST_NBR
   AND vb.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P9003_P_MFST_DT)
   AND vb.shpg_agnt_nbr = NVL(:P9003_P_SHPG_AGNT_NBR, vb.shpg_agnt_nbr)
   AND (vb.owner_nbr = :P9003_P_OWNER_NBR OR :P9003_P_OWNER_NBR IS NULL)   -- SPSS2120 DSP_OWNER_BLS
   AND vb.bl_sta_cd IS NOT NULL          -- = NVL(:PARAMETER.P_STA_CD, BL_STA_CD), not sent
   AND l_bo.port_cd (+) = vb.port_cd AND l_bo.mfst_type (+) = vb.mfst_type AND l_bo.mfst_nbr (+) = vb.mfst_nbr
   AND l_bo.mfst_dt (+) = vb.mfst_dt AND l_bo.owner_nbr (+) = vb.owner_nbr
   AND l_shag.shpg_agnt_nbr (+) = vb.shpg_agnt_nbr
 ORDER BY vb.bl_seq
```

Dialog 9004 `LOV_SEA_MFST_LOG` – قائمة أخطاء المانفست, called by PU CALL_MFST_ERRS_LOV (DSP_MFST_ERRS when SEA_SHPMT.REVIEW_MFST_DATA = 0); items `P9004_P_PORT_CD`, `P9004_P_MFST_TYPE`, `P9004_P_MFST_NBR`, `P9004_P_MFST_DT`; region SEA_MFST_ERRS (read-only IG):

```sql
SELECT ROWIDTOCHAR(sme.ROWID) AS row_id, sme.bl_seq, sme.cntnr_seq, sme.err_desc
  FROM sea_mfst_errs sme
 WHERE sme.port_cd = :P9004_P_PORT_CD AND sme.mfst_type = :P9004_P_MFST_TYPE AND sme.mfst_nbr = :P9004_P_MFST_NBR
   AND sme.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P9004_P_MFST_DT)
 ORDER BY sme.bl_seq, sme.cntnr_seq
```

Dialog 9005 `LOV_SEA_LOAD_PERMITS` – قائمة تصاريح تحميل المسافنة, called by PU CALL_LOAD_PERMITS_LOV (DISP_LPS when the manifest has load permits); items `P9005_P_PORT_CD`, `P9005_P_MFST_TYPE`, `P9005_P_MFST_NBR`, `P9005_P_MFST_DT`; region LOAD_PERMITS (read-only IG):

```sql
SELECT ROWIDTOCHAR(lp.ROWID) AS row_id, lp.permit_nbr, FORMS_APX.HIJRI_TEXT(lp.permit_dt) AS permit_dt,
       lp.mfst_nbr, FORMS_APX.HIJRI_TEXT(lp.mfst_dt) AS mfst_dt, l_shp.vssl_arbc_name AS l_shp_vssl_arbc_name,
       stat.rv_meaning AS pymt_sta_cd, lp.permit_dt AS permit_dt_order
  FROM load_permits lp, vssl_mfsts vm, ships l_shp, cg_ref_codes stat
 WHERE lp.port_cd = NVL(:P9005_P_PORT_CD, lp.port_cd) AND lp.mfst_type = NVL(:P9005_P_MFST_TYPE, lp.mfst_type)
   AND lp.mfst_nbr = NVL(:P9005_P_MFST_NBR, lp.mfst_nbr)
   AND lp.mfst_dt = NVL(FORMS_APX.HIJRI_TEXT_TO_DATE(:P9005_P_MFST_DT), lp.mfst_dt)
   AND lp.shpg_agnt_nbr IS NOT NULL      -- = NVL(:PARAMETER.P_AGNT_NBR, SHPG_AGNT_NBR), not sent
   AND lp.pymt_sta_cd IS NOT NULL        -- = NVL(:PARAMETER.P_STAT, PYMT_STA_CD), not sent
   AND vm.port_cd (+) = lp.port_cd AND vm.mfst_type (+) = lp.mfst_type AND vm.mfst_nbr (+) = lp.mfst_nbr
   AND vm.mfst_dt (+) = lp.mfst_dt
   AND l_shp.port_cd (+) = vm.port_cd AND l_shp.ship_cd (+) = vm.ship_cd
   AND stat.rv_domain (+) = 'PYMT_STATUS' AND stat.rv_low_value (+) = TO_CHAR(lp.pymt_sta_cd)
 ORDER BY lp.permit_dt DESC, lp.permit_nbr DESC
```

## 4. Items

### 4.1 Page items (VSSL_MFSTS)

Read only = `SPSS2110.ITEM_IS_READ_ONLY(P_ITEM_NAME => '<ITEM>', …)` unless stated. Database items the user cannot type in are readonly Text Fields (`scripts/readonly_text.py`).

| Item | Region | Type | Label | Column | Required | Read only | Shown when | Source |
|---|---|---|---|---|---|---|---|---|
| `P2110_PORT_CD` | VSSL_MFSTS | POPUP_LOV (LOV_SD_PORTS) | جمرك التسجيل | PORT_CD | Yes | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.PORT_CD (CGSO$CHAR_ARB Required, Update Allowed = false, LOV CGFK$VSSL_MFSTS_PORT_CD / button PORT_CD2; enterable only in ports 99 / 34 - WHEN-NEW-FORM-INSTANCE) |
| `P2110_PORT_NAME` | VSSL_MFSTS | DISPLAY_ONLY | اسم الميناء | – | – | – | – | VSSL_MFSTS.PORT_NAME (non-database CGSO$CHAR_ARB_DO; POST-QUERY / PORT_CD.WHEN-VALIDATE-ITEM / SET_DFLTS) |
| `P2110_MFST_TYPE` | VSSL_MFSTS | DISPLAY_ONLY (LOV_MFST_TYPES) | نوع المانفيست | MFST_TYPE | – | – | – | VSSL_MFSTS.MFST_TYPE (List Item CGSO$CHAR_ARB_DO, CG_REF_CODES MFST_TYPES, Initial Value 1; SET_DFLTS := :PARAMETER.P_MFST_TYPE, whose Initial Value is 1 too) |
| `P2110_MFST_NBR` | VSSL_MFSTS | POPUP_LOV (SPSS2110_MANIFEST_NUMBERS) | رقم المانفيست | MFST_NBR | – | `:P0_PAGE_PK IS NOT NULL` | – | VSSL_MFSTS.MFST_NBR (CGSO$NUMBER, Update Allowed = false: read-only when a record is open; KEY-NEXT-ITEM / KEY-LISTVAL / LOV button MFST_LOV_BUT -> CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS = Popup LOV on the column (user decision 2026-12-02): the number repeats every year, so no manual entry (a typed number opens the list searched by it), :GLOBAL.MFST_DT = Additional Output, cascading parent PORT_CD; empty on a new manifest, which gets SEA_SHPMT.GET_NEXT_MFST_NBR in PRE-INSERT) |
| `P2110_MFST_YEAR` | VSSL_MFSTS | DISPLAY_ONLY | لسنة | MFST_YEAR | – | – | – | VSSL_MFSTS.MFST_YEAR (CGSO$CHAR_ARB_DO Required; SET_DFLTS) |
| `P2110_MFST_DT` | VSSL_MFSTS | TEXT_FIELD | تاريخ المانفيست | MFST_DT | Yes | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.MFST_DT (CGSO$HDATE_ARB_DO Required, Hijri, Update Allowed = false; SET_DFLTS := today) |
| `P2110_MFST_G_DT` | VSSL_MFSTS | DISPLAY_ONLY | بالميلادي | – | – | – | – | VSSL_MFSTS.MFST_G_DT (non-database CGSO$GDATE_ARB_DO; MFST_DT.POST-CHANGE HIJDATE.TO_GREG) |
| `P2110_SHPG_AGNT_NBR` | VSSL_MFSTS | POPUP_LOV (LOV_SHPG_AGNTS) | الوكيل الملاحي | SHPG_AGNT_NBR | Yes | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.SHPG_AGNT_NBR (CGSO$NUMBER Required; KEY-LISTVAL / button SHPG_AGNT_NBR2 -> PU CALL_AGNTS_LOV, LOV form LOV_SHPG_AGNTS agent type 9 status 2) |
| `P2110_AGNT_ARBC_NAME` | VSSL_MFSTS | DISPLAY_ONLY | اسم الوكيل | – | – | – | – | VSSL_MFSTS.AGNT_ARBC_NAME (non-database; POST-QUERY / SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM) |
| `P2110_MFST_STG_CD` | VSSL_MFSTS | DISPLAY_ONLY (LOV_MFST_STATUS) | حالة المانفيست | MFST_STG_CD | – | – | – | VSSL_MFSTS.MFST_STG_CD (List Item CGSO$CHAR_ARB_DO Required, CG_REF_CODES MFST_STATUS, Initial Value 1; changed by the functions CHNG_MFST_STG) |
| `P2110_SHIP_CD` | CG$TAB_PAGE_1 | POPUP_LOV (LOV_SHIPS) | &P2110_SHIP_CD_LABEL. | SHIP_CD | Yes | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.SHIP_CD (CGSO$CHAR_ARB Required; KEY-LISTVAL / SHIPS_LOV_BUT -> PU CALL_SHIPS_LOV, LOV form LOV_SHIPS; prompt وسيلة النقل for a transferred manifest) |
| `P2110_VSSL_ARBC_NAME2` | CG$TAB_PAGE_1 | DISPLAY_ONLY | اسم الباخرة | – | – | – | – | VSSL_MFSTS.VSSL_ARBC_NAME2 (non-database; CGFK$QRY_VSSL_MFSTS_VM_SHP_FK / DSP_SHIP_DATA) |
| `P2110_SHP_VSSL_ENG_NAME` | CG$TAB_PAGE_1 | DISPLAY_ONLY | اسم الباخرة انجليزي | – | – | – | – | VSSL_MFSTS.SHP_VSSL_ENG_NAME (non-database CGSO$CHAR_EN_DO) |
| `P2110_SHP_NTLY_CTRY_CD` | CG$TAB_PAGE_1 | DISPLAY_ONLY | جنسيتها | – | – | – | – | VSSL_MFSTS.SHP_NTLY_CTRY_CD (non-database; ship nationality) |
| `P2110_CRTY_ARBC_NAME` | CG$TAB_PAGE_1 | DISPLAY_ONLY | اسم الدولة | – | – | – | – | VSSL_MFSTS.CRTY_ARBC_NAME (non-database) |
| `P2110_TRNFR_SRCE_PORT_CD` | CG$TAB_PAGE_1 | POPUP_LOV (LOV_SD_PORTS) | &P2110_TRNFR_LABEL. | TRNFR_SRCE_PORT_CD | – | ITEM_IS_READ_ONLY | `:P2110_MFST_TYPE IN (1, 2) AND :P_TRNFRD_MFST IS NOT NULL` | VSSL_MFSTS.TRNFR_SRCE_PORT_CD (CGSO$NUMBER; KEY-LISTVAL -> LOV form PORTS_LOV; visible for a transferred manifest only; prompt صادرالى جمرك for type 2) |
| `P2110_TRNFR_PORT_NAME` | CG$TAB_PAGE_1 | DISPLAY_ONLY | اسم الجمرك | – | – | – | `:P2110_MFST_TYPE IN (1, 2) AND :P_TRNFRD_MFST IS NOT NULL` | VSSL_MFSTS.TRNFR_PORT_NAME (non-database; CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2) |
| `P2110_ARRVL_DT` | CG$TAB_PAGE_1 | TEXT_FIELD | تاريخ الوصول | ARRVL_DT | – | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.ARRVL_DT (CGSO$HDATE_ARB, Hijri; required for types 1 / 3 by the validation) |
| `P2110_UNLD_DT` | CG$TAB_PAGE_1 | TEXT_FIELD | تاريخ التفريغ | UNLD_DT | – | ITEM_IS_READ_ONLY | `:P2110_MFST_TYPE NOT IN (2, 3, 5)` | VSSL_MFSTS.UNLD_DT (CGSO$HDATE_ARB, Hijri; hidden for export manifests - WHEN-NEW-FORM-INSTANCE) |
| `P2110_DPTR_DT` | CG$TAB_PAGE_1 | TEXT_FIELD | &P2110_DPTR_DT_LABEL. | DPTR_DT | – | ITEM_IS_READ_ONLY | `:P2110_MFST_TYPE IN (2, 3, 5)` | VSSL_MFSTS.DPTR_DT (CGSO$HDATE_ARB, Hijri; visible for export manifests; prompt تاريخ التحميل for type 5, تاريخ المغادرة for a transferred manifest) |
| `P2110_UNLD_TIME` | CG$TAB_PAGE_1 | DISPLAY_ONLY | وقت التفريغ | UNLD_TIME | – | – | `:P2110_CNTNR_TIME = '1' AND :P2110_MFST_TYPE = 1` | VSSL_MFSTS.UNLD_TIME (CGSO$GDATE_ARB, Insert / Update Allowed = false; visible when CNTNR_TIME = 1 for import) |
| `P2110_VYG_NBR` | CG$TAB_PAGE_1 | TEXT_FIELD | &P2110_VYG_NBR_LABEL. | VYG_NBR | Yes | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.VYG_NBR (CGSO$CHAR_ARB Required, 15 characters; prompt رقم اللوحة for a transferred manifest) |
| `P2110_TOT_PSNGRS` | CG$TAB_PAGE_1 | NUMBER_FIELD | عدد الركاب | TOT_PSNGRS | – | ITEM_IS_READ_ONLY | `:P2110_ALLOW_PSNGRS <> 'N'` | VSSL_MFSTS.TOT_PSNGRS (CGSO$NUMBER; visible when SC_PORT_SETTING ALLOW_PSNGRS <> N) |
| `P2110_MFST_RMRKS` | CG$TAB_PAGE_1 | TEXT_FIELD | ملاحظات | MFST_RMRKS | – | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.MFST_RMRKS (CGSO$CHAR_ARB, 80 characters) |
| `P2110_AGNT_MFST_NBR` | CG$TAB_PAGE_2 | TEXT_FIELD | رقم مانفيست الوكيل | AGNT_MFST_NBR | – | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.AGNT_MFST_NBR (CGSO$CHAR_ARB, 10 characters) |
| `P2110_AGNT_MFST_DT` | CG$TAB_PAGE_2 | DATE_PICKER_JET | تاريخه | AGNT_MFST_DT | – | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.AGNT_MFST_DT (CGSO$GDATE_ARB, Gregorian; KEY-LISTVAL / KEY-F4 calendar) |
| `P2110_CAPTAIN_ARBC_NAME` | CG$TAB_PAGE_2 | TEXT_FIELD | اسم القبطان / عربي | CAPTAIN_ARBC_NAME | – | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.CAPTAIN_ARBC_NAME (CGSO$CHAR_ARB, 50 characters) |
| `P2110_CAPTAIN_ENG_NAME` | CG$TAB_PAGE_2 | TEXT_FIELD | انجليزي | CAPTAIN_ENG_NAME | – | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.CAPTAIN_ENG_NAME (CGSO$CHAR_EN, 50 characters) |
| `P2110_TANKER_OWNER_ARBC_NAME` | CG$TAB_PAGE_2 | DISPLAY_ONLY | مالك الناقلة / عربي | – | – | – | – | VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME (non-database; ship data; page item without the SHP_ look-up prefix: P2110_SHP_... is 32 bytes > 30) |
| `P2110_TANKER_OWNER_ENG_NAME` | CG$TAB_PAGE_2 | DISPLAY_ONLY | انجليزي | – | – | – | – | VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME (non-database; ship data; page item without the SHP_ look-up prefix: P2110_SHP_... is 32 bytes > 30) |
| `P2110_TANKER_GROSS_WT` | CG$TAB_PAGE_2 | NUMBER_FIELD | وزن الناقلة / قائم (طن) | TANKER_GROSS_WT | – | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.TANKER_GROSS_WT (CGSO$NUMBER, 14; required for oil: WHEN-VALIDATE-ITEM 18-135; label TON_LABEL طن) |
| `P2110_TANKER_NET_WT` | CG$TAB_PAGE_2 | NUMBER_FIELD | صافي (طن) | TANKER_NET_WT | – | ITEM_IS_READ_ONLY | – | VSSL_MFSTS.TANKER_NET_WT (CGSO$NUMBER, 14; 18-140 / 18-145; label LABEL_G_TON طن) |
| `P2110_TRANSMISSION_LOC` | CG$TAB_PAGE_3 | DISPLAY_ONLY | جهة إدخال المانفيست | – | – | – | – | VSSL_MFSTS.TRANSMISSION_LOC (non-database; POST-QUERY from ACTIVITY_TRANSACTIONS 18-1-1) |
| `P2110_EDI_ACCOUNT_ID` | CG$TAB_PAGE_3 | DISPLAY_ONLY | رمز مستخدم التبادل الإلكتروني | EDI_ACCOUNT_ID | – | – | – | VSSL_MFSTS.EDI_ACCOUNT_ID (CGSO$CHAR_ARB_DO, column usage SEL) |
| `P2110_EDI_DOC_REF_NBR` | CG$TAB_PAGE_3 | DISPLAY_ONLY | الرقم المرجعي للتبادل الإلكتروني | EDI_DOC_REF_NBR | – | – | – | VSSL_MFSTS.EDI_DOC_REF_NBR (CGSO$CHAR_ARB_DO, column usage SEL) |
| `P2110_EDI_STA_CD` | CG$TAB_PAGE_3 | DISPLAY_ONLY (LOV_EDI_STAUS_CODES) | حالة التبادل الإلكتروني للمانفيست | – | – | – | – | VSSL_MFSTS.EDI_STA_CD (non-database List Item, CG_REF_CODES EDI_STAUS_CODES; POST-QUERY / POST-DATABASE-COMMIT) |

Not displayed:

| Item | Column | Protected | Default | Source |
|---|---|---|---|---|
| `P2110_ROW_ID` | ROWID | Y | – | VSSL_MFSTS ROWID (Form region primary key, = P0_PAGE_PK) |
| `P2110_VSSL_ARBC_NAME` | VSSL_ARBC_NAME | N | – | VSSL_MFSTS.VSSL_ARBC_NAME (not displayed database item; DSP_SHIP_DATA copies the ship name) |
| `P2110_DEST_PORT_CD` | DEST_PORT_CD | Y | – | VSSL_MFSTS.DEST_PORT_CD (not displayed database item) |
| `P2110_HEADER_LOCKED` | – | Y | N | VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE MAKE_BLOCK_QUERY_ONLY (SPSS2110.HEADER_IS_LOCKED) |
| `P2110_MFST_FRAMES_LOCKED` | – | Y | N | MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE (SPSS2110.DETAIL_IS_LOCKED) |
| `P2110_VSSL_PSNGR_STATS_LOCKED` | – | Y | N | VSSL_PSNGR_STATS.WHEN-NEW-RECORD-INSTANCE (DETAIL_IS_LOCKED) |
| `P2110_MFST_ROUTES_LOCKED` | – | Y | N | MFST_ROUTES.WHEN-NEW-RECORD-INSTANCE (DETAIL_IS_LOCKED) |
| `P2110_MFST_PCS_LOCKED` | – | Y | N | MFST_PCS.WHEN-NEW-RECORD-INSTANCE (DETAIL_IS_LOCKED) |
| `P2110_CHOSEN_FUN` | – | Y | – | VSSL_MFSTS.CHOSEN_FUN (non-database CGSO$CHAR_MD; support function waiting for SAVE) |
| `P2110_CHANGE_ACTIVITY` | – | Y | – | :GLOBAL.ADD_UNLD_CHNG_ACTVTY / ADD_DPTR_CHNG_ACTVTY (UNLD / DPTR: CD25_CRCT_UNLD_DT / UPDT_DPTR_DT waiting for SAVE) |
| `P2110_FUNCTION_CODE` | – | N | – | function being executed (Set Value by the function DAs; process EXECUTE-FUNCTION) |
| `P2110_FUNCTION_PENDING` | – | N | – | function waiting for the SUPPORT_ENTRY dialog (SUP_CHNG_UNLD_DT / DPTR_DT / RETURN) |
| `P2110_SUPPORT_URL` | – | N | – | URL of dialog page 9001 SUPPORT_ENTRY (FOS SUPPORT_ENTRY.OPEN_DIALOG; set by Ajax) |
| `P2110_FRAME_AGNT_NBR` | – | N | – | :MFST_FRAMES.SHPG_AGNT_NBR of the current record when CURR_BLOCK = MFST_FRAMES: agent row selected in the contents grid (DA MFST_FRAMES SELECTION CHANGE; ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS, CD40 / CD45 lists) |
| `P2110_CALL_URL` | – | N | – | URL of a display list / module page / ARD report (FOS SPSS2110.CALL_FUNCTION; set by Ajax) |
| `P2110_CALL_TARGET` | – | N | – | REDIRECT (page or dialog) or _blank (report) for P2110_CALL_URL (FOS SPSS2110.CALL_FUNCTION) |
| `P2110_ADJ_FUNS` | – | Y | – | f345 Page Functions filter (PU ADJ_FUNS, comma list of SYS_OS_FILE_NAME) |
| `P2110_MODULE_ID` | – | Y | – | f345 Page Functions: P<page>_MODULE_ID |
| `P2110_HERO_TITLE` | – | Y | – | f345 hero title (FORMS_APX.HEADER_TITLE) |
| `P2110_HIJRI_DATE_FORMAT` | – | Y | – | format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation) |
| `P2110_ALLOW_PSNGRS` | – | Y | N | SC_PORT_SETTING ALLOW_PSNGRS (WHEN-NEW-FORM-INSTANCE) |
| `P2110_MFST_DT_CHK_DAYS` | – | Y | – | :PARAMETER.MFST_DT_CHK_DAYS (SC_PORT_SETTING, default 15) |
| `P2110_EDI_START_DATE` | – | Y | – | :GLOBAL.VAR_EDI_START_DATE (SC_PORT_SETTING EDI_START_DATE, object 999) |
| `P2110_CNTNR_TIME` | – | Y | – | GNRL.GET_CUSTOMS_SETTING CNTNR_TIME (UNLD_TIME visible) |
| `P2110_SHIP_TYPE` | – | Y | – | PU CALL_SHIPS_LOV P_SHIP_TYPE (2 oil, 5 transferred) - LOV_SHIPS |
| `P2110_SHIP_CD_LABEL` | – | Y | – | SHIP_CD prompt (SET_ITEM_PROPERTY PROMPT_TEXT, WHEN-NEW-FORM-INSTANCE) |
| `P2110_VYG_NBR_LABEL` | – | Y | – | VYG_NBR prompt (WHEN-NEW-FORM-INSTANCE) |
| `P2110_DPTR_DT_LABEL` | – | Y | – | DPTR_DT prompt (WHEN-NEW-FORM-INSTANCE) |
| `P2110_TRNFR_LABEL` | – | Y | – | TRNFR_SRCE_PORT_CD prompt (WHEN-NEW-FORM-INSTANCE) |
| `P2110_CONFIRM_372` | – | Y | – | text of STR.DISPARBMSG(18,372,'CONFIRM') of UPDT_MFST_HDR / CHNG_ALL_MFST_DATA (computation FORMS_APX.ARABIC_MESSAGE) |

### 4.2 Grid columns


**MFST_FRAMES** (hidden: ROW_ID, PORT_CD, MFST_TYPE, MFST_NBR, MFST_DT, EDI_STA_CD)

| Column | Type | Heading | Required | Default | Read only | Source |
|---|---|---|---|---|---|---|
| `ROW_ID` | HIDDEN | – | – | – | – | Source: SPSS2110.MFST_FRAMES ROWID (grid key) |
| `PORT_CD` | HIDDEN | – | – | P2110_PORT_CD | – | Source: SPSS2110.MFST_FRAMES.PORT_CD (not displayed, CopyValueFrom VSSL_MFSTS.PORT_CD) |
| `MFST_TYPE` | HIDDEN | – | – | P2110_MFST_TYPE | – | Source: SPSS2110.MFST_FRAMES.MFST_TYPE (not displayed, CopyValueFrom VSSL_MFSTS.MFST_TYPE) |
| `MFST_NBR` | HIDDEN | – | – | P2110_MFST_NBR | – | Source: SPSS2110.MFST_FRAMES.MFST_NBR (not displayed, CopyValueFrom VSSL_MFSTS.MFST_NBR) |
| `MFST_DT` | HIDDEN | – | – | P2110_MFST_DT | – | Source: SPSS2110.MFST_FRAMES.MFST_DT (not displayed, CopyValueFrom VSSL_MFSTS.MFST_DT) |
| `SHPG_AGNT_NBR` | POPUP | الوكيل | Yes | – | `:ROW_ID IS NOT NULL` | Source: SPSS2110.MFST_FRAMES.SHPG_AGNT_NBR (CGSO$NUMBER_MR Required, Update Allowed = false; PU CALL_AGNTS_LOV) |
| `AGNT_ARBC_NAME` | OUTPUT | اسم وكيل الشحن | – | – | – | Source: SPSS2110.MFST_FRAMES.AGNT_ARBC_NAME (non-database; POST-QUERY / SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM) |
| `AGNT_TOT_BLS` | TEXT | اجمالي بوالص | Yes | 0 | `SPSS2110.FRAMES_COUNT_IS_READ_ONLY(P_COLUMN => 'AGNT_TOT_BLS', P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_HDR_EDI_STA => :P2110_EDI_STA_CD, EDI_STA_CD => :EDI_STA_CD, P_ARRVL_DT => :P2110_ARRVL_DT, P_DPTR_DT => :P2110_DPTR_DT, P_JOB_ID => :P_JOB_ID)` | Source: SPSS2110.MFST_FRAMES.AGNT_TOT_BLS (CGSO$NUM_CD Required, default 0; WHEN-NEW-RECORD-INSTANCE locks; disabled for type 5) |
| `EXCESS_BLS` | TEXT | بوالص-زيادة | Yes | 0 | `SPSS2110.FRAMES_COUNT_IS_READ_ONLY(P_COLUMN => 'EXCESS_BLS', P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_HDR_EDI_STA => :P2110_EDI_STA_CD, EDI_STA_CD => :EDI_STA_CD, P_ARRVL_DT => :P2110_ARRVL_DT, P_DPTR_DT => :P2110_DPTR_DT, P_JOB_ID => :P_JOB_ID) OR :P2110_MFST_TYPE IN (2, 3, 5)` | Source: SPSS2110.MFST_FRAMES.EXCESS_BLS (CGSO$NUM_CD Required, default 0; disabled for export) |
| `SHORTAGE_BLS` | TEXT | بوالص-نقص | Yes | 0 | `SPSS2110.FRAMES_COUNT_IS_READ_ONLY(P_COLUMN => 'SHORTAGE_BLS', P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_HDR_EDI_STA => :P2110_EDI_STA_CD, EDI_STA_CD => :EDI_STA_CD, P_ARRVL_DT => :P2110_ARRVL_DT, P_DPTR_DT => :P2110_DPTR_DT, P_JOB_ID => :P_JOB_ID) OR :P2110_MFST_TYPE IN (2, 3, 5)` | Source: SPSS2110.MFST_FRAMES.SHORTAGE_BLS (CGSO$NUM_CD Required, default 0; disabled for export) |
| `ACTL_RGSTRD_BLS` | OUTPUT | بوالص مسجلة | – | – | – | Source: SPSS2110.MFST_FRAMES.ACTL_RGSTRD_BLS (non-database; DSP_RGSTRD_BLS_CNTS) |
| `AGNT_TOT_CNTNRS` | TEXT | اجمالى حاويات | Yes | 0 | `SPSS2110.FRAMES_COUNT_IS_READ_ONLY(P_COLUMN => 'AGNT_TOT_CNTNRS', P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_HDR_EDI_STA => :P2110_EDI_STA_CD, EDI_STA_CD => :EDI_STA_CD, P_ARRVL_DT => :P2110_ARRVL_DT, P_DPTR_DT => :P2110_DPTR_DT, P_JOB_ID => :P_JOB_ID)` | Source: SPSS2110.MFST_FRAMES.AGNT_TOT_CNTNRS (CGSO$NUM_CD Required, default 0; hidden for oil) |
| `ACTL_RGSTRD_CNTNRS` | OUTPUT | حاويات مسجلة | – | – | – | Source: SPSS2110.MFST_FRAMES.ACTL_RGSTRD_CNTNRS (non-database; DSP_RGSTRD_BLS_CNTS) |
| `AGNT_TOT_LDPRMTS` | TEXT | اجمالى ت.تحميل | – | 0 | `:P2110_MFST_TYPE <> 2` | Source: SPSS2110.MFST_FRAMES.AGNT_TOT_LDPRMTS (CGSO$CHAR_ARB, default 0; entrable / visible for type 2 only) |
| `EDI_STA_CD` | HIDDEN | – | – | – | – | Source: SPSS2110.MFST_FRAMES.EDI_STA_CD (non-database; WHEN-NEW-RECORD-INSTANCE reads it) |

**VSSL_PSNGR_STATS** (hidden: ROW_ID, PORT_CD, MFST_TYPE, MFST_NBR, MFST_DT, STAT_SEQ)

| Column | Type | Heading | Required | Default | Read only | Source |
|---|---|---|---|---|---|---|
| `ROW_ID` | HIDDEN | – | – | – | – | Source: SPSS2110.VSSL_PSNGR_STATS ROWID (grid key) |
| `PORT_CD` | HIDDEN | – | – | P2110_PORT_CD | – | Source: SPSS2110.VSSL_PSNGR_STATS.PORT_CD (not displayed, CopyValueFrom VSSL_MFSTS.PORT_CD) |
| `MFST_TYPE` | HIDDEN | – | – | P2110_MFST_TYPE | – | Source: SPSS2110.VSSL_PSNGR_STATS.MFST_TYPE (not displayed, CopyValueFrom VSSL_MFSTS.MFST_TYPE) |
| `MFST_NBR` | HIDDEN | – | – | P2110_MFST_NBR | – | Source: SPSS2110.VSSL_PSNGR_STATS.MFST_NBR (not displayed, CopyValueFrom VSSL_MFSTS.MFST_NBR) |
| `MFST_DT` | HIDDEN | – | – | P2110_MFST_DT | – | Source: SPSS2110.VSSL_PSNGR_STATS.MFST_DT (not displayed, CopyValueFrom VSSL_MFSTS.MFST_DT) |
| `STAT_SEQ` | HIDDEN | – | – | – | – | Source: SPSS2110.VSSL_PSNGR_STATS.STAT_SEQ (not displayed; PRE-INSERT MAX + 1) |
| `CTRY_CD` | POPUP | الجنسية | Yes | – | – | Source: SPSS2110.VSSL_PSNGR_STATS.CTRY_CD (CGSO$NUMBER_MR_MD Required; KEY-LISTVAL -> LOV form LOV_CTR, status 1) |
| `CRTY_ARBC_NAME` | OUTPUT | اسم الدولة | – | – | – | Source: SPSS2110.VSSL_PSNGR_STATS.CRTY_ARBC_NAME (non-database; POST-QUERY / CTRY_CD.WHEN-VALIDATE-ITEM) |
| `VISA_TYPE_CD` | SELECT | نوع التأشيرة | Yes | 1 | – | Source: SPSS2110.VSSL_PSNGR_STATS.VISA_TYPE_CD (CGSO$POP_MR Required, default 1, CG_REF_CODES PSNGR_VISA_TYPE) |
| `PSNGRS_COUNT` | TEXT | عدد الركاب | Yes | – | – | Source: SPSS2110.VSSL_PSNGR_STATS.PSNGRS_COUNT (CGSO$NUMBER_MR_MD Required) |

**MFST_ROUTES** (hidden: ROW_ID, PORT_CD, MFST_TYPE, MFST_NBR, MFST_DT, ROUTE_ISN)

| Column | Type | Heading | Required | Default | Read only | Source |
|---|---|---|---|---|---|---|
| `ROW_ID` | HIDDEN | – | – | – | – | Source: SPSS2110.MFST_ROUTES ROWID (grid key) |
| `PORT_CD` | HIDDEN | – | – | P2110_PORT_CD | – | Source: SPSS2110.MFST_ROUTES.PORT_CD (not displayed, CopyValueFrom VSSL_MFSTS.PORT_CD) |
| `MFST_TYPE` | HIDDEN | – | – | P2110_MFST_TYPE | – | Source: SPSS2110.MFST_ROUTES.MFST_TYPE (not displayed, CopyValueFrom VSSL_MFSTS.MFST_TYPE) |
| `MFST_NBR` | HIDDEN | – | – | P2110_MFST_NBR | – | Source: SPSS2110.MFST_ROUTES.MFST_NBR (not displayed, CopyValueFrom VSSL_MFSTS.MFST_NBR) |
| `MFST_DT` | HIDDEN | – | – | P2110_MFST_DT | – | Source: SPSS2110.MFST_ROUTES.MFST_DT (not displayed, CopyValueFrom VSSL_MFSTS.MFST_DT) |
| `ORDER_SEQ` | TEXT | الترتيب | – | – | – | Source: SPSS2110.MFST_ROUTES.ORDER_SEQ (CGSO$NUMBER_MR; PRE-INSERT MAX + 1 when empty) |
| `CTRY_CD` | POPUP | الدولة | – | – | `:ROW_ID IS NOT NULL` | Source: SPSS2110.MFST_ROUTES.CTRY_CD (CGSO$NUMBER_MR, Update Allowed = false; PU CALL_CTRY_LOV status 1) |
| `CRTY_ARBC_NAME` | OUTPUT | اسم الدولة | – | – | – | Source: SPSS2110.MFST_ROUTES.CRTY_ARBC_NAME (non-database) |
| `FRGN_PORT_CD` | POPUP | ميناء | – | – | `:ROW_ID IS NOT NULL` | Source: SPSS2110.MFST_ROUTES.FRGN_PORT_CD (CGSO$CHAR_EN_UP, Update Allowed = false; PU CALL_FRGN_PORTS_LOV ports of the country) |
| `FP_PORT_ENG_NAME` | OUTPUT | اسم الميناء | – | – | – | Source: SPSS2110.MFST_ROUTES.FP_PORT_ENG_NAME (non-database) |
| `FRGN_PORT_RMRKS` | TEXT | ملاحظات | – | – | – | Source: SPSS2110.MFST_ROUTES.FRGN_PORT_RMRKS (CGSO$CHAR_MR, 200 characters) |
| `ROUTE_ISN` | HIDDEN | – | – | – | – | Source: SPSS2110.MFST_ROUTES.ROUTE_ISN (not displayed; PRE-INSERT CGUI$GET_NEXT_SEA_ROUTE_ISN_SE) |

**MFST_PCS** (hidden: ROW_ID, PORT_CD, MFST_TYPE, MFST_NBR, MFST_DT)

| Column | Type | Heading | Required | Default | Read only | Source |
|---|---|---|---|---|---|---|
| `ROW_ID` | HIDDEN | – | – | – | – | Source: SPSS2110.MFST_PCS ROWID (grid key) |
| `PORT_CD` | HIDDEN | – | – | P2110_PORT_CD | – | Source: SPSS2110.MFST_PCS.PORT_CD (not displayed, CopyValueFrom VSSL_MFSTS.PORT_CD) |
| `MFST_TYPE` | HIDDEN | – | – | P2110_MFST_TYPE | – | Source: SPSS2110.MFST_PCS.MFST_TYPE (not displayed, CopyValueFrom VSSL_MFSTS.MFST_TYPE) |
| `MFST_NBR` | HIDDEN | – | – | P2110_MFST_NBR | – | Source: SPSS2110.MFST_PCS.MFST_NBR (not displayed, CopyValueFrom VSSL_MFSTS.MFST_NBR) |
| `MFST_DT` | HIDDEN | – | – | P2110_MFST_DT | – | Source: SPSS2110.MFST_PCS.MFST_DT (not displayed, CopyValueFrom VSSL_MFSTS.MFST_DT) |
| `PORT_CNTRCTR_CD` | POPUP | رمز المتعهد | Yes | – | `:ROW_ID IS NOT NULL` | Source: SPSS2110.MFST_PCS.PORT_CNTRCTR_CD (CGSO$CHAR_MR_MD Required, Update Allowed = false; LOV form LOV_PORT_CONTRACTORS) |
| `L_PC_PORT_CNTRCTR_ANAME` | OUTPUT | اسم الشركة المتعهدة | – | – | – | Source: SPSS2110.MFST_PCS.L_PC_PORT_CNTRCTR_ANAME (non-database; POST-QUERY) |
| `PC_RMRKS` | TEXT | ملاحظات | – | – | – | Source: SPSS2110.MFST_PCS.PC_RMRKS (CGSO$CHAR_MR) |

## 5. Buttons

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK from the page 0 toolbar (f345); DELETE always ends in the
`PRE-DELETE` refusal (manifests are never deleted). Search page: SEARCH, CLEAR (Defined by DA).

## 6. LOVs

| LOV | Query (LOV_APX) | Columns | Source |
|---|---|---|---|
| SPSS2110_MANIFEST_NUMBERS | `LOV_APX.LOV_MANIFEST_NUMBERS(P_PORT_ITEM => 'P2110_PORT_CD', P_MFST_TYPE_ITEM => 'P2110_MFST_TYPE')` | D, MFST_YEAR, MFST_DT, VSSL_ARBC_NAME, VYG_NBR, ARRVL_DT | MFST_NBR.KEY-LISTVAL / MFST_LOV_BUT -> PU CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS (:GLOBAL.MFST_NBR / MFST_DT; the SPSS3120 function bound to the items of page 2110; R = the number, review 2026-12-03, user decision 2026-12-02) |
| LOV_SHPG_AGNTS | `LOV_APX.LOV_SHPG_AGNTS` | D, AGNT_ARBC_NAME | PU CALL_AGNTS_LOV -> LOV form LOV_SHPG_AGNTS (P_AGENT_TYPE 9, P_AGENT_STATUS 2) |
| LOV_SHIPS | `LOV_APX.LOV_SHIPS(P_PORT_ITEM => 'P2110_PORT_CD', P_SHIP_TYPE_ITEM => 'P2110_SHIP_TYPE')` | D, VSSL_ARBC_NAME, NTLY_CTRY_CD, TANKER_OWNER_ARBC_NAME | PU CALL_SHIPS_LOV -> LOV form LOV_SHIPS (P_PORT_CD, P_SHIP_TYPE, P_STATUS 1) |
| LOV_SEA_FRGN_PORTS | `LOV_APX.SEA_FOREIGN_PORTS(P_COUNTRY_ITEM => 'CTRY_CD')` | D, PORT_ENG_NAME, PORT_ARBC_NAME, CTRY_CD | PU CALL_FRGN_PORTS_LOV -> LOV form LOV_SEA_FRGN_PORTS (country of the row, sea ports, status 1) |
| LOV_PORT_CONTRACTORS | `LOV_APX.LOV_PORT_CONTRACTORS(P_PORT_ITEM => 'P_CURR_PORT_CD')` | D, PORT_CNTRCTR_ANAME | MFST_PCS.PORT_CNTRCTR_CD.KEY-LISTVAL -> LOV form LOV_PORT_CONTRACTORS (P_CURR_PORT_CD) |
| LOV_MFST_TYPES | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'MFST_TYPES')` | Select List / Display Only | CGDV$POPULATE_DYNAMIC_LISTS VSSL_MFSTS.MFST_TYPE (CG_REF_CODES MFST_TYPES) |
| LOV_MFST_STATUS | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'MFST_STATUS')` | Select List / Display Only | CGDV$POPULATE_DYNAMIC_LISTS VSSL_MFSTS.MFST_STG_CD (CG_REF_CODES MFST_STATUS) |
| LOV_EDI_STAUS_CODES | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'EDI_STAUS_CODES')` | Select List / Display Only | CGDV$POPULATE_DYNAMIC_LISTS VSSL_MFSTS.EDI_STA_CD (CG_REF_CODES EDI_STAUS_CODES) |
| LOV_PSNGR_VISA_TYPE | `LOV_APX.REFERENCE_CODES(P_DOMAIN => 'PSNGR_VISA_TYPE')` | Select List / Display Only | CGDV$POPULATE_DYNAMIC_LISTS VSSL_PSNGR_STATS.VISA_TYPE_CD (CG_REF_CODES PSNGR_VISA_TYPE) |
| LOV_SD_PORTS, LOV_COUNTRIES | reused (SPSS1900 / SPSS1100 exports) | – | PORTS_LOV, LOV_CTR / LOV_COUNTRIES |

## 7. Validations

| Name | Item / column | Code | Condition | Source |
|---|---|---|---|---|
| PORT_CD VALIDATION | P2110_PORT_CD | `RETURN SPSS2110.PORT_CD_VALIDATION(P_PORT_CD => :P2110_PORT_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM |
| MFST_DT VALIDATION | P2110_MFST_DT | `RETURN SPSS2110.MFST_DT_VALIDATION(P_MFST_DT => :P2110_MFST_DT);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM |
| SHPG_AGNT_NBR VALIDATION | P2110_SHPG_AGNT_NBR | `RETURN SPSS2110.SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_MFST_TYPE => :P2110_MFST_TYPE, P_EDI_START_DATE => :P2110_EDI_START_DATE);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM |
| SHIP_CD VALIDATION | P2110_SHIP_CD | `RETURN SPSS2110.SHIP_CD_VALIDATION(P_PORT_CD => :P2110_PORT_CD, P_SHIP_CD => :P2110_SHIP_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_TRNFRD_MFST => :P_TRNFRD_MFST);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM + DSP_SHIP_DATA |
| TRNFR_SRCE_PORT_CD VALIDATION | P2110_TRNFR_SRCE_PORT_CD | `RETURN SPSS2110.TRNFR_SRCE_PORT_CD_VALIDATION(P_TRNFR_SRCE_PORT_CD => :P2110_TRNFR_SRCE_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_TRNFRD_MFST => :P_TRNFRD_MFST, P_CURR_PORT_CD => :P_CURR_PORT_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.TRNFR_SRCE_PORT_CD.WHEN-VALIDATE-ITEM |
| ARRVL_DT VALIDATION | P2110_ARRVL_DT | `RETURN SPSS2110.ARRVL_DT_VALIDATION(P_ARRVL_DT => :P2110_ARRVL_DT, P_UNLD_DT => :P2110_UNLD_DT, P_DPTR_DT => :P2110_DPTR_DT, P_MFST_DT => :P2110_MFST_DT, P_MFST_TYPE => :P2110_MFST_TYPE, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM |
| UNLD_DT VALIDATION | P2110_UNLD_DT | `RETURN SPSS2110.UNLD_DT_VALIDATION(P_UNLD_DT => :P2110_UNLD_DT, P_ARRVL_DT => :P2110_ARRVL_DT, P_MFST_DT => :P2110_MFST_DT, P_MFST_TYPE => :P2110_MFST_TYPE, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM |
| DPTR_DT VALIDATION | P2110_DPTR_DT | `RETURN SPSS2110.DPTR_DT_VALIDATION(P_DPTR_DT => :P2110_DPTR_DT, P_ARRVL_DT => :P2110_ARRVL_DT, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM |
| TANKER_GROSS_WT VALIDATION | P2110_TANKER_GROSS_WT | `RETURN SPSS2110.TANKER_GROSS_WT_VALIDATION(P_MFST_TYPE => :P2110_MFST_TYPE, P_TANKER_GROSS_WT => :P2110_TANKER_GROSS_WT);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.TANKER_GROSS_WT.WHEN-VALIDATE-ITEM |
| TANKER_NET_WT VALIDATION | P2110_TANKER_NET_WT | `RETURN SPSS2110.TANKER_NET_WT_VALIDATION(P_MFST_TYPE => :P2110_MFST_TYPE, P_TANKER_GROSS_WT => :P2110_TANKER_GROSS_WT, P_TANKER_NET_WT => :P2110_TANKER_NET_WT);` | `:REQUEST IN ('CREATE', 'SAVE')` | VSSL_MFSTS.TANKER_NET_WT.WHEN-VALIDATE-ITEM |
| MFST_FRAMES LOCKED | MFST_FRAMES.– | `RETURN CASE WHEN :P2110_MFST_FRAMES_LOCKED = 'Y' AND :APEX$ROW_STATUS IN ('C', 'D') THEN 'لا يمكن إضافة أو حذف سجلات في هذا الجزء' END;` | `:REQUEST = 'SAVE'` | MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE (Insert / Delete Allowed = false: FRM-40200 / 41049) |
| MFST_FRAMES SHPG_AGNT_NBR VALIDATION | MFST_FRAMES.SHPG_AGNT_NBR | `RETURN SPSS2110.FRAMES_AGNT_NBR_VALIDATION(SHPG_AGNT_NBR => :SHPG_AGNT_NBR, APEX$ROW_STATUS => :APEX$ROW_STATUS, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_EDI_START_DATE => :P2110_EDI_START_DATE);` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'` | MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM (CGUV$CHK_MF_PK) |
| MFST_FRAMES RECORD VALIDATION | MFST_FRAMES.AGNT_TOT_BLS | `RETURN SPSS2110.MFST_FRAMES_RECORD_VALIDATION(SHPG_AGNT_NBR => :SHPG_AGNT_NBR, AGNT_TOT_BLS => :AGNT_TOT_BLS, EXCESS_BLS => :EXCESS_BLS, SHORTAGE_BLS => :SHORTAGE_BLS, AGNT_TOT_CNTNRS => :AGNT_TOT_CNTNRS, AGNT_TOT_LDPRMTS => :AGNT_TOT_LDPRMTS, ACTL_RGSTRD_BLS => :ACTL_RGSTRD_BLS, ACTL_RGSTRD_CNTNRS => :ACTL_RGSTRD_CNTNRS, P_MFST_TYPE => :P2110_MFST_TYPE);` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')` | MFST_FRAMES.WHEN-VALIDATE-RECORD / POST-RECORD (CHK_FRAME_BLS, CHK_FRAME_CNTNRS) |
| VSSL_PSNGR_STATS LOCKED | VSSL_PSNGR_STATS.– | `RETURN CASE WHEN :P2110_VSSL_PSNGR_STATS_LOCKED = 'Y' AND :APEX$ROW_STATUS IN ('C', 'D') THEN 'لا يمكن إضافة أو حذف سجلات في هذا الجزء' END;` | `:REQUEST = 'SAVE'` | VSSL_PSNGR_STATS.WHEN-NEW-RECORD-INSTANCE (Insert / Delete Allowed = false: FRM-40200 / 41049) |
| VSSL_PSNGR_STATS CTRY_CD VALIDATION | VSSL_PSNGR_STATS.CTRY_CD | `RETURN SPSS2110.PSNGR_CTRY_CD_VALIDATION(CTRY_CD => :CTRY_CD);` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')` | VSSL_PSNGR_STATS.CTRY_CD.WHEN-VALIDATE-ITEM (1-80) |
| MFST_ROUTES LOCKED | MFST_ROUTES.– | `RETURN CASE WHEN :P2110_MFST_ROUTES_LOCKED = 'Y' AND :APEX$ROW_STATUS IN ('C', 'D') THEN 'لا يمكن إضافة أو حذف سجلات في هذا الجزء' END;` | `:REQUEST = 'SAVE'` | MFST_ROUTES.WHEN-NEW-RECORD-INSTANCE (Insert / Delete Allowed = false: FRM-40200 / 41049) |
| MFST_ROUTES CTRY_CD VALIDATION | MFST_ROUTES.CTRY_CD | `RETURN SPSS2110.ROUTES_CTRY_CD_VALIDATION(CTRY_CD => :CTRY_CD, FRGN_PORT_CD => :FRGN_PORT_CD);` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'` | MFST_ROUTES.CTRY_CD.WHEN-VALIDATE-ITEM |
| MFST_ROUTES FRGN_PORT_CD VALIDATION | MFST_ROUTES.FRGN_PORT_CD | `RETURN SPSS2110.ROUTES_FRGN_PORT_VALIDATION(CTRY_CD => :CTRY_CD, FRGN_PORT_CD => :FRGN_PORT_CD);` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'` | MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_MFST_ROUTES_MR_FP_FK) |
| MFST_PCS LOCKED | MFST_PCS.– | `RETURN CASE WHEN :P2110_MFST_PCS_LOCKED = 'Y' AND :APEX$ROW_STATUS IN ('C', 'D') THEN 'لا يمكن إضافة أو حذف سجلات في هذا الجزء' END;` | `:REQUEST = 'SAVE'` | MFST_PCS.WHEN-NEW-RECORD-INSTANCE (Insert / Delete Allowed = false: FRM-40200 / 41049) |
| MFST_PCS PORT_CNTRCTR_CD VALIDATION | MFST_PCS.PORT_CNTRCTR_CD | `RETURN SPSS2110.PORT_CNTRCTR_CD_VALIDATION(PORT_CNTRCTR_CD => :PORT_CNTRCTR_CD, APEX$ROW_STATUS => :APEX$ROW_STATUS, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_CURR_PORT_CD => :P_CURR_PORT_CD);` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'` | MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (1-120, CGUV$CHK_MPC_PK) |

## 8. Processes

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|
| BEFORE_HEADER | 10 | New | – | `NEVER` | f345 session setup copied from AGR1100 (condition Never) / standard 6 |
| BEFORE_HEADER | 20 | P0_PAGE_PK CHECK | `SPSS2110.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK, APP_P_MFST_TYPE => :P_MFST_TYPE);` | – | f345 key (ROWID of VSSL_MFSTS, URL-safe from page 211001; block WHERE MFST_TYPE = :PARAMETER.P_MFST_TYPE) |
| BEFORE_HEADER | 30 | WHEN-NEW-FORM-INSTANCE | `SPSS2110.WHEN_NEW_FORM_INSTANCE(APP_P_MFST_TYPE => :P_MFST_TYPE, P_TRNFRD_MFST => :P_TRNFRD_MFST, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_ALLOW_PSNGRS => :P2110_ALLOW_PSNGRS, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS, P_EDI_START_DATE => :P2110_EDI_START_DATE, P_CNTNR_TIME => :P2110_CNTNR_TIME, P_SHIP_TYPE => :P2110_SHIP_TYPE);` | – | FORM.WHEN-NEW-FORM-INSTANCE (settings, agent user 18-70) + PU CALL_SHIPS_LOV ship type |
| BEFORE_HEADER | 40 | PARAMETERS | `:P2110_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P2110_MODULE_ID, FORM_NAME => 'SPSS2110');` | – | f345 module id of the Page Functions list |
| BEFORE_HEADER | 70 | P0_PAGE_PK | `:P2110_ROW_ID := :P0_PAGE_PK;` | – | f345 (key = ROWID) |
| BEFORE_HEADER | 80 | Initialize form | NATIVE_FORM_INIT | – | block VSSL_MFSTS fetch |
| BEFORE_HEADER | 82 | POST-QUERY | `SPSS2110.POST_QUERY(P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_SHIP_CD => :P2110_SHIP_CD, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_TRNFR_SRCE_PORT_CD => :P2110_TRNFR_SRCE_PORT_CD, P_PORT_NAME => :P2110_PORT_NAME, P_MFST_G_DT => :P2110_MFST_G_DT, P_AGNT_ARBC_NAME => :P2110_AGNT_ARBC_NAME, P_VSSL_ARBC_NAME2 => :P2110_VSSL_ARBC_NAME2, P_SHP_VSSL_ENG_NAME => :P2110_SHP_VSSL_ENG_NAME, P_SHP_NTLY_CTRY_CD => :P2110_SHP_NTLY_CTRY_CD, P_CRTY_ARBC_NAME => :P2110_CRTY_ARBC_NAME, P_TANKER_OWNER_ARBC_NAME => :P2110_TANKER_OWNER_ARBC_NAME, P_TANKER_OWNER_ENG_NAME => :P2110_TANKER_OWNER_ENG_NAME, P_TRNFR_PORT_NAME => :P2110_TRNFR_PORT_NAME, P_TRANSMISSION_LOC => :P2110_TRANSMISSION_LOC, P_EDI_STA_CD => :P2110_EDI_STA_CD);` | `:P2110_ROW_ID IS NOT NULL` | VSSL_MFSTS.POST-QUERY |
| BEFORE_HEADER | 84 | WHEN-CREATE-RECORD | `SPSS2110.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, APP_P_MFST_TYPE => :P_MFST_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_CD => :P2110_PORT_CD, P_PORT_NAME => :P2110_PORT_NAME, P_MFST_TYPE => :P2110_MFST_TYPE, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_AGNT_ARBC_NAME => :P2110_AGNT_ARBC_NAME, P_MFST_DT => :P2110_MFST_DT, P_MFST_G_DT => :P2110_MFST_G_DT, P_MFST_YEAR => :P2110_MFST_YEAR, P_MFST_STG_CD => :P2110_MFST_STG_CD);` | `:P2110_ROW_ID IS NULL` | VSSL_MFSTS.WHEN-CREATE-RECORD -> SET_DFLTS (after Initialize form, which would clear the values) |
| BEFORE_HEADER | 86 | WHEN-NEW-RECORD-INSTANCE | `:P2110_HEADER_LOCKED := SPSS2110.HEADER_IS_LOCKED(P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_DPTR_DT => :P2110_DPTR_DT, P_CHANGE_ACTIVITY => :P2110_CHANGE_ACTIVITY); :P2110_MFST_FRAMES_LOCKED := SPSS2110.DETAIL_IS_LOCKED(P_BLOCK => 'MFST_FRAMES', P_HEADER_LOCKED => :P2110_HEADER_LOCKED, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR); :P2110_VSSL_PSNGR_STATS_LOCKED := SPSS2110.DETAIL_IS_LOCKED(P_BLOCK => 'VSSL_PSNGR_STATS', P_HEADER_LOCKED => :P2110_HEADER_LOCKED, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR); :P2110_MFST_ROUTES_LOCKED := SPSS2110.DETAIL_IS_LOCKED(P_BLOCK => 'MFST_ROUTES', P_HEADER_LOCKED => :P2110_HEADER_LOCKED, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR); :P2110_MFST_PCS_LOCKED := SPSS2110.DETAIL_IS_LOCKED(P_BLOCK => 'MFST_PCS', P_HEADER_LOCKED => :P2110_HEADER_LOCKED, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR);` | – | WHEN-NEW-RECORD-INSTANCE of VSSL_MFSTS / MFST_FRAMES / VSSL_PSNGR_STATS / MFST_ROUTES / MFST_PCS (query-only rules) |
| BEFORE_HEADER | 88 | ADJ_FUNS | `:P2110_ADJ_FUNS := SPSS2110.ADJ_FUNS(P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_HEADER_LOCKED => :P2110_HEADER_LOCKED, P_PORT_TYPE => :P_PORT_TYPE, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD);` | – | PU ADJ_FUNS (enabled functions of the record) |
| BEFORE_HEADER | 90 | LABELS | `:P2110_SHIP_CD_LABEL := CASE WHEN :P2110_MFST_TYPE IN (1, 2) AND :P_TRNFRD_MFST IS NOT NULL THEN 'وسيلة النقل' ELSE 'الباخرة' END; :P2110_VYG_NBR_LABEL := CASE WHEN :P2110_MFST_TYPE IN (1, 2) AND :P_TRNFRD_MFST IS NOT NULL THEN 'رقم اللوحة' ELSE 'رقم الرحلة' END; :P2110_DPTR_DT_LABEL := CASE WHEN :P2110_MFST_TYPE IN (1, 2) AND :P_TRNFRD_MFST IS NOT NULL THEN 'تاريخ المغادرة' WHEN :P2110_MFST_TYPE = 5 THEN 'تاريخ التحميل' ELSE 'تاريخ الابحار' END; :P2110_TRNFR_LABEL := CASE WHEN :P2110_MFST_TYPE = 2 THEN 'صادرالى جمرك' ELSE 'وارد من جمرك' END;` | – | WHEN-NEW-FORM-INSTANCE SET_ITEM_PROPERTY PROMPT_TEXT (transferred manifest) |
| BEFORE_HEADER | 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P2110_MODULE_ID, P_HERO_TITLE => :P2110_HERO_TITLE, DEFAULT_TITLE => 'المانفيست');` | – | f345 hero title (module title) |
| AFTER_SUBMIT | 5 | EXECUTE-QUERY | `:P0_PAGE_PK := SPSS2110.PRE_QUERY(P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT); :P2110_CHOSEN_FUN := NULL; :P2110_CHANGE_ACTIVITY := NULL;` | `:REQUEST = 'EXECUTE_QUERY'` | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (CALL_MFSTS_LOV: number + date of the chosen manifest) / MFST_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY) |
| AFTER_SUBMIT | 7 | EXECUTE-FUNCTION | `SPSS2110.EXEC_FUNS(FUNCTION_CODE => :P2110_FUNCTION_CODE, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_SHIP_CD => :P2110_SHIP_CD, P_VSSL_ARBC_NAME2 => :P2110_VSSL_ARBC_NAME2, P_SHP_VSSL_ENG_NAME => :P2110_SHP_VSSL_ENG_NAME, P_UNLD_DT => :P2110_UNLD_DT, P_DPTR_DT => :P2110_DPTR_DT, P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_CHANGE_ACTIVITY => :P2110_CHANGE_ACTIVITY, P_FRAME_AGNT_NBR => :P2110_FRAME_AGNT_NBR, G_LETTER_NBR => :G_LETTER_NBR, V_USR_TYPE => :V_USR_TYPE, P_CLASS_CD => :P_CLASS_CD, P_JOB_ID => :P_JOB_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:REQUEST = 'EXECUTE_FUNCTION'` | PU EXEC_FUNS (TMPLT EXECUTE_FUNCTION of the Page Functions list) |
| AFTER_SUBMIT | 10 | PRE-INSERT | `SPSS2110.PRE_INSERT(P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_ARRVL_DT => :P2110_ARRVL_DT, P_UNLD_DT => :P2110_UNLD_DT, P_PORT_TYPE => :P_PORT_TYPE, V_USR_TYPE => :V_USR_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:P0_PAGE_PK IS NULL AND :REQUEST = 'CREATE'` | VSSL_MFSTS.PRE-INSERT |
| AFTER_SUBMIT | 20 | PRE-UPDATE | `SPSS2110.PRE_UPDATE(P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_UNLD_DT => :P2110_UNLD_DT, P_DPTR_DT => :P2110_DPTR_DT, P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_CHANGE_ACTIVITY => :P2110_CHANGE_ACTIVITY, P_PORT_TYPE => :P_PORT_TYPE, G_PORT_CD => :G_PORT_CD, G_SUPP_TITLE_CD => :G_SUPP_TITLE_CD, G_LETTER_NBR => :G_LETTER_NBR, G_LETTER_DT => :G_LETTER_DT, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'` | VSSL_MFSTS.PRE-UPDATE |
| AFTER_SUBMIT | 30 | PRE-DELETE | `SPSS2110.PRE_DELETE;` | `:P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE'` | VSSL_MFSTS.PRE-DELETE (Delete Allowed = false) |
| AFTER_SUBMIT | 40 | Process form | Process form (NATIVE_FORM_DML) | `:REQUEST IN ('CREATE', 'SAVE')` | block VSSL_MFSTS DML (insert / update) |
| AFTER_SUBMIT | 45 | POST-UPDATE | `SPSS2110.POST_UPDATE; :P2110_CHOSEN_FUN := NULL; :P2110_CHANGE_ACTIVITY := NULL;` | `:P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'` | VSSL_MFSTS.POST-UPDATE (journaling off, MAFAME off; CHOSEN_FUN := NULL, :GLOBAL.ADD_*_CHNG_ACTVTY := 0) |
| AFTER_SUBMIT | 80 | P0_PAGE_PK AFTER INSERT | `:P0_PAGE_PK := :P2110_ROW_ID;` | `:REQUEST = 'CREATE'` | f345 |
| AFTER_SUBMIT | 110 | MFST_FRAMES - Save Interactive Grid Data | `SPSS2110.MFST_FRAMES_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, PORT_CD => NVL(:PORT_CD, :P2110_PORT_CD), MFST_TYPE => NVL(:MFST_TYPE, :P2110_MFST_TYPE), MFST_NBR => NVL(:MFST_NBR, :P2110_MFST_NBR), MFST_DT => NVL(:MFST_DT, :P2110_MFST_DT), SHPG_AGNT_NBR => :SHPG_AGNT_NBR, AGNT_TOT_BLS => :AGNT_TOT_BLS, EXCESS_BLS => :EXCESS_BLS, SHORTAGE_BLS => :SHORTAGE_BLS, AGNT_TOT_CNTNRS => :AGNT_TOT_CNTNRS, AGNT_TOT_LDPRMTS => :AGNT_TOT_LDPRMTS, ACTL_RGSTRD_BLS => :ACTL_RGSTRD_BLS, P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_PORT_TYPE => :P_PORT_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'` | MFST_FRAMES PRE-INSERT / PRE-UPDATE / KEY-DELREC + PRE-DELETE / POST-* + row DML (MFST_FRAMES_SAVE_ROW) |
| AFTER_SUBMIT | 120 | VSSL_PSNGR_STATS - Save Interactive Grid Data | `SPSS2110.VSSL_PSNGR_STATS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, PORT_CD => NVL(:PORT_CD, :P2110_PORT_CD), MFST_TYPE => NVL(:MFST_TYPE, :P2110_MFST_TYPE), MFST_NBR => NVL(:MFST_NBR, :P2110_MFST_NBR), MFST_DT => NVL(:MFST_DT, :P2110_MFST_DT), STAT_SEQ => :STAT_SEQ, CTRY_CD => :CTRY_CD, VISA_TYPE_CD => :VISA_TYPE_CD, PSNGRS_COUNT => :PSNGRS_COUNT, P_PORT_TYPE => :P_PORT_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'` | VSSL_PSNGR_STATS PRE-INSERT / PRE-UPDATE / PRE-DELETE + row DML (VSSL_PSNGR_STATS_SAVE_ROW) |
| AFTER_SUBMIT | 130 | MFST_ROUTES - Save Interactive Grid Data | `SPSS2110.MFST_ROUTES_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, PORT_CD => NVL(:PORT_CD, :P2110_PORT_CD), MFST_TYPE => NVL(:MFST_TYPE, :P2110_MFST_TYPE), MFST_NBR => NVL(:MFST_NBR, :P2110_MFST_NBR), MFST_DT => NVL(:MFST_DT, :P2110_MFST_DT), ORDER_SEQ => :ORDER_SEQ, CTRY_CD => :CTRY_CD, FRGN_PORT_CD => :FRGN_PORT_CD, FRGN_PORT_RMRKS => :FRGN_PORT_RMRKS, ROUTE_ISN => :ROUTE_ISN, P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_PORT_TYPE => :P_PORT_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | `:P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'` | MFST_ROUTES PRE-INSERT / PRE-UPDATE / KEY-DELREC + PRE-DELETE / POST-* + row DML (MFST_ROUTES_SAVE_ROW) |
| AFTER_SUBMIT | 140 | MFST_PCS - Save Interactive Grid Data | `SPSS2110.MFST_PCS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, PORT_CD => NVL(:PORT_CD, :P2110_PORT_CD), MFST_TYPE => NVL(:MFST_TYPE, :P2110_MFST_TYPE), MFST_NBR => NVL(:MFST_NBR, :P2110_MFST_NBR), MFST_DT => NVL(:MFST_DT, :P2110_MFST_DT), PORT_CNTRCTR_CD => :PORT_CNTRCTR_CD, PC_RMRKS => :PC_RMRKS);` | `:P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'` | block MFST_PCS row DML (MFST_PCS_SAVE_ROW) |

## 9. Computations

| Item | Expression | Source |
|---|---|---|
| P2110_HIJRI_DATE_FORMAT | `FORMS_APX.HIJRI_DATE_FORMAT` | format of the Hijri items (Application Setting HIJRI_DATE_FORMAT, default YYYY-MM-MI) |
| P2110_CONFIRM_372 | `FORMS_APX.ARABIC_MESSAGE(18, 372)` | question of UPDT_MFST_HDR / CHNG_ALL_MFST_DATA (STR.DISPARBMSG(18,372,'CONFIRM'), CIC_AMSG table) |

## 10. Dynamic actions

### 10.1 Items and grid columns

| Name | Selection | Actions | Source |
|---|---|---|---|
| MFST_NBR KEY-NEXT-ITEM | P2110_MFST_DT | SUBMIT `EXECUTE_QUERY` | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (CALL_MFSTS_LOV): the chosen manifest -> EXECUTE_QUERY; fired by the Additional Output MFST_DT (set after the number, so both are submitted; no second lookup). Only with a chosen number and no open record: the date typed for a new manifest (MFST_NBR empty) does not query |
| PORT_CD WHEN-VALIDATE-ITEM | P2110_PORT_CD | FOS `SPSS2110.PORT_CD_WHEN_VALIDATE_ITEM(P_PORT_CD => :P2110_PORT_CD, P_PORT_NAME => :P2110_PORT_NAME);`<br>FOS `FORMS_APX.CHECK_ERROR(SPSS2110.PORT_CD_VALIDATION(P_PORT_CD => :P2110_PORT_CD));` | VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_VSSL_MFSTS_VM_SDP_FK) |
| MFST_DT WHEN-VALIDATE-ITEM | P2110_MFST_DT | FOS `FORMS_APX.CHECK_ERROR(SPSS2110.MFST_DT_VALIDATION(P_MFST_DT => :P2110_MFST_DT));`<br>FOS `SPSS2110.MFST_DT_WHEN_VALIDATE_ITEM(P_MFST_DT => :P2110_MFST_DT, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_G_DT => :P2110_MFST_G_DT, P_MFST_YEAR => :P2110_MFST_YEAR);` | VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM + POST-CHANGE (MFST_G_DT) |
| SHPG_AGNT_NBR WHEN-VALIDATE-ITEM | P2110_SHPG_AGNT_NBR | FOS `SPSS2110.SHPG_AGNT_NBR_VALIDATE_ITEM(P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_AGNT_ARBC_NAME => :P2110_AGNT_ARBC_NAME);`<br>FOS `FORMS_APX.CHECK_ERROR(SPSS2110.SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_MFST_TYPE => :P2110_MFST_TYPE, P_EDI_START_DATE => :P2110_EDI_START_DATE));` | VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM (also after the Popup LOV, PU CALL_AGNTS_LOV) |
| SHIP_CD WHEN-VALIDATE-ITEM | P2110_SHIP_CD | FOS `SPSS2110.SHIP_CD_WHEN_VALIDATE_ITEM(P_PORT_CD => :P2110_PORT_CD, P_SHIP_CD => :P2110_SHIP_CD, P_VSSL_ARBC_NAME2 => :P2110_VSSL_ARBC_NAME2, P_VSSL_ARBC_NAME => :P2110_VSSL_ARBC_NAME, P_SHP_VSSL_ENG_NAME => :P2110_SHP_VSSL_ENG_NAME, P_SHP_NTLY_CTRY_CD => :P2110_SHP_NTLY_CTRY_CD, P_CRTY_ARBC_NAME => :P2110_CRTY_ARBC_NAME, P_TANKER_OWNER_ARBC_NAME => :P2110_TANKER_OWNER_ARBC_NAME, P_TANKER_OWNER_ENG_NAME => :P2110_TANKER_OWNER_ENG_NAME);`<br>FOS `FORMS_APX.CHECK_ERROR(SPSS2110.SHIP_CD_VALIDATION(P_PORT_CD => :P2110_PORT_CD, P_SHIP_CD => :P2110_SHIP_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_TRNFRD_MFST => :P_TRNFRD_MFST));` | VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM (PU DSP_SHIP_DATA; also after the Popup LOV, PU CALL_SHIPS_LOV) |
| TRNFR_SRCE_PORT_CD WHEN-VALIDATE-ITEM | P2110_TRNFR_SRCE_PORT_CD | FOS `SPSS2110.TRNFR_PORT_WHEN_VALIDATE_ITEM(P_TRNFR_SRCE_PORT_CD => :P2110_TRNFR_SRCE_PORT_CD, P_TRNFR_PORT_NAME => :P2110_TRNFR_PORT_NAME);`<br>FOS `FORMS_APX.CHECK_ERROR(SPSS2110.TRNFR_SRCE_PORT_CD_VALIDATION(P_TRNFR_SRCE_PORT_CD => :P2110_TRNFR_SRCE_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_TRNFRD_MFST => :P_TRNFRD_MFST, P_CURR_PORT_CD => :P_CURR_PORT_CD));` | VSSL_MFSTS.TRNFR_SRCE_PORT_CD.WHEN-VALIDATE-ITEM (name, 18-110) |
| ARRVL_DT WHEN-VALIDATE-ITEM | P2110_ARRVL_DT | FOS `FORMS_APX.CHECK_ERROR(SPSS2110.ARRVL_DT_VALIDATION(P_ARRVL_DT => :P2110_ARRVL_DT, P_UNLD_DT => :P2110_UNLD_DT, P_DPTR_DT => :P2110_DPTR_DT, P_MFST_DT => :P2110_MFST_DT, P_MFST_TYPE => :P2110_MFST_TYPE, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS));` | VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM |
| UNLD_DT WHEN-VALIDATE-ITEM | P2110_UNLD_DT | FOS `FORMS_APX.CHECK_ERROR(SPSS2110.UNLD_DT_VALIDATION(P_UNLD_DT => :P2110_UNLD_DT, P_ARRVL_DT => :P2110_ARRVL_DT, P_MFST_DT => :P2110_MFST_DT, P_MFST_TYPE => :P2110_MFST_TYPE, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS));` | VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM |
| DPTR_DT WHEN-VALIDATE-ITEM | P2110_DPTR_DT | FOS `FORMS_APX.CHECK_ERROR(SPSS2110.DPTR_DT_VALIDATION(P_DPTR_DT => :P2110_DPTR_DT, P_ARRVL_DT => :P2110_ARRVL_DT, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS));` | VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM |
| TANKER_NET_WT WHEN-VALIDATE-ITEM | P2110_TANKER_NET_WT | FOS `FORMS_APX.CHECK_ERROR(SPSS2110.TANKER_NET_WT_VALIDATION(P_MFST_TYPE => :P2110_MFST_TYPE, P_TANKER_GROSS_WT => :P2110_TANKER_GROSS_WT, P_TANKER_NET_WT => :P2110_TANKER_NET_WT));` | VSSL_MFSTS.TANKER_NET_WT.WHEN-VALIDATE-ITEM (18-140 / 18-145) |
| MFST_FRAMES SELECTION CHANGE | 2110:plug:MFST_FRAMES | SET_VALUE – | MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE (:GLOBAL.CURR_BLOCK / current agent of ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS, CALL_CNTNRS_LOV, CALL_BLS_LOV) |
| MFST_FRAMES SHPG_AGNT_NBR WHEN-VALIDATE-ITEM | column SHPG_AGNT_NBR | FOS `SPSS2110.FRAMES_AGNT_NBR_VALIDATE_ITEM(SHPG_AGNT_NBR => :SHPG_AGNT_NBR, P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, AGNT_ARBC_NAME => :AGNT_ARBC_NAME, ACTL_RGSTRD_BLS => :ACTL_RGSTRD_BLS, ACTL_RGSTRD_CNTNRS => :ACTL_RGSTRD_CNTNRS);`<br>FOS `FORMS_APX.CHECK_ERROR(SPSS2110.FRAMES_AGNT_NBR_VALIDATION(SHPG_AGNT_NBR => :SHPG_AGNT_NBR, APEX$ROW_STATUS => 'C', P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_EDI_START_DATE => :P2110_EDI_START_DATE));` | MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (name, registered BLs / containers, checks) |
| VSSL_PSNGR_STATS CTRY_CD WHEN-VALIDATE-ITEM | column CTRY_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2110.PSNGR_CTRY_CD_VALIDATION(CTRY_CD => :CTRY_CD));` | VSSL_PSNGR_STATS.CTRY_CD.WHEN-VALIDATE-ITEM (1-80; the country name = Additional Output of the Popup LOV) |
| MFST_ROUTES FRGN_PORT_CD WHEN-VALIDATE-ITEM | column FRGN_PORT_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2110.ROUTES_FRGN_PORT_VALIDATION(CTRY_CD => :CTRY_CD, FRGN_PORT_CD => :FRGN_PORT_CD));` | MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM (check; the port name = Additional Output of the Popup LOV; CTRY_CD.WHEN-VALIDATE-ITEM: the country name = Additional Output too) |
| MFST_PCS PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM | column PORT_CNTRCTR_CD | FOS `FORMS_APX.CHECK_ERROR(SPSS2110.PORT_CNTRCTR_CD_VALIDATION(PORT_CNTRCTR_CD => :PORT_CNTRCTR_CD, APEX$ROW_STATUS => 'C', P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_CURR_PORT_CD => :P_CURR_PORT_CD));` | MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (1-120, CGUV$CHK_MPC_PK; the name = Additional Output of the Popup LOV) |

### 10.2 Functions

| Function code | Kind | Confirm | Actions |
|---|---|---|---|
| CD5_TRNFR2AGNT | RUN | – | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| CD10_TRNFR2REVIEW | RUN | – | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| CD15_BACK2AGNT | RUN | – | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| CD25_CRCT_UNLD_DT | RUN | – | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| UPDT_DPTR_DT | RUN | – | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| CD50_ACPT_MFST | RUN | – | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| UPDT_MFST_HDR | RUN | 18-372 (`&P2110_CONFIRM_372.`) | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| CHNG_ALL_MFST_DATA | RUN | 18-372 (`&P2110_CONFIRM_372.`) | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| SUP_CHNG_SHIP_CD | RUN | – | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| SUP_CHNG_VYG_NBR | RUN | – | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| SUP_CHNG_ARRVL_DT | RUN | – | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| SUP_CHNG_UNLD_DT | LETTER | – | Set Value P2110_FUNCTION_PENDING + FOS SUPPORT_ENTRY.OPEN_DIALOG + redirect; DA SUPPORT_ENTRY DIALOG CLOSED → Submit EXECUTE_FUNCTION |
| SUP_CHNG_DPTR_DT | LETTER | – | Set Value P2110_FUNCTION_PENDING + FOS SUPPORT_ENTRY.OPEN_DIALOG + redirect; DA SUPPORT_ENTRY DIALOG CLOSED → Submit EXECUTE_FUNCTION |
| SUP_RETURN_TO_MNFST | LETTER | – | Set Value P2110_FUNCTION_PENDING + FOS SUPPORT_ENTRY.OPEN_DIALOG + redirect; DA SUPPORT_ENTRY DIALOG CLOSED → Submit EXECUTE_FUNCTION |
| ACCPT_EXCESS_BLS | CONFIRM_JS | 'هل أنت متأكد من رغبتك في تحويل جميع البوالص الزيادة للوكيل الى عادية ' + $v('P2110_FRAME_AGNT_NBR') + ' ؟ ' | Set Value P2110_FUNCTION_CODE + one line `apex.message.confirm(text, …apex.page.submit EXECUTE_FUNCTION)` |
| APPROVE_EXCESS_BLS | CONFIRM_JS | ($v('P2110_FRAME_AGNT_NBR') ? 'هل أنت متأكد من رغبتك في قبول جميع البوالص الزيادة للوكيل ' + $v('P2110_FRAME_AGNT_NBR') + ' ؟ ' : 'هل أنت متأكد من رغبتك في قبول جميع البوالص الزيادة للمانفيست ؟ ') | Set Value P2110_FUNCTION_CODE + one line `apex.message.confirm(text, …apex.page.submit EXECUTE_FUNCTION)` |
| ACCPT_TRNSFR_BLS | RUN | هل ترغب في قبول جميع البوالص المنقولة لجمرك آخر؟ | Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`) |
| CD40_DSP_MFST_CNTNRS | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| CD45_DSP_MFST_BLS | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| DSP_MFST_ERRS | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| DISP_LPS | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| CD20_OPEN_DTLS_FRM | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| CD35_OPEN_PRMTS_FRM | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| DSP_MFST_STAT | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| DSP_BLS_DTLS | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| PRINT_MNFST_DTLS | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| PRINT_TRAVEL_PERMIT | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |
| PRINT_UNLOAD_PERMIT | CALL | – | FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open |

## 11. Text Messages

| Name | Text | Source |
|---|---|---|
| SVM_PK | يوجد سجل بنفس القيمه جمرك التسجيل,رقم المانفيست,تاريخ المانفي | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6) |
| VM_UK | سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001) |
| VM_ARVL_UK | سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001) |
| MF_PK | لا يمكن ادراج اكثر من سجل لنفس وكيل الشحن | MFST_FRAMES.SHPG_AGNT_NBR CGUV$CHK_MF_PK (ORA-00001) |
| MF_SHAG_FK | رمز وكيل شحن غير صحيح | MFST_FRAMES.ON-ERROR (ORA-02291) |
| MF_VM_FK | رقم المانفيست غير صحيح | MFST_FRAMES.ON-ERROR (ORA-02291) |
| MPC_PK | خطأ في بيانات شركة التفريغ | MFST_PCS.PORT_CNTRCTR_CD CGUV$CHK_MPC_PK (ORA-00001) |

## 12. Branches

`SPSS2110 - stay in the form` (After Processing): back to 2110 with the success message; P0_PAGE_PK kept.

## 13. Security, application items, menu

| Application item | Source |
|---|---|
| G_PORT_CD | :GLOBAL.PORT_CD of SUPPORT_ENTRY (page 9001 writes it; DB_JOURNAL.JOURNALING_ON) |
| G_SUPP_TITLE_CD | :GLOBAL.SUPP_TITLE_CD of SUPPORT_ENTRY (page 9001) |
| G_LETTER_NBR | :GLOBAL.LETTER_NBR of SUPPORT_ENTRY (page 9001; EXEC_FUNS SUP_CHNG_UNLD_DT / DPTR_DT / RETURN) |
| G_LETTER_DT | :GLOBAL.LETTER_DT of SUPPORT_ENTRY (page 9001, Hijri text) |
| P_MFST_TYPE | :PARAMETER.P_MFST_TYPE (manifest type of the menu entry; set by the navigation link) |
| P_TRNFRD_MFST | :PARAMETER.P_TRNFRD_MFST (transferred land manifest; set by the navigation link) |
| P_SHPG_AGNT_NBR | :PARAMETER.P_SHPG_AGNT_NBR (agent of a shipping-agent user, V_USR_TYPE 3; set at login - TODO) |
| P_JOB_ID | :PARAMETER.P_JOB_ID (job of the user; set at login - TODO) |

Existing f345 items used: `SSO_APP_USER`, `P_CURR_PORT_CD`, `P_GLOBAL_V_WS_ID`, `V_USR_TYPE`, `P_PORT_TYPE`, `P_CLASS_CD`.
Navigation menu: one entry per manifest type that sets `P_MFST_TYPE` (and `P_TRNFRD_MFST` for a transferred land manifest)
– TODO when the 203530 menu is built. No authorization scheme (CLAUDE.md §8).

## 14. Traceability

Rendered by `work/SPSS2110/step03/build_trace.py` (also `registry/SPSS2110_registry.sql`).


800 objects: DROPPED 477, MAPPED 319, TODO 4.

| # | Forms object type | Forms object | APEX component | APEX name | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|---|
| 1 | BLOCK | LSIDE | REGION | FUNCS (page 0 drawer) | 0 | SPSS2110.ADJ_FUNS | MAPPED | side function menu -> page 0 FUNCS, f345 list Page Functions |
| 2 | BLOCK | EDI_MSG | – | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19) |
| 3 | BLOCK | TITLE | REGION | VSSL_MFSTS_HERO | 2110 | – | MAPPED | OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE) |
| 4 | BLOCK | TOOLBAR | REGION | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 5 | BLOCK | VSSL_MFSTS | REGION | VSSL_MFSTS (Form, key ROWID, i:u) | 2110 | – | MAPPED | master; tab canvas CG$TAB_1 -> Tabs Container (Static ID CG_TAB_1) |
| 6 | BLOCK | MFST_FRAMES | REGION | MFST_FRAMES (editable IG) | 2110 | SPSS2110.MFST_FRAMES_SAVE_ROW | MAPPED | tab CG$M_TAB_1_PAGE_1 |
| 7 | BLOCK | VSSL_PSNGR_STATS | REGION | VSSL_PSNGR_STATS (editable IG) | 2110 | SPSS2110.VSSL_PSNGR_STATS_SAVE_ROW | MAPPED | tab CG$M_TAB_1_PAGE_2, import only |
| 8 | BLOCK | MFST_ROUTES | REGION | MFST_ROUTES (editable IG) | 2110 | SPSS2110.MFST_ROUTES_SAVE_ROW | MAPPED | tab CG$M_TAB_1_PAGE_3, WHERE BL_SEQ IS NULL |
| 9 | BLOCK | MFST_PCS | REGION | MFST_PCS (editable IG) | 2110 | SPSS2110.MFST_PCS_SAVE_ROW | MAPPED | tab CG$M_TAB_1_PAGE_4 |
| 10 | BLOCK | CG$CTRL | – | – | – | – | DROPPED | Designer control block (canvas / tab management) |
| 11 | ITEM | LSIDE.FN1 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 12 | ITEM | LSIDE.FN50 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 13 | ITEM | LSIDE.FN2 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 14 | ITEM | LSIDE.FN49 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 15 | ITEM | LSIDE.FN3 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 16 | ITEM | LSIDE.FN48 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 17 | ITEM | LSIDE.FN4 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 18 | ITEM | LSIDE.FN47 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 19 | ITEM | LSIDE.FN5 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 20 | ITEM | LSIDE.FN46 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 21 | ITEM | LSIDE.FN6 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 22 | ITEM | LSIDE.FN45 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 23 | ITEM | LSIDE.FN7 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 24 | ITEM | LSIDE.FN44 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 25 | ITEM | LSIDE.FN8 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 26 | ITEM | LSIDE.FN43 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 27 | ITEM | LSIDE.FN9 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 28 | ITEM | LSIDE.FN42 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 29 | ITEM | LSIDE.FN10 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 30 | ITEM | LSIDE.FN41 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 31 | ITEM | LSIDE.FN11 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 32 | ITEM | LSIDE.FN40 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 33 | ITEM | LSIDE.FN12 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 34 | ITEM | LSIDE.FN39 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 35 | ITEM | LSIDE.FN13 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 36 | ITEM | LSIDE.FN38 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 37 | ITEM | LSIDE.FN14 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 38 | ITEM | LSIDE.FN37 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 39 | ITEM | LSIDE.FN15 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 40 | ITEM | LSIDE.FN36 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 41 | ITEM | LSIDE.FN16 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 42 | ITEM | LSIDE.FN17 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 43 | ITEM | LSIDE.FN34 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 44 | ITEM | LSIDE.FN35 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 45 | ITEM | LSIDE.FN18 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 46 | ITEM | LSIDE.FN33 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 47 | ITEM | LSIDE.FN19 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 48 | ITEM | LSIDE.FN32 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 49 | ITEM | LSIDE.FN20 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 50 | ITEM | LSIDE.FN31 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 51 | ITEM | LSIDE.FN21 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 52 | ITEM | LSIDE.FN30 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 53 | ITEM | LSIDE.FN22 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 54 | ITEM | LSIDE.FN29 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 55 | ITEM | LSIDE.FN23 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 56 | ITEM | LSIDE.FN28 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 57 | ITEM | LSIDE.FN24 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 58 | ITEM | LSIDE.FN27 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 59 | ITEM | LSIDE.FN25 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 60 | ITEM | LSIDE.FN26 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 61 | ITEM | EDI_MSG.EDI_MSG_TXT | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 62 | ITEM | EDI_MSG.EDI_MSG_LOVE_BUT | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 63 | ITEM | TITLE.CGSO$CHECK_BOX_U | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 64 | ITEM | TITLE.CGSO$CHAR_ARB_ED | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 65 | ITEM | TITLE.CGSO$CHAR_ARB_DO_MLINE | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 66 | ITEM | TITLE.CGSO$CHAR_ARB_ORA_LOV | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 67 | ITEM | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 68 | ITEM | TITLE.CGSO$CHAR_ARB_MLINE | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 69 | ITEM | TITLE.CGSO$CHAR_ARB | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 70 | ITEM | TITLE.CGSO$CHAR_ARB_DO | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 71 | ITEM | TITLE.SCREEN_NAME | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 72 | ITEM | TITLE.USER_NAME | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 73 | ITEM | TITLE.SYSTEM_DATE | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 74 | ITEM | TITLE.VERSION | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 75 | ITEM | TOOLBAR.DUMMY | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 76 | ITEM | TOOLBAR.SAVE | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 77 | ITEM | TOOLBAR.CLEAR_ALL | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 78 | ITEM | TOOLBAR.EXIT | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 79 | ITEM | TOOLBAR.EXIT1 | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 80 | ITEM | TOOLBAR.ENTER | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 81 | ITEM | TOOLBAR.EXECUTE | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 82 | ITEM | TOOLBAR.REMOVE | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 83 | ITEM | TOOLBAR.LIST_VALUE | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 84 | ITEM | TOOLBAR.HELP | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 85 | ITEM | TOOLBAR.LAST_REC | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 86 | ITEM | TOOLBAR.RE_ENTER_QUERY | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 87 | ITEM | TOOLBAR.FIRST_REC | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 88 | ITEM | TOOLBAR.PAGE_UP | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 89 | ITEM | TOOLBAR.PAGE_DOWN | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 90 | ITEM | TOOLBAR.FUN_BUT | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 91 | ITEM | VSSL_MFSTS.SRCE_SITE | – | – | – | – | DROPPED | read by POST-QUERY / POST-DATABASE-COMMIT for RESUB_EDI_MFST only (commented out in Forms) |
| 92 | ITEM | VSSL_MFSTS.TOT_CNTNR_QTY | – | – | – | – | DROPPED | idem |
| 93 | ITEM | VSSL_MFSTS.TOT_BL_QTY | – | – | – | – | DROPPED | idem |
| 94 | ITEM | VSSL_MFSTS.CHOSEN_FUN | – | – | – | – | DROPPED | hidden page item P2110_CHOSEN_FUN |
| 95 | ITEM | VSSL_MFSTS.PORT_CD | PAGE_ITEM | P2110_PORT_CD | 2110 | – | MAPPED | spec section 4.1 |
| 96 | ITEM | VSSL_MFSTS.PORT_CD2 | – | – | – | – | DROPPED | Popup LOV button |
| 97 | ITEM | VSSL_MFSTS.PORT_NAME | PAGE_ITEM | P2110_PORT_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 98 | ITEM | VSSL_MFSTS.MFST_TYPE | PAGE_ITEM | P2110_MFST_TYPE | 2110 | – | MAPPED | spec section 4.1 |
| 99 | ITEM | VSSL_MFSTS.MFST_NBR | PAGE_ITEM | P2110_MFST_NBR | 2110 | – | MAPPED | spec section 4.1 |
| 100 | ITEM | VSSL_MFSTS.MFST_LOV_BUT | – | – | – | – | DROPPED | Popup LOV of MFST_NBR (CALL_MFSTS_LOV) |
| 101 | ITEM | VSSL_MFSTS.MFST_YEAR | PAGE_ITEM | P2110_MFST_YEAR | 2110 | – | MAPPED | spec section 4.1 |
| 102 | ITEM | VSSL_MFSTS.MFST_DT | PAGE_ITEM | P2110_MFST_DT | 2110 | – | MAPPED | spec section 4.1 |
| 103 | ITEM | VSSL_MFSTS.MFST_G_DT | PAGE_ITEM | P2110_MFST_G_DT | 2110 | – | MAPPED | spec section 4.1 |
| 104 | ITEM | VSSL_MFSTS.SHPG_AGNT_NBR | PAGE_ITEM | P2110_SHPG_AGNT_NBR | 2110 | – | MAPPED | spec section 4.1 |
| 105 | ITEM | VSSL_MFSTS.SHPG_AGNT_NBR2 | – | – | – | – | DROPPED | Popup LOV button |
| 106 | ITEM | VSSL_MFSTS.AGNT_ARBC_NAME | PAGE_ITEM | P2110_AGNT_ARBC_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 107 | ITEM | VSSL_MFSTS.MFST_STG_CD | PAGE_ITEM | P2110_MFST_STG_CD | 2110 | – | MAPPED | spec section 4.1 |
| 108 | ITEM | VSSL_MFSTS.SHP_VSSL_STD_NAME | – | – | – | – | DROPPED | not displayed; CHECH_SUSP_SHIPS reads SHIPS |
| 109 | ITEM | VSSL_MFSTS.SHIP_CD | PAGE_ITEM | P2110_SHIP_CD | 2110 | – | MAPPED | spec section 4.1 |
| 110 | ITEM | VSSL_MFSTS.SHIPS_LOV_BUT | – | – | – | – | DROPPED | Popup LOV button |
| 111 | ITEM | VSSL_MFSTS.VSSL_ARBC_NAME2 | PAGE_ITEM | P2110_VSSL_ARBC_NAME2 | 2110 | – | MAPPED | spec section 4.1 |
| 112 | ITEM | VSSL_MFSTS.SHP_VSSL_ENG_NAME | PAGE_ITEM | P2110_SHP_VSSL_ENG_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 113 | ITEM | VSSL_MFSTS.AGNT_MFST_NBR | PAGE_ITEM | P2110_AGNT_MFST_NBR | 2110 | – | MAPPED | spec section 4.1 |
| 114 | ITEM | VSSL_MFSTS.AGNT_MFST_DT | PAGE_ITEM | P2110_AGNT_MFST_DT | 2110 | – | MAPPED | spec section 4.1 |
| 115 | ITEM | VSSL_MFSTS.CAPTAIN_ARBC_NAME | PAGE_ITEM | P2110_CAPTAIN_ARBC_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 116 | ITEM | VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME | PAGE_ITEM | P2110_SHP_TANKER_OWNER_ARBC_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 117 | ITEM | VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME | PAGE_ITEM | P2110_SHP_TANKER_OWNER_ENG_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 118 | ITEM | VSSL_MFSTS.CAPTAIN_ENG_NAME | PAGE_ITEM | P2110_CAPTAIN_ENG_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 119 | ITEM | VSSL_MFSTS.TON_LABEL | – | – | – | – | DROPPED | label text in the TANKER_GROSS_WT prompt |
| 120 | ITEM | VSSL_MFSTS.TANKER_GROSS_WT | PAGE_ITEM | P2110_TANKER_GROSS_WT | 2110 | – | MAPPED | spec section 4.1 |
| 121 | ITEM | VSSL_MFSTS.LABEL_G_TON | – | – | – | – | DROPPED | label text in the TANKER_NET_WT prompt |
| 122 | ITEM | VSSL_MFSTS.TANKER_NET_WT | PAGE_ITEM | P2110_TANKER_NET_WT | 2110 | – | MAPPED | spec section 4.1 |
| 123 | ITEM | VSSL_MFSTS.SHP_NTLY_CTRY_CD | PAGE_ITEM | P2110_SHP_NTLY_CTRY_CD | 2110 | – | MAPPED | spec section 4.1 |
| 124 | ITEM | VSSL_MFSTS.CRTY_ARBC_NAME | PAGE_ITEM | P2110_CRTY_ARBC_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 125 | ITEM | VSSL_MFSTS.TRNFR_SRCE_PORT_CD | PAGE_ITEM | P2110_TRNFR_SRCE_PORT_CD | 2110 | – | MAPPED | spec section 4.1 |
| 126 | ITEM | VSSL_MFSTS.TRNFR_SRCE_PORT_CD2 | – | – | – | – | DROPPED | Popup LOV button |
| 127 | ITEM | VSSL_MFSTS.TRNFR_PORT_NAME | PAGE_ITEM | P2110_TRNFR_PORT_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 128 | ITEM | VSSL_MFSTS.SHIPS_BUT | – | – | – | – | DROPPED | not displayed button (OPEN_SHIPS_FRM, CALL_FORM SPSS1100; CD30_OPEN_SHIPS_FRM is commented out) |
| 129 | ITEM | VSSL_MFSTS.OPEN_BLS | – | – | – | – | DROPPED | not displayed button (OPEN_MFST_DTLS_FRM) - function CD20_OPEN_DTLS_FRM |
| 130 | ITEM | VSSL_MFSTS.T2AGNT | – | – | – | – | DROPPED | not displayed button - function CD5_TRNFR2AGNT |
| 131 | ITEM | VSSL_MFSTS.T2CUSTM | – | – | – | – | DROPPED | not displayed button - function CD10_TRNFR2REVIEW |
| 132 | ITEM | VSSL_MFSTS.BAK2AGNT | – | – | – | – | DROPPED | not displayed button - function CD15_BACK2AGNT |
| 133 | ITEM | VSSL_MFSTS.ACPT_BUT | – | – | – | – | DROPPED | not displayed button - function CD50_ACPT_MFST |
| 134 | ITEM | VSSL_MFSTS.VSSL_ARBC_NAME | PAGE_ITEM | P2110_VSSL_ARBC_NAME | 2110 | – | MAPPED | spec section 4.1 |
| 135 | ITEM | VSSL_MFSTS.ARRVL_DT | PAGE_ITEM | P2110_ARRVL_DT | 2110 | – | MAPPED | spec section 4.1 |
| 136 | ITEM | VSSL_MFSTS.UNLD_DT | PAGE_ITEM | P2110_UNLD_DT | 2110 | – | MAPPED | spec section 4.1 |
| 137 | ITEM | VSSL_MFSTS.CNTNRS_LOV | – | – | – | – | DROPPED | not displayed button (CALL_CNTNRS_LOV) - function CD40_DSP_MFST_CNTNRS |
| 138 | ITEM | VSSL_MFSTS.BL_LOV | – | – | – | – | DROPPED | not displayed button (CALL_BLS_LOV) - function CD45_DSP_MFST_BLS |
| 139 | ITEM | VSSL_MFSTS.DPTR_DT | PAGE_ITEM | P2110_DPTR_DT | 2110 | – | MAPPED | spec section 4.1 |
| 140 | ITEM | VSSL_MFSTS.UNLD_TIME | PAGE_ITEM | P2110_UNLD_TIME | 2110 | – | MAPPED | spec section 4.1 |
| 141 | ITEM | VSSL_MFSTS.VYG_NBR | PAGE_ITEM | P2110_VYG_NBR | 2110 | – | MAPPED | spec section 4.1 |
| 142 | ITEM | VSSL_MFSTS.TOT_PSNGRS | PAGE_ITEM | P2110_TOT_PSNGRS | 2110 | – | MAPPED | spec section 4.1 |
| 143 | ITEM | VSSL_MFSTS.MFST_RMRKS | PAGE_ITEM | P2110_MFST_RMRKS | 2110 | – | MAPPED | spec section 4.1 |
| 144 | ITEM | VSSL_MFSTS.SHP_SHIP_STATUS | – | – | – | – | DROPPED | not displayed; SHIP_CD_VALIDATION reads SHIPS |
| 145 | ITEM | VSSL_MFSTS.TRANSMISSION_LOC | PAGE_ITEM | P2110_TRANSMISSION_LOC | 2110 | – | MAPPED | spec section 4.1 |
| 146 | ITEM | VSSL_MFSTS.EDI_ACCOUNT_ID | PAGE_ITEM | P2110_EDI_ACCOUNT_ID | 2110 | – | MAPPED | spec section 4.1 |
| 147 | ITEM | VSSL_MFSTS.EDI_DOC_REF_NBR | PAGE_ITEM | P2110_EDI_DOC_REF_NBR | 2110 | – | MAPPED | spec section 4.1 |
| 148 | ITEM | VSSL_MFSTS.EDI_STA_CD | PAGE_ITEM | P2110_EDI_STA_CD | 2110 | – | MAPPED | spec section 4.1 |
| 149 | ITEM | VSSL_MFSTS.DEST_PORT_CD | PAGE_ITEM | P2110_DEST_PORT_CD | 2110 | – | MAPPED | spec section 4.1 |
| 150 | ITEM | MFST_FRAMES.EDI_STA_CD | IG_COLUMN | MFST_FRAMES.EDI_STA_CD | 2110 | – | MAPPED | spec section 4.2 |
| 151 | ITEM | MFST_FRAMES.EDI_STA_CD2 | – | – | – | – | DROPPED | LOV button of a hidden item |
| 152 | ITEM | MFST_FRAMES.SHPG_AGNT_NBR | IG_COLUMN | MFST_FRAMES.SHPG_AGNT_NBR | 2110 | – | MAPPED | spec section 4.2 |
| 153 | ITEM | MFST_FRAMES.SHPG_AGNT_NBR2 | – | – | – | – | DROPPED | Popup LOV button |
| 154 | ITEM | MFST_FRAMES.AGNT_ARBC_NAME | IG_COLUMN | MFST_FRAMES.AGNT_ARBC_NAME | 2110 | – | MAPPED | spec section 4.2 |
| 155 | ITEM | MFST_FRAMES.AGNT_TOT_BLS | IG_COLUMN | MFST_FRAMES.AGNT_TOT_BLS | 2110 | – | MAPPED | spec section 4.2 |
| 156 | ITEM | MFST_FRAMES.EXCESS_BLS | IG_COLUMN | MFST_FRAMES.EXCESS_BLS | 2110 | – | MAPPED | spec section 4.2 |
| 157 | ITEM | MFST_FRAMES.SHORTAGE_BLS | IG_COLUMN | MFST_FRAMES.SHORTAGE_BLS | 2110 | – | MAPPED | spec section 4.2 |
| 158 | ITEM | MFST_FRAMES.ACTL_RGSTRD_BLS | IG_COLUMN | MFST_FRAMES.ACTL_RGSTRD_BLS | 2110 | – | MAPPED | spec section 4.2 |
| 159 | ITEM | MFST_FRAMES.AGNT_TOT_CNTNRS | IG_COLUMN | MFST_FRAMES.AGNT_TOT_CNTNRS | 2110 | – | MAPPED | spec section 4.2 |
| 160 | ITEM | MFST_FRAMES.ACTL_RGSTRD_CNTNRS | IG_COLUMN | MFST_FRAMES.ACTL_RGSTRD_CNTNRS | 2110 | – | MAPPED | spec section 4.2 |
| 161 | ITEM | MFST_FRAMES.AGNT_TOT_LDPRMTS | IG_COLUMN | MFST_FRAMES.AGNT_TOT_LDPRMTS | 2110 | – | MAPPED | spec section 4.2 |
| 162 | ITEM | MFST_FRAMES.PORT_CD | IG_COLUMN | MFST_FRAMES.PORT_CD | 2110 | – | MAPPED | spec section 4.2 |
| 163 | ITEM | MFST_FRAMES.MFST_NBR | IG_COLUMN | MFST_FRAMES.MFST_NBR | 2110 | – | MAPPED | spec section 4.2 |
| 164 | ITEM | MFST_FRAMES.MFST_DT | IG_COLUMN | MFST_FRAMES.MFST_DT | 2110 | – | MAPPED | spec section 4.2 |
| 165 | ITEM | MFST_FRAMES.MFST_TYPE | IG_COLUMN | MFST_FRAMES.MFST_TYPE | 2110 | – | MAPPED | spec section 4.2 |
| 166 | ITEM | VSSL_PSNGR_STATS.PORT_CD | IG_COLUMN | VSSL_PSNGR_STATS.PORT_CD | 2110 | – | MAPPED | spec section 4.2 |
| 167 | ITEM | VSSL_PSNGR_STATS.MFST_TYPE | IG_COLUMN | VSSL_PSNGR_STATS.MFST_TYPE | 2110 | – | MAPPED | spec section 4.2 |
| 168 | ITEM | VSSL_PSNGR_STATS.MFST_NBR | IG_COLUMN | VSSL_PSNGR_STATS.MFST_NBR | 2110 | – | MAPPED | spec section 4.2 |
| 169 | ITEM | VSSL_PSNGR_STATS.MFST_DT | IG_COLUMN | VSSL_PSNGR_STATS.MFST_DT | 2110 | – | MAPPED | spec section 4.2 |
| 170 | ITEM | VSSL_PSNGR_STATS.STAT_SEQ | IG_COLUMN | VSSL_PSNGR_STATS.STAT_SEQ | 2110 | – | MAPPED | spec section 4.2 |
| 171 | ITEM | VSSL_PSNGR_STATS.CTRY_CD | IG_COLUMN | VSSL_PSNGR_STATS.CTRY_CD | 2110 | – | MAPPED | spec section 4.2 |
| 172 | ITEM | VSSL_PSNGR_STATS.CTRY_CD2 | – | – | – | – | DROPPED | Popup LOV button |
| 173 | ITEM | VSSL_PSNGR_STATS.CRTY_ARBC_NAME | IG_COLUMN | VSSL_PSNGR_STATS.CRTY_ARBC_NAME | 2110 | – | MAPPED | spec section 4.2 |
| 174 | ITEM | VSSL_PSNGR_STATS.VISA_TYPE_CD | IG_COLUMN | VSSL_PSNGR_STATS.VISA_TYPE_CD | 2110 | – | MAPPED | spec section 4.2 |
| 175 | ITEM | VSSL_PSNGR_STATS.PSNGRS_COUNT | IG_COLUMN | VSSL_PSNGR_STATS.PSNGRS_COUNT | 2110 | – | MAPPED | spec section 4.2 |
| 176 | ITEM | MFST_ROUTES.L_CTRY_CTRY_STATUS | – | – | – | – | DROPPED | not displayed look-up value |
| 177 | ITEM | MFST_ROUTES.PORT_CD | IG_COLUMN | MFST_ROUTES.PORT_CD | 2110 | – | MAPPED | spec section 4.2 |
| 178 | ITEM | MFST_ROUTES.MFST_NBR | IG_COLUMN | MFST_ROUTES.MFST_NBR | 2110 | – | MAPPED | spec section 4.2 |
| 179 | ITEM | MFST_ROUTES.MFST_DT | IG_COLUMN | MFST_ROUTES.MFST_DT | 2110 | – | MAPPED | spec section 4.2 |
| 180 | ITEM | MFST_ROUTES.ORDER_SEQ | IG_COLUMN | MFST_ROUTES.ORDER_SEQ | 2110 | – | MAPPED | spec section 4.2 |
| 181 | ITEM | MFST_ROUTES.CTRY_CD | IG_COLUMN | MFST_ROUTES.CTRY_CD | 2110 | – | MAPPED | spec section 4.2 |
| 182 | ITEM | MFST_ROUTES.CTRY_CD2 | – | – | – | – | DROPPED | Popup LOV button |
| 183 | ITEM | MFST_ROUTES.CRTY_ARBC_NAME | IG_COLUMN | MFST_ROUTES.CRTY_ARBC_NAME | 2110 | – | MAPPED | spec section 4.2 |
| 184 | ITEM | MFST_ROUTES.FRGN_PORT_CD | IG_COLUMN | MFST_ROUTES.FRGN_PORT_CD | 2110 | – | MAPPED | spec section 4.2 |
| 185 | ITEM | MFST_ROUTES.FP_LOV_BUT | – | – | – | – | DROPPED | Popup LOV button |
| 186 | ITEM | MFST_ROUTES.FP_PORT_ENG_NAME | IG_COLUMN | MFST_ROUTES.FP_PORT_ENG_NAME | 2110 | – | MAPPED | spec section 4.2 |
| 187 | ITEM | MFST_ROUTES.PORT_TYPE_CD | – | – | – | – | DROPPED | always 1 (WHEN-CREATE-RECORD / PRE-INSERT): MFST_ROUTES_SAVE_ROW inserts 1 |
| 188 | ITEM | MFST_ROUTES.PORT_TYPE_CD2 | – | – | – | – | DROPPED | LOV button of a hidden item |
| 189 | ITEM | MFST_ROUTES.FRGN_PORT_RMRKS | IG_COLUMN | MFST_ROUTES.FRGN_PORT_RMRKS | 2110 | – | MAPPED | spec section 4.2 |
| 190 | ITEM | MFST_ROUTES.MFST_TYPE | IG_COLUMN | MFST_ROUTES.MFST_TYPE | 2110 | – | MAPPED | spec section 4.2 |
| 191 | ITEM | MFST_ROUTES.ROUTE_ISN | IG_COLUMN | MFST_ROUTES.ROUTE_ISN | 2110 | – | MAPPED | spec section 4.2 |
| 192 | ITEM | MFST_PCS.PORT_CD | IG_COLUMN | MFST_PCS.PORT_CD | 2110 | – | MAPPED | spec section 4.2 |
| 193 | ITEM | MFST_PCS.MFST_TYPE | IG_COLUMN | MFST_PCS.MFST_TYPE | 2110 | – | MAPPED | spec section 4.2 |
| 194 | ITEM | MFST_PCS.MFST_NBR | IG_COLUMN | MFST_PCS.MFST_NBR | 2110 | – | MAPPED | spec section 4.2 |
| 195 | ITEM | MFST_PCS.MFST_DT | IG_COLUMN | MFST_PCS.MFST_DT | 2110 | – | MAPPED | spec section 4.2 |
| 196 | ITEM | MFST_PCS.PORT_CNTRCTR_CD | IG_COLUMN | MFST_PCS.PORT_CNTRCTR_CD | 2110 | – | MAPPED | spec section 4.2 |
| 197 | ITEM | MFST_PCS.PORT_CNTRCTR_CD2 | – | – | – | – | DROPPED | Popup LOV button |
| 198 | ITEM | MFST_PCS.L_PC_PORT_CNTRCTR_ANAME | IG_COLUMN | MFST_PCS.L_PC_PORT_CNTRCTR_ANAME | 2110 | – | MAPPED | spec section 4.2 |
| 199 | ITEM | MFST_PCS.PC_RMRKS | IG_COLUMN | MFST_PCS.PC_RMRKS | 2110 | – | MAPPED | spec section 4.2 |
| 200 | ITEM | CG$CTRL.CG$PAGE_1_LIST | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 201 | ITEM | CG$CTRL.CG$WINDOWCGSO$WINDOW_1_PAGE | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 202 | ITEM | CG$CTRL.CG$LAST_CANVAS | – | – | – | – | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 203 | TRIGGER | FORM.KEY-EDIT | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 204 | TRIGGER | FORM.KEY-DUPREC | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 205 | TRIGGER | FORM.PRE-FORM | – | – | – | – | DROPPED | version globals, NLS date format (activity keys keep the format), help path, KEY_CONTROL role rights |
| 206 | TRIGGER | FORM.WHEN-NEW-FORM-INSTANCE | PROCESS | WHEN-NEW-FORM-INSTANCE / LABELS | 2110 | SPSS2110.WHEN_NEW_FORM_INSTANCE | MAPPED | settings, agent check 18-70, visibility as server-side conditions, prompts |
| 207 | TRIGGER | FORM.WHEN-WINDOW-ACTIVATED | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 208 | TRIGGER | FORM.KEY-ENTQRY | PAGE | SPSS2110_SEARCH | 211001 | – | MAPPED | page 0 SEARCH |
| 209 | TRIGGER | FORM.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 210 | TRIGGER | FORM.ON-MESSAGE | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 211 | TRIGGER | FORM.KEY-CLRBLK | BUTTON | CLEAR (page 0 toolbar) | 0 | – | MAPPED | clear_block |
| 212 | TRIGGER | FORM.KEY-DELREC | PROCESS | PRE-DELETE | 2110 | SPSS2110.PRE_DELETE | MAPPED | manifests are never deleted |
| 213 | TRIGGER | FORM.KEY-F5 | PROCESS | Process form + grid DML processes | 2110 | – | MAPPED | COMMIT -> page 0 SAVE |
| 214 | TRIGGER | FORM.KEY-F4 | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 215 | TRIGGER | FORM.KEY-NXTREC | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 216 | TRIGGER | FORM.KEY-PRVREC | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 217 | TRIGGER | FORM.KEY-DOWN | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 218 | TRIGGER | FORM.KEY-UP | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 219 | TRIGGER | FORM.KEY-SCRUP | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 220 | TRIGGER | FORM.KEY-SCRDOWN | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 221 | TRIGGER | FORM.KEY-PRINT | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 222 | TRIGGER | FORM.KEY-EXIT | BUTTON | BACK (page 0 toolbar) | 0 | – | MAPPED | exit |
| 223 | TRIGGER | FORM.WHEN-MOUSE-DOWN | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 224 | TRIGGER | FORM.KEY-EXEQRY | PAGE | SPSS2110_SEARCH | 211001 | – | MAPPED | search grid |
| 225 | TRIGGER | FORM.KEY-F9 | REGION | FUNCS (page 0) | 0 | SPSS2110.EXEC_FUNS | MAPPED | functions menu |
| 226 | TRIGGER | FORM.WHEN-TIMER-EXPIRED | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 227 | TRIGGER | FORM.KEY-HELP | – | – | – | – | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 228 | TRIGGER | FORM.WHEN-NEW-BLOCK-INSTANCE | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 229 | TRIGGER | FORM.ON-CLEAR-DETAILS | REGION | grid SQL on the master items | 2110 | – | MAPPED | master-detail coordination |
| 230 | TRIGGER | FORM.ON-POPULATE-DETAILS | REGION | grid SQL on the master items | 2110 | – | MAPPED | master-detail coordination |
| 231 | TRIGGER | FORM.KEY-CQUERY | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 232 | TRIGGER | FORM.KEY-CLRREC | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 233 | TRIGGER | FORM.KEY-NXTKEY | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 234 | TRIGGER | FORM.KEY-MENU | – | – | – | – | DROPPED | OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation) |
| 235 | TRIGGER | FORM.KEY-CLRFRM | BUTTON | CLEAR (page 0 toolbar) | 0 | – | MAPPED | clear_form |
| 236 | TRIGGER | FORM.WHEN-TAB-PAGE-CHANGED | REGION | CG_M_TAB_1 (Tabs Container) | 2110 | – | MAPPED | tab handling |
| 237 | TRIGGER | FORM.POST-DATABASE-COMMIT | PROCESS | POST-QUERY (after the redirect) | 2110 | SPSS2110.POST_QUERY | MAPPED | EDI_STA_CD read again: the branch reloads the page |
| 238 | TRIGGER | LSIDE.FN1.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 239 | TRIGGER | LSIDE.FN1.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 240 | TRIGGER | LSIDE.FN1.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 241 | TRIGGER | LSIDE.FN50.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 242 | TRIGGER | LSIDE.FN50.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 243 | TRIGGER | LSIDE.FN50.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 244 | TRIGGER | LSIDE.FN2.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 245 | TRIGGER | LSIDE.FN2.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 246 | TRIGGER | LSIDE.FN2.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 247 | TRIGGER | LSIDE.FN49.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 248 | TRIGGER | LSIDE.FN49.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 249 | TRIGGER | LSIDE.FN49.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 250 | TRIGGER | LSIDE.FN3.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 251 | TRIGGER | LSIDE.FN3.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 252 | TRIGGER | LSIDE.FN3.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 253 | TRIGGER | LSIDE.FN48.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 254 | TRIGGER | LSIDE.FN48.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 255 | TRIGGER | LSIDE.FN48.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 256 | TRIGGER | LSIDE.FN4.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 257 | TRIGGER | LSIDE.FN4.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 258 | TRIGGER | LSIDE.FN4.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 259 | TRIGGER | LSIDE.FN47.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 260 | TRIGGER | LSIDE.FN47.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 261 | TRIGGER | LSIDE.FN47.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 262 | TRIGGER | LSIDE.FN5.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 263 | TRIGGER | LSIDE.FN5.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 264 | TRIGGER | LSIDE.FN5.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 265 | TRIGGER | LSIDE.FN46.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 266 | TRIGGER | LSIDE.FN46.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 267 | TRIGGER | LSIDE.FN46.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 268 | TRIGGER | LSIDE.FN6.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 269 | TRIGGER | LSIDE.FN6.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 270 | TRIGGER | LSIDE.FN6.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 271 | TRIGGER | LSIDE.FN45.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 272 | TRIGGER | LSIDE.FN45.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 273 | TRIGGER | LSIDE.FN45.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 274 | TRIGGER | LSIDE.FN7.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 275 | TRIGGER | LSIDE.FN7.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 276 | TRIGGER | LSIDE.FN7.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 277 | TRIGGER | LSIDE.FN44.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 278 | TRIGGER | LSIDE.FN44.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 279 | TRIGGER | LSIDE.FN44.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 280 | TRIGGER | LSIDE.FN8.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 281 | TRIGGER | LSIDE.FN8.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 282 | TRIGGER | LSIDE.FN8.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 283 | TRIGGER | LSIDE.FN43.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 284 | TRIGGER | LSIDE.FN43.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 285 | TRIGGER | LSIDE.FN43.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 286 | TRIGGER | LSIDE.FN9.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 287 | TRIGGER | LSIDE.FN9.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 288 | TRIGGER | LSIDE.FN9.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 289 | TRIGGER | LSIDE.FN42.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 290 | TRIGGER | LSIDE.FN42.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 291 | TRIGGER | LSIDE.FN42.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 292 | TRIGGER | LSIDE.FN10.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 293 | TRIGGER | LSIDE.FN10.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 294 | TRIGGER | LSIDE.FN10.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 295 | TRIGGER | LSIDE.FN41.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 296 | TRIGGER | LSIDE.FN41.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 297 | TRIGGER | LSIDE.FN41.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 298 | TRIGGER | LSIDE.FN11.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 299 | TRIGGER | LSIDE.FN11.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 300 | TRIGGER | LSIDE.FN11.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 301 | TRIGGER | LSIDE.FN40.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 302 | TRIGGER | LSIDE.FN40.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 303 | TRIGGER | LSIDE.FN40.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 304 | TRIGGER | LSIDE.FN12.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 305 | TRIGGER | LSIDE.FN12.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 306 | TRIGGER | LSIDE.FN12.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 307 | TRIGGER | LSIDE.FN39.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 308 | TRIGGER | LSIDE.FN39.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 309 | TRIGGER | LSIDE.FN39.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 310 | TRIGGER | LSIDE.FN13.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 311 | TRIGGER | LSIDE.FN13.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 312 | TRIGGER | LSIDE.FN13.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 313 | TRIGGER | LSIDE.FN38.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 314 | TRIGGER | LSIDE.FN38.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 315 | TRIGGER | LSIDE.FN38.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 316 | TRIGGER | LSIDE.FN14.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 317 | TRIGGER | LSIDE.FN14.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 318 | TRIGGER | LSIDE.FN14.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 319 | TRIGGER | LSIDE.FN37.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 320 | TRIGGER | LSIDE.FN37.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 321 | TRIGGER | LSIDE.FN37.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 322 | TRIGGER | LSIDE.FN15.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 323 | TRIGGER | LSIDE.FN15.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 324 | TRIGGER | LSIDE.FN15.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 325 | TRIGGER | LSIDE.FN36.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 326 | TRIGGER | LSIDE.FN36.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 327 | TRIGGER | LSIDE.FN36.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 328 | TRIGGER | LSIDE.FN16.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 329 | TRIGGER | LSIDE.FN16.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 330 | TRIGGER | LSIDE.FN16.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 331 | TRIGGER | LSIDE.FN17.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 332 | TRIGGER | LSIDE.FN17.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 333 | TRIGGER | LSIDE.FN17.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 334 | TRIGGER | LSIDE.FN34.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 335 | TRIGGER | LSIDE.FN34.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 336 | TRIGGER | LSIDE.FN34.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 337 | TRIGGER | LSIDE.FN35.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 338 | TRIGGER | LSIDE.FN35.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 339 | TRIGGER | LSIDE.FN35.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 340 | TRIGGER | LSIDE.FN18.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 341 | TRIGGER | LSIDE.FN18.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 342 | TRIGGER | LSIDE.FN18.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 343 | TRIGGER | LSIDE.FN33.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 344 | TRIGGER | LSIDE.FN33.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 345 | TRIGGER | LSIDE.FN33.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 346 | TRIGGER | LSIDE.FN19.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 347 | TRIGGER | LSIDE.FN19.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 348 | TRIGGER | LSIDE.FN19.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 349 | TRIGGER | LSIDE.FN32.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 350 | TRIGGER | LSIDE.FN32.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 351 | TRIGGER | LSIDE.FN32.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 352 | TRIGGER | LSIDE.FN20.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 353 | TRIGGER | LSIDE.FN20.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 354 | TRIGGER | LSIDE.FN20.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 355 | TRIGGER | LSIDE.FN31.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 356 | TRIGGER | LSIDE.FN31.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 357 | TRIGGER | LSIDE.FN31.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 358 | TRIGGER | LSIDE.FN21.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 359 | TRIGGER | LSIDE.FN21.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 360 | TRIGGER | LSIDE.FN21.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 361 | TRIGGER | LSIDE.FN30.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 362 | TRIGGER | LSIDE.FN30.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 363 | TRIGGER | LSIDE.FN30.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 364 | TRIGGER | LSIDE.FN22.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 365 | TRIGGER | LSIDE.FN22.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 366 | TRIGGER | LSIDE.FN22.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 367 | TRIGGER | LSIDE.FN29.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 368 | TRIGGER | LSIDE.FN29.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 369 | TRIGGER | LSIDE.FN29.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 370 | TRIGGER | LSIDE.FN23.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 371 | TRIGGER | LSIDE.FN23.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 372 | TRIGGER | LSIDE.FN23.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 373 | TRIGGER | LSIDE.FN28.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 374 | TRIGGER | LSIDE.FN28.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 375 | TRIGGER | LSIDE.FN28.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 376 | TRIGGER | LSIDE.FN24.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 377 | TRIGGER | LSIDE.FN24.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 378 | TRIGGER | LSIDE.FN24.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 379 | TRIGGER | LSIDE.FN27.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 380 | TRIGGER | LSIDE.FN27.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 381 | TRIGGER | LSIDE.FN27.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 382 | TRIGGER | LSIDE.FN25.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 383 | TRIGGER | LSIDE.FN25.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 384 | TRIGGER | LSIDE.FN25.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 385 | TRIGGER | LSIDE.FN26.WHEN-MOUSE-ENTER | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 386 | TRIGGER | LSIDE.FN26.WHEN-MOUSE-LEAVE | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 387 | TRIGGER | LSIDE.FN26.WHEN-MOUSE-CLICK | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 388 | TRIGGER | EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 389 | TRIGGER | TITLE.CGSO$CHAR_ARB_ED.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 390 | TRIGGER | TITLE.CGSO$CHAR_ARB_DO_ENB_Y.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 391 | TRIGGER | TITLE.CGSO$CHAR_ARB_MLINE.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 392 | TRIGGER | TITLE.CGSO$CHAR_ARB.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 393 | TRIGGER | TITLE.CGSO$CHAR_ARB_DO.KEY-LISTVAL | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 394 | TRIGGER | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 395 | TRIGGER | TOOLBAR.KEY-DOWN | – | – | – | – | DROPPED | OLB frame block trigger (toolbar keys) |
| 396 | TRIGGER | TOOLBAR.KEY-UP | – | – | – | – | DROPPED | OLB frame block trigger (toolbar keys) |
| 397 | TRIGGER | TOOLBAR.KEY-NEXT-ITEM | – | – | – | – | DROPPED | OLB frame block trigger (toolbar keys) |
| 398 | TRIGGER | TOOLBAR.SAVE.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 399 | TRIGGER | TOOLBAR.CLEAR_ALL.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 400 | TRIGGER | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 401 | TRIGGER | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 402 | TRIGGER | TOOLBAR.ENTER.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 403 | TRIGGER | TOOLBAR.EXECUTE.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 404 | TRIGGER | TOOLBAR.REMOVE.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 405 | TRIGGER | TOOLBAR.LIST_VALUE.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 406 | TRIGGER | TOOLBAR.HELP.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 407 | TRIGGER | TOOLBAR.LAST_REC.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 408 | TRIGGER | TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 409 | TRIGGER | TOOLBAR.FIRST_REC.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 410 | TRIGGER | TOOLBAR.PAGE_UP.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 411 | TRIGGER | TOOLBAR.PAGE_DOWN.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 412 | TRIGGER | TOOLBAR.FUN_BUT.WHEN-MOUSE-UP | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 413 | TRIGGER | TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – | – | DROPPED | OLB frame item trigger (mouse / toolbar / function buttons) |
| 414 | TRIGGER | VSSL_MFSTS.ON-ERROR | MESSAGE | SVM_PK, VM_UK, VM_ARVL_UK | – | – | MAPPED | CGTE$CHECK_CONSTRAINT_VIO texts |
| 415 | TRIGGER | VSSL_MFSTS.POST-QUERY | PROCESS | POST-QUERY | 2110 | SPSS2110.POST_QUERY | MAPPED | look-ups, TRANSMISSION_LOC, EDI_STA_CD |
| 416 | TRIGGER | VSSL_MFSTS.PRE-QUERY | PROCESS | EXECUTE-QUERY | 2110 | SPSS2110.PRE_QUERY | MAPPED | CGFK$DEFAULT_WHERE QBE -> search page |
| 417 | TRIGGER | VSSL_MFSTS.KEY-HELP | – | – | – | – | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 418 | TRIGGER | VSSL_MFSTS.POST-UPDATE | PROCESS | POST-UPDATE | 2110 | SPSS2110.POST_UPDATE | MAPPED |  |
| 419 | TRIGGER | VSSL_MFSTS.PRE-DELETE | PROCESS | PRE-DELETE | 2110 | SPSS2110.PRE_DELETE | MAPPED | always refused |
| 420 | TRIGGER | VSSL_MFSTS.PRE-INSERT | PROCESS | PRE-INSERT | 2110 | SPSS2110.PRE_INSERT | MAPPED | MFST_PCS check moved to the stage functions (user decision) |
| 421 | TRIGGER | VSSL_MFSTS.PRE-UPDATE | PROCESS | PRE-UPDATE | 2110 | SPSS2110.PRE_UPDATE | MAPPED |  |
| 422 | TRIGGER | VSSL_MFSTS.WHEN-CREATE-RECORD | PROCESS | WHEN-CREATE-RECORD | 2110 | SPSS2110.WHEN_CREATE_RECORD | MAPPED | SET_DFLTS |
| 423 | TRIGGER | VSSL_MFSTS.WHEN-NEW-BLOCK-INSTANCE | – | – | – | – | DROPPED | GO_ITEM and global resets (no globals in APEX) |
| 424 | TRIGGER | VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE | PROCESS | WHEN-NEW-RECORD-INSTANCE / ADJ_FUNS | 2110 | SPSS2110.HEADER_IS_LOCKED | MAPPED | query-only rules, CHOSEN_FUN item rules (ITEM_IS_READ_ONLY), ADJ_FUNS |
| 425 | TRIGGER | VSSL_MFSTS.PORT_CD.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 426 | TRIGGER | VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM | VALIDATION | PORT_CD VALIDATION + DA PORT_CD WHEN-VALIDATE-ITEM | 2110 | SPSS2110.PORT_CD_VALIDATION | MAPPED | UK warnings -> constraints VM_UK / VM_ARVL_UK |
| 427 | TRIGGER | VSSL_MFSTS.PORT_CD2.WHEN-BUTTON-PRESSED | LOV | LOV_SD_PORTS (Popup LOV) | 2110 | – | MAPPED |  |
| 428 | TRIGGER | VSSL_MFSTS.PORT_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 429 | TRIGGER | VSSL_MFSTS.MFST_TYPE.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 430 | TRIGGER | VSSL_MFSTS.MFST_NBR.KEY-LISTVAL | LOV | SPSS2110_MANIFEST_NUMBERS (Popup LOV of P2110_MFST_NBR) | 2110 | – | MAPPED | CALL_MFSTS_LOV -> Popup LOV, :GLOBAL.MFST_DT = Additional Output (review 2026-12-03) |
| 431 | TRIGGER | VSSL_MFSTS.MFST_NBR.WHEN-VALIDATE-ITEM | PROCESS | PRE-INSERT (AGNT_EXPRT_DISBLE_DT) | 2110 | SPSS2110.PRE_INSERT | MAPPED | EDI-only date check for agents moved to the insert |
| 432 | TRIGGER | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM | DA | MFST_NBR KEY-NEXT-ITEM | 2110 | SPSS2110.PRE_QUERY | MAPPED | chosen manifest (change of the Additional Output MFST_DT) -> Submit EXECUTE_QUERY; no manual entry: a typed number opens the list (COUNT = 0 / > 1 cases gone) |
| 433 | TRIGGER | VSSL_MFSTS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED | LOV | SPSS2110_MANIFEST_NUMBERS (Popup LOV of P2110_MFST_NBR) | 2110 | – | MAPPED | CALL_MFSTS_LOV |
| 434 | TRIGGER | VSSL_MFSTS.MFST_YEAR.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 435 | TRIGGER | VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM | VALIDATION | MFST_DT VALIDATION + DA MFST_DT WHEN-VALIDATE-ITEM | 2110 | SPSS2110.MFST_DT_VALIDATION | MAPPED | 18-90 |
| 436 | TRIGGER | VSSL_MFSTS.MFST_DT.POST-CHANGE | DA | MFST_DT WHEN-VALIDATE-ITEM | 2110 | SPSS2110.MFST_DT_WHEN_VALIDATE_ITEM | MAPPED | MFST_G_DT |
| 437 | TRIGGER | VSSL_MFSTS.MFST_DT.WHEN-NEW-ITEM-INSTANCE | PROCESS | EXECUTE-QUERY | 2110 | SPSS2110.PRE_QUERY | MAPPED | Exec_Query_Now |
| 438 | TRIGGER | VSSL_MFSTS.MFST_G_DT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | NULL; |
| 439 | TRIGGER | VSSL_MFSTS.MFST_G_DT.POST-CHANGE | – | – | – | – | DROPPED | MFST_G_DT is display only in APEX (computed from MFST_DT) |
| 440 | TRIGGER | VSSL_MFSTS.SHPG_AGNT_NBR.KEY-LISTVAL | LOV | LOV_SHPG_AGNTS (Popup LOV) | 2110 | – | MAPPED | CALL_AGNTS_LOV |
| 441 | TRIGGER | VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM | VALIDATION | SHPG_AGNT_NBR VALIDATION + DA SHPG_AGNT_NBR WHEN-VALIDATE-ITEM | 2110 | SPSS2110.SHPG_AGNT_NBR_VALIDATION | MAPPED |  |
| 442 | TRIGGER | VSSL_MFSTS.SHPG_AGNT_NBR.KEY-NEXT-ITEM | VALIDATION | SHPG_AGNT_NBR VALIDATION + DA SHPG_AGNT_NBR WHEN-VALIDATE-ITEM | 2110 | SPSS2110.SHPG_AGNT_NBR_VALIDATION | MAPPED | CHK_AGNT_IS_ACTV |
| 443 | TRIGGER | VSSL_MFSTS.SHPG_AGNT_NBR2.WHEN-BUTTON-PRESSED | LOV | LOV_SHPG_AGNTS (Popup LOV) | 2110 | – | MAPPED |  |
| 444 | TRIGGER | VSSL_MFSTS.AGNT_ARBC_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 445 | TRIGGER | VSSL_MFSTS.MFST_STG_CD.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 446 | TRIGGER | VSSL_MFSTS.SHP_VSSL_STD_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 447 | TRIGGER | VSSL_MFSTS.SHIP_CD.KEY-LISTVAL | LOV | LOV_SHIPS (Popup LOV) | 2110 | – | MAPPED | CALL_SHIPS_LOV |
| 448 | TRIGGER | VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM | VALIDATION | SHIP_CD VALIDATION + DA SHIP_CD WHEN-VALIDATE-ITEM | 2110 | SPSS2110.SHIP_CD_VALIDATION | MAPPED | DSP_SHIP_DATA -> SHIP_CD_WHEN_VALIDATE_ITEM |
| 449 | TRIGGER | VSSL_MFSTS.SHIP_CD.KEY-NEXT-ITEM | – | – | – | – | DROPPED | navigation |
| 450 | TRIGGER | VSSL_MFSTS.SHIPS_LOV_BUT.WHEN-BUTTON-PRESSED | LOV | LOV_SHIPS (Popup LOV) | 2110 | – | MAPPED |  |
| 451 | TRIGGER | VSSL_MFSTS.VSSL_ARBC_NAME2.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 452 | TRIGGER | VSSL_MFSTS.SHP_VSSL_ENG_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 453 | TRIGGER | VSSL_MFSTS.AGNT_MFST_NBR.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 454 | TRIGGER | VSSL_MFSTS.AGNT_MFST_NBR.WHEN-NEW-ITEM-INSTANCE | – | – | – | – | DROPPED | copies MFST_NBR / MFST_DT of a new record, which are still empty |
| 455 | TRIGGER | VSSL_MFSTS.AGNT_MFST_DT.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | NULL; |
| 456 | TRIGGER | VSSL_MFSTS.AGNT_MFST_DT.KEY-LISTVAL | PAGE_ITEM | P2110_AGNT_MFST_DT (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 457 | TRIGGER | VSSL_MFSTS.AGNT_MFST_DT.KEY-F4 | PAGE_ITEM | P2110_AGNT_MFST_DT (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 458 | TRIGGER | VSSL_MFSTS.CAPTAIN_ARBC_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 459 | TRIGGER | VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 460 | TRIGGER | VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 461 | TRIGGER | VSSL_MFSTS.CAPTAIN_ENG_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 462 | TRIGGER | VSSL_MFSTS.TON_LABEL.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 463 | TRIGGER | VSSL_MFSTS.TANKER_GROSS_WT.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 464 | TRIGGER | VSSL_MFSTS.TANKER_GROSS_WT.WHEN-VALIDATE-ITEM | VALIDATION | TANKER_GROSS_WT VALIDATION + DA TANKER_GROSS_WT WHEN-VALIDATE-ITEM | 2110 | SPSS2110.TANKER_GROSS_WT_VALIDATION | MAPPED | 18-135 |
| 465 | TRIGGER | VSSL_MFSTS.LABEL_G_TON.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 466 | TRIGGER | VSSL_MFSTS.TANKER_NET_WT.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 467 | TRIGGER | VSSL_MFSTS.TANKER_NET_WT.KEY-NEXT-ITEM | – | – | – | – | DROPPED | navigation |
| 468 | TRIGGER | VSSL_MFSTS.TANKER_NET_WT.WHEN-VALIDATE-ITEM | VALIDATION | TANKER_NET_WT VALIDATION + DA TANKER_NET_WT WHEN-VALIDATE-ITEM | 2110 | SPSS2110.TANKER_NET_WT_VALIDATION | MAPPED | 18-140 / 18-145 |
| 469 | TRIGGER | VSSL_MFSTS.SHP_NTLY_CTRY_CD.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 470 | TRIGGER | VSSL_MFSTS.CRTY_ARBC_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 471 | TRIGGER | VSSL_MFSTS.TRNFR_SRCE_PORT_CD.KEY-LISTVAL | LOV | LOV_SD_PORTS (Popup LOV) | 2110 | – | MAPPED | LOV form PORTS_LOV |
| 472 | TRIGGER | VSSL_MFSTS.TRNFR_SRCE_PORT_CD.WHEN-VALIDATE-ITEM | VALIDATION | TRNFR_SRCE_PORT_CD VALIDATION + DA TRNFR_SRCE_PORT_CD WHEN-VALIDATE-ITEM | 2110 | SPSS2110.TRNFR_SRCE_PORT_CD_VALIDATION | MAPPED | 18-110 |
| 473 | TRIGGER | VSSL_MFSTS.TRNFR_SRCE_PORT_CD2.WHEN-BUTTON-PRESSED | LOV | LOV_SD_PORTS (Popup LOV) | 2110 | – | MAPPED |  |
| 474 | TRIGGER | VSSL_MFSTS.TRNFR_PORT_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 475 | TRIGGER | VSSL_MFSTS.SHIPS_BUT.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | OPEN_SHIPS_FRM of a button that is not displayed (no canvas); the ships form SPSS1100 is page 1100 of the menu |
| 476 | TRIGGER | VSSL_MFSTS.OPEN_BLS.WHEN-BUTTON-PRESSED | DA | CD20_OPEN_DTLS_FRM EXECUTE-FUNCTION | 2110 | SPSS2110.CALL_FUNCTION | MAPPED | not displayed button = function CD20 (OPEN_MFST_DTLS_FRM) |
| 477 | TRIGGER | VSSL_MFSTS.T2AGNT.WHEN-BUTTON-PRESSED | DA | CD5_TRNFR2AGNT EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | not displayed button |
| 478 | TRIGGER | VSSL_MFSTS.T2CUSTM.WHEN-BUTTON-PRESSED | DA | CD10_TRNFR2REVIEW EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | idem |
| 479 | TRIGGER | VSSL_MFSTS.BAK2AGNT.WHEN-BUTTON-PRESSED | DA | CD15_BACK2AGNT EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | idem |
| 480 | TRIGGER | VSSL_MFSTS.ACPT_BUT.WHEN-BUTTON-PRESSED | DA | CD50_ACPT_MFST EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | idem |
| 481 | TRIGGER | VSSL_MFSTS.ARRVL_DT.KEY-LISTVAL | PAGE_ITEM | P2110_ARRVL_DT (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 482 | TRIGGER | VSSL_MFSTS.ARRVL_DT.KEY-F4 | PAGE_ITEM | P2110_ARRVL_DT (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 483 | TRIGGER | VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM | VALIDATION | ARRVL_DT VALIDATION + DA ARRVL_DT WHEN-VALIDATE-ITEM | 2110 | SPSS2110.ARRVL_DT_VALIDATION | MAPPED | 18-115 / 18-130, MFST_DT_CHK_DAYS |
| 484 | TRIGGER | VSSL_MFSTS.UNLD_DT.KEY-LISTVAL | PAGE_ITEM | P2110_UNLD_DT (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 485 | TRIGGER | VSSL_MFSTS.UNLD_DT.KEY-F4 | PAGE_ITEM | P2110_UNLD_DT (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 486 | TRIGGER | VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM | VALIDATION | UNLD_DT VALIDATION + DA UNLD_DT WHEN-VALIDATE-ITEM | 2110 | SPSS2110.UNLD_DT_VALIDATION | MAPPED | 18-120 |
| 487 | TRIGGER | VSSL_MFSTS.CNTNRS_LOV.WHEN-BUTTON-PRESSED | DA | CD40_DSP_MFST_CNTNRS EXECUTE-FUNCTION | 2110 | SPSS2110.CALL_FUNCTION | MAPPED | not displayed button = function CD40 (dialog 9002) |
| 488 | TRIGGER | VSSL_MFSTS.BL_LOV.WHEN-BUTTON-PRESSED | DA | CD45_DSP_MFST_BLS EXECUTE-FUNCTION | 2110 | SPSS2110.CALL_FUNCTION | MAPPED | not displayed button = function CD45 (dialog 9003) |
| 489 | TRIGGER | VSSL_MFSTS.DPTR_DT.KEY-LISTVAL | PAGE_ITEM | P2110_DPTR_DT (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 490 | TRIGGER | VSSL_MFSTS.DPTR_DT.KEY-F4 | PAGE_ITEM | P2110_DPTR_DT (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 491 | TRIGGER | VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM | VALIDATION | DPTR_DT VALIDATION + DA DPTR_DT WHEN-VALIDATE-ITEM | 2110 | SPSS2110.DPTR_DT_VALIDATION | MAPPED | 18-125 / 18-130 / 18-336 |
| 492 | TRIGGER | VSSL_MFSTS.UNLD_TIME.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | NULL; |
| 493 | TRIGGER | VSSL_MFSTS.UNLD_TIME.KEY-LISTVAL | PAGE_ITEM | P2110_UNLD_TIME (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 494 | TRIGGER | VSSL_MFSTS.UNLD_TIME.KEY-F4 | PAGE_ITEM | P2110_UNLD_TIME (Hijri picker / date picker) | 2110 | – | MAPPED | calendar of the date item |
| 495 | TRIGGER | VSSL_MFSTS.VYG_NBR.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 496 | TRIGGER | VSSL_MFSTS.TOT_PSNGRS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 497 | TRIGGER | VSSL_MFSTS.MFST_RMRKS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 498 | TRIGGER | VSSL_MFSTS.MFST_RMRKS.KEY-NEXT-ITEM | – | – | – | – | DROPPED | navigation |
| 499 | TRIGGER | VSSL_MFSTS.SHP_SHIP_STATUS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 500 | TRIGGER | VSSL_MFSTS.TRANSMISSION_LOC.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 501 | TRIGGER | VSSL_MFSTS.EDI_ACCOUNT_ID.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 502 | TRIGGER | VSSL_MFSTS.EDI_DOC_REF_NBR.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 503 | TRIGGER | VSSL_MFSTS.EDI_STA_CD.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 504 | TRIGGER | MFST_FRAMES.POST-QUERY | REGION | MFST_FRAMES grid SQL | 2110 | – | MAPPED | agent name, registered BL / container counts |
| 505 | TRIGGER | MFST_FRAMES.PRE-QUERY | – | – | – | – | DROPPED | CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page |
| 506 | TRIGGER | MFST_FRAMES.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 507 | TRIGGER | MFST_FRAMES.KEY-HELP | – | – | – | – | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 508 | TRIGGER | MFST_FRAMES.KEY-DELREC | PROCESS | MFST_FRAMES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_FRAMES_SAVE_ROW | MAPPED |  |
| 509 | TRIGGER | MFST_FRAMES.POST-DELETE | PROCESS | MFST_FRAMES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_FRAMES_SAVE_ROW | MAPPED |  |
| 510 | TRIGGER | MFST_FRAMES.POST-INSERT | PROCESS | MFST_FRAMES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_FRAMES_SAVE_ROW | MAPPED |  |
| 511 | TRIGGER | MFST_FRAMES.POST-RECORD | VALIDATION | MFST_FRAMES RECORD VALIDATION | 2110 | SPSS2110.MFST_FRAMES_RECORD_VALIDATION | MAPPED |  |
| 512 | TRIGGER | MFST_FRAMES.POST-UPDATE | PROCESS | MFST_FRAMES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_FRAMES_SAVE_ROW | MAPPED |  |
| 513 | TRIGGER | MFST_FRAMES.PRE-DELETE | PROCESS | MFST_FRAMES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_FRAMES_SAVE_ROW | MAPPED |  |
| 514 | TRIGGER | MFST_FRAMES.PRE-INSERT | PROCESS | MFST_FRAMES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_FRAMES_SAVE_ROW | MAPPED |  |
| 515 | TRIGGER | MFST_FRAMES.PRE-UPDATE | PROCESS | MFST_FRAMES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_FRAMES_SAVE_ROW | MAPPED |  |
| 516 | TRIGGER | MFST_FRAMES.WHEN-NEW-BLOCK-INSTANCE | DA | MFST_FRAMES SELECTION CHANGE | 2110 | – | MAPPED | :GLOBAL.CURR_BLOCK -> the selected contents row (P2110_FRAME_AGNT_NBR) |
| 517 | TRIGGER | MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE | VALIDATION | MFST_FRAMES LOCKED + column read-only | 2110 | SPSS2110.FRAMES_COUNT_IS_READ_ONLY | MAPPED | DETAIL_IS_LOCKED / FRAMES_COUNT_IS_READ_ONLY |
| 518 | TRIGGER | MFST_FRAMES.WHEN-VALIDATE-RECORD | VALIDATION | MFST_FRAMES RECORD VALIDATION | 2110 | SPSS2110.MFST_FRAMES_RECORD_VALIDATION | MAPPED |  |
| 519 | TRIGGER | MFST_FRAMES.EDI_STA_CD.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 520 | TRIGGER | MFST_FRAMES.EDI_STA_CD2.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | LOV button of a hidden item |
| 521 | TRIGGER | MFST_FRAMES.SHPG_AGNT_NBR.KEY-LISTVAL | LOV | LOV_SHPG_AGNTS (Popup LOV column) | 2110 | – | MAPPED | CALL_AGNTS_LOV; name = Additional Output |
| 522 | TRIGGER | MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM | VALIDATION | MFST_FRAMES SHPG_AGNT_NBR VALIDATION + DA | 2110 | SPSS2110.FRAMES_AGNT_NBR_VALIDATION | MAPPED | CGUV$CHK_MF_PK |
| 523 | TRIGGER | MFST_FRAMES.SHPG_AGNT_NBR.KEY-NEXT-ITEM | VALIDATION | MFST_FRAMES SHPG_AGNT_NBR VALIDATION | 2110 | SPSS2110.FRAMES_AGNT_NBR_VALIDATION | MAPPED | CHK_AGNT_IS_ACTV |
| 524 | TRIGGER | MFST_FRAMES.SHPG_AGNT_NBR2.WHEN-BUTTON-PRESSED | LOV | LOV_SHPG_AGNTS | 2110 | – | MAPPED |  |
| 525 | TRIGGER | MFST_FRAMES.AGNT_ARBC_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 526 | TRIGGER | MFST_FRAMES.AGNT_TOT_BLS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 527 | TRIGGER | MFST_FRAMES.AGNT_TOT_BLS.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | NULL; |
| 528 | TRIGGER | MFST_FRAMES.EXCESS_BLS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 529 | TRIGGER | MFST_FRAMES.EXCESS_BLS.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | NULL; |
| 530 | TRIGGER | MFST_FRAMES.SHORTAGE_BLS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 531 | TRIGGER | MFST_FRAMES.SHORTAGE_BLS.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | NULL; |
| 532 | TRIGGER | MFST_FRAMES.ACTL_RGSTRD_BLS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 533 | TRIGGER | MFST_FRAMES.AGNT_TOT_CNTNRS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 534 | TRIGGER | MFST_FRAMES.AGNT_TOT_CNTNRS.WHEN-VALIDATE-ITEM | VALIDATION | MFST_FRAMES RECORD VALIDATION | 2110 | SPSS2110.MFST_FRAMES_RECORD_VALIDATION | MAPPED | CHK_FRAME_CNTNRS 18-35 |
| 535 | TRIGGER | MFST_FRAMES.ACTL_RGSTRD_CNTNRS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 536 | TRIGGER | MFST_FRAMES.AGNT_TOT_LDPRMTS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 537 | TRIGGER | MFST_FRAMES.AGNT_TOT_LDPRMTS.WHEN-VALIDATE-ITEM | VALIDATION | MFST_FRAMES RECORD VALIDATION | 2110 | SPSS2110.MFST_FRAMES_RECORD_VALIDATION | MAPPED | warning only in Forms |
| 538 | TRIGGER | MFST_FRAMES.PORT_CD.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 539 | TRIGGER | MFST_FRAMES.MFST_NBR.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 540 | TRIGGER | VSSL_PSNGR_STATS.POST-QUERY | REGION | VSSL_PSNGR_STATS grid SQL | 2110 | – | MAPPED | country name |
| 541 | TRIGGER | VSSL_PSNGR_STATS.PRE-QUERY | – | – | – | – | DROPPED | CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page |
| 542 | TRIGGER | VSSL_PSNGR_STATS.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 543 | TRIGGER | VSSL_PSNGR_STATS.KEY-HELP | – | – | – | – | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 544 | TRIGGER | VSSL_PSNGR_STATS.PRE-DELETE | PROCESS | VSSL_PSNGR_STATS - Save Interactive Grid Data | 2110 | SPSS2110.VSSL_PSNGR_STATS_SAVE_ROW | MAPPED |  |
| 545 | TRIGGER | VSSL_PSNGR_STATS.PRE-INSERT | PROCESS | VSSL_PSNGR_STATS - Save Interactive Grid Data | 2110 | SPSS2110.VSSL_PSNGR_STATS_SAVE_ROW | MAPPED |  |
| 546 | TRIGGER | VSSL_PSNGR_STATS.PRE-UPDATE | PROCESS | VSSL_PSNGR_STATS - Save Interactive Grid Data | 2110 | SPSS2110.VSSL_PSNGR_STATS_SAVE_ROW | MAPPED |  |
| 547 | TRIGGER | VSSL_PSNGR_STATS.WHEN-NEW-RECORD-INSTANCE | VALIDATION | VSSL_PSNGR_STATS LOCKED | 2110 | SPSS2110.DETAIL_IS_LOCKED | MAPPED |  |
| 548 | TRIGGER | VSSL_PSNGR_STATS.CTRY_CD.WHEN-VALIDATE-ITEM | VALIDATION | VSSL_PSNGR_STATS CTRY_CD VALIDATION + DA | 2110 | SPSS2110.PSNGR_CTRY_CD_VALIDATION | MAPPED | 1-80 |
| 549 | TRIGGER | VSSL_PSNGR_STATS.CTRY_CD.KEY-LISTVAL | LOV | LOV_COUNTRIES (Popup LOV column) | 2110 | – | MAPPED | LOV form LOV_CTR; name = Additional Output |
| 550 | TRIGGER | VSSL_PSNGR_STATS.CTRY_CD2.WHEN-BUTTON-PRESSED | LOV | LOV_COUNTRIES | 2110 | – | MAPPED |  |
| 551 | TRIGGER | VSSL_PSNGR_STATS.CRTY_ARBC_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 552 | TRIGGER | MFST_ROUTES.PRE-INSERT | PROCESS | MFST_ROUTES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_ROUTES_SAVE_ROW | MAPPED |  |
| 553 | TRIGGER | MFST_ROUTES.KEY-DUPREC | – | – | – | – | DROPPED | duplicate record keeps ROUTE_ISN (no duplicate-row action in the grid) |
| 554 | TRIGGER | MFST_ROUTES.POST-QUERY | REGION | MFST_ROUTES grid SQL | 2110 | – | MAPPED | port and country names |
| 555 | TRIGGER | MFST_ROUTES.PRE-QUERY | – | – | – | – | DROPPED | CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page |
| 556 | TRIGGER | MFST_ROUTES.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 557 | TRIGGER | MFST_ROUTES.KEY-HELP | – | – | – | – | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 558 | TRIGGER | MFST_ROUTES.KEY-DELREC | PROCESS | MFST_ROUTES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_ROUTES_SAVE_ROW | MAPPED |  |
| 559 | TRIGGER | MFST_ROUTES.POST-DELETE | PROCESS | MFST_ROUTES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_ROUTES_SAVE_ROW | MAPPED |  |
| 560 | TRIGGER | MFST_ROUTES.POST-INSERT | PROCESS | MFST_ROUTES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_ROUTES_SAVE_ROW | MAPPED |  |
| 561 | TRIGGER | MFST_ROUTES.POST-UPDATE | PROCESS | MFST_ROUTES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_ROUTES_SAVE_ROW | MAPPED |  |
| 562 | TRIGGER | MFST_ROUTES.PRE-DELETE | PROCESS | MFST_ROUTES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_ROUTES_SAVE_ROW | MAPPED |  |
| 563 | TRIGGER | MFST_ROUTES.PRE-UPDATE | PROCESS | MFST_ROUTES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_ROUTES_SAVE_ROW | MAPPED |  |
| 564 | TRIGGER | MFST_ROUTES.WHEN-CREATE-RECORD | PROCESS | MFST_ROUTES - Save Interactive Grid Data | 2110 | SPSS2110.MFST_ROUTES_SAVE_ROW | MAPPED | PORT_TYPE_CD := 1 |
| 565 | TRIGGER | MFST_ROUTES.WHEN-NEW-RECORD-INSTANCE | VALIDATION | MFST_ROUTES LOCKED | 2110 | SPSS2110.DETAIL_IS_LOCKED | MAPPED |  |
| 566 | TRIGGER | MFST_ROUTES.PORT_CD.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 567 | TRIGGER | MFST_ROUTES.MFST_NBR.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 568 | TRIGGER | MFST_ROUTES.ORDER_SEQ.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 569 | TRIGGER | MFST_ROUTES.CTRY_CD.KEY-LISTVAL | LOV | LOV_COUNTRIES (Popup LOV column) | 2110 | – | MAPPED | CALL_CTRY_LOV; name = Additional Output |
| 570 | TRIGGER | MFST_ROUTES.CTRY_CD.WHEN-VALIDATE-ITEM | VALIDATION | MFST_ROUTES CTRY_CD VALIDATION + DA | 2110 | SPSS2110.ROUTES_CTRY_CD_VALIDATION | MAPPED |  |
| 571 | TRIGGER | MFST_ROUTES.CTRY_CD2.WHEN-BUTTON-PRESSED | LOV | LOV_COUNTRIES | 2110 | – | MAPPED |  |
| 572 | TRIGGER | MFST_ROUTES.FRGN_PORT_CD.KEY-LISTVAL | LOV | LOV_SEA_FRGN_PORTS (cascading Popup LOV column) | 2110 | – | MAPPED | CALL_FRGN_PORTS_LOV; port name = Additional Output |
| 573 | TRIGGER | MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM | VALIDATION | MFST_ROUTES FRGN_PORT_CD VALIDATION + DA | 2110 | SPSS2110.ROUTES_FRGN_PORT_VALIDATION | MAPPED |  |
| 574 | TRIGGER | MFST_ROUTES.FP_LOV_BUT.WHEN-BUTTON-PRESSED | LOV | LOV_SEA_FRGN_PORTS | 2110 | – | MAPPED |  |
| 575 | TRIGGER | MFST_ROUTES.FP_PORT_ENG_NAME.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 576 | TRIGGER | MFST_ROUTES.PORT_TYPE_CD.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 577 | TRIGGER | MFST_ROUTES.PORT_TYPE_CD.WHEN-VALIDATE-ITEM | – | – | – | – | DROPPED | hidden item, always 1 |
| 578 | TRIGGER | MFST_ROUTES.PORT_TYPE_CD2.WHEN-BUTTON-PRESSED | – | – | – | – | DROPPED | LOV button of a hidden item |
| 579 | TRIGGER | MFST_ROUTES.FRGN_PORT_RMRKS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 580 | TRIGGER | MFST_PCS.POST-QUERY | REGION | MFST_PCS grid SQL | 2110 | – | MAPPED | contractor name |
| 581 | TRIGGER | MFST_PCS.PRE-QUERY | – | – | – | – | DROPPED | CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page |
| 582 | TRIGGER | MFST_PCS.ON-ERROR | – | – | – | – | DROPPED | CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler |
| 583 | TRIGGER | MFST_PCS.KEY-HELP | – | – | – | – | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 584 | TRIGGER | MFST_PCS.WHEN-NEW-RECORD-INSTANCE | VALIDATION | MFST_PCS LOCKED | 2110 | SPSS2110.DETAIL_IS_LOCKED | MAPPED |  |
| 585 | TRIGGER | MFST_PCS.PORT_CNTRCTR_CD.KEY-LISTVAL | LOV | LOV_PORT_CONTRACTORS (Popup LOV column) | 2110 | – | MAPPED | LOV form LOV_PORT_CONTRACTORS; name = Additional Output |
| 586 | TRIGGER | MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM | VALIDATION | MFST_PCS PORT_CNTRCTR_CD VALIDATION + DA | 2110 | SPSS2110.PORT_CNTRCTR_CD_VALIDATION | MAPPED | 1-120, CGUV$CHK_MPC_PK |
| 587 | TRIGGER | MFST_PCS.PORT_CNTRCTR_CD2.WHEN-BUTTON-PRESSED | LOV | LOV_PORT_CONTRACTORS | 2110 | – | MAPPED |  |
| 588 | TRIGGER | MFST_PCS.PC_RMRKS.KEY-LISTVAL | – | – | – | – | DROPPED | Designer "may the LOV be shown" check (Read Only / LOV of the item) |
| 589 | PROGRAM_UNIT | KEY_CONTROL | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 590 | PROGRAM_UNIT | KEY_CONTROL | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 591 | PROGRAM_UNIT | CHECK_TIMEOUT | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 592 | PROGRAM_UNIT | MOUSE_CLICK | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 593 | PROGRAM_UNIT | TOGGEL_WND | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 594 | PROGRAM_UNIT | PRINT_REPORT | – | – | – | – | DROPPED | not called in the form (TMPLT EXECUTE_FUNCTION prints; PRINT_* -> SPSS2110.CALL_FUNCTION + ARD) |
| 595 | PROGRAM_UNIT | EXECUTE_FUNCTION | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 596 | PROGRAM_UNIT | TERMINATE_FUN | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 597 | PROGRAM_UNIT | CHECK_EDI_MSG_LOV | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 598 | PROGRAM_UNIT | CHECK_EDI_MSG_TIMER | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 599 | PROGRAM_UNIT | CHECK_EDI_ROLE_ID | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 600 | PROGRAM_UNIT | EDI_MSG_LOV | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 601 | PROGRAM_UNIT | FOR_EDI_MSG | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 602 | PROGRAM_UNIT | RETURN_MSG | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 603 | PROGRAM_UNIT | TURN_MSG | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 604 | PROGRAM_UNIT | WHEN_TIMER_EXPIRED_MSG | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 605 | PROGRAM_UNIT | CG$WHEN_NEW_FORM_INSTANCE | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 606 | PROGRAM_UNIT | CGDV$POPULATE_DYNAMIC_LISTS | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 607 | PROGRAM_UNIT | CGFK$QRY_VSSL_MFSTS_VM_SHP_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 608 | PROGRAM_UNIT | CGFK$CHK_VSSL_MFSTS_VM_SHP_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 609 | PROGRAM_UNIT | CG$SPSS2110_GLOBALS | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 610 | PROGRAM_UNIT | CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 611 | PROGRAM_UNIT | CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 612 | PROGRAM_UNIT | CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2 | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 613 | PROGRAM_UNIT | CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2 | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 614 | PROGRAM_UNIT | CGSF$CLRLU_VSSL_MFSTS_VM_SDP_F | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 615 | PROGRAM_UNIT | CGFK$QRY_VSSL_MFSTS_VM_SDP_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 616 | PROGRAM_UNIT | CGFK$CHK_VSSL_MFSTS_VM_SDP_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 617 | PROGRAM_UNIT | CGUV$CHK_VM_UK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 618 | PROGRAM_UNIT | CGUV$CHK_VM_ARVL_UK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 619 | PROGRAM_UNIT | CGFK$QRY_MFST_FRAMES_MF_SHAG_F | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 620 | PROGRAM_UNIT | CGFK$CHK_MFST_FRAMES_MF_SHAG_F | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 621 | PROGRAM_UNIT | CGUV$CHK_MF_PK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 622 | PROGRAM_UNIT | CGFK$CHK_VSSL_PSNGR_STATS_VPSS | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 623 | PROGRAM_UNIT | CGFK$QRY_VSSL_PSNGR_STATS_VPSS | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 624 | PROGRAM_UNIT | CGFK$CHK_VSSL_PSNGR_STATS_V2 | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 625 | PROGRAM_UNIT | CGUV$CHK_VPSS_PK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 626 | PROGRAM_UNIT | CGUI$GET_NEXT_SEA_ROUTE_ISN_SE | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 627 | PROGRAM_UNIT | CGFK$QRY_MFST_ROUTES_MR_FP_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 628 | PROGRAM_UNIT | CGFK$CHK_MFST_ROUTES_MR_FP_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 629 | PROGRAM_UNIT | CGSF$CLRLU_MFST_ROUTES_MR_FP_F | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 630 | PROGRAM_UNIT | CGFK$CHK_MFST_PCS_MPC_VMFSTS_F | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 631 | PROGRAM_UNIT | CGFK$QRY_MFST_PCS_MPC_PC_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 632 | PROGRAM_UNIT | CGFK$CHK_MFST_PCS_MPC_PC_FK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 633 | PROGRAM_UNIT | CGUV$CHK_MPC_PK | PACKAGE | SPSS2110 look-up / key check members and grid SQL | 2110 | – | MAPPED | Designer look-up / unique key / sequence unit (folded into the members that use it) |
| 634 | PROGRAM_UNIT | CGTE$CHECK_CONSTRAINT_VIO | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 635 | PROGRAM_UNIT | CGLY$DISPLAY_CANVASES | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 636 | PROGRAM_UNIT | CGLY$GET_RELATED_CANVASES | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 637 | PROGRAM_UNIT | CGLY$RAISE_CANVAS | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 638 | PROGRAM_UNIT | CGLY$CANVAS_MANAGEMENT | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 639 | PROGRAM_UNIT | CGBS$TOGGLE | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 640 | PROGRAM_UNIT | CGBS$SET_QUERY_MODE | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 641 | PROGRAM_UNIT | CGBS$MESSAGE_QUERY_MODE | – | – | – | – | DROPPED | Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights) |
| 642 | PROGRAM_UNIT | UPDT_UNLD_DT | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | CD25: P2110_CHANGE_ACTIVITY UNLD |
| 643 | PROGRAM_UNIT | UPDT_DPTR_DT | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | P2110_CHANGE_ACTIVITY DPTR |
| 644 | PROGRAM_UNIT | UPDATE_BLS | PROCESS | PRE-UPDATE | 2110 | SPSS2110.PRE_UPDATE | MAPPED | private update_bls |
| 645 | PROGRAM_UNIT | SET_DFLTS | PROCESS | WHEN-CREATE-RECORD | 2110 | SPSS2110.WHEN_CREATE_RECORD | MAPPED |  |
| 646 | PROGRAM_UNIT | SEA_SHPMT_SCREEN | PACKAGE | SPSS2110 private add_sea_bill_penalty_agnt | 2110 | SPSS2110.EXEC_FUNS | MAPPED | ADD_SEA_BILL_PENALTY = loop in APPROVE_EXCESS_BLS; COMMIT removed |
| 647 | PROGRAM_UNIT | SEA_SHPMT_SCREEN | PACKAGE | SPSS2110 private add_sea_bill_penalty_agnt | 2110 | SPSS2110.EXEC_FUNS | MAPPED | ADD_SEA_BILL_PENALTY = loop in APPROVE_EXCESS_BLS; COMMIT removed |
| 648 | PROGRAM_UNIT | RESET_ITEMS | PROCESS | POST-UPDATE (CHOSEN_FUN := NULL) | 2110 | – | MAPPED | no item properties to reset |
| 649 | PROGRAM_UNIT | RESET_BLOCKS | PROCESS | POST-UPDATE (CHOSEN_FUN := NULL) | 2110 | – | MAPPED | idem |
| 650 | PROGRAM_UNIT | OPEN_STATUS_FRM | DA | DSP_MFST_STAT / DSP_BLS_DTLS EXECUTE-FUNCTION | 2110 | SPSS2110.CALL_FUNCTION | MAPPED | module page |
| 651 | PROGRAM_UNIT | OPEN_SHIPS_FRM | – | – | – | – | DROPPED | only SHIPS_BUT (not displayed) and CD30_OPEN_SHIPS_FRM (commented out) call it |
| 652 | PROGRAM_UNIT | OPEN_PERMITS_FRM | DA | CD35_OPEN_PRMTS_FRM EXECUTE-FUNCTION | 2110 | SPSS2110.CALL_FUNCTION | MAPPED | module page |
| 653 | PROGRAM_UNIT | OPEN_MFST_DTLS_FRM | DA | CD20_OPEN_DTLS_FRM EXECUTE-FUNCTION | 2110 | SPSS2110.CALL_FUNCTION | MAPPED | page named like FUN_MODULE (SPSS2120 when converted) |
| 654 | PROGRAM_UNIT | EXEC_FUNS | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | data functions; lists / module calls / reports -> SPSS2110.CALL_FUNCTION (version 002); RESUB_EDI_MFST and MOVE_TO_BTV commented out in Forms; MOD_CALL_BACK = page reload |
| 655 | PROGRAM_UNIT | DSP_SHIP_DATA | DA | SHIP_CD WHEN-VALIDATE-ITEM | 2110 | SPSS2110.SHIP_CD_WHEN_VALIDATE_ITEM | MAPPED | + SHIP_CD_VALIDATION |
| 656 | PROGRAM_UNIT | DSP_RGSTRD_BLS_CNTS | REGION | MFST_FRAMES grid SQL | 2110 | SPSS2110.FRAMES_AGNT_NBR_VALIDATE_ITEM | MAPPED |  |
| 657 | PROGRAM_UNIT | DISP_PENALTY_MSG_DTLS | PACKAGE | SPSS2110 private penalty_message | 2110 | SPSS2110.EXEC_FUNS | MAPPED | page message |
| 658 | PROGRAM_UNIT | DEL_UNUSED_OWNRS | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | CD50 |
| 659 | PROGRAM_UNIT | CHNG_MFST_STG | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | private change_stage |
| 660 | PROGRAM_UNIT | CHK_USER_ALWD_OPRTNS | PROCESS | WHEN-NEW-RECORD-INSTANCE | 2110 | SPSS2110.HEADER_IS_LOCKED | MAPPED | + ITEM_IS_READ_ONLY |
| 661 | PROGRAM_UNIT | CHK_LOAD_PERMITS | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | local check_load_permits |
| 662 | PROGRAM_UNIT | CHK_FRAME_EXIST | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | private manifest_rows |
| 663 | PROGRAM_UNIT | CHK_FRAME_CNTNRS | VALIDATION | MFST_FRAMES RECORD VALIDATION | 2110 | SPSS2110.MFST_FRAMES_RECORD_VALIDATION | MAPPED |  |
| 664 | PROGRAM_UNIT | CHK_FRAME_BLS | VALIDATION | MFST_FRAMES RECORD VALIDATION | 2110 | SPSS2110.MFST_FRAMES_RECORD_VALIDATION | MAPPED |  |
| 665 | PROGRAM_UNIT | CHECH_SUSP_SHIPS | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | local check_suspended_ship |
| 666 | PROGRAM_UNIT | CHANGE_BLOCK_ITEMS_PROPS | PAGE_ITEM | read-only conditions | 2110 | SPSS2110.ITEM_IS_READ_ONLY | MAPPED | CHOSEN_FUN |
| 667 | PROGRAM_UNIT | CALL_SHIPS_LOV | LOV | LOV_SHIPS | 2110 | – | MAPPED | P2110_SHIP_TYPE |
| 668 | PROGRAM_UNIT | CALL_MFSTS_LOV | LOV | SPSS2110_MANIFEST_NUMBERS (Popup LOV of P2110_MFST_NBR) | 2110 | – | MAPPED | LOV form LOV_VSSL_MFSTS -> Popup LOV (LOV_APX.LOV_MANIFEST_NUMBERS) |
| 669 | PROGRAM_UNIT | CALL_MFST_ERRS_LOV | PAGE | LOV_SEA_MFST_LOG (9004, dialog) | 9004 | SPSS2110.CALL_FUNCTION | MAPPED | DSP_MFST_ERRS |
| 670 | PROGRAM_UNIT | CALL_LOAD_PERMITS_LOV | PAGE | LOV_SEA_LOAD_PERMITS (9005, dialog) | 9005 | SPSS2110.CALL_FUNCTION | MAPPED | DISP_LPS |
| 671 | PROGRAM_UNIT | CALL_FRGN_PORTS_LOV | LOV | LOV_SEA_FRGN_PORTS | 2110 | – | MAPPED |  |
| 672 | PROGRAM_UNIT | CALL_CTRY_LOV | LOV | LOV_COUNTRIES | 2110 | – | MAPPED |  |
| 673 | PROGRAM_UNIT | CALL_CNTNRS_LOV | PAGE | LOV_VSSL_CNTNRS (9002, dialog) | 9002 | SPSS2110.CALL_FUNCTION | MAPPED | CD40 |
| 674 | PROGRAM_UNIT | CALL_BLS_LOV | PAGE | LOV_VSSL_BLS (9003, dialog) | 9003 | SPSS2110.CALL_FUNCTION | MAPPED | CD45 |
| 675 | PROGRAM_UNIT | CALL_AGNTS_LOV | LOV | LOV_SHPG_AGNTS | 2110 | – | MAPPED |  |
| 676 | PROGRAM_UNIT | APPROVE_EXCESS_BLS_AGNT | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | approve_excess_bls(agent) |
| 677 | PROGRAM_UNIT | APPROVE_EXCESS_BLS | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | local approve_excess_bls(NULL) |
| 678 | PROGRAM_UNIT | ADJ_FUNS | PROCESS | ADJ_FUNS | 2110 | SPSS2110.ADJ_FUNS | MAPPED | all codes (version 002); agent tests at manifest level |
| 679 | PROGRAM_UNIT | ACCPT_EXCESS_BLS_AGNT | PROCESS | EXECUTE-FUNCTION | 2110 | SPSS2110.EXEC_FUNS | MAPPED | ACCPT_EXCESS_BLS |
| 680 | PROGRAM_UNIT | UPDATE_MNFST_SADAD_BILLS | PROCESS | PRE-UPDATE | 2110 | SPSS2110.PRE_UPDATE | MAPPED | private update_sadad_bills |
| 681 | LOV | CGDV$MFST_ROUTES_PORT_TYPE_CD | – | – | – | – | DROPPED | Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6) |
| 682 | LOV | CGFK$MFST_PCS_PORT_CNTRCTR_CD | – | – | – | – | DROPPED | Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6) |
| 683 | LOV | CGFK$MFST_ROUTES_CTRY_CD | – | – | – | – | DROPPED | Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6) |
| 684 | LOV | CGFK$VSSL_PSNGR_STATS_CTRY_CD | – | – | – | – | DROPPED | Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6) |
| 685 | LOV | CGFK$MFST_FRAMES_SHPG_AGNT_NBR | – | – | – | – | DROPPED | Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6) |
| 686 | LOV | CGFK$VSSL_MFSTS_TRNFR_SRCE_POR | – | – | – | – | DROPPED | Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6) |
| 687 | LOV | CGFK$VSSL_MFSTS_SHPG_AGNT_NBR | – | – | – | – | DROPPED | Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6) |
| 688 | LOV | CGFK$VSSL_MFSTS_PORT_CD | – | – | – | – | DROPPED | Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6) |
| 689 | LOV | CGDV$MFST_FRAMES_EDI_STA_CD | – | – | – | – | DROPPED | Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6) |
| 690 | RECORD_GROUP | CGDV$PORT_TYPE_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 691 | RECORD_GROUP | CGLT$CVS_DATA | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 692 | RECORD_GROUP | CGFK$MFST_PCS_PORT_CNTRCTR_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 693 | RECORD_GROUP | CGFK$MFST_ROUTES_CTRY_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 694 | RECORD_GROUP | CGFK$VSSL_PSNGR_STATS_CTRY_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 695 | RECORD_GROUP | CGFK$MFST_FRAMES_SHPG_AGNT_NBR | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 696 | RECORD_GROUP | CGFK$VSSL_MFSTS_TRNFR_SRCE_POR | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 697 | RECORD_GROUP | CGFK$VSSL_MFSTS_SHPG_AGNT_NBR | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 698 | RECORD_GROUP | CGFK$VSSL_MFSTS_PORT_CD | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 699 | RECORD_GROUP | CGDV$EDI_STAUS_CODES | – | – | – | – | DROPPED | record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs) |
| 700 | LOV_FORM | LOV_SHPG_AGNTS | LOV | LOV_SHPG_AGNTS | 2110 | – | MAPPED | called LOV form -> shared LOV (LOV_APX 008) |
| 701 | LOV_FORM | LOV_SHIPS | LOV | LOV_SHIPS | 2110 | – | MAPPED | called LOV form -> shared LOV (LOV_APX 008) |
| 702 | LOV_FORM | PORTS_LOV | LOV | LOV_SD_PORTS | 2110 | – | MAPPED | called LOV form -> shared LOV (LOV_APX 008) |
| 703 | LOV_FORM | LOV_CTR | LOV | LOV_COUNTRIES | 2110 | – | MAPPED | called LOV form -> shared LOV (LOV_APX 008) |
| 704 | LOV_FORM | LOV_COUNTRIES | LOV | LOV_COUNTRIES | 2110 | – | MAPPED | called LOV form -> shared LOV (LOV_APX 008) |
| 705 | LOV_FORM | LOV_SEA_FRGN_PORTS | LOV | LOV_SEA_FRGN_PORTS | 2110 | – | MAPPED | called LOV form -> shared LOV (LOV_APX 008) |
| 706 | LOV_FORM | LOV_PORT_CONTRACTORS | LOV | LOV_PORT_CONTRACTORS | 2110 | – | MAPPED | called LOV form -> shared LOV (LOV_APX 008) |
| 707 | LOV_FORM | LOV_VSSL_MFSTS | LOV | SPSS2110_MANIFEST_NUMBERS | 2110 | – | MAPPED | called LOV form -> shared LOV (LOV_APX 008) |
| 708 | LOV_FORM | LOV_VSSL_CNTNRS | PAGE | LOV_VSSL_CNTNRS (9002, read-only dialog) | 9002 | SPSS2110.CALL_FUNCTION | MAPPED | display list opened by a function (version 002) |
| 709 | LOV_FORM | LOV_VSSL_BLS | PAGE | LOV_VSSL_BLS (9003, read-only dialog) | 9003 | SPSS2110.CALL_FUNCTION | MAPPED | display list opened by a function (version 002) |
| 710 | LOV_FORM | LOV_SEA_MFST_LOG | PAGE | LOV_SEA_MFST_LOG (9004, read-only dialog) | 9004 | SPSS2110.CALL_FUNCTION | MAPPED | display list opened by a function (version 002) |
| 711 | LOV_FORM | LOV_SEA_LOAD_PERMITS | PAGE | LOV_SEA_LOAD_PERMITS (9005, read-only dialog) | 9005 | SPSS2110.CALL_FUNCTION | MAPPED | display list opened by a function (version 002) |
| 712 | REPORT | SPSS8115.rdf | PACKAGE | SPSS8115_ARD.ARD_SPSS8115 | – | SPSS2110.CALL_FUNCTION | MAPPED | PRINT_UNLOAD_PERMIT (report module of the function; pair taken from the report contents - confirm at UAT) |
| 713 | REPORT | SPSS8116.rdf | PACKAGE | SPSS8116_ARD.ARD_SPSS8116 | – | SPSS2110.CALL_FUNCTION | MAPPED | PRINT_TRAVEL_PERMIT (report module of the function; pair taken from the report contents - confirm at UAT) |
| 714 | REPORT | SPSS8680.rdf | PACKAGE | SPSS8680_ARD.ARD_SPSS8680 | – | SPSS2110.CALL_FUNCTION | MAPPED | PRINT_MNFST_DTLS (report module of the function; pair taken from the report contents - confirm at UAT) |
| 715 | CALLED_FORM | SUPPORT_ENTRY | PAGE | SUPPORT_ENTRY (9001, dialog) | 9001 | SUPPORT_ENTRY.OPEN_DIALOG | MAPPED | SUP_CHNG_UNLD_DT / SUP_CHNG_DPTR_DT / SUP_RETURN_TO_MNFST; G_ items created by this export |
| 716 | ALERT | CG$ASK_COMMIT | – | – | – | – | DROPPED | OLB alert not used by the form code |
| 717 | ALERT | CFG_ASK_COMMIT | – | – | – | – | DROPPED | OLB alert not used by the form code |
| 718 | ALERT | CFG_SYSTEM_ERROR | – | – | – | – | DROPPED | OLB alert not used by the form code |
| 719 | ALERT | CFG_ERROR | APP_ITEM | page messages (validation texts / FORMS_APX) | – | – | MAPPED | STR.DispAlert / DispArbMsg |
| 720 | ALERT | CFG_INFORMATION | APP_ITEM | page messages (validation texts / FORMS_APX) | – | – | MAPPED | STR.DispAlert / DispArbMsg |
| 721 | ALERT | CFG_WARNING_A | – | – | – | – | DROPPED | OLB alert not used by the form code |
| 722 | ALERT | USR_WARNING_B | – | – | – | – | DROPPED | OLB alert not used by the form code |
| 723 | ALERT | USR_WARNING_C | – | – | – | – | DROPPED | OLB alert not used by the form code |
| 724 | ALERT | USR_CONFIRM | DA | NATIVE_CONFIRM / apex.message.confirm of the functions | 2110 | – | MAPPED | 18-372; ACCPT_EXCESS_BLS / APPROVE_EXCESS_BLS (agent in the text), ACCPT_TRNSFR_BLS |
| 725 | ALERT | USR_CONFIRM_B | – | – | – | – | DROPPED | OLB alert not used by the form code |
| 726 | PARAMETER | P_SHPG_AGNT_NBR | APP_ITEM | P_SHPG_AGNT_NBR (new) | – | – | MAPPED | spec 13 |
| 727 | PARAMETER | P_CTRL_LAST_EXEC_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 728 | PARAMETER | P_BANK_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 729 | PARAMETER | P_BANK_BRNCH_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 730 | PARAMETER | P_BRKR_PORT_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 731 | PARAMETER | P_LIC_TYPE | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 732 | PARAMETER | P_BRKR_NBR | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 733 | PARAMETER | P_CLASS_CD | APP_ITEM | P_CLASS_CD | – | – | MAPPED | spec 13 |
| 734 | PARAMETER | P_JOB_ID | APP_ITEM | P_JOB_ID (new) | – | – | MAPPED | spec 13 |
| 735 | PARAMETER | P_CURRENT_ITEM | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 736 | PARAMETER | P_GROUP_CD | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 737 | PARAMETER | P_USER_TYPE | APP_ITEM | V_USR_TYPE | – | – | MAPPED | spec 13 |
| 738 | PARAMETER | P_PORT_TYPE | APP_ITEM | P_PORT_TYPE | – | – | MAPPED | spec 13 |
| 739 | PARAMETER | P_CURR_PORT_CD | APP_ITEM | P_CURR_PORT_CD | – | – | MAPPED | spec 13 |
| 740 | PARAMETER | P_MODULE_ID | PAGE_ITEM | P2110_MODULE_ID | 2110 | – | MAPPED | spec 13 |
| 741 | PARAMETER | P_MODULE_NAME | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 742 | PARAMETER | P_APPLICATION_NAME | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 743 | PARAMETER | P_USER_ID | APP_ITEM | SSO_APP_USER | – | – | MAPPED | spec 13 |
| 744 | PARAMETER | P_WS_ID | APP_ITEM | P_GLOBAL_V_WS_ID | – | – | MAPPED | spec 13 |
| 745 | PARAMETER | P_USER_NAME | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 746 | PARAMETER | CG$STARTUP_MODE | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 747 | PARAMETER | P_BL_ROUTES | – | – | – | – | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 748 | PARAMETER | MFST_DT_CHK_DAYS | PAGE_ITEM | P2110_MFST_DT_CHK_DAYS | 2110 | – | MAPPED | spec 13 |
| 749 | PARAMETER | RESET_BLOCKS | PAGE_ITEM | P2110_CHOSEN_FUN | 2110 | – | MAPPED | spec 13 |
| 750 | PARAMETER | RESET_ITEMS | PAGE_ITEM | P2110_CHOSEN_FUN | 2110 | – | MAPPED | spec 13 |
| 751 | PARAMETER | P_MFST_PORT_CD | PAGE_ITEM | P0_PAGE_PK | 0 | – | MAPPED | spec 13 |
| 752 | PARAMETER | P_MFST_DT | PAGE_ITEM | P0_PAGE_PK | 0 | – | MAPPED | spec 13 |
| 753 | PARAMETER | P_MFST_NBR | PAGE_ITEM | P0_PAGE_PK (callers pass the key) | 0 | – | MAPPED | spec 13 |
| 754 | PARAMETER | P_MFST_TYPE | APP_ITEM | P_MFST_TYPE (new) | – | – | MAPPED | spec 13 |
| 755 | PARAMETER | P_TRNFRD_MFST | APP_ITEM | P_TRNFRD_MFST (new) | – | – | MAPPED | spec 13 |
| 756 | CANVAS | LSIDE | – | – | – | – | DROPPED | OLB frame canvas |
| 757 | CANVAS | EDI_MSG | – | – | – | – | DROPPED | OLB frame canvas |
| 758 | CANVAS | TITLE | – | – | – | – | DROPPED | OLB frame canvas |
| 759 | CANVAS | TOOLBAR | – | – | – | – | DROPPED | OLB frame canvas |
| 760 | CANVAS | CG$PAGE_1 | REGION | VSSL_MFSTS | 2110 | – | MAPPED | tab pages -> sub-regions |
| 761 | CANVAS | CG$M_TAB_1 | REGION | CG_M_TAB_1 (Tabs Container) | 2110 | – | MAPPED | tab pages -> sub-regions |
| 762 | CANVAS | CG$TAB_1 | REGION | CG_TAB_1 (Tabs Container) | 2110 | – | MAPPED | tab pages -> sub-regions |
| 763 | WINDOW | CGSO$WINDOW_1 | PAGE | SPSS2110 | 2110 | – | MAPPED | one page |
| 764 | LIBRARY | OFGTEL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 765 | LIBRARY | OFGMES | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 766 | LIBRARY | OFGHPL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 767 | LIBRARY | CIC_AMSG | MESSAGE | FORMS_APX.ARABIC_MESSAGE / constants / Text Messages | – | – | MAPPED | texts |
| 768 | LIBRARY | SEC_LIB | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 769 | LIBRARY | CAPTION | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 770 | LIBRARY | OFGBSL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 771 | LIBRARY | CIC_LIB | PACKAGE | FORMS_APX / ACTIVITY_DB / HIJDATE_DB | – | – | MAPPED | STR, ACTIVITY, HIJDATE, INTRFACE |
| 772 | LIBRARY | D2KWUTIL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 773 | LIBRARY | CUSTOMDLL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 774 | LIBRARY | D2KWUTIL_PDF | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 775 | LIBRARY | GETCOMP | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 776 | LIBRARY | OFGTAB | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 777 | LIBRARY | PICKLIST | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 778 | LIBRARY | POS | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 779 | LIBRARY | SCDLL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 780 | LIBRARY | VCDLL | – | – | – | – | DROPPED | frame / client library (windows, timers, help, DLLs, TMPLT) |
| 781 | GLOBAL | ADD_UNLD_CHNG_ACTVTY | PAGE_ITEM | P2110_CHANGE_ACTIVITY | 2110 | – | MAPPED |  |
| 782 | GLOBAL | ADD_DPTR_CHNG_ACTVTY | PAGE_ITEM | P2110_CHANGE_ACTIVITY | 2110 | – | MAPPED |  |
| 783 | GLOBAL | ORG_UNLD_DT | PAGE_ITEM | PRE_UPDATE (database value) | 2110 | – | MAPPED |  |
| 784 | GLOBAL | ORG_DPTR_DT | PAGE_ITEM | PRE_UPDATE (database value) | 2110 | – | MAPPED |  |
| 785 | GLOBAL | VAR_EDI_START_DATE | PAGE_ITEM | P2110_EDI_START_DATE | 2110 | – | MAPPED |  |
| 786 | GLOBAL | PORT_CD | PAGE_ITEM | G_PORT_CD | 2110 | – | MAPPED |  |
| 787 | GLOBAL | SUPP_TITLE_CD | PAGE_ITEM | G_SUPP_TITLE_CD | 2110 | – | MAPPED |  |
| 788 | GLOBAL | LETTER_NBR | PAGE_ITEM | G_LETTER_NBR | 2110 | – | MAPPED |  |
| 789 | GLOBAL | LETTER_DT | PAGE_ITEM | G_LETTER_DT | 2110 | – | MAPPED |  |
| 790 | GLOBAL | MFST_NBR | PAGE_ITEM | P0_PAGE_PK | 2110 | – | MAPPED |  |
| 791 | GLOBAL | MFST_DT | PAGE_ITEM | P0_PAGE_PK | 2110 | – | MAPPED |  |
| 792 | GLOBAL | EXEC_QRY_NOW | PAGE_ITEM | request EXECUTE_QUERY | 2110 | – | MAPPED |  |
| 793 | GLOBAL | FETCH_COUNTER | PAGE_ITEM | P2110_MFST_NBR Popup LOV (one row chosen) | 2110 | – | MAPPED |  |
| 794 | GLOBAL | SHIP_TYPE_CD | PAGE_ITEM | SHIP_CD_VALIDATION (reads SHIPS) | 2110 | – | MAPPED |  |
| 795 | GLOBAL | ROWID | PAGE_ITEM | P0_PAGE_PK | 2110 | – | MAPPED |  |
| 796 | EXTERNAL | SEA_SHPMT / GNRL / SADAD4PORT / REVENUE signatures | PACKAGE | SPSS2110 calls | – | – | TODO | inventory 15 #4 (DBA); version 002 adds SEA_SHPMT.CHK_CNTNR_CONTENTS / ACCEPT_SPECIAL_BL, REVENUE.GET_FISCAL_YEAR_START |
| 797 | EXTERNAL | SC_SYSTEM_OBJECTS function -> module / report (FUN_MODULE) | PACKAGE | SPSS2110.CALL_FUNCTION | – | – | TODO | module pages SPSS2120 / status / permits forms not converted yet (message at run time); report pairs at UAT |
| 798 | EXTERNAL | CIC_AMSG 18-372 text | PAGE_ITEM | P2110_CONFIRM_372 (FORMS_APX.ARABIC_MESSAGE at run time) | 2110 | – | MAPPED |  |
| 799 | EXTERNAL | login sets P_SHPG_AGNT_NBR / P_JOB_ID | APP_ITEM | f345 login | – | – | TODO | inventory 15 #1 |
| 800 | EXTERNAL | menu links set P_MFST_TYPE / P_TRNFRD_MFST | APP_ITEM | navigation menu of 203530 | – | – | TODO | one entry per manifest type, inventory 15 #1 |


## 15. Open points

| # | Point | Status |
|---|---|---|
| 1 | Penalty / excess-BL functions ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS (SEA_SHPMT_SCREEN), ACCPT_TRNSFR_BLS | done (phase 2); SUGGESTION in the package: Forms never resets VALID_BL in ACCPT_TRNSFR_BLS (after the first invalid BL the rest are skipped) – kept |
| 2 | Display lists CD40, CD45, DSP_MFST_ERRS, DISP_LPS; several manifests with one number | done (dialogs 9002 – 9005; search dialog). CD10 / CD50 on error show 18-60 / 18-65 only: the error list (Forms opened it too) is the function DSP_MFST_ERRS – review at UAT |
| 3 | Module calls CD20 (SPSS2120), CD35, DSP_MFST_STAT, DSP_BLS_DTLS | done; the target forms are not converted yet (message «الشاشة … لم يتم تحويلها إلى APEX بعد» until they are); SHIPS_BUT is not displayed in Forms (dropped) |
| 4 | Reports PRINT_MNFST_DTLS (spss8680), PRINT_TRAVEL_PERMIT (spss8116), PRINT_UNLOAD_PERMIT (spss8115) | done (ARD); confirm the function → report pairs in SC_SYSTEM_OBJECTS at UAT; `window.open` after the FOS call may meet a pop-up blocker (as the IMPR reports) |
| 5 | Login sets `P_SHPG_AGNT_NBR`, `P_JOB_ID`; menu sets `P_MFST_TYPE`, `P_TRNFRD_MFST` | TODO (f345 login / menu owner) |
| 6 | Signatures of SEA_SHPMT (+ CHK_CNTNR_CONTENTS, ACCEPT_SPECIAL_BL), GNRL, SADAD4PORT, REVENUE.GET_FISCAL_YEAR_START; DDL of the tables | MISSING SOURCE (DBA) |
| 9 | APEX-only text «اختر وكيل الشحن من محتويات المانفيست أولاً» (ACCPT_EXCESS_BLS without a selected agent; Forms disabled the function outside MFST_FRAMES) | review at UAT |
| 10 | DSP_MFST_ERRS / DISP_LPS "nothing to show" (18-333 / 18-322, INFORMATION in Forms) are shown by FOS as an error box, so the list does not open | review at UAT |
| 7 | The unique-key warnings (CGUV$CHK_VM_UK / VM_ARVL_UK, 'W') are not shown on change; the constraints VM_UK / VM_ARVL_UK still refuse the insert with the same text | SUGGESTION: a warning DA if wanted |
| 8 | Information texts of FOS calls (18-80 on a number without manifest) are success messages, which a FOS call does not show | review at UAT |
