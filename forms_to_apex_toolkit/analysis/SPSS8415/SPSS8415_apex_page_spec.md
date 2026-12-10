# SPSS8415 — APEX page spec (report screen)

Form: SPSS8415.fmb — report parameter form of SPSS8415.rdf (تقرير مختصر عن البوالص المفتحات بالجمرك: items of the BLs of
manifest type 1 unloaded in a Hijri period, by BL status, agent and discharge contractor, with delivery order /
declaration per item). P_MODULE_ID 2816 in the XML (same as 8140 / 8411 / 8412). Generator
`scripts/gen_apex_spss8415.py` (clone of gen_apex_spss8412.py + Hijri period of 8414 + agent Popup LOV of 8411).
Package SPSS8415 001, ARD SPSS8415_ARD (entry in `scripts/gen_ard_spss_reports.py`). LOV_APX 045 (new
LOV_ALL_PORT_CONTRACTORS); FORMS_APX unchanged.

## 2. Page
Page 8415 `SPSS8415`, hero + static region CALLING_PARAMETERS; page 0: PRINT / CLEAR / BACK (P8415_REPORT). No search page, no DML.

## 3. Items (navigation order)
| Item | Type | Source |
|---|---|---|
| P8415_P_PORT_CD | Popup LOV LOV_SD_PORTS, output PORT_NAME; hidden outside head office | P_PORT_CD + P_LOV_PORT |
| P8415_P_PORT_NAME | readonly text (output) | P_PORT_NAME |
| P8415_P_STA_CD | Select List STATIC2 1 / 4 / 5 / 6 / 2 / 3 (form order), default 1, required | P_STA_CD |
| P8415_START_DT / P8415_END_DT | Hijri text, required (CHECK_VAL), FORMS_APX.HIJRI_DATE_ERROR on change | START_DT / END_DT |
| P8415_P_MFST_NBR | Popup LOV SPSS8415_MANIFESTS (LOV_MANIFEST_NUMBERS, cascade port + type 1), output MFST_DT | P_MFST_NBR + LOV_MFST_NBR |
| P8415_P_MFST_DT | readonly text (output, Hijri) | P_MFST_DT |
| P8415_SHIP_AGENT_NBR | Popup LOV LOV_SHPG_AGNTS, output AGNT_ARBC_NAME | SHIP_AGENT_NBR + LOV_SPMT_AGNT |
| P8415_SHMNT_AGNT_NAME | readonly text (output) | SHMNT_AGNT_NAME |
| P8415_PORT_CNTRCTR_CD | Popup LOV SPSS8415_PORT_CONTRACTORS (LOV_ALL_PORT_CONTRACTORS), output PORT_CNTRCTR_ANAME | PORT_CNTRCTR_CD + P_LOV_PORT_CON |
| P8415_PORT_CNTRCTR_ANAME | readonly text (output) | PORT_CNTRCTR_ANAME |
Hidden: REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, P_MFST_TYPE (1), REPORT_URL.

## 8. Processes / DAs
Before Header: P0_PAGE_PK CHECK, PARAMETERS, WHEN-NEW-FORM-INSTANCE, HEADER TITLE (rewritten by the build).
DAs: PORT HIDE, P_PORT_CD WHEN-VALIDATE-ITEM (clears manifest), P_MFST_NBR CHANGE, START_DT / END_DT WHEN-VALIDATE-ITEM,
SHIP_AGENT_NBR / PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM (check only), REPORT_PRINT (FOS SPSS8415.PRINT_CHECK_VAL → window.open).
ARD parameters: 1 P_CURR_PORT_CD, 2 P_STA_CD, 3 START_DT, 4 END_DT, 5 P_MFST_NBR, 6 P_MFST_DT, 7 P_SHIP_AGENT_NBR,
8 P_PORT_CONTRACTORS, 9 P_MODULE_NAME, 10 P_REPORT_NO.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4/F5 → CHECK_VAL (SCREEN, sends P_PORT_CONTRACTORS); PRINT_CHECK_VAL (PRINTER) never called, does not send it | one PRINT → PRINT_CHECK_VAL with the contractor | as standard |
| D2 | Count: `STRG_LOC_CD NOT IN (3,5)`, no item / contractor join; RDF: `NOT IN (3,4,5)` + items + contractor | count follows the RDF (as SPSS8412 decision) | as 8412 |
| D3 | RDF branch 4: `SEA_DLVY_ORDERS.DCLTN_ISN NOT IN (...)` drops a DO without declaration → choice 5 never has rows | kept as RDF; count aligned → «لا يوجد سجلات» for 5 | **needs decision** |
| D4 | Head office with empty port: Forms counted with 99 → no rows | port required at head office | as 8412 |
| D5 | P_MFST_NBR typed or picked | Popup LOV only, optional | as rule 3j |
| D6 | Agent / contractor LOV buttons demand a port first at head office | lists do not depend on the port: no check | to confirm |
| D7 | Lexicals &P_STA_CD1 / &P_ADD_WHERE | P_STA_CD branches with binds in the ARD | as standard |
| D8 | CF_CG$G_DET_G / CF_PORT_CNTRCTR_NM per item, WHEN OTHERS → empty | same, inside the ARD loop | as RDF |
| D9 | RDF ORDER BY BL_SEQ22, VM_UNLD_DT, ITEM_SEQ2 with a manifest break group | manifest date / no, BL_SEQ, ITEM_SEQ | to confirm |
| D10 | Branch 4 joins DO items: an item with 2 DOs prints twice (and the formula then leaves DO cells empty) | kept | as RDF |
| D11 | P_MODULE_ID 2816 = same as 8140 / 8411 / 8412 | title from MODULE NAME process, default = P_MODULE_NAME of the XML | to confirm |
| D12 | LOV form LOV_PORT_CONTR: every contractor (shared LOV_PORT_CONTRACTORS filters status 1 + port) | new LOV_APX 045 LOV_ALL_PORT_CONTRACTORS | as form |
