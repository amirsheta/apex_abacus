# SPSS8801 - APEX page spec (report page 8801)

Form SPSS8801.fmb = parameter form of SPSS8801.rdf (declarations with a sea delivery order of a period and their
container marks). Generator `scripts/gen_apex_spss8801.py` (clone of gen_apex_spss8690.py), package `plsql/SPSS8801`
001, ARD `SPSS8801_ARD` (entry SPSS8801 in `scripts/gen_ard_spss_reports.py`, 9 params). LOV_APX 051
(LOV_DECLARATION_STATUSES, LOV_DECLARATION_GROUPS; previous version rollback/LOV_APX/v050).

## Layout
- Hero: P8801_HERO_TITLE, P8801_P_CURR_PORT_NAME, P8801_REPORT_NO.
- Region CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS, head office only) + P_PORT_NAME; P_DCLTN_STA_CD (Popup LOV
  SPSS8801_DECLARATION_STATUSES) + P_DCLTN_STA_DESC; START_DT / END_DT (Hijri, required); P_GRP_ID (Popup LOV
  SPSS8801_DECLARATION_GROUPS) + P_GRP_DESC; P_LIC_TYPE (Select List SPSS8801_LICENSE_TYPES = REFERENCE_CODES LICENSE TYPE)
  + P_LIC_NBR (shown only with a licence type).
- Buttons P_LOV_PORT / LOV_DCLTN_STA_CD / P_GRP_LOV = the Popup LOVs; TOOLBAR ITEM303-307 = page 0 PRINT / CLEAR / BACK.
- TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE = f345 hero / header (P0_MODULE_NAME); labels without tatweel / colon.

## Deviations
| D | Forms | APEX |
|---|-------|------|
| D1 | KEY-F5 CHECK_VAL (dates required, NVL filters, inner joins when status <> 5) and KEY-F4 PRINT_CHECK_VAL (dates optional, OR NULL, licence pair, outer joins) differ | one PRINT = CHECK_VAL (rule IMPR3100) |
| D2 | LOV_GROUP_ID called without P_USER_ID / P_USR_TYPE: its WHERE gives no row | LOV filters on SSO_APP_USER / V_USR_TYPE (role DCLN_R69, manager / deputy / shift) - needs decision |
| D3 | port chosen (head office) but neither count nor RDF filters DCLTN.PORT_CD; port only names the report | kept, port optional (needs decision) |
| D4 | P_DCLTN_STA_CD.WHEN-VALIDATE-ITEM = copy of the port trigger (port name from P_PORT_CD) | not converted; description = Additional Output |
| D5 | XML P_MODULE_NAME = SPSS8220 text (بوالص تخص وكيل الشحن / مالك على رحلة) | title 'تقرير البيانات الجمركية وحاوياتها' (needs decision) |
| D6 | whereord SQL text | binds in the ARD, two branches by v_inner (status <> 5 / empty or 5) |
| D7 | RDF ORDER BY DCLTN_DT DESC; Reports groups per declaration | ORDER BY date DESC, ISN, mark; container marks joined in one cell |
| D8 | NVL(:item, column) filters drop rows with a NULL GROUP_ID / LIC_TYPE / LIC_NBR even without a filter; END_DT day included only at 00:00 | kept as Forms (needs decision) |
