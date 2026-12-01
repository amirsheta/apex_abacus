# SPSS2151 – Logic Extraction (step 02)

- **Form:** SPSS2151 (container movements – حركة الحاويات), application 203530
- **Package:** `plsql/SPSS2151/spss2151_spec.sql` / `spss2151_body.sql` – `LIB_APX_USR.SPSS2151`, version **001**, NOT COMPILED
- **Author / date:** Claude Code, 2026-11-30
- **Inputs:** `analysis/SPSS2151/SPSS2151_inventory.md`, `forms/SPSS/SPSS2151_fmb.xml`

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | Page 2151 = hero + read-only **Interactive Grid** CNTNRS_MOVMENTS (10 rows per page); no search page | multi-record block, Insert / Update / Delete Allowed = false (CLAUDE.md 5: read-only multi-record block) |
| 2 | Forms query mode (KEY-ENTQRY / KEY-EXEQRY, query by example on every item) → grid toolbar search + column filters | declarative, no criteria items (CLAUDE.md 4c.1) |
| 3 | **D1** – the grid **Requires Filter**: no row before a search / filter (Forms opens without a query; the block has no WHERE clause and the table holds every movement) | an unfiltered first page of the whole table would be slow (user report on sorted search pages 2026-11-30) |
| 4 | POST-QUERY (`SELECT PORT_NAME INTO :DSP_PORT_NAME FROM SD_PORTS ...`, WHEN OTHERS NULL) → `LEFT JOIN sd_ports` in the grid query, column DSP_PORT_NAME | CLAUDE.md 5 (POST-QUERY → join); same result (no port → empty name) |
| 5 | ORDER BY CNTNR_MOV_ISN DESC, MOVING_TIME DESC → report column sorting (no ORDER BY in the IG query) | CLAUDE.md 4c.3c, `scripts/ig_sort.py` |
| 6 | Lists CNTNR_LOC / RESOURCE_REC (CGDV$POPULATE_DYNAMIC_LISTS) → new LOVs `LOV_CNTNR_LOC`, `LOV_CNTNR_RESOURCES` (`LOV_APX.REFERENCE_CODES`, no LOV_APX change); the grid shows the meaning (Select List columns) | CG_REF_CODES domains CNTNR_LOC / CNTNR_RESOURCES |
| 7 | CNTNR_TYPE_CD shown as the code (Forms LOV CGFK$ returns the code only); MOVING_TIME = DATE column, mask DD-MM-YYYY HH24:MI | Forms display |
| 8 | Insert / Update / Delete Allowed = false: page 0 CREATE / SAVE / DELETE give a message (`PRE_INSERT` / `PRE_UPDATE` / `PRE_DELETE`) | f345 toolbar is shared by every page |
| 9 | MOVING_TIME.WHEN-VALIDATE-ITEM (year < 1950 check) is commented out in Forms (body `NULL`): not converted | – |
| 10 | ON-ERROR: no Text Message (no block constraint is checked; query only) | FORMS_APX.apex_error_handler |

## 2. Members (4 public, 0 private)

| Member | Source | APEX caller |
|---|---|---|
| `PRE_INSERT` | Insert Allowed = false | process PRE-INSERT (request CREATE) |
| `PRE_UPDATE` | Update Allowed = false | process PRE-UPDATE (request SAVE) |
| `PRE_DELETE` | Delete Allowed = false, FORM.KEY-DELREC | process PRE-DELETE (request DELETE) |
| `PKG_VERSION` | f345 version block | – |

## 3. Not converted (frame / Designer runtime)

| Forms object | Why |
|---|---|
| NIB.* frame triggers, timers, EDI message units, KEY_CONTROL, TMPLT EXECUTE_FUNCTION / PRINT_REPORT | f345 page 0 toolbar and template |
| KEY-LISTVAL guards, MOVING_TIME KEY-F4 / KEY-LISTVAL (INTRFACE.DISP_CALENDAR), KEY-HELP | APEX built-ins (date filter) / no help file |
| CALL_PORTS_LOV / CALL_GENERAL_LOV, PORT_CD.KEY-NEXT-ITEM, BTN_PORTS_LOV | port LOV in query mode → column filter of PORT_CD |
| LOV / record group CGFK$CNTNRS_MOVMENTS_CNTNR_TYP | type codes → column filter of CNTNR_TYPE_CD |
| EXEC_FUNS, ADJ_FUNS | NULL bodies |

## 4. Database access (grants for LIB_APX_USR)

None (the package reads no table). The parsing schema reads `CNTNRS_MOVMENTS` and `SD_PORTS` (grid query) and
`CG_REF_CODES` through `LOV_APX.REFERENCE_CODES` (LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES).
