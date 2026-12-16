# SPSS8960 - APEX page spec (2026-12-16)

Report screen "احصائيه باعداد المعاملات  المقدمة  والحاويات المفحوصة" (report parameter form: CALLING_PARAMETERS +
REP.Run_Product). One report: spss8960.rdf -> SPSS8960_ARD (new). Page 8960, no search page, no DML. Generator
scripts/gen_apex_spss8960.py (clone of gen_apex_spss8959.py + port Popup LOV of gen_apex_spss8958.py), package
plsql/SPSS8960/spss8960_spec/body.sql 001. ARD: entry SPSS8960 (5 params) in scripts/gen_ard_spss_reports.py, folder
plsql/SPSS8960. LOV_APX unchanged (057): shared LOV LOV_SD_PORTS reused.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8960_HERO_TITLE, P8960_REPORT_NO, P8960_P_CURR_PORT_NAME, P8960_REPORT, P8960_MODULE_ID, P8960_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8960_P_PORT_CD (Popup LOV LOV_SD_PORTS, PORT_NAME = Additional Output) + P8960_P_PORT_NAME; P8960_START_DT / P8960_END_DT (Gregorian Date Pickers `&GREGORIAN_DATE_FORMAT.`, required) |

Page 0: PRINT (REPORT_PRINT -> SPSS8960.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR buttons = page 0 shell;
P_LOV_PORT button = the Popup LOV of P_PORT_CD. TITLE.SYSTEM_DATE / SYSTEM_G_DATE = f345 shell. Label differences =
tatweel / colon stripped.

## Package SPSS8960 001
WHEN_NEW_FORM_INSTANCE (report number, port name, P_PORT_CD := P_CURR_PORT_CD outside 99), DATE_VALIDATION (year < 1950),
PRINT_CHECK_VAL (dates required -> DispArbMsg(1,90), END < START message, EXISTS activity 55 in the period ->
'لا يوجد سجلات تحقق المطلوب'), PRINT_SPSS8960_ARD.

## Report
SPSS8960_ARD: 1 P_PORT, 2/3 PS_FM_DATE / PS_TO_DATE 'DD-MM-YYYY', 4 P_MODULE_NAME, 5 P_REPORT_NO. Q_1 verbatim (first
activity 55 of every declaration in the period); group per day MYACT_DATE: اليوم, اجمالى عدد الحاويات, حاويات اشعة,
حاويات يدوى, عدد البيانات, نسبة حاويات الفحص; row المجموع (CS_REP_*, CF_TOL_PER); CF_INTERVAL under the title.

## Deviations
| # | Forms / RDF | APEX | Status |
|---|---|---|---|
| D1 | Q_1 and the form check have no port filter; only the CF counts use P_PORT (empty port -> zero counts) | kept verbatim | needs decision |
| D2 | WHEN-NEW-FORM-INSTANCE sets P_PORT_CD but leaves P_PORT_NAME empty | name filled too | to confirm |
| D3 | CHECK_VAL (EXISTS, SCREEN) and PRINT_CHECK_VAL (COUNT, PRINTER) | one PRINT_CHECK_VAL, PDF in a new tab | to confirm |
| D4 | port not required, enterable for every user (not hidden outside head office) | same | to confirm |
| D5 | CF_IS_IMPORT_DCLTN counts every declaration type (DCLTN_TYPE_CD < 3 commented out) though the heading says عدد البيانات | kept | to confirm |
| D6 | KEY-LISTVAL / KEY-F4 Gregorian calendar / date converter | APEX Date Picker; no Hijri converter | to confirm |
| D7 | RDF parameter P_REPort_title (not printed) | not sent | to confirm |
