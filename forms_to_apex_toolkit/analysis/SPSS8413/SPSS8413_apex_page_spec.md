# SPSS8413 — APEX page spec (report screen)

Form: SPSS8413.fmb — report parameter form of SPSS8413.rdf (notice «إخطار بمضي المدة النظامية» to the owner of one
unclaimed BL of a type-1 manifest, with its items). SC_SYSTEM_OBJECTS 2532 «طباعة إشعار لمالك بوليصة مفتحة بالجمرك»;
P_MODULE_NAME in the XML = the SPSS8411 text (D8). Generator `scripts/gen_apex_spss8413.py` (clone of gen_apex_spss8412.py
+ BL Popup LOV of 8110). Package SPSS8413 001, ARD SPSS8413_ARD (entry in `scripts/gen_ard_spss_reports.py`).
LOV_APX / FORMS_APX unchanged.

## 2. Page
Page 8413 `SPSS8413`, hero + static region CALLING_PARAMETERS; page 0: PRINT / CLEAR / BACK (P8413_REPORT). No search page, no DML.

## 3. Items (navigation order)
| Item | Type | Source |
|---|---|---|
| P8413_P_PORT_CD | Popup LOV LOV_SD_PORTS, output PORT_NAME; hidden outside head office (value = user port, 34 → 30) | P_PORT_CD + P_LOV_PORT |
| P8413_P_PORT_NAME | readonly text (output) | P_PORT_NAME |
| P8413_P_MFST_NBR | Popup LOV SPSS8413_MANIFESTS (LOV_MANIFEST_NUMBERS, cascade port + type), output MFST_DT → START_DT, no manual entry | P_MFST_NBR + LOV_MFST_NBR |
| P8413_START_DT | readonly text (output, Hijri) | START_DT |
| P8413_P_BL_SEQ | Popup LOV SPSS8413_MANIFEST_BLS (LOV_MANIFEST_BLS, cascade port / type / manifest / date), manual entry | P_BL_SEQ + ITEM465 |
Hidden: REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, P_MFST_TYPE (1), REPORT_URL.

## 8. Processes / DAs
Before Header: P0_PAGE_PK CHECK, PARAMETERS, WHEN-NEW-FORM-INSTANCE, HEADER TITLE (rewritten by the build).
DAs: PORT HIDE, P_PORT_CD WHEN-VALIDATE-ITEM (clears manifest / date / BL), P_MFST_NBR CHANGE (clears date / BL),
REPORT_PRINT (FOS SPSS8413.PRINT_CHECK_VAL → window.open).
ARD parameters: 1 P_CURR_PORT_CD, 2 P_MFST_PORT_CD, 3 P_MFST_NBR, 4 P_MFST_DT, 5 P_BL_SEQ, 6 P_MODULE_NAME, 7 P_REPORT_NO.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (screen) / KEY-F4 PRINT_CHECK_VAL (printer) | one PRINT that follows CHECK_VAL; PRINT_CHECK_VAL has `VB.MFST_TYPE = :P_MFST_TYPE (2) AND VB.MFST_TYPE = 1` = never rows | to confirm |
| D2 | count on VSSL_BLS only | same; the RDF joins the items inner (PKG_TYPES, FORIEGN_PORTS, agent): a BL without items passes the count and prints an empty letter | needs decision |
| D3 | user port 34 → P_PORT_CD 30 | MANIFEST_PORT, also recomputed in PRINT_CHECK_VAL | kept |
| D4 | P_MFST_TYPE disabled list, initial 2, sent to both LOV forms; count / RDF fixed MFST_TYPE = 1 | hidden P8413_P_MFST_TYPE = 1 (lists show type-1 manifests, the only ones that print) | needs decision |
| D5 | START_DT typed or from the LOV form | manifest Popup LOV without manual entry, date = Additional Output | as 8412 |
| D6 | BL_SEQ Text Item compared with a NUMBER column | compared as text (TO_CHAR(VB.BL_SEQ)), no TO_NUMBER | kept |
| D7 | head office: RDF header port name empty (99), signature port name = SD_PORTS 99 | same as the RDF | to confirm |
| D8 | XML P_MODULE_NAME = SPSS8411 text | default title from SC_SYSTEM_OBJECTS 2532 | to confirm |
| D9 | LOV form LOV_VSSL_BLS (source not in the repo) | shared LOV_MANIFEST_BLS (agent and BL status not null) | to confirm |
