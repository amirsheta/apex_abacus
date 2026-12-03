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
| Package | `LIB_APX_USR.SPSS2110` **004** – NOT COMPILED (003 in `rollback/SPSS2110/v003/`, 002 / 001 under `rollback/SPSS2110/`); `LOV_APX` **022** (current; `LOV_MANIFEST_NUMBERS`) |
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

1. `plsql_templates/lov_apx.sql` (the current LOV_APX: page 2110 uses `LOV_MANIFEST_NUMBERS` since the 2026-12-03 review) – without it the LOVs fail with PLS-00302.
2. `plsql/SPSS2110/spss2110_spec.sql`, then `spss2110_body.sql` (**004**) as LIB_APX_USR; direct grants listed in the spec header
   (SEA_SHPMT, GNRL, SADAD4PORT, REVENUE, DB_JOURNAL, HIJDATE_DB, ACTIVITY_DB and the tables; 002 adds VSSL_BL_ITEMS,
   SC_SYSTEM_OBJECTS, PENALTIES / PENALTY_DTLS insert, SEA_MFST_ERRS, CNTNR_TYPES). The package reads the APEX views
   `APEX_APPLICATION_PAGES` / `APEX_APPLICATION_PAGE_ITEMS` (visible to the parsing schema).
3. `plsql/SPSS2110/SPSS8115_ARD_*`, `SPSS8116_ARD_*`, `SPSS8680_ARD_*` (spec, then body); ARD settings `ARD_URL` / `ARD_DSNAME` in
   SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99 – `migration/001_ard_settings.sql`, already used by the IMPR reports).
4. `FORMS_APX` 005 and `SUPPORT_ENTRY` 003 compiled.
5. Import `apex/f203530_full.sql` (App Builder, application 203530).
6. **Navigation / login:** a menu entry sends only its `SYSOBJ_ID` (`f?p=&APP_ID.:2110:&SESSION.::NO::SYSOBJ_ID:2272`). The application
   process `MODULE NAME` (scripts/module_name.py, 2026-12-03) reads its `SC_PORT_SETTING` rows into `P_MFST_TYPE` / `P_TRNFRD_MFST`:
   2268 type 1 · 2272 type 2 · 2275 type 3 · 2300 / 2301 type 2 · 2876 type 1 + transferred · 4715 type 2 + transferred.
   Opened without a module, both are NULL (type 1, as the Forms Initial Value). `P_SHPG_AGNT_NBR` (shipping-agent users)
   and `P_JOB_ID` come from SC_USERS at login (After Login process `USER PARAMETERS`, scripts/user_parameters.py, as the
   Forms login → BUTTON_LAST); `G_SYSTEM_OBJ` = 18 for the report numbers (`18-<SEQ_NO>`).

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

## 6. Review 2026-12-03 (version 004)

Reviewed against the rules added after the page was built. The generator's automated checks were already all
current (regenerating gave the same export). One rule was not applied:

- **LOV form → Popup LOV (user decision 2026-12-02).** `P2110_MFST_NBR` was a Number Field with a FOS existence check
  (`P2110_MFST_EXISTS`) and, for a number used by several manifests, a one-line JavaScript opening the search dialog.
  It is now a Popup LOV `SPSS2110_MANIFEST_NUMBERS` (`LOV_APX.LOV_MANIFEST_NUMBERS`, cascade `P2110_PORT_CD`, as SPSS3130),
  with no manual entry and the Additional Output `MFST_DT:P2110_MFST_DT`. The DA `MFST_NBR KEY-NEXT-ITEM` fires on the change of
  `P2110_MFST_DT` and submits `EXECUTE_QUERY` only when a number was chosen and no record is open, so the date typed for
  a new manifest does not query. `SPSS2110.PRE_QUERY` takes `P_MFST_DT`; `MFST_NBR_WHEN_VALIDATE_ITEM`, `P2110_MFST_EXISTS`
  and the search-dialog JavaScript are removed.
- The generator now also runs `region_display_selector.check` (CLAUDE.md 4c.3g; page 2110 keeps its Tabs Containers
  because the Forms XML has the tab canvases CG$TAB_1 / CG$M_TAB_1).

