# SPSS1900 – Logic Extraction (step 02)

- **Form:** SPSS1900 (module `SPSS1900`, title "CR1989"): "متغيرات رسوم الأرضيات" (assumed Arabic title) – storage-fee settings of a port, table `STRG_FEES_SETTINGS`
- **Package:** `SPSS1900` version 001 – `plsql/SPSS1900/spss1900_spec.sql`, `plsql/SPSS1900/spss1900_body.sql` (NOT COMPILED)
- **Shared packages changed:** none (`LOV_APX` 007 and `FORMS_APX` 004 unchanged; the new shared LOVs `LOV_SD_PORTS` and
  `LOV_FIELD_DATATYPE` use the existing functions `LOV_APX.LOV_SD_PORTS` and `LOV_APX.REFERENCE_CODES`)
- **Inventory:** `analysis/SPSS1900/SPSS1900_inventory.md` (Forms code quoted in sections 6 and 9)
- **Produced:** 2026-11-29 by Claude Code
- **Rollback:** new package, there is no previous version (rollback = `DROP PACKAGE LIB_APX_USR.SPSS1900; DROP PUBLIC SYNONYM SPSS1900;`).

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | The 10-row block becomes **one record per page** (Form region, key ROWID = `P0_PAGE_PK`) + search page 190001 with the rows, filtered by port | **User decision 2026-11-29** for multi-record code tables (SPSS1200 – SPSS1800); the f345 page 0 toolbar works on one key |
| 2 | The control block `SC_PORTS` has no member of its own except the port name: its `PORT_CD` is the page item `P1900_PORT_CD` on the column PORT_CD (so `PORT_CD := SC_PORTS.PORT_CD` of PRE-INSERT / PRE-UPDATE needs no code) and the filter `P190001_PORT_CD` of the search page (the block WHERE clause) | one item instead of a copy between two items; behaviour kept |
| 3 | Insert, update and delete through the native Form DML (`i:u:d`); `PRE_INSERT` fills `STRG_FEE_STNG_ISN` from `GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'STRG_FEE_STNG_SEQ')`, `PRE_UPDATE` refuses a setting that has started | block PRE-INSERT / PRE-UPDATE; the second sequence call (`CGUI$GET_NEXT_STRG_FEE_STNG_SE`) is never reached and has no member |
| 4 | WHEN-VALIDATE-ITEM triggers → `<ITEM>_VALIDATION` (error text) + a side-effect procedure for the FOS DA: `SETTING_NAME_VALIDATE_ITEM` (UPPER), `START_DATE_WHEN_VALIDATE_ITEM`, `SETTING_VALUE_VALIDATE_ITEM` (RemoveRepeat, dd-mm-yyyy), `PORT_CD_WHEN_VALIDATE_ITEM` (name) | CLAUDE.md §4a rule 2. `SETTING_NAME_WHEN_VALIDATE_ITEM` (31 bytes) and `SETTING_VALUE_WHEN_VALIDATE_ITEM` (32 bytes) drop `WHEN_` (CLAUDE.md §4) |
| 5 | The name / port / start date check of Designer (`CGUV$CHK_OCO_4790756`, `PUSH ... 'W'` without `RAISE_FAILURE`) is a **warning**: private `warn_setting_exists` → `FORMS_APX.MESSAGE`; only a new record is checked (the queried-record branch of the unit can never find a row) | as IMPR1120 (PUSH without failure = MESSAGE); unique key `OCO_4790756` refuses the duplicate at save (Text Message) |
| 6 | Dates are DATE parameters; the page converts the Date Picker text with `TO_DATE(:P1900_X, 'DD-MM-YYYY')` (the Forms mask) | no NLS dependence; Forms compares DATE values |
| 7 | `SETTING_VALUE_VALIDATION` checks the typed form `ddmmyyyy` of a data-type-3 value **and** the stored form `dd-mm-yyyy` (private `typed_date_text`) | APEX validates at every submit; the Forms check would refuse the value it stored (inventory §14 #2, **deviation §15 #3**) |
| 8 | `STR_DB.RemoveRepeat` and `GNRL.GET_SEQUENCE_VALUE` (DB packages, MISSING SOURCE) are called unchanged | CLAUDE.md §6.7 (no invented code) |
| 9 | `CGTE$CHECK_CONSTRAINT_VIO` / ON-ERROR → Text Messages `SFS_PK`, `OCO_4790756` (FORMS_APX error handler); texts = CIC_AMSG `mess_list` 6 (Arabic, `scripts/cic_amsg.py`) | as SPSS1100 – SPSS1800 (user review 2026-11-29) |
| 10 | No COMMIT in the package; no delete check (the form has none) | CLAUDE.md §7; FORM.KEY-DELREC = NIB confirmation + delete |

## 2. Classification of the Forms code

| Forms object | Group | Target |
|---|---|---|
| SC_PORTS.PORT_CD.WHEN-VALIDATE-ITEM | look-up | `PORT_CD_WHEN_VALIDATE_ITEM` (DA + Before Header process) |
| SC_PORTS.PORT_CD.KEY-LISTVAL, BUTT, PU CALL_SD_PORTS_LOV (LOV form LOV_SD_PORTS) | LOV | Popup LOV `LOV_SD_PORTS` (no member) |
| SC_PORTS.PORT_CD.KEY-NEXT-ITEM + STRG_FEES_SETTINGS.WHEN-NEW-BLOCK-INSTANCE (EXECUTE_QUERY) | query | search page 190001, refresh on port change (no member) |
| STRG_FEES_SETTINGS.PRE-INSERT + PU CGUI$GET_NEXT_STRG_FEE_STNG_SE | PRE DML | `PRE_INSERT` (process PRE-INSERT) |
| STRG_FEES_SETTINGS.PRE-UPDATE | PRE DML | `PRE_UPDATE` (process PRE-UPDATE) |
| SETTING_NAME.WHEN-VALIDATE-ITEM (+ CGUV$CHK_OCO_4790756) | item validation | `SETTING_NAME_VALIDATION`, `SETTING_NAME_VALIDATE_ITEM` |
| START_DATE.WHEN-VALIDATE-ITEM (+ CGUV$CHK_OCO_4790756) | item validation | `START_DATE_VALIDATION`, `START_DATE_WHEN_VALIDATE_ITEM` |
| END_DATE.WHEN-VALIDATE-ITEM | item validation | `END_DATE_VALIDATION` (DA + validation END_DATE VALIDATION) |
| SETTING_VALUE.WHEN-VALIDATE-ITEM | item validation + format | `SETTING_VALUE_VALIDATION`, `SETTING_VALUE_VALIDATE_ITEM` |
| SETTING_DATATYPE.WHEN-LIST-CHANGED | UI | DA native Clear (no member) |
| STRG_FEES_SETTINGS.ON-ERROR + PU CGTE$CHECK_CONSTRAINT_VIO | constraint messages | Text Messages; ORA-2291 / 2292 / 2290 / -20xxx keep the database text |
| PU CGDV$POPULATE_DYNAMIC_LISTS (+ CG$WHEN_NEW_FORM_INSTANCE) | lists | LOV `LOV_FIELD_DATATYPE` |
| STRG_FEES_SETTINGS.KEY-DUPREC | record key | dropped (no Duplicate Record) |
| KEY-LISTVAL guards of items without LOV, date calendars (KEY-LISTVAL / KEY-F4), KEY-HELP | boilerplate | dropped; Date Picker items |
| PU EXEC_FUNS, ADJ_FUNS | – | dropped (`NULL;`) |
| FORM triggers (NIB frame), EDI_MSG, timers, PU EXECUTE_FUNCTION, MOUSE_CLICK, PRINT_REPORT, TOGGEL_WND, CHECK_*, EDI_* | frame | f345 page template, page 0 toolbar, FUNCS; EDI ticker dropped |

## 3. Built-in replacements

| Trigger | Built-in | Replacement | Where |
|---|---|---|---|
| item WHEN-VALIDATE-ITEM | `STR.DISPALERT` + `RAISE FORM_TRIGGER_FAILURE` | error text returned, raised by `FORMS_APX.CHECK_ERROR` / the validation | DA / validation |
| CGUV$CHK_KEYS_ON_VAL_FLD | `name_in`, `Des$Form_errors.PUSH(..., 'W')` | bind parameters; `FORMS_APX.MESSAGE` | FOS |
| PRE-UPDATE | `STR.DISPALERT` + `RAISE Form_Trigger_Failure` | `FORMS_APX.FORM_TRIGGER_FAILURE(text)` | process |
| PRE-INSERT | `:PARAMETER.P_CURR_PORT_CD` | application item `P_CURR_PORT_CD` | process |
| CALL_SD_PORTS_LOV | `CALL_FORM`, parameter list, `:GLOBAL.PORT_CD / PORT_NAME` | Popup LOV + FOS port name | item / DA |
| WHEN-NEW-BLOCK-INSTANCE | `EXECUTE_QUERY`, `:SYSTEM.MESSAGE_LEVEL` | IG refresh | page 190001 |
| WHEN-LIST-CHANGED | `:SETTING_VALUE := NULL` | DA Clear | page 1900 |
| CGDV$POPULATE_DYNAMIC_LISTS | `CREATE_GROUP_FROM_QUERY`, `POPULATE_GROUP`, `POPULATE_LIST` | shared LOV (Select List) | item |
| START_DATE / END_DATE KEY-LISTVAL / KEY-F4 | `intrface.Disp_Calendar`, `Disp_date_con` | Date Picker | items |

## 4. Package members

| Member | Kind | Called from APEX | Source |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | process P0_PAGE_PK CHECK | f345 key |
| `PORT_CD_WHEN_VALIDATE_ITEM` | procedure (IN OUT name) | DA + Before Header process PORT_CD WHEN-VALIDATE-ITEM | SC_PORTS.PORT_CD.WHEN-VALIDATE-ITEM |
| `SETTING_NAME_VALIDATION` | function → error text | validation SETTING_NAME VALIDATION | SETTING_NAME.WHEN-VALIDATE-ITEM |
| `SETTING_NAME_VALIDATE_ITEM` | procedure (IN OUT name) | DA SETTING_NAME WHEN-VALIDATE-ITEM | SETTING_NAME.WHEN-VALIDATE-ITEM + CGUV$CHK_OCO_4790756 |
| `START_DATE_VALIDATION` | function → error text | (by START_DATE_WHEN_VALIDATE_ITEM) | START_DATE.WHEN-VALIDATE-ITEM |
| `START_DATE_WHEN_VALIDATE_ITEM` | procedure | DA START_DATE WHEN-VALIDATE-ITEM | START_DATE.WHEN-VALIDATE-ITEM + CGUV$CHK_OCO_4790756 |
| `END_DATE_VALIDATION` | function → error text | validation END_DATE VALIDATION, DA END_DATE WHEN-VALIDATE-ITEM | END_DATE.WHEN-VALIDATE-ITEM |
| `SETTING_VALUE_VALIDATION` | function → error text | validation SETTING_VALUE VALIDATION | SETTING_VALUE.WHEN-VALIDATE-ITEM |
| `SETTING_VALUE_VALIDATE_ITEM` | procedure (IN OUT value) | DA SETTING_VALUE WHEN-VALIDATE-ITEM | SETTING_VALUE.WHEN-VALIDATE-ITEM |
| `PRE_INSERT` | procedure (IN OUT ISN) | process PRE-INSERT | STRG_FEES_SETTINGS.PRE-INSERT |
| `PRE_UPDATE` | procedure | process PRE-UPDATE | STRG_FEES_SETTINGS.PRE-UPDATE |
| private `setting_exists`, `warn_setting_exists` | helpers | – | PU CGUV$CHK_OCO_4790756 |
| private `typed_date_text` | helper | – | decision 7 |

## 5. Grants needed by LIB_APX_USR (definer rights)

`SELECT` on `STRG_FEES_SETTINGS`, `SD_PORTS`; `EXECUTE` on `FORMS_APX`, `GNRL`, `STR_DB`. The Form DML runs in the
parsing schema `CUSTOMS` (`SELECT, INSERT, UPDATE, DELETE` on `STRG_FEES_SETTINGS`, `SELECT` on `SD_PORTS`, `CG_REF_CODES`
for the search grid and the LOVs).

## 6. Checks run (2026-11-29)

Through `scripts/gen_apex_spss1900.py`: `parameter_names.py` (no unqualified parameter in SQL – found and fixed: the
`INTO P_PORT_NAME` target of `PORT_CD_WHEN_VALIDATE_ITEM` – no private function in SQL), `forms_apx_helpers.py` (no helper
copy, no unknown FORMS_APX call), every identifier ≤ 30 bytes, no `I_ / IO_ / O_` parameter, every member the page calls is
in the spec; no COMMIT / ROLLBACK. Not compiled (CLAUDE.md §6.10).
