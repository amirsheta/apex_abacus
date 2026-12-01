# SPSS3141 – Logic extraction (step 02)

| Item | Value |
|---|---|
| Form | SPSS3141 – طلبات إدخال الحاويات إلى الجمرك (block `CNTNRS_IN_OUT_REQUEST`, `WHERE CNTNR_REQ_TYPE = 1`) |
| Package | `LIB_APX_USR.SPSS3141` **001** – `plsql/SPSS3141/spss3141_spec.sql`, `spss3141_body.sql` – NOT COMPILED |
| Shared package | `LIB_APX_USR.LOV_APX` **014** – new `LOV_REPS` (`plsql_templates/lov_apx.sql`, previous version `rollback/LOV_APX/v013/`) |
| Author / date | Claude Code, 2026-12-02 |

## 1. Members (one Forms trigger / program unit = one member)

| Member | Source | Called from APEX |
|---|---|---|
| `P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT)` | f345 key (ROWID, URL-safe) + block WHERE `CNTNR_REQ_TYPE = 1` | Process `P0_PAGE_PK CHECK` (Before Header) |
| `POST_QUERY (P_PORT_CD, P_REP_NBR, P_CNTNER_TYPE_CD, OUT P_DSP_PORT_NAME, P_DSP_REP_NAME, P_DSP_CNTNR_TYPE_NAME)` | `CNTNRS_IN_OUT_REQUEST.POST-QUERY` | Process `POST-QUERY` (after Initialize form) |
| `REQ_STATUS_IS_READ_ONLY (P_PAGE_PK) RETURN BOOLEAN` | `PRE-RECORD` (block updatable only while the stored status = 1) | Read Only condition of `P3141_REQ_STATUS` |
| `PORT_CD_VALIDATION (P_PORT_CD, P_CURR_PORT_CD) RETURN VARCHAR2` | PU `CALL_PORTS_LOV` (list = the user's port, type 1, status 1) – spec D1 | Validation `PORT_CD VALIDATION` (CREATE) |
| `CALL_PORTS_LOV (P_PORT_CD, OUT P_DSP_PORT_NAME)` | PU `CALL_PORTS_LOV` (return of the name) + POST-QUERY | DA `PORT_CD KEY-LISTVAL` (FOS), process `WHEN-CREATE-RECORD` |
| `CALL_REP_LOV (P_PORT_CD, P_REP_NBR, OUT P_DSP_REP_NAME)` | PU `CALL_REP_LOV` + POST-QUERY | DA `REP_NBR KEY-LISTVAL` (FOS) |
| `CALL_CNTNR_TYPE_LOV (P_CNTNER_TYPE_CD, OUT P_DSP_CNTNR_TYPE_NAME)` | PU `CALL_CNTNR_TYPE_LOV` + POST-QUERY | DA `CNTNER_TYPE_CD KEY-LISTVAL` (FOS) |
| `PRE_INSERT (P_CURR_PORT_CD, IN OUT P_CNTNR_IN_OUT_REQ_ISN, IN OUT P_CNTNR_REQ_TYPE)` – also sets type 1 (user decision 2026-12-02, D3) | `PRE-INSERT` + PU `CGUI$GET_NEXT_CNTNR_IN_OUT_REQ` (`GNRL.GET_SEQUENCE_VALUE(port, 'CNTNR_IN_OUT_REQ_SEQ')`) | Process `PRE-INSERT` |
| `PRE_UPDATE (P_PAGE_PK, P_REQ_STATUS)` | `PRE-UPDATE` (→ `INS_CNTNRS_MOVMENTS`) + `PRE-RECORD` | Process `PRE-UPDATE` (SAVE) |
| `PRE_DELETE` | block Delete Allowed = false | Process `PRE-DELETE` (DELETE) |
| `INS_CNTNRS_MOVMENTS (P_PORT_CD, P_CNTNR_MRK, P_CNTNER_TYPE_CD, P_CNTNR_REQ_TYPE, P_REQ_STATUS)` | PU `INS_CNTNRS_MOVMENTS` | `PRE_UPDATE` |

Rules kept from Forms:
- `PRE_UPDATE` runs only when the status differs from the stored one (Forms fires PRE-UPDATE for a changed record, and
  REQ_STATUS is the only updatable item). A change on an approved / rejected request is refused (PRE-RECORD).
- Movement: stored status 1 → new status 2 on an entry request (type 1) → `SEA_SHPMT.CNTNR_MOVMENT(port, mark, type, 5, 8, code, text)`;
  the OUT code / text are ignored as in Forms (`-- SUGGESTION:`).
- No `COMMIT`: the page commits once (Forms: Process form + KEY-F5 COMMIT).

## 2. Forms objects without a member

| Forms object | APEX |
|---|---|
| `CNTNRS_IN_OUT_REQUEST.ON-ERROR`, PU `CGTE$CHECK_CONSTRAINT_VIO` | Text Messages `COCUSTOMS_PK` (MSGGETTEXT 6), `COCUSTOMS_REP_FK`, `COCUSTOMS_CNTT_FK` (MSGGETTEXT 13) – CIC_AMSG Arabic texts |
| PU `CGDV$POPULATE_DYNAMIC_LISTS` | LOVs `LOV_CNTNR_REQ_TYPE`, `LOV_IN_OUT_CNTNR_STAT` (`LOV_APX.REFERENCE_CODES`) |
| PU `CALL_GENERAL_LOV` (generic LOV form) | Popup LOV dialogs `LOV_SD_PORTS` (reused), `LOV_REPS` (new, `LOV_APX.LOV_REPS`), `LOV_CNTNR_TYPES` (reused) |
| `KEY-NEXT-ITEM`, `BTN_*_LOV` (open the list while empty), KEY-LISTVAL guards | Popup LOV button; Read Only conditions |
| `KEY-DUPREC` (keep the ISN) | no Duplicate Record |
| `REQ_DATE` KEY-LISTVAL / KEY-F4 calendars; `WHEN-VALIDATE-ITEM` (commented out) | Date Picker; nothing |
| `EXEC_FUNS`, `ADJ_FUNS` (`NULL;`) | no drawer function |
| Frame triggers / units (TMPLT, timers, EDI messages, KEY_CONTROL, PRINT_REPORT, EXECUTE_FUNCTION) | f345 page 0 / template |

## 3. Database dependencies (grants for LIB_APX_USR)

SELECT on `CNTNRS_IN_OUT_REQUEST`, `SD_PORTS`, `REPS`, `CNTNR_TYPES`; EXECUTE on `GNRL`, `SEA_SHPMT` (MISSING SOURCE, called
unchanged); `FORMS_APX` 005. The page DML (Process form) runs in the parsing schema `CUSTOMS` (INSERT / UPDATE on
`CNTNRS_IN_OUT_REQUEST`).
