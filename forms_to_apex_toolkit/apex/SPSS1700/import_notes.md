# SPSS1700 – Import notes (step 04, f345 standard)

> ⚠️ **REVIEW BEFORE IMPORT.** `f345_spss1700.sql` is generated `wwv_flow_api` code. That is **not** an officially
> supported way to build APEX applications. Import it into a **DEV** workspace only, export (back up) the target
> application first, and open both pages in Page Designer afterwards. **Status: NOT IMPORTED, package NOT COMPILED.**

| Item | Value |
|---|---|
| Form | SPSS1700 – بيانات مشتري البترول (window "Oil Buyers", table OIL_BUYERS) |
| Standard | f345 (`apex/Reference/f345.sql`), `CLAUDE.md` §4b–§4d, `docs/f345_reference_standard.md` |
| Target | Oracle APEX 21.2 (export version `2021.10.15`), Oracle Database 12.1.0.2, application **203530** (SPSS, alias `SPSS`) |
| Pages | 1700 `SPSS1700`, 170001 `SPSS1700_SEARCH` (page group `SPSS` of the SPSS1100 export) |

## 1. Files

| File | What it is |
|---|---|
| `apex/SPSS1700/f345_spss1700.sql` | The component export (1,319 lines) with the four `__…__` placeholders |
| `apex/SPSS1700/f203530_spss1700_import.sql` | Import-ready copy: workspace 23232323, application 203530, ID offset 921264923435127660, schema `CUSTOMS` |
| `apex/f203530_full.sql` | Full application 203530 (f345 + SUPPORT_ENTRY + SPSS1100 + SPSS1200 + SPSS1300 + SPSS1400 + SPSS1600 + SPSS1700), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql apex/SPSS1700/f345_spss1700.sql` (1,767 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`) |
| `scripts/gen_apex_spss1700.py` | The generator **and** the design data (ITEMS, PROCESSES, DAS …). Re-run after a design change; do not edit the `.sql` |
| `work/SPSS1700/step03/build_spec.py`, `build_trace.py` | Render the page spec and `registry/SPSS1700_registry.sql` (418 objects) |
| `work/SPSS1700/step04/generator_output.txt`, `uncertain.json` | Last generator run (`problems: none`) |
| `plsql/SPSS1700/spss1700_spec.sql`, `spss1700_body.sql` | Package `SPSS1700` 001 |

Generator counts: 2 pages, 4 regions, 14 items, 2 buttons, 2 validations, 17 processes, 6 DAs / 8 actions (2 FOS,
**0 JavaScript actions**), 1 branch, 1 IG (search, 10 columns), 4 Text Messages; no LOV, page group, application item,
computation or authorization scheme is created.

Placeholders of `f345_spss1700.sql`: `__WORKSPACE_ID__` (23232323), `__APP_ID__` (203530), `__SCHEMA_NAME__` (CUSTOMS),
`__ID_OFFSET__` (921264923435127660 = the shift baked into `apex/f203530_full.sql`; after the first import re-check it with
`select template_id - 11621850520475869674 from apex_application_temp_page where application_id = 203530 and template_name = 'Standard'`).
Regenerate the ready copy with
`python3 -I scripts/gen_apex_spss1700.py --workspace-id=23232323 --app-id=203530 --id-offset=921264923435127660 --schema=CUSTOMS`.

## 2. Prerequisites (in this order)

1. Application 203530 installed from `apex/f203530_full.sql` (it already contains SPSS1700), **or** for a component-only
   import: 203530 with the **SPSS1100 export already imported** (page group `SPSS`, LOV `LOV_COUNTRIES`).
2. Packages compiled as `LIB_APX_USR`: `FORMS_APX` 004, `LOV_APX` (unchanged: `LOV_COUNTRIES`), **`SPSS1700` 001**.
3. Grants to LIB_APX_USR (definer rights): `SELECT` on `OIL_BUYERS`, `SD_PORTS`, `COUNTRIES`, `VSSL_BLS`; `EXECUTE` on
   `GNRL` (**MISSING SOURCE**: `GET_SEQUENCE_VALUE`), `STR_DB` (`GETARBMSG` through FORMS_APX), `LIB_USR.ACTIVITY_DB`. The
   parsing schema CUSTOMS needs `SELECT`, `INSERT`, `UPDATE`, `DELETE` on `OIL_BUYERS` and `SELECT` on `SD_PORTS`, `COUNTRIES`.
4. f345 data: module `SPSS1700` in `SC_SYSTEM_OBJECTS` (hero title, Page Functions).

## 3. Import

Full application (recommended): App Builder → Import `apex/f203530_full.sql`, keep application id 203530 (replaces it if it
exists). Component only: SQL Workshop / SQLcl, `@apex/SPSS1700/f203530_spss1700_import.sql`, or App Builder → Import, File
Type "Page or Component Export".

## 4. Parameters f345 does not show (check in Page Designer after the import)

All of `work/SPSS1700/step04/uncertain.json`. The ones that matter most:

| Parameter | Why it is uncertain | What to check |
|---|---|---|
| Form region `i:u:d` + second `NATIVE_FORM_DML` process on DELETE | as SPSS1100 / IMPR1140 | page 0 DELETE asks for confirmation, deletes a buyer without bill of lading, the page opens on a new record |
| Page item `P1700_CTRY_CD2` on the source column `CTRY_CD` | item name ≠ column name (Forms item name kept) | the nationality is saved and shown again after a query |
| Hidden item `P1700_STD_NAME` (region source column) set by PRE-INSERT | the Form DML must take the value the process set | a new buyer gets STD_NAME = the Arabic name |
| `P1700_BUYER_NBR` returned by PRE-INSERT (GNRL sequence) before the Form DML | as SPSS1100 SHIP_CD | CREATE shows the new buyer number after saving |
| Read Only `:P0_PAGE_PK IS NOT NULL` on BUYER_NBR | `p_read_only_when2 => 'PLSQL'` | a queried buyer's number is not typeable |

## 5. Test after the import (UAT)

1. Open page 1700: new record, PORT_CD / PORT_NAME = the user's port (not typeable).
2. Pick a nationality (Popup LOV `LOV_COUNTRIES`) → country name shown; type an inactive / unknown country → message 1-80;
   empty the code → the name is emptied; a buyer without nationality can be saved.
3. CREATE without Aramco number / Arabic / English name → Value Required. CREATE → new BUYER_NBR from the port's
   `SEA_OIL_BUYER_NBR` sequence, STD_NAME filled, activity log `(18, 16, 1)`.
4. CREATE a second buyer with the same Aramco number in the port → message 18-417; the same number in another port is allowed.
5. On a new record type an existing BUYER_NBR → that buyer is shown; a number that does not exist → message 18-20.
6. Change the names → SAVE → activity `(18, 16, 2)`; change the Aramco number to one used by another buyer of the port → 18-417.
7. Page 0 DELETE on a buyer without bill of lading → confirmation → deleted, activity `(18, 16, 3)`, page on a new record.
   A buyer used in `VSSL_BLS` → "لا يمكن حذف  مشتري البترول طالما أن التابع بوليصة الشحن البحري موجود".
8. SEARCH → every buyer (all ports) on opening, search by name / number / Aramco number → open.

## 6. Open points

Inventory §15: GNRL source (#1), data scope of every port (#2), screen title in SC_SYSTEM_OBJECTS (#3), OIL_BUYERS DDL,
constraint names and RMRKS length (#4).
