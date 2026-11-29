# SPSS1400 – Import notes (step 04, f345 standard)

> ⚠️ **REVIEW BEFORE IMPORT.** `f345_spss1400.sql` is generated `wwv_flow_api` code. That is **not** an officially
> supported way to build APEX applications. Import it into a **DEV** workspace only, export (back up) the target
> application first, and open both pages in Page Designer afterwards. **Status: NOT IMPORTED, package NOT COMPILED.**

| Item | Value |
|---|---|
| Form | SPSS1400 – صيانة رموز إجراءات بوالص الشحن (table SEA_BL_ACTN_TYPES) |
| Standard | f345 (`apex/Reference/f345.sql`), `CLAUDE.md` §4b–§4d, `docs/f345_reference_standard.md` |
| Target | Oracle APEX 21.2 (export version `2021.10.15`), Oracle Database 12.1.0.2, application **203530** (SPSS, alias `SPSS`) |
| Pages | 1400 `SPSS1400`, 140001 `SPSS1400_SEARCH` (page group `SPSS` from the SPSS1100 export) |

## 1. Files

| File | What it is |
|---|---|
| `apex/SPSS1400/f345_spss1400.sql` | The component export (832 lines) with the four `__…__` placeholders |
| `apex/SPSS1400/f203530_spss1400_import.sql` | Import-ready copy: workspace 23232323, application 203530, ID offset 921264923435127660, schema `CUSTOMS` |
| `apex/f203530_full.sql` | Full application 203530 (f345 + SUPPORT_ENTRY + SPSS1100 + SPSS1200 + SPSS1300 + SPSS1400), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql` (1,577 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`) |
| `scripts/gen_apex_spss1400.py` | The generator **and** the design data. Re-run after a design change; do not edit the `.sql` |
| `work/SPSS1400/step03/build_spec.py`, `build_trace.py` | Render the page spec and `registry/SPSS1400_registry.sql` |
| `work/SPSS1400/step04/generator_output.txt`, `uncertain.json` | Last generator run (`problems: none`) |
| `plsql/SPSS1400/spss1400_spec.sql`, `spss1400_body.sql` | Package `SPSS1400` 001 |

Generator counts: 2 pages, 4 regions, 8 items, 2 buttons, 0 validations, 12 processes (11 on page 1400 + `CLEAR SEARCH` on 140001), 4 DAs / 5 actions
(all on the search page; **page 1400 has no DA, no JavaScript**), 1 branch, 1 IG (search, 5 columns), no new shared LOV (`LOV_REC_STATUS` reused),
2 Text Messages (`SBACT_PK`, `SBA_SBACT_FK`, CIC_AMSG texts); no page group, application item, computation or authorization scheme is created.

Placeholders: `__WORKSPACE_ID__` (23232323), `__APP_ID__` (203530), `__SCHEMA_NAME__` (CUSTOMS), `__ID_OFFSET__`
(921264923435127660; re-check after the first import as in `apex/SPSS1100/import_notes.md`). Regenerate the ready copy with
`python3 -I scripts/gen_apex_spss1400.py --workspace-id=23232323 --app-id=203530 --id-offset=921264923435127660 --schema=CUSTOMS`.

## 2. Prerequisites (in this order)

1. Application 203530 installed from `apex/f203530_full.sql` (it already contains SPSS1100, SPSS1200, SPSS1300 and SPSS1400), **or** for a
   component-only import: 203530 with the **SPSS1100 export already imported** (page group `SPSS`, LOV `LOV_REC_STATUS`).
2. Packages compiled as `LIB_APX_USR`: `FORMS_APX` 004, `LOV_APX` 007 (unchanged: `REFERENCE_CODES`), **`SPSS1400` 001**.
3. Grants to LIB_APX_USR: `SELECT` on `SEA_BL_ACTN_TYPES`, `SEA_BL_ACTNS`. The parsing schema CUSTOMS
   needs `SELECT`, `INSERT`, `UPDATE`, `DELETE` on `SEA_BL_ACTN_TYPES` and `SELECT` on `CG_REF_CODES`.
4. f345 data: module `SPSS1400` in `SC_SYSTEM_OBJECTS` (hero title, Page Functions; Forms module id 1143);
   CG_REF_CODES domain `REC_STATUS`.

## 3. Import

Full application (recommended): App Builder → Import `apex/f203530_full.sql`, keep application id 203530. Component only:
`@apex/SPSS1400/f203530_spss1400_import.sql` in SQL Workshop / SQLcl, or App Builder → Import, File Type "Page or Component
Export".

## 4. Parameters f345 does not show (check in Page Designer after the import)

All of `work/SPSS1400/step04/uncertain.json`. The ones that matter most:

| Parameter | Why it is uncertain | What to check |
|---|---|---|
| Read Only `:P0_PAGE_PK IS NOT NULL` on `P1400_ACTN_CD` (the column the user types on a new record) | f345 shows the pattern only for display conditions | a queried action shows the code read only; SAVE keeps the code |
| Form region `i:u:d` + second `NATIVE_FORM_DML` process on DELETE | as IMPR1140 / SPSS1100 – SPSS1300 | page 0 DELETE asks, deletes an unused action code, the page opens on a new record |
| `P1400_RECORD_STA`: Select List default 1 **with** the null entry `-` (Forms poplist not Required) | static default on a list; SPSS1300 had a required list without null | a new action shows "فعال"; choosing `-` saves an empty status (as Forms) |

## 5. Test after the import (UAT)

1. Open page 1400: new record, ACTN_RMRKS empty, RECORD_STA = فعال (1).
2. Enter a new code (up to 3 digits, -99..99), a description (60 characters) and optional remarks (200 characters) → CREATE →
   saved, the code becomes read only.
3. CREATE with an existing code → "يوجد سجل بنفس القيمه رمز الاجراء" (Text Message `SBACT_PK`).
4. Change the description / remarks / status → SAVE → saved.
5. SEARCH → every action code on opening; search by code / description / remarks / status → open.
6. Page 0 DELETE on an unused action code → confirmation → deleted, page on a new record. A code used by a bill of lading
   action (`SEA_BL_ACTNS`) → "لا يمكن حذف  SEA_BL_ACTN_TYPES طالما أن التابع SEA_BL_ACTNS موجود".
7. Empty code or description → Value Required message.

## 6. Open points

Inventory §15: DDL / constraint names (#1), Arabic table names in the delete message (#2), `RECORD_STA` optional as in
Forms (#3). Privileges of module 1143 (Forms `KEY_CONTROL`, page spec §13).
