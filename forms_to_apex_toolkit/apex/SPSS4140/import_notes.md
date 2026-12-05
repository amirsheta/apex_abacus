# SPSS4140 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect page 4140.

| Item | Value |
|---|---|
| Form | SPSS4140 (`forms/SPSS/SPSS4140_fmb.xml`) – أصناف وحاويات طلب التخزين الواردة من الساحة الجمركية (opened by SPSS4120 OPEN_OUT_ITEMS) |
| Component export | `apex/SPSS4140/f345_spss4140.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + every SPSS export up to SPSS4130 + SPSS4140), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 <SUPPORT_ENTRY + SPSS exports in order> apex/SPSS4140/f345_spss4140.sql` – 6,402 ids, 72 pages, no duplicate id |
| Generator | `scripts/gen_apex_spss4140.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS4140/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS4140/SPSS4140_apex_page_spec.md` (§14 from `work/SPSS4140/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS4140` **001** – NOT COMPILED (`plsql/SPSS4140/spss4140_spec.sql`, `_body.sql`) |
| Shared package | `LIB_APX_USR.LOV_APX` **024** (`plsql_templates/lov_apx.sql`, new `LOV_STORAGE_REQUEST_BLS`, `LOV_BA_ALTERNATE_CNTNRS`; previous `rollback/LOV_APX/v023/`) |
| Registry | `registry/SPSS4140_registry.sql` (612 objects: MAPPED 144, DROPPED 468) |
| Footer date | page 4140: 05-12-2026 13:41 (`registry/page_updates.json`) |
| Status | NOT IMPORTED |

## 1. Contents

1 page: **4140** – query-only Form region BA_STRG_REQS (the caller's request) with the page item «الحاوية البديلة»
(`P4140_NEW_CNTNR_SEQ`) + Tabs Container CG$M_TAB_1 (Static ID `CG_M_TAB_1`) with the editable grids BA_STRG_REQ_ITEMS
(attach / detach manifest BLs) and BA_STRG_CNTNRS (alternate containers), and the four side-menu functions
(`CNTNR_UNPACK`, `ADD_NEW_CNTNR`, `MV_ALL_ITEMS_TO_NEW_CNTNR`, `MV_ITEM_TO_NEW_CNTNR`). New shared LOVs
`SPSS4140_MANIFEST_NUMBERS`, `LOV_STORAGE_REQUEST_BLS`, `SPSS4140_BL_ITEMS`, `LOV_BA_ALTERNATE_CNTNRS`; 8 new Text
Messages, 9 reused from SPSS4130 (spec §11). Reuses the page group SPSS and the LOVs `LOV_REQUEST_STATUS`,
`LOV_BA_GDS_ORIGINS`, `LOV_BA_DIRECTION_TYPES`, `LOV_CNTNR_TYPES`, `LOV_MFST_TYPES`.

## 2. Before import

1. Compile `plsql_templates/lov_apx.sql` (LOV_APX 024) as LIB_APX_USR (grants: SELECT on VSSL_BLS, BL_OWNERS, BA_STRG_CNTNRS).
2. Compile `plsql/SPSS4140/spss4140_spec.sql` then `spss4140_body.sql` as LIB_APX_USR (grants: SELECT on BA_STRG_REQS,
   SD_PORTS, VSSL_MFSTS, BL_OWNERS, CNTNR_TYPES, SEA_GOODS_TYPES, PKG_TYPES, VSSL_CNTNRS, VSSL_CNTNR_INSPCTS,
   BL_ITEM_ENTRIES; SELECT / UPDATE on VSSL_BLS, VSSL_BL_ITEMS; SELECT / INSERT / UPDATE / DELETE on BA_STRG_REQ_ITEMS,
   BA_STRG_CNTNRS; EXECUTE on ACTIVITY_DB). The parsing schema reads the grid queries' tables.
3. SC_SYSTEM_OBJECTS: the module of SPSS4120 function OPEN_OUT_ITEMS must have `SYS_OS_FILE_NAME = 'SPSS4140'`; the four
   functions of SPSS4140 must be in its TMPLT function list (Page Functions drawer).
4. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- In SPSS4120 open a request with goods origin 1 and run OPEN_OUT_ITEMS: page 4140 shows the request (read only), tabs «أصناف الطلب» and «الحاويات بالطلب».
- Items: add a row – manifest type defaults to 1; pick a manifest (date, vessel, voyage, arrival filled), pick a BL (BL number, item count, weight and the first item filled). SAVE → one row per storable BL item, the vessel containers copied to the containers tab, BL status 7 / 1, activity 18-4-11. A second manifest of the same type → 18-260; an invalid BL → the IS_BL_VALID message.
- Delete an item row → the whole BL is detached (activity 18-4-12); BL status 33 → 18-317; a partly taken-out item → refused.
- Functions: select a container of status 1 and run CNTNR_UNPACK → confirm 18-72 → 18-71, an «حاوية فارغة» item appears. Run ADD_NEW_CNTNR → a new containers row; fill it and SAVE (status 3). Pick «الحاوية البديلة», select the unpacked container and run MV_ALL_ITEMS_TO_NEW_CNTNR → 18-77 (or 18-78 when too heavy); select an item and run MV_ITEM_TO_NEW_CNTNR → confirm 18-74.
- Containers of status 1 / 2 are read only; a request with status 4 / 6 → grids read only, SAVE / functions refused.
- CREATE / DELETE on page 0 → refusal messages. Open page 4140 from the menu (no parameters): empty header, no tabs.

## 4. Differences from Forms

Spec §13 D1–D10.

## 5. Parameters not shown by f345 (check in Page Designer)

- IG Popup LOV column p_attribute_10 Additional Outputs LOV_COLUMN:GRID_COLUMN (as SPSS2110)
- IG Select List column on a shared LOV without null entry (MFST_TYPE; as SPSS2110 VISA_TYPE_CD)
- IG Selection Change DA: p_triggering_element_type REGION + p_bind_event_type 'NATIVE_IG|REGION TYPE|interactivegridselectionchange' (21.2 export form; not in f345)
- IG column Custom Attributes p_item_attributes readonly tabindex="-1" (Text Field set by Additional Outputs / a column DA; as SPSS2110)
- IG column default from a page item: p_default_type => ITEM + p_default_expression (as IMPR1140)
- IG column read-only condition EXPRESSION / PLSQL: p_readonly_for_each_row false = one test for the grid (MAKE_BLOCK_QUERY_ONLY for REQ_STA_CD 4 / 6), true = per row (container status <> 3; as SPSS3140)
- IG popup LOV column on a shared LOV: p_lov_type => SHARED + p_lov_id (f345 shows only SQL_QUERY; IMPR1120 / IMPR1140 / SPSS2110 use it)
- IG popup LOV column with a cascading parent column (p_lov_cascade_parent_items, p_ajax_items_to_submit; as SPSS2110)
- IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)
- NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 (as SPSS1600 / IMPR1140)
- NATIVE_SET_VALUE attributes 01 / 02 / 05 / 09 (not in f345; as IMPR1110)
- create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- decimal grid columns (4 decimals): Text Field on NUMBER data without the number_only class (the page 0 handler keeps digits only), as SPSS4121
- editable IG with p_edit_operations i:d (BA_STRG_REQ_ITEMS: add / delete rows, existing rows not editable)
- grid column DA (Change of a column) with NATIVE_EXECUTE_PLSQL_CODE returning display-only columns (BL_NBR ... VSSL_PKG_TYPE_DESC, VSSL_CNTNR_TYPE)
- query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT
- shared LOV p_source_type 'FUNC_BODY_RETURNING_SQL' with the function body in p_lov_query (no function-body LOV in f345 or the real 21.2 export f202604; p_function_body_language left out = PL/SQL)
- wwv_flow_api.create_message (Text Message; f345 has none; IMPR1110 / IMPR1120 / IMPR1140 use it) - p_message_language ar-sa
