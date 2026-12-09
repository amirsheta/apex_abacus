# SPSS8311 — APEX page spec (2026-12-10)

Report screen of SPSS8311.rdf (تفاصيل بيانات الاستيراد من منطقة الايداع, SC_SYSTEM_OBJECTS 8624). Model: gen_apex_spss8305.py.

## Layout
- Page 8311: hero (P8311_HERO_TITLE, port name, report number) + region CALLING_PARAMETERS:
  START_DT / END_DT (Hijri), P_IMPR_NBR (Popup LOV LOV_IMPR → P_IMPR_NAME), CHPT_CODE (Popup LOV LOV_TARIFF_CHAPTERS →
  CHPT_ARBC_DESC), HRMNZD_CODE (Popup LOV LOV_CHAPTER_HARMONIZED_TARIFF, cascading on CHPT_CODE → ITEM_ARBC_DESC).
- Page 0: PRINT / CLEAR / BACK. PRINT → SPSS8311.PRINT_CHECK_VAL → ardpdf link of SPSS8311_ARD (8 params).
- Package SPSS8311 001, SPSS8311_ARD 001, LOV_APX 043 (rollback/LOV_APX/v042).

## Deviations
| # | Forms | APEX | Status |
|---|-------|------|--------|
| D1 | KEY-PRINT/F4/F5 → CHECK_VAL; PRINT_CHECK_VAL (V_COUNT never set) unused | one PRINT → CHECK_VAL logic | as Forms |
| D2 | V_COUNT := 1: no count, dates not required; RDF `BETWEEN :START_DT AND :END_DT` → empty dates = empty report | kept | needs decision (require dates? add a count?) |
| D3 | P_PORT_CD / P_LOV_PORT / P_CTRY_CD / ITEM298 / PU PORTS: no canvas | not converted; importer port = user port | to confirm |
| D4 | DCLTN_DT BETWEEN dates (END_DT at 00:00) | day compare 'YYYY-MM-MI' (whole end day) | to confirm |
| D5 | P_MODULE_NAME default 'تقرير بيان الاستيراد لمستورد / مخلص' (copied) | title from SC_SYSTEM_OBJECTS 8624 (typo منطفة fixed) | to confirm |
| D6 | RDF has no P_MODULE_NAME / P_REPORT_NO user params (form sends them) | ARD standard header uses them | info |
| D7 | Q_1 row repeated per out item; items list repeated for each row of the same declaration | kept as RDF | needs decision |
| D8 | Q_2 has no ORDER BY | ORDER BY FINAL_TARIFF_CD | info |
| D9 | chapter / item WHEN OTHERS → 'هذا الرقم غير صحيح'; importer NO_DATA_FOUND → CIC 1/130 | same texts; checks repeated at PRINT | info |
| D10 | HRMNZD_CODE LOV form keeps a value when the chapter changes | cascading LOV clears the item when the chapter changes | info |
