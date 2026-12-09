# SPSS8190 - APEX page spec (2026-12-09)

Form SPSS8190.fmb = parameter form of SPSS8190.rdf (تقرير المانفيستات المسجلة; module title تقرير مانفيست عن فترة زمنية),
module 1143. Page 8190 (report page, standard 13-b): hero + static region CALLING_PARAMETERS; page 0 shows PRINT / CLEAR / BACK.
Generator scripts/gen_apex_spss8190.py (clone of 8170 without country / foreign port / manifest items); package
plsql/SPSS8190 001; report SPSS8190_ARD 001 (scripts/gen_ard_spss_reports.py, 5 params); LOV_APX / FORMS_APX unchanged.

## Layout (navigation order)
| Item | Type | Source |
|---|---|---|
| P8190_P_PORT_CD / P_PORT_NAME | Popup LOV LOV_SD_PORTS + output, head office only | P_PORT_CD, P_LOV_PORT |
| P8190_MFST_TYPE | Select List LOV_MFST_TYPES, default 1, empty = all | MFST_TYPE (PU MNFST_TYPE) |
| P8190_START_DT / START_DT_G | Hijri text item (required) + Gregorian shown | START_DT, START_DT_G |
| P8190_END_DT / END_DT_G | Hijri text item (required) + Gregorian shown | END_DT, END_DT_G |

## Report (SPSS8190_ARD)
Q_1 as the RDF (VSSL_MFSTS x MFST_FRAMES x SHIPS x SHPG_AGNTS x2, MSG_HDRS (+) SEACRR), period BETWEEN + NVL type.
Manifest row: مسلسل (CUONTER), رقم، التاريخ، الباخرة، الرحلة، الوصول، التفريغ، النوع، الحالة، الوكيل الملاحي، رسالة المطابقة;
nested agent table: رمز / اسم وكيل الشحن، بوالص (إجمالي / زيادة / نقص / مسجلة CF_ACTL_BLS)، حاويات (إجمالي / مسجلة CF_ACTL_CNTNRS).
Title B_31 fixed + CF_TITLE [type]; period line Hijri + الموافق Gregorian (HIJDATE_DB.TO_GREG). Landscape.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (screen, period + type) / KEY-PRINT,F4 PRINT_CHECK_VAL (printer: START_DT required 1/90, count without MFST_FRAMES and type, P_MFST_TYPE not sent) | one PRINT = CHECK_VAL count + START_DT check (DISPLAY_ARABIC_ERROR 1/90) | needs decision |
| D2 | END_DT empty -> BETWEEN gives no rows -> «لا يوجد سجلات» | END_DT required (REQUIRED_VALIDATION) | to confirm |
| D3 | RDF / count have no port filter; port only for header | kept as RDF (every port's manifests) | needs decision |
| D4 | Gregorian items START_DT_G / END_DT_G editable (TO_HIJRI back) with calendars | Gregorian shown only (FOS GREGORIAN_DATE_TEXT) | to confirm |
| D5 | RDF formulas MFST_STATUS / MFST_TYPE_MEAN SELECT INTO (missing code = report error) | scalar subquery, empty cell | minor |
| D6 | RDF headings «رقم الطريق» (manifest number), «تاريخ التفريع» | kept verbatim | to confirm |
| D7 | MSG_HDRS outer join: a manifest with 2+ SEACRR messages prints twice | kept as RDF | to confirm |
| D8 | P_MODULE_NAME sent by the form, not printed by the RDF | not a report parameter; fixed title B_31 | minor |
