# SPSS8967 - APEX page spec (report page 8967)

Form SPSS8967.fmb: report parameter form of SPSS8967.rdf (only report run), "تقرير نتيجة فحص اشعة": containers of one
import manifest (number + Hijri manifest date, type 1) whose last X-ray inspection action / result is 5/9 or 5/8, 0/0,
1/4, 1/1 or 1/2 (ticked check boxes), per handling company. Model: gen_apex_spss8966.py (manifest Popup LOV with
MFST_DT Additional Output as gen_apex_spss8150.py). Generator: scripts/gen_apex_spss8967.py. Package: plsql/SPSS8967
(001). Report: SPSS8967_ARD (gen_ard_spss_reports.py, 12 params). LOV_APX 058 unchanged.

## 1. Layout
| Region | Items |
|---|---|
| hero (TITLE) | P8967_HERO_TITLE, P8967_P_CURR_PORT_NAME, P8967_REPORT_NO (+ hidden P8967_REPORT, MODULE_ID, REPORT_URL, P_MFST_TYPE = 1) |
| CALLING_PARAMETERS | PORT (Select LOV_SD_PORTS, hidden outside 99) 4; P_MFST_DT 3 (Hijri, required) + P_MFST_NBR Popup LOV 3 (SPSS8967_MANIFESTS, output MFST_DT -> P8967_P_MFST_DT); check boxes 12 each (default 0): ACT_NOT_5_9, ACT_5_9, ACT_0_0, ACT_1_4, ACT_1_1, ACT_1_2; PORT_CNTRCTR_CD Popup LOV (required, output PORT_CNTRCTR_ANAME) 3 + PORT_CNTRCTR_ANAME 9 |

ACT_NOT_5_9 / ACT_1_1 / ACT_1_2 are check boxes of the Forms block TITLE on canvas CG$PAGE_1 (the digest skips TITLE;
forms_parity lists them) - placed in the parameters region.
Page 0: PRINT (REPORT_PRINT), CLEAR, BACK. No search page, no DML.
Shared LOVs: SPSS8967_PORT_CONTRACTORS (LOV_APX.LOV_PORT_CONTRACTORS bound to P8967_PORT), SPSS8967_MANIFESTS
(LOV_APX.LOV_MANIFEST_NUMBERS bound to P8967_PORT / P8967_P_MFST_TYPE).

## 2. Logic
- WHEN-NEW-FORM-INSTANCE -> SPSS8967.WHEN_NEW_FORM_INSTANCE; PORT HIDE DA (PORT_IS_VISIBLE); PORT CHANGE clears the
  manifest number / date / handling company.
- P_MFST_DT -> FORMS_APX.HIJRI_DATE_ERROR.
- PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM -> SPSS8967.PORT_CNTRCTR_CD_VALIDATION (PORT_CONTRACTORS x DCLTN_CONTRACTOR_GRP, one row).
- KEY-F5 CHECK_VAL / KEY-PRINT PRINT_CHECK_VAL -> SPSS8967.PRINT_CHECK_VAL (no count check in this form): ardpdf link of
  SPSS8967_ARD (1 P_CURR_PORT_CD, 2 P_MFST_DT YYYY-MM-MI, 3 P_MFST_NBR, 4-9 P_ACT_5_9 / 0_0 / 1_4 / 1_1 / 1_2 / NOT_5_9,
  10 P_PORT_CNTRCTR_CD, 11 P_MODULE_NAME, 12 P_REPORT_NO).
- ARD: Q_1 verbatim (MFST_DT = TO_DATE(P_MFST_DT,'MI-MM-YYYY')) wrapped in the group break order + analytic CS_COUNT
  (MAX CNTNR_SEQ per manifest); R_3 contractor, R_1 manifest (number / date / type / CS_COUNT), R_2 containers (number,
  seq, action time DD-MM-RRRR HH24:MI:SS, action / result, re-inspection reason, user); total CS_count_cntnr; sub-title
  CF_title from the ticked check box.

## 3. Deviations / decisions
| D | Subject | Decision |
|---|---|---|
| D1 | CHECK_VAL (screen) did not send P_PORT_CNTRCTR_CD (= all companies), PRINT_CHECK_VAL did; merged, now always sent | to confirm |
| D2 | LOV form LOV_VSSL_MFSTS_REP (P_MFST_TYPE 1, P_PORT_CD = :PARAMETER.P_CURR_PORT_CD, not the selected port) -> Popup LOV LOV_MANIFEST_NUMBERS of the selected port, type 1, MFST_DT as Additional Output (no LOV_APX change) | to confirm |
| D3 | P_MFST_NBR not required in Forms but the RDF has MFST_NBR = :P_MFST_NBR (no OR IS NULL): empty number = empty report | kept as RDF - needs decision (make it required?) |
| D4 | No box ticked = empty report (RDF has no "none = all" branch, unlike SPSS8966); ACT_NOT_5_9 only changes the sub-title | kept as RDF - to confirm |
| D5 | P_MFST_PORT_CD (34 -> 30) / P_PORT_TYPE sent by Forms are no RDF parameters - not sent | standard |
| D6 | CF_INSPCT_ACT_RSLT / CF_REINSPCT_RSNS / CF_MFST_TYPE / CF_USER_NAME / CONTRACTOR_NAME: NULL instead of ORA-01403 | to confirm |
| D7 | CS_COUNT = MAX(CNTNR_SEQ) of the printed containers of the manifest (RDF summary "maximum", not a count) - kept | to confirm |
| D8 | Toolbar ITEM303..307 -> page 0; CNTRCTR_BUT / LOV_MFST_NBR -> Popup LOV buttons; TITLE SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE / PORT_TITLE -> hero / f345 shell | standard |
