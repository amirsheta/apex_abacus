# SPSS2220 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 2220 / 222001.

| Item | Value |
|---|---|
| Form | SPSS2220 (`forms/SPSS/SPSS2220_fmb.xml`) – الاستعلام عن رحلات النقل (function SPSS6200) |
| Component export | `apex/SPSS2220/f345_spss2220.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110 … SPSS2151 + SPSS2210 + SPSS2220), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660` with every SPSS export up to `apex/SPSS2220/f345_spss2220.sql` (pages added: … 02220, 222001) – 4,741 ids, 52 pages, no duplicate, no undefined id, no duplicate page alias |
| Generator | `scripts/gen_apex_spss2220.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2220/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2220/SPSS2220_apex_page_spec.md` (§14 from `work/SPSS2220/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS2220` **002** – NOT COMPILED (002: default port P_CURR_PORT_CD instead of 30; 001 in `rollback/SPSS2220/v001/`) (`plsql/SPSS2220/spss2220_spec.sql`, `_body.sql`) |
| Registry | `registry/SPSS2220_registry.sql` (450 objects: MAPPED 61, DROPPED 389) |
| Status | NOT IMPORTED |

## 1. Contents

**2026-12-02:** the detail grids TRNFR_MFSTS / TRNFR_ITEMS are the tabs of a Region Display Selector with Show All (template Tabs Container, region `TRNF_LTRS_DETAILS`), user rule 2026-12-02 (CLAUDE.md 4c.3g); no other change, no id renumbered.

2 pages: **2220** (query-only voyage header on SHPMTS_TRNFR_LETRS, read-only grid TRNFR_MFSTS of the voyage, read-only grid
TRNFR_ITEMS of the selected manifest) and **222001** (search = LOV form LOV_SEA_TRNFR_VYGS). Reuses the page group SPSS, the LOV
`LOV_SD_PORTS` (SPSS1900) and the list dialogs 9007 LOV_BL_CNTNRS (SPSS2120), 9009 LOV_VSSL_BL_ITEMS and 9010 LOV_BL_DLVRY
(SPSS2130). No new LOV, Text Message, application item or dialog.

## 2. Before import

1. Compile `plsql/SPSS2220/spss2220_spec.sql` then `spss2220_body.sql` as LIB_APX_USR (grants: SELECT on SHPMTS_TRNFR_LETRS,
   SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, SD_PORTS).
2. The parsing schema reads SHPMTS_TRNFR_*, VSSL_MFSTS, SHIPS, SHPG_AGNTS, VSSL_BL_ITEMS, VSSL_CNTNRS, VSSL_BLS, BL_OWNERS, SD_PORTS.
3. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 2220: the user's port (P_CURR_PORT_CD) and its name are shown. Type a voyage number: one voyage → it is queried (header dates, its manifests);
  none → 18-550; several → the search dialog 222001 opens with the voyages of that number.
- SEARCH (page 0): the voyages of the port (the user's port when empty); the voyage number opens it.
- Select a manifest row: the items grid shows its transferred BL items. Select an item row, then the drawer functions
  CD5_BL_CNTNRS / CD10_BL_ITEMS / CD20_BL_DLVRY open 9007 / 9009 / 9010 for its BL; without an item:
  «اختر صنف البوليصة من قائمة الأصناف أولاً»; CD5 for a BL without containers: «لا توجد حاويات لهذه البوليصة».
- SAVE / TRNFR_TO_LEFT: «لا توجد تعديلات للحفظ - هذه الشاشة للاستعلام فقط». DELETE: «لا يمكن حذف هذا السجل».
- The event names assume SC_SYSTEM_OBJECTS.SYS_OS_FILE_NAME = the Forms codes (as SPSS2120 / SPSS2130).

## 4. Differences from Forms

Deviations D1–D5 of the page spec §11: D2 decided by the user (2026-12-01) – default port P_CURR_PORT_CD instead of the Forms
literal 30, also as the fallback of the voyage list; pending business confirmation: grid selection = current record; SAVE message; POST-QUERY "not found" messages not shown; CD5 message instead of a disabled entry.

## 5. Parameters not shown by f345 (check in Page Designer)

- CALL_FUNCTION: APEX_PAGE.GET_URL of a modal page returns javascript:apex.navigation.dialog(...); apex.navigation.redirect runs a javascript: URL (as SPSS2120 / SPSS2130)
- DA action client-side condition p_client_condition_type EQUALS / p_client_condition_element / p_client_condition_expression (Submit EXECUTE_QUERY only when P2110_MFST_EXISTS = Y; not in f345 / f202604)
- DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)
- IG Selection Change DA on a read-only grid (P2220_TRNFR_MFSTS_ROW_ID / _ITEMS_ROW_ID from the selected record)
- IG Selection Change DA: p_triggering_element_type REGION + p_bind_event_type 'NATIVE_IG|REGION TYPE|interactivegridselectionchange' (21.2 export form; not in f345)
- IG link column to a modal page (p_link_target f?p=...): APEX opens it as a dialog
- IG region display condition EXPRESSION in a Tabs Container (as SPSS2110 VSSL_PSNGR_STATS)
- NATIVE_SET_VALUE attributes 01 / 02 / 05 / 09 (not in f345; as IMPR1110)
- NATIVE_SUBMIT_PAGE attributes 01 / 02 (f202604 shows the same pair for DELETE)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- p_read_only_when2 => PLSQL with p_read_only_when_type => EXPRESSION (f345 shows the pattern only for p_display_when)
- query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT
- Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD (Mode) / 02 Y (Include Show All) / 03 N (Remember Last Selection) - f202604 DCLN2150 shows only 02 = N; region template Tabs Container on a selector region (no example); p_include_in_reg_disp_sel_yn on the detail regions; cg-rds has no rule in f345
