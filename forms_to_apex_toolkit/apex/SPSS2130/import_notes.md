# SPSS2130 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 2130 / 213001 / 9009 / 9010.

| Item | Value |
|---|---|
| Form | SPSS2130 (`forms/SPSS/SPSS2130_fmb.xml`) – البوالص المفتوحة والمتروكة (function SPSS6100) |
| Component export | `apex/SPSS2130/f345_spss2130.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110 + SPSS2120 + SPSS2130), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql apex/SPSS1700/f345_spss1700.sql apex/SPSS1800/f345_spss1800.sql apex/SPSS1900/f345_spss1900.sql apex/SPSS2110/f345_spss2110.sql apex/SPSS2120/f345_spss2120.sql apex/SPSS2130/f345_spss2130.sql` – 3,802 ids, 38 pages, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate LOV / page alias |
| Generator | `scripts/gen_apex_spss2130.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2130/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2130/SPSS2130_apex_page_spec.md` (§14 from `work/SPSS2130/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS2130` **002** – NOT COMPILED (002: menu type instead of MFST_TYPE 1; 001 in `rollback/SPSS2130/v001/`) (`plsql/SPSS2130/spss2130_spec.sql`, `_body.sql`) |
| Registry | `registry/SPSS2130_registry.sql` (472 objects: MAPPED 74, DROPPED 398) |
| Status | NOT IMPORTED |

## 1. Contents

**2026-12-02:** the detail grids VSSL_BLS / BL_ITEMS are the tabs of a Region Display Selector with Show All (template Tabs Container, region `VSSL_MFSTS_DETAILS`), user rule 2026-12-02 (CLAUDE.md 4c.3g); no other change, no id renumbered.

4 pages: **2130** (query-only manifest header, editable grid VSSL_BLS – update of BL_STA_CD, BL_CNTNRS_QTY, OPERATION_YARD_IN –
and the read-only grid BL_ITEMS of the selected BL), **213001** (search = LOV form LOV_VSSL_MFSTS), the read-only list dialogs
**9009** LOV_VSSL_BL_ITEMS and **9010** LOV_BL_DLVRY. Reuses the page group SPSS, the LOVs `LOV_MFST_TYPES`, `LOV_MFST_STATUS`,
`LOV_BL_STATUS`, the application items `P_MFST_PORT_CD`, `P_MFST_NBR`, `P_MFST_DT` (SPSS2120) and `P_MFST_TYPE` (SPSS2110), the
list dialog 9007 LOV_BL_CNTNRS (SPSS2120) and the Text Messages `VB_*` (SPSS2120). No new LOV, message or application item.

## 2. Before import

1. Compile `plsql/SPSS2130/spss2130_spec.sql` then `spss2130_body.sql` as LIB_APX_USR (grants: SELECT on VSSL_MFSTS, VSSL_BL_ITEMS, PKG_TYPES,
   VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS, SHPG_AGNTS, SHIPS, SD_PORTS; SELECT / UPDATE on VSSL_BLS).
2. The parsing schema reads SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, IMPORTERS (dialog 9010) and VSSL_MFSTS.MFST_YEAR (page 213001).
3. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 2130: the header shows the user's port and MFST_TYPE NVL(P_MFST_TYPE, 1). Type a manifest number: one manifest → it is
  queried; none → 18-570; several → the search dialog 213001 opens with the manifests of that number.
- Select a BL row: the items grid shows its items. Change BL_STA_CD / BL_CNTNRS_QTY / OPERATION_YARD_IN (DD-MM-YYYY HH24:MI:SS)
  and press SAVE (page 0) or the function TRNFR_TO_LEFT.
- Drawer functions CD5_BL_CNTNRS / CD10_BL_ITEMS / CD20_BL_DLVRY open 9007 / 9009 / 9010 for the selected BL; without a BL:
  «اختر البوليصة من قائمة البوالص أولاً». The event names assume SC_SYSTEM_OBJECTS.SYS_OS_FILE_NAME = the Forms codes (as SPSS2120).

## 4. Differences from Forms

- Deviation (user decision 2026-11-30): the manifest is queried with the menu type (typed number and search page); the
  Forms PRE-QUERY forced MFST_TYPE 1, so a menu entry with another P_MFST_TYPE never found its manifest.
- Deviation (user decision 2026-11-30): the unit column (وحدة) of the items is filled from PKG_TYPES; Forms never called
  CGFK$QRY_BL_ITEMS_VBI_PT_FK, so it was empty there.
- BL_STA_CD accepts any of the 38 statuses (no check in Forms).

## 5. Parameters not shown by f345 (check in Page Designer)

- CALL_FUNCTION: APEX_PAGE.GET_URL of a modal page returns javascript:apex.navigation.dialog(...); apex.navigation.redirect runs a javascript: URL (as SPSS2120)
- DA action client-side condition p_client_condition_type EQUALS / p_client_condition_element / p_client_condition_expression (Submit EXECUTE_QUERY only when P2110_MFST_EXISTS = Y; not in f345 / f202604)
- DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)
- IG Selection Change DA on an editable grid (P2130_BL_SEQ from the selected record)
- IG Selection Change DA: p_triggering_element_type REGION + p_bind_event_type 'NATIVE_IG|REGION TYPE|interactivegridselectionchange' (21.2 export form; not in f345)
- IG link column to a modal page (p_link_target f?p=...): APEX opens it as a dialog
- IG region display condition EXPRESSION in a Tabs Container (as SPSS2110 VSSL_PSNGR_STATS)
- IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)
- NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 (as SPSS1600 / IMPR1140)
- NATIVE_SET_VALUE attributes 01 / 02 / 05 / 09 (not in f345; as IMPR1110)
- NATIVE_SUBMIT_PAGE attributes 01 / 02 (f202604 shows the same pair for DELETE)
- button DA: p_triggering_button_id (as page 113001 SEARCH; IMPR1110 uses it)
- create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- editable IG with p_edit_operations u only (no add / delete row) and a Select List column on a shared LOV
- p_read_only_when2 => PLSQL with p_read_only_when_type => EXPRESSION (f345 shows the pattern only for p_display_when)
- query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT
- Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD (Mode) / 02 Y (Include Show All) / 03 N (Remember Last Selection) - f202604 DCLN2150 shows only 02 = N; region template Tabs Container on a selector region (no example); p_include_in_reg_disp_sel_yn on the detail regions; cg-rds has no rule in f345
