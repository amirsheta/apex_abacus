# SPSS8194 — APEX page spec (2026-12-09)

Form: SPSS8194.fmb «تقرير بالحاويات الواردة بالجمرك ولم تفسح» (module 8194), report SPSS8194.rdf → SPSS8194_ARD.
Generator: `scripts/gen_apex_spss8194.py` (clone of gen_apex_spss8190.py). Package `plsql/SPSS8194` 001.

## Layout
- Page 8194: hero (title, user port, report number) + static region CALLING_PARAMETERS:
  - P8194_P_STA_CD — Select List, inline STATIC2 (1 حاويات غير مرتبطة ببيان / 2 حاويات غير مرتبطة ببوليصة / 4 الكل), required, default 4
  - P8194_START_DT — Hijri text, default 1425-01-01, optional
  - P8194_END_DT — Hijri text, optional
- Page 0: PRINT / CLEAR / BACK (report_toolbar.py). PRINT → FOS SPSS8194.PRINT_CHECK_VAL → ardpdf link → new tab.
- No search page, no DML, no LOV, no shared component.

## Deviations
| # | Forms | APEX | State |
|---|-------|------|-------|
| D1 | KEY-F5 CHECK_VAL (SCREEN) / KEY-PRINT, KEY-F4 PRINT_CHECK_VAL (PRINTER), same count | one PRINT button | standard 13-b |
| D2 | P_STA_CD has no value 3; RDF code '43' (BL + declaration) never chosen alone | kept as the form | to confirm |
| D3 | no port filter (RDF line commented out, counts without port) | kept: every port | needs decision |
| D4 | MESSAGE ' لا توجد سجلا ت تحقق المطلوب ' (typo) | 'لا توجد سجلات تحقق المطلوب' | applied |
| D5 | RDF column headings empty in the XML export | headings from the column names | check against a printed report |
| D6 | START_DT/END_DT Datetime, initial 01-01-1425 | Hijri text YYYY-MM-MI, default 1425-01-01, DA HIJRI_DATE_ERROR | applied |
| D7 | WHEN-NEW-FORM-INSTANCE port-name SELECT without handler | NO_DATA_FOUND → empty name | applied |
