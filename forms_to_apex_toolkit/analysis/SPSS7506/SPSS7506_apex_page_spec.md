# SPSS7506 - APEX page spec (2026-12-09)

Form: SPSS7506 "صورة الفحص بالأشعة" (Forms version 1), opened by SPSS7505 button SHOW_PIC "تكبير الصورة" (CALL_FORM no_hide).
Package SPSS7506 001 · generator `scripts/gen_apex_spss7506.py` (cloned from 7503, gen_common) · export `apex/SPSS7506/f345_spss7506.sql`.

## 2. Pages
| Page | Kind | Source |
|---|---|---|
| 7506 | Modal dialog (1400 x 900) | canvas CG$PAGE_1, block XRAY_IMG_BLK |

There is no search page: the block WHERE is fixed to the caller record.

## 3. Layout
- Hero: P0_MODULE_NAME (build).
- Form region XRAY_IMG_BLK: native Form on XRAY_CNTNR_INSPCTS. It is query only, with key ROWID = P7506_ROW_ID (Per Session).
  - Read-only items: PORT_CD, MFST_NBR, CNTNR_SEQ, XRAY_SCAN_ID, XRAY_IMAGE_FILE_NAME.
  - Hidden items: XRAY_IMAGE_PATH, XRAY_ROW_ID, IMAGE_MESSAGE.
- Region XRAY_IMAGE: Display Image item P7506_XRAY_IMAGE, BLOB returned by SQL `xray_image` of the row (D1). Shown when there is a row and no message.
- Region XRAY_IMAGE_MESSAGE: the Forms text "ملف الصورة غير موجود " followed by the path setting.
- SPSS7505 change: in grid XRAY_IMG_BLK, the column XRAY_SCAN_ID is now a link to 7506 (`RP,7506:P7506_XRAY_ROW_ID:&ROW_ID.`). ROW_ID is URL-safe.

## 8. Processes
| Seq | Name | Code | Condition |
|---|---|---|---|
| BH 10 | PARAMETERS ENTRY | `SPSS7506.PARAMETERS_ENTRY` → P7506_ROW_ID | P7506_XRAY_ROW_ID not null |
| BH 20 | PARAMETERS | FORMS_APX.GET_MODULE_ID | – |
| BH 40 | Initialize form XRAY_IMG_BLK | NATIVE_FORM_INIT | – |
| BH 50 | POST-QUERY | `SPSS7506.POST_QUERY` (PU SHOW_IMAGE) | P7506_ROW_ID not null |

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | READ_IMAGE_FILE(:XRAY_IMAGE_PATH) reads a file when the setting XRAY_IMAGE_PATH (18) is set | Display Image item on the column XRAY_IMAGE (assumed BLOB). The setting and the path are still checked | decision needed (same as SPSS7505 D5) |
| D2 | caller parameters P_CURR_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT / P_CNTNR_SEQ (first row of the container) | URL-safe ROWID of the image row chosen in the 7505 grid (P7506_XRAY_ROW_ID; P0_PAGE_PK of 7505 untouched) | accept at UAT |
| D3 | message box STR.DISPALERT when the file is missing; nothing is shown when the setting or the path is empty | message region; also shown when the setting or the path is empty, or when the BLOB is empty | accept at UAT |
| D4 | P_CNTNR_MRK parameter not used by the block | not converted | – |
| D5 | NATIVE_DISPLAY_IMAGE attributes (01 SQL / 04 query) are not in f345 / f202604 | listed in uncertain.json | check in Page Designer |
