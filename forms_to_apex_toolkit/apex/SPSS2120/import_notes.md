# SPSS2120 – import notes (step 04, phases 1 and 2)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 2120 / 212001 / 212002 – 212005
> and the list dialogs 9006 – 9008.

| Item | Value |
|---|---|
| Form | SPSS2120 (`forms/SPSS/SPSS2120_fmb.xml`) – تفاصيل المانفيست |
| Component export | `apex/SPSS2120/f345_spss2120.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110 + SPSS2120), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql apex/SPSS1700/f345_spss1700.sql apex/SPSS1800/f345_spss1800.sql apex/SPSS1900/f345_spss1900.sql apex/SPSS2110/f345_spss2110.sql apex/SPSS2120/f345_spss2120.sql` – 3,589 ids, 34 pages, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate LOV / page alias |
| Generator | `scripts/gen_apex_spss2120.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2120/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2120/SPSS2120_apex_page_spec.md` (rendered by `work/SPSS2120/step03/build_spec.py`; functions in §0 #17 – 23 and §15) |
| Package | `LIB_APX_USR.SPSS2120` **004** – NOT COMPILED (004: exception SYS_INVALID_ROWID, not INVALID_ROWID; 003: no BOOLEAN inside SQL, the ORA-00920 of the first compile; 003 in `rollback/SPSS2120/v003/`, 002 in `rollback/SPSS2120/v002/`, 001 in `rollback/SPSS2120/v001/`); `LOV_APX` **010** (009 in `rollback/LOV_APX/v009/`) |
| Registry | `registry/SPSS2120_registry.sql` (1,026 objects: MAPPED 603, DROPPED 419, TODO 4 – all outside the form) |
| Status | NOT IMPORTED |

## 1. Contents

9 pages: **2120** (main: query-only manifest header, add buttons, Tabs Container with the read-only grids of the BLs,
containers, items of the selected BL and owners; the 52 functions of the side menu on the f345 drawer), **212001** (search), the
modal Form dialogs **212002** VSSL_BLS (five sub-tabs), **212003** VSSL_CNTNRS, **212004** VSSL_BL_ITEMS, **212005** BL_OWNER, and
the read-only list dialogs **9006** LOV_CNTNR_BLS, **9007** LOV_BL_CNTNRS, **9008** LOV_BL_INSTS. 36 regions, 281 page items,
38 validations, 88 processes, 132 DA events (118 FOS actions, 61 one-line JavaScript actions), 26 LOVs, 21 Text Messages, 5
application items (`P_MFST_PORT_CD`, `P_MFST_NBR`, `P_MFST_DT`, `P_MFST_STAT`, `P_MOSAFANEH`). Reuses the page group SPSS, the LOVs
`LOV_SD_PORTS`, `LOV_COUNTRIES`, `LOV_IMPR`, `LOV_PORT_CONTRACTORS`, `LOV_MFST_TYPES`, `LOV_MFST_STATUS`, `LOV_EDI_STAUS_CODES`,
the application items `P_MFST_TYPE`, `P_SHPG_AGNT_NBR`, `P_JOB_ID`, `G_PORT_CD`, `G_SUPP_TITLE_CD`, `G_LETTER_NBR`, `G_LETTER_DT`
of the SPSS2110 export, the dialog 9001 SUPPORT_ENTRY and the list dialog 9003 LOV_VSSL_BLS.

**Functions (phase 2, user decision 2026-11-30: the drawer of page 2120).** Select the row in its grid (a click also makes that
grid the current block), open the drawer, choose the function. Data functions run on submit; lists, modules and reports open;
support corrections ask for the letter (9001), then open the record with only the field of the function editable; functions
that need data (BL split, X-ray transfer, BL transfer / re-export, group of items, forced container save) open the record dialog
with their own button.

Changed outside the form:
- `LOV_APX` 009 renamed `LOV_SEA_FRGN_PORTS` → `SEA_FOREIGN_PORTS` (SPSS2110 regenerated); 010 adds `LOV_OPEN_MANIFESTS`,
  `LOV_MULTI_CNTNRS`, `LOV_MULTI_BL_ITEMS`.
- `scripts/gen_apex_spss2110.py`: dialog 9003 LOV_VSSL_BLS gets the parameter item `P9003_P_OWNER_NBR` (DSP_OWNER_BLS); the
  SPSS2110 export is regenerated (it also carries the earlier SPSS2110 changes of the same day: no `New` process, the search
  page without ORDER BY / sorting).
- The SPSS2120 search page 212001 also has no ORDER BY and no sort column now (same reason as SPSS2110, user request 2026-11-30).

## 2. Install order

1. `plsql_templates/lov_apx.sql` (**LOV_APX 010**).
2. `plsql/SPSS2120/spss2120_spec.sql`, then `spss2120_body.sql` (**004**) as LIB_APX_USR; direct grants of
   `analysis/SPSS2120/SPSS2120_logic_extraction.md` §3 and §5.3 (SEA_SHPMT, GNRL, REVENUE, ACTIVITY_DB, HIJDATE_DB, DB_JOURNAL,
   SUPPORT_ENTRY and the tables).
3. **`FORMS_APX` 005** (`plsql_templates/forms_apx.sql`, 004 in `rollback/FORMS_APX/v004/`): `apex_error_handler` looks up
   the Text Message `<constraint>_<ORA code>` before `<constraint>`. Needed because `VB_OBYR_FK`, `VC_CT_FK` and `VBI_SGT_FK`
   already hold the ORA-02292 delete texts of SPSS1700 / SPSS1300 / SPSS1200; the SPSS2120 ORA-02291 texts are
   `VB_OBYR_FK_02291`, `VC_CT_FK_02291`, `VBI_SGT_FK_02291` (the first import failed with ORA-00001
   WWV_FLOW_MESSAGES$_UQ). `SUPPORT_ENTRY` 003 compiled (unchanged).
4. Import `apex/f203530_full.sql` (App Builder, application 203530).
5. **Navigation (TODO, menu owner):** a menu entry per manifest type sets `P_MFST_TYPE`; the transshipment-yard entry also sets
   `P_MOSAFANEH` = 1 (e.g. `f?p=&APP_ID.:2120:&SESSION.::NO:2120:P_MFST_TYPE,P_MOSAFANEH:1,1`).
6. **Functions:** the drawer lists the functions of module SPSS2120 in SC_SYSTEM_OBJECTS that the user's roles grant and
   `P2120_ADJ_FUNS` keeps; the function codes must be the EXEC_FUNS codes (`SYS_OS_FILE_NAME`), as in Forms.
7. **SPSS2110 → SPSS2120 (done, SPSS2110 version 003):** CD20_OPEN_DTLS_FRM sets the application items `P_MFST_PORT_CD`,
   `P_MFST_NBR`, `P_MFST_DT`, `P_MFST_STAT` before it opens page 2120 (install SPSS2110 003); a manifest at stage <= 1 gets
   18-810 on page 2110 and 2120 is not opened.
8. **Report (TODO):** ISSUE_SHORT_CERTFY / PRINT_SHORT_CERTFY write VSSL_BL_SHORTAGES and open `<REPORT>_ARD.ARD_<REPORT>` of the
   function's report module; that report is not in the repository yet (its ARD package must be converted first).

## 3. Test after import

Phase 1:
- Search 212001 lists the manifests of the type (stage ≠ 1); open one → header, the add buttons and the grids by type
  (oil: BLs only; type 5: containers only; containers tab only when the frames have containers).
- Type a manifest number: one manifest → queried; several → the search dialog; none → 18-710.
- Select a BL row → the items grid shows its items; "add item" without a selected BL → «اختر البوليصة من قائمة البوالص أولاً».
- BL dialog (link or add): defaults, labels and tabs by type; validations (BL number unique, agent frame room, contractor 18-406,
  foreign port of the country, totals); SAVE → dialog closes, grids refresh, «تم الحفظ بنجاح». PNLTY_STA 2 → status 11.
- Oil BL: barrels ≤ 0 shows 18-885 (the value stays). Container / item / owner dialogs as before.

Phase 2 (functions):
- A function of a record without a selected row: 18-795 (BL) / 18-680 (container) / 18-266 (owner) / «اختر الصنف …»; a record the
  function does not apply to (stage, status, declaration …): «هذه الوظيفة غير متاحة للسجل المختار».
- SUBMIT_BL (stage 2 / 3): 18-261 and stage 4, activity 18-4-41; BL_BACK2AGNT (stage 4 / 6): stage 3; CD35_ACPT_SPCL_BL needs two
  routes; APPROVE_BL_CRCT (stage 6 / 8): 18-252 and stage 5.
- UPDT_ALL_ITEMS_DESC asks 18-279; CANCL_BL_INSTS asks 18-314; CANCEL_BL shows the two notes and asks «سوف يتم إلغاء البوليصة»;
  then status 38 and the containers status 2.
- CRCT_BL_WT (and the other CRCT_* / SUP_CHNG_*): SUPPORT_ENTRY → AGREE → the BL dialog opens with only BL_TOT_KG_WGT editable;
  SAVE journals with the letter and logs 18-4-34. Cancel in 9001 → nothing opens.
- CD40_CRCT_BL_UNLD_DT: the BL dialog with BL_UNLD_DT open; SAVE logs 18-4-6; a second time → 18-50.
- CRRCT_CNTNR: container in a BL under correction → its dialog fully editable; LCL container (type 2) → GOODS_WT only.
- BL_DECOMP (stage 6, several items): DECOMP_BLS = 2 → choose the items of BL 1, «اعتماد أصناف البوليصة», then BL 2; after the
  last round the BLs <seq>.01 / .02 exist, the old BL has status 10 and no items (18-4-31).
- CD50_INSRT_CNTNRS_GRP: new item dialog, fill the item, tick the containers, «إضافة مجموعة الحاويات» → one item per container
  (weights = goods weight of the container); limits 18-780 / 18-785 / 18-790.
- CD55_INSRT_CHASIH_GRP: ITEM_MARK `ABC#100+1#`, SH_COUNT 3 → marks ABC100, ABC101, ABC102.
- TRNFR_BL_TO_ANTHR_MFST: choose the manifest, confirm → the BL, owner, containers and items in the new manifest, the old BL
  status 32. RE_EXPORT_PAYMENT without a manifest → status 34 only.
- CD_04453 (transshipment yard / export): the X-ray reason items open; «تحويل للأشعة» writes VSSL_CNTNR_INSPCTS 5 / 9.
- CD10 / CD30 / CD60 / SHOW_BL_INSTS open the list dialogs 9006 / 9007 / 9003 / 9008 with the rows of the selected record.
- FORCE_SAVE_CNTNR: a container mark refused by CHK_CNTNR_MRK_ENTRY saves (18-5-21); an accepted mark → «الحاوية يمكن تخزينها
  بالطريقة العادية …».

## 4. Uncertain parameters

`work/SPSS2120/step04/uncertain.json` (23 entries). Phase 1: query-only native Form region with `NATIVE_FORM_INIT`; IG link column
to a modal page; `APEX_PAGE.GET_URL` of a modal page opened by `apex.navigation.redirect`; document `apexafterclosedialog` DA;
`NATIVE_CLOSE_WINDOW` with a success message; dialog buttons with `p_button_action SUBMIT` and a PL/SQL condition; Form-region
items in sub-regions. Phase 2: `NATIVE_CHECKBOX` (Checkbox Group) items on a shared LOV (new entry); the click DA on an IG region
(current block) uses the same REGION trigger as the selection-change DA, and the dialog-closed DA filtered on
`dialogPageId == 9001` the same JavaScript client condition as SPSS2110 (existing entries). If the import rejects one of them, tell Claude
Code: each is one place in the generator.

## 5. Changes 2026-12-03 (rule 4c.3i, after the SPSS2110 report "tabs not work")

- **Static IDs without `$`.** The template writes the Static ID into the HTML id, and a jQuery id selector cannot take `$`.
  Renamed in the generator: `CG$M_TAB_1` → `CG_M_TAB_1` (page 2120), `CG$TAB_1` → `CG_TAB_1` and `CG$TAB_PAGE_1` … `_5` →
  `CG_TAB_PAGE_1` … `_5` (dialog 212002). The Forms canvas names stay in the region comments and in the spec. Nothing else
  (JavaScript, CSS, DA selectors) referred to them. The generator also runs the shared `static_ids.fix` / `check`.
- **Tabs Containers** (`CG_M_TAB_1`, `CG_TAB_1`): template options `#DEFAULT#:t-TabsRegion-mod--simple`, as SPSS2110.
- **Static tab pages** `CG_TAB_PAGE_1` … `_5`: template Blank with Attributes (`11621859120066869682`). The grids in
  `CG_M_TAB_1` keep the template they had.
- **Grid Popup LOV**: the generator runs the shared `ig_popup_lov.fix` / `check`. Every grid column has Static ID = its name,
  and a column that receives a value in the row is not Display Only / Query Only.
- Generator: `problems: none`. Spec §3 region tables were rendered again by `build_spec.py`. `f203530_full.sql` still has to be
  rebuilt by the coordinating session.
