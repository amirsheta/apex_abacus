# SPSS9202 - APEX page spec (report screen, standard 13-b / 13-c)

Form SPSS9202.fmb = report parameter form of SPSS9202.rdf (تقرير مختصر عن البوالص المفتحات بالجمرك).
Page 9202 (hero + CALLING_PARAMETERS), page 0 PRINT / CLEAR / BACK. Generator scripts/gen_apex_spss9202.py
(clone of 9201). Package SPSS9202 001, report SPSS9202_ARD 001 (4 params). LOV_APX unchanged (058).

| Forms item | APEX |
|---|---|
| P_PORT_CD + P_LOV_PORT + P_PORT_NAME | P9202_P_PORT_CD Popup LOV LOV_SD_PORTS + P9202_P_PORT_NAME (hidden outside head office) |
| TITLE.D_DCLTN_NBR | P9202_D_DCLTN_NBR Number Field, not sent (D3) |
| START_DT (" تــاريــخ البيان") | P9202_START_DT Hijri text, report SUPP_LETR_DT >= START_DT (D2) |
| ITEM303/304 print/show | page 0 REPORT_PRINT -> SPSS9202.PRINT_CHECK_VAL |
| ITEM305 clear / ITEM307 exit / ITEM306 list | page 0 CLEAR / BACK / Popup LOV button |

| D | Decision |
|---|---|
| D1 | Form code = SPSS9201 copy naming items not on the canvas; MFST_TYPE NULL in Forms gave no rows / bad P_ADD_WHERE. Dropped: all manifest types. NEEDS DECISION |
| D2 | START_DT labelled "تاريخ البيان" but the RDF compares the letter date SUPP_LETR_DT. Kept as the RDF. TO CONFIRM |
| D3 | D_DCLTN_NBR read by nothing (no trigger, not in Run_Product, no RDF param). Item shown, unused. NEEDS DECISION |
| D4 | No manifest-port filter (as RDF); P_CURR_PORT_CD only names the port in the header (as 9201 D2) |
| D5 | Q_1 owner changes (BL_OWNERS_JN) = cursor after each BL group, only when it has rows |
| D6 | CHECK_VAL / PRINT_CHECK_VAL one PDF button |
