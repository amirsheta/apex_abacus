# SPSS8250 - APEX page spec (report screen)

Form SPSS8250.fmb (report parameter form of SPSS8250.rdf: letter of one sea delivery order transferred to the dry port).
Page 8250 (SPSS8250), page group SPSS, model gen_apex_spss8240.py. Package SPSS8250 001, report SPSS8250_ARD 001,
LOV_APX 042 (LOV_SEA_DELIVERY_ORDERS), new shared LOV SPSS8250_DELIVERY_ORDERS.

## Layout
| Region | Content |
|---|---|
| TITLE (hero) | &P8250_HERO_TITLE., user port name, report number; hidden P8250_REPORT / MODULE_ID / REPORT_NO / REPORT_URL |
| CALLING_PARAMETERS | P_PORT_CD (Popup LOV_SD_PORTS → P_PORT_NAME), SHIP_AGENT_NBR (Popup LOV_SHPG_AGNTS → SHMNT_AGNT_NAME), DO_NBR (Popup SPSS8250_DELIVERY_ORDERS, cascade port + agent → DO_ISS_DT) |

Processes: P0_PAGE_PK CHECK, PARAMETERS, WHEN-NEW-FORM-INSTANCE, HEADER TITLE. DAs: P_PORT_CD / SHIP_AGENT_NBR change
clear DO_ISS_DT; REPORT_PRINT (page 0) → SPSS8250.PRINT_CHECK_VAL → open the ardpdf link.

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F4/F5 → CHECK_VAL; PRINT_CHECK_VAL (printer) never called | PRINT = CHECK_VAL |
| D2 | P_PORT_CD empty → user port | starts with the user port, optional (empty = user port in package and LOV) |
| D3 | report compares SDO.DO_ISS_DT = :P_DO_ISS_DT (whole DATE) | compared by 'YYYY-MM-MI' text, page sends Hijri text without time |
| D4 | pre-printed letter: RDF has fields only, no labels | ARD writes Arabic labels beside each field |
| D5 | DO_ISS_DT typeable Datetime item | readonly, filled only by the DO Popup LOV (Additional Output) |
| D6 | CHECK_VAL with empty port ignored DO_ISS_DT in the count and MESSAGE('RSR') | count always uses the date; debug message dropped |
| D7 | P_MODULE_NAME default in the form = 'تقرير الحاويات الموجودة على رحلة نقل' (copy of 8230) | title from SC_SYSTEM_OBJECTS (MODULE NAME process); generator default 'خطاب إذن التسليم المحول للميناء الجاف' |
| D8 | V_FORGIEN (master frame) reads detail columns CTRY_CD / FRGN_PORT_CD | taken from the first row of the letter |
