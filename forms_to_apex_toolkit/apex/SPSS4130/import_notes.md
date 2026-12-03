# SPSS4130 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect page 4130.

| Item | Value |
|---|---|
| Form | SPSS4130 (`forms/SPSS/SPSS4130_fmb.xml`) – حاويات وأصناف طلب التخزين بمنطقة الإيداع (opened by SPSS4120 OPEN_IN_ITEMS) |
| Component export | `apex/SPSS4130/f345_spss4130.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + every SPSS export up to SPSS4121 + SPSS4130), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 <SUPPORT_ENTRY + SPSS exports in order> apex/SPSS4130/f345_spss4130.sql` – 6,172 ids, 72 pages, no duplicate id |
| Generator | `scripts/gen_apex_spss4130.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS4130/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS4130/SPSS4130_apex_page_spec.md` (§14 from `work/SPSS4130/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS4130` **001** – NOT COMPILED (`plsql/SPSS4130/spss4130_spec.sql`, `_body.sql`) |
| Shared package | `LIB_APX_USR.LOV_APX` **016** (`plsql_templates/lov_apx.sql`, new `LOV_BA_STRG_CNTNRS`; previous `rollback/LOV_APX/v015/`) |
| Registry | `registry/SPSS4130_registry.sql` (531 objects: MAPPED 98, DROPPED 433) |
| Status | NOT IMPORTED |

## 1. Contents

1 page: **4130** – query-only Form region BA_STRG_REQS (the caller's request) + Tabs Container CG$M_TAB_1 (Static ID `CG_M_TAB_1`) with the
editable grids BA_STRG_CNTNRS (add / delete containers) and BA_STRG_REQ_ITEMS (add / change / delete items). New shared
LOV `LOV_BA_STRG_CNTNRS`, 11 Text Messages (spec §11). Reuses the page group SPSS and the LOVs `LOV_REQUEST_STATUS`,
`LOV_BA_GDS_ORIGINS`, `LOV_BA_DIRECTION_TYPES`, `LOV_CNTNR_TYPES`, `LOV_SEA_GOODS_TYPES`, `LOV_PKG_TYPES`.

## 2. Before import

1. Compile `plsql_templates/lov_apx.sql` (LOV_APX 016) as LIB_APX_USR (grant: SELECT on BA_STRG_CNTNRS).
2. Compile `plsql/SPSS4130/spss4130_spec.sql` then `spss4130_body.sql` as LIB_APX_USR (grants: SELECT on BA_STRG_REQS,
   SD_PORTS, CNTNR_TYPES, SEA_GOODS_TYPES, PKG_TYPES; SELECT / INSERT / DELETE on BA_STRG_CNTNRS; SELECT / INSERT / UPDATE /
   DELETE on BA_STRG_REQ_ITEMS; EXECUTE on ACTIVITY_DB). The parsing schema reads the grid queries' tables.
3. SC_SYSTEM_OBJECTS: the module of SPSS4120 function OPEN_IN_ITEMS must have `SYS_OS_FILE_NAME = 'SPSS4130'`.
4. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- In SPSS4120 open a request with goods origin 2 or 3 and run OPEN_IN_ITEMS: page 4130 shows the request (read only), tab «الحاويات بالطلب» and tab «أصناف الطلب».
- Containers: add a row, mark `ABCD 12345` (a wrong mark → «رقم الحاوية غير صحيح»), pick a type → name and tare weight filled; tare below the type minimum → message; goods weight 0 → 18-62. SAVE → sequence 1, 2 …
- Items: pick a goods type with MARK_REQ → package type 2 «وحدة», quantity 1, mark required; pick a container from the list → its mark. SAVE → item sequence, balances = quantity / weight, activity rows 18-9-1; change → 18-9-2; delete → 18-9-3.
- Delete a container that has items → Text Message SRI_BSC_FK. A request with status 4 or 6 → grids read only, SAVE refused.
- CREATE / DELETE on page 0 → refusal messages. Open page 4130 from the menu (no parameters): empty header, no tabs.

## 4. Differences from Forms

Spec §13 D1–D7.

## 5. Parameters not shown by f345 (check in Page Designer)

- IG column read-only condition EXPRESSION / PLSQL with p_readonly_for_each_row false (one test for the grid - MAKE_BLOCK_QUERY_ONLY for REQ_STA_CD 4 / 6, as SPSS3120)
- IG popup LOV column on a shared LOV: p_lov_type => SHARED + p_lov_id (f345 shows only SQL_QUERY; IMPR1120 / IMPR1140 / SPSS2110 use it)
- IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)
- NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 (as SPSS1600 / IMPR1140)
- create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- decimal grid columns (4 decimals): Text Field on NUMBER data without the number_only class (the page 0 handler keeps digits only), as SPSS4121
- editable IG with p_edit_operations i:d (BA_STRG_CNTNRS: add / delete rows, existing rows not editable)
- grid column DA (Change of a column) with NATIVE_EXECUTE_PLSQL_CODE returning display-only columns (STRD_CNTNR_TYPE, STRG_GDS_TYPE_DESC, STRG_PKG_TYPE_DESC, L_BSC_CNTNR_MRK)
- query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT
- shared LOV p_source_type 'FUNC_BODY_RETURNING_SQL' with the function body in p_lov_query (no function-body LOV in f345 or the real 21.2 export f202604; p_function_body_language left out = PL/SQL)
- wwv_flow_api.create_message (Text Message; f345 has none; IMPR1110 / IMPR1120 / IMPR1140 use it) - p_message_language ar-sa

## 6. Change 2026-12-03 (Tabs Container and grid Popup LOVs, CLAUDE.md 3i, as SPSS2110)

- Tabs Container Static ID `CG$M_TAB_1` → `CG_M_TAB_1` (no `$`: jQuery id selectors cannot take it, the tabs did not
  switch on SPSS2110); the Forms canvas name stays in the region name and comments. Template options
  `#DEFAULT#:t-TabsRegion-mod--simple`. The tab pages are the two grids themselves (no static tab-page region), so they
  keep the Interactive Grid template.
- Every grid column has Static ID = its name (`scripts/ig_popup_lov.py`).
- Columns filled in the row by the column DAs are now settable: `STRD_CNTNR_TYPE`, `L_BSC_CNTNR_MRK`,
  `STRG_GDS_TYPE_DESC`, `STRG_PKG_TYPE_DESC` Display Only → Text Field `readonly tabindex="-1"`, Query Only = No;
  `L_SGT_MARK_REQ` (Hidden) Query Only = No. Editable columns (`PKG_TYPE_CD`, `STRD_CNTNR_TYPE_CD`, `GDS_TYPE_CD`
  Popup LOVs) keep their type.
- Generator: `ig_popup_lov.fix` + `static_ids.fix` after `ig_column_action.fix`, their checks in the self-check.
