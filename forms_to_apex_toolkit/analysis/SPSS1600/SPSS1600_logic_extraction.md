# SPSS1600 – Logic Extraction (step 02)

- **Form:** SPSS1600 (module `SPSS1600`, "Maintain Data of Bonded Area Buildings and Warehouses"): "صيانة بيانات مباني ومستودعات منطقة الإيداع" – master `BA_BUILDINGS`, detail `BA_WAREHOUSES`
- **Package:** `SPSS1600` version 001 – `plsql/SPSS1600/spss1600_spec.sql`, `plsql/SPSS1600/spss1600_body.sql` (NOT COMPILED)
- **Shared packages changed:** none (`LOV_APX` and `FORMS_APX` 004 unchanged; the new shared LOV `LOV_IMPR` calls the existing
  `LOV_APX.IMPORTERS`)
- **Inventory:** `analysis/SPSS1600/SPSS1600_inventory.md` (Forms code quoted in sections 6 and 9)
- **Produced:** 2026-11-29 by Claude Code
- **Rollback:** new package, there is no previous version (rollback = `DROP PACKAGE LIB_APX_USR.SPSS1600; DROP PUBLIC SYNONYM SPSS1600;`).

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | Master = Form region (key ROWID = `P0_PAGE_PK`), detail = editable IG with one package call per row (`BA_WAREHOUSES_SAVE_ROW`) | CLAUDE.md §5 master-detail; IMPR1140 pattern; the detail has PRE-INSERT / PRE-UPDATE / PRE-DELETE code |
| 2 | Master insert / update / delete through the native Form DML; `PRE_INSERT`, `PRE_UPDATE`, `PRE_DELETE` hold the trigger code | the master DML has no ON- trigger |
| 3 | "Type an existing code to query it" = `BLDG_CD_WHEN_VALIDATE_ITEM` (returns Y / N) + `PRE_QUERY` (returns the ROWID) | BLDG_CD.WHEN-VALIDATE-ITEM sets globals, BLDG_NAME.WHEN-NEW-ITEM-INSTANCE counts and runs EXECUTE_QUERY; one member per trigger pair, no globals |
| 4 | `PRE_UPDATE` logs activity 2 only when BLDG_NAME / BLDG_RMRKS changed | Forms posts (and fires PRE-UPDATE for) changed records only; the page saves the master on every SAVE |
| 5 | `IMPR_NBR_VALIDATION` refuses an importer that is not in the warehouse's port (Forms: warning, then FK BW_IMP_FK) | same end result, clearer message before the DML |
| 6 | No COMMIT / ROLLBACK in the package: the page commits (Forms: TMPLT.KEY_DELETE_RECORD commits) | CLAUDE.md §7 |
| 7 | Activity log through the private `add_activity` → `ACTIVITY_DB.ADD_ACTIVITY` with the f345 items (as SPSS1100) | ACTIVITY.ADD_ACTIVITY of CIC_LIB.pld |
| 8 | Texts: MSGGETTEXT 5 / 6 = CIC_AMSG `mess_list` (Arabic, `scripts/cic_amsg.py`); ON-ERROR / CGTE texts → Text Messages | user review 2026-11-29 (SPSS1100 – SPSS1400) |
| 9 | Common helpers from `FORMS_APX` 004 (`FORM_TRIGGER_FAILURE`, `ROWID_FROM_URL`, `CHECK_ERROR`, `REQUIRED_VALIDATION`); no local copy | CLAUDE.md §4a rule 3 |
| 10 | `KEY_CONTROL` (role rights) has no member: f345 application privileges | CLAUDE.md §8; page spec §13 |

## 2. Classification of the Forms code

