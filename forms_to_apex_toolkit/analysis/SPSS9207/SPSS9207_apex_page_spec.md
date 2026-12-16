# SPSS9207 - APEX page spec (report page 9207)

Source: forms/SPSS/SPSS9207_fmb.xml (digest work/SPSS9207/digest.txt), report forms/SPSS/reports/SPSS9207.xml (cp1256).
Generator: scripts/gen_apex_spss9207.py (clone of gen_apex_spss9206.py: the form is identical, only the RDF and title differ).
Package: plsql/SPSS9207 (SPSS9207 001). Report: SPSS9207_ARD 001 (scripts/gen_ard_spss_reports.py, 5 params).

## Layout
- Hero (title P0 module name / default form P_MODULE_NAME, port of the user, report number).
- Region CALLING_PARAMETERS: P9207_START_G_DT, P9207_END_G_DT (Gregorian Date Picker, required, one row 3+3).
- Page 0: PRINT / CLEAR / BACK only (P9207_REPORT). PRINT -> SPSS9207.PRINT_CHECK_VAL -> ardpdf link, new tab.

## Deviations
| D | Subject | Status |
|---|---------|--------|
| D1 | Default title = form P_MODULE_NAME "تقرير عن الحاويات اشتباه اشعة والمطلوبة وسائل حية" (RDF V_TIT blank). The RDF selects suspected containers WITHOUT investigation (NOT EXISTS action 7) and does not test live means (8) although the title says "required live means" | confirm |
| D2 | RDF `DC.DCLTN_DT BETWEEN :START_DT AND :END_DT` with day-only dates: declarations of the last day after 00:00 may be excluded (verbatim) | confirm |
| D3 | Forms V_COUNT := 1: no record count, the PDF can be empty (kept) | confirm |
| D4 | RDF reads GNRL.GET_CUSTOMS_SETTING('CNFRM_SSPCT_XRAY' / '_DT', 21) with port 21 hard-coded (verbatim) | confirm |
| D5 | WHEN-NEW-FORM-INSTANCE GET_SET (ALL_PORTS) read and unused -> dropped | done |
| D6 | One row per suspicion record (verbatim Q_1, ORDER BY 4 = manifest type meaning): a container in several declarations / items repeats | confirm |
| D7 | Hidden Hijri START_DT / END_DT (no canvas) not on the page: TO_HIJRI in PRINT_CHECK_VAL, sent 'YYYY-MM-MI' | done |
| D8 | VIEW (screen) and PRINT (printer) = one PDF button | done |
