# SPSS8200 – APEX page spec (2026-12-09, Claude Code)

Form SPSS8200 (SC_SYSTEM_OBJECTS 2264 "قائمة استعلامات وتقارير شحن الميناء الجاف"): transfer voyage manifests. App 203530,
page group SPSS. Generator `scripts/gen_apex_spss8200.py` (clone of gen_apex_spss6400 + editable grid of gen_apex_spss6510,
gen_common, id base 88200). Package SPSS8200 001. LOV_APX 040 (new LOV_TRANSFER_VSSL_MFSTS; 039 in rollback/LOV_APX/v039).
Digest: `work/SPSS8200/digest.txt`.

## 2. Pages
| Page | Name | Content |
|---|---|---|
| 8200 | SPSS8200 | hero + fetch-only Form region SHPMTS_TRNFR_LETRS + editable IG SHPMTS_TRNFR_MFSTS (i:u:d) |
| 820001 | SPSS8200_SEARCH | LOV form LOV_SEA_TRNFR_VYGS (page 0 SEARCH): parameters P_SRC_PORT / P_VYG_NBR |

## 3. Layout
- SHPMTS_TRNFR_LETRS (query only): SRCE_PORT_CD (Popup LOV LOV_SD_PORTS → VYG_PORT_NAME), VYG_NBR (Popup LOV
  SPSS8200_TRANSFER_VOYAGES, cascade SRCE_PORT_CD, output VYG_DT, change = EXECUTE_QUERY), VYG_DT, VYG_STA_CD,
  DEST_PORT_CD / DEST_PORT_NAME, TRNF_LETR_NBR / LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT, VYG_RMRKS.
- SHPMTS_TRNFR_MFSTS grid (shown with P0_PAGE_PK): VYG_MFST_NBR, VYG_MFST_DT (read-only on saved rows), VSSL_MFST_NBR
  (Popup LOV LOV_TRANSFER_VSSL_MFSTS, outputs VSSL_MFST_DT, VM_SHIP_CD, VSSL_ARBC_NAME, VM_VYG_NBR, VM_SHPG_AGNT_NBR,
  AGNT_ARBC_NAME, VM_ARRVL_DT, VM_UNLD_DT). Save = SPSS8200.MFSTS_SAVE_ROW (VSSL_MFST_TYPE 1, keys of the letter).

## 7. Validations
Page: SRCE_PORT_CD / VYG_NBR REQUIRED, VYG_NBR VALIDATION (18-44) on EXECUTE_QUERY. Grid rows (C/U): VYG_MFST_DT /
VSSL_MFST_NBR REQUIRED, VYG_MFST_NBR VALIDATION (18-555), VYG_MFST_DT VALIDATION (Hijri), VSSL_MFST_NBR VALIDATION (18-51).

## 8. Processes
P0_PAGE_PK CHECK · PARAMETERS · P0_PAGE_PK · Initialize form · POST-QUERY · HEADER TITLE · EXECUTE-QUERY
(`SPSS8200.PRE_QUERY`) · SHPMTS_TRNFR_MFSTS Save Interactive Grid Data. DA: VYG_NBR WHEN-VALIDATE-ITEM (submit
EXECUTE_QUERY). Text Message new: IVM_PK; reused from SPSS2210: TVM_VM_FK, TVM_STL_FK, TVM_SDP_FK, SDO_TM_FK, STI_TVM_FK_02292.

## 13. Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | Master block Query only, detail SHPMTS_TRNFR_MFSTS Insert/Update/Delete | same; letter fields display only | – |
| D2 | VYG_DT / TRNF_LETR_DT / VYG_ARVL_DT / VYG_UNLD_DT validations (5 days, 18-46, 18-49) and VYG_NBR PRE-INSERT sequence | not converted: block is query only, they never run | – |
| D3 | EXEC_FUNS / ADJ_FUNS = NULL | no drawer function | – |
| D4 | VYG_MFST_NBR.KEY-LISTVAL (LOV_SEA_TRNFR_MFSTS = query of one transfer manifest) + count logic of WHEN-VALIDATE-ITEM | grid shows every manifest of the voyage; grid search instead | confirm |
| D5 | CALL_VSSL_MFSTS_LOV passes P_MFST_STG_CD 5; the LOV form's stage filter is inside a commented block | no stage filter (every import manifest of the port) | confirm |
| D6 | Detail block shows 1 record | grid (10 rows per page) | – |
| D7 | SRCE_PORT_CD.WHEN-VALIDATE-ITEM accepts an unknown port silently | Popup LOV (list only); no validation | – |
| D8 | Delete: CGRI$CHK (items / delivery orders) before delete | FK errors STI_TVM_FK / SDO_TM_FK → Text Messages | – |
| D9 | Module 2264 is a menu row (SYS_TYPE 4) named "قائمة استعلامات وتقارير شحن الميناء الجاف" | hero title = that name (MODULE NAME process) | needs decision |
| D10 | VSSL_MFST_NBR not Required in Forms, but KEY-NEXT-ITEM refuses it empty | Required in the grid | confirm |
