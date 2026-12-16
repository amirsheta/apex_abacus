# SPSS9206 - APEX page spec (report page 9206)

Source: forms/SPSS/SPSS9206_fmb.xml (digest work/SPSS9206/digest.txt), report forms/SPSS/reports/SPSS9206.xml (cp1256).
Generator: scripts/gen_apex_spss9206.py (clone of gen_apex_spss8968.py + Gregorian pickers of gen_apex_spss8960.py).
Package: plsql/SPSS9206 (SPSS9206 001). Report: SPSS9206_ARD 001 (scripts/gen_ard_spss_reports.py, 5 params).

## Layout
- Hero (title P0 module name / default RDF V_TIT, port of the user, report number).
- Region CALLING_PARAMETERS: P9206_START_G_DT, P9206_END_G_DT (Gregorian Date Picker, required, one row 3+3).
- Page 0: PRINT / CLEAR / BACK only (P9206_REPORT). PRINT -> SPSS9206.PRINT_CHECK_VAL -> ardpdf link, new tab.

## Deviations
| D | Subject | Status |
|---|---------|--------|
| D1 | Form P_MODULE_NAME default = "تقرير بالمبالغ المحصلة بالإقرار الالكتروني موزع جمارك خلال", RDF SPSS9206 = X-ray suspicion feedback (V_TIT). Default title = RDF V_TIT; menu module name wins | needs decision |
| D2 | RDF `DC.DCLTN_DT BETWEEN :START_DT AND :END_DT` with day-only dates: declarations of the last day after 00:00 may be excluded (verbatim) | confirm |
| D3 | Forms V_COUNT := 1: no record count, the PDF can be empty (kept) | confirm |
| D4 | RDF reads GNRL.GET_CUSTOMS_SETTING('CNFRM_SSPCT_XRAY' / '_DT', 21) with port 21 hard-coded (verbatim) | confirm |
| D5 | WHEN-NEW-FORM-INSTANCE GET_SET (ALL_PORTS) read and unused -> dropped | done |
| D6 | Column "ملاحظات التحري" = CF_DOGS_RMRKS (remarks of action 8) as the RDF field F_DOGS_RMRKS1 | confirm |
| D7 | Hidden Hijri START_DT / END_DT (no canvas) not on the page: TO_HIJRI in PRINT_CHECK_VAL, sent 'YYYY-MM-MI' | done |
| D8 | VIEW (screen) and PRINT (printer) = one PDF button | done |
