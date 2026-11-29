# SPSS1300 – Logic Extraction (step 02)

- **Form:** SPSS1300 (module `SPSS1300`, "MAINTAIN CONTAINERS TYPES."): "صيانة أنواع الحاويات" – reference table `CNTNR_TYPES`
- **Package:** `SPSS1300` version 001 – `plsql/SPSS1300/spss1300_spec.sql`, `plsql/SPSS1300/spss1300_body.sql` (NOT COMPILED)
- **Shared packages changed:** none (`LOV_APX` 007 and `FORMS_APX` 004 unchanged; no new shared LOV: TYPE_STATUS uses
  `LOV_REC_STATUS` of the SPSS1100 export)
- **Inventory:** `analysis/SPSS1300/SPSS1300_inventory.md` (Forms code quoted in sections 6 and 9)
- **Produced:** 2026-11-29 by Claude Code
- **Rollback:** new package, there is no previous version (rollback = `DROP PACKAGE LIB_APX_USR.SPSS1300; DROP PUBLIC SYNONYM SPSS1300;`).

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | The 15-row block becomes **one record per page** (Form region, key ROWID = `P0_PAGE_PK`) + search page 130001 with all rows | **User decision 2026-11-29** (asked in the SPSS1200 session); the f345 page 0 toolbar works on one key. SPSS1200 set the pattern; SPSS1300 follows it (same Designer code-table shape) |
| 2 | Insert, update and delete through the native Form DML (`i:u:d`); only `PRE-DELETE` is code | the block has no PRE-/POST- trigger; KEY-DELREC checks the children before DELETE_RECORD |
| 3 | `CGRI$CHK_CNTNR_TYPES` becomes `PRE_DELETE` with two private helpers (`containers_exist`, `storage_containers_exist`), same texts and order | one Forms unit = one member; a CG helper name with `$` is not kept as a public member (SPSS1100 / SPSS1200 did the same) |
| 4 | No COMMIT in the package: the APEX page commits the delete (Forms: DELETE_RECORD, then SAVE) | CLAUDE.md §7 |
| 5 | `KEY_CONTROL` (role rights of module 1143) has no member: page access and rights are f345 application privileges | CLAUDE.md §8 (no authorization scheme); recorded in the page spec §13 |
| 6 | `CGTE$CHECK_CONSTRAINT_VIO` / ON-ERROR → Text Messages `CNTT_PK`, `VC_CT_FK`, `BSC_CT_FK` (FORMS_APX error handler) | as SPSS1100 |
| 7 | Common helpers from `FORMS_APX` 004 (`FORM_TRIGGER_FAILURE`, `ROWID_FROM_URL`); no local copy | CLAUDE.md §4a rule 3 |
| 8 | `MIN_TARE_WGT` (decimal, -999999.9999 .. 999999.9999) has no member: native Number Field Minimum / Maximum Value | no Forms trigger on the item; range = item properties |

## 2. Classification of the Forms code

| Forms object | Group | Target |
|---|---|---|
| CNTNR_TYPES.KEY-DELREC + PU CGRI$CHK_CNTNR_TYPES | PRE DML | `PRE_DELETE` (process PRE-DELETE) + Form DML delete + page 0 DELETE confirm |
| FORM.KEY-DELREC (confirm + DELETE_RECORD + COMMIT) | frame | overridden by the block trigger in Forms; page 0 DELETE Confirm in APEX |
| CNTNR_TYPES.ON-ERROR + PU CGTE$CHECK_CONSTRAINT_VIO | constraint messages | Text Messages; ORA-2291 / 2290 / -20xxx keep the database text |
| PU CGDV$POPULATE_DYNAMIC_LISTS (+ CG$WHEN_NEW_FORM_INSTANCE) | lists | LOV `LOV_REC_STATUS` (TYPE_STATUS, SPSS1100) |
| CNTNR_TYPE_CD Update Allowed = false | UI rule | Read Only condition `:P0_PAGE_PK IS NOT NULL` (no member) |
| FORM.PRE-FORM → PU KEY_CONTROL | security | f345 privileges (no member) |
| CNTNR_TYPE.KEY-LISTVAL, KEY-HELP | boilerplate | dropped |
| PU EXEC_FUNS, ADJ_FUNS | – | dropped (`NULL;`) |
| FORM.WHEN-NEW-FORM-INSTANCE, timers, frame, PU EXECUTE_FUNCTION, MOUSE_CLICK, PRINT_REPORT, TOGGEL_WND, CHECK_TIMEOUT | frame | f345 page template, page 0 toolbar, FUNCS |

## 3. Built-in replacements

| Trigger | Built-in | Replacement | Where |
|---|---|---|---|
| KEY-DELREC | `DELETE_RECORD`, `Des$Form_errors.PUSH / RAISE_FAILURE` | Form DML delete; `FORMS_APX.FORM_TRIGGER_FAILURE(text)` | process / package |
| FORM.KEY-DELREC | `STR.DispAlert` confirm, `COMMIT` | page 0 DELETE Confirm, page commit | page 0 |
| CGDV$POPULATE_DYNAMIC_LISTS | `CREATE_GROUP_FROM_QUERY`, `POPULATE_GROUP`, `POPULATE_LIST` | shared LOVs (Select List) | items |
| PRE-FORM | `KEY_CONTROL`, `SET_ITEM_PROPERTY(SAVE / REMOVE, ENABLED)` | f345 privileges | application |

## 4. Package members

| Member | Kind | Called from APEX | Source |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | process P0_PAGE_PK CHECK | f345 key |
| `PRE_DELETE` | procedure | process PRE-DELETE | CNTNR_TYPES.KEY-DELREC + CGRI$CHK_CNTNR_TYPES |
| private `containers_exist`, `storage_containers_exist` | helpers | – | CGRI$CHK_CNTNR_TYPES cursors |

## 5. Grants needed by LIB_APX_USR (definer rights)

`SELECT` on `CNTNR_TYPES`, `VSSL_CNTNRS`, `BA_STRG_CNTNRS`; `EXECUTE` on `FORMS_APX`. The Form DML runs in the
parsing schema `CUSTOMS` (`SELECT, INSERT, UPDATE, DELETE` on `CNTNR_TYPES`, `SELECT` on `CG_REF_CODES` for CUSTOMS).

## 6. Checks run (2026-11-29)

Through `scripts/gen_apex_spss1300.py`: `parameter_names.py` (no unqualified parameter in SQL, no private function in SQL),
`forms_apx_helpers.py` (no helper copy, no unknown FORMS_APX call), every identifier ≤ 30 bytes, no `I_ / IO_ / O_`
parameter, every member the page calls is in the spec; no COMMIT / ROLLBACK. Not compiled (CLAUDE.md §6.10).

## Message texts (2026-11-29, package version 002)

Every `Des$Form_errors.MSGGETTEXT(n, <English default>, p1, p2)` text now uses the library CIC_AMSG (`Des$Message.mess_list`, Arabic), which is what the form really shows: the English default is used by MsgGetText only when n = 0. 2 text(s) in the package and 3 Text Messages changed (for example 13 → "هذا <p1> غير موجود", 6 → "يوجد سجل بنفس القيمه <p1>", 78 → "<p1> يجب إدخاله", 5 → "لا يمكن حذف  <p1> طالما أن التابع <p2> موجود"). Library logic and check: `scripts/cic_amsg.py`. Previous version: `rollback/SPSS1300/messages_v001/`. No logic change.
