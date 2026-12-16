# SPSS9210 - APEX page spec (report page 9210)

Source: forms/SPSS/SPSS9210_fmb.xml (digest work/SPSS9210/digest.txt), report forms/SPSS/reports/SPSS9210.xml (cp1256).
Generator: scripts/gen_apex_spss9210.py (clone of gen_apex_spss9206.py: the form is identical, only the RDF and title differ).
Package: plsql/SPSS9210 (SPSS9210 001). Report: SPSS9210_ARD 001 (scripts/gen_ard_spss_reports.py, 5 params).

## Layout
- Hero (title P0 module name / default form P_MODULE_NAME, port of the user, report number).
- Region CALLING_PARAMETERS: P9210_START_G_DT, P9210_END_G_DT (Gregorian Date Picker, required, one row 3+3).
- Page 0: PRINT / CLEAR / BACK only (P9210_REPORT). PRINT -> SPSS9210.PRINT_CHECK_VAL -> ardpdf link, new tab.

## Deviations
| D | Subject | Status |
|---|---------|--------|
| D1 | Default title = form P_MODULE_NAME "تقرير الحاويات اشتباه أشعة وتم معاينتها تحري وضبط" (RDF V_TIT blank). The RDF selects suspected containers WITHOUT investigation (NOT EXISTS action 7) and does not test live means (8) although the title says "required live means" | confirm |
| D2 | RDF `DC.DCLTN_DT BETWEEN :START_DT AND :END_DT` with day-only dates: declarations of the last day after 00:00 may be excluded (verbatim) | confirm |
| D3 | Forms V_COUNT := 1: no record count, the PDF can be empty (kept) | confirm |
| D4 | RDF reads GNRL.GET_CUSTOMS_SETTING('CNFRM_SSPCT_XRAY' / '_DT', 21) with port 21 hard-coded (verbatim) | confirm |
| D5 | WHEN-NEW-FORM-INSTANCE GET_SET (ALL_PORTS) read and unused -> dropped | done |
| D6 | One row per suspicion record (verbatim Q_1, ORDER BY 4 = manifest type meaning): a container in several declarations / items repeats | confirm |
| D7 | Hidden Hijri START_DT / END_DT (no canvas) not on the page: TO_HIJRI in PRINT_CHECK_VAL, sent 'YYYY-MM-MI' | done |
| D8 | VIEW (screen) and PRINT (printer) = one PDF button | done |

## SPSS9210 differences (2026-12-16)
- Form SPSS9210.fmb = SPSS9209.fmb except P_MODULE_NAME default 'تقرير الحاويات اشتباه أشعة وتم معاينتها تحري وضبط'.
- RDF SPSS9210.rdf = byte copy of SPSS9206.rdf (Q_1 action 1 result 2 + EXISTS 8 + EXISTS 7, 5 formulas, 13 columns);
  only the margin title F_1 prints V_TIT (fixed title above) instead of P_MODULE_NAME.
- SPSS9210_ARD = SPSS9206 entry of gen_ard_spss_reports.py + v_p_module_name := V_TIT in init.
