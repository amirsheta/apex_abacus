# SPSS8115 – APEX page spec (2026-12-09)

Form SPSS8115.fmb = report parameter form of SPSS8115.rdf «تصريح تفريغ باخرة». Page 8115 (app 203530), report page
(standard 13-b/13-c): hero + static region CALLING_PARAMETERS, page 0 PRINT / CLEAR / BACK only (P8115_REPORT).
Generator `scripts/gen_apex_spss8115.py` (clone of gen_apex_spss8110.py), package `plsql/SPSS8115/spss8115_*.sql` 001,
report `SPSS8115_ARD` (existing, plsql/SPSS2110, shared with SPSS2110 PRINT_UNLOAD_PERMIT).

## Layout
| Item | Type | Source |
|---|---|---|
| P8115_P_PORT_CD / P_PORT_NAME | Popup LOV LOV_SD_PORTS + Additional Output | P_PORT_CD, P_LOV_PORT |
| P8115_P_MFST_TYPE | Select List LOV_MFST_TYPES, default 1, no null | P_MFST_TYPE (V_MFST_TYPE) |
| P8115_P_MFST_NBR | Popup LOV SPSS8115_MANIFESTS (cascade port, type) | P_MFST_NBR, LOV_MFST_NBR |
| P8115_START_DT | readonly, Additional Output MFST_DT | START_DT |
| P8115_VSSL_ARBC_NAME / ARRVL_DT | readonly, Additional Outputs | LOV form columns (new) |
| DA REPORT_PRINT | FOS SPSS8115.PRINT_CHECK_VAL → window.open | KEY-F4 / KEY-F5 CHECK_VAL |

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4/F5 → CHECK_VAL; PRINT_CHECK_VAL (BL/DO/declaration count) never called | PRINT follows CHECK_VAL | as IMPR3100 decision |
| D2 | P_MFST_NBR typed: count on VSSL_BLS (all ports/types/years), 1 → date, >1 → LOV, 0 → msg 1/130 | Popup LOV only (no manual entry) | rule (LOV form → Popup LOV) |
| D3 | port optional; empty port → count 0 → «لا يوجد سجلات» | port required: «يجب اختيار الجمرك » | SUGGESTION |
| D4 | list holds only MFST_TYPES value 1 | LOV_MFST_TYPES shows all types, default 1 | **decision pending** |
| D5 | vessel name / arrival date not on the form | shown as Additional Outputs | addition |
| D6 | P_STA_CD / P_DCLTN_STA (no canvas, not sent to report), LOAD_LIST | not converted | dead items |
| D7 | P_PORT_CD WHEN-VALIDATE: ORA-01403 for unknown port | «رمز الجمرك غير صحيح» | SUGGESTION |
| D8 | report param P_CURR_PORT_CD = NVL(:P_PORT_CD, user port) | same (= port, as it is required) | — |
