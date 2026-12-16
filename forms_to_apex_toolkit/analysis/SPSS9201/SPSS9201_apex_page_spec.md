# SPSS9201 - APEX page spec (report page 9201)

Form SPSS9201.fmb = parameter form of SPSS9201.rdf (تقرير مختصر عن البوالص المفتحات بالجمرك). Report page standard
13-b / 13-c: page 9201 (hero + CALLING_PARAMETERS), page 0 PRINT / CLEAR / BACK, PRINT -> SPSS9201.PRINT_CHECK_VAL ->
SPSS9201_ARD link. Generator scripts/gen_apex_spss9201.py (clone of gen_apex_spss8953.py). Package SPSS9201 001,
SPSS9201_ARD 001 (gen_ard_spss_reports.py). LOV_APX unchanged (058).

## Layout (CALLING_PARAMETERS, rows of 12)
| row | items |
|---|---|
| 1 | P_PORT_CD (Popup LOV_SD_PORTS, 3) + P_PORT_NAME (9) - hidden outside head office |
| 2 | START_DT (3) + END_DT (3) Hijri |
| 3 | SUP_PORT_CD (Popup LOV_SD_PORTS, 3) + SUP_PORT_NAME (9) |
| 4 | SUPP_TITLE_CD (Popup SPSS9201_SUPP_TITLES, 3) + SUPP_TITLE_NM (9) |
| 5 | LETTER_NBR (3) + LETTER_DT Hijri (3) |
| 6 | USER_ID (Popup SPSS9201_USERS, 3) + USR_USR_ANAME (9) |
| 7 | MFST_TYPE (Select LOV_MFST_TYPES, default 1) + MFST_NBR (Popup SPSS9201_MANIFEST_NUMBERS) + MFST_DT Hijri |

Buttons P_LOV_PORT, SUPP_PORT_CD_LOV, P_LOV_SUPP_TITLES, BUT1, MFST_LOV_BUT = the Popup LOV buttons; TOOLBAR items
303-307 = page 0 PRINT / CLEAR / BACK (standard 13-b). Label differences in forms_parity = tatweel only.

## Deviations
| D | Forms | APEX | status |
|---|---|---|---|
| D1 | P_ADD_WHERE lexical text (MFST_TYPE / NBR / DT) | three ARD parameters, static SQL | done (safer) |
| D2 | RDF and CHECK_VAL have no manifest-port filter; P_PORT_CD only feeds the user / manifest LOVs and the report header | kept as the original: every port's journal rows | needs decision |
| D3 | MFST_NBR.WHEN-VALIDATE-ITEM: several manifests -> LOV form | Popup LOV without manual entry; validation keeps only DispArbMsg(18,710) | done |
| D4 | MFST_DT typed by hand or from the LOV | enterable Hijri Text Field + Additional Output | to confirm |
| D5 | USER_ID validated on SC_USERS of :P_PORT_CD (empty at head office = error) | port item, else P_CURR_PORT_CD | to confirm |
| D6 | `col = NVL(:p, col)` filters drop rows whose column is NULL (SUPP_LETR_NO, SUPP_LETR_DT ...) | kept verbatim | needs decision |
| D7 | RDF groups sorted by break columns | rows in the query ORDER BY (MFST_DT DESC ...); a break per change | to confirm |
| D8 | KEY-PRINT (PRINTER) vs KEY-F4/F5 (SCREEN) | one PRINT -> PDF in a new tab | standard 13-b |
