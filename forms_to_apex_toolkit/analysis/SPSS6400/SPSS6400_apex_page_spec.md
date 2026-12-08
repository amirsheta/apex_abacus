# SPSS6400 – APEX page spec (2026-12-08, Claude Code)

Form SPSS6400 "مراجعة حالة بوالص رحلات النقل" (SC_SYSTEM_OBJECTS 4155 استعراض حالة رحلة نقل). App 203530, page group SPSS.
Generator `scripts/gen_apex_spss6400.py` (clone of gen_apex_spss6300, gen_common, id base 86400). Package SPSS6400 001.
LOV_APX unchanged (030). Digest: `work/SPSS6400/digest.txt`.

## 2. Pages
| Page | Name | Content |
|---|---|---|
| 6400 | SPSS6400 | hero + fetch-only Form region SHPMTS_TRNFR_LETRS + read-only IG MFST_BLS |
| 640001 | SPSS6400_SEARCH | LOV form LOV_SEA_TRNFR_VYGS (page 0 SEARCH): parameters P_SRC_PORT / P_DEST_PORT / P_VYG_NBR |

## 3. Layout
- SHPMTS_TRNFR_LETRS: SRCE_PORT_CD (Popup LOV LOV_SD_PORTS, output L_SDP_PORT_NAME), DEST_PORT_CD (Popup LOV, output
  L_SDP_PORT_NAME2, read-only unless P_CURR_PORT_CD NULL/99, default P_CURR_PORT_CD), VYG_STA_CD (LOV_TRNFR_VYG_STATUS),
  VYG_NBR (Popup LOV SPSS6400_TRANSFER_VOYAGES, cascade SRCE/DEST, output VYG_DT, no manual entry), VYG_DT, TRNF_LETR_NBR /
  LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT, VYG_RMRKS (read-only text).
- MFST_BLS: STATUS_SEQ, STATUS, BLS_COUNT – distinct BLs of the voyage (SHPMTS_TRNFR_MFSTS → ITEMS → VSSL_BLS) per group:
  (0,21) مفتحة, 24 اذن تسليم, 25 بيان ومفسوحة, 9 محجوزات, 22 متروكات, 23 متروكات مسددة, total.

## 8. Processes
P0_PAGE_PK CHECK · PARAMETERS · P0_PAGE_PK · Initialize form · POST-QUERY · WHEN-CREATE-RECORD · HEADER TITLE ·
EXECUTE-QUERY (after submit, `SPSS6400.PRE_QUERY`). Validations: SRCE_PORT_CD REQUIRED / VALIDATION, DEST_PORT_CD
VALIDATION, VYG_NBR REQUIRED / VALIDATION (18-158). DAs: SRCE_PORT_CD / DEST_PORT_CD / VYG_NBR WHEN-VALIDATE-ITEM (VYG_NBR
submits EXECUTE_QUERY).

## 13. Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | Block SHPMTS_TRNFR_LETRS Insert Allowed | query only (review form; no insert path in the form's logic) | confirm |
| D2 | Item ALL_MFSTS (button → PU ALL_MFSTS) and PROCESSED_BL_COUNT on no canvas; PU BLS_ACTNS, SPECIFIC_MFST, SPECIFIC_BELL, SHOW/INIT/ADJUST_GLOBALS never reachable | not converted | confirm |
| D3 | EXEC_FUNS / ADJ_FUNS = NULL | no drawer function | – |
| D4 | WHEN-NEW-FORM-INSTANCE with :PARAMETER.P_SRCE_PORT_CD / P_VYG_NBR / P_VYG_DT (no caller form found) | no caller-parameter process | add if a caller appears |
| D5 | SRCE_PORT_CD PORT_STATUS ≠ 1 → FORM_TRIGGER_FAILURE without text | message 'رمز جمرك الاصدار غير صحيح' | confirm |
| D6 | VYG_NBR count > 1 → CALL_TRNFR_VYGS_LOV; VYG_DT made entrable then EXECUTE_QUERY | Popup LOV row gives VYG_DT; change submits EXECUTE_QUERY | – |
| D7 | Separator row '======' in MFST_BLS | dropped | – |
| D8 | Block ORDER BY VYG_NBR DESC (Forms browsing several letters) | one letter per key (ROWID) | – |
