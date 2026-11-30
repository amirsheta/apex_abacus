# SPSS2110 – import notes (step 04, phases 1 and 2)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 2110 / 211001 / 9002 – 9005.

| Item | Value |
|---|---|
| Form | SPSS2110 (`forms/SPSS/SPSS2110_fmb.xml`) – المانفيست |
| Component export | `apex/SPSS2110/f345_spss2110.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql apex/SPSS1700/f345_spss1700.sql apex/SPSS1800/f345_spss1800.sql apex/SPSS1900/f345_spss1900.sql apex/SPSS2110/f345_spss2110.sql` – 2,476 ids, 25 pages, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate LOV / application item / page alias |
| Generator | `scripts/gen_apex_spss2110.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2110/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2110/SPSS2110_apex_page_spec.md` (rendered by `work/SPSS2110/step03/build_spec.py`) |
| Package | `LIB_APX_USR.SPSS2110` **003** – NOT COMPILED (002 in `rollback/SPSS2110/v002/`, 001 in `rollback/SPSS2110/v001/`); `LOV_APX` **010** |
| Reports | `SPSS8115_ARD`, `SPSS8116_ARD`, `SPSS8680_ARD` (`plsql/SPSS2110/`, `scripts/gen_ard_spss_reports.py`) – NOT COMPILED |
| Registry | `registry/SPSS2110_registry.sql` (800 objects: MAPPED 319, DROPPED 477, TODO 4 – all outside the form) |
| Status | NOT IMPORTED |

## 1. Contents

6 pages: **2110** (main), **211001** (search), and the read-only list dialogs **9002** LOV_VSSL_CNTNRS, **9003** LOV_VSSL_BLS,
**9004** LOV_SEA_MFST_LOG, **9005** LOV_SEA_LOAD_PERMITS (named after the Forms LOV forms, like 9001 SUPPORT_ENTRY; later SPSS
forms that call those LOV forms reuse them). 21 regions, 86 page items, 20 validations, 25 processes, 57 DA events
(38 FOS actions, 17 one-line JavaScript actions), 8 LOVs, 7 Text Messages, 8 application items (`G_PORT_CD`, `G_SUPP_TITLE_CD`,
`G_LETTER_NBR`, `G_LETTER_DT`, `P_MFST_TYPE`, `P_TRNFRD_MFST`, `P_SHPG_AGNT_NBR`, `P_JOB_ID`).

Functions (drawer, filtered by `SPSS2110.ADJ_FUNS`): phase 1 – stage changes, date corrections, header update, change-all,
support functions; phase 2 – ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS (penalties), ACCPT_TRNSFR_BLS (submit `EXECUTE_FUNCTION`), and
CD20, CD35, CD40, CD45, DSP_MFST_STAT, DSP_BLS_DTLS, DSP_MFST_ERRS, DISP_LPS, PRINT_MNFST_DTLS, PRINT_TRAVEL_PERMIT,
PRINT_UNLOAD_PERMIT (FOS `SPSS2110.CALL_FUNCTION` → URL, one line opens it).

**Fix for 203530 (phase 1):** the four `G_` items did not exist in 203530 (in 202530 they come from the IMPR1110 export), but page
9001 SUPPORT_ENTRY writes them. They are created by this export.

## 2. Install order

1. `plsql_templates/lov_apx.sql` (**LOV_APX 008**) – without it the new LOVs fail with PLS-00302.
2. `plsql/SPSS2110/spss2110_spec.sql`, then `spss2110_body.sql` (**003**) as LIB_APX_USR; direct grants listed in the spec header
   (SEA_SHPMT, GNRL, SADAD4PORT, REVENUE, DB_JOURNAL, HIJDATE_DB, ACTIVITY_DB and the tables; 002 adds VSSL_BL_ITEMS,
   SC_SYSTEM_OBJECTS, PENALTIES / PENALTY_DTLS insert, SEA_MFST_ERRS, CNTNR_TYPES). The package reads the APEX views
   `APEX_APPLICATION_PAGES` / `APEX_APPLICATION_PAGE_ITEMS` (visible to the parsing schema).
3. `plsql/SPSS2110/SPSS8115_ARD_*`, `SPSS8116_ARD_*`, `SPSS8680_ARD_*` (spec, then body); ARD settings `ARD_URL` / `ARD_DSNAME` in
   SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99 – `migration/001_ard_settings.sql`, already used by the IMPR reports).
