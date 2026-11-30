# SPSS2150 – Logic Extraction (step 02)

- **Form:** SPSS2150 (container closing requests – طلبات إغلاق الحاويات), application 203530
- **Package:** `plsql/SPSS2150/spss2150_spec.sql` / `spss2150_body.sql` – `LIB_APX_USR.SPSS2150`, version **001**, NOT COMPILED
- **Author / date:** Claude Code, 2026-11-30
- **Inputs:** `analysis/SPSS2150/SPSS2150_inventory.md`, `forms/SPSS/SPSS2150_fmb.xml`

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | Page 2150 = native **Form region** CNTNR_CLOSING (key ROWID, update only, Process form) + read-only grid CNTNR_CLOSING_DOC; search page 215001 = CALL_ISN_LOV | single-record block with Insert / Delete Allowed = false; 5-row query-only detail (CLAUDE.md §5) |
| 2 | **D1** – the page opens without a request; page 0 SEARCH (every request, port filter = the typed port) or a typed request number queries one (DA CNTNR_CLOSING_ISN WHEN-VALIDATE-ITEM: 1 → EXECUTE_QUERY, several → search, none → message) | Forms queried every request on entry and browsed them record by record (no next / previous record in APEX); SPSS2130 / SPSS1700 pattern |
| 3 | DO_RECORD_UN_UPDATABLE → Read Only conditions `CLOSING_REQ_STAT_IS_READ_ONLY`, `REQ_REASON_IS_READ_ONLY`, `REQ_REJECT_REASON_IS_READ_ONLY` (stored status ≠ 1 or no request) | PRE-RECORD rule on the queried status (CLAUDE.md 4c.1) |
| 4 | DIS_ENA_REJECT_REASON → DA `CLOSING_REQ_STAT WHEN-LIST-CHANGED` (change + page load = PRE-RECORD): status 3 unlocks the reject reason, other values lock it (lock_items, never Disable); Required → validation `REQ_REJECT_REASON VALIDATION` with the UPD_VSSL_CNTNRS text | CLAUDE.md 4c.3a (lock), Forms Required property set at run time |
| 5 | PRE-UPDATE → `PRE_UPDATE` before Process form: runs only when the record changed (Forms fires PRE-UPDATE for a CHANGED record), clears the reject reason for status ≠ 3, closes the container for status 2 (UPDATE VSSL_CNTNRS + SEA_SHPMT.CNTNR_MOVMENT with setting CNTNR_MOVMENT_DM364). The manifest of the movements is read before the UPDATE (as the POST-QUERY items of Forms) | preserve behaviour |
| 6 | **D2** SEND_TO_TABADUL is its own process after Process form (condition P2150_RECORD_CHANGED = Y set by PRE_UPDATE); it reads the saved row and shows the Tabadul result with FORMS_APX.MESSAGE (D4) | an answer is sent only for a row that was saved |
| 7 | **D3** no `FORMS_DDL('commit')`: the page commits once | CLAUDE.md package rules |
| 8 | MFST_NBR / MFST_DT / MFST_TYPE (non-database, POST-QUERY) are Display Only: PRE_UPDATE recomputes the manifest on the server (private `last_manifest`, same cursor) instead of reading them from the page | same values, no trust in posted display items |
| 9 | Insert / Delete Allowed = false: page 0 CREATE / DELETE give a message (`PRE_INSERT` / `PRE_DELETE`); the PRE-INSERT call of UPD_VSSL_CNTNRS is unreachable | f345 toolbar is shared |
| 10 | **D5** OPEN_FROM_DOS (HOST start of CNTNR_CLOSE_PATH || DOC_PATH) → `DOCUMENT_URL` builds a `file:` URL used by the link column SHOW_DOC_BTN (new tab) | no HOST in a browser – open question O1 |
| 11 | List CLOSING_REQ_STAT = new LOV `LOV_CLOSING_REQ_STAT` (`LOV_APX.REFERENCE_CODES('CLOSING_REQ_STAT')`, no LOV_APX change) | CGDV$POPULATE_DYNAMIC_LISTS |
| 12 | ON-ERROR: no Text Message (FK texts = server message; ORA-01031 texts not converted – privileges of the parsing schema) | FORMS_APX.apex_error_handler |
| 13 | UPD_REASON_FLAG, REP_NBR / PORT_CD LOVs and WHEN-VALIDATE-ITEM of REP_NBR / MFST_DT: not converted (unreachable: items not updatable, failed save is shown again) | – |

