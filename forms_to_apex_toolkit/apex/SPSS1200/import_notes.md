# SPSS1200 – Import notes (step 04, f345 standard)

> ⚠️ **REVIEW BEFORE IMPORT.** `f345_spss1200.sql` is generated `wwv_flow_api` code. That is **not** an officially
> supported way to build APEX applications. Import it into a **DEV** workspace only, export (back up) the target
> application first, and open both pages in Page Designer afterwards. **Status: NOT IMPORTED, package NOT COMPILED.**

| Item | Value |
|---|---|
| Form | SPSS1200 – صيانة أنواع البضاعة (table SEA_GOODS_TYPES) |
| Standard | f345 (`apex/Reference/f345.sql`), `CLAUDE.md` §4b–§4d, `docs/f345_reference_standard.md` |
| Target | Oracle APEX 21.2 (export version `2021.10.15`), Oracle Database 12.1.0.2, application **203530** (SPSS, alias `SPSS`) |
| Pages | 1200 `SPSS1200`, 120001 `SPSS1200_SEARCH` (page group `SPSS` from the SPSS1100 export) |

## 1. Files

| File | What it is |
|---|---|
| `apex/SPSS1200/f345_spss1200.sql` | The component export (859 lines) with the four `__…__` placeholders |
| `apex/SPSS1200/f203530_spss1200_import.sql` | Import-ready copy: workspace 23232323, application 203530, ID offset 921264923435127660, schema `CUSTOMS` |
| `apex/f203530_full.sql` | Full application 203530 (f345 + SUPPORT_ENTRY + SPSS1100 + SPSS1200), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql` (1,474 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`) |
| `scripts/gen_apex_spss1200.py` | The generator **and** the design data. Re-run after a design change; do not edit the `.sql` |
| `work/SPSS1200/step03/build_spec.py`, `build_trace.py` | Render the page spec and `registry/SPSS1200_registry.sql` |
| `work/SPSS1200/step04/generator_output.txt`, `uncertain.json` | Last generator run (`problems: none`) |
| `plsql/SPSS1200/spss1200_spec.sql`, `spss1200_body.sql` | Package `SPSS1200` 001 |

Generator counts: 2 pages, 4 regions, 8 items, 2 buttons, 0 validations, 12 processes (11 on page 1200 + `CLEAR SEARCH` on 120001), 4 DAs / 5 actions
(all on the search page; **page 1200 has no DA, no JavaScript**), 1 branch, 1 IG (search, 5 columns), 1 new shared LOV,
3 Text Messages; no page group, application item, computation or authorization scheme is created.

Placeholders: `__WORKSPACE_ID__` (23232323), `__APP_ID__` (203530), `__SCHEMA_NAME__` (CUSTOMS), `__ID_OFFSET__`
(921264923435127660; re-check after the first import as in `apex/SPSS1100/import_notes.md`). Regenerate the ready copy with
`python3 -I scripts/gen_apex_spss1200.py --workspace-id=23232323 --app-id=203530 --id-offset=921264923435127660 --schema=CUSTOMS`.

## 2. Prerequisites (in this order)

1. Application 203530 installed from `apex/f203530_full.sql` (it already contains SPSS1100 and SPSS1200), **or** for a
   component-only import: 203530 with the **SPSS1100 export already imported** (page group `SPSS`, LOV `LOV_REC_STATUS`).
2. Packages compiled as `LIB_APX_USR`: `FORMS_APX` 004, `LOV_APX` 007 (unchanged: `REFERENCE_CODES`), **`SPSS1200` 001**.
3. Grants to LIB_APX_USR: `SELECT` on `SEA_GOODS_TYPES`, `VSSL_BL_ITEMS`, `BA_STRG_REQ_ITEMS`. The parsing schema CUSTOMS
   needs `SELECT`, `INSERT`, `UPDATE`, `DELETE` on `SEA_GOODS_TYPES` and `SELECT` on `CG_REF_CODES`.
4. f345 data: module `SPSS1200` in `SC_SYSTEM_OBJECTS` (hero title, Page Functions; Forms module id 1143);
   CG_REF_CODES domains `CHASSIH_REQ_STA` (0 / 1) and `REC_STATUS`.

## 3. Import

Full application (recommended): App Builder → Import `apex/f203530_full.sql`, keep application id 203530. Component only:
`@apex/SPSS1200/f203530_spss1200_import.sql` in SQL Workshop / SQLcl, or App Builder → Import, File Type "Page or Component
Export".

## 4. Parameters f345 does not show (check in Page Designer after the import)

All of `work/SPSS1200/step04/uncertain.json`. The ones that matter most:

| Parameter | Why it is uncertain | What to check |
|---|---|---|
| Read Only `:P0_PAGE_PK IS NOT NULL` on `P1200_GDS_TYPE_CD` (the column the user types on a new record) | f345 shows the pattern only for display conditions | a queried type shows the code read only; SAVE keeps the code |
| Form region `i:u:d` + second `NATIVE_FORM_DML` process on DELETE | as IMPR1140 / SPSS1100 | page 0 DELETE asks, deletes an unused type, the page opens on a new record |
| Select List defaults 0 / 1 | static default on a list | a new type shows "رقم الشاسيه غير مطلوب" and "فعال" |
| Shared LOV `LOV_CHASSIH_REQ_STA` with `FUNC_BODY_RETURNING_SQL` | as the SPSS1100 LOVs | MARK_REQ list filled with the two values |

## 5. Test after the import (UAT)

1. Open page 1200: new record, MARK_REQ = غير مطلوب (0), GDS_TYPE_STAT = فعال (1).
2. Enter a new code (up to 3 digits) and a description → CREATE → saved, the code becomes read only.
3. CREATE with an existing code → "Row exists already with same الرمز" (Text Message `GT_PK`).
4. Change the description / flag / status → SAVE → saved.
5. SEARCH → every goods type on opening; search by code / description → open.
6. Page 0 DELETE on an unused type → confirmation → deleted, page on a new record. A type used by a bill of lading item →
   "Cannot delete أنواع البضاعة while dependent أصناف بوليصة شحن exists"; by a storage request item → "Cannot delete
   SEA_GOODS_TYPES while dependent BA_STRG_REQ_ITEMS exists".
7. Empty description → Value Required message.

## 6. Open points

Inventory §15: DDL / constraint names (#1), Arabic text of the BA_STRG_REQ_ITEMS message (#2), domain `CHASSIH_REQ_STA` (#3).
Privileges of module 1143 (Forms `KEY_CONTROL`, page spec §13).
