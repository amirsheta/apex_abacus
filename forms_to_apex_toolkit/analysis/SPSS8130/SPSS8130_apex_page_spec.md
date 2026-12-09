# SPSS8130 – APEX page spec (2026-12-09)

Form SPSS8130.fmb = report parameter form of SPSS8130.rdf «تقرير المركبات بمنافست محدد» (module 2515, SC_SYSTEM_OBJECTS).
Generator `scripts/gen_apex_spss8130.py` (clone of gen_apex_spss8110.py, gen_common), package `plsql/SPSS8130/spss8130_*` 001,
report `plsql/SPSS8130/SPSS8130_ARD_*` (entry SPSS8130 in scripts/gen_ard_spss_reports.py).

## Layout (page 8130, report page standard 13-b)
| Region | Items |
|---|---|
| TITLE (hero) | P8130_HERO_TITLE, P8130_P_CURR_PORT_NAME, P8130_REPORT_NO, hidden P8130_REPORT / MODULE_ID / REPORT_URL |
| CALLING_PARAMETERS | P8130_PORT (Popup LOV LOV_SD_PORTS, head office only), P8130_MFST_TYPE (Select List LOV_MFST_TYPES), P8130_MFST_NBR (Popup LOV SPSS8130_MANIFESTS, cascade PORT + MFST_TYPE, output MFST_DT), P8130_MFST_DT (readonly) |

Page 0: PRINT / CLEAR / BACK. DA REPORT_PRINT → `SPSS8130.PRINT_CHECK_VAL` → ardpdf link of `SPSS8130_ARD.ARD_SPSS8130`
(1 port, 2 type, 3 number, 4 date 'YYYY-MM-MI', 5 module name, 6 report number).

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4/F5 → CHECK_VAL (count + report); KEY-PRINT runs the report with no count; PU PRINT_CHECK_VAL never called | one PRINT = CHECK_VAL (IMPR3100 decision) | as decided |
| D2 | PORT = List Item of all SD_PORTS | Popup LOV LOV_SD_PORTS (as SPSS8110/8115) | SUGGESTION |
| D3 | MFST_NBR typed, date looked up; several years → LOV form | pick-only Popup LOV, date = Additional Output | rule (LOV form → Popup LOV) |
| D4 | CHECK_VAL has no checks (empty items → count 0) | checks port / type first with the LOV_MFST_NBR texts, then the Forms «لا توجد سجلا ت تحقق المطلوب» | SUGGESTION |
| D5 | RDF query without ORDER BY | ORDER BY MFST_DT, BL_SEQ, ITEM_SEQ | SUGGESTION |
| D6 | RDF margin: المملكة / الوزارة / المصلحة text + port name | standard ARD margin (logo + port name) as SPSS8120_ARD | as SPSS8120 |
| D7 | TO_CHAR(MFST_DT,'MI-MM-RRRR') compare (day + month + year only) | kept in the count and the report | as Forms |
| D8 | ZATCA_LOGOS block, window / title code, KEY-EXIT | f345 shell | standard |

## Trace
WHEN-NEW-FORM-INSTANCE / WHEN-CREATE-RECORD → process WHEN-NEW-FORM-INSTANCE (`SPSS8130.WHEN_NEW_FORM_INSTANCE`) +
condition `SPSS8130.PORT_IS_VISIBLE`; MFST_TYPE.WHEN-LIST-CHANGED → cascade + DA MFST_NBR WHEN-VALIDATE-ITEM (clear date);
MFST_NBR.WHEN-VALIDATE-ITEM / WHEN-NEW-ITEM-INSTANCE / LOV_MFST_NBR → Popup LOV SPSS8130_MANIFESTS (LOV_APX.LOV_MANIFEST_NUMBERS);
CHECK_VAL → PRINT_CHECK_VAL; REP.Run_Product → PRINT_SPSS8130_ARD; PU PORTS / MNFST_TYPE → LOV_SD_PORTS / LOV_MFST_TYPES.
