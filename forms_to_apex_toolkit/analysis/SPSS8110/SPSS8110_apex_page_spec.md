# SPSS8110 – APEX page spec (report screen, 2026-12-09)

Source: `forms/SPSS/SPSS8110_fmb.xml` (digest `work/SPSS8110/digest.txt`), report `forms/SPSS/reports/SPSS8110.xml`.
Module 1143 (P_MODULE_ID), Forms version 1. Model: IMPR report pages (standard 13-b / 13-c) on `scripts/gen_common/`.

## 1. Files
| File | Content |
|---|---|
| `plsql/SPSS8110/spss8110_spec.sql` / `_body.sql` | package SPSS8110 001 |
| `plsql/SPSS8110/SPSS8110_ARD_spec.sql` / `_body.sql` | ARD report (from `scripts/gen_ard_spss_reports.py`, entry SPSS8110) |
| `scripts/gen_apex_spss8110.py` → `apex/SPSS8110/f345_spss8110.sql` | page 8110 + LOVs SPSS8110_MANIFESTS, SPSS8110_MANIFEST_BLS |
| `scripts/gen_common/body.py` | `da()` action `NATIVE_CLEAR` (new branch; every other generator re-run, byte-identical) |

## 2. Layout
Page 8110 `SPSS8110` (no search page, no DML): hero (module name, user port, report number) + static region
`CALLING_PARAMETERS`. Page 0: PRINT, CLEAR, BACK (`P8110_REPORT` flag).

| Item | Type | Source |
|---|---|---|
| P_PORT_CD / P_PORT_NAME | Popup LOV LOV_SD_PORTS + output; head office only | P_LOV_PORT → REP_LOV_SD_PORTS |
| MFST_TYPE | Select List LOV_MFST_TYPES | POPULAT_LIST |
| MFST_NBR | Popup LOV SPSS8110_MANIFESTS (no manual entry), outputs MFST_DT, vessel, voyage, arrival | CHECK_LIST_VAL → LOV_VSSL_MFSTS |
| MFST_DT | readonly (output) | :GLOBAL.MFST_DT |
| BL_SEQ | Popup LOV SPSS8110_MANIFEST_BLS (manual entry), outputs BL_NBR, desc, owner | CHECK_LIST_VAL1 → LOV_VSSL_BLS + BL_SEQ.POST-CHANGE |
| CRTY_ARBC_NAME | readonly, FOS PARAMETERS_NEW_ITEM_INSTANCE | WHEN-NEW-ITEM-INSTANCE |

Processes (Before Header): P0_PAGE_PK CHECK, PARAMETERS, WHEN-NEW-FORM-INSTANCE, HEADER TITLE (rewritten by the build).
DAs: P_PORT_CD WHEN-VALIDATE-ITEM, MFST_NBR WHEN-VALIDATE-ITEM (clear outputs), MFST_DT WHEN-NEW-ITEM-INSTANCE,
BL_SEQ WHEN-VALIDATE-ITEM (clear outputs), REPORT_PRINT (FOS PRINT_CHECK_VAL → window.open).

## 3. Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | CHECK_VALUE (KEY-F5, SCREEN) and PRINT_CHECK_VAL (KEY-PRINT, PRINTER): same code | one PRINT_CHECK_VAL, one PDF | as the report standard |
| D2 | BL_SEQ.POST-CHANGE ELSE branch (port hidden) joins BL_OWNERS without OWNER_NBR → TOO_MANY_ROWS (unhandled) when the manifest has several owners | values from the LOV row (owner by OWNER_NBR) | bug fixed – confirm |
| D3 | WHEN-NEW-ITEM-INSTANCE re-reads the manifest on every item | vessel / voyage / arrival = LOV outputs; nationality by FOS on the change of MFST_DT | UAT: output fires change |
| D4 | BL values by POST-CHANGE SELECT | Additional Outputs; no member | rule 3j |
| D5 | P_PORT_CD POST-CHANGE: no message for an unknown port | 'رمز الجمرك غير صحيح' | SUGGESTION |
| D6 | RDF item query without ORDER BY | ARD items ORDER BY ITEM_SEQ | SUGGESTION |
| D7 | CF_1 without exception (ORA-01403 stopped the report) | empty type name | SUGGESTION |
| D8 | MFST_DT text item, typeable | filled only from the manifest LOV | follows LOV-form rule |
| D9 | RDF items inner join PKG_TYPES: an item without package type is not printed | kept as RDF | confirm |
| D10 | RDF heading 'نوع لحاوية' (typo) | kept | text decision |
| D11 | REP.Run_Product DESTYPE / PRINTJOB… | ardpdf link; ARD_URL / ARD_DSNAME in SC_PORT_SETTING 999/99 | admin set-up |

## 4. Trace
Form triggers: KEY-F8 / KEY-NEXT-ITEM / WHEN-WINDOW-ACTIVATED / PRE-FORM → f345 shell; KEY-F5, KEY-PRINT, KEY-F4 → REPORT_PRINT;
WHEN-NEW-FORM-INSTANCE + WHEN-CREATE-RECORD → process; LOV buttons → Popup LOVs; ZATCA_LOGOS / LOAD_ZATCA_LOGOS → header.
