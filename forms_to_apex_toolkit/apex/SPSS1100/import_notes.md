# SPSS1100 – Import notes (step 04, f345 standard)

> ⚠️ **REVIEW BEFORE IMPORT.** `f345_spss1100.sql` is generated `wwv_flow_api` code. That is **not** an officially
> supported way to build APEX applications. Import it into a **DEV** workspace only, export (back up) the target
> application first, and open both pages in Page Designer afterwards. **Status: NOT IMPORTED, package NOT COMPILED.**

| Item | Value |
|---|---|
| Form | SPSS1100 – صيانة بيانات البواخر (table SHIPS) |
| Standard | f345 (`apex/Reference/f345.sql`), `CLAUDE.md` §4b–§4d, `docs/f345_reference_standard.md` |
| Target | Oracle APEX 21.2 (export version `2021.10.15`), Oracle Database 12.1.0.2, application **203530** (SPSS, alias `SPSS`) |
| Pages | 1100 `SPSS1100`, 110001 `SPSS1100_SEARCH` (page group `SPSS`, created by this export) |

## 1. Files

| File | What it is |
|---|---|
| `apex/SPSS1100/f345_spss1100.sql` | The component export (1,671 lines) with the four `__…__` placeholders |
| `apex/SPSS1100/f203530_spss1100_import.sql` | Import-ready copy: workspace 23232323, application 203530, ID offset 921264923435127660, schema `CUSTOMS` |
| `apex/f203530_full.sql` | Full application 203530 (f345 + SUPPORT_ENTRY + SPSS1100), built by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql` (1,421 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`) |
| `scripts/gen_apex_spss1100.py` | The generator **and** the design data (ITEMS, PROCESSES, DAS …). Re-run after a design change; do not edit the `.sql` |
| `work/SPSS1100/step03/build_spec.py`, `build_trace.py` | Render the page spec and `registry/SPSS1100_registry.sql` |
| `work/SPSS1100/step04/generator_output.txt`, `uncertain.json` | Last generator run (`problems: none`) |
| `plsql/SPSS1100/spss1100_spec.sql`, `spss1100_body.sql` | Package `SPSS1100` 001 |

Generator counts: 2 pages, 4 regions, 18 items, 2 buttons, 3 validations, 17 processes, 7 DAs / 9 actions (3 FOS,
**0 JavaScript actions**), 1 branch, 1 IG (search, 13 columns), 3 shared LOVs, 5 Text Messages, 1 page group; no application
item, computation or authorization scheme is created.

Placeholders of `f345_spss1100.sql`: `__WORKSPACE_ID__` (23232323), `__APP_ID__` (203530), `__SCHEMA_NAME__` (CUSTOMS),
`__ID_OFFSET__` (921264923435127660 = the shift baked into `apex/f203530_full.sql`; after the first import re-check it with
`select template_id - 11621850520475869674 from apex_application_temp_page where application_id = 203530 and template_name = 'Standard'`).
Regenerate the ready copy with
`python3 -I scripts/gen_apex_spss1100.py --workspace-id=23232323 --app-id=203530 --id-offset=921264923435127660 --schema=CUSTOMS`.

## 2. Prerequisites (in this order)

1. Application 203530 installed from `apex/f203530_full.sql` (it already contains SPSS1100), **or** for a component-only
   import: 203530 installed from an earlier `f203530_full.sql` (page 0 `NUMBER ONLY` DA and `FUNCS` drawer are in it).
2. Packages compiled as `LIB_APX_USR`: `FORMS_APX` 004, `LOV_APX` 007 (unchanged: `REFERENCE_CODES`, `LOV_COUNTRIES`),
   **`SPSS1100` 001**.
3. Grants to LIB_APX_USR (definer rights): `SELECT` on `SHIPS`, `SD_PORTS`, `COUNTRIES`, `VSSL_MFSTS`, `CTRY_GROUP_HEADERS`,
   `CTRY_GROUP_DETAILS`; `EXECUTE` on `GNRL` (**MISSING SOURCE**: `GET_SEQUENCE_VALUE`), `STR_DB` (`STRFORMAT`, `GETARBMSG`),
   `LIB_USR.ACTIVITY_DB`. The parsing schema CUSTOMS needs `SELECT`, `INSERT`, `UPDATE`, `DELETE` on `SHIPS` and `SELECT` on
   `SD_PORTS`, `COUNTRIES`, `CG_REF_CODES`.
