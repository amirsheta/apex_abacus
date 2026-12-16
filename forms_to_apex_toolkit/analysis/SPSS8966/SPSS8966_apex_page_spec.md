# SPSS8966 - APEX page spec (report page 8966)

Form SPSS8966.fmb: report parameter form of SPSS8966.rdf (only report run), "تقرير إشعار فسح بضاعة" per handling
company: import manifest containers unloaded in a Hijri period whose last X-ray inspection action / result is 5/9, 0/0
or 1/4. Model: gen_apex_spss8965.py (+ manifest Popup LOV of gen_apex_spss8412.py). Generator:
scripts/gen_apex_spss8966.py. Package: plsql/SPSS8966 (001). Report: SPSS8966_ARD (gen_ard_spss_reports.py, 10 params).
LOV_APX 058 unchanged.

## 1. Layout
| Region | Items |
|---|---|
| hero (TITLE) | P8966_HERO_TITLE, P8966_P_CURR_PORT_NAME, P8966_REPORT_NO (+ hidden P8966_REPORT, MODULE_ID, REPORT_URL, P_MFST_TYPE = 1) |
| CALLING_PARAMETERS | PORT (Select LOV_SD_PORTS, hidden outside 99) 4; START_DT 3 + END_DT 3 (Hijri, required); P_MFST_NBR Popup LOV 3 (SPSS8966_MANIFESTS); ACT_5_9 / ACT_0_0 / ACT_1_4 check boxes 12 each (default 0); PORT_CNTRCTR_CD Popup LOV (required, output PORT_CNTRCTR_ANAME) 3 + PORT_CNTRCTR_ANAME 9 |

Page 0: PRINT (REPORT_PRINT), CLEAR, BACK. No search page, no DML.
Shared LOVs: SPSS8966_PORT_CONTRACTORS (LOV_APX.LOV_PORT_CONTRACTORS bound to P8966_PORT), SPSS8966_MANIFESTS
(LOV_APX.LOV_MANIFEST_NUMBERS bound to P8966_PORT / P8966_P_MFST_TYPE, as SPSS8412_MANIFESTS).

## 2. Logic
- WHEN-NEW-FORM-INSTANCE -> SPSS8966.WHEN_NEW_FORM_INSTANCE; PORT HIDE DA (PORT_IS_VISIBLE); PORT CHANGE clears the
  manifest / handling company.
- START_DT / END_DT -> FORMS_APX.HIJRI_DATE_ERROR.
- PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM -> SPSS8966.PORT_CNTRCTR_CD_VALIDATION (status 1 + PORT_CNTRCTR_DSCHRG_AREAS of P_CURR_PORT_CD).
- KEY-F5 CHECK_VAL / KEY-PRINT PRINT_CHECK_VAL -> SPSS8966.PRINT_CHECK_VAL: Forms count (0 -> DispArbMsg 1/100), ardpdf
  link of SPSS8966_ARD (1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT, 4 P_MFST_NBR, 5-7 P_ACT_5_9 / 0_0 / 1_4,
  8 P_PORT_CNTRCTR_CD, 9 P_MODULE_NAME, 10 P_REPORT_NO).
- ARD: Q_1 verbatim wrapped in the group break order; R_3 contractor, R_1 manifest (number / date / type / container
  count), R_2 containers (number, seq, unload date, action / result, re-inspection reason, user); total CS_count_cntnr.

## 3. Deviations / decisions
| D | Subject | Decision |
|---|---|---|
| D1 | CHECK_VAL (screen) did not send P_PORT_CNTRCTR_CD (= all companies), PRINT_CHECK_VAL did; merged, now always sent | to confirm |
| D2 | LOV form LOV_VSSL_MFSTS_REP (manifests of P_CURR_PORT_CD unloaded in START_DT..END_DT, POST-QUERY keeps only manifests with a matching container) -> Popup LOV LOV_MANIFEST_NUMBERS of the selected port, type 1, no period / container filter (no LOV_APX change) | needs decision |
| D3 | PORT_CNTRCTR_CD Required in Forms although the RDF accepts empty = all | kept as Forms - to confirm |
| D4 | The Forms count has no contractor filter: count > 0 with an empty report possible | kept as Forms |
| D5 | Group order: break columns without breakOrder = Reports ascending (contractor, then manifest) | to confirm |
| D6 | CF_INSPCT_ACT_RSLT / CF_REINSPCT_RSNS / CF_MFST_TYPE / CF_USER_NAME / CONTRACTOR_NAME: NULL instead of ORA-01403 | to confirm |
| D7 | CS_SERIAL (count of manifests) and the 'م' boilerplate are not printed by the RDF fields - left out | to confirm |
| D8 | Toolbar ITEM303..307 -> page 0; CNTRCTR_BUT / LOV_MFST_NBR -> Popup LOV buttons; TITLE items (PORT_TITLE = P8966_P_CURR_PORT_NAME) -> hero | standard |
