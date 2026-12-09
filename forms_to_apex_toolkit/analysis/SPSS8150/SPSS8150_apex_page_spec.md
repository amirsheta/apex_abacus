# SPSS8150 – APEX page spec (2026-12-09)

Form SPSS8150.fmb = report parameter form of SPSS8150.rdf «تقرير بوالص تخص وكيل الشحن / مالك على رحلة» (module 2816 in the
form parameters). Generator `scripts/gen_apex_spss8150.py` (clone of gen_apex_spss8115.py + head-office port of 8130,
gen_common), package `plsql/SPSS8150/spss8150_*` 001, report `plsql/SPSS8150/SPSS8150_ARD_*` (entry SPSS8150 in
scripts/gen_ard_spss_reports.py).

## Layout (page 8150, report page standard 13-b)
| Region | Items |
|---|---|
| TITLE (hero) | P8150_HERO_TITLE, P8150_P_CURR_PORT_NAME, P8150_REPORT_NO, hidden P8150_REPORT / MODULE_ID / REPORT_URL |
| CALLING_PARAMETERS | P8150_P_PORT_CD (Popup LOV LOV_SD_PORTS, output PORT_NAME, head office only) + P8150_P_PORT_NAME, P8150_P_MFST_TYPE (Select List LOV_MFST_TYPES, default 1), P8150_P_MFST_NBR (Popup LOV SPSS8150_MANIFESTS, cascade port + type, outputs MFST_DT / VSSL_ARBC_NAME), P8150_START_DT, P8150_VSSL_ARBC_NAME (readonly) |

Page 0: PRINT / CLEAR / BACK. DA REPORT_PRINT → `SPSS8150.PRINT_CHECK_VAL` → ardpdf link of `SPSS8150_ARD.ARD_SPSS8150`
(1 port, 2 manifest number, 3 date 'YYYY-MM-MI', 4 module name, 5 report number).
Report: margin (المملكة / الوزارة / المصلحة + port name) → per manifest type (header) → per BL → containers table.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4 PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN), same checks + count | one PRINT (ARD PDF) | standard 13-b |
| D2 | LOV_MFST_NBR → LOV form LOV_VSSL_MFSTS; P_MFST_NBR typed | pick-only Popup LOV, date + ship = Additional Outputs | rule (LOV form → Popup LOV) |
| D3 | outside head office the port is hidden, CHECK_VAL uses P_CURR_PORT_CD; at head office an empty port counts with 99 | hidden item filled with the user port; at head office the port is required | SUGGESTION |
| D4 | CHECK_VAL checks only START_DT | also the number, port, type (texts of the other SPSS81xx pages) | SUGGESTION |
| D5 | RDF without ORDER BY (break order MFST_TYPEM descending) | MFST_TYPEM DESC, BL_SEQ, shipment type, CNTNR_SEQ; containers DISTINCT | SUGGESTION |
| D6 | margin text + port name | standard ARD margin as SPSS8130_ARD | as SPSS8130 |
| D7 | Form counts with VBI.MFST_TYPE = :P_MFST_TYPE and sends P_MFST_TYPE; the RDF has no such parameter / filter | count with the type (as Forms); report without the type (as RDF) | **needs decision** |
| D8 | RDF inner joins on BL_OWNERS, VSSL_CNTNRS, CNTNR_TYPES …: a BL without owner row or bulk items (no container) is not shown | kept | to confirm |
| D9 | title says «وكيل الشحن / مالك» but no agent / owner parameter (P_SHPG_AGNT_NBR unused in the RDF) | kept (all BLs of the voyage) | to confirm |
| D10 | ZATCA_LOGOS block, window / title code, KEY-PRINT NULL | f345 shell | standard |

## Trace
WHEN-NEW-FORM-INSTANCE → process WHEN-NEW-FORM-INSTANCE (`SPSS8150.WHEN_NEW_FORM_INSTANCE`) + condition
`SPSS8150.PORT_IS_VISIBLE`; POP_LIST → LOV_MFST_TYPES; P_PORT_CD.KEY-LISTVAL / P_LOV_PORT → Popup LOV LOV_SD_PORTS + DA
P_PORT_CD WHEN-VALIDATE-ITEM (`P_PORT_CD_VALIDATION`); LOV_MFST_NBR → Popup LOV SPSS8150_MANIFESTS
(LOV_APX.LOV_MANIFEST_NUMBERS) + DA P_MFST_NBR WHEN-VALIDATE-ITEM (clear outputs); CHECK_VAL / PRINT_CHECK_VAL →
PRINT_CHECK_VAL; REP.Run_Product → PRINT_SPSS8150_ARD.
