# SPSS1700 – Logic Extraction (step 02)

- **Form:** SPSS1700 (module `SPSS1700`, window "Oil Buyers"): oil buyers of a port (`OIL_BUYERS`)
- **Package:** `SPSS1700` version 001 – `plsql/SPSS1700/spss1700_spec.sql`, `plsql/SPSS1700/spss1700_body.sql` (NOT COMPILED)
- **Shared packages changed:** none (`LOV_APX` and `FORMS_APX` 004 unchanged; the Popup LOV reuses `LOV_COUNTRIES` of the
  SPSS1100 export, function `LOV_APX.LOV_COUNTRIES`)
- **Inventory:** `analysis/SPSS1700/SPSS1700_inventory.md` (Forms code quoted in sections 6 and 9)
- **Produced:** 2026-11-29 by Claude Code; model SPSS1100 (same frame and key pattern)
- **Rollback:** new package, there is no previous version (rollback = `DROP PACKAGE LIB_APX_USR.SPSS1700; DROP PUBLIC SYNONYM SPSS1700;`).

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | Page key `P0_PAGE_PK` = ROWID of `OIL_BUYERS` (URL-safe on the search page); `P0_PAGE_PK_CHECK` accepts a buyer of any port | block OIL_BUYERS has no WHERE clause (inventory §14 #2); as SPSS1100 |
| 2 | Insert, update and delete through the native Form DML (`i:u:d`); PRE-INSERT / PRE-UPDATE / PRE-DELETE processes before it | the block allows all three; KEY-DELREC deletes after the confirmation |
| 3 | Typing an existing BUYER_NBR = check (18-20) + Submit `EXECUTE_QUERY`; `PRE_QUERY` returns the ROWID of the checked (PORT_CD, BUYER_NBR) for `P0_PAGE_PK` | BUYER_NBR.WHEN-VALIDATE-ITEM + PRE-QUERY + BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE; Forms filtered on BUYER_NBR only (inventory §14 #3) |
| 4 | The BUYER_EXT_NBR uniqueness (18-417) stays a commit-time check in `PRE_INSERT` / `PRE_UPDATE` (private `check_buyer_ext_nbr`); PRE_UPDATE reads the database value of the row for `GET_ITEM_PROPERTY(DATABASE_VALUE)` and, as Forms, checks only when it differs (a NULL database value skips the check) | behaviour unchanged |
| 5 | `STD_NAME := BUYER_ARBC_NAME` only in `PRE_INSERT`; `-- SUGGESTION:` in PRE_UPDATE | Forms rule by omission (inventory §14 #5) |
| 6 | The COMMIT of `TMPLT.KEY_DELETE_RECORD` is the APEX page commit; no COMMIT in the package | the confirmation + delete + commit is one page submit (page 0 DELETE) |
| 7 | The bill of lading check of `CGRI$CHK_OIL_BUYERS` runs in `PRE_DELETE` before the activity log; the Text Message `VB_OBYR_FK` has the same text for a bill added meanwhile | KEY-DELREC / ON-ERROR 2292 |
| 8 | CTRY_CD2.WHEN-VALIDATE-ITEM is split: `CTRY_CD2_VALIDATION` (1-80, validation on CREATE / SAVE) and `CTRY_CD2_WHEN_VALIDATE_ITEM` (country name; an empty code empties it = `CGSF$CLRLU_OIL_BUYERS_OBYR_CTR`) | CLAUDE.md §4a rule 2 |
| 9 | `GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'SEA_OIL_BUYER_NBR')` is called unchanged | MISSING SOURCE (DB package); same call as SPSS1100 / ACTIVITY_DB |
| 10 | Common helpers from `FORMS_APX` 004 (`ARABIC_MESSAGE`, `CHECK_ERROR`, `FORM_TRIGGER_FAILURE`, `ROWID_FROM_URL`); no local copy | CLAUDE.md §4a rule 3 |
| 11 | `Des$Form_errors.MSGGETTEXT` texts from `CIC_AMSG.pld` (`Des$Message.mess_list`), not the English default: 5 → "لا يمكن حذف  مشتري البترول طالما أن التابع بوليصة الشحن البحري موجود" (PRE_DELETE, Text Message VB_OBYR_FK), 6 → "يوجد سجل بنفس القيمه PORT_CD,BUYER_NBR" (Text Message OBYR_PK) | user review 2026-11-29 (SPSS1100 v002) |

## 2. Classification of the Forms code

| Forms object | Group | Target |
|---|---|---|
| OIL_BUYERS.PRE-QUERY + BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE | QUERY | `PRE_QUERY` (process EXECUTE-QUERY) |
| OIL_BUYERS.POST-QUERY + CGFK$QRY_OIL_BUYERS_OBYR_SDP_F / _OBYR_CTRY_ | QUERY | `POST_QUERY` (global reset dropped; messages without RAISE dropped: the FKs guarantee the rows) |
| OIL_BUYERS.WHEN-CREATE-RECORD | INITIALISATION | `WHEN_CREATE_RECORD` (Before Header, new record); PORT_CD readonly item |
| OIL_BUYERS.BUYER_NBR.WHEN-VALIDATE-ITEM | VALIDATION + NAVIGATION | `BUYER_NBR_VALIDATION` + DA Submit EXECUTE_QUERY |
| OIL_BUYERS.CTRY_CD2.WHEN-VALIDATE-ITEM (+ CGFK$CHK_OIL_BUYERS_OBYR_CTRY_, CGSF$CLRLU_OIL_BUYERS_OBYR_CTR) | VALIDATION (split) | `CTRY_CD2_VALIDATION` (1-80) + `CTRY_CD2_WHEN_VALIDATE_ITEM` (CRTY_ARBC_NAME) |
| OIL_BUYERS.PORT_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_OIL_BUYERS_OBYR_SDP_F) | VALIDATION | dropped (PORT_CD is never entered) |
| OIL_BUYERS.PRE-INSERT | PRE DML | `PRE_INSERT` (BUYER_EXT_NBR unique, buyer number, STD_NAME, activity 1) |
| OIL_BUYERS.PRE-UPDATE | PRE DML | `PRE_UPDATE` (changed BUYER_EXT_NBR unique, activity 2) |
| OIL_BUYERS.KEY-DELREC (CGRI$CHK_OIL_BUYERS, TMPLT.KEY_DELETE_RECORD) + OIL_BUYERS.PRE-DELETE | PRE DML | `PRE_DELETE` (bill of lading check, activity 3) + page 0 DELETE confirm |
| OIL_BUYERS.CTRY_CD2.KEY-LISTVAL → PU LOV_CTR (CALL_FORM LOV_CTR, STATUS = 1) + button CTRY_CD22 | LOV | Popup LOV `LOV_COUNTRIES` (`LOV_APX.LOV_COUNTRIES`: active countries); `:GLOBAL.EXEC_QUERY_NOW := 1` of LOV_CTR dropped |
| OIL_BUYERS.PORT_CD.KEY-LISTVAL + button PORT_CD2 | LOV | dropped (PORT_CD is never enterable) |
| OIL_BUYERS.ON-ERROR + PU CGTE$CHECK_CONSTRAINT_VIO | constraint messages | Text Messages `OBYR_PK`, `OBYR_SDP_FK`, `OBYR_CTRY_FK`, `VB_OBYR_FK`; ORA-01031 texts and the SDP_PK / CTRY_PK branches (other tables) dropped |
| KEY-LISTVAL ×7 of non-LOV items (Designer "may the LOV be shown" check) | boilerplate | dropped |
| OIL_BUYERS.KEY-HELP, FORM.KEY-HELP | boilerplate | dropped |
| PU EXEC_FUNS, ADJ_FUNS | – | dropped (`NULL;`) |
| FORM.PRE-FORM, WHEN-NEW-FORM-INSTANCE, timers, NIB / TMPLT frame, PU EXECUTE_FUNCTION, MOUSE_CLICK | frame | dropped / f345 page template, page 0 toolbar, FUNCS |

## 3. Built-in replacements

| Trigger | Built-in | Replacement | Where |
|---|---|---|---|
| BUYER_NBR.WHEN-VALIDATE-ITEM, PRE-QUERY | `:GLOBAL.PORT_CD / BUYER_NBR / Exec_Query_Now` | request `EXECUTE_QUERY` + `P0_PAGE_PK` | DA + process |
| BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE | `CLEAR_BLOCK(NO_VALIDATE)`, `EXECUTE_QUERY` | branch to the page with the new `P0_PAGE_PK` | branch |
| WHEN-CREATE-RECORD | `SET_ITEM_PROPERTY('OIL_BUYERS.PORT_CD', ENABLED, PROPERTY_FALSE)` | readonly Text Field `P1700_PORT_CD` | item |
| PRE-UPDATE | `GET_ITEM_PROPERTY(..., DATABASE_VALUE)` | SELECT of the row before the Form DML | `PRE_UPDATE` |
| KEY-DELREC | `TMPLT.KEY_DELETE_RECORD` (`STR.DispAlert` confirm, `DELETE_RECORD`, `COMMIT`) | page 0 DELETE (Confirm) + Form DML delete | page 0 / process |
| CTRY_CD2.KEY-LISTVAL | `CALL_FORM('LOV_CTR')`, parameter list, `:GLOBAL.CTRY_CD / CRTY_ARBC_NAME` | Popup LOV `LOV_COUNTRIES` + DA on change | item / DA |
| KEY-LISTVAL buttons | `GO_ITEM`, `DO_KEY('List_values')` | Popup LOV button | item |
| PRE-INSERT, PRE-UPDATE, PRE-DELETE, validations | `RAISE FORM_TRIGGER_FAILURE`, `STR.DispArbMsg` | `FORMS_APX.FORM_TRIGGER_FAILURE(text)` / returned error text, `FORMS_APX.ARABIC_MESSAGE` | package |
| PRE-INSERT, PRE-UPDATE, PRE-DELETE | `ACTIVITY.ADD_ACTIVITY` (CIC_LIB, reads the form parameters) | `ACTIVITY_DB.ADD_ACTIVITY` with `P_CURR_PORT_CD`, `SSO_APP_USER`, `P_GLOBAL_V_WS_ID` | private `add_activity` |

## 4. Package members

| Member | Kind | Called from APEX | Source |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | process P0_PAGE_PK CHECK | f345 key |
| `PRE_QUERY` | function → ROWID | process EXECUTE-QUERY | OIL_BUYERS.PRE-QUERY + BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE |
| `POST_QUERY` | procedure | process POST-QUERY | OIL_BUYERS.POST-QUERY |
| `WHEN_CREATE_RECORD` | procedure | process WHEN-CREATE-RECORD | OIL_BUYERS.WHEN-CREATE-RECORD |
| `BUYER_NBR_VALIDATION` | function → error text | validation + DA | BUYER_NBR.WHEN-VALIDATE-ITEM |
| `CTRY_CD2_VALIDATION` | function → error text | validation | CTRY_CD2.WHEN-VALIDATE-ITEM |
| `CTRY_CD2_WHEN_VALIDATE_ITEM` | procedure | DA (FOS) | CTRY_CD2.WHEN-VALIDATE-ITEM |
| `PRE_INSERT` | procedure | process PRE-INSERT | OIL_BUYERS.PRE-INSERT |
| `PRE_UPDATE` | procedure | process PRE-UPDATE | OIL_BUYERS.PRE-UPDATE |
| `PRE_DELETE` | procedure | process PRE-DELETE | OIL_BUYERS.KEY-DELREC + PRE-DELETE |
| private `add_activity`, `check_buyer_ext_nbr`, `bill_of_lading_exists`, `port_name`, `country_name` | helpers | – | ACTIVITY.ADD_ACTIVITY, PRE-INSERT / PRE-UPDATE, CGRI$CHK_OIL_BUYERS, CGFK$* |

## 5. Grants needed by LIB_APX_USR (definer rights)

`SELECT` on `OIL_BUYERS`, `SD_PORTS`, `COUNTRIES`, `VSSL_BLS`; `EXECUTE` on `GNRL`, `STR_DB` (through FORMS_APX),
`ACTIVITY_DB`, `FORMS_APX`. The Form DML runs in the parsing schema `CUSTOMS` (`INSERT / UPDATE / DELETE` on `OIL_BUYERS`).

## 6. Checks run (2026-11-29)

`scripts/gen_apex_spss1700.py` self-check: `scripts/parameter_names.py` (no unqualified parameter in SQL, no private
function in SQL), `scripts/forms_apx_helpers.py` (no helper copy, no unknown FORMS_APX call), `scripts/cic_amsg.py`, every
identifier ≤ 30 bytes, no `I_ / IO_ / O_` parameter, every member called by the page is in the spec. No COMMIT / ROLLBACK.
Not compiled (CLAUDE.md §6.10).
