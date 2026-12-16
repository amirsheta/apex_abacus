# SPSS8957 - APEX page spec (2026-12-16)

Report screen "تقرير إشعار فسح بضاعة" (report parameter form: CALLING_PARAMETERS + REP.Run_Product, runs only SPSS8957.rep).
SPSS8957.rdf -> SPSS8957_ARD (new). Page 8957, no search page, no DML.
Generator scripts/gen_apex_spss8957.py (clone of gen_apex_spss8951.py: importer / licence Popup LOVs; port Select List as
8802), package plsql/SPSS8957/spss8957_spec/body.sql 001. ARD: entry SPSS8957 in scripts/gen_ard_spss_reports.py (10 params).
LOV_APX 056 (rollback v055): LOV_DECLARATION_STATUS_NAMES (PU DCLTN_STA list). Reused: LOV_SD_PORTS, LOV_BROKER_IMPORTERS,
LOV_BROKERS, REFERENCE_CODES.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8957_HERO_TITLE, P8957_REPORT_NO, P8957_P_CURR_PORT_NAME, P8957_REPORT, P8957_MODULE_ID, P8957_REPORT_URL (hidden) |
| CALLING_PARAMETERS | P8957_PORT (Select List LOV_SD_PORTS, value P_CURR_PORT_CD, hidden outside head office), P8957_START_DT / END_DT (Hijri, optional), P8957_P_IMPR_NBR (Popup LOV SPSS8957_IMPORTERS + P8957_P_IMPR_NAME), P8957_P_LIC_TYPE (Select List LICENSE TYPE), P8957_P_LIC_NBR (Popup LOV SPSS8957_BROKERS + P8957_BRKR_NAME; locked while no licence type), P8957_P_DCLTN_STA (Select List SPSS8957_DECLARATION_STATUSES), P8957_DCLTN_TYPE (Select List 1 وارد / 2 صادر, default 1) |

Page 0: PRINT (REPORT_PRINT -> SPSS8957.PRINT_CHECK_VAL -> ardpdf link), CLEAR, BACK. TOOLBAR ITEM303-307 = page 0 toolbar.
Buttons BRKR_B / IMPR_NBR_B = the Popup LOV buttons. TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE / PORT_TITLE = f345 hero
and footer. Parity "not locked" on P_LIC_NBR: locked by DA "P_LIC_TYPE WHEN-LIST-CHANGED" on page load (Forms Enabled = false).
Label differences = decoration stripped (tatweel / colon).

## Report (SPSS8957_ARD)
P_PARAMETER1 P_CURR_PORT_CD (heading), 2 / 3 START_DT / END_DT Hijri 'YYYY-MM-MI', 4 P_IMPR_NBR, 5 P_LIC_TYPE, 6 P_LIC_NBR,
7 P_DCLTN_STA, 8 P_DCLTN_TYPE, 9 P_MODULE_NAME, 10 P_REPORT_NO.
Q_1 verbatim (import branch through the DO, export branch through the BL; containers with INSPCT_ACTN_CD 5 and no action
other than 5 / 0), columns م | رقم البيان | تاريخ البيان | نوع البيان | حالة البيان | اسم المستورد | اسم المخلص | رقم الحاوية;
Q_2 container numbers per declaration (links PORT_CD / DCLTN_ISN). Formulas CF_STA_TYPE_NAME, CF_DCLTN_TYPE_DESC, CF_DATE,
V_PORT_NAME_SEC1_SEC1; CS_SERIAL = م.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (SCREEN) and KEY-PRINT / KEY-F4 PRINT_CHECK_VAL (PRINTER), otherwise identical | one PRINT (PDF in a new tab) | to confirm |
| D2 | neither the count nor the RDF filters the port; PORT only names the heading (P_MFST_PORT_CD sent, not an RDF parameter) | kept: every port | needs decision |
| D3 | count: AND / OR precedence - no START_DT -> declaration type not tested; branch 1 without the RDF MAX(INSPCT_ACTN_SEQ) / INSPCT_STA_CD condition | Forms text kept | needs decision |
| D4 | dates optional, no 1,90 / 1,50 check; START_DT without END_DT -> BETWEEN x AND NULL -> no rows | same (message 1,100) | to confirm |
| D5 | status list = DCLTN_STATUS of DCLTN_TYPE_CD 1, also when DCLTN_TYPE = 2 (export) | same | to confirm |
| D6 | P_LIC_NBR cleared -> P_LIC_TYPE := NULL (WHEN-VALIDATE-ITEM) | not converted: the type stays | suggestion |
| D7 | RDF parameters P_DCLTN_NBR / P_DCLTN_ISN never sent by the form | P_DCLTN_NBR empty in the ARD, P_DCLTN_ISN unused | to confirm |
| D8 | LOV forms LOV_IMPR / LOV_BRKR / LOV_BRKR_IMPR chosen by the other items | one Popup LOV per item, filtered by the other item when set (LOV_APX 053) | to confirm |
| D9 | export branch filters the importer on D.AGENT_NBR, import branch on D.IMPR_NBR | kept verbatim | to confirm |
| D10 | unknown P_CURR_PORT_CD -> ORA-01403 | name empty | suggestion |

## Trace
WHEN-NEW-FORM-INSTANCE / WHEN-CREATE-RECORD -> process + SPSS8957.WHEN_NEW_FORM_INSTANCE / PORT_IS_VISIBLE; PU PORTS ->
LOV_SD_PORTS; PU LIC_TYPE -> SPSS8957_LICENSE_TYPES; PU DCLTN_STA -> SPSS8957_DECLARATION_STATUSES; START_DT / END_DT ->
FORMS_APX.HIJRI_DATE_ERROR DA; P_IMPR_NBR WHEN-VALIDATE -> IMPR_NBR_VALIDATION; P_LIC_TYPE WHEN-LIST-CHANGED -> lock DA;
P_LIC_NBR WHEN-VALIDATE -> LIC_NBR_VALIDATION; CHECK_VAL / PRINT_CHECK_VAL -> PRINT_CHECK_VAL + PRINT_SPSS8957_ARD;
LOAD_ZATCA_LOGOS / PRE-FORM -> f345 shell.
