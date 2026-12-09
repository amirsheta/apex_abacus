# SPSS8120 - APEX page spec (2026-12-09)

Form SPSS8120.fmb = report parameter form of SPSS8120.rdf (inquire and print the manifests of one vessel). Module 1143.
Page 8120 in application 203530 (SPSS), report page standard 13-b / 13-c, model gen_apex_spss8110.py.

## Layout
- Hero: P8120_HERO_TITLE, P8120_P_CURR_PORT_NAME, P8120_REPORT_NO. Page 0: PRINT (REPORT_PRINT), CLEAR, BACK only.
- Region CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS, name output; head office only) / P_PORT_NAME,
  IMO_CD, SHIP_CD (Popup LOV SPSS8120_SHIPS on LOV_APX.LOV_SHIPS, outputs VSSL_ARBC_NAME / NTLY_CTRY_CD),
  L_CTRY_CRTY_ARBC_NAME (FOS), MFST_TYPE (Select List LOV_MFST_TYPES, empty = all), P_FROM / P_TO (Hijri).
- Package SPSS8120 001; report SPSS8120_ARD (scripts/gen_ard_spss_reports.py, 8 parameters).

## Deviations
| # | Forms | APEX | Status |
|---|-------|------|--------|
| D1 | CHECK_VALUE (F5, checks + count, sends P_IMO_CD) / PRINT_CHECK_VAL (F4/PRINT, no checks, no P_IMO_CD) | one PRINT_CHECK_VAL with the CHECK_VALUE checks + all parameters | confirm |
| D2 | DESNAME / WIN_API_DIALOG.SELECT_PRINTER | PDF in a new tab, browser prints | standard 13-b |
| D3 | LOV form LOV_SHIPS gets P_PORT_CD only | LOV_APX.LOV_SHIPS: ship_status = 1, ship type empty (P8120_SHIP_TYPE) = all | confirm |
| D4 | SHIP_CD typed or picked | pick from the Popup LOV (outputs need a picked row) | confirm |
| D5 | RDF margin: kingdom / ministry text + port name | IMPR ARD margin (logo, port name) as SPSS8809_ARD | standard |
| D6 | CF_1 / CF_TITLE: NO_DATA_FOUND stops the report | empty text | SUGGESTION |
| D7 | P_PORT_CD.POST-CHANGE: unknown port, no message | 'رمز الجمرك غير صحيح' | SUGGESTION |
| D8 | report order = break columns of G_PORT_CD then MFST_TYPE, MFST_NBR | ORDER BY SHIP_CD2, MFST_TYPE, ..., MFST_NBR | as RDF |
| D9 | outside head office the port = :PARAMETER.P_CURR_PORT_CD | P8120_P_PORT_CD set to it in Before Header (the ship LOV reads it) | technical |

## Trace
WHEN-NEW-FORM-INSTANCE -> process WHEN-NEW-FORM-INSTANCE; P_PORT_CD.POST-CHANGE -> DA + P_PORT_CD_VALIDATION;
SHIP_CD.WHEN-VALIDATE-ITEM / POST-CHANGE -> DA + SHIP_CD_WHEN_VALIDATE_ITEM; P_FROM / P_TO.WHEN-VALIDATE-ITEM -> DA
HIJRI_DATE_ERROR; CHECK_VALUE / PRINT_CHECK_VAL -> DA REPORT_PRINT + PRINT_CHECK_VAL + PRINT_SPSS8120_ARD;
POPULAT_LIST -> LOV_MFST_TYPES; CHECK_LIST_VAL1 -> LOV_SD_PORTS; CHECK_LIST_VAL -> SPSS8120_SHIPS;
KEY-F8 / window / PRE-FORM / LOAD_ZATCA_LOGOS -> f345 shell.