## 2. Members (16 public, 5 private)

| Member | Source | APEX caller |
|---|---|---|
| `P0_PAGE_PK_CHECK` | f345 key | process P0_PAGE_PK CHECK |
| `PORT_CD_WHEN_VALIDATE_ITEM` | PORT_CD.WHEN-VALIDATE-ITEM | DA PORT_CD WHEN-VALIDATE-ITEM |
| `CLOSING_ISN_VALIDATE_ITEM` | CNTNR_CLOSING_ISN.KEY-NEXT-ITEM (full name CNTNR_CLOSING_ISN_WHEN_VALIDATE_ITEM, 36 bytes) | DA CNTNR_CLOSING_ISN WHEN-VALIDATE-ITEM |
| `PRE_QUERY` | EXECUTE_QUERY with the typed key | process EXECUTE-QUERY |
| `POST_QUERY` | CNTNR_CLOSING.POST-QUERY | process POST-QUERY |
| `CLOSING_REQ_STAT_IS_READ_ONLY`, `REQ_REASON_IS_READ_ONLY`, `REQ_REJECT_REASON_IS_READ_ONLY` | PU DO_RECORD_UN_UPDATABLE | item Read Only conditions |
| `CNTNR_CLOSING_DT_VALIDATION` | CNTNR_CLOSING_DT.WHEN-VALIDATE-ITEM | validation + DA |
| `REQ_REJECT_REASON_VALIDATION` | PU DIS_ENA_REJECT_REASON + UPD_VSSL_CNTNRS | validation, PRE_UPDATE |
| `PRE_INSERT`, `PRE_DELETE` | Insert / Delete Allowed = false | processes PRE-INSERT / PRE-DELETE |
| `PRE_UPDATE` (+ private `upd_vssl_cntnrs`, `last_manifest`) | CNTNR_CLOSING.PRE-UPDATE, PU UPD_VSSL_CNTNRS | process PRE-UPDATE |
| `SEND_TO_TABADUL` | PU SEND_TO_TABADUL | process SEND_TO_TABADUL |
| `DOCUMENT_URL` | PU OPEN_FROM_DOS | grid query CNTNR_CLOSING_DOC |
| private `request`, `stored_status`, `port_name` | look-ups | – |

## 3. Not converted (frame / Designer runtime)

| Forms object | Why |
|---|---|
| NIB.* frame triggers, timers, EDI message units, SET_VERSION, TMPLT EXECUTE_FUNCTION / PRINT_REPORT | f345 page 0 toolbar and template |
| KEY-LISTVAL guards, KEY-F4 / KEY-LISTVAL calendars, KEY-HELP, CGBS$ query-mode units | APEX built-ins / no help file |
| CALL_GENERAL_LOV and CALL_PORTS_LOV / CALL_REP_LOV / CALL_STATS_VHCL_LOV / CALL_DCLTN_VHCL_LOV | general LOV form; only CALL_ISN_LOV is reachable (search page 215001) |
| EXEC_FUNS, ADJ_FUNS | NULL bodies |

## 4. Database access (grants for LIB_APX_USR)

SELECT, UPDATE on `CNTNR_CLOSING`; SELECT on `CNTNR_CLOSING_DOC`, `SD_PORTS`, `REPS`, `CG_REF_CODES`; SELECT, UPDATE on
`VSSL_CNTNRS`; EXECUTE on `SEA_SHPMT`, `GNRL`. The parsing schema reads `CNTNR_CLOSING`, `CNTNR_CLOSING_DOC` (grid / search
queries) and executes `SPSS2150` (DOCUMENT_URL in the grid query).
