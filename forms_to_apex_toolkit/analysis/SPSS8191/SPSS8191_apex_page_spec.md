# SPSS8191 – APEX page spec (2026-12-09)

Form SPSS8191.fmb = report parameter form of SPSS8191.rdf (query CG$Q_DLVRD_ITEMS: BLs and items of one type-1 manifest
with container, delivery order and import declaration). No P_MODULE_NAME in the form; module 2816 (same as SPSS8140 /
8150). Generator `scripts/gen_apex_spss8191.py` (clone of gen_apex_spss8150.py, gen_common), package
`plsql/SPSS8191/spss8191_*` 001, report `plsql/SPSS8191/SPSS8191_ARD_*` (entry SPSS8191 in scripts/gen_ard_spss_reports.py).

## Layout (page 8191, report page standard 13-b)
| Region | Items |
|---|---|
| TITLE (hero) | P8191_HERO_TITLE, P8191_P_CURR_PORT_NAME, P8191_REPORT_NO, hidden P8191_REPORT / MODULE_ID / REPORT_URL |
| CALLING_PARAMETERS | P8191_P_PORT_CD (Popup LOV LOV_SD_PORTS, output PORT_NAME, head office only) + P8191_P_PORT_NAME, P8191_P_MFST_TYPE (Select List LOV_MFST_TYPES, default 1), P8191_P_MFST_NBR (Popup LOV SPSS8191_MANIFESTS, cascade port + type, outputs MFST_DT / VSSL_ARBC_NAME), P8191_START_DT, P8191_VSSL_ARBC_NAME |

Page 0: PRINT / CLEAR / BACK. DA REPORT_PRINT → `SPSS8191.PRINT_CHECK_VAL` → ardpdf link of `SPSS8191_ARD.ARD_SPSS8191`
(1 port, 2 manifest number, 3 date 'YYYY-MM-MI', 4 module name, 5 report number).
Report: margin → manifest header → per BL header → item table (13 columns: item, description, container, DO, declaration).

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4 PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN), same checks + count | one PRINT (ARD PDF) | standard 13-b |
| D2 | P_MFST_NBR typed + WHEN-VALIDATE-ITEM (1 → date, >1 → LOV form, 0 → msg 1/130) + LOV_VSSL_MFSTS | pick-only Popup LOV, date + ship = Additional Outputs | rule (LOV form → Popup LOV) |
| D3 | port hidden outside head office, CHECK_VAL uses P_CURR_PORT_CD | hidden item filled with the user port; required at head office | as SPSS8150 |
| D4 | P_MFST_TYPE list (filters LOV_VSSL_MFSTS) but CHECK_VAL and RDF fixed `VB.MFST_TYPE = 1` | kept: list filters the manifest LOV, count / report type 1 | **needs decision** |
| D5 | CHECK_VAL checks only START_DT | also number, port, type | as SPSS8150 |
| D6 | P_STA_CD (5 values) / P_DCLTN_STA (LOAD_LIST) on no canvas, not sent, RDF query ignores P_STA_CD | not converted | **needs decision** |
| D7 | Add_Parameter('P_CURR_PORT_CD ' with a trailing blank) → Reports may ignore it and use the RDF default | port sent as parameter 1 | bug fix, to confirm |
| D8 | RDF `VB.MFST_DT = :P_MFST_DT` (form sends 'MI-MM-YYYY') | compared by TO_CHAR 'YYYY-MM-MI' as the other SPSS81xx | as SPSS8150 |
| D9 | G_OWNER_NBR breaks also on ITEM_GDS_DESC; no ORDER BY | BL break on BL_SEQ, description in the item row; ORDER BY BL_SEQ, ITEM_SEQ, DO_NBR | SUGGESTION |
| D10 | no P_MODULE_NAME, P_MODULE_ID 2816 = SPSS8140/8150 | default title «تقرير بوالص المانفيست وأذونات التسليم والبيانات» | to confirm |
| D11 | ZATCA_LOGOS, window code, KEY-PRINT NULL, MESSAGE(:P_MFST_TYPE) debug | f345 shell / dropped | standard |
| D12 | — | ship name shown (Additional Output) | as SPSS8150 |

## Trace
WHEN-NEW-FORM-INSTANCE → process WHEN-NEW-FORM-INSTANCE (`SPSS8191.WHEN_NEW_FORM_INSTANCE`) + DA PORT HIDE
(`PORT_IS_VISIBLE`); V_MFST_TYPE → LOV_MFST_TYPES; P_PORT_CD.KEY-LISTVAL / P_LOV_PORT / WHEN-VALIDATE-ITEM → Popup LOV
LOV_SD_PORTS + DA (`P_PORT_CD_VALIDATION`); P_MFST_NBR.KEY-LISTVAL / LOV_MFST_NBR / WHEN-VALIDATE-ITEM → Popup LOV
SPSS8191_MANIFESTS + DA (clear outputs); CHECK_VAL / PRINT_CHECK_VAL → PRINT_CHECK_VAL; REP.Run_Product → PRINT_SPSS8191_ARD.