| Forms object | Group | Target |
|---|---|---|
| BA_BUILDINGS.PRE-QUERY, BLDG_CD.WHEN-VALIDATE-ITEM, BLDG_NAME.WHEN-NEW-ITEM-INSTANCE | query | `PRE_QUERY`, `BLDG_CD_WHEN_VALIDATE_ITEM` (DA + process EXECUTE-QUERY) |
| BA_BUILDINGS.POST-QUERY + CGFK$QRY_BA_BUILDINGS_BB_SDP_F | query | `POST_QUERY` (port name) |
| BA_BUILDINGS.WHEN-CREATE-RECORD | record | `WHEN_CREATE_RECORD` (PORT_CD := P_CURR_PORT_CD, port name) |
| BA_BUILDINGS.PRE-INSERT / PRE-UPDATE / PRE-DELETE | DML | `PRE_INSERT`, `PRE_UPDATE`, `PRE_DELETE` (activity 18-17) |
| BA_BUILDINGS.KEY-DELREC + CGRI$CHK_BA_BUILDINGS | DML | `PRE_DELETE` (warehouses check) + page 0 DELETE confirm |
| BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM + CGUV$CHK_BW_PK | item | `WHSE_CD_VALIDATION` |
| BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM + CGFK$CHK_BA_WAREHOUSES_BW_IMP_ + CGSF$CLRLU | item | `IMPR_NBR_VALIDATION`, `IMPR_NBR_WHEN_VALIDATE_ITEM` |
| BA_WAREHOUSES.PRE-INSERT + CGSP$DERIVE_BA_WAREHOUSES_WHSE | DML | `BA_WAREHOUSES_PRE_INSERT` (activity 18-18-1, WHSE_NBR = MAX + 1) |
| BA_WAREHOUSES.PRE-UPDATE / PRE-DELETE, KEY-DELREC + CGRI$CHK_BA_WAREHOUSES | DML | `BA_WAREHOUSES_PRE_UPDATE`, `BA_WAREHOUSES_PRE_DELETE` (ownership check) |
| block BA_WAREHOUSES row DML | DML | `BA_WAREHOUSES_SAVE_ROW` (IG DML PL/SQL code) |
| BA_WAREHOUSES.POST-QUERY + CGFK$QRY_BA_WAREHOUSES_BW_IMP_ | query | outer join in the grid SQL (no member) |
| ON-ERROR (both blocks) + CGTE$CHECK_CONSTRAINT_VIO | constraint messages | Text Messages BB_PK, BW_PK, BW_BW_UK_UK, BW_IMP_FK, BW_BB_FK, BOW_BW_FK |
| PU LOV_IMPR (LOV form) | LOV | shared LOV `LOV_IMPR` (`LOV_APX.IMPORTERS`) |
| CGUV$CHK_BW_BW_UK_UK, CGFK$CHK_BA_WAREHOUSES_BW_BB_F, CGFK$CHK_BA_BUILDINGS_BB_SDP_F, PORT_CD WHEN-VALIDATE-ITEMs, CGFK$CLR_FK_ON_INS / _UPD | dead | dropped (never called / never run) |
| CGBS$*, CG$SPSS1600_GLOBALS, KEY-LISTVAL checks, KEY-HELP, EDI timer, NIB / TMPLT frame | frame | dropped / f345 page template and page 0 |

## 3. Members

| Member | Kind | Called by (APEX) | Source |
|---|---|---|---|
| `P0_PAGE_PK_CHECK` | procedure | process P0_PAGE_PK CHECK | f345 key check |
| `PRE_QUERY` | function → ROWID | process EXECUTE-QUERY; `BLDG_CD_WHEN_VALIDATE_ITEM` | PRE-QUERY |
| `POST_QUERY` | procedure | process POST-QUERY | POST-QUERY |
| `WHEN_CREATE_RECORD` | procedure | process WHEN-CREATE-RECORD | WHEN-CREATE-RECORD |
| `BLDG_CD_WHEN_VALIDATE_ITEM` | procedure | DA BLDG_CD WHEN-VALIDATE-ITEM | BLDG_CD WVI + BLDG_NAME WNII |
| `PRE_INSERT`, `PRE_UPDATE`, `PRE_DELETE` | procedures | processes | BA_BUILDINGS PRE-/KEY-DELREC |
| `WHSE_CD_VALIDATION` | function → error text | DA + grid validation | WHSE_CD WVI |
| `IMPR_NBR_VALIDATION` | function → error text | DA + grid validation | IMPR_NBR WVI |
| `IMPR_NBR_WHEN_VALIDATE_ITEM` | procedure | DA (returns the owner name) | IMPR_NBR WVI |
| `BA_WAREHOUSES_PRE_INSERT`, `_PRE_UPDATE`, `_PRE_DELETE` | procedures | `BA_WAREHOUSES_SAVE_ROW` | BA_WAREHOUSES PRE-/KEY-DELREC |
| `BA_WAREHOUSES_SAVE_ROW` | procedure | process BA_WAREHOUSES - Save Interactive Grid Data | block row DML |

Private helpers: `add_activity`, `port_name`, `importer_name`, `warehouses_exist`, `ownerships_exist`.

## 4. Checks run

`scripts/gen_apex_spss1600.py` self-check (parameter names / qualification inside SQL, ≤ 30-byte names, FORMS_APX
helpers and parameters, members called by the page exist in the spec): **problems: none**. Not compiled (CLAUDE.md §6.10).
