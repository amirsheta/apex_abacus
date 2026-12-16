# SPSS8963 - APEX page spec (report page 8963)

Form SPSS8963.fmb: report parameter form of SPSS8963.rdf, "تقرير بأعداد الحاويات التي تم فحصها بجهاز الأشعة"
(containers inspected by X-ray, VSSL_CNTNR_INSPCTS INSPCT_ACTN_CD 1, per day of a Hijri period).
Model: gen_apex_spss8960.py (port Popup LOV + rows per day) with the Hijri date items of gen_apex_spss8959.py.
Generator: scripts/gen_apex_spss8963.py. Package: plsql/SPSS8963 (001). Report: SPSS8963_ARD (gen_ard_spss_reports.py).

## 1. Layout
| Region | Items |
|---|---|
| hero (TITLE) | P8963_HERO_TITLE, P8963_P_CURR_PORT_NAME, P8963_REPORT_NO (+ hidden P8963_REPORT, MODULE_ID, REPORT_URL) |
| CALLING_PARAMETERS | P8963_P_PORT_CD (Popup LOV_SD_PORTS, output PORT_NAME) 3 + P8963_P_PORT_NAME 9; START_DT 3 + END_DT 3 (Hijri text, required) |

Page 0: PRINT (REPORT_PRINT), CLEAR, BACK. No search page, no DML, no new LOV (LOV_APX stays 057).

## 2. Logic
- WHEN-NEW-FORM-INSTANCE -> SPSS8963.WHEN_NEW_FORM_INSTANCE (report number, port of the user outside head office).
- START_DT / END_DT WHEN-VALIDATE-ITEM -> SPSS8963.DATE_VALIDATION (Hijri validity, END_DT < START_DT = DispArbMsg 1/50).
- KEY-F4/F5 CHECK_VAL, KEY-PRINT PRINT_CHECK_VAL -> SPSS8963.PRINT_CHECK_VAL: empty date = DispArbMsg 1/90, period check,
  EXISTS on VSSL_CNTNR_INSPCTS (INSPCT_ACTN_DATE BETWEEN), ardpdf link of SPSS8963_ARD
  (1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT Hijri YYYY-MM-MI, 4 P_MODULE_NAME, 5 P_REPORT_NO).
- ARD: BeforeReport TO_GREG (+1, cap SYSDATE-1), Q_1 verbatim, CF_1 06:00..06:00 count, CF_2 Hijri day, rows with CF_1 = 0
  hidden, CS_ALL total, V_NAME under the title.

## 3. Deviations / decisions
| D | Subject | Decision |
|---|---|---|
| D1 | Port: Forms sends :P_PORT_CD, the RDF uses it only for the header name; Q_1 / CF_1 count all ports | kept as RDF - needs decision |
| D2 | Forms check uses INSPCT_ACTN_DATE (Hijri, inclusive), RDF uses INSPCT_ACTN_TIME 06:00 windows, END capped at SYSDATE-1 | kept both as source - to confirm |
| D3 | P_PORT_NAME filled with the user's port name on open (Forms left it empty, items hidden outside HQ) | as SPSS8960 - to confirm |
| D4 | Port items stay visible and enterable outside head office (Forms hides them) | as SPSS8960 - to confirm |
| D5 | CHECK_VAL (screen) and PRINT_CHECK_VAL (printer) merged into one PDF link | standard 13-b |
| D6 | Toolbar buttons ITEM303..307 (CIC_OLB toolbar) -> page 0 PRINT / CLEAR / BACK | standard |
| D7 | CF_2: HIJDATE.TO_HIJRI of a 'DD-MM-YYYY' text -> HIJDATE_DB.TO_HIJRI(TO_DATE(ORD,'YYYY-MM-DD')) | to confirm |
| D8 | Labels without the Forms tatweel / colon (رمز الجمرك، من تاريخ، إلى تاريخ) | standard |
