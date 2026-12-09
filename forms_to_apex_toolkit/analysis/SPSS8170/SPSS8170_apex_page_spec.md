# SPSS8170 - APEX page spec (2026-12-09)

Form SPSS8170.fmb = parameter form of SPSS8170.rdf (تقرير البوالص الواردة من بلد أو ميناء شحن محدد), module 1143.
Page 8170 (report page, standard 13-b): hero + static region CALLING_PARAMETERS; page 0 shows PRINT / CLEAR / BACK.
Generator scripts/gen_apex_spss8170.py (clone of 8160 + period items of 8140); package plsql/SPSS8170 001;
report SPSS8170_ARD 001 (scripts/gen_ard_spss_reports.py); LOV_APX 036 (LOV_SEA_FOREIGN_PORTS).

## Layout (navigation order)
| Item | Type | Source |
|---|---|---|
| P8170_P_PORT_CD / P_PORT_NAME | Popup LOV LOV_SD_PORTS + output, head office only | P_PORT_CD, P_LOV_PORT |
| P8170_MFST_TYPE | Select List LOV_MFST_TYPES, default 1, required | MFST_TYPE (POPULAT_LIST) |
| P8170_TXT_CTRY_NBR / TXT_CTRY_NAME | Popup LOV LOV_COUNTRIES + output, required | TXT_CTRY_NBR, LOV_CTRY |
| P8170_TXT_FRGN_NBR / TXT_FRGN_NAME | Popup LOV SPSS8170_FOREIGN_PORTS (cascade country) + output | TXT_FRGN_NBR, LOV_FRGN |
| P8170_START_DT / END_DT | Hijri text items | START_DT, END_DT |
| P8170_MFST_NBR / MFST_DT / L_SHP_VSSL_ARBC_NAME / SHIP_CD | Popup LOV SPSS8170_MANIFESTS (cascade port, type) + outputs | MFST_NBR, LOV_MFST_NBR (CHECK_LIST_VAL) |

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (screen: country + type required) and KEY-PRINT/F4 PRINT_CHECK_VAL (printer: START_DT required, DISPARBMSG 1/90, country not checked) | one PRINT = CHECK_VAL checks; START_DT optional | needs decision |
| D2 | MFST_NBR typed or LOV form | Popup LOV, optional; MFST_DT shown only (report gets no date) | as rule 3j |
| D3 | RDF / count have no port filter; port only for header + manifest LOV | kept as RDF (every port's BLs of the country) | needs decision |
| D4 | LOV_CTR / LOV_COUNTRIES (all statuses) | shared LOV_COUNTRIES (CTRY_STATUS = 1); validation accepts any country | to confirm |
| D5 | Hijri calendar KEY-LISTVAL / KEY-F4 date converter | Hijri text item + HIJRI_DATE_ERROR check | standard |
| D6 | form count BETWEEN start/end OR both null; RDF end test `OR :START_DT IS NULL` (typo for END_DT) | count = RDF test (count = report); START_DT without END_DT = no rows | needs decision |
| D7 | RDF group G_PORT_CD1 breaks on MFST_NBR/MFST_DT only; ORDER BY MFST_NBR, MFST_DT | break adds PORT_CD; ORDER BY + PORT_CD, BL_SEQ, ITEM_SEQ | minor |
| D8 | LIKE NVL(...) on numbers | = NVL(...) (same result for whole numbers) | minor |
