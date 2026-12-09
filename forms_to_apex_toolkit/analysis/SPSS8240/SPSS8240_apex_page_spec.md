# SPSS8240 — APEX page spec (report page 8240)

Form SPSS8240.fmb → page 8240 (report parameters) + report SPSS8240.rdf → SPSS8240_ARD. Clone of SPSS8230 (generator
`scripts/gen_apex_spss8240.py`, package `plsql/SPSS8240/spss8240_*.sql` 001, ARD entry in `scripts/gen_ard_spss_reports.py`).

## Layout
- Hero (P8240_HERO_TITLE, P8240_P_CURR_PORT_NAME, P8240_REPORT_NO); page 0 buttons PRINT / CLEAR / BACK (P8240_REPORT).
- CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS → P_PORT_NAME), START_DT / END_DT (Hijri), VYG_NBR (Number
  Field), VYG_DT (Hijri text), SHIP_AGENT_NBR (Popup LOV LOV_SHPG_AGNTS → SHMNT_AGNT_NAME).
- PRINT → DA REPORT_PRINT → SPSS8240.PRINT_CHECK_VAL → ardpdf link of SPSS8240_ARD (10 parameters), new tab.

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F4/F5 = CHECK_VAL (screen); PRINT_CHECK_VAL (printer) never called | PRINT follows CHECK_VAL |
| D2 | P_PORT_CD starts empty → P_CURR_PORT_CD2 | starts with the user port, required |
| D3 | VYG_NBR / VYG_DT typed, no LOV | kept typed (Number Field + Hijri text) |
| D4 | «الفترة والرحلة معا» only in VYG_NBR WHEN-VALIDATE-ITEM | also re-checked in PRINT_CHECK_VAL |
| D5 | V_TITFormula returns nothing without START_DT | returns NULL |
| D6 | detail join COUNTRIES / FORIEGN_PORTS (inner) while the count has none | kept as the RDF |
| D7 | RDF ORDER BY VYG_DT2 only | ordered by the group keys (breaks) |
