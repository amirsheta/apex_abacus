# SPSS8968 - APEX page spec (report page 8968)

Form SPSS8968.fmb: report parameter form of SPSS8968.rdf, "الحاويات المختارة للفحص بالأشعة" (RDF P_MODULE_NAME):
declared containers (SEA_DLVY_ORDERS.DCLTN_ISN not null) re-inspected by the X-ray - VSSL_CNTNR_INSPCTS action 1,
result 4, reason 2, last action - in a Hijri inspection period, optional manifest number, port P_CURR_PORT_CD, stations
of the same X-ray building as the work station P_WS_ID. The form runs only SPSS8968.rep.
Model: gen_apex_spss8963.py (Hijri period + count check) minus the port LOV.
Generator: scripts/gen_apex_spss8968.py. Package: plsql/SPSS8968 (001). Report: SPSS8968_ARD (gen_ard_spss_reports.py).

## 1. Layout
| Region | Items |
|---|---|
| hero (TITLE) | P8968_HERO_TITLE, P8968_P_CURR_PORT_NAME, P8968_REPORT_NO (+ hidden P8968_REPORT, MODULE_ID, REPORT_URL) |
| CALLING_PARAMETERS | MFST_NBR 3 (number); FROM_INSPCT_DATE 3 + TO_INSPCT_DATE 3 (Hijri text, required) |

Page 0: PRINT (REPORT_PRINT), CLEAR, BACK. No search page, no DML, no LOV (LOV_APX stays 058).

## 2. Logic
- WHEN-NEW-FORM-INSTANCE -> SPSS8968.WHEN_NEW_FORM_INSTANCE (report number, port name, FROM = Hijri today - 30,
  TO = Hijri today).
- FROM / TO change -> SPSS8968.DATE_VALIDATION (Hijri validity + TO < FROM).
- KEY-F5 CHECK_VAL / KEY-F4 PRINT_CHECK_VAL -> SPSS8968.PRINT_CHECK_VAL: required dates, Forms COUNT verbatim (0 =
  DispArbMsg 1/100), ardpdf link of SPSS8968_ARD (1 P_CURR_PORT_CD, 2 P_MFST_NBR, 3/4 dates Hijri YYYY-MM-MI,
  5 P_WS_ID = :P_GLOBAL_V_WS_ID, 6 P_MODULE_NAME, 7 P_REPORT_NO).
- ARD: Q_1 verbatim, one row per container, CF_DCLTN_DT / CF_LAST_INSPCT_DT / CF_BL_NBR verbatim, parameter line.

## 3. Deviations / decisions
| D | Subject | Decision |
|---|---|---|
| D1 | MFST_DT (Visible = No in Forms) neither counted nor sent to the report | not converted - to confirm |
| D2 | MFST_NBR WHEN-VALIDATE-ITEM / KEY-LISTVAL / KEY-F4: copied Gregorian date check + calendar on a number item | not converted - to confirm |
| D3 | FROM/TO_INSPCT_DATE mask DD-MM-RRRR but value = Hijri date (Cur_Hij_Date), compared with INSPCT_ACTN_DATE | Hijri text items (rule 3m) - to confirm |
| D4 | TO < FROM check (Forms has none; empty result) | added - to confirm |
| D5 | Forms count has no "last action" (MAX INSPCT_ACTN_SEQ) filter of Q_1: count > 0 may still print an empty report | kept as source - to confirm |
| D6 | P_WS_ID = application item P_GLOBAL_V_WS_ID (as SPSS7501/7504); empty work station = no data | to confirm |
| D7 | Screen vs printer (CHECK_VAL / PRINT_CHECK_VAL, MESSAGE(2) pause) merged into one PDF link; PRINT_CHECK_VAL sent P_START_DT / P_END_DT names unknown to the RDF | standard 13-b |
| D8 | Report dates printed DD-MM-YYYY as the RDF (no mask = NLS) | to confirm |
