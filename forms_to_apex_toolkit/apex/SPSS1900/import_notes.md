# SPSS1900 – Import notes (step 04, f345 standard)

> ⚠️ **REVIEW BEFORE IMPORT.** `f345_spss1900.sql` is generated `wwv_flow_api` code. That is **not** an officially
> supported way to build APEX applications. Import it into a **DEV** workspace only, export (back up) the target
> application first, and open both pages in Page Designer afterwards. **Status: NOT IMPORTED, package NOT COMPILED.**

| Item | Value |
|---|---|
| Form | SPSS1900 – متغيرات رسوم الأرضيات (table STRG_FEES_SETTINGS by port; Arabic title assumed, inventory §15 #1) |
| Standard | f345 (`apex/Reference/f345.sql`), `CLAUDE.md` §4b–§4d, `docs/f345_reference_standard.md` |
| Target | Oracle APEX 21.2 (export version `2021.10.15`), Oracle Database 12.1.0.2, application **203530** (SPSS, alias `SPSS`) |
| Pages | 1900 `SPSS1900`, 190001 `SPSS1900_SEARCH` (page group `SPSS` from the SPSS1100 export) |

## 1. Files

| File | What it is |
|---|---|
| `apex/SPSS1900/f345_spss1900.sql` | The component export (1,458 lines) with the four `__…__` placeholders |
| `apex/SPSS1900/f203530_spss1900_import.sql` | Import-ready copy: workspace 23232323, application 203530, ID offset 921264923435127660, schema `CUSTOMS` |
| `apex/f203530_full.sql` | Full application 203530 (f345 + SUPPORT_ENTRY + SPSS1100, 1200, 1300, 1400, 1600, 1700, 1800, 1900), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql apex/SPSS1700/f345_spss1700.sql apex/SPSS1800/f345_spss1800.sql apex/SPSS1900/f345_spss1900.sql` (1,910 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate LOV name) |
| `scripts/gen_apex_spss1900.py` | The generator **and** the design data. Re-run after a design change; do not edit the `.sql` |
| `work/SPSS1900/step03/build_spec.py`, `build_trace.py` | Render the page spec and `registry/SPSS1900_registry.sql` |
| `work/SPSS1900/step04/generator_output.txt`, `uncertain.json` | Last generator run (`problems: none`) |
| `plsql/SPSS1900/spss1900_spec.sql`, `spss1900_body.sql` | Package `SPSS1900` 001 |

Generator counts: 2 pages, 4 regions, 15 items, 2 buttons, 3 validations (`SETTING_NAME VALIDATION`, `END_DATE VALIDATION`,
`SETTING_VALUE VALIDATION`), 14 processes (13 on page 1900 + `CLEAR SEARCH` on 190001), 11 DAs / 12 actions (page 1900: five
FOS WHEN-VALIDATE-ITEM actions and one native Clear; page 190001: SEARCH, SEARCH KEY-ENTER, CLEAR, PORT_CD KEY-NEXT-ITEM,
Hide; **no JavaScript**), 1 branch, 1 IG (search, 10 columns), 2 new shared LOVs (`LOV_SD_PORTS`, `LOV_FIELD_DATATYPE`),
2 Text Messages (`SFS_PK`, `OCO_4790756`, CIC_AMSG texts); no page group, application item, computation or authorization
scheme is created.

Placeholders: `__WORKSPACE_ID__` (23232323), `__APP_ID__` (203530), `__SCHEMA_NAME__` (CUSTOMS), `__ID_OFFSET__`
(921264923435127660; re-check after the first import as in `apex/SPSS1100/import_notes.md`). Regenerate the ready copy with
`python3 -I scripts/gen_apex_spss1900.py --workspace-id=23232323 --app-id=203530 --id-offset=921264923435127660 --schema=CUSTOMS`.

## 2. Prerequisites (in this order)

1. Application 203530 installed from `apex/f203530_full.sql` (it already contains SPSS1900), **or** for a component-only
   import: 203530 with the **SPSS1100 export already imported** (page group `SPSS`). `LOV_SD_PORTS` must not exist in
   203530 yet (it is created here; in 202530 it comes from IMPR1110).
2. Packages compiled as `LIB_APX_USR`: `FORMS_APX` 004, `LOV_APX` 007 (unchanged: `LOV_SD_PORTS`, `REFERENCE_CODES`),
   **`SPSS1900` 001**.
3. Grants to LIB_APX_USR: `SELECT` on `STRG_FEES_SETTINGS`, `SD_PORTS`; `EXECUTE` on `GNRL`, `STR_DB`. The parsing schema
   CUSTOMS needs `SELECT`, `INSERT`, `UPDATE`, `DELETE` on `STRG_FEES_SETTINGS` and `SELECT` on `SD_PORTS`, `CG_REF_CODES`.
4. f345 data: module `SPSS1900` in `SC_SYSTEM_OBJECTS` (hero title, Page Functions); CG_REF_CODES domains
   `FIELD_DATATYPE` (1 حروف, 2 أرقام, 3 تاريخ) and `REC_STATUS` (search grid); the sequence `STRG_FEE_STNG_SEQ` known to
   `GNRL.GET_SEQUENCE_VALUE` for the user's port.

## 3. Import

Full application (recommended): App Builder → Import `apex/f203530_full.sql`, keep application id 203530. Component only:
`@apex/SPSS1900/f203530_spss1900_import.sql` in SQL Workshop / SQLcl, or App Builder → Import, File Type "Page or Component
Export".

## 4. Parameters f345 does not show (check in Page Designer after the import)

All of `work/SPSS1900/step04/uncertain.json`. The ones that matter most (first use in the converted pages):

| Parameter | Why it is uncertain | What to check |
|---|---|---|
| `P1900_START_DATE`, `P1900_END_DATE`: `NATIVE_DATE_PICKER_JET`, `p_attribute_04 'button'`, `05 'N'`, `07 'NONE'`, format `DD-MM-YYYY` | no date page item in f345, f202604 or the earlier pages (f345 has only the plug-in setting) | the calendar button opens, a picked date shows as dd-mm-yyyy, a saved date reloads unchanged |
| `P1900_REC_STATUS`: `NATIVE_SINGLE_CHECKBOX`, `p_attribute_01 'N'`, `02 '1'`, `03 '0'`, default 1 | attributes taken from the f202604 **grid column** REC_STATUS; no checkbox page item in f345 / f202604 | a new record is checked; unchecking saves 0 |
| `P1900_PORT_NAME` Display Only set by the FOS return and the Before Header process | as SPSS1700 `CRTY_ARBC_NAME` | choosing a port in the Popup LOV shows its name; a queried setting shows the name of its port |
| FOS `SETTING_NAME WHEN-VALIDATE-ITEM` / `START_DATE WHEN-VALIDATE-ITEM` warning via `FORMS_APX.MESSAGE` (`apex_application.g_print_success_message`) | the FOS plug-in shows it as a success notification (as IMPR1120) | a new setting with the name, port and start date of an existing one shows "يوجد سجل بنفس القيمه START_DATE,PORT_CD,SETTING_NAME" without stopping |
| DA `SETTING_DATATYPE WHEN-LIST-CHANGED`: `NATIVE_CLEAR` with `p_affected_elements` | not in f345 | changing the data type empties the value |
| Form region `i:u:d` + second `NATIVE_FORM_DML` process on DELETE | as IMPR1140 / SPSS1100 – SPSS1800 | page 0 DELETE asks, deletes, the page opens on a new record |

## 5. Test after the import (UAT)

1. Open page 1900: new record, data type = حروف (1), REC_STATUS checked.
2. Choose a port in the Popup LOV → its name appears. Clear the port → the name is cleared.
3. SETTING_NAME with an Arabic letter → "فضلا .. يجب إدخال اسم المتغير باللغة الانجليزية"; `fee_a-1` → `FEE_A-1`.
4. END_DATE before START_DATE → "تاريخ البداية اكبر من تاريخ النهاية" (DA on either date, validation at CREATE / SAVE).
5. Data type أرقام + value `12a` → "يسمح بإدخال الارقام فقط". Data type تاريخ + `01022027` → `01-02-2027`; `32012027` →
   "يوم خارج المدي"; `01132027` → "شهر خارج المدي"; `0102` → "صيغة إدخال التاريخ خاطئة". Change the data type → the value is cleared.
6. CREATE → saved; `STRG_FEE_STNG_ISN` = next number of `STRG_FEE_STNG_SEQ` of the user's port; the page stays on the record.
7. The same name, port and start date again → warning at once, at CREATE the Text Message `OCO_4790756`
   "يوجد سجل بنفس القيمه تاريخ البداية(م),رمز المنفذ,إسم المتغير", nothing saved.
8. SAVE on a setting whose START_DATE is today or earlier → "لا يمكن التعديل علي هذا المتغير...تاريخ البداية أقل من تاريخ اليوم  <name>"; a future start date → saved.
9. SEARCH → every setting on opening; choose a port → the grid shows only its settings (ordered by name, start date);
   search text narrows; CLEAR empties port and text. Open a row → page 1900 with the record.
10. Page 0 DELETE → confirmation → deleted, page on a new record.

## 6. Open points

Inventory §15: Arabic page title (#1), DDL / constraint names / SETTING_DESCRIPTION length (#2), stored dd-mm-yyyy value
accepted (deviation #3), MISSING SOURCE `STR_DB.RemoveRepeat` / `GNRL.GET_SEQUENCE_VALUE` (#4), port not limited to the
user's port (#5). Package SUGGESTIONs: `TRUNC(SYSDATE)` in `PRE_UPDATE`, empty the port name for an unknown code.
