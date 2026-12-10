# SPSS8312 — APEX page spec (2026-12-10)

Report screen of SPSS8312.rdf (تفاصيل بيانات التصدير من منطقة الايداع, SC_SYSTEM_OBJECTS 8625). Model: gen_apex_spss8311.py (form XML identical apart from the name; only Q_1 of the RDF differs).

## Layout
- Page 8312: hero (P8312_HERO_TITLE, port name, report number) + region CALLING_PARAMETERS:
  START_DT / END_DT (Hijri), P_IMPR_NBR (Popup LOV LOV_IMPR → P_IMPR_NAME), CHPT_CODE (Popup LOV LOV_TARIFF_CHAPTERS →
  CHPT_ARBC_DESC), HRMNZD_CODE (Popup LOV LOV_CHAPTER_HARMONIZED_TARIFF, cascading on CHPT_CODE → ITEM_ARBC_DESC).
- Page 0: PRINT / CLEAR / BACK. PRINT → SPSS8312.PRINT_CHECK_VAL → ardpdf link of SPSS8312_ARD (8 params).
- Package SPSS8312 001, SPSS8312_ARD 001, LOV_APX unchanged (043); new shared LOV SPSS8312_HARMONIZED_TARIFF (same function bound to P8312_CHPT_CODE), reuses LOV_TARIFF_CHAPTERS + LOV_IMPR.

## Deviations
| # | Forms | APEX | Status |
|---|-------|------|--------|
| D1 | KEY-PRINT/F4/F5 → CHECK_VAL; PRINT_CHECK_VAL (V_COUNT never set) unused | one PRINT → CHECK_VAL logic | as Forms |
| D2 | V_COUNT := 1: no count, dates not required; RDF `BETWEEN :START_DT AND :END_DT` → empty dates = empty report | kept | needs decision (require dates? add a count?) |
| D3 | P_PORT_CD / P_LOV_PORT / P_CTRY_CD / ITEM298 / PU PORTS: no canvas | not converted; importer port = user port | to confirm |
| D4 | DCLTN_DT BETWEEN dates (END_DT at 00:00) | day compare 'YYYY-MM-MI' (whole end day) | to confirm |
| D5 | P_MODULE_NAME default 'تقرير بيان الاستيراد لمستورد / مخلص' (copied) | title from SC_SYSTEM_OBJECTS 8625 (typo منطفة fixed) | to confirm |
| D6 | RDF has no P_MODULE_NAME / P_REPORT_NO user params (form sends them) | ARD standard header uses them | info |
| D7 | Q_1 row repeated per out item; items list repeated for each row of the same declaration | kept as RDF | needs decision |
| D8 | Q_2 has no ORDER BY | ORDER BY FINAL_TARIFF_CD | info |
| D9 | chapter / item WHEN OTHERS → 'هذا الرقم غير صحيح'; importer NO_DATA_FOUND → CIC 1/130 | same texts; checks repeated at PRINT | info |
| D10 | HRMNZD_CODE LOV form keeps a value when the chapter changes | cascading LOV clears the item when the chapter changes | info |

## Deviations added for SPSS8312
| # | Forms | APEX | Status |
|---|-------|------|--------|
| D11 | Q_1 joins DECLARATIONS → VSSL_BLS → VSSL_BL_ITEMS → BL_ITEM_ENTRIES → BA_OUT_ITEMS → BA_STRG_REQ_ITEMS (SPSS8311: via SEA_DLVY_ORDERS / SEA_DLVY_ITEMS) | same join | as RDF |
| D12 | Title "التصدير" but the RDF still prints "اسم المستورد" and filters DECLARATIONS.IMPR_NBR | kept as RDF | to confirm |
| D13 | Row multiplies per BL item × entry × out item (wider than D7) | kept as RDF | needs decision (DISTINCT?) |
