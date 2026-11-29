# SPSS1600 – Import notes (step 04, f345 standard)

> ⚠️ **REVIEW BEFORE IMPORT.** `f345_spss1600.sql` is generated `wwv_flow_api` code. That is **not** an officially
> supported way to build APEX applications. Import it into a **DEV** workspace only, export (back up) the target
> application first, and open both pages in Page Designer afterwards. **Status: NOT IMPORTED, package NOT COMPILED.**

| Item | Value |
|---|---|
| Form | SPSS1600 – صيانة بيانات مباني ومستودعات منطقة الإيداع (BA_BUILDINGS master, BA_WAREHOUSES detail) |
| Standard | f345 (`apex/Reference/f345.sql`), `CLAUDE.md` §4b–§4d, `docs/f345_reference_standard.md` |
| Target | Oracle APEX 21.2 (export version `2021.10.15`), Oracle Database 12.1.0.2, application **203530** (SPSS, alias `SPSS`) |
| Pages | 1600 `SPSS1600` (Form region + editable grid), 160001 `SPSS1600_SEARCH` (page group `SPSS` from the SPSS1100 export) |

## 1. Files

| File | What it is |
|---|---|
| `apex/SPSS1600/f345_spss1600.sql` | The component export (1,680 lines) with the four `__…__` placeholders |
| `apex/SPSS1600/f203530_spss1600_import.sql` | Import-ready copy: workspace 23232323, application 203530, ID offset 921264923435127660, schema `CUSTOMS` |
| `apex/f203530_full.sql` | Full application 203530 (f345 + SUPPORT_ENTRY + SPSS1100 + SPSS1200 + SPSS1300 + SPSS1400 + SPSS1600), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql` (1,686 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`) |
| `scripts/gen_apex_spss1600.py` | The generator **and** the design data. Re-run after a design change; do not edit the `.sql` |
| `work/SPSS1600/step03/build_spec.py`, `build_trace.py` | Render the page spec and `registry/SPSS1600_registry.sql` |
| `work/SPSS1600/step04/generator_output.txt`, `uncertain.json` | Last generator run (`problems: none`) |
| `plsql/SPSS1600/spss1600_spec.sql`, `spss1600_body.sql` | Package `SPSS1600` 001 |

Generator counts: 2 pages, 5 regions, 10 items, 2 buttons, 3 validations (1 page + 2 grid rows), 18 processes, 7 DAs /
10 actions (3 DAs on page 1600, 4 FOS actions, **no JavaScript action**), 1 branch, 2 IGs (warehouses editable `i:u:d`,
search), 1 new LOV (`LOV_IMPR`), 6 Text Messages; no page group, application item, computation or authorization scheme
is created.

Placeholders: `__WORKSPACE_ID__` (23232323), `__APP_ID__` (203530), `__SCHEMA_NAME__` (CUSTOMS), `__ID_OFFSET__`
(921264923435127660; re-check after the first import as in `apex/SPSS1100/import_notes.md`). Regenerate the ready copy with
`python3 -I scripts/gen_apex_spss1600.py --workspace-id=23232323 --app-id=203530 --id-offset=921264923435127660 --schema=CUSTOMS`.

## 2. Prerequisites (in this order)

1. Application 203530 installed from `apex/f203530_full.sql` (it already contains SPSS1600), **or** for a component-only
   import: 203530 with the **SPSS1100 export already imported** (page group `SPSS`).
2. Packages compiled as `LIB_APX_USR`: `FORMS_APX` 004, `LOV_APX` (unchanged: `IMPORTERS`), **`SPSS1600` 001**.
3. Grants to LIB_APX_USR: `SELECT` on `BA_BUILDINGS`, `BA_OWNERSHIPS`, `IMPORTERS`, `SD_PORTS`; `SELECT`, `INSERT`,
   `UPDATE`, `DELETE` on `BA_WAREHOUSES`; `EXECUTE` on `ACTIVITY_DB`. The parsing schema CUSTOMS needs `SELECT`,
   `INSERT`, `UPDATE`, `DELETE` on `BA_BUILDINGS` (Form DML) and `SELECT` on `BA_WAREHOUSES`, `IMPORTERS`, `SD_PORTS`.
4. f345 data: module `SPSS1600` in `SC_SYSTEM_OBJECTS` (hero title, Page Functions).

## 3. Import

Full application (recommended): App Builder → Import `apex/f203530_full.sql`, keep application id 203530. Component only:
`@apex/SPSS1600/f203530_spss1600_import.sql` in SQL Workshop / SQLcl, or App Builder → Import, File Type "Page or Component
Export".

## 4. Parameters f345 does not show (check in Page Designer after the import)

All of `work/SPSS1600/step04/uncertain.json`. The ones that matter most:

| Parameter | Why it is uncertain | What to check |
|---|---|---|
| Action client-side condition on the Submit of DA `BLDG_CD WHEN-VALIDATE-ITEM` (`P1600_BLDG_EXISTS` = `Y`) | written from the 21.2 API, no example in f345 / f202604 | an existing code reloads the page with that building; a new code does not submit |
| IG DML Target Type PL/SQL Code (`p_attribute_01 PLSQL_CODE`, code in `p_attribute_04`) | as IMPR1120 / IMPR1140 | add / change / delete a warehouse → SAVE; the new row shows its ROW_ID |
| IG column defaults from `P1600_PORT_CD` / `P1600_BLDG_CD`, region display condition on `P0_PAGE_PK` | as IMPR1140 | the grid shows only for a stored building; new rows get its port and building (the save also falls back to the page items) |
| Read Only `:ROW_ID IS NOT NULL` on the grid column WHSE_CD | per-row condition | the code of a stored warehouse cannot be changed |

## 5. Test after the import (UAT)

1. Open page 1600: new record, PORT_CD = the user's port with its name, warehouses grid not shown.
2. Type an **existing** building code → the page reloads with that building and its warehouses.
3. Type a new code + name (+ remarks) → CREATE → saved; the code becomes read only, the grid appears. Empty name →
   "اسم المبنى" required message.
4. Change name / remarks → SAVE → saved (activity 18-17-2). SAVE without a change in the building writes no building activity.
5. Grid: add a warehouse (code, name, owner from the LOV, remarks) → SAVE → saved with WHSE_NBR = next number in the
   building. A code that exists in the port → "يوجد سجل بنفس القيمه الرمز,رمز الجمرك للمستورد". An owner that is not an
   importer of the port → "لا يوجد مستورد بهذا الرقم".
6. Grid: delete a warehouse without ownerships → SAVE → deleted; with ownerships (`BA_OWNERSHIPS`) →
   "لا يمكن حذف  BA_WAREHOUSES طالما أن التابع BA_OWNERSHIPS موجود".
7. Page 0 DELETE on a building with warehouses → "لا يمكن حذف  BA_BUILDINGS طالما أن التابع BA_WAREHOUSES موجود"; without
   warehouses → confirmation → deleted, page on a new record.
8. SEARCH → every building on opening; search by code / name / port → open.

## 6. Open points

Inventory §15: data scope (every port, #1), port of the owner LOV (#2), DDL / constraint names (#3). Role rights of the
module (Forms `KEY_CONTROL`, page spec §13).
