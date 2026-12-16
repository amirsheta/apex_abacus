# SPSS8965 - APEX page spec (report page 8965)

Form SPSS8965.fmb: report parameter form of SPSS8965.rdf, "تقرير إشعار فسح بضاعة" per handling company (import
declarations with more than one container whose last X-ray inspection action / result is 5/9, 0/0 or 1/4).
Model: gen_apex_spss8957.py (same title / status list / port list). Generator: scripts/gen_apex_spss8965.py.
Package: plsql/SPSS8965 (001). Report: SPSS8965_ARD (gen_ard_spss_reports.py, 13 params). LOV_APX 058.

## 1. Layout
| Region | Items |
|---|---|
| hero (TITLE) | P8965_HERO_TITLE, P8965_P_CURR_PORT_NAME, P8965_REPORT_NO (+ hidden P8965_REPORT, MODULE_ID, REPORT_URL) |
| CALLING_PARAMETERS | PORT (Select LOV_SD_PORTS, hidden outside 99) 4; START_DT 3 + END_DT 3 (Hijri); P_DCLTN_NBR 3 + DCLTN_TYPE 3 (1/2, default 1); P_GRP_ID 3 + GRP_NAME 9 (readonly); P_DCLTN_STA 4 (SPSS8965_DECLARATION_STATUSES); ACT_5_9 / ACT_0_0 / ACT_1_4 check boxes 12 each (default 0); PORT_CNTRCTR_CD Popup LOV (required, output PORT_CNTRCTR_ANAME) 3 + PORT_CNTRCTR_ANAME 9 |

Page 0: PRINT (REPORT_PRINT), CLEAR, BACK. No search page, no DML.
Shared LOVs: SPSS8965_PORT_CONTRACTORS (LOV_APX.LOV_PORT_CONTRACTORS bound to P8965_PORT = LOV form LOV_PORT_CONTRACTORS),
SPSS8965_DECLARATION_STATUSES (LOV_APX.LOV_DECLARATION_STATUS_NAMES type 1, P_STATUS_CODES 3,7,15,17 - new in 058).

## 2. Logic
- WHEN-NEW-FORM-INSTANCE -> SPSS8965.WHEN_NEW_FORM_INSTANCE; PORT HIDE DA (PORT_IS_VISIBLE).
- START_DT / END_DT -> FORMS_APX.HIJRI_DATE_ERROR.
- P_GRP_ID.WHEN-VALIDATE-ITEM -> SPSS8965.P_GRP_ID_VALIDATION (GRP_NAME from DCLTN_GRPS of P_CURR_PORT_CD).
- PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM -> SPSS8965.PORT_CNTRCTR_CD_VALIDATION (PORT_CONTRACTORS x DCLTN_CONTRACTOR_GRP).
- KEY-F5 CHECK_VAL / KEY-PRINT PRINT_CHECK_VAL -> SPSS8965.PRINT_CHECK_VAL: Forms count verbatim (0 -> DispArbMsg 1/100),
  ardpdf link of SPSS8965_ARD (1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT, 4 P_DCLTN_NBR, 5 P_DCLTN_TYPE, 6 P_GRP_ID,
  7 P_DCLTN_STA, 8-10 P_ACT_5_9 / 0_0 / 1_4, 11 P_PORT_CNTRCTR_CD, 12 P_MODULE_NAME, 13 P_REPORT_NO).
- ARD: Q_1 verbatim; R_3 contractor heading, R_1 declaration (CS_SERIAL), R_2 containers (CF_INSPCT_ACT_RSLT).

## 3. Deviations / decisions
| D | Subject | Decision |
|---|---|---|
| D1 | CHECK_VAL (screen) / PRINT_CHECK_VAL (printer) merged; only PRINT_CHECK_VAL sent P_PORT_CNTRCTR_CD - now always sent | standard 13-b - to confirm |
| D2 | PORT_CNTRCTR_CD Required (Forms) though the RDF accepts empty = all; LOV = LOV_PORT_CONTRACTORS of the port, check = DCLTN_CONTRACTOR_GRP | kept as Forms - needs decision |
| D3 | Dates optional in Forms, but the RDF / count BETWEEN needs both: empty date = no data (1/100) | kept - needs decision |
| D4 | DCLTN_TYPE 2 (صادر) offered, RDF handles only 1 / NULL: export = no data | kept - needs decision |
| D5 | Contractor break (breakOrder none): heading starts when the code changes in ORDER BY dcltn_nbr (may repeat) | kept as RDF - to confirm |
| D6 | GRP_NAME emptied when the group is empty / not found (Forms kept the old name) | to confirm |
| D7 | CF_INSPCT_ACT_RSLT / CONTRACTOR_NAME: NULL instead of ORA-01403 on a missing code | to confirm |
| D8 | The Forms count has no contractor filter and no VSSL_MFSTS join: count > 0 with an empty report possible | kept as Forms |
| D9 | Toolbar ITEM303..307 -> page 0; CNTRCTR_BUT -> Popup LOV button; TITLE items -> hero; labels without tatweel | standard |
| D10 | Status list filter (7,15,3,17) needs LOV_APX 058 (P_STATUS_CODES), rollback v057 | done |
