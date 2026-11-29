# SPSS1100 – Logic Extraction (step 02)

- **Form:** SPSS1100 (module `SPSS1100`): "صيانة بيانات البواخر" – ships registered in a port (`SHIPS`)
- **Package:** `SPSS1100` version 002 – `plsql/SPSS1100/spss1100_spec.sql`, `plsql/SPSS1100/spss1100_body.sql` (NOT COMPILED)
- **Shared packages changed:** none (`LOV_APX` 007 and `FORMS_APX` 004 unchanged; the shared LOVs of application 203530 call
  the existing functions `LOV_APX.REFERENCE_CODES` and `LOV_APX.LOV_COUNTRIES`)
- **Inventory:** `analysis/SPSS1100/SPSS1100_inventory.md` (Forms code quoted in sections 6 and 9)
- **Produced:** 2026-11-29 by Claude Code
- **Rollback:** new package, there is no previous version (rollback = `DROP PACKAGE LIB_APX_USR.SPSS1100; DROP PUBLIC SYNONYM SPSS1100;`).

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | Page key `P0_PAGE_PK` = ROWID of `SHIPS` (URL-safe on the search page); `P0_PAGE_PK_CHECK` accepts a ship of any port | block SHIPS has no WHERE clause (inventory §14 #2); as IMPR1210 |
| 2 | Insert, update and delete through the native Form DML (`i:u:d`); PRE-INSERT / PRE-UPDATE / PRE-DELETE processes before it | the block allows all three; KEY-DELREC deletes after the confirmation |
| 3 | The update rule of WHEN-NEW-RECORD-INSTANCE (`SET_BLOCK_PROPERTY UPDATE_ALLOWED` false when a vessel manifest exists) is the BOOLEAN `SHIPS_IS_READ_ONLY` (item Read Only conditions) and is checked again in `PRE_UPDATE` | CLAUDE.md §4c rule 1; a request can be sent from the browser by hand |
| 4 | Typing an existing SHIP_CD = check (18-43) + Submit `EXECUTE_QUERY`; `PRE_QUERY` returns the ROWID for `P0_PAGE_PK` | SHIP_CD.WHEN-VALIDATE-ITEM + PRE-QUERY + SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE (IMPR1210 pattern) |
| 5 | `CGUV$CHK_SHP_UK` is dropped: the check never finds a row (inventory §14 #3); the DB constraint `SHP_UK` keeps the rule with the same text (Text Message) | behaviour unchanged |
| 6 | The COMMIT of `TMPLT.KEY_DELETE_RECORD` is the APEX page commit; no COMMIT in the package | the confirmation + delete + commit is one page submit (page 0 DELETE) |
| 7 | The manifest check of `CGRI$CHK_SHIPS` runs in `PRE_DELETE` before the activity log; the Text Message `VM_SHP_FK` has the same text for a manifest added meanwhile | KEY-DELREC / ON-ERROR 2292 |
| 8 | `P_SHPG_AGNT_NBR` (Forms parameter) → page item `P1100_P_SHPG_AGNT_NBR` (URL); `PRE_UPDATE` refuses the update when it is set, with an APEX text (Forms shows none) | parameter naming rule; open question inventory §15 #3 |
| 9 | `CHECK_IMO` stays a program unit called by `PRE_INSERT` and `PRE_UPDATE` (Forms order: PRE-INSERT first, PRE-UPDATE after the activity) | one Forms unit = one member |
| 10 | `GNRL.GET_SEQUENCE_VALUE`, `STR_DB.STRFORMAT(x, 0)` (= `STR.StrFormat`) are called unchanged | MISSING SOURCE (DB packages); same calls as ACTIVITY_DB / IMPR1110 |
| 11 | Common helpers from `FORMS_APX` 004 (`ARABIC_MESSAGE`, `CHECK_ERROR`, `FORM_TRIGGER_FAILURE`, `ROWID_FROM_URL`); no local copy | CLAUDE.md §4a rule 3 |
| 12 | `NTLY_CTRY_CD_WHEN_VALIDATE_ITEM` (31 bytes) is named `NTLY_CTRY_CD_VALIDATE_ITEM` | CLAUDE.md §4: drop `WHEN_` first |
| 13 | `Des$Form_errors.MSGGETTEXT(n, <English default>, p1, p2)` texts are taken from the library `CIC_AMSG.pld` (`Des$Message.mess_list`), not from the English default: 5 → "لا يمكن حذف  البواخر طالما أن التابع مانفيست الباخرة موجود" (PRE_DELETE, Text Message VM_SHP_FK), 6 → "يوجد سجل بنفس القيمه PORT_CD,SHIP_CD" (Text Message SHP_PK). Version 002 (2026-11-29) | MsgGetText calls Des$Message.get_message when p_MsgNo != 0; the default text is overwritten |

## 2. Classification of the Forms code

| Forms object | Group | Target |
|---|---|---|
| SHIPS.PRE-QUERY + SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE | QUERY | `PRE_QUERY` (process EXECUTE-QUERY) |
| SHIPS.POST-QUERY + CGFK$QRY_SHIPS_SHP_SDP_FK / _SHP_CTRY_FK | QUERY | `POST_QUERY` (global reset dropped; messages without RAISE dropped: the FKs guarantee the rows) |
| SHIPS.WHEN-CREATE-RECORD | INITIALISATION | `WHEN_CREATE_RECORD` (Before Header, new record); PORT_CD readonly item |
| SHIPS.WHEN-NEW-RECORD-INSTANCE | INITIALISATION / UI | `SHIPS_IS_READ_ONLY` (item rule) + `PRE_UPDATE` check |
| SHIPS.SHIP_CD.WHEN-VALIDATE-ITEM | VALIDATION + NAVIGATION | `SHIP_CD_VALIDATION` + DA Submit EXECUTE_QUERY |
| SHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (+ CGFK$CHK_SHIPS_SHP_CTRY_FK) | VALIDATION (split) | `NTLY_CTRY_CD_VALIDATION` (1-80) + `NTLY_CTRY_CD_VALIDATE_ITEM` (CRTY_ARBC_NAME) |
| SHIPS.IMO_CD.WHEN-VALIDATE-ITEM | VALIDATION | `IMO_CD_VALIDATION` (7 digits) |
| SHIPS.PORT_CD / SHIP_STATUS / SHIP_TYPE_CD / NTLY_CTRY_CD WHEN-VALIDATE-ITEM (CGUV$CHK_KEYS_ON_VAL_FLD, CGFK$CHK_SHIPS_SHP_SDP_FK) | VALIDATION | dropped (decision 5; PORT_CD is never entered); "must be entered" branch = Value Required |
| SHIPS.PRE-INSERT | PRE DML | `PRE_INSERT` (CHECK_IMO, standard name, ship code, activity 1) |
| SHIPS.PRE-UPDATE | PRE DML | `PRE_UPDATE` (manifest rule, P_SHPG_AGNT_NBR, activity 2, CHECK_IMO) |
| SHIPS.KEY-DELREC (TMPLT.KEY_DELETE_RECORD, CGRI$CHK_SHIPS) + SHIPS.PRE-DELETE | PRE DML | `PRE_DELETE` (manifest check, activity 3) + page 0 DELETE confirm |
| PU CHECK_IMO | VALIDATION | `CHECK_IMO` |
| PU CGDV$POPULATE_DYNAMIC_LISTS | lists | LOVs `LOV_REC_STATUS` (CG_REF_CODES `REC_STATUS`) on SHIP_STATUS, `LOV_SHIP_TYPE` (`SHIP_TYPE`) on SHIP_TYPE_CD |
| SHIPS.NTLY_CTRY_CD.KEY-LISTVAL → PU LOV_CTR (CALL_FORM LOV_CTR, STATUS = 1) + button NTLY_CTRY_CD2 | LOV | Popup LOV `LOV_COUNTRIES` (`LOV_APX.LOV_COUNTRIES`: active countries); `:GLOBAL.EXEC_QUERY_NOW := 1` of LOV_CTR dropped |
| SHIPS.PORT_CD.KEY-LISTVAL + button PORT_CD2 | LOV | dropped (PORT_CD is never enterable) |
| SHIPS.ON-ERROR + PU CGTE$CHECK_CONSTRAINT_VIO | constraint messages | Text Messages `SHP_PK`, `SHP_UK`, `SHP_SDP_FK`, `SHP_CTRY_FK`, `VM_SHP_FK`; ORA-01031 texts and the SDP_PK / CTRY_PK branches (other tables) dropped |
| KEY-LISTVAL ×9 of non-LOV items (Designer "may the LOV be shown" check) | boilerplate | dropped |
| SHIPS.KEY-HELP, FORM.KEY-HELP, FORM.KEY-CLRFRM (clear_form + CG$WHEN_NEW_FORM_INSTANCE) | boilerplate | dropped / page 0 CLEAR |
| PU EXEC_FUNS, ADJ_FUNS | – | dropped (`NULL;`) |
| FORM.PRE-FORM, WHEN-NEW-FORM-INSTANCE, timers, NIB / TMPLT frame, PU EXECUTE_FUNCTION, MOUSE_CLICK | frame | dropped / f345 page template, page 0 toolbar, FUNCS |

## 3. Built-in replacements

| Trigger | Built-in | Replacement | Where |
|---|---|---|---|
| SHIP_CD.WHEN-VALIDATE-ITEM, PRE-QUERY | `:GLOBAL.PORT_CD / SHIP_CD / Exec_Query_Now` | request `EXECUTE_QUERY` + `P0_PAGE_PK` | DA + process |
| SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE | `CLEAR_BLOCK(NO_VALIDATE)`, `EXECUTE_QUERY` | branch to the page with the new `P0_PAGE_PK` | branch |
| WHEN-CREATE-RECORD | `SET_ITEM_PROPERTY('port_cd', ENABLED, PROPERTY_FALSE)` | readonly Text Field `P1100_PORT_CD` | item |
| WHEN-NEW-RECORD-INSTANCE | `SET_BLOCK_PROPERTY('SHIPS', UPDATE_ALLOWED, ...)` | Read Only condition `SPSS1100.SHIPS_IS_READ_ONLY` + `PRE_UPDATE` | items / process |
| KEY-DELREC | `TMPLT.KEY_DELETE_RECORD` (`STR.DispAlert` confirm, `DELETE_RECORD`, `COMMIT`) | page 0 DELETE (Confirm) + Form DML delete | page 0 / process |
| NTLY_CTRY_CD.KEY-LISTVAL | `CALL_FORM('LOV_CTR')`, parameter list, `:GLOBAL.CTRY_CD / CRTY_ARBC_NAME` | Popup LOV `LOV_COUNTRIES` + DA on change | item / DA |
| KEY-LISTVAL buttons | `GO_ITEM`, `DO_KEY('List_values')` | Popup LOV button | item |
| CGDV$POPULATE_DYNAMIC_LISTS | `CREATE_GROUP_FROM_QUERY`, `POPULATE_GROUP`, `POPULATE_LIST` | shared LOVs (Select List) | items |
| PRE-INSERT, PRE-UPDATE, PRE-DELETE, CHECK_IMO, validations | `RAISE FORM_TRIGGER_FAILURE`, `STR.DispArbMsg`, `STR.DispAlert` | `FORMS_APX.FORM_TRIGGER_FAILURE(text)` / returned error text, `FORMS_APX.ARABIC_MESSAGE` | package |
| PRE-INSERT, PRE-UPDATE, PRE-DELETE | `ACTIVITY.ADD_ACTIVITY` (CIC_LIB, reads the form parameters) | `ACTIVITY_DB.ADD_ACTIVITY` with `P_CURR_PORT_CD`, `SSO_APP_USER`, `P_GLOBAL_V_WS_ID` | private `add_activity` |
| PRE-INSERT | `STR.STRFORMAT` | `STR_DB.STRFORMAT(x, 0)` | `PRE_INSERT` |

## 4. Package members

| Member | Kind | Called from APEX | Source |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | process P0_PAGE_PK CHECK | f345 key |
| `PRE_QUERY` | function → ROWID | process EXECUTE-QUERY | SHIPS.PRE-QUERY + SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE |
| `POST_QUERY` | procedure | process POST-QUERY | SHIPS.POST-QUERY |
| `WHEN_CREATE_RECORD` | procedure | process WHEN-CREATE-RECORD | SHIPS.WHEN-CREATE-RECORD |
| `SHIPS_IS_READ_ONLY` | function → BOOLEAN | item Read Only conditions, `PRE_UPDATE` | SHIPS.WHEN-NEW-RECORD-INSTANCE |
| `SHIP_CD_VALIDATION` | function → error text | validation + DA | SHIP_CD.WHEN-VALIDATE-ITEM |
| `NTLY_CTRY_CD_VALIDATION` | function → error text | validation | NTLY_CTRY_CD.WHEN-VALIDATE-ITEM |
| `NTLY_CTRY_CD_VALIDATE_ITEM` | procedure | DA (FOS) | NTLY_CTRY_CD.WHEN-VALIDATE-ITEM |
| `IMO_CD_VALIDATION` | function → error text | validation + DA | IMO_CD.WHEN-VALIDATE-ITEM |
| `PRE_INSERT` | procedure | process PRE-INSERT | SHIPS.PRE-INSERT |
| `PRE_UPDATE` | procedure | process PRE-UPDATE | SHIPS.PRE-UPDATE + WHEN-NEW-RECORD-INSTANCE |
| `PRE_DELETE` | procedure | process PRE-DELETE | SHIPS.KEY-DELREC + PRE-DELETE |
| `CHECK_IMO` | procedure | (PRE_INSERT, PRE_UPDATE) | PU CHECK_IMO |
| private `add_activity`, `manifest_exists`, `port_name`, `country_name` | helpers | – | ACTIVITY.ADD_ACTIVITY, CGRI$CHK_SHIPS, CGFK$* |

## 5. Grants needed by LIB_APX_USR (definer rights)

`SELECT` on `SHIPS`, `SD_PORTS`, `COUNTRIES`, `VSSL_MFSTS`, `CTRY_GROUP_HEADERS`, `CTRY_GROUP_DETAILS`; `EXECUTE` on `GNRL`,
`STR_DB`, `ACTIVITY_DB` (already needed by IMPR1210), `FORMS_APX`. The Form DML runs in the parsing schema `CUSTOMS`
(`INSERT / UPDATE / DELETE` on `SHIPS` for CUSTOMS).

## 6. Checks run (2026-11-29)

`scripts/parameter_names.py` (no unqualified parameter in SQL, no private function in SQL), `scripts/forms_apx_helpers.py`
(no helper copy, no unknown FORMS_APX call), every identifier ≤ 30 bytes, no `I_ / IO_ / O_` parameter, no COMMIT /
ROLLBACK, every spec member has a body. Not compiled (CLAUDE.md §6.10).