Test: on a new manifest, open the MFST_NBR list (or type a number: the list opens filtered), choose a row → the
manifest opens. Type a date with no number chosen → no query. Footer of pages 2110 / 211001 / 9002 – 9005:
«آخر تحديث للصفحة 03-12-2026 12:10».

## 7. Fixes after the user's test (2026-12-03, package still 004 – not installed before)

1. **MFST_TYPE Initial Value.** Forms gives `VSSL_MFSTS.MFST_TYPE` and the parameter `P_MFST_TYPE` the Initial Value 1
   (`MFST_STG_CD` too). Without a menu link the application item `P_MFST_TYPE` is empty, so a new manifest had no type and
   the MFST_NBR list was empty. Now: item defaults `P2110_MFST_TYPE` = 1 and `P2110_MFST_STG_CD` = 1; the package uses
   `c_default_mfst_type` (1) when `P_MFST_TYPE` is empty (P0_PAGE_PK_CHECK, WHEN_NEW_FORM_INSTANCE, WHEN_CREATE_RECORD);
   the search page 211001 lists type 1 (`NVL(:P_MFST_TYPE, 1)`), as the Forms block WHERE.
2. **Tabs.** The two Tabs Containers and the header tab pages had the Static IDs `CG$TAB_1`, `CG$M_TAB_1`,
   `CG$TAB_PAGE_n`. The template writes the Static ID into the HTML id and the tabs widget selects by it, and `$` is
   not valid in a jQuery id selector. Renamed `CG_TAB_1`, `CG_M_TAB_1`, `CG_TAB_PAGE_1..3` (the Forms names stay in the
   comments). As the real 21.2 export f202604: template options `#DEFAULT#:t-TabsRegion-mod--simple`, and the
   header tab pages use the template *Blank with Attributes*.
3. **Grid Popup LOVs.** The names next to a chosen key came from a second server call (native Execute Server-side
   Code returning the column). Now they are **Additional Outputs** of the grid Popup LOV columns (`p_attribute_10`,
   no second lookup):
   - `SHPG_AGNT_NBR` → `AGNT_ARBC_NAME`
   - `CTRY_CD` (passengers, routes) → `CRTY_ARBC_NAME`
   - `FRGN_PORT_CD` → `FP_PORT_ENG_NAME`
   - `PORT_CNTRCTR_CD` → `L_PC_PORT_CNTRCTR_ANAME`

   The column DAs keep only the validation checks; MFST_FRAMES SHPG_AGNT_NBR keeps its server call for the
   registered BL / container counts. The package members `CTRY_CD_WHEN_VALIDATE_ITEM`, `FRGN_PORT_WHEN_VALIDATE_ITEM`
   and `CNTRCTR_WHEN_VALIDATE_ITEM` are removed.

Footer after import: page 2110 and 211001 «آخر تحديث للصفحة 03-12-2026 12:56».
If the tabs still do not switch, open the browser console (F12) on page 2110 and send the first red error:
items 2 and 3 use attributes that f345 does not show (`uncertain.json`).

## 8. After the second test (2026-12-03)

The tabs work (user confirmed: Static IDs without `$`). For the grid Popup LOV Additional Outputs (user instruction):
- every grid column has a Static ID equal to its name (`p_static_id`), in the four editable grids and the read-only
  grids of 211001 and 9002 – 9005: Additional Outputs find their target column by Static ID;
- the seven columns that receive a value (`AGNT_ARBC_NAME`, `ACTL_RGSTRD_BLS`, `ACTL_RGSTRD_CNTNRS`, `CRTY_ARBC_NAME` ×2,
  `FP_PORT_ENG_NAME`, `L_PC_PORT_CNTRCTR_ANAME`) were Display Only + Query Only, which cannot take a value: now Text
  Fields, not Query Only, with `readonly tabindex="-1"` (settable, not typeable).

No package change. Footer of pages 2110, 211001, 9002 – 9005 after import: «آخر تحديث للصفحة 03-12-2026 13:29».
