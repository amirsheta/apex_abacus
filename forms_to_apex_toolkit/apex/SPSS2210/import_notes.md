# SPSS2210 – import notes (step 04, phases 1 + 2)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 2210, 221001 – 221004 and 9011 – 9013.

| Item | Value |
|---|---|
| Form | SPSS2210 (`forms/SPSS/SPSS2210_fmb.xml`) – رحلات نقل البضائع بين الجمارك البحرية والميناء الجاف |
| Component export | `apex/SPSS2210/f345_spss2210.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql`, rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660` with every SPSS export up to `apex/SPSS2210/f345_spss2210.sql` (pages added: … 02210, 221001, 221002, 221003, 221004, 09011, 09012, 09013) |
| Generator | `scripts/gen_apex_spss2210.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2210/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2210/SPSS2210_apex_page_spec.md` (§14 from `work/SPSS2210/step03/build_trace.py`) |
| Packages | `LIB_APX_USR.SPSS2210` **002** (001 in `rollback/SPSS2210/v001/`) – NOT COMPILED (`plsql/SPSS2210/spss2210_spec.sql`, `_body.sql`); `LIB_APX_USR.LOV_APX` **011** (`plsql_templates/lov_apx.sql`, 010 in `rollback/LOV_APX/v010/`) |
| Also changed | `apex/SPSS2120/f345_spss2120.sql` regenerated: LOV `LOV_OPEN_MANIFESTS` now calls `LOV_APX.VESSEL_MANIFESTS(..., P_OPEN_ONLY => 'Y')` (the only difference) |
| Registry | `registry/SPSS2210_registry.sql` (730 objects: MAPPED 210, DROPPED 520) |
| Status | NOT IMPORTED |

## 2026-12-03 - Tabs and grid Popup LOV standard (CLAUDE.md 3i)

- Static IDs without `$`: Tabs Container `CG$M_TAB_1` → `CG_M_TAB_1`, tab page `CG$M_TAB_1_PAGE_3` → `CG_M_TAB_1_PAGE_3`
  (the Forms names stay in the comments; jQuery id selectors cannot take `$`, the tabs did not switch on SPSS2110).
- Tabs Container template options `#DEFAULT#:t-TabsRegion-mod--simple`; the static tab page الحاويات uses the template
  Blank with Attributes (11621859120066869682). The grids in the tabs and the DUMMY sub-region keep their template.
- The generator applies `ig_popup_lov` (every grid column has Static ID = its name; a column that receives a value in
  the row is not Display Only / Query Only) and `static_ids` (fix + check). Re-import with the full application
  `apex/f203530_full.sql`.

## 1. Contents

- Page **2210**: hero, Form region SHPMTS_TRNFR_LETRS (create / update; delete refused), add buttons, Tabs Container with
  the grids SHPMTS_TRNFR_MFSTS (المانفيست), SHPMTS_TRNFR_ITEMS (البوالص of the selected manifest), the container tab (DUMMY:
  container mark + attach / detach buttons, grid SHPMTS_TRNFR_ITEMS_CNTNR) and TRNFR_MTHDS (وسيلة النقل).
- Page **221001**: search of every voyage. Dialogs **221002** (transfer manifest), **221003** (BL of the manifest:
  حفظ attaches every item of the BL, حذف detaches the BL), **221004** (transport method).
- Shared: application item `P_VYG_OPRTN`; LOVs `LOV_TRNFR_VYG_STATUS`, `LOV_TRNSPORT_METHOD`, `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS`;
  12 Text Messages. Reuses page group SPSS and LOV_SD_PORTS, LOV_SHPMT_TYPE, LOV_EDI_STAUS_CODES.
- **Phase 2 (functions):** the drawer lists the functions of the voyage (P2210_ADJ_FUNS): status changes (TRNFR2REVIEW,
  ACCEPT_VYG, REJECT_VYG, BACK4CRRCT, TRNFR2DEST, ADD_VYG_BLS, RE_OPEN_VYG_BLS, RE_OPEN_ADD_VYG_BLS), the lists 9011 – 9013
  (DSP_BLS, DSP_SHRTG_BLS, DSP_CNTNRS, DSP_CHASIH), reports (PRINT_VYG, PRINT_VYG_MFST, PRINT_TRNMNF – ARD link) and module
  calls (REVIW_BL, CD45_OPEN_JRNLS_FRM, OPEN_VSSL_DTLS). Container tab: Checkbox Group of the containers of the selected
  manifest + «إضافة بوالص الحاويات المختارة» (LOV button of Forms). New LOV `LOV_CNTNRS_MULTI_SEL`.

## 2. Before import

1. Compile `plsql_templates/lov_apx.sql` (LOV_APX 011 – **before** importing, SPSS2120 now calls VESSEL_MANIFESTS).
2. Compile `plsql/SPSS2210/spss2210_spec.sql` then `spss2210_body.sql` as LIB_APX_USR. Grants needed by LIB_APX_USR:
   SELECT / INSERT / UPDATE on SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, TRNFR_MTHDS; SELECT / INSERT / DELETE on
   SHPMTS_TRNFR_ITEMS; SELECT / UPDATE on VSSL_BLS, VSSL_BL_ITEMS; SELECT on VSSL_MFSTS, VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS,
   SHPG_AGNTS, SHIPS, SD_PORTS, SEA_GOODS_TYPES, SC_PORT_SETTING; EXECUTE on ACTIVITY_DB, SEA_SHPMT, REVENUE, HIJDATE_DB.
   Check the signatures of `SEA_SHPMT.SET_AME_TRNSFER_DATA(vyg_nbr, vyg_dt, vyg_mfst_nbr, vyg_mfst_dt)` and
   `REVENUE.GET_FISCAL_YEAR_START(date, error OUT)` (not in the repository). Phase 2: EXECUTE on the DB procedures
   `SET_DEST_PORT_CD(srce_port, vyg_nbr, vyg_dt, dest_port)`, `RE_OPEN_VYG_BILLS(srce_port, vyg_nbr, vyg_dt)`,
   `RE_OPEN_ADD_VYG_BLS(srce_port, vyg_nbr, vyg_dt)` (not in the repository; called as in Forms), SELECT on SC_SYSTEM_OBJECTS.