4. `FORMS_APX` 004 and `SUPPORT_ENTRY` 003 compiled (unchanged).
5. Import `apex/f203530_full.sql` (App Builder, application 203530).
6. **Navigation / login (TODO):** a menu entry per manifest type sets `P_MFST_TYPE` (e.g. `f?p=&APP_ID.:2110:&SESSION.::NO:2110:P_MFST_TYPE:1`), and
   `P_TRNFRD_MFST` for a transferred land manifest; the login sets `P_SHPG_AGNT_NBR` (shipping-agent users) and `P_JOB_ID`.
   Without `P_MFST_TYPE` the search page lists every type and a new manifest has no type.

## 3. Test after import

- Search 211001 lists the manifests of the type; open one → header, tabs and the four grids filled.
- New manifest: type / port / date defaults; SAVE gives a number (`SEA_SHPMT.GET_NEXT_MFST_NBR`), the detail tabs appear.
  Typing a number that exists twice opens the search dialog.
- A contractor row is required before "transfer to agent / review / accept" (`يجب إدخال بيانات متعهدوا التفريغ`).
- Accepted manifest: header read only; SUP_CHNG_SHIP_CD opens SHIP_CD only; SAVE logs 18-1-8.
- SUP_CHNG_UNLD_DT: SUPPORT_ENTRY dialog → after AGREE only UNLD_DT is open; SAVE journals with the letter.
- **Phase 2:** CD40 / CD45 open the container / BL dialogs (only the selected agent's rows when a contents row is selected);
  DSP_MFST_ERRS opens 9004 or says there are no errors; DISP_LPS opens 9005 or 18-322.
- APPROVE_EXCESS_BLS without a selected contents row asks for the whole manifest, with a selected row for that agent; with
  `EXC_BLS_AUTO_PENALTY = Y` the message lists the penalty; activity 18-1-19 / 18-2-7. ACCPT_EXCESS_BLS needs a selected row.
- ACCPT_TRNSFR_BLS: confirmation, then the message "all accepted" or the list of refused BLs (the accepted ones are saved).
- PRINT_UNLOAD_PERMIT / PRINT_TRAVEL_PERMIT (stage 5) and PRINT_MNFST_DTLS open the PDF in a new tab (allow pop-ups for the
  application if the browser blocks it). Check that the report module of each function in SC_SYSTEM_OBJECTS is
  spss8115 / spss8116 / spss8680 (the pairs were taken from the report contents).
- CD20 / CD35 / DSP_MFST_STAT / DSP_BLS_DTLS show «الشاشة … لم يتم تحويلها إلى APEX بعد» until their forms are converted.

## 4. Uncertain parameters

`work/SPSS2110/step04/uncertain.json` – new in phase 2: IG Selection Change DA (`p_triggering_element_type REGION`,
`p_bind_event_type 'NATIVE_IG|REGION TYPE|interactivegridselectionchange'`), `NATIVE_DIALOG_CANCEL` of the list dialogs,
read-only IG settings of the dialogs. Phase 1: Form-region items in tab sub-regions, IG Select List column, cascading IG Popup
LOV, IG static column default, region display condition `EXPRESSION`. If the import rejects one of them, tell Claude Code:
each is one place in the generator.

## 5. Version 003 (2026-11-30) – opening SPSS2120

CD20_OPEN_DTLS_FRM (`SPSS2110.CALL_FUNCTION`, local `open_module`) now sets the application items `P_MFST_PORT_CD`,
`P_MFST_NBR`, `P_MFST_DT` (Hijri text) and `P_MFST_STAT` with `APEX_UTIL.SET_SESSION_STATE` before the redirect, only when the
module is SPSS2120: the f345 SCREEN ENTRY RESET clears the page items of the URL, and page 2120 reads its caller parameters from
these items (process PARAMETERS ENTRY, cleared after use). A manifest at stage <= 1 gets 18-810 on page 2110 (SPSS2120
WHEN-NEW-FORM-INSTANCE shows it and exits back) and 2120 is not opened. The items are created by the SPSS2120 export.
Test: open a manifest (stage > 1) on 2110, function CD20 → page 2120 shows the same manifest; a stage-1 manifest → 18-810.
No APEX change (the export of SPSS2110 is unchanged by 003; it was regenerated for the 9003 owner filter).
