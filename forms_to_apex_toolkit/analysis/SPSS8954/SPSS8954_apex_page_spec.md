# SPSS8954 - APEX page spec (2026-12-16)

Report screen "تقرير بجميع الحاويات المفحوصة بالأشعة حسب نتيجة الفحص" (report parameter form: CALLING_PARAMETERS + REP.Run_Product).
SPSS8954.rdf -> SPSS8954_ARD (new). Page 8954, no search page, no DML.
Generator scripts/gen_apex_spss8954.py (clone of gen_apex_spss8953.py), package plsql/SPSS8954/spss8954_spec/body.sql 001.
ARD: entry SPSS8954 in scripts/gen_ard_spss_reports.py (7 params). LOV_APX unchanged (055): REFERENCE_CODES reused.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8954_HERO_TITLE, P8954_REPORT_NO, P8954_P_CURR_PORT_NAME, P8954_REPORT, P8954_MODULE_ID, P8954_REPORT_URL, P8954_RESULT_LIST (hidden) |
| CALLING_PARAMETERS | P8954_P_PORT_CD (Popup LOV LOV_SD_PORTS + P8954_P_PORT_NAME; hidden outside head office), P8954_START_DT / END_DT (Hijri), P8954_P_INSPCT_RESULT_CD (Select List SPSS8954_INSPECTION_RESULTS, required, default 1) |

Select List = PU POP_LIST: LOV_APX.REFERENCE_CODES domain INSPCT_RESULTS, values of P8954_RESULT_LIST ('1,2,3', set by
process POP_LIST before header). Page 0: PRINT (REPORT_PRINT -> SPSS8954.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK.
TOOLBAR ITEM303-307 = page 0 toolbar. Button P_LOV_PORT = the Popup LOV button. Label differences = tatweel / colon only.

## Report (SPSS8954_ARD)
P_PARAMETER1 P_MFST_PORT_CD (port, 34 -> 30), 2 P_CURR_PORT_CD (heading), 3 / 4 START_DT / END_DT Hijri 'YYYY-MM-MI',
5 P_INSPCT_RESULT_CD, 6 P_MODULE_NAME, 7 P_REPORT_NO.
Q_1 verbatim (branch 1 through SEA_DLVY_ITEMS / SEA_DLVY_ORDERS, branch 2 through VSSL_BLS), ordered by inspection date / time,
one group, no break. Heading "نتيجة الفحص : V_DESC"; columns تاريخ الفحص | الوقت | رقم البيان | تاريخ البيان | نوع البيان |
اسم المستورد | اسم المخلص | رقم الحاوية | وصف البضاعة | اسم المشغل. Formulas V_DESC, CF_DCLTN_TYPE_DESC, V_DATE verbatim.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | head office with empty port -> RDF VCI.PORT_CD = NULL -> no row (Forms count accepted all ports) | RDF kept: 'لا يوجد سجلات تحقق المطلوب' | needs decision (required at HQ?) |
| D2 | CHECK_VAL count: INSPCT_ACTN_CD != 0 + DO / BL joins; RDF reads INSPCT_ACTN_CD = 1 | count on VSSL_CNTNR_INSPCTS with the RDF filters (result, action 1, dates, port) | to confirm |
| D3 | RDF: START_DT empty = all dates; START_DT given and END_DT empty = no row | kept as the RDF | needs decision (END_DT required when START_DT given?) |
| D4 | KEY-F4 / KEY-F5 CHECK_VAL (SCREEN) / KEY-PRINT PRINT_CHECK_VAL (PRINTER) | one PRINT (PDF in a new tab) | to confirm |
| D5 | POP_LIST: RV_DOMAIN LIKE '%INSPCT_RESULTS' | REFERENCE_CODES: RV_DOMAIN = 'INSPCT_RESULTS' (as V_DESC of the RDF) | to confirm |
| D6 | form P_MODULE_NAME 'تقرير بجميع الحاويات التي تم فحصها بجهاز الأشعة' | default title = RDF P_MODULE_NAME ('... حسب نتيجة الفحص'); the menu name wins anyway | to confirm |
| D7 | RDF inner-joins IMPORTERS in branch 2 and USR on USER_PORT_CD | kept verbatim (export rows without importer are not shown) | to confirm |

## Trace
WHEN-NEW-FORM-INSTANCE / CALLING_PARAMETERS.WHEN-NEW-RECORD-INSTANCE -> process + SPSS8954.WHEN_NEW_FORM_INSTANCE /
PORT_IS_VISIBLE; POP_LIST -> process POP_LIST + Select List; P_PORT_CD KEY-LISTVAL / WHEN-VALIDATE -> Popup LOV;
START_DT / END_DT WHEN-VALIDATE -> FORMS_APX.HIJRI_DATE_ERROR DA; KEY-LISTVAL / KEY-F4 calendar -> Hijri date item;
CHECK_VAL / PRINT_CHECK_VAL -> PRINT_CHECK_VAL + PRINT_SPSS8954_ARD; PRE-FORM / WHEN-WINDOW-ACTIVATED -> f345 shell.
