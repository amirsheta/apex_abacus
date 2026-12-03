# SPSS3130 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 3130 / 313001.

| Item | Value |
|---|---|
| Form | SPSS3130 (`forms/SPSS/SPSS3130_fmb.xml`) – البوالص المفتوحة والمتروكة - الصادر (function SPSS6100, export manifests MFST_TYPE 2) |
| Component export | `apex/SPSS3130/f345_spss3130.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql`, rebuilt 2026-12-02 (after the Region Display Selector change) by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660` with SUPPORT_ENTRY + every SPSS export up to `apex/SPSS3130/f345_spss3130.sql` (pages added: … 03130, 313001) – 6,301 ids, 74 pages (with the SPSS3140 … 4130 exports), no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate page alias / LOV name |
| Generator | `scripts/gen_apex_spss3130.py` (cloned from `gen_apex_spss2130.py`; design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS3130/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS3130/SPSS3130_apex_page_spec.md` (§14 from `work/SPSS3130/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS3130` **001** – NOT COMPILED (`plsql/SPSS3130/spss3130_spec.sql`, `_body.sql`) |
| Registry | `registry/SPSS3130_registry.sql` (485 objects: MAPPED 78, DROPPED 407) |
| Status | NOT IMPORTED |

## 1. Contents

2 pages: **3130** (query-only manifest header of an export manifest, editable grid VSSL_BLS – update of BL_STA_CD,
BL_CNTNRS_QTY –, read-only grid BL_ITEMS of the selected BL and read-only grid ENTRS_SUM (BL_ITEM_ENTRS_SUM_VW) of the
selected item), the three grids shown as the tabs of a Region Display Selector with Show All, template Tabs Container) and **313001** (search = LOV form LOV_VSSL_MFSTS). Reuses the page group SPSS, the LOVs `LOV_MFST_TYPES`,
`LOV_MFST_STATUS`, `LOV_BL_STATUS`, the application items `P_MFST_PORT_CD`, `P_MFST_NBR`, `P_MFST_DT` (SPSS2120), the
list dialogs 9007 LOV_BL_CNTNRS (SPSS2120), 9009 LOV_VSSL_BL_ITEMS and 9010 LOV_BL_DLVRY (SPSS2130) and the Text Messages
`VB_*` (SPSS2120). New LOV `SPSS3130_MANIFEST_NUMBERS` (2026-12-02: Popup LOV of the manifest number = LOV form
LOV_VSSL_MFSTS, `LOV_APX.LOV_MANIFEST_NUMBERS` of SPSS3120 on the page-3130 items, Additional Outputs); package SPSS3130 002
(PRE_QUERY takes the chosen date). No new message, application item or list dialog.

## 2. Before import

1. Compile `plsql/SPSS3130/spss3130_spec.sql` then `spss3130_body.sql` as LIB_APX_USR (grants: SELECT on VSSL_MFSTS,
   VSSL_BL_ITEMS, PKG_TYPES, VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS, BL_ITEM_ENTRS_SUM_VW, SHPG_AGNTS, SHIPS, SD_PORTS;
   SELECT / UPDATE on VSSL_BLS).
2. The parsing schema reads BL_ITEM_ENTRS_SUM_VW (grid ENTRS_SUM) and calls SPSS3130.IS_QUERY_ONLY in the VSSL_BLS grid SQL.
3. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 3130: the header shows the user's port and manifest type 2. Pick a manifest in the manifest-number Popup LOV: the
  number and date are filled from the row (Additional Outputs) and the manifest is queried at once. Type a number: one export
  manifest → it is queried; none → 18-570; several → the Popup LOV opens to choose the manifest.
- The details are three tabs (البوالص / أصناف البوليصة / إجمالي الإدخالات). Select a BL row: the items tab shows its items;
  select an item: the entry-totals tab shows date, quantity, weight.
- Change BL_STA_CD / BL_CNTNRS_QTY and press SAVE (page 0) or the function TRNFR_TO_LEFT.
- Drawer functions CD5_BL_CNTNRS / CD10_BL_ITEMS / CD20_BL_DLVRY open 9007 / 9009 / 9010 for the selected BL; without a BL:
  «اختر البوليصة من قائمة البوالص أولاً».
- Query-only mode: open page 3130 with `APEX_PAGE.GET_URL(p_page => 3130, p_items => 'P3130_P_QUERY_ONLY,P3130_P_BL_SEQ,P0_PAGE_PK',
  p_values => '1,<bl_seq>,<manifest rowid>')` (page protection C: the URL needs the checksum GET_URL adds) –
  BL_STA_CD / BL_CNTNRS_QTY are read only, only that BL is listed, the drawer is empty.

## 4. Differences from Forms (pending business confirmation)

- **D1** – the manifest type is always 2 (block WHERE / PRE-QUERY); the WNFI `NVL(:PARAMETER.P_MFST_TYPE, 1)` and the
  application item P_MFST_TYPE are not used.
- **D2** – `P_QUERY_ONLY` / `P_BL_SEQ` are hidden page items set in the caller URL (no caller in the repository); a page 0
  CLEAR drops them.
- **D3** – ENTRS_SUM rows are keyed by the entry date (the view has no ROWID).
- BL_STA_CD accepts any of the 38 statuses (no check in Forms).

## 5. Parameters not shown by f345 (check in Page Designer)

- CALL_FUNCTION: APEX_PAGE.GET_URL of a modal page returns javascript:apex.navigation.dialog(...); apex.navigation.redirect runs a javascript: URL (as SPSS2120)
- DA action client-side condition p_client_condition_type EQUALS / p_client_condition_element / p_client_condition_expression (Submit EXECUTE_QUERY only when P2110_MFST_EXISTS = Y; not in f345 / f202604)
- DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)
- IG Selection Change DA on an editable grid (P3130_BL_SEQ from the selected record)
- IG Selection Change DA on the read-only grid BL_ITEMS (P3130_ITEM_SEQ, refresh ENTRS_SUM)
- IG Selection Change DA: p_triggering_element_type REGION + p_bind_event_type 'NATIVE_IG|REGION TYPE|interactivegridselectionchange' (21.2 export form; not in f345)
- IG column read-only condition EXPRESSION / PLSQL (p_readonly_for_each_row false: one test for the grid - FORM.PRE-FORM P_QUERY_ONLY = 1)
- IG link column to a modal page (p_link_target f?p=...): APEX opens it as a dialog
- IG region display condition EXPRESSION in a Tabs Container (as SPSS2110 VSSL_PSNGR_STATS)
- IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)
- NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 (as SPSS1600 / IMPR1140)
- NATIVE_SET_VALUE attributes 01 / 02 / 05 / 09 (not in f345; as IMPR1110)
- NATIVE_SUBMIT_PAGE attributes 01 / 02 (f202604 shows the same pair for DELETE)
- Popup LOV p_attribute_04 Manual Entry Y / p_attribute_05 Search As You Type Y (f202604 shows 04 N / 05 Y; the Forms key item is also typed)
- create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- editable IG with p_edit_operations u only (no add / delete row) and a Select List column on a shared LOV
- p_read_only_when2 => PLSQL with p_read_only_when_type => EXPRESSION (f345 shows the pattern only for p_display_when)
- query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT
- Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD (Mode) / 02 Y (Include Show All) / 03 N (Remember Last Selection) - f202604 DCLN2150 shows only 02 = N; region template Tabs Container on a selector region (no example); p_include_in_reg_disp_sel_yn on the detail regions; cg-rds has no rule in f345
