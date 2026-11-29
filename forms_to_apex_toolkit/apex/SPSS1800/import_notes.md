# SPSS1800 – Import notes (step 04, f345 standard)

> ⚠️ **REVIEW BEFORE IMPORT.** `f345_spss1800.sql` is generated `wwv_flow_api` code. That is **not** an officially
> supported way to build APEX applications. Import it into a **DEV** workspace only, export (back up) the target
> application first, and open both pages in Page Designer afterwards. **Status: NOT IMPORTED, package NOT COMPILED.**

| Item | Value |
|---|---|
| Form | SPSS1800 – صيانة أنواع المحاضر والتقارير (table SEA_RPT_TYPES; Arabic title assumed, inventory §15 #4) |
| Standard | f345 (`apex/Reference/f345.sql`), `CLAUDE.md` §4b–§4d, `docs/f345_reference_standard.md` |
| Target | Oracle APEX 21.2 (export version `2021.10.15`), Oracle Database 12.1.0.2, application **203530** (SPSS, alias `SPSS`) |
| Pages | 1800 `SPSS1800`, 180001 `SPSS1800_SEARCH` (page group `SPSS` from the SPSS1100 export) |

## 1. Files

| File | What it is |
|---|---|
| `apex/SPSS1800/f345_spss1800.sql` | The component export (812 lines) with the four `__…__` placeholders |
| `apex/SPSS1800/f203530_spss1800_import.sql` | Import-ready copy: workspace 23232323, application 203530, ID offset 921264923435127660, schema `CUSTOMS` |
| `apex/f203530_full.sql` | Full application 203530 (f345 + SUPPORT_ENTRY + SPSS1100, 1200, 1300, 1400, 1600, 1700, 1800), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql apex/SPSS1700/f345_spss1700.sql apex/SPSS1800/f345_spss1800.sql` (1,818 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`) |
| `scripts/gen_apex_spss1800.py` | The generator **and** the design data. Re-run after a design change; do not edit the `.sql` |
| `work/SPSS1800/step03/build_spec.py`, `build_trace.py` | Render the page spec and `registry/SPSS1800_registry.sql` |
| `work/SPSS1800/step04/generator_output.txt`, `uncertain.json` | Last generator run (`problems: none`) |
| `plsql/SPSS1800/spss1800_spec.sql`, `spss1800_body.sql` | Package `SPSS1800` 001 |

Generator counts: 2 pages, 4 regions, 7 items, 2 buttons, 1 validation (`RPT_TYPE_CD VALIDATION`), 12 processes (11 on page
1800 + `CLEAR SEARCH` on 180001), 5 DAs / 6 actions (page 1800: `RPT_TYPE_CD WHEN-VALIDATE-ITEM`, one FOS action; the others
on the search page; **no JavaScript**), 1 branch, 1 IG (search, 4 columns), no new shared LOV (`LOV_REC_STATUS` reused),
2 Text Messages (`SRT_PK`, `SBAR_SRT_FK`, CIC_AMSG texts); no page group, application item, computation or authorization
scheme is created.

Placeholders: `__WORKSPACE_ID__` (23232323), `__APP_ID__` (203530), `__SCHEMA_NAME__` (CUSTOMS), `__ID_OFFSET__`
(921264923435127660; re-check after the first import as in `apex/SPSS1100/import_notes.md`). Regenerate the ready copy with
`python3 -I scripts/gen_apex_spss1800.py --workspace-id=23232323 --app-id=203530 --id-offset=921264923435127660 --schema=CUSTOMS`.

## 2. Prerequisites (in this order)

1. Application 203530 installed from `apex/f203530_full.sql` (it already contains SPSS1800), **or** for a component-only
   import: 203530 with the **SPSS1100 export already imported** (page group `SPSS`, LOV `LOV_REC_STATUS`).
2. Packages compiled as `LIB_APX_USR`: `FORMS_APX` 004, `LOV_APX` 007 (unchanged: `REFERENCE_CODES`), **`SPSS1800` 001**.
3. Grants to LIB_APX_USR: `SELECT` on `SEA_RPT_TYPES`, `SEA_BL_ACTN_RPTS`. The parsing schema CUSTOMS
   needs `SELECT`, `INSERT`, `UPDATE`, `DELETE` on `SEA_RPT_TYPES` and `SELECT` on `CG_REF_CODES`.
4. f345 data: module `SPSS1800` in `SC_SYSTEM_OBJECTS` (hero title, Page Functions; Forms module id 1143);
   CG_REF_CODES domain `REC_STATUS`.

## 3. Import

Full application (recommended): App Builder → Import `apex/f203530_full.sql`, keep application id 203530. Component only:
`@apex/SPSS1800/f203530_spss1800_import.sql` in SQL Workshop / SQLcl, or App Builder → Import, File Type "Page or Component
Export".

## 4. Parameters f345 does not show (check in Page Designer after the import)

All of `work/SPSS1800/step04/uncertain.json`. The ones that matter most:

| Parameter | Why it is uncertain | What to check |
|---|---|---|
| Read Only `:P0_PAGE_PK IS NOT NULL` on `P1800_RPT_TYPE_CD` (the column the user types on a new record) | f345 shows the pattern only for display conditions | a queried type shows the code read only; SAVE keeps the code |
| DA `RPT_TYPE_CD WHEN-VALIDATE-ITEM`: client condition `NOT_NULL` + FOS `CHECK_ERROR` | as SPSS1600 / SPSS1700 | typing an existing code and leaving the field shows "يوجد سجل بنفس القيمه رمز النوع" at once |
| Form region `i:u:d` + second `NATIVE_FORM_DML` process on DELETE | as IMPR1140 / SPSS1100 – SPSS1400 | page 0 DELETE asks, deletes an unused type, the page opens on a new record |
| `P1800_RPT_STATUS`: required Select List, default 1, **no** null entry (Forms poplist Required) | static default on a list (as SPSS1300) | a new type shows "فعال" |

## 5. Test after the import (UAT)

1. Open page 1800: new record, RPT_STATUS = فعال (1).
2. Enter a new code (digits, up to 3), a description (60 characters) → CREATE → saved, the code becomes read only.
3. Type an existing code → leaving the field shows "يوجد سجل بنفس القيمه رمز النوع" (DA); CREATE anyway → the same text from
   the validation `RPT_TYPE_CD VALIDATION`, nothing saved.
4. Change the description / status → SAVE → saved.
5. SEARCH → every type on opening; search by code / description / status → open.
6. Page 0 DELETE on an unused type → confirmation → deleted, page on a new record. A type used by a bill of lading
   journal / report (`SEA_BL_ACTN_RPTS`) → "لا يمكن حذف  أنواع المحاضر طالما أن التابع محاضر على بوليصة موجود".
7. Empty code or description → Value Required message.

## 6. Open points

Inventory §15: DDL / constraint names (#1), negative codes -999..999 not typeable (#3), Arabic page title assumed (#4).
Privileges of module 1143 (Forms `KEY_CONTROL`, page spec §13).
