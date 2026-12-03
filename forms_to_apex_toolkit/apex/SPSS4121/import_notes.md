# SPSS4121 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect page 4121.

| Item | Value |
|---|---|
| Form | SPSS4121 (`forms/SPSS/SPSS4121_fmb.xml`) – الكميات والأوزان الفعلية لأصناف طلب التخزين (opened by SPSS4120 UPT_ITEMS_Q_WT) |
| Component export | `apex/SPSS4121/f345_spss4121.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + every SPSS export up to SPSS4120 + SPSS4121), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 <SUPPORT_ENTRY + SPSS exports in order> apex/SPSS4121/f345_spss4121.sql` – 6,042 ids, 71 pages, no duplicate id |
| Generator | `scripts/gen_apex_spss4121.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS4121/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS4121/SPSS4121_apex_page_spec.md` (§14 from `work/SPSS4121/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS4121` **001** – NOT COMPILED (`plsql/SPSS4121/spss4121_spec.sql`, `_body.sql`) |
| Registry | `registry/SPSS4121_registry.sql` (402 objects: MAPPED 32, DROPPED 370) |
| Status | NOT IMPORTED |

## 1. Contents

1 page: **4121** – query-only Form region BA_STRG_REQS (the caller's request) + editable grid BA_STRG_REQ_ITEMS (update of
ACTL_QTY, PKGS_QTY_BALC, ACTL_WGT, PKGS_WGT_BALC). Reuses the page group SPSS and the LOVs `LOV_REQUEST_STATUS`,
`LOV_BA_GDS_ORIGINS` (SPSS4120). No new LOV, Text Message, application item or dialog.

## 2. Before import

1. Compile `plsql/SPSS4121/spss4121_spec.sql` then `spss4121_body.sql` as LIB_APX_USR (grants: SELECT on BA_STRG_REQS,
   SD_PORTS; SELECT / UPDATE on BA_STRG_REQ_ITEMS). The parsing schema reads BA_STRG_REQS / BA_STRG_REQ_ITEMS (grid query).
2. SC_SYSTEM_OBJECTS: the module of SPSS4120 function UPT_ITEMS_Q_WT must have `SYS_OS_FILE_NAME = 'SPSS4121'` (the APEX
   page name SPSS4120.CALL_FUNCTION looks up).
3. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- In SPSS4120 open a request and run the function UPT_ITEMS_Q_WT: page 4121 shows the request (read only) and its items.
- Change the four quantities / weights (decimals allowed, e.g. 12.5), press SAVE: «تم الحفظ بنجاح», the page shows the request again.
- Empty value → required message; a value outside ±999999999999.9999 or with more than 4 decimals → range message.
- CREATE / DELETE on page 0 → refusal messages. Open page 4121 from the menu (no parameters): empty header, no grid.

## 4. Differences from Forms

Spec §13 D1–D4 (no search, page 0 CLEAR, APEX texts).

## 5. Parameters not shown by f345 (check in Page Designer)

- IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)
- NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 (as SPSS1600 / IMPR1140)
- create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- decimal grid columns (4 decimals): Text Field on NUMBER data without the number_only class (the page 0 handler keeps digits only), as the decimal page item MIN_TARE_WGT of SPSS1300
- editable IG with p_edit_operations u only (no add / delete row)
- query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT
