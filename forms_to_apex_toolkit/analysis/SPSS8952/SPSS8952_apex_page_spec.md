# SPSS8952 - APEX page spec (2026-12-16)

Report screen "تقرير بنتائج فحص الأشعة لجميع حاويات بيان استيراد" (report parameter form: CALLING_PARAMETERS + REP.Run_Product).
SPSS8952.rdf -> SPSS8952_ARD (new). Page 8952, no search page, no DML.
Generator scripts/gen_apex_spss8952.py (clone of gen_apex_spss8951.py), package plsql/SPSS8952/spss8952_spec/body.sql 001.
ARD: entry SPSS8952 in scripts/gen_ard_spss_reports.py (8 params). LOV_APX 054 (rollback v053): LOV_DIRECTION_DECLARATIONS.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8952_HERO_TITLE, P8952_REPORT_NO, P8952_P_CURR_PORT_NAME, P8952_REPORT, P8952_MODULE_ID, P8952_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8952_P_PORT_CD (Popup LOV LOV_SD_PORTS + P8952_P_PORT_NAME; hidden outside head office), P8952_DCLTN_TYPE (Select List 1 وارد / 2 صادر, default 1), P8952_DCLTN_NBR (Popup LOV SPSS8952_DECLARATIONS, cascading parent DCLTN_TYPE, outputs DCLTN_ISN -> P8952_P_DCLTN_ISN, DCLTN_DT -> P8952_DCLTN_DT), P8952_DCLTN_DT (readonly), P8952_P_DCLTN_ISN (hidden), P8952_START_DT / END_DT (Hijri, optional) |

Page 0: PRINT (REPORT_PRINT -> SPSS8952.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR ITEM303-307 = page 0 toolbar.
Buttons P_LOV_PORT / LOV_DECLT_NBR = the Popup LOV buttons. DCLTN_TYPE placed before DCLTN_NBR (Forms forces the type
first). Parity maxlen 60 on DCLTN_NBR = Forms data type Number60 (6 digits) read as 60; 11 kept (declaration number).
Label differences = decoration stripped (tatweel / colon).

## Report (SPSS8952_ARD)
P_PARAMETER1 P_MFST_PORT_CD (port, 34 -> 30), 2 P_CURR_PORT_CD (heading), 3 / 4 START_DT / END_DT Hijri 'YYYY-MM-MI',
5 P_DCLTN_ISN, 6 P_DCLTN_TYPE, 7 P_MODULE_NAME, 8 P_REPORT_NO.
Q_1 verbatim (branch 1 import: P_DCLTN_TYPE = 1, through SEA_DLVY_ITEMS / SEA_DLVY_ORDERS; branch 2 export: P_DCLTN_TYPE = 2,
through VSSL_BLS), ordered by declaration (G_USER_ID break). Per declaration: number, date, type, importer, broker,
cleared / not cleared counts (CS_DCLTN_*); rows م | رقم الحاوية | وصف البضاعة | تاريخ الفحص | وقت الفحص | العملية | نتيجة الفحص |
حالة الفسح | اسم المشغل. M_1: report totals CS_REP_* and CS_DCLTN_DCLTN_NBR. Formulas V_INSPCT_RESULTS, CF_INSPCT_ACTION,
CF_CNTNR_CLRD (CNTNR_HAS_REMAIN / GET_SEA_DLVY_ITEM_REMAINS), V_DATE verbatim.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | form XML P_MODULE_NAME = the SPSS8951 title (copied form) | default title = RDF P_MODULE_NAME; the menu name (P0_MODULE_NAME) wins anyway | to confirm |
| D2 | typed number with several declarations -> CHECK_LIST_VAL opens the list filtered by the number | the declaration comes from the Popup LOV (ISN = Additional Output); a typed number not picked -> 'اختر البيان من القائمة'; none -> DispArbMsg(1,120) | to confirm |
| D3 | END_DT < START_DT -> RAISE FORM_TRIGGER_FAILURE without text | DispArbMsg(1,50) | to confirm |
| D4 | DCLTN_DT enterable (not sent to the report) | readonly Text Field (filled by the LOV) | suggestion |
| D5 | no check of dates / declaration (V_COUNT := 1): import with no dates and no declaration = empty report, export with none = every export inspection | kept | needs decision |
| D6 | declaration LOV filtered on :PARAMETER.P_CURR_PORT_CD (head office 99 -> no declaration); WHEN-VALIDATE-ITEM not filtered by port | same (LOV bound to P_CURR_PORT_CD) | needs decision |
| D7 | KEY-F5 CHECK_VAL (SCREEN) / KEY-PRINT, KEY-F4 PRINT_CHECK_VAL (PRINTER) | one PRINT (PDF in a new tab) | to confirm |
| D8 | WHEN-VALIDATE-ITEM export = DCLTN_TYPE_CD NOT IN (1,2); LOV form = IN (3,4,5,6) | both kept as written | to confirm |

## Trace
WHEN-NEW-FORM-INSTANCE -> process + SPSS8952.WHEN_NEW_FORM_INSTANCE / PORT_IS_VISIBLE; P_PORT_CD KEY-LISTVAL / WHEN-VALIDATE ->
Popup LOV; DCLTN_NBR KEY-LISTVAL / LOV_DECLT_NBR / CHECK_LIST_VAL -> Popup LOV SPSS8952_DECLARATIONS; DCLTN_NBR / DCLTN_DT
WHEN-NEW-ITEM-INSTANCE -> cascading parent + DA "DCLTN_TYPE WHEN-LIST-CHANGED"; DCLTN_NBR WHEN-VALIDATE -> DCLTN_NBR_VALIDATION;
START_DT / END_DT WHEN-VALIDATE -> FORMS_APX.HIJRI_DATE_ERROR DA; CHECK_VAL / PRINT_CHECK_VAL -> PRINT_CHECK_VAL +
PRINT_SPSS8952_ARD; PRE-FORM / WHEN-WINDOW-ACTIVATED -> f345 shell.
