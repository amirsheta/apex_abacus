# ocr_SPSS01 → dialog 750105 (APEX page spec, 2026-12-15)

Called form (CALL_FORM from SPSS7501 PU `UPDATE_CNTNR_MRK`, function `SHOW_OCR`, Customs setting `NEW_OCR_IMG` = 1 and a
searched container). Built in `scripts/gen_apex_spss7501.py` (`ocr_dialog_page`) and package `SPSS7501` 011, like the
other dialogs of SPSS7501 (750102-750104). Digest: `work/ocr_SPSS01/digest.txt`.

## Layout
| Forms | APEX |
|---|---|
| Parameters P_MANUAL_CNTNR_MRK, P_OCR_CNTNR_IMAGE_ISN | hidden protected items `P750105_P_*`, set by `SPSS7501.CALL_FUNCTION` (SHOW_OCR) |
| Block OCR_CNTNR_IMAGES (8 rows, U/Q, WHERE of the block) | editable IG `OCR_CNTNR_IMAGES`, edit ops `u`, 8 rows, PL/SQL save |
| OCR_ID_NBR, CNTNR_MRK, OCR_IMAGE_FILE_NAME, OCR_IMAGE_PATH (insert/query only) | readonly Text Field columns |
| USED_FLAG (check box 1/2, init 2) | Select List on static LOV `LOV_OCR_USED_FLAG` (D2) |
| MANUAL_CNTNR_MRK (display item) | readonly column set by DA `OCR_CNTNR_IMAGES USED_FLAG WHEN-CHECKBOX-CHANGED` (`SPSS7501.USED_FLAG_CHECKBOX_CHANGED`) |
| NOTES | Text Field 250 |
| PRE-UPDATE + update | process `OCR_CNTNR_IMAGES SAVE_ROW` → `SPSS7501.OCR_CNTNR_IMAGES_SAVE_ROW` |
| TOOLBAR SAVE / EXIT | buttons SAVE (submit, then Close Dialog) / خروج (cancel dialog); other toolbar buttons are template, not needed |

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | IMAGE_OCR_IMAGE: READ_IMAGE_FILE(path + file name) from the client / file share | not shown; path and file name shown as text. Needs the image source (web URL or BLOB), same as SPSS7505 D5 | needs decision |
| D2 | USED_FLAG check box | Select List تعديل / بدون تعديل (no single-checkbox IG column in 21.2) | to confirm |
| D3 | PRE-UPDATE `USED_FLAG_COUNT > 1` → "لا يمكن اختيار اكثر من تعديل" | not converted: nothing sets USED_FLAG_COUNT in Forms, so it never fires. -- SUGGESTION: enforce one ticked row | to confirm |
| D4 | after COMMIT the form stays open | Save closes the dialog with the success message | to confirm |
| D5 | MANUAL_CNTNR_USER := :PARAMETER.P_USER_ID | `SSO_APP_USER` (no `P_USER_ID` application item) | to confirm |
| D6 | SHOW_OCR with setting off / no searched container: nothing happens | `P_CALL_TARGET` NONE, nothing happens | as Forms |

## Grants (LIB_APX_USR)
SELECT, UPDATE on `OCR_CNTNR_IMAGES`.
