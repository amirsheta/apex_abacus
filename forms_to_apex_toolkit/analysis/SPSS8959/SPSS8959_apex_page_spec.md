# SPSS8959 - APEX page spec (2026-12-16)

Report screen "تقرير حاويات الفحص" (report parameter form: CALLING_PARAMETERS + REP.Run_Product). One report:
SPSS8959.rdf -> SPSS8959_ARD (new). Page 8959, no search page, no DML, no LOV. Generator scripts/gen_apex_spss8959.py
(clone of gen_apex_spss8958.py minus port / declaration / licence), package plsql/SPSS8959/spss8959_spec/body.sql 001.
ARD: entry SPSS8959 (6 params) in scripts/gen_ard_spss_reports.py, folder plsql/SPSS8959. LOV_APX unchanged (057).

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8959_HERO_TITLE, P8959_REPORT_NO, P8959_P_CURR_PORT_NAME, P8959_REPORT, P8959_MODULE_ID, P8959_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8959_START_DT / P8959_END_DT (Hijri Text Fields), P8959_SELECT1 (radio 0 جميع الحاويات / 1 الوارد فقط / 2 الصادر فقط, default 0) |

Page 0: PRINT (REPORT_PRINT -> SPSS8959.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR LOV / VIEW / EXIT = page 0 shell.
Parity: TITLE.SYSTEM_DATE / SYSTEM_G_DATE = f345 shell; CALLING_PARAMETERS.DISPLAY = unlabeled Display Item never set (D7);
label differences = decoration stripped (tatweel / colon).

## Package SPSS8959 001
WHEN_NEW_FORM_INSTANCE (report number, port name or user-class name for 98), PRINT_CHECK_VAL (Forms EXISTS checks verbatim,
import then export by SELECT1 -> 'لا يوجد سجلات تحقق المطلوب'), PRINT_SPSS8959_ARD.

## Report
SPSS8959_ARD: 1 P_CURR_PORT_CD, 2/3 P_START_DATE / P_END_DATE 'YYYY-MM-MI', 4 SELECT1, 5 P_MODULE_NAME, 6 P_REPORT_NO.
Q_1 (DISTINCT CLRNC_DT of DCLTN_GATE_TRANS in the period) verbatim; per date CF_IMP/EXP_TOTAL/XRAY_CNTNR verbatim ->
م (CP_1), التاريخ, الحاويات الكلية, حاويات الفحص بالأشعة, حاويات التفريغ, النسبة; row المجموع (CS_1, CS_3, CS_2, CF_total_percent);
CF_TIT under the title; port name hidden for 99.

## Deviations
| # | Forms / RDF | APEX | Status |
|---|---|---|---|
| D1 | PRINT_CHECK_VAL and CHECK_VALUE4013 (debug alert of SELECT1, ORACLE_SHUTDOWN NO) | one PRINT_CHECK_VAL, no alert | to confirm |
| D2 | RDF CF_IMP_XRAY_CNTNR counts a fixed period 1430..1440 (not the row date), joins VCI on the manifest only | kept verbatim | needs decision |
| D3 | no port filter anywhere (check + report); P_CURR_PORT_CD only names the port | kept | needs decision |
| D4 | check: import uses DECLARATIONS.CLRNC_DT, export DGT_TYPE 1; report rows = every gate clearance date | kept | to confirm |
| D5 | port 98: SC_USER_CLASS by CLASS_CD and USR_TYPE_CD = P_USER_TYPE | no application item P_USER_TYPE: CLASS_CD only (MIN) | needs decision |
| D6 | empty dates: no record -> message | same (dates not required) | to confirm |
| D7 | Display Item DISPLAY (no prompt, never assigned) | not converted | to confirm |
| D8 | CF_EXP_TOTAL_CNTNR counts joined rows (not DISTINCT containers) | kept | to confirm |
| D9 | DESTYPE SCREEN | PDF in a new tab | to confirm |

## Trace
Digest work/SPSS8959/digest.txt; RDF forms/SPSS/reports/SPSS8959.xml (cp1256). Parity: scripts/forms_parity.py SPSS8959.
