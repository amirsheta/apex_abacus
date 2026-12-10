# SPSS8412 — APEX page spec (report screen)

Form: SPSS8412.fmb — report parameter form of SPSS8412.rdf (BLs / items of manifest type 1 unloaded more than N Hijri days
ago, by BL status, with delivery order / declaration per item). P_MODULE_ID 2816, P_MODULE_NAME in the XML = the SPSS8411
text (D9). Generator `scripts/gen_apex_spss8412.py` (clone of gen_apex_spss8411.py + manifest Popup LOV of 8304).
Package SPSS8412 001, ARD SPSS8412_ARD (entry in `scripts/gen_ard_spss_reports.py`). LOV_APX / FORMS_APX unchanged.

## 2. Page
Page 8412 `SPSS8412`, hero + static region CALLING_PARAMETERS; page 0: PRINT / CLEAR / BACK (P8412_REPORT). No search page, no DML.

## 3. Items (navigation order)
| Item | Type | Source |
|---|---|---|
| P8412_P_PORT_CD | Popup LOV LOV_SD_PORTS, output PORT_NAME → P8412_P_PORT_NAME; hidden outside head office | P_PORT_CD + P_LOV_PORT |
| P8412_P_PORT_NAME | readonly text (output) | P_PORT_NAME |
| P8412_P_STA_CD | Select List STATIC2 1 / 4 / 5 / 6 / 2 / 3 (form order), default 1, required | P_STA_CD |
| P8412_P_UNLD_NBR | Number Field, required | P_UNLD_NBR |
| P8412_P_MFST_NBR | Popup LOV SPSS8412_MANIFESTS (LOV_MANIFEST_NUMBERS, cascade port + type), output MFST_DT, optional | P_MFST_NBR + LOV_MFST_NBR |
| P8412_P_MFST_DT | readonly text (output, Hijri) | P_MFST_DT |
Hidden: REPORT, HERO_TITLE, MODULE_ID, REPORT_NO, P_CURR_PORT_NAME, P_MFST_TYPE (1), REPORT_URL.

## 8. Processes / DAs
Before Header: P0_PAGE_PK CHECK, PARAMETERS, WHEN-NEW-FORM-INSTANCE, HEADER TITLE (rewritten by the build).
DAs: PORT HIDE, P_PORT_CD WHEN-VALIDATE-ITEM (clears manifest), P_MFST_NBR CHANGE, REPORT_PRINT (FOS SPSS8412.PRINT_CHECK_VAL → window.open).
ARD parameters: 1 P_CURR_PORT_CD, 2 P_STA_CD, 3 P_COUNT_NUM, 4 P_MFST_NBR, 5 P_MFST_DT, 6 P_UNLD_DT, 7 P_MODULE_NAME, 8 P_REPORT_NO.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4/F5 → CHECK_VAL (SCREEN); PRINT_CHECK_VAL (PRINTER) same logic | one PRINT → PRINT_CHECK_VAL | as standard |
| D2 | Count: `BL_UNLD_DT < P_UNLD_DT`; RDF: `TO_CHAR(..,'RRRR-MM-MI') <=` (day, inclusive) | count follows the RDF (`<=` day level) | decided 2026-12-10 |
| D3 | Count: `STRG_LOC_CD NOT IN (3,5)`; RDF: `NOT IN (3,4,5)` → count may pass and report be empty | count follows the RDF (3,4,5) | decided 2026-12-10 |
| D4 | Head office with empty port: Forms counted with 99 → no rows | port required at head office | as SPSS8411 |
| D5 | P_MFST_NBR typed or picked | Popup LOV only (number repeats per year), optional | as rule 3j |
| D6 | RDF has no ORDER BY | manifest date/no, BL_SEQ, ITEM_SEQ | to confirm |
| D7 | Lexicals &P_STA_CD1 / &P_ADD_WHERE | P_STA_CD branches with binds in the ARD | as standard |
| D8 | CF_CG$G_DET_G per item SELECT, WHEN OTHERS → empty | same, inside the ARD loop | as RDF |
| D9 | XML P_MODULE_NAME = «تقرير بوالص تخص وكيل الشحن / مالك على رحلة» (copy of 8411), module 2816 = 8140/8411 | default title from V_TIT; real title from MODULE NAME process | **to confirm** |
| D10 | Status 1 / 3 include BL_STA_CD 4 but the item DO/declaration cells only show for status 4 rows | kept | as RDF |