3. The parsing schema reads the grid tables (as above) and CG_REF_CODES.
4. Import `apex/f203530_full.sql` only. Set the menu link of SPSS2210 with `P_VYG_OPRTN` (1 or 2; empty = 2).

## 3. How to test

- Open 2210 with no record: SRCE_PORT_CD free (P_VYG_OPRTN 2), DEST_PORT_CD = the user's port and locked. Type an existing
  voyage number → it is queried; a missing one → 18-44; a number used twice → search dialog.
- New voyage: VYG_DT more than 5 days ahead → 18-46; more than 60 days back → warning 18-247; unloading before arrival →
  18-49. Page 0 حفظ → VYG_NBR = next number of the fiscal year, ACTIVITY 18-12-1.
- Tab المانفيست: add a transfer manifest (vessel manifest typed or chosen in the list; the ship / agent / dates appear);
  the same number twice in the voyage → «تم إدخال نفس رقم مانفيست النقل بتاريخ ...».
- Select a manifest, tab البوالص: add a BL (list of open BLs for the destination port) – every item of the BL appears in
  the grid, the BL status becomes 8 (or 21 in another port); delete it → status back to 1.
- Tab الحاويات: type a container mark (format «ABCD 1234…») → attach; select a grid row → فصل → confirm → detach.
- Shipping-agent user (V_USR_TYPE 3) on a status other than 1 / 3, or any user on status 4 / 6 / 7: the header is read
  only, حذف / فصل are hidden.

- Functions: click the manifests grid, open the drawer – only the functions of the status appear (e.g. status 1:
  التقديم للمراجعة); choose it → confirm text of the shared containers with BLs outside the voyage (if any) → status 2
  (22 at the destination). As a manifest employee on status 2: قبول / رفض. ACCEPT_VYG without BLs → 18-243.
- DSP_BLS from the manifests grid → dialog 9011 with that manifest only; from the header → every BL of the voyage.
  From the items grid → «هذه الوظيفة غير متاحة من هذا الجزء من الشاشة».
- PRINT_VYG → a new tab with the ARD link (needs the report package: not converted yet). REVIW_BL → page 2120 on the
  vessel manifest of the selected transfer manifest.
- Container tab: select a manifest, tick containers in the list, «إضافة بوالص الحاويات المختارة» → their open BLs are
  attached and «تم إضافة جميع البوالص المربوطة على الحاويات المختارة إلى الرحلة بنجاح».

## 4. Deviations from Forms (SUGGESTION, business decision)

- **D1** Detail blocks as list + modal dialog (SPSS2120 layout, user decision 2026-11-30).
- **D2** The items / containers tabs follow the manifest selected in the manifests grid (Forms: the current record).
- **D3** A typed transfer manifest number that already exists in the voyage is refused by PRE-INSERT (Forms queried it);
  open the existing one from the list.
- **D4** Dialog 221003 shows the first item of the chosen BL (BL_ITEMS_LOV_BUT not converted): ON-INSERT attaches every
  item of the BL anyway, as Forms.
- **D5** ON-DELETE of a BL that is not in status 8 / 21 shows 18-244 as an error (Forms showed it and deleted nothing).
- **D6** The VYG_DT warning 18-247 is a JavaScript alert after the FOS call.
- **D7** The drawer is filtered at voyage level; the block rules of ADJ_FUNS (cursor block, current BL) are checked when
  a function is chosen («هذه الوظيفة غير متاحة …») – SPSS2120 phase-2 decision.
- **D8** CHK_MANY_BLS_CNTNRS: one confirm listing every container (Forms: one per container and voyage item).
- **D9** TRNFR2DEST: an error of SET_DEST_PORT_CD stops the function with the error (Forms showed «others» and the error
  text and kept the status).
- **D10** LOV_CNTNRS_MULTI_SEL (missing source): containers only; BLs without a container cannot be chosen there (they are
  added one by one in the BL dialog).
- **D11** DSP_SHRTG_BLS shows the same list as DSP_BLS (P_SHRTG_BLS is not a parameter of LOV_TRNFR_BLS).

## 5. Parameters not shown by f345 (check in Page Designer)

See `work/SPSS2210/step04/uncertain.json` (same list as SPSS2120): IG selection-change DAs, Tabs Container children,
Form items in a context sub-region, Close Dialog with a success message, Read Only PL/SQL expressions, function-body
LOVs, DA client conditions. Display-only LOV items set by FOS in 221003 (SHPMT_TYPE_CD, VBI_EDI_STA_CD) may show the code
instead of the meaning until the dialog is reopened – check. Phase 2: the Checkbox Group P2210_SELECTED_CNTNRS with
cascading parent items (refreshed by the Set Value of the manifest selection), the reports' ARD packages (TODO: the report
of PRINT_VYG / PRINT_VYG_MFST is probably SPSS8210 – parameters P_SRCE_PORT_CD, P_VYG_NBR, P_VYG_DT, P_VYG_MAN_NBR,
P_VYG_MAN_DT; confirm with SC_SYSTEM_OBJECTS.FUN_MODULE).
