# SPSS8958 - APEX page spec (2026-12-16)

Report screen "تقرير بالحاويات المختارة للفحص بالأشعة ولم يتم فحصها" (report parameter form: CALLING_PARAMETERS + REP.Run_Product).
REPORT_TYPE 1 -> SPSS8958.rdf -> SPSS8958_ARD (new, detailed); REPORT_TYPE 2 -> SPSS8961.rdf -> SPSS8961_ARD (new, statistics).
Page 8958, no search page, no DML. Generator scripts/gen_apex_spss8958.py (clone of gen_apex_spss8952.py + licence items of
gen_apex_spss8951.py + radio REPORT_TYPE), package plsql/SPSS8958/spss8958_spec/body.sql 001.
ARD: entries SPSS8958 (9 params) / SPSS8961 (8 params) in scripts/gen_ard_spss_reports.py, folder plsql/SPSS8958.
LOV_APX 057 (rollback v056): LOV_BROKERS P_IMPR_ITEM optional (no importer item on this form).

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8958_HERO_TITLE, P8958_REPORT_NO, P8958_P_CURR_PORT_NAME, P8958_REPORT, P8958_MODULE_ID, P8958_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8958_P_PORT_CD (Popup LOV LOV_SD_PORTS + P8958_P_PORT_NAME; hidden outside head office), P8958_DCLTN_TYPE (Select List 1 وارد / 2 صادر, default 1), P8958_DCLTN_NBR (Popup LOV SPSS8958_DECLARATIONS = LOV_DIRECTION_DECLARATIONS, cascading parent DCLTN_TYPE, outputs DCLTN_ISN / DCLTN_DT), P8958_DCLTN_DT (readonly), P8958_P_DCLTN_ISN (hidden), P8958_START_DT / END_DT (Hijri, optional), P8958_P_LIC_TYPE (Select List REFERENCE_CODES LICENSE TYPE), P8958_P_LIC_NBR (Popup LOV SPSS8958_BROKERS, locked until a type is chosen, output BRKR_NAME), P8958_BRKR_NAME, P8958_REPORT_TYPE (radio 1 تفصيلي / 2 إحصائي, default 1) |

Page 0: PRINT (REPORT_PRINT -> SPSS8958.PRINT_CHECK_VAL -> ardpdf link of the ARD of the type), CLEAR, BACK.
TOOLBAR ITEM303-307 = page 0 toolbar. Buttons P_LOV_PORT / LOV_DECLT_NBR / BRKR_B = the Popup LOV buttons.
DCLTN_TYPE before DCLTN_NBR (Forms forces the type first); licence type before number (number locked until a type).
Label differences = decoration stripped (tatweel / colon).

## Package SPSS8958 001
WHEN_NEW_FORM_INSTANCE, PORT_IS_VISIBLE, DCLTN_NBR_VALIDATION (as SPSS8952), LIC_NBR_VALIDATION (BRKR_MSTR, DispArbMsg 25,20),
PRINT_CHECK_VAL (dates, declaration, licence checks; Forms EXISTS count verbatim -> 'لا يوجد سجلات تحقق المطلوب'; title by
REPORT_TYPE), PRINT_SPSS8958_ARD (SPSS8958_ARD 9 params / SPSS8961_ARD 8 params).

## Reports
SPSS8958_ARD: 1 P_CURR_PORT_CD, 2/3 START_DT/END_DT 'YYYY-MM-MI', 4 P_DCLTN_ISN, 5 P_LIC_TYPE, 6 P_LIC_NBR, 7 P_DCLTN_TYPE,
8 P_MODULE_NAME, 9 P_REPORT_NO. Q_1 verbatim (6 UNION branches: import DO / export BL for either AUTO_CNTNR_INSPECT value,
plus containers without declaration when AUTO_CNTNR_INSPECT = 1); &P_WHERE of AfterPForm -> bind conditions. Group
G_USER_ID (declaration + ITEM_GDS_DESC): number, date (hidden for 0 / 01-01-1300), importer, type, broker, CF_DCLTN_CNTNRS,
CF_CHOOSEN_CNTNRS, CF_UNLD_CNTRS, CF_2, CF_CHOOSEN_DOOR, CF_CHOOSEN_MANUL_XRAY; rows م | تاريخ الإختيار للفحص | رقم الحاوية |
وصف البضاعة | اسم الموظف; M_1 report sums + CS_DCLTN_DCLTN_NBR.
SPSS8961_ARD: same without P_DCLTN_TYPE; Q_1 (import DO branch only) one row per G_USER_ID group with the counts; M_1 sums.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | form XML P_MODULE_NAME = the SPSS8951 title (copied form); CHECK_VAL sets the title by REPORT_TYPE | default hero title = detailed report title; report title by type | to confirm |
| D2 | CHECK_VAL EXISTS count: INSPCT_ACTN_CD IN (0,5), no port filter, different from the RDF Q_1 (= 5, AUTO_CNTNR_INSPECT branches) | kept verbatim | needs decision |
| D3 | P_MFST_PORT_CD never sent: report not filtered by port; counts filtered by P_CURR_PORT_CD = :P_PORT_CD (empty at head office -> 0) | kept | needs decision |
| D4 | SPSS8961.rdf has no P_DCLTN_TYPE and only the import branch | kept (export statistics = import declarations) | needs decision |
| D5 | break G_USER_ID includes ITEM_GDS_DESC: one declaration per goods description, counts repeated in totals | kept | to confirm |
| D6 | typed number with several declarations -> CHECK_LIST_VAL list | pick from the Popup LOV; message 'اختر البيان من القائمة' | to confirm |
| D7 | END_DT < START_DT -> RAISE FORM_TRIGGER_FAILURE without text | DispArbMsg(1,50) | to confirm |
| D8 | :PARAMETER.P_LIC_TYPE / P_BRKR_NBR preset and lock the licence | not converted (no caller passes them) | to confirm |
| D9 | empty P_LIC_NBR empties P_LIC_TYPE | type kept | suggestion |
| D10 | DCLTN_DT enterable (not sent) | readonly Text Field | suggestion |
| D11 | declaration LOV on :PARAMETER.P_CURR_PORT_CD (head office -> none) | same | needs decision |
| D12 | KEY-F5 SCREEN / KEY-PRINT, KEY-F4 PRINTER | one PRINT (PDF) | to confirm |
| D13 | report date filter: START_DT without END_DT -> no row (AfterPForm) | kept | to confirm |

## Trace
Digest work/SPSS8958/digest.txt; RDF dumps work/SPSS8958/SPSS8958_rdf.txt, SPSS8961_rdf.txt (cp1256 read).
