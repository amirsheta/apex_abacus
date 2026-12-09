# SPSS8180 – APEX page spec (2026-12-09)

Form SPSS8180.fmb = report parameter form of SPSS8180.rdf «تقرير بوالص تخص وكيل الشحن / مالك على رحلة» (module 2816 in the
form parameters, same as SPSS8140 / SPSS8150). Generator `scripts/gen_apex_spss8180.py` (clone of gen_apex_spss8150.py,
gen_common), package `plsql/SPSS8180/spss8180_*` 001, report `plsql/SPSS8180/SPSS8180_ARD_*` (entry SPSS8180 in
scripts/gen_ard_spss_reports.py), LOV_APX 037 (LOV_DELIVERY_PORT_MANIFESTS).

## Layout (page 8180, report page standard 13-b)
| Region | Items |
|---|---|
| TITLE (hero) | P8180_HERO_TITLE, P8180_P_CURR_PORT_NAME, P8180_REPORT_NO, hidden P8180_REPORT / MODULE_ID / REPORT_URL |
| CALLING_PARAMETERS | P8180_P_PORT_CD (Popup LOV LOV_SD_PORTS, head office only) + P8180_P_PORT_NAME, P8180_P_MFST_TYPE (Select List LOV_MFST_TYPES, default 1), P8180_P_MFST_NBR (Popup LOV SPSS8180_MANIFESTS, cascade port + type, outputs MFST_DT / VSSL_ARBC_NAME), P8180_P_MFST_DT, P8180_VSSL_ARBC_NAME (readonly) |

Page 0: PRINT / CLEAR / BACK. DA REPORT_PRINT → `SPSS8180.PRINT_CHECK_VAL` → ardpdf link of `SPSS8180_ARD.ARD_SPSS8180`
(1 delivery port, 2 manifest number, 3 date 'YYYY-MM-MI', 4 manifest type, 5 module name, 6 report number).
Report: margin → per manifest (CG$G_MAS_G) → per BL (G_BL_SEQ2) → items table (CG$G_DET_G).

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4 PRINT_CHECK_VAL (PRINTER) / KEY-F5 CHECK_VAL (SCREEN), same checks + count | one PRINT (ARD PDF) | standard 13-b |
| D2 | LOV form LOV_VSSL_MFSTS gets P_MFST_TYPE only (every port); report filters VB.DLVRY_PORT_CD | pick-only Popup LOV: manifests of the type with a BL delivered to the port (LOV_APX 037) | SUGGESTION |
| D3 | outside head office the port is hidden (user port); at head office an empty port counts with 99 | hidden item = user port; at head office the port is required | SUGGESTION |
| D4 | CHECK_VAL checks only P_MFST_DT | also number, port, type | SUGGESTION |
| D5 | CHECK_VAL (port typed) ignores the type when empty (`OR :P_MFST_TYPE IS NULL`) | type always required (List Item required = Y) | as Forms |
| D6 | count joins three CG_REF_CODES outer | left out of the count (cannot remove a row); kept in the report | same result |
| D7 | RDF breaks the manifest on its columns only; no VB.PORT_CD filter | break adds VB.PORT_CD; ORDER BY VM.SHPG_AGNT_NBR, VB.PORT_CD, BL_SEQ, ITEM_SEQ | to confirm |
| D8 | RDF `VB.MFST_DT = :P_MFST_DT` (exact, mask MI-MM-YYYY) | day compare YYYY-MM-MI as the Forms count | SUGGESTION |
| D9 | title «وكيل الشحن / مالك» but no agent / owner parameter (P_SHPG_AGNT_NBR unused) | kept | to confirm |
| D10 | ZATCA_LOGOS block, window / title code, KEY-PRINT NULL | f345 shell | standard |
