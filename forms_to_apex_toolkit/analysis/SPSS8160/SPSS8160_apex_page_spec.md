# SPSS8160 – APEX page spec (2026-12-09)

Form SPSS8160.fmb = report parameter form of SPSS8160.rdf «تقرير ملخص محتويات المنافست» (module 2816 in the
form parameters). Generator `scripts/gen_apex_spss8160.py` (clone of gen_apex_spss8115.py + head-office port of 8130,
gen_common), package `plsql/SPSS8160/spss8160_*` 001, report `plsql/SPSS8160/SPSS8160_ARD_*` (entry SPSS8160 in
scripts/gen_ard_spss_reports.py).

## Layout (page 8160, report page standard 13-b)
| Region | Items |
|---|---|
| TITLE (hero) | P8160_HERO_TITLE, P8160_P_CURR_PORT_NAME, P8160_REPORT_NO, hidden P8160_REPORT / MODULE_ID / REPORT_URL |
| CALLING_PARAMETERS | P8160_P_PORT_CD (Popup LOV LOV_SD_PORTS, output PORT_NAME, head office only) + P8160_P_PORT_NAME, P8160_P_MFST_TYPE (Select List LOV_MFST_TYPES, default 1), P8160_P_MFST_NBR (Popup LOV SPSS8160_MANIFESTS, cascade port + type, outputs MFST_DT / VSSL_ARBC_NAME), P8160_START_DT, P8160_VSSL_ARBC_NAME (readonly) |

Page 0: PRINT / CLEAR / BACK. DA REPORT_PRINT → `SPSS8160.PRINT_CHECK_VAL` → ardpdf link of `SPSS8160_ARD.ARD_SPSS8160`
(1 port, 2 manifest number, 3 date 'YYYY-MM-MI', 4 module name, 5 report number).
Report: margin (المملكة / الوزارة / المصلحة + port name) → per manifest type (header) → per BL → containers table.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4 P| D1 | KEY-F4 CHECK_VALUE(0) SCREEN / KEY-PRINT CHECK_VALUE(1) PRINTER, same checks + count | one PRINT (ARD PDF) | standard 13-b |
| D2 | LOV_MFST_NBR → LOV form LOV_VSSL_MFSTS; MFST_NBR typed | pick-only Popup LOV, date / ship / voyage / arrival = Additional Outputs (replace WHEN-NEW-ITEM-INSTANCE SELECT) | rule (LOV form → Popup LOV) |
| D3 | outside head office the port is hidden and set to P_CURR_PORT_CD | hidden item filled with the user port; head office: port required (as Forms) | as SPSS8150 |
| D4 | RDF: VM.MFST_DT = :P_MFST_DT (date sent as 'MI-MM-RRRR'); form count compares the exact date | compared by day 'YYYY-MM-MI' as the other SPSS81xx pages | SUGGESTION |
| D5 | display item CRTY_ARBC_NAME (ship nationality) filled by WHEN-NEW-ITEM-INSTANCE | not shown (LOV_MANIFEST_NUMBERS has no country; LOV_APX unchanged); the report shows it | to confirm |
| D6 | form counts BLs (VSSL_BLS exists); report reads MFST_FRAMES | kept: a manifest with BLs but no MFST_FRAMES row opens an empty report | **needs decision** |
| D7 | RDF field «رمز وكيل الشحن» (F_SHPG_AGNT_NBR) shows VM_SHPG_AGNT_NBR (manifest agent) on every agent row, not MF.SHPG_AGNT_NBR | kept as RDF | **needs decision** |
| D8 | RDF without ORDER BY | ORDER BY MF.SHPG_AGNT_NBR | SUGGESTION |
| D9 | ZATCA_LOGOS block, window / title code, populat_list record group | f345 shell, Select List on LOV_MFST_TYPES | standard |

EW-FORM-INSTANCE → process WHEN-NEW-FORM-INSTANCE (`SPSS8160.WHEN_NEW_FORM_INSTANCE`) + condition
`SPSS8160.PORT_IS_VISIBLE`; POP_LIST → LOV_MFST_TYPES; P_PORT_CD.KEY-LISTVAL / P_LOV_PORT → Popup LOV LOV_SD_PORTS + DA
P_PORT_CD WHEN-VALIDATE-ITEM (`P_PORT_CD_VALIDATION`); LOV_MFST_NBR → Popup LOV SPSS8160_MANIFESTS
(LOV_APX.LOV_MANIFEST_NUMBERS) + DA P_MFST_NBR WHEN-VALIDATE-ITEM (clear outputs); CHECK_VAL / PRINT_CHECK_VAL →
PRINT_CHECK_VAL; REP.Run_Product → PRINT_SPSS8160_ARD.
