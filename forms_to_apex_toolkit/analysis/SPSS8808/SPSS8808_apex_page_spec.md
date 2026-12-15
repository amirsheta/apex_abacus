# SPSS8808 - APEX page spec (report page 8808)

Form SPSS8808.fmb = parameter form of SPSS8808.rdf (daily statistics: manifests / containers / general cargo weight /
total weight for import, export, transshipment import, transshipment export). Generator `scripts/gen_apex_spss8808.py`
(clone of gen_apex_spss8660.py), package `plsql/SPSS8808` 001, ARD `SPSS8808_ARD` (entry SPSS8808 in
`scripts/gen_ard_spss_reports.py`). LOV_APX unchanged (052).

## Layout
- Hero: P8808_HERO_TITLE, P8808_P_CURR_PORT_NAME, P8808_REPORT_NO.
- Region CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS = REP_LOV_SD_PORTS / button P_LOV_PORT, name = Additional
  Output, head office only, optional) + P_PORT_NAME; START_DT / END_DT (Hijri, required by PRINT_CHECK_VAL).
- Page 0: PRINT / CLEAR / BACK (TOOLBAR ITEM303..307); REPORT_PRINT -> SPSS8808.PRINT_CHECK_VAL -> ardpdf link.
- Parity: TITLE.SCREEN_NAME / SYSTEM_DATE / SYSTEM_G_DATE = f345 hero + footer; labels without tatweel / colon.

## Deviations
| D | Forms / RDF | APEX |
|---|-------------|------|
| D1 | KEY-F4 PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN), same code, no count (V_COUNT := 1) | one PRINT_CHECK_VAL, PDF in a new tab, no count |
| D2 | P_CURR_PORT_CD sent but the RDF has no port filter (all ports); port name in the margin only | same: all ports, port name in the header; head office empty port -> 99 (needs decision: filter by port?) |
| D3 | each RDF query = day list t1 (ADD_HIJ_DAYS) outer-joined to t2 grouped by the date WITH time -> a day with 2 times gives 2 rows | ARD: one row per day, t2 values summed per day |
| D4 | period ARRVL_DT / DPTR_DT BETWEEN START_DT AND END_DT (END_DT 00:00) | kept as the RDF (needs decision: whole last day?) |
| D5 | Q_MFST_COUNT_TYPE5 filters ARRVL_DT but groups by DPTR_DT; TYPE4 manifests = MFST_TYPE 4 but TYPE4 weights / containers = MFST_TYPE 1 storage 3/5 | kept as the RDF (needs decision) |
| D6 | XML P_MODULE_NAME = SPSS8220 text (بوالص وكيل الشحن / مالك على رحلة) | title 'إحصائية يومية بالمانيفستات والحاويات والأوزان' (needs decision) |
| D7 | R_1..R_16 FormatTrigger hide day 30 of a 29-day month; CS_* sum every row | day hidden; totals = shown rows (a hidden day has no data) |
