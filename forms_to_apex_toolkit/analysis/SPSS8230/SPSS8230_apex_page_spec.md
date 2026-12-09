# SPSS8230 - APEX page spec (report screen)

Form SPSS8230 (تقرير الحاويات الموجودة على رحلة نقل, P_MODULE_ID 2816) -> page 8230; REPORT_TYPE 1 = SPSS8230.rdf ->
SPSS8230_ARD (detailed), REPORT_TYPE 2 = SPSS8280.rdf -> SPSS8280_ARD (summary). Model: gen_apex_spss8220.py.
Generator: scripts/gen_apex_spss8230.py. ARD: scripts/gen_ard_spss_reports.py entries SPSS8230 / SPSS8280.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8230_HERO_TITLE, P8230_P_CURR_PORT_NAME, P8230_REPORT_NO, hidden P8230_REPORT / MODULE_ID / REPORT_URL |
| CALLING_PARAMETERS | P_PORT_CD (Popup LOV_SD_PORTS -> P_PORT_NAME), START_DT, END_DT, VYG_NBR (Popup SPSS8230_TRANSFER_VOYAGES -> VYG_DT), SHIP_AGENT_NBR (Popup LOV_SHPG_AGNTS -> SHMNT_AGNT_NAME), P_CNTNR_TYPE_CD (radio 1/2/0), REPORT_TYPE (radio 1/2), P_SHPMT_TYPE_CD (Select List LOV_CNTNR_SHPMT_TYPE) |

Page 0: PRINT (REPORT_PRINT custom event), CLEAR, BACK. Package SPSS8230 001. LOV_APX unchanged (041). New shared LOV:
SPSS8230_TRANSFER_VOYAGES. Reused: LOV_SD_PORTS, LOV_SHPG_AGNTS, LOV_CNTNR_SHPMT_TYPE.

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F4/F5 -> CHECK_VAL; PU PRINT_CHECK_VAL (DESTYPE PRINTER) never called | PRINT = CHECK_VAL |
| D2 | P_PORT_CD empty on open; CHECK_VAL falls back to :PARAMETER.P_CURR_PORT_CD2 | starts with the user port; empty -> user port |
| D3 | P_CNTNR_TYPE_CD radio 'الجميع' = NULL (initial) | value 0 (default), sent as NULL |
| D4 | REPORT_TYPE checked after the count | same order |
| D5 | VYG_NBR WHEN-VALIDATE: COUNT of the number, 0 -> 'لا يوجد رحلة نقل بهذا الرقم', >1 -> list, 1 -> VYG_DT | Popup LOV, no manual entry; only 'not with the period' kept |
| D6 | SPSS8280.rdf filters the agent on VC.SHPG_AGNT_NBR; count + SPSS8230.rdf on VB.SHPG_AGNT_NBR | kept as each RDF |
| D7 | SPSS8230.rdf inner joins COUNTRIES / FORIEGN_PORTS (BL without a known foreign port missing; the count includes it) | kept |
| D8 | SPSS8230.rdf joins VSSL_MFSTS through VB; BL header shows SHPMT_TYPE (BL) while the filter is CNTNR_SHPMT_TYPE (container) | kept |
| D9 | RDF order: SPSS8230 ORDER BY VYG_DT2 only, SPSS8280 none; &P_ADD_WHERE lexical | ARD: date filter in WHERE (FLAG_DT), ORDER BY adds the group keys |
| D10 | HIJDATE.TO_GREG(START_DT / END_DT) result unused | date check only (FORMS_APX.HIJRI_DATE_ERROR) |
