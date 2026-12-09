# SPSS8198 — APEX page spec (2026-12-09)

Form: SPSS8198.fmb «تقرير اذون التسليم عن فترة محددة» (SC_SYSTEM_OBJECTS 9288), report SPSS8198.rdf → SPSS8198_ARD.
Generator: `scripts/gen_apex_spss8198.py` (clone of gen_apex_spss8194.py). Package `plsql/SPSS8198` 001.

## Layout
- Page 8198: hero (title, user port, report number) + static region CALLING_PARAMETERS:
  - P8198_START_DT — Hijri text (من تاريخ)
  - P8198_END_DT — Hijri text (إلى تاريخ)
- Page 0: PRINT / CLEAR / BACK. PRINT → FOS SPSS8198.PRINT_CHECK_VAL (returns URL + both dates) → ardpdf link → new tab.
- No search page, no DML, no LOV, no shared component.

## Deviations
| # | Forms | APEX | State |
|---|-------|------|-------|
| D1 | KEY-F5 CHECK_VALUE (SCREEN) / KEY-F4 PRINT_CHECK_VALUE (PRINTER) | one PRINT button | standard 13-b |
| D2 | existence check without SEA_DLVY_ITEMS / STATS_DCLTN_ISN / DO_STA_CD (RDF has them) → empty report possible | check uses the RDF filter | applied, to confirm |
| D3 | DO_ISS_DT BETWEEN dates (time part could drop the last day) | day comparison YYYY-MM-MI | applied |
| D4 | filter SDO.PORT_CD = P_CURR_PORT_CD; head office 98/99 gets no rows, no port item | kept as the form | needs decision |
| D5 | RDF boilerplate (headings) unreadable in the XML export (encoding) | headings from column names; V_TITLE text rebuilt | check against a printed report |
| D6 | Calendar KEY-LISTVAL / KEY-F4 (Disp_Calendar, Disp_date_con) | f345 Hijri text item | applied |
| D7 | FORM.KEY-LISTVAL CLEAR_BLOCK | page 0 CLEAR | applied |