4. f345 data: module `SPSS1100` in `SC_SYSTEM_OBJECTS` (hero title, Page Functions); CG_REF_CODES domains `REC_STATUS`, `SHIP_TYPE`.

## 3. Import

Full application (recommended, as 202530 on 2026-11-18): App Builder → Import `apex/f203530_full.sql`, keep application id
203530 (replaces it if it exists). Component only: SQL Workshop / SQLcl, `@apex/SPSS1100/f203530_spss1100_import.sql`, or App
Builder → Import, File Type "Page or Component Export".

## 4. Parameters f345 does not show (check in Page Designer after the import)

All of `work/SPSS1100/step04/uncertain.json`. The ones that matter most:

| Parameter | Why it is uncertain | What to check |
|---|---|---|
| Read Only `p_read_only_when` = `SPSS1100.SHIPS_IS_READ_ONLY(...)`, `p_read_only_when2 => 'PLSQL'`, type EXPRESSION | f345 shows the pattern only for display conditions | a ship with a vessel manifest shows every item read only; a crafted SAVE is refused |
| Form region `i:u:d` + second `NATIVE_FORM_DML` process on DELETE | as IMPR1140 | page 0 DELETE asks for confirmation, deletes a ship without manifest, the page opens on a new record |
| Hidden item `P1100_VSSL_STD_NAME` (region source column) set by PRE-INSERT | the Form DML must take the value the process set | a new ship gets `STR_DB.STRFORMAT` of its Arabic name in VSSL_STD_NAME |
| `P1100_SHIP_CD` returned by PRE-INSERT (GNRL sequence) before the Form DML | as IMPR1210 ATHRZTN_SEQ_NBR | CREATE shows the new ship code after saving |
| Shared LOVs with `FUNC_BODY_RETURNING_SQL` | first SQL LOVs of application 203530 | SHIP_STATUS / SHIP_TYPE_CD lists filled; NTLY_CTRY_CD Popup LOV lists active countries |
| Select List defaults 1 | static default on a list | a new ship shows "فعال" and the first ship type |

## 5. Test after the import (UAT)

1. Open page 1100: new record, PORT_CD / PORT_NAME = the user's port (not typeable), status فعال, type 1.
2. Pick a nationality (Popup LOV `LOV_COUNTRIES`) → country name shown; type an inactive / unknown country → message 1-80.
3. Type an IMO number of 6 or 8 digits → the 7-digit message; a nationality of country group 15 without IMO → CREATE refused
   with "يجب أدخال رقم الباخرة - IMO".
4. CREATE → new SHIP_CD from the port's `SEA_SHIP_CD` sequence, VSSL_STD_NAME filled, activity log `(18, 15, 1)`.
5. On a new record type an existing SHIP_CD → that ship is shown; a code that does not exist → message 18-43.
6. A ship without manifest: change the names → SAVE → activity `(18, 15, 2)`. A ship with a manifest (VSSL_MFSTS) → items read
   only; a crafted SAVE → "لا يمكن تعديل بيانات الناقلة لوجود مانفيست مسجل عليها".
7. Page 0 DELETE on a ship without manifest → confirmation → deleted, activity `(18, 15, 3)`, page on a new record. With a
   manifest → "Cannot delete البواخر while dependent مانفيست الباخرة exists".
8. SEARCH → every ship (all ports) on opening, search by name / code / IMO → open. Same name + nationality + type + status
   twice in a port → Text Message `SHP_UK`.

## 6. Open points

Inventory §15: GNRL / STR_DB sources (#1), data scope of every port (#2), `P_SHPG_AGNT_NBR` callers and message (#3), message of
a refused update with a manifest (#4), SHIPS DDL and constraint names (#5).
