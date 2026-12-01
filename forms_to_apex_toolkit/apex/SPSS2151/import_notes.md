# SPSS2151 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect page 2151.

| Item | Value |
|---|---|
| Form | SPSS2151 (`forms/SPSS/SPSS2151_fmb.xml`) – حركة الحاويات (container movements, query only) |
| Component export | `apex/SPSS2151/f345_spss2151.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110 … SPSS2151), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql apex/SPSS1700/f345_spss1700.sql apex/SPSS1800/f345_spss1800.sql apex/SPSS1900/f345_spss1900.sql apex/SPSS2110/f345_spss2110.sql apex/SPSS2120/f345_spss2120.sql apex/SPSS2130/f345_spss2130.sql apex/SPSS2140/f345_spss2140.sql apex/SPSS2150/f345_spss2150.sql apex/SPSS2151/f345_spss2151.sql` – 3,982 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate LOV / Text Message / application item / page alias |
| Generator | `scripts/gen_apex_spss2151.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2151/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2151/SPSS2151_apex_page_spec.md` (§14 from `work/SPSS2151/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS2151` **001** – NOT COMPILED (`plsql/SPSS2151/spss2151_spec.sql`, `_body.sql`) |
| Registry | `registry/SPSS2151_registry.sql` (365 objects: MAPPED 29, DROPPED 336) |
| Status | NOT IMPORTED |

## 1. Contents

Page **2151**: hero and the read-only grid CNTNRS_MOVMENTS (every movement of the table, searched with the grid toolbar
and column filters; Requires Filter). New shared components: LOVs `LOV_CNTNR_LOC` and `LOV_CNTNR_RESOURCES`
(`LOV_APX.REFERENCE_CODES` – no LOV_APX change). Reuses the page group SPSS. No search page, no application item, no Text
Message, no drawer function, no dynamic action.

## 2. Before import

1. Compile `plsql/SPSS2151/spss2151_spec.sql` then `spss2151_body.sql` as LIB_APX_USR (no table grant needed).
2. The parsing schema reads CNTNRS_MOVMENTS and SD_PORTS (grid query) and CG_REF_CODES (LOV_APX.REFERENCE_CODES).
3. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 2151: the grid shows its "no filter" message and no row (Requires Filter).
- Type a container mark in the toolbar search: its movements appear, newest sequence first (CNTNR_MOV_ISN DESC, then
  MOVING_TIME DESC); port name, location and record source show their meanings; the date shows DD-MM-YYYY HH24:MI.
- Column filters: PORT_CD = a port, MOVING_TIME between two dates, CNTNR_LOC / RESOURCE_REC by meaning; Reset clears them.
- Page 0 حفظ (CREATE) → «لا يمكن إضافة حركة حاوية في هذه الشاشة»; DELETE (if shown) → «لا يمكن حذف حركة الحاوية».
- Actions menu → Download (CSV / XLSX) of the filtered rows.

## 4. Deviations from Forms (SUGGESTION, business decision)

- **D1** no row before a search / filter (Forms: EXECUTE_QUERY without criteria fetched every movement) – open question 1
  of the inventory: alternatively open with the movements of the user's port (P_CURR_PORT_CD).
- **D2** query by example in the items → grid toolbar search and column filters (no general LOV form for the port).

## 5. Parameters not shown by f345 (check in Page Designer)

See `work/SPSS2151/step04/uncertain.json`:
- `create_interactive_grid p_requires_filter => true` (every f345 / f202604 grid has `false`): check that the grid
  shows its message until a filter is set; if 21.2 ignores it, set *Requires Filter* in Page Designer.
- `create_ig_report p_rows_per_page` = 10 (Forms Records Displayed).
- function-body LOVs (`FUNC_BODY_RETURNING_SQL`) as every LOV_APX LOV.
- DATE grid column with `p_format_mask` on a Display Only column (as f202604 ISSUED_DT).
