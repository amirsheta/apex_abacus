# SPSS7507 - APEX page spec (2026-12-09)

Form: SPSS7507 "شاشة إدخال أسباب الفحص اليدوي" (Forms version 4), opened by SPSS7504 PU OPEN_MANUAL_INSP_REASONS / _EXP
(CALL_FORM no_hide, P_PRIVILIGE_FLAG 1 = entry, 2 = query).
Package SPSS7507 001 · LOV_APX 034 · generator `scripts/gen_apex_spss7507.py` (7506 + 6520 grid, gen_common) ·
export `apex/SPSS7507/f345_spss7507.sql`.

## 2. Pages
| Page | Kind | Source |
|---|---|---|
| 7507 | Modal dialog (1200 x 750) | canvas CG$PAGE_1, blocks CNTNR_INFO + CNTNR_INSPECT_RSNS |

No search page: the block WHERE is fixed to the caller container / declaration.

## 3. Layout
- Hero: P0_MODULE_NAME (build). Page 0 toolbar hidden (dialog).
- Static region CNTNR_INFO: CNTNR_MRK, DCLTN_NBR, DCLTN_DT (Hijri), button SAVE (only with flag 1).
  Hidden: P_CNTNR_ROW_ID (caller, Per Request), P_DCLTN_PORT_CD / P_DCLTN_ISN / P_PRIVILIGE_FLAG / CNTNR_ROW_ID (Per Session).
- Editable IG CNTNR_INSPECT_RSNS (i:u:d, 10 rows): RESON_CD Popup LOV MANUAL_INSPECTION_REASONS (output REASON_DESC),
  SUB_RESON_CD Popup LOV MANUAL_INSPECTION_SUB_REASONS cascading on RESON_CD (output SUB_RESON_DESC), RESON_RMRKS;
  hidden ROW_ID, AUTO_INSERTED. Columns read-only when flag <> 1.

## 7. Validations (grid rows C / U on SAVE)
- RESON_CD VALIDATION → SPSS7507.RESON_CD_VALIDATION (WHEN-VALIDATE-ITEM).
- RECORD VALIDATION → SPSS7507.RECORD_VALIDATION (WHEN-VALIDATE-RECORD + CHK_PRE_COMMIT).

## 8. Processes
| Seq | Name | Code | Condition |
|---|---|---|---|
| BH 10 | PARAMETERS ENTRY | SPSS7507.PARAMETERS_ENTRY (CHK_DCLTN_EXPLAIN) → P7507_CNTNR_ROW_ID | P7507_P_CNTNR_ROW_ID not null |
| BH 20 | PARAMETERS | FORMS_APX.GET_MODULE_ID | – |
| BH 30 | CNTNR_INFO | SPSS7507.CONTAINER_INFO | container known |
| BH 110 | HEADER TITLE | FORMS_APX.HEADER_TITLE | – |
| AS 10 | CNTNR_INSPECT_RSNS - Save | NATIVE_IG_DML → CNTNR_INSPECT_RSNS_SAVE_ROW | SAVE and flag 1 |
Branch: stay on 7507.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | caller parameters P_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT / P_CNTNR_SEQ / P_CNTNR_MRK / P_DCLTN_NBR / P_DCLTN_DT | URL-safe ROWID of VSSL_CNTNRS (P7507_P_CNTNR_ROW_ID) + P_DCLTN_PORT_CD / P_DCLTN_ISN / P_PRIVILIGE_FLAG; mark / number / date read from VSSL_CNTNRS / DECLARATIONS | accept at UAT |
| D2 | SPSS7504 calls the form | SPSS7504 still refuses MANUAL / ISD / CHANGE (its D6); the link 7504 → 7507 is not added yet | decision needed |
| D3 | flag <> 1: block query only, toolbar SAVE / CLEAR_ALL / REMOVE disabled | columns read-only, SAVE hidden, save process skipped, SAVE_ROW refuses; the IG Add Row / Delete still show (changes are not saved) | accept at UAT |
| D4 | CHK_DCLTN_EXPLAIN COMMIT on opening | insert in Before Header, committed by APEX at the end of the request | – |
| D5 | SUB_RESON_LOV_BTN message 'لا يوجد اسباب فرعية لهذا السبب' | empty Popup LOV list | accept at UAT |
| D6 | P_LCL_NSP_BY_DCLN_DT = TO_DATE(setting, 'YYYY-MM-MI') (MI = minutes: the day is always 1) | kept as Forms | check with the business |
| D7 | Forms ORDER BY RESON_CD | no ORDER BY in the IG (project rule); column sorting | – |
| D8 | EXCEPTION WHEN OTHERS THEN NULL in CHK_DCLTN_EXPLAIN / PRE-INSERT | kept | – |
