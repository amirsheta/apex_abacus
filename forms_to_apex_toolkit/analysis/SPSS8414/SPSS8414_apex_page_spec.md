# SPSS8414 - APEX page spec (report screen)

Form SPSS8414.fmb (تقرير البوالص المتروكة و المسددة بطريقة محددة خلال فترة, SC_SYSTEM_OBJECTS 2533) -> page 8414,
generator `scripts/gen_apex_spss8414.py` (clone of gen_apex_spss8190.py), package `plsql/SPSS8414` 001, report
`SPSS8414_ARD` 001 (`scripts/gen_ard_spss_reports.py`). No search page, no DML, no new LOV (reuses LOV_SD_PORTS);
LOV_APX / FORMS_APX unchanged.

## Layout
| Region | Items |
|---|---|
| Hero (TITLE) | P8414_REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL (hidden) |
| CALLING_PARAMETERS | P_ACTN_CD (static list 4/5/6/14/12/11, default 4, required), P_PORT_CD (Popup LOV LOV_SD_PORTS) + P_PORT_NAME (Additional Output; hidden outside head office), START_DT, END_DT (Hijri, required) |

DAs: PORT HIDE (page load, server condition), P_PORT_CD validation, START_DT / END_DT Hijri check, REPORT_PRINT (FOS SPSS8414.PRINT_CHECK_VAL -> window.open).
Report SPSS8414_ARD parameters: 1 port (empty = all), 2 action, 3/4 Gregorian period 'YYYY-MM-DD', 5/6 Hijri period 'YYYY-MM-MI', 7 module name, 8 report no.
Groups: CG$G_G1 manifest (label block) > CG$G_G2 BLs table; CS_BL_CNT at the end.

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F5 CHECK_VAL (SCREEN), KEY-F4 PRINT_CHECK_VAL (PRINTER), KEY-PRINT = NULL; same code | one PRINT |
| D2 | action 11: UNION branch `BL_STA_CD IN (11,26) AND BL_STA_CD = 3` never true, RDF has no branch | kept: always 'لا يوجد سجلات تحقق المطلوب' (needs decision) |
| D3 | head office, empty port: count = every port, RDF `SBA.PORT_CD = :P_CURR_PORT_CD` = no rows | report = every port too (to confirm) |
| D4 | count on VSSL_BLS x SEA_BL_ACTNS only; RDF inner-joins VSSL_MFSTS / SHIPS / SHPG_AGNTS / FORIEGN_PORTS / COUNTRIES | count = RDF FROM/WHERE (as 8412 decision) |
| D5 | `ACTN_DT BETWEEN G_DATE AND G_DATE2` (midnight): actions later on the end day excluded | kept as source (needs decision: TRUNC / end + 1) |
| D6 | PU V_MFST_TYPE populates a non-existing item, never called; RDF P_MFST_NBR / CG$P_P_ACTN_CD unused | not converted |
| D7 | WHEN-NEW-FORM-INSTANCE SELECT INTO port name raises on unknown user port | empty name |
| D8 | XML P_MODULE_NAME 'تقرير بوالص تخص وكيل الشحن / مالك على رحلة' (copied from another form) | default title from SC_SYSTEM_OBJECTS 2533 |

## Trace
WHEN-NEW-FORM-INSTANCE + WHEN-CREATE-RECORD -> process WHEN-NEW-FORM-INSTANCE + DA PORT HIDE; P_PORT_CD KEY-LISTVAL /
P_LOV_PORT -> Popup LOV; P_PORT_CD WHEN-VALIDATE-ITEM -> P_PORT_CD_VALIDATION; START_DT / END_DT WHEN-VALIDATE-ITEM ->
FORMS_APX.HIJRI_DATE_ERROR; CHECK_VAL / PRINT_CHECK_VAL -> PRINT_CHECK_VAL; SPSS8414.rdf -> SPSS8414_ARD (V_TIT,
CS_BL_CNT, V_PORT_NAME_SEC1FormatTrigger).
