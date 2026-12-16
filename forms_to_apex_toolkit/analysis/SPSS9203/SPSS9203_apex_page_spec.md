# SPSS9203 - APEX page spec (2026-12-16)

Report parameter form of SPSS9203.rdf "تقرير مختصر عن الحاويات المفتحات بالجمرك" (VSSL_CNTNRS_JN journal of the
containers opened by a support letter). Clone of SPSS9201 plus container sequence / mark.

## Layout
- Page 9203: hero + static region CALLING_PARAMETERS (port, period, letter port / title / number / date, user,
  manifest type / number / date, container sequence + mark (read-only) + mark filter). Page 0: PRINT, CLEAR, BACK.
- PRINT -> DA REPORT_PRINT -> SPSS9203.PRINT_CHECK_VAL -> ardpdf link of SPSS9203_ARD (15 parameters), new tab.
- Popup LOVs: LOV_SD_PORTS (2x), SPSS9203_SUPP_TITLES, SPSS9203_USERS, SPSS9203_MANIFEST_NUMBERS,
  SPSS9203_MANIFEST_CNTNRS (new LOV_APX 059 LOV_MANIFEST_CNTNRS, cascade on port / type / number / date).

## Deviations
| # | Deviation | Status |
|---|---|---|
| D1 | P_ADD_WHERE (type / number / date / sequence / mark) -> 5 static ARD parameters | done |
| D2 | No filter on the manifest port (as the RDF); port only in the report header and the LOVs | needs decision |
| D3 | `col = NVL(:p, col)` filters drop rows whose column is NULL (letter number, title ...) - kept as the RDF | needs decision |
| D4 | Container LOV empty until manifest number + date are set (Forms raised FORM_TRIGGER_FAILURE) | done |
| D5 | User check on the page port, else the user port P_CURR_PORT_CD (as SPSS9201 D5) | to confirm |
| D6 | CNTNR_MRK / CNTNR_SEQ_CNTNR_MRK upper case (p_attribute_03 UPPER); mark filter LIKE '%mark%' | done |
| D7 | Report columns: رقم الحاوية، نوع الحاوية، نوع الإرسالية، الوكيل، الوزن الفعلي (ACTL_TARE_WT)، وزن البضاعة; groups per manifest + container, then per letter | to confirm |
| D8 | Screen (CHECK_VAL) and printer (PRINT_CHECK_VAL) -> one PDF button | done |
| - | Buttons P_LOV_PORT, SUPP_PORT_CD_LOV, P_LOV_SUPP_TITLES, BUT1, MFST_LOV_BUT, CNTNR_SEQ_LOV_BUT = Popup LOV buttons; TOOLBAR = page 0 | done |
