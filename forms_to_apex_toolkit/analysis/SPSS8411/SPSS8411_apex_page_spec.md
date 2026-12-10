# SPSS8411 — APEX page spec (report screen)

Form: SPSS8411.fmb — «تقرير بوالص تخص وكيل الشحن / مالك على رحلة» (P_MODULE_ID 2816 in the XML), report SPSS8411.rdf.
Generator: `scripts/gen_apex_spss8411.py` (clone of gen_apex_spss8150.py + agent Popup LOV of 8140). Package SPSS8411 001,
ARD SPSS8411_ARD (entry in `scripts/gen_ard_spss_reports.py`). LOV_APX unchanged.

## 2. Page
Page 8411 `SPSS8411`, hero + static region CALLING_PARAMETERS; page 0: PRINT / CLEAR / BACK (P8411_REPORT). No search page, no DML.

## 3. Items (navigation order)
| Item | Type | Source |
|---|---|---|
| P8411_P_PORT_CD | Popup LOV LOV_SD_PORTS, output PORT_NAME → P8411_P_PORT_NAME; hidden outside head office (DA PORT HIDE) | P_PORT_CD + P_LOV_PORT |
| P8411_P_PORT_NAME | readonly text (output) | P_PORT_NAME |
| P8411_P_STA_CD | Select List STATIC2 مفتحات 1 / متروكات 2 / مفتحات ومتروكات 3, default 1, required | P_STA_CD |
| P8411_OWNER_NAME | Text 100 | OWNER_NAME |
| P8411_P_SHPG_AGNT_NBR | Popup LOV LOV_SHPG_AGNTS, output AGNT_ARBC_NAME → P8411_SHMNT_AGNT_NAME | P_SHPG_AGNT_NBR + LOV_SPMT_AGNT |
| P8411_SHMNT_AGNT_NAME | readonly text (output) | SHMNT_AGNT_NAME |
Hidden: REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, REPORT_URL.

## 8. Processes / DAs
Before Header: P0_PAGE_PK CHECK, PARAMETERS, WHEN-NEW-FORM-INSTANCE, HEADER TITLE (rewritten by the build).
DAs: PORT HIDE, P_PORT_CD WHEN-VALIDATE-ITEM, REPORT_PRINT (FOS SPSS8411.PRINT_CHECK_VAL → window.open).
ARD parameters: 1 P_CURR_PORT_CD, 2 P_STA_CD, 3 P_OWNER_NAME, 4 P_SHPG_AGNT_NBR, 5 P_MODULE_NAME, 6 P_REPORT_NO.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4/F5 → CHECK_VAL (SCREEN); PRINT_CHECK_VAL (PRINTER) unused, same logic | one PRINT → PRINT_CHECK_VAL | as standard |
| D2 | Count + RDF also have fixed `VB.BL_STA_CD IN (0,1)` and `VB.MFST_TYPE = 1`: «متروكات» (2) never returns rows, 3 = 1 | kept literally, SUGGESTION comment | **needs decision** |
| D3 | `BO.OWNER_NAME LIKE :OWNER_NAME` without `%` = exact name unless user types % | kept | **needs decision** |
| D4 | Head office with empty port: Forms counted with 99 → no rows | port required at head office ('يجب اختيار الجمرك') | as SPSS8150 |
| D5 | LOV form LOV_SHPG_AGNTS with type 9 / status 2 | shared LOV_SHPG_AGNTS (no type/status filter, as SPSS8140) | to confirm |
| D6 | RDF ORDER BY ITEM_SEQ only | port, manifest date/no, BL_SEQ, ITEM_SEQ (groups need it) | to confirm |
| D7 | Agent filter = manifest's shipping agent (VM.SHPG_AGNT_NBR), not the BL's agent | kept as RDF | to confirm |
| D8 | P_MODULE_ID 2816 = same as SPSS8140 in the XML; menu module from SC_SYSTEM_OBJECTS | build MODULE NAME process | to confirm |
