# SPSS8953 - APEX page spec (2026-12-16)

Report screen "تقرير بجميع الحاويات التي تم فحصها بالأشعة بواسطة معاين محدد" (report parameter form: CALLING_PARAMETERS + REP.Run_Product).
SPSS8953.rdf -> SPSS8953_ARD (new). Page 8953, no search page, no DML.
Generator scripts/gen_apex_spss8953.py (clone of gen_apex_spss8952.py), package plsql/SPSS8953/spss8953_spec/body.sql 001.
ARD: entry SPSS8953 in scripts/gen_ard_spss_reports.py (7 params). LOV_APX 055 (rollback v054): LOV_INSPECTORS.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8953_HERO_TITLE, P8953_REPORT_NO, P8953_P_CURR_PORT_NAME, P8953_REPORT, P8953_MODULE_ID, P8953_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8953_P_PORT_CD (Popup LOV LOV_SD_PORTS + P8953_P_PORT_NAME; hidden outside head office), P8953_START_DT / END_DT (Hijri), P8953_P_USER_ID (Popup LOV SPSS8953_INSPECTORS, output USR_ANAME -> P8953_P_USER_NAME) |

Page 0: PRINT (REPORT_PRINT -> SPSS8953.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR ITEM303-307 = page 0 toolbar.
Buttons P_LOV_PORT / P_USER_LOV = the Popup LOV buttons. Label differences = decoration stripped (tatweel / colon).

## Report (SPSS8953_ARD)
P_PARAMETER1 P_MFST_PORT_CD (port, 34 -> 30), 2 P_CURR_PORT_CD (heading), 3 / 4 START_DT / END_DT Hijri 'YYYY-MM-MI',
5 P_USER_ID, 6 P_MODULE_NAME, 7 P_REPORT_NO.
Q_1 verbatim (branch 1 MFST_TYPE 1 through SEA_DLVY_ITEMS / SEA_DLVY_ORDERS, branch 2 MFST_TYPE 2 through VSSL_BLS), ordered
by inspector then inspection date / time (G_USER_ID break). Per inspector: رمز المشغل، اسمه; rows م (CS_SEQ, report-wide) |
تاريخ الفحص | الوقت | رقم البيان | تاريخ البيان | نوع البيان | اسم المستورد | اسم المخلص | رقم الحاوية | وصف البضاعة | نتيجة الفحص.
Formulas CF_IMPR, CF_DCLTN_TYPE_DESC, V_INSPCT_RESULTS, V_DATE verbatim.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | form P_MODULE_NAME 'تقرير بجميع الحاويات التي تم فحصها بجهاز الأشعة' | default title = RDF P_MODULE_NAME (adds 'بواسطة معاين محدد'); the menu name wins anyway | to confirm |
| D2 | CHECK_VAL count joins DO / importer / BL tables and VCI.USER_PORT_CD = USR.PORT_CD (the RDF comments that join out) | count on VSSL_CNTNR_INSPCTS with the RDF filters (inspector, action 1, MFST_TYPE 1/2, dates, port) | to confirm |
| D3 | head office with empty port -> RDF VCI.PORT_CD = NULL -> no row | same: 'لا يوجد سجلات تحقق المطلوب' | needs decision (required at HQ?) |
| D4 | START_DT / END_DT optional, but BETWEEN NULL -> no row | kept optional; empty -> no-rows message | needs decision (make required?) |
| D5 | P_USER_ID WHEN-VALIDATE-ITEM accepts any INSPTR_GRPS user; LOV form shows REC_STATUS 1 only | both kept as written | to confirm |
| D6 | KEY-F4 / KEY-F5 CHECK_VAL (SCREEN) / KEY-PRINT PRINT_CHECK_VAL (PRINTER) | one PRINT (PDF in a new tab) | to confirm |
| D7 | RDF joins VCI.USER_ID = USR.USER_ID only (user port commented out) | kept; one user id in two ports shows both names | to confirm |

## Trace
WHEN-NEW-FORM-INSTANCE / CALLING_PARAMETERS.WHEN-NEW-RECORD-INSTANCE -> process + SPSS8953.WHEN_NEW_FORM_INSTANCE /
PORT_IS_VISIBLE; P_PORT_CD KEY-LISTVAL / WHEN-VALIDATE -> Popup LOV; P_USER_ID KEY-LISTVAL / P_USER_LOV -> Popup LOV
SPSS8953_INSPECTORS; P_USER_ID WHEN-VALIDATE -> USER_ID_VALIDATION; P_USER_ID WHEN-NEW-ITEM-INSTANCE (LTR) -> f345 item;
START_DT / END_DT WHEN-VALIDATE -> FORMS_APX.HIJRI_DATE_ERROR DA; KEY-LISTVAL / KEY-F4 calendar -> Hijri date item;
CHECK_VAL / PRINT_CHECK_VAL -> PRINT_CHECK_VAL + PRINT_SPSS8953_ARD; PRE-FORM / WHEN-WINDOW-ACTIVATED -> f345 shell.
