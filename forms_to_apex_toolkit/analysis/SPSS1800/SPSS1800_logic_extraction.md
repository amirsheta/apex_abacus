# SPSS1800 – Logic Extraction (step 02)

- **Form:** SPSS1800 (module `SPSS1800`, "MAINTAIN SEA PORTS SHIPPING JOURNALS AND REPORTS TYPES."): "صيانة أنواع المحاضر والتقارير" (assumed Arabic title) – reference table `SEA_RPT_TYPES`
- **Package:** `SPSS1800` version 001 – `plsql/SPSS1800/spss1800_spec.sql`, `plsql/SPSS1800/spss1800_body.sql` (NOT COMPILED)
- **Shared packages changed:** none (`LOV_APX` 007 and `FORMS_APX` 004 unchanged; no new shared LOV: RPT_STATUS uses
  `LOV_REC_STATUS` of the SPSS1100 export)
- **Inventory:** `analysis/SPSS1800/SPSS1800_inventory.md` (Forms code quoted in sections 6 and 9)
- **Produced:** 2026-11-29 by Claude Code
- **Rollback:** new package, there is no previous version (rollback = `DROP PACKAGE LIB_APX_USR.SPSS1800; DROP PUBLIC SYNONYM SPSS1800;`).

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | The 15-row block becomes **one record per page** (Form region, key ROWID = `P0_PAGE_PK`) + search page 180001 with all rows | **User decision 2026-11-29** (asked in the SPSS1200 session); the f345 page 0 toolbar works on one key. SPSS1200 set the pattern; SPSS1300, SPSS1400 and SPSS1800 follow it (same Designer code-table shape) |
| 2 | Insert, update and delete through the native Form DML (`i:u:d`); the code is the key check of `RPT_TYPE_CD` and `PRE-DELETE` | the block has no PRE-/POST- trigger; RPT_TYPE_CD.WHEN-VALIDATE-ITEM checks the key, KEY-DELREC checks the children before DELETE_RECORD |
| 3 | `CGRI$CHK_SEA_RPT_TYPES` becomes `PRE_DELETE` with one private helper (`bill_reports_exist`), same text | one Forms unit = one member; a CG helper name with `$` is not kept as a public member (SPSS1100 / SPSS1200 did the same) |
| 4 | No COMMIT in the package: the APEX page commits the delete (Forms: DELETE_RECORD, then SAVE) | CLAUDE.md §7 |
| 5 | `KEY_CONTROL` (role rights of module 1143) has no member: page access and rights are f345 application privileges | CLAUDE.md §8 (no authorization scheme); recorded in the page spec §13 |
| 6 | `CGTE$CHECK_CONSTRAINT_VIO` / ON-ERROR → Text Messages `SRT_PK`, `SBAR_SRT_FK` (FORMS_APX error handler); texts = CIC_AMSG `mess_list` 6 / 5 (Arabic, `scripts/cic_amsg.py`), not the English Designer default | as SPSS1100 – SPSS1300 (user review 2026-11-29) |
| 7 | Common helpers from `FORMS_APX` 004 (`FORM_TRIGGER_FAILURE`, `ROWID_FROM_URL`); no local copy | CLAUDE.md §4a rule 3 |
| 8 | `RPT_STATUS` required with default 1 (Select List without null entry, as SPSS1300) | Forms: Required, Initial Value 1 (inventory §14 #6) |
| 9 | `RPT_TYPE_CD.WHEN-VALIDATE-ITEM` + PU `CGUV$CHK_SRT_PK` → function `RPT_TYPE_CD_VALIDATION` (error text CIC_AMSG 6 "يوجد سجل بنفس القيمه رمز النوع" or NULL); page: DA `RPT_TYPE_CD WHEN-VALIDATE-ITEM` (FOS `FORMS_APX.CHECK_ERROR`) + validation `RPT_TYPE_CD VALIDATION` on CREATE | CLAUDE.md §4a (WHEN-VALIDATE-ITEM = DA + validation, `<ITEM>_VALIDATION`); as SPSS1600 `WHSE_CD_VALIDATION`. Update Allowed = false, so the check only matters for a new record |

## 2. Classification of the Forms code

| Forms object | Group | Target |
|---|---|---|
| SEA_RPT_TYPES.RPT_TYPE_CD.WHEN-VALIDATE-ITEM + PU CGUV$CHK_SRT_PK | item validation | `RPT_TYPE_CD_VALIDATION` (DA + validation) |
| SEA_RPT_TYPES.KEY-DELREC + PU CGRI$CHK_SEA_RPT_TYPES | PRE DML | `PRE_DELETE` (process PRE-DELETE) + Form DML delete + page 0 DELETE confirm |
| FORM.KEY-DELREC (confirm + DELETE_RECORD + COMMIT) | frame | overridden by the block trigger in Forms; page 0 DELETE Confirm in APEX |
| SEA_RPT_TYPES.ON-ERROR + PU CGTE$CHECK_CONSTRAINT_VIO | constraint messages | Text Messages; ORA-2291 / 2290 / -20xxx keep the database text |
| PU CGDV$POPULATE_DYNAMIC_LISTS (+ CG$WHEN_NEW_FORM_INSTANCE) | lists | LOV `LOV_REC_STATUS` (RPT_STATUS, SPSS1100) |
| RPT_TYPE_CD Update Allowed = false | UI rule | Read Only condition `:P0_PAGE_PK IS NOT NULL` (no member) |
| FORM.PRE-FORM → PU KEY_CONTROL | security | f345 privileges (no member) |
| RPT_TYPE_DESC.KEY-LISTVAL, KEY-HELP | boilerplate | dropped |
| PU EXEC_FUNS, ADJ_FUNS | – | dropped (`NULL;`) |
| FORM.WHEN-NEW-FORM-INSTANCE, timers, frame, PU EXECUTE_FUNCTION, MOUSE_CLICK, PRINT_REPORT, TOGGEL_WND, CHECK_TIMEOUT | frame | f345 page template, page 0 toolbar, FUNCS |

## 3. Built-in replacements

| Trigger | Built-in | Replacement | Where |
|---|---|---|---|
| RPT_TYPE_CD.WHEN-VALIDATE-ITEM | `name_in`, `Des$Form_errors.PUSH / RAISE_FAILURE` | bind parameter; error text returned, raised by `FORMS_APX.CHECK_ERROR` / the validation | DA / validation |
| KEY-DELREC | `DELETE_RECORD`, `Des$Form_errors.PUSH / RAISE_FAILURE` | Form DML delete; `FORMS_APX.FORM_TRIGGER_FAILURE(text)` | process / package |
| FORM.KEY-DELREC | `STR.DispAlert` confirm, `COMMIT` | page 0 DELETE Confirm, page commit | page 0 |
| CGDV$POPULATE_DYNAMIC_LISTS | `CREATE_GROUP_FROM_QUERY`, `POPULATE_GROUP`, `POPULATE_LIST` | shared LOVs (Select List) | items |
| PRE-FORM | `KEY_CONTROL`, `SET_ITEM_PROPERTY(SAVE / REMOVE, ENABLED)` | f345 privileges | application |

## 4. Package members

| Member | Kind | Called from APEX | Source |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | process P0_PAGE_PK CHECK | f345 key |
| `PRE_DELETE` | procedure | process PRE-DELETE | SEA_RPT_TYPES.KEY-DELREC + CGRI$CHK_SEA_RPT_TYPES |
| `RPT_TYPE_CD_VALIDATION` | function → error text | validation RPT_TYPE_CD VALIDATION, DA RPT_TYPE_CD WHEN-VALIDATE-ITEM | RPT_TYPE_CD.WHEN-VALIDATE-ITEM + CGUV$CHK_SRT_PK |
| private `bill_reports_exist` | helper | – | CGRI$CHK_SEA_RPT_TYPES cursor (SEA_BL_ACTN_RPTS) |

## 5. Grants needed by LIB_APX_USR (definer rights)

`SELECT` on `SEA_RPT_TYPES`, `SEA_BL_ACTN_RPTS`; `EXECUTE` on `FORMS_APX`. The Form DML runs in the
parsing schema `CUSTOMS` (`SELECT, INSERT, UPDATE, DELETE` on `SEA_RPT_TYPES`, `SELECT` on `CG_REF_CODES` for CUSTOMS).

## 6. Checks run (2026-11-29)

Through `scripts/gen_apex_spss1800.py`: `parameter_names.py` (no unqualified parameter in SQL, no private function in SQL),
`forms_apx_helpers.py` (no helper copy, no unknown FORMS_APX call), every identifier ≤ 30 bytes, no `I_ / IO_ / O_`
parameter, every member the page calls is in the spec; no COMMIT / ROLLBACK. Not compiled (CLAUDE.md §6.10).
