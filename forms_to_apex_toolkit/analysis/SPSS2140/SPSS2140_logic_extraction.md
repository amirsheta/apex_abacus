# SPSS2140 – Logic Extraction (step 02)

- **Form:** SPSS2140 (container seals – رصاص الحاوية), application 203530
- **Package:** `plsql/SPSS2140/spss2140_spec.sql` / `spss2140_body.sql` – `LIB_APX_USR.SPSS2140`, version **001**, NOT COMPILED
- **Author / date:** Claude Code, 2026-11-30
- **Inputs:** `analysis/SPSS2140/SPSS2140_inventory.md`, `forms/SPSS/SPSS2140_fmb.xml`, `work/libs/CIC_LIB.txt` (NIB)

## 1. Decisions

| # | Decision | Reason |
|---|---|---|
| 1 | One page 2140: static region CONTROLS (control block) + **editable grid** CNTNR_SEALS (insert / update / delete, PL/SQL row save as SPSS1600 / SPSS2130) | CNTNR_SEALS is a 5-row multi-record block of a few short columns; CONTROLS is a non-base-table block (CLAUDE.md §5) |
| 2 | No search page, no functions | no LOV form or query criteria in Forms; EXEC_FUNS / ADJ_FUNS have a `NULL` body. Page 0 SEARCH shows the f345 "no search page" alert |
| 3 | The caller parameters `P_PORT_CD`, `P_MFST_TYPE`, `P_MFST_NBR`, `P_MFST_DT`, `P_CNTNR_SEQ` are application items (the f345 SCREEN ENTRY RESET clears URL page items – SPSS2110 / SPSS2120 pattern), copied once into CONTROLS by `PARAMETERS_ENTRY` and cleared (`P_MFST_TYPE` is also the menu type and is kept). New application items: `P_PORT_CD`, `P_CNTNR_SEQ` | CLAUDE.md §4a (`:PARAMETER.X` passed between pages → `P_X`) |
| 4 | **D1** – the grid shows the seals of the container of CONTROLS (WHERE PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT / CNTNR_SEQ = the CONTROLS items); a change of a CONTROLS item refreshes it (FORM.KEY-EXEQRY) | the Forms block has no WHERE clause: EXECUTE_QUERY fetched every row of CNTNR_SEALS. SUGGESTION – confirm |
| 5 | **D2** – a new seal takes its keys from the CONTROLS items | Forms (SEAL_NO_DISP.WHEN-VALIDATE-ITEM) took `:PARAMETER.*`, which CONTROLS shows unless the user changed it. SUGGESTION – confirm |
| 6 | **D3** – the grid column SEAL_NO_DISP shows SEAL_NO (`x.seal_no AS seal_no_disp`), read only on stored rows | SEAL_NO_DISP is non-database in Forms (queried rows showed an empty number); SEAL_NO is a key column, not updatable |
| 7 | **D4** – the developer test defaults of the Forms parameters (port 30, manifest 1 of 11-04-1430, container 1) are not used; MFST_TYPE defaults to 1 | test values; 1 is also the item initial value |
| 8 | Required CONTROLS items and the Hijri MFST_DT are checked by validations on CREATE / SAVE (FORMS_APX.REQUIRED_VALIDATION / HIJRI_DATE_ERROR) and a FOS DA on MFST_DT | Forms Required = true; the Hijri check of the hidden CNTNR_SEALS.MFST_DT applies to the value typed in CONTROLS |
| 9 | Constraint texts of CNTNR_SEALS.ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO = Text Messages `CNTNR_SEALS_PK`, `CNTNR_SEALS_FK`, `CNTNR_SEAL_USR_FK` (CIC_AMSG texts, verbatim – the PK parameter text is truncated in Forms) | FORMS_APX.apex_error_handler (005) |
| 10 | Lists: CONTROLS.MFST_TYPE = `LOV_MFST_TYPES` (reused); SEAL_BY = new `LOV_CNTNR_SEALS_BY` (`LOV_APX.REFERENCE_CODES('CNTNR_SEALS_BY')`, no LOV_APX change); STATUS = new static `LOV_CNTNR_SEAL_STATUS` (1 تركيب الرصاص, 2 فك الرصاص) | CGDV$POPULATE_DYNAMIC_LISTS / pop list values of the XML |

## 2. Members (2 public, 1 private)

| Member | Source | APEX caller |
|---|---|---|
| `PARAMETERS_ENTRY` | FORM.WHEN-NEW-FORM-INSTANCE (`:CONTROLS.* := :PARAMETER.*`) | process WHEN-NEW-FORM-INSTANCE (Before Header, when P_PORT_CD / P_MFST_NBR / P_CNTNR_SEQ is set) |
| `CNTNR_SEALS_SAVE_ROW` | block CNTNR_SEALS DML (TABLE USAGES), KEY-DELREC | process CNTNR_SEALS - Save Interactive Grid Data |
| `seal_no_disp_validate_item` (private) | CNTNR_SEALS.SEAL_NO_DISP.WHEN-VALIDATE-ITEM (keys + SEAL_NO := SEAL_NO_DISP); `WHEN_` dropped (31 bytes) | CNTNR_SEALS_SAVE_ROW, status C |

## 3. Not converted (frame / Designer runtime)

| Forms object | Why |
|---|---|
| NIB.* frame triggers (KEY-EDIT, KEY-DUPREC, KEY-ENTQRY, KEY-CLRBLK, KEY-EXIT, ON-ERROR, ON-MESSAGE, timers, WHEN-WINDOW-ACTIVATED, WHEN-MOUSE-DOWN) | f345 page 0 toolbar and template |
| KEY-LISTVAL guards, KEY-F4 / KEY-LISTVAL calendars of the hidden CNTNR_SEALS.MFST_DT, KEY-HELP | no LOV / help file; hidden item |
| `CGFK$CHK_CNTNR_SEALS_CNTNR_SEA`, `CGUV$CHK_CNTNR_SEALS_PK` | never called in the form; the constraints CNTNR_SEALS_FK / CNTNR_SEALS_PK do the checks (Text Messages) |
| EXEC_FUNS, ADJ_FUNS, EXECUTE_FUNCTION, PRINT_REPORT, EDI message units | empty / frame |

## 4. Database access (grants for LIB_APX_USR)

SELECT, INSERT, UPDATE, DELETE on `CNTNR_SEALS`. The parsing schema reads `CNTNR_SEALS` (grid query) and
`CG_REF_CODES` through LOV_APX (as before).
