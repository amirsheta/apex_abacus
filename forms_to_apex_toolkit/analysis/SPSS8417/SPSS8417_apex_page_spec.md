# SPSS8417 – APEX page spec (2026-12-13)

Form: SPSS8417.fmb (تقرير إحصائي عن البوالص المفتحات بالجمرك) – report parameter form of SPSS8415_MOSTAFA3.REP (not in the repository).
Page 8417 (application 203530), generator `scripts/gen_apex_spss8417.py` (clone of gen_apex_spss8416.py + agent Popup LOV of 8415).

## Layout
- Hero: P8417_HERO_TITLE, P8417_P_CURR_PORT_NAME, P8417_REPORT_NO.
- CALLING_PARAMETERS: P_PORT_CD (Popup LOV LOV_SD_PORTS, head office only) + P_PORT_NAME, START_DT / END_DT (Hijri, required),
  SHIP_AGENT_NBR (Popup LOV LOV_SHPG_AGNTS, optional, Additional Output AGNT_ARBC_NAME) + SHMNT_AGNT_NAME.
- Page 0: PRINT / CLEAR / BACK. REPORT_PRINT → SPSS8417.PRINT_CHECK_VAL → ardpdf link of SPSS8417_ARD (7 params).

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | report SPSS8415_MOSTAFA3.REP, missing from forms/SPSS/reports | SPSS8417_ARD built from the CHECK_VAL count query: one line per agent, counts by status group (0/1/2, 4, 21/22/24) + total | **needs decision** (the RDF is needed) |
| D2 | CHECK_VAL (SCREEN) and PRINT_CHECK_VAL (PRINTER) | one PRINT, member PRINT_CHECK_VAL | as the report standard |
| D3 | CHECK_VAL counts with P_CURR_PORT_CD even at head office (99 → no rows); PRINT_CHECK_VAL uses P_PORT_CD and START_DT twice | NVL(P_PORT_CD, user port), port required at head office, period START..END | as 8415 / 8416 D4 |
| D4 | `BL_UNLD_DT BETWEEN START_DT AND END_DT` (a time part drops the last day) | `TRUNC(BL_UNLD_DT) BETWEEN` | SUGGESTION |
| D5 | wrong agent number → message + LOV form | Popup LOV, check «رقم الوكيل خاطئ» | rule 3j |
| D6 | P_STA_CD1 = TRAN_SELECT (never set), P_ADD_WHERE (always empty) | not sent | – |
| D7 | P_MODULE_ID 2816 shared with 8140/8411/8412/8415/8416 | kept | **needs decision** |
