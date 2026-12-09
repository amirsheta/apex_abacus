# SPSS8260 - APEX page spec (report screen)

Form SPSS8260.fmb (report parameter form of SPSS8260.rdf: delivery orders of one shipping agent issued in a period).
Page 8260 (SPSS8260), page group SPSS, model gen_apex_spss8250.py (+ period items of 8198). Package SPSS8260 001,
report SPSS8260_ARD 001, LOV_APX unchanged, no new shared LOV (reuses LOV_SD_PORTS, LOV_SHPG_AGNTS).

## Layout
| Region | Content |
|---|---|
| TITLE (hero) | &P8260_HERO_TITLE., user port name, report number; hidden P8260_REPORT / MODULE_ID / REPORT_NO / REPORT_URL |
| CALLING_PARAMETERS | P_PORT_CD (Popup LOV_SD_PORTS → P_PORT_NAME), P_SHPG_AGNT_NBR (Popup LOV_SHPG_AGNTS → SHMNT_AGNT_NAME), START_DT / END_DT (Hijri text) |

Processes: P0_PAGE_PK CHECK, PARAMETERS, WHEN-NEW-FORM-INSTANCE, HEADER TITLE. DAs: START_DT change → SPSS8260.START_DT_WHEN_VALIDATE_ITEM
(check + empty END_DT := START_DT); END_DT change → Hijri check; REPORT_PRINT (page 0) → SPSS8260.PRINT_CHECK_VAL → open the ardpdf link.

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F4/F5 → CHECK_VAL; PRINT_CHECK_VAL (printer) never called | PRINT = CHECK_VAL |
| D2 | P_PORT_CD empty → user port; port items hidden when user port <> 99 | starts with the user port, optional, always visible (as 8250) |
| D3 | period compared TO_CHAR(...,'RRRR-MM-MI') (year-month-minute) in form and RDF | kept 'YYYY-MM-MI' as the source |
| D4 | :PARAMETER.P_SHPG_AGNT_NBR (caller) fills and locks the agent | not converted: agent always typed / chosen |
| D5 | report header fields F_START_DT / F_END_DT, CF_SHPG_AGNT_NAME | one subtitle line in the ARD |
| D6 | RDF has no row number column | ARD adds م; total = CS_CG$G_MAS_G |
| D7 | ORDER BY SDO.DO_ISS_DT | + SDO.DO_NBR (stable order) |
