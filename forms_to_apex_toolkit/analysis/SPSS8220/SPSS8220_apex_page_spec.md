# SPSS8220 - APEX page spec (report screen)

Form SPSS8220 (تقرير بوالص وكيل شحن أو مالك محدد على رحلة نقل, SC_SYSTEM_OBJECTS 2522, menu 2264) -> page 8220,
report SPSS8220.rdf -> SPSS8220_ARD. Model: gen_apex_spss8140.py. Generator: scripts/gen_apex_spss8220.py.

## Layout
| Region | Items |
|---|---|
| TITLE (hero) | P8220_HERO_TITLE, P8220_P_CURR_PORT_NAME, P8220_REPORT_NO, hidden P8220_REPORT / MODULE_ID / REPORT_URL |
| CALLING_PARAMETERS | P_PORT_CD (Popup LOV_SD_PORTS -> P_PORT_NAME), START_DT, END_DT, VYG_NBR (Popup SPSS8220_TRANSFER_VOYAGES -> VYG_DT), OWNER_NAME, SHIP_AGENT_NBR (Popup LOV_SHPG_AGNTS -> SHMNT_AGNT_NAME, read-only when :P_SHPG_AGNT_NBR) |

Page 0: PRINT (REPORT_PRINT custom event), CLEAR, BACK. Package SPSS8220 001. LOV_APX 041.

## Deviations
| # | Forms | APEX |
|---|---|---|
| D1 | KEY-F4/F5 -> CHECK_VAL; PU PRINT_CHECK_VAL (DESTYPE PRINTER) never called | PRINT = CHECK_VAL |
| D2 | P_PORT_CD empty on open; CHECK_VAL falls back to P_CURR_PORT_CD but sends :P_PORT_CD (empty = report shows every source port) | starts with the user port; empty -> user port sent |
| D3 | count ignores the source port; report hides voyages of other ports (format trigger) | count filters the source port too |
| D4 | voyage LOV form called without P_SRC_PORT (LOV form falls back to port 30) | voyages of the chosen source port, every destination (LOV_APX 041) |
| D5 | OWNER_NAME WHEN-VALIDATE opens REP_LOV_BL_OWNERS on '%name%' | free text, LIKE '%name%' (as SPSS8140) |
| D6 | RDF ORDER BY VYG_DT2 only; date/port filter in format trigger R_CG$G_G2 | ARD: filter in WHERE, ORDER BY adds group keys |
| D7 | P_OWNER_NAME = '%%' when no owner: LIKE excludes BLs without owner in the report, the count includes them | kept as Forms |
