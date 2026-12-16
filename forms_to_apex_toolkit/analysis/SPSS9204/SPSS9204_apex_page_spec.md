# SPSS9204 - APEX page spec (report screen)

Form SPSS9204.fmb, report SPSS9204.rdf: «تقرير مختصر عن البوالص المفتحات بالجمرك» - BL items journal
`VSSL_BL_ITEMS_JN` opened by a customs support letter. Clone of SPSS9203 (container journal) with BL / item filters.
Generator `scripts/gen_apex_spss9204.py` (clone of gen_apex_spss9203.py), 2026-12-16.

1. Page 9204 (hero + static region CALLING_PARAMETERS); page 0 REPORT_PRINT / CLEAR / BACK (P9204_REPORT).
2. Items (27): port + name (hidden when user port <> 99), START_DT / END_DT, letter port / title / number / date,
   user, MFST_TYPE (select list, default 1), MFST_NBR (Popup LOV, MFST_DT output), MFST_DT,
   BL_SEQ (Popup LOV LOV_MANIFEST_BLS, BL_NBR output), BL_NBR, CNTNR_SEQ (Popup LOV LOV_MANIFEST_CNTNRS, CNTNR_MRK
   output), CNTNR_MRK (display), ITEM_SEQ (Popup LOV LOV_MANIFEST_BL_ITEMS, P_STORED_ONLY N), ITEM_MARK; BL_NBR /
   CNTNR_MRK / ITEM_MARK upper case.
3. Validations: USER_ID (1,80), MFST_NBR (18,710), BL_SEQ (18,255), CNTNR_SEQ (18,740), ITEM_SEQ (18,83), Hijri dates.
4. PRINT: SPSS9204.PRINT_CHECK_VAL - letter date xor period, END >= START, ITEM_SEQ xor ITEM_MARK, row count
   (VSSL_BL_ITEMS_JN) -> ardpdf link of SPSS9204_ARD (17 parameters).
5. LOV_APX unchanged (059): LOV_MANIFEST_BLS / LOV_MANIFEST_BL_ITEMS (SPSS3120), LOV_MANIFEST_CNTNRS (SPSS9203).

## Decisions
- D1 (done) P_ADD_WHERE -> 7 static ARD parameters (MFST_TYPE/NBR/DT, BL_SEQ, ITEM_SEQ, CNTNR_SEQ, ITEM_MARK).
- D2 (decision) no manifest-port filter in RDF / CHECK_VAL (as 9201-9203).
- D3 (decision) `col = NVL(:p, col)` drops rows whose column is NULL (letter number, title...) - kept.
- D4 (confirm) BL_NBR is enterable in Forms but not a filter: Text Field filled by the BL Popup LOV, not sent.
- D5 (confirm) BL list = LOV_MANIFEST_BLS (BLs with agent and status only); LOV form LOV_VSSL_BLS not read.
- D6 (confirm) RDF joins SEA_GOODS_TYPES / PKG_TYPES as inner joins: items without goods / package type are not
  printed although CHECK_VAL counts them -> possible empty PDF. Kept as RDF.
- D7 (done) printer / screen -> one PDF button.
