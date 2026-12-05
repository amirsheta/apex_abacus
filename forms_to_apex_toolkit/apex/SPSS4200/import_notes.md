# SPSS4200 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 4200 / 420001.

| Item | Value |
|---|---|
| Form | SPSS4200 (`forms/SPSS/SPSS4200_fmb.xml`) – طلبات إعادة التغليف في منطقة الإيداع (menu form, no caller parameters) |
| Component export | `apex/SPSS4200/f345_spss4200.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + every SPSS export up to SPSS4140 + SPSS4200), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 <SUPPORT_ENTRY + SPSS exports in order> apex/SPSS4200/f345_spss4200.sql`. Last run: `work/SPSS4200/step04/build_output.txt` |
| Generator | `scripts/gen_apex_spss4200.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS4200/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS4200/SPSS4200_apex_page_spec.md` (§14 from `work/SPSS4200/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS4200` **001** – NOT COMPILED (`plsql/SPSS4200/spss4200_spec.sql`, `_body.sql`) |
| Shared package | `LIB_APX_USR.LOV_APX` **026** (`plsql_templates/lov_apx.sql`, new `LOV_BA_STRG_REQS`, `LOV_BA_STRG_ITEMS`; previous `rollback/LOV_APX/v025/`) |
| Registry | `registry/SPSS4200_registry.sql` (530 objects: MAPPED 122, DROPPED 408) |
| Footer date | pages 4200 and 420001: 05-12-2026 18:46 (`registry/page_updates.json`) |
| Status | NOT IMPORTED |

## 1. Contents

2 pages: **4200** – Form region BA_REPKG_REQS (i:u:d) + Region Display Selector «التفاصيل» (Show All, shown when
`P0_PAGE_PK` is set) with the fetch-only Form BA_STRG_REQ_ITEM2 (storage item chosen by a Popup LOV, saved by
`SPSS4200.BA_STRG_REQ_ITEM2_SAVE_ROW`) and the editable grid BA_RPKG_RSLTD_ITEMS (i:u:d, PL/SQL Code DML); eight side-menu
functions (`TRNFR2REVIEW`, `REJECT_REQ`, `ACCEPT_REQ`, `CRRCT_REQ`, `DEL_ALL`, `OPEN_IN_ITEMS`, `OPEN_OUT_ITEMS`,
`PRINT_REQ`). **420001** – `SPSS4200_SEARCH` (LOV form LOV_BA_REPKG_REQS). New shared LOVs `SPSS4200_STORAGE_REQUESTS`,
`SPSS4200_STORAGE_ITEMS`; 6 new Text Messages, `SRI_REPRQ_FK` reused from SPSS4140 (spec §11). Reuses the page group
SPSS and the LOVs `LOV_REQUEST_STATUS`, `LOV_SD_PORTS`, `LOV_PKG_TYPES`.

## 2. Before import

1. Compile `plsql_templates/lov_apx.sql` (LOV_APX 026) as LIB_APX_USR (grants: SELECT on BA_STRG_REQS, BA_STRG_REQ_ITEMS,
   BL_OWNERS, CG_REF_CODES).
2. Compile `plsql/SPSS4200/spss4200_spec.sql` then `spss4200_body.sql` as LIB_APX_USR (grants: SELECT on SD_PORTS,
   BA_STRG_REQS, BA_OUT_ITEMS, VSSL_BLS, PKG_TYPES, CG_REF_CODES, SC_SYSTEM_OBJECTS, SC_PORT_SETTING; SELECT / INSERT /
   UPDATE / DELETE on BA_REPKG_REQS, BA_RPKG_RSLTD_ITEMS; SELECT / UPDATE on BA_STRG_REQ_ITEMS; EXECUTE on REVENUE,
   ACTIVITY_DB). The parsing schema reads the region queries' tables.
3. `REVENUE.GET_FISCAL_YEAR_START` must exist with the signature used by SPSS4120 (D7).
4. SC_SYSTEM_OBJECTS: the eight functions must be in the TMPLT function list of the SPSS4200 module (Page Functions
   drawer); `OPEN_IN_ITEMS` / `OPEN_OUT_ITEMS` modules with `SYS_OS_FILE_NAME` SPSS4130 / SPSS4140; `PRINT_REQ` module of
   the report (its `<REPORT>_ARD` package is not converted, D6).
5. CIC_AMSG texts 18-6, 18-7, 18-101..103, 18-200..345 (Arabic, read by `FORMS_APX.ARABIC_MESSAGE`).
6. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open SPSS4200 from the menu: empty request, port = user port (entrable only for port NULL / 99), date today, status 1.
- Pick a storage request (status 4, port, not transhipment): date, owner, origin and direction filled. SAVE → number
  MAX + 1 of the fiscal year, activity 18-10-1, the details tabs appear.
- Pick a storage item (18-345 / 18-340 checks), add result rows: quantity / weight ≤ balance (18-320 / 18-335), whole
  quantity → whole weight. SAVE → item balances move, item attached; delete every result → item detached.
- Functions: TRNFR2REVIEW (18-101, 18-265 without results) → status 2; REJECT_REQ → 3; ACCEPT_REQ (remaining balances
  booked) → 4; CRRCT_REQ → 2; DEL_ALL (18-280 when a result has exit items); OPEN_IN_ITEMS / OPEN_OUT_ITEMS open 4130 /
  4140 with the storage request; PRINT_REQ opens the report link.
- Status 2 for a user without job 1 / 2, status 4 / 6: header remarks and grid read only, SAVE refused.
- DELETE with attached items → CGRI refusal; SEARCH → 420001 lists every request, a row link opens it.

## 4. Differences from Forms

Spec §13 D1–D14.

## 5. Parameters not shown by f345 (check in Page Designer)

See `work/SPSS4200/step04/uncertain.json` (also listed at the end of `generator_output.txt`): Popup LOV Additional
Outputs (attribute 10) and cascading parents on page items and the grid column PKG_TYPE_CD, Region Display Selector
attributes 01–03 with the Tabs Container template, two native Form regions on one page (the second not editable,
NATIVE_FORM_INIT only), NATIVE_IG_DML PL/SQL Code, per-row grid read-only condition, IG row validations, grid column
DA with NATIVE_EXECUTE_PLSQL_CODE, decimal grid columns without `number_only`, function-body shared LOVs,
`create_message` Text Messages.
