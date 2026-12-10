# SPSS8313 — APEX page spec (2026-12-10)

Report screen of SPSS8313.rdf (مفتحات منطقة الايداع, SC_SYSTEM_OBJECTS 8626): stored items of the storage area with a
remaining balance (PKGS_QTY_BALC / PKGS_WGT_BALC > 0) up to a date. Model: gen_apex_spss8305.py. The fmb is a copy of
SPSS8311 with the importer / chapter / tariff items taken off the canvas and a check box CHECK_BOX475 added.

## Layout
- Page 8313: hero + region CALLING_PARAMETERS: P8313_USE_START_DT (single checkbox 1/0, default 0), P8313_START_DT
  (Hijri, hidden until checked), P8313_END_DT (Hijri; label "البوالص المفتحة حتى تاريخ" / "إلى" by the checkbox DA).
- Page 0: PRINT / CLEAR / BACK. PRINT → SPSS8313.PRINT_CHECK_VAL → ardpdf link of SPSS8313_ARD (7 params:
  START_DT, END_DT, P_DETAILS, P_OWNER_NAME, P_CURR_PORT_CD, P_MODULE_NAME, P_REPORT_NO).
- Package SPSS8313 001, SPSS8313_ARD 001, LOV_APX / FORMS_APX unchanged, no LOV, no message, no search page.

## Deviations
| # | Forms | APEX | Status |
|---|-------|------|--------|
| D1 | KEY-F4/F5 → CHECK_VAL (V_COUNT := 1, no count); PRINT_CHECK_VAL unused | PRINT → CHECK_VAL logic, no count | as Forms |
| D2 | END_DT not required; RDF `BETWEEN ... AND :END_DT` → empty report | END_DT required (message 'يجب إدخال تاريخ النهاية', not a CIC_AMSG text) | to confirm |
| D3 | P_IMPR_NBR / CHPT_CODE / HRMNZD_CODE / port / country items without canvas; their params not in Q_1 | not converted, not sent | as RDF |
| D4 | :P_DETAILS / :P_OWNER_NAME referenced by CHECK_VAL but no item exists (form would not compile as-is) | sent '0' / empty → items only; `OWNER_NAME LIKE '%%'` drops requests without owner as the RDF | needs decision |
| D5 | Title = P_MODULE_NAME default 'تقرير بيان الاستيراد لمستورد / مخلص' (copied) | title from SC_SYSTEM_OBJECTS 8626 'مفتحات منطقة الايداع' | to confirm |
| D6 | RDF STRG_REQ_DT BETWEEN dates (END_DT at 00:00) | same (DATE from 'YYYY-MM-MI', end day 00:00) | as RDF |
| D7 | P_DETAILS <> 0 layout (out items, CS_1) | built in SPSS8313_ARD, unreachable from the page (D4) | info |
| D8 | CHECK_BOX475 = 0 → START_DT := NULL | page sends START_DT only when the box is 1 | as Forms |
