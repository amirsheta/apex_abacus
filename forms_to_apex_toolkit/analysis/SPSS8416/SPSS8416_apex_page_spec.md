# SPSS8416 – APEX page spec (2026-12-13)

Form: SPSS8416.fmb (تقرير مختصر عن البوالص المفتحات بالجمرك) – report parameter form of SPSS8416.rdf.
Page 8416 (application 203530), generator `scripts/gen_apex_spss8416.py` (clone of gen_apex_spss8415.py minus agent / contractor).

## Layout
- Hero: P8416_HERO_TITLE, P8416_P_CURR_PORT_NAME, P8416_REPORT_NO.
- CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS, head office only) + P_PORT_NAME, P_STA_CD (static 1/4/5/6/2/3,
  default 1), START_DT / END_DT (Hijri, required), P_MFST_NBR (Popup LOV SPSS8416_MANIFESTS, Additional Output MFST_DT) + P_MFST_DT.
- Page 0: PRINT / CLEAR / BACK. REPORT_PRINT → SPSS8416.PRINT_CHECK_VAL → ardpdf link of SPSS8416_ARD (8 params).

## Deviations
| # | Forms / RDF | APEX | Status |
|---|---|---|---|
| D1 | CHECK_VAL (SCREEN) and PRINT_CHECK_VAL (PRINTER) | one PRINT, member PRINT_CHECK_VAL | as the report standard |
| D2 | the form builds P_STA_CD1 / P_ADD_WHERE and counts by status, storage NOT IN (3,5); the RDF has both lexicals commented out → the report ignores the status (only CF_CG$G_DET_G reads P_STA_CD), storage NOT IN (3,4,5) | ARD = RDF; count aligned to the RDF (8412 decision) | **needs decision** |
| D3 | branch 4: `DCLTN_ISN NOT IN (...)` drops DOs without declaration → choice 5 never shows its rows | kept as the RDF | **needs decision** (same as 8415 D3) |
| D4 | port required at head office (message in CHECK_VAL by NVL) | required message in PRINT_CHECK_VAL | as 8415 |
| D5 | manifest number typed or LOV | Popup LOV, no manual entry (the number repeats every year) | as 8415 |
| D6 | RDF ORDER BY commented out (no order) | ORDER BY unload date, manifest, BL, item | SUGGESTION |
| D7 | P_MODULE_ID 2816 shared with 8140/8411/8412/8415 | kept | **needs decision** (8415 D11) |
