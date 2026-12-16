# SPSS8951 - APEX page spec (2026-12-16)

Report screen "تقرير بجميع الحاويات التي تم فحصها بجهاز الأشعة" (report parameter form: CALLING_PARAMETERS + REP.Run_Product).
SPSS8951.rdf -> SPSS8951_ARD (new). Page 8951, no search page, no DML.
Generator scripts/gen_apex_spss8951.py (clone of gen_apex_spss8801.py: port / dates / licence type), package
plsql/SPSS8951/spss8951_spec/body.sql 001. ARD: entry SPSS8951 in scripts/gen_ard_spss_reports.py (10 params).
LOV_APX 053 (rollback v052): LOV_BROKERS, LOV_BROKER_IMPORTERS.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8951_HERO_TITLE, P8951_REPORT_NO, P8951_P_CURR_PORT_NAME, P8951_REPORT, P8951_MODULE_ID, P8951_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8951_P_PORT_CD (Popup LOV LOV_SD_PORTS + P8951_P_PORT_NAME; hidden outside head office), P8951_START_DT / END_DT (Hijri, required), P8951_P_IMPR_NBR (Popup LOV SPSS8951_IMPORTERS + P8951_P_IMPR_NAME), P8951_P_LIC_TYPE (Select List LICENSE TYPE), P8951_P_LIC_NBR (Popup LOV SPSS8951_BROKERS + P8951_BRKR_NAME; locked while no licence type), P8951_P_REP_SELECT (radio 1 تفصيلي / 2 إحصائي, default 1) |

Page 0: PRINT (REPORT_PRINT -> SPSS8951.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR ITEM303-307 = page 0 toolbar.
Buttons P_LOV_PORT / BRKR_B / IMPR_NBR_B = the Popup LOV buttons. TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE = f345 hero
and footer. Parity "not locked" on P_LIC_NBR: locked by DA "P_LIC_TYPE WHEN-LIST-CHANGED" on page load (Forms Enabled = false).
Label differences = decoration stripped (tatweel / colon).

## Report (SPSS8951_ARD)
P_PARAMETER1 P_MFST_PORT_CD (port, 34 -> 30), 2 P_CURR_PORT_CD (heading), 3 / 4 START_DT / END_DT Hijri 'YYYY-MM-MI',
5 P_REP_SELECT, 6 P_IMPR_NBR, 7 P_LIC_TYPE, 8 P_LIC_NBR, 9 P_MODULE_NAME, 10 P_REPORT_NO.
Report 1: Q_1 verbatim (3 UNION branches: DO without declaration / DO -> declaration / BL -> declaration), columns
م | تاريخ الفحص | الوقت | نوع البيان | رقم البيان | تاريخ البيان | اسم المستورد | رقم الحاوية | وصف البضاعة | نتيجة الفحص | اسم المشغل,
total CS_COUNT. Report 2: Q_2 verbatim (count of containers per inspection day), total CS_ALL.
Formulas V_INSPCT_RESULTS, CF_DCLTN_TYPE_DESC, CF_IMPR, CF_BRKR, V_DATE verbatim.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4/F5 CHECK_VAL (SCREEN) and KEY-PRINT PRINT_CHECK_VAL (PRINTER), otherwise identical | one PRINT (PDF in a new tab) | to confirm |
| D2 | count = EXISTS (branch UNION SELECT COUNT(1) ...) - the aggregate always returns a row, so the "no rows" message never showed | each branch tested; 0 -> 'لا يوجد سجلات تحقق المطلوب' | needs decision |
| D3 | head office with empty P_PORT_CD -> V_MFST_PORT_CD NULL -> empty report | same: message "no rows" (port not made required) | needs decision |
| D4 | BL branch (Q_1 3rd, count 2nd) filters the importer on DCLTN.AGENT_NBR, DO branch on IMPR_NBR | kept verbatim | to confirm |
| D5 | Q_2 3rd branch written :P_REP_SELECT = 1 -> never in the statistics | kept verbatim | needs decision |
| D6 | P_LIC_NBR cleared -> P_LIC_TYPE := NULL (WHEN-VALIDATE-ITEM) | not converted: the type stays, number empty | suggestion |
| D7 | Q_1 1st branch (DO without declaration) ignores importer / licence filters | kept verbatim | to confirm |
| D8 | LOV forms LOV_IMPR / LOV_BRKR / LOV_BRKR_IMPR chosen by the other items | one Popup LOV per item, filtered by the other item when set (LOV_APX 053) | to confirm |
| D9 | unknown P_CURR_PORT_CD -> ORA-01403 | name empty | suggestion |

## Trace
WHEN-NEW-FORM-INSTANCE -> process + SPSS8951.WHEN_NEW_FORM_INSTANCE / PORT_IS_VISIBLE; P_PORT_CD KEY-LISTVAL / WHEN-VALIDATE ->
Popup LOV; START_DT / END_DT WHEN-VALIDATE -> FORMS_APX.HIJRI_DATE_ERROR DA; P_IMPR_NBR WHEN-VALIDATE -> IMPR_NBR_VALIDATION;
P_LIC_TYPE WHEN-LIST-CHANGED -> lock DA; P_LIC_NBR WHEN-VALIDATE -> LIC_NBR_VALIDATION; CHECK_VAL / PRINT_CHECK_VAL ->
PRINT_CHECK_VAL + PRINT_SPSS8951_ARD; PU LIC_TYPE -> LOV SPSS8951_LICENSE_TYPES; LOAD_ZATCA_LOGOS / PRE-FORM -> f345 shell.
