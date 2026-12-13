# SPSS8421 – APEX page spec (2026-12-13)

Form: SPSS8421.fmb (تقرير بوالص تخص وكيل الشحن / مالك على رحلة) – report parameter form of SPSS8421.rdf.
Page 8421 (application 203530), generator `scripts/gen_apex_spss8421.py` (clone of gen_apex_spss8416.py, voyage items as SPSS8240).

## Layout
- Hero: P8421_HERO_TITLE, P8421_P_CURR_PORT_NAME, P8421_REPORT_NO.
- CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS, head office only) + P_PORT_NAME, P_STA_CD (static 1/4/5/6/2/3,
  default 1), VYG_NBR (number, required), VYG_DT (Hijri, required). No LOV form in the form: voyage typed.
- Page 0: PRINT / CLEAR / BACK. REPORT_PRINT → SPSS8421.PRINT_CHECK_VAL → ardpdf link of SPSS8421_ARD (7 params).
- Report: voyage letter → vessel manifest → BL → items (+ DO / declaration of CF_CG$G_DET_G).

## Deviations
| # | Forms / RDF | APEX | Status |
|---|---|---|---|
| D1 | CHECK_VAL (SCREEN) and PRINT_CHECK_VAL (PRINTER) | one PRINT, member PRINT_CHECK_VAL | as the report standard |
| D2 | form count: 3 branches (status 1 / 2 / else all), no ADD_WHERE → count ≠ report for choices 4/5/6 | count = RDF query + status predicate (8412 decision) | aligned |
| D3 | empty P_PORT_CD → :PARAMETER.P_CURR_PORT_CD2 = fixed 30 (also outside head office, where the port is hidden) | user port outside head office; required at head office | **needs decision** |
| D4 | lexicals &P_STA_CD1 / &P_ADD_WHERE (SQL text) | bind conditions on P_STA_CD in ARD + count | equivalent |
| D5 | STM.VYG_DT = :P_VYG_DT (date with time part) | TO_CHAR(…,'YYYY-MM-MI') equality | as 8240 |
| D6 | RDF ORDER BY commented out | ORDER BY voyage, letter, manifest, BL, item | SUGGESTION |
| D7 | P_MODULE_ID 2816 + P_MODULE_NAME 'تقرير بوالص تخص وكيل الشحن / مالك على رحلة' (= SPSS8220 title) shared | kept | **needs decision** |
| D8 | choice 5: CF only fills DO when BL_STA_CD = 24; report row selection uses EXISTS at BL level (any item), CF per item | kept as RDF | info |
