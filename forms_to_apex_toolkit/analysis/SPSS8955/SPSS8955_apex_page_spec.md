# SPSS8955 - APEX page spec (2026-12-16)

Report screen "الحاويات المختارة للفحص بالأشعة" (report parameter form: CALLING_PARAMETERS + REP.Run_Product).
The form runs only SPSS8955.REP (P_REPORT_FILE; CHECK_VAL / PRINT_CHECK_VAL). SPSS8955E.rdf is never called (D1).
SPSS8955.rdf -> SPSS8955_ARD (new). Page 8955, no search page, no DML.
Generator scripts/gen_apex_spss8955.py (clone of gen_apex_spss8952.py without the inspection dates), package
plsql/SPSS8955/spss8955_spec/body.sql 001. ARD: entry SPSS8955 in scripts/gen_ard_spss_reports.py (5 params, reuses the
SPSS8193 formulas). LOV_APX unchanged (055): LOV_DIRECTION_DECLARATIONS + LOV_SD_PORTS reused.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8955_HERO_TITLE, P8955_REPORT_NO, P8955_P_CURR_PORT_NAME (= Forms PORT_TITLE), P8955_REPORT, P8955_MODULE_ID, P8955_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8955_P_PORT_CD (Popup LOV LOV_SD_PORTS + P8955_P_PORT_NAME; hidden outside head office), P8955_DCLTN_TYPE (Select List 1 وارد / 2 صادر, default 1), P8955_DCLTN_NBR (Popup LOV SPSS8955_DECLARATIONS on P8955_P_PORT_CD + DCLTN_TYPE, cascading parents both, outputs DCLTN_ISN -> P8955_DCLTN_ISN, DCLTN_DT -> P8955_DCLTN_DT), P8955_DCLTN_DT (readonly, Forms Enabled No), P8955_DCLTN_ISN (hidden, Forms Visible No) |

Page 0: PRINT (REPORT_PRINT -> SPSS8955.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR ITEM303-307 = page 0 toolbar.
Buttons P_LOV_PORT / SELECT = the Popup LOV buttons. TITLE.PORT_TITLE = hero port name. Label differences = tatweel / colon.

## Report (SPSS8955_ARD)
P_PARAMETER1 P_CURR_PORT_CD (= :P_PORT_CD), 2 P_DCLTN_ISN, 3 P_DCLTN_MODE (= DCLTN_TYPE), 4 P_MODULE_NAME, 5 P_REPORT_NO.
Q_1 (import, mode <> 2, through the DO) / Q_6 (export, mode 2, through VSSL_BLS), INSPCT_ACTN_CD 5, in one UNION ALL cursor:
declaration header (R_1 / R_14 + CF_PORT_CONTRACTOR), manifests + BLs (R_3 / R_13, B_11 / B_16 by CS_BILLS); counts
CF_DCLTN_CNTNR_CNT, CS_CNTNR_UNLD_AREA_CNT (Q_MANUAL / Q_7), CS_DIRCT_X_RAY (Q_XRAY / Q_8), CS_MNUAL_DRCT_X_RAY
(Q_MANUAL_XRAY5_8 / Q_9), CS_DOOR_DRCT_X_RAY (Q_5 / Q_10); lists direct X-ray, manual then X-ray, door then X-ray, manual,
ISD (Q_ISD import only). List queries verbatim (binds -> parameters) in CNTNR_LIST.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | SPSS8955E.rdf exists (export variant, P_MODULE_NAME / no P_DCLTN_MODE) | not converted: the form never runs it | to confirm |
| D2 | typed number with several declarations -> VALIDATE_DCLTN_NBR opens LOV_DCLTN | the declaration comes from the Popup LOV (ISN = Additional Output); typed and not picked -> 'اختر البيان من القائمة'; none -> DispArbMsg(21,966) | to confirm |
| D3 | head office: P_PORT_CD empty -> CHECK_VAL finds nothing (D.PORT_CD = NULL) -> DispArbMsg(1,100) | kept; the declaration LOV lists every port when the port is empty, the check then refuses | needs decision |
| D4 | form XML P_MODULE_NAME 'تقرير بيان الاستيراد لمستورد / مخلص' (copied) | default title = RDF P_MODULE_NAME 'الحاويات المختارة للفحص بالأشعة'; menu name (P0_MODULE_NAME) wins | to confirm |
| D5 | LOV form filtered on :PARAMETER.P_CURR_PORT_CD | Popup LOV filtered on the port item (= P_CURR_PORT_CD outside head office, chosen port at head office) | suggestion |
| D6 | KEY-F4 / KEY-F5 CHECK_VAL (SCREEN) / KEY-PRINT PRINT_CHECK_VAL (PRINTER) | one PRINT (PDF in a new tab) | to confirm |
| D7 | P_PORT_TYPE / P_MFST_PORT_CD sent by the form | not RDF parameters: not sent (P_MFST_PORT_CD 34 -> 30 used only in the export EXISTS check) | ok |
| D8 | export: validation / check = DCLTN_TYPE_CD NOT IN (1,2); LOV = IN (3,4,5,6) | kept as written | to confirm |
| D9 | RDF Q_9 (export manual then X-ray) has no AUTO_SELECT_FLAG condition, import Q_MANUAL_XRAY5_8 has IS NULL | kept verbatim | to confirm |

## Trace
WHEN-NEW-FORM-INSTANCE / WHEN-CREATE-RECORD -> process + SPSS8955.WHEN_NEW_FORM_INSTANCE / PORT_IS_VISIBLE; P_PORT_CD
KEY-LISTVAL / P_LOV_PORT -> Popup LOV LOV_SD_PORTS; DCLTN_NBR KEY-LISTVAL / SELECT -> Popup LOV SPSS8955_DECLARATIONS;
DCLTN_NBR / DCLTN_DT WHEN-NEW-ITEM-INSTANCE -> cascading parent + DA "DCLTN_TYPE WHEN-LIST-CHANGED"; DCLTN_NBR
WHEN-VALIDATE -> VALIDATE_DCLTN_NBR -> DCLTN_NBR_VALIDATION; CHECK_VAL / PRINT_CHECK_VAL -> PRINT_CHECK_VAL +
PRINT_SPSS8955_ARD; PRE-FORM / WHEN-WINDOW-ACTIVATED / ZATCA_LOGOS -> f345 shell.
