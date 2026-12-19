# SPSS7501 – APEX page specification (step 03)

Form **SPSS7501** – فحص الحاويات (inspection of containers by X-ray, manual inspection, confirmation of results).
Author: Claude Code, 2026-12-09. Package `SPSS7501` version 003 (002: ROWID decode 2026-12-09; 003: review 2026-12-13 -
locked items, list values VARCHAR2, sequence recomputed in PRE-INSERT, see `SPSS7501_review_rules_2026-12-13.md`). Generator `scripts/gen_apex_spss7501.py`.
Export `apex/SPSS7501/f345_spss7501.sql` (imported only through `apex/f203530_full.sql`). Forms version 72.

## 1. Modules and parameters

One form, many menu entries. The process MODULE NAME sets the `SC_PORT_SETTING` rows of the menu entry in the page items
`P7501_P_OPRTN_MODE`, `P7501_P_WORK_MODE` and `P7501_P_DCLTN_MODE`.

| Module | P_OPRTN_MODE | P_WORK_MODE | P_DCLTN_MODE | Operation |
|---|---|---|---|---|
| 5533 | 1 | 2 | 1 | container entry into X-ray |
| 5534 | 2 | 2 | 1 | X-ray selection |
| 5535 | 3 | 1 (automatic) | 1 | X-ray result |
| 5536 | 4 | 2 | 1 | manual inspection |
| 5537 | 5 | 2 | 1 | confirmation of the X-ray result |
| 5538 | 6 | 2 | 1 | confirmation of the manual inspection |
| 6280 | 7 | – | 1 | door inspection |
| 6541 | 8 | 2 | 1 | live means |
| 8918 | 9 | 2 | 1 | investigation (query only, never insert) |
| 6645–6650, 6654 | as above | – | 2 | export |

The caller parameters `P_DCLTN_ISN` and `P_PORT_CD` become the page items `P7501_P_DCLTN_ISN` and `P7501_P_PORT_CD` (Per Session).

## 2. Page layout (page 7501, no search page)

| Seq | Region (Static ID) | Type | Source |
|---|---|---|---|
| 5 | VC_HERO | hero | TITLE |
| 6 | PAGE_MESSAGE | static, when `P7501_PAGE_MESSAGE` is set | MESSAGE / FLASH_ALERT of the page load |
| 8 | SEARCH_BLK | static: SEARCH_CNTNR, CNTNR_COUNT, CLEARED_CNTNRS, button EXECUTE_QUERY | control block SEARCH_BLK |
| 10 | VC | native Form, query only, VSSL_CNTNRS key ROWID | block VC |
| 20 | CG_M_TAB_1 | Tabs Container (Forms tab canvas) | CG$M_TAB_1 |
| 20.10 | CG_M_TAB_1_PAGE_1 (import) | static + read-only grids VBI, SEA_DLVY_ITEMS | tab page 1 |
| 20.20 | CG_M_TAB_1_PAGE_2 (export) | EXPORT_IMPR_NAME + read-only grid E_VSSL_BL_ITEMS | tab page 2 + CNTRL_BLK |
| 20.30 | CG_M_TAB_1_PAGE_3 (transit, when TRNST_NBR is set) | static items | CNTRL_BLK2 |
| 35 | VC_DETAILS | Region Display Selector (Show All, template Tabs Container) | blocks on CG$PAGE_1 |
| 40 | DCLTN_ITEMS (import) | read-only grid | DCLTN_ITEMS |
| 45 | STATS_ITEMS (export) | read-only grid | STATS_ITEMS |
| 50 | VC_INSPCTS | read-only grid, sorted INSPCT_ACTN_SEQ DESC | saved records of VC_INSPCTS |
| 60 | VC_INSPCTS_NEW (when INSPECTION_ALLOWED = Y) | static: the new record + button SAVE_INSPECTION | new record of VC_INSPCTS |

Static LOVs: `LOV_CONTAINER_STORAGE_LOCATIONS`, `LOV_INSPECTION_ACTIONS`, `LOV_INSPECTION_RESULTS` and
`LOV_REINSPECTION_REASONS`. LOV_APX is not changed.

## 3. Processes (order)

**Before Header**

| Seq | Process | Runs when |
|---|---|---|
| 5 | PAGE MESSAGE | always (clears the message) |
| 10 | P0_PAGE_PK CHECK | always |
| 20 | PARAMETERS | always |
| 25 | WHEN-NEW-FORM-INSTANCE | once per entry, while `P7501_FORM_STARTED` is null |
| 30 | CHECK_NEW_CNTNR | no container and automatic work mode |
| 35 | SEARCH_CNTNR KEY-NEXT-ITEM | no container, a mark is set and automatic work mode |
| 40 | P0_PAGE_PK | always |
| 45 | Initialize form VC | always |
| 50 | VC POST-QUERY | always |
| 55 | VBI POST-QUERY | always |
| 60 | DECLARATION POST-QUERY | always |
| 70 | VC_INSPCTS WHEN-CREATE-RECORD | always |
| 100 | ADJ_FUNS | always |
| 110 | HEADER TITLE | always (the build replaces it with MODULE NAME) |

**After Submit**

| Seq | Process | Runs when |
|---|---|---|
| 4 | EXECUTE-FUNCTION | request EXECUTE_FUNCTION |
| 6 | P0_PAGE_PK CLEAR | after CANCEL_CNTNR_XRAY deleted the record |
| 10 | SEARCH_CNTNR KEY-NEXT-ITEM | request EXECUTE_QUERY |
| 20 | VC_INSPCTS PRE-INSERT | request SAVE_INSPECTION |
| 30 | VC_INSPCTS INSERT | request SAVE_INSPECTION |
| 40 | INSPECTION CLEAR | request SAVE_INSPECTION |

The branch then returns to page 7501.

**Validations:** SEARCH_CNTNR VALIDATION and INSPCT_RESULT_CD VALIDATION.

**DAs:**
- SEARCH_CNTNR KEY-ENTER;
- INSPCT_RESULT_CD WHEN-VALIDATE-ITEM;
- INSPCT_RESULT_CD WHEN-LIST-CHANGED;
- SAVE_INSPECTION WHEN-BUTTON-PRESSED, which shows confirm 18-363, then the second confirm of CHK_CONFRM_B4_INSRT;
- one DA per side-menu function (14 functions) plus FUNCTION CONFIRMED.

## 4. Functions (PU EXEC_FUNS)

**Converted:**
- SWITCH_AUTO and SWITCH_MANUAL change the work mode.
- CANCEL_CNTNR_XRAY updates or deletes the record, writes ACTIVITY 20 / 17 / 8, and clears the form after a delete.
- ADD_INTL_RSLT and ADD_INTL_RSLT_S run their pending checks, then show "not converted" (D4).

**Answered "not converted" (D4/D5):** SHOW_OCR, INBOUND_REQ, DSP_DEC_CNTNR_LOV, DSP_CNTNR_DATA_CMPLT,
DSP_CNTNR_DATA_CMPLT_TRNST, PRINT_INSPCT_RESULT, DSP_CNTNR_XRAY_IMG, MOD_CALL_BACK and CD01_DEL_CNTNR_IMG.

## 5. Deviations

| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | Timers CHECK_NEW_CNTNR / GET_TU_CNTNR_MRKTXT; reading the OCR text file and OCRDELETE | Work mode 1: DA `CHECK_NEW_CNTNR TIMER` (page load, 1-line JS `setInterval`, interval P7501_XRAY_TIMER = SPSS7501.XRAY_TIMER_INTERVAL = setting XRAY_TIMER, else 15000 ms) fires the custom event `xraytimer`; DA `CHECK_NEW_CNTNR WHEN-TIMER-EXPIRED` asks SPSS7501.NEW_XRAY_CONTAINER (FOS) and, when the waiting mark differs from SEARCH_CNTNR, sets it and submits EXECUTE_QUERY (Forms clear_form + EXECUTE_QUERY). The OCR text file (client file, TEXT_IO) is not read. | done (user 2026-12-13; JS approved) |
| D2 | WHEN-CREATE-RECORD and WHEN-NEW-RECORD-INSTANCE of VC_INSPCTS both decide the new record | One member that follows the WNRI rules. They differ for auto-selected containers in mode 1. | pending – test |
| D3 | FORM_TRIGGER_FAILURE in VC POST-QUERY (stage checks) | P0_PAGE_PK is cleared, and the APEX-only message c_msg_not_shown is added to the Forms text | approved (user 2026-12-13) |
| D4 | LOV and called forms XRAY_CNTNRS, PENDING_RSLTS, INSPCT_DEC_CNTNR, CNTNR_DATA_CMPLT, CNTNR_TRNST_DATA, OCR_SPSS01, XRAY_CNTNR_IMG_HANG, TMPLT_MOD_CALL | Not converted: the function answers c_msg_not_converted. GLOBAL.EXCEPTION_RESULT_4 is treated as 0. | pending |
| D5 | Report SPSS8956 and PREPARATION_PRINT_DCLTN after commit | SPSS8956 → SPSS8956_ARD (pkg 006): after save P7501_PRINT_URL opened on page load; function PRINT_INSPCT_RESULT opens it (_blank). PREPARATION_PRINT_DCLTN still not converted | SPSS8956 done 2026-12-13; PREPARATION_PRINT_DCLTN pending |
| D6 | FLASH_ALERT (SAS risk message) | Information text in the region PAGE_MESSAGE | approved (user 2026-12-13) |
| D7 | RESULT_COLOR / SET_COLOR | Grid column "لون النتيجة": colour dot per result (parity re-conversion 2026-12-13) | done |
| D8 | SetOwnerName of the X-ray service | Fallback to the user name | pending |
| D9 | CHK_CONFRM_B4_INSRT alert with a continue button | Second JS confirm (P7501_CONFIRM_DIFFERENT = Y) | approved (user 2026-12-13) |
| D10 | GET_PORT_CD with several setting rows | ROWNUM = 1 (SUGGESTION comment in the body) | pending |
| D11 | Relations of DCLTN_ITEMS / STATS_ITEMS (CG$SPSS7501_PROD_GLOBALS) | The declaration of DECLARATION POST-QUERY (`P7501_SDO_DCLTN_ISN`) in the port of the container. VC_INSPCTS DEFAULT_WHERE of mode 5 (only rows of the caller's declaration) is not applied: the history shows every row of the container. DUTY_TYPE is shown as its code. | pending – check with data |

Forms oddities are kept as they are and flagged with SUGGESTION comments in the body:
- KEY-NEXT-ITEM passes a NULL port to GET_DCLTN_FROM_CNTNR_MARK.
- The mode 4 branch of VC POST-QUERY can never run.
- The export status checks read SEA_DLVY_ITEMS.DCLTN_STA_CD, which is always empty.

POST-INSERT CHECK_NEW_CNTNR is not converted, because Forms never uses its result.

| D12 | SEARCH_BLK.MFST_ROUTES (button → LOV form LOV_MFST_ROUTES, routes of the BL of the current VBI row) | Read-only grid `MFST_ROUTES` "المسار" in tab page 1 under the items: the routes of **every** BL of the container, with the BL sequence, sorted by BL + ORDER_SEQ (no per-row button in a read-only grid). | accepted (user 2026-12-13) |
| D13 | Forms Hint (status-bar help) of the items | Not shown: the user withdrew the Inline Help Text (2026-12-13); `inline_help()` stays in the generator, switched off. | withdrawn (user 2026-12-13) |

## 6. Administration (before import)

- Compile `plsql/SPSS7501/spss7501_spec.sql` and `spss7501_body.sql` as LIB_APX_USR. Grant LIB_APX_USR direct access to:
  - the tables VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, VSSL_BL_ITEMS, VSSL_BLS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, IMPORTERS, DCLTN_STATUS, DCLTN_ITEMS, STATS_ITEMS, COUNTRIES, FORIEGN_PORTS, MEASURE_UNITS, TARIFF_DETAILS, CNTNR_TYPES, CG_REF_CODES, XRAY_CNTNR_INSPCTS, SC_PORT_SETTING, SC_USERS and the transit tables;
  - the packages ACTIVITY_DB and CONSTS (CONSTS.GET_CONST_VAL);
  - the X-ray web-service access (ACL for XRAYHOST).
- Menu roles: the modules in section 1 are rows of SC_SYSTEM_OBJECTS, and access is granted per module.

## 7. Trace

`work/SPSS7501/digest.txt` → package SPSS7501 001 → generator → export (selfcheck: no problems) → full build
(SPSS7501 version 72, page 7501 footer date 09-12-2026 01:37).


## LOV_CNTNRS_INSP (2026-12-13)

Button SEARCH_BLK.INSP_LOV (LOV form LOV_CNTNRS_INSP) = Popup LOV item `P7501_SEARCH_INSP_CNTNR` "قائمة الحاويات" on shared LOV `LOV_CNTNRS_INSP` (`LOV_APX.LOV_CNTNRS_INSP(P_PORT_ITEM => 'P7501_P_PORT_CD', P_DCLTN_ISN_ITEM => 'P7501_P_DCLTN_ISN')`, LOV_APX 046, same WHERE as the LOV form block, R = D = CNTNR_MRK). Hidden by page-load DA `INSP_LOV HIDE` unless `P7501_INSP_LOV_VISIBLE = 'Y'` (WHEN-NEW-FORM-INSTANCE, more than one container). DA `SEARCH_INSP_CNTNR WHEN-BUTTON-PRESSED` (2-line JS): copies the mark into `P7501_SEARCH_CNTNR` and submits `EXECUTE_QUERY`, as `:SEARCH_CNTNR := :GLOBAL.CNTNR_MRK; EXECUTE_QUERY`. Removed from D4.

## Parity re-conversion (2026-12-13)

`scripts/forms_parity.py SPSS7501`: 69 visible Forms items, 1 explained difference (INSPCT_RESULT_CD: enabled by
WHEN-NEW-RECORD-INSTANCE in the modes 3-7, locked by DA INSPCT_RESULT_CD LOCK otherwise).

| Forms | Was | Now |
|---|---|---|
| VC_INSPCTS.INSPCT_ACTN_DATE / INSPCT_ACTN_TIME (new record) | only in the history grid | locked items of "عملية فحص جديدة", Before Header computations (Cur_Hij_Date as Hijri text, SYSDATE HH:MI, 12 hours as the Forms mask hh:mi - finding 4, user 2026-12-13) |
| VC_INSPCTS.RESULT_COLOR (PU SET_COLOR) | missing | history grid column "لون النتيجة": colour dot per result (0 yellow / gray by status, 1 / 3 green, 2 red, 4 orange, 5 black), Display Only Format HTML |
| SEARCH_BLK.MFST_ROUTES | missing | grid MFST_ROUTES (D12) |
| SEARCH_BLK.INSP_LOV | not converted (D4) | Popup LOV P7501_SEARCH_INSP_CNTNR (LOV_APX 046) |
| CNTNR_COUNT, CLEARED_CNTNRS, MEAN_SHPMT_TYPE_CD, L_CNTT_CNTNR_TYPE, ACTL_QTY, ACTL_WGT, EXPORT_IMPR_NAME, TRNST_NBR, TRNST_DT, TRNST_STATUS, GOODS_DES | typeable Text Fields | locked (`readonly tabindex="-1" style="pointer-events:none"`) |
| SEARCH_BLK.SEARCH_CNTNR Maximum Length 200 | 25 | 200 |

## LOV forms of D4 converted (2026-12-13)

| Forms LOV form | APEX |
|---|---|
| LOV_XRAY_CNTNRS | Popup LOV `P7501_SEARCH_XRAY_CNTNR` (LOV_APX 047 `LOV_XRAY_STATION_CNTNRS`), automatic work mode only; choice → SEARCH_CNTNR + EXECUTE_QUERY |
| LOV_CNTNR_DATA_CMPLT | Region `CNTNR_LISTS` (hidden, shown by function DSP_CNTNR_DATA_CMPLT): Hijri FROM/TO dates (today-30 .. today) + Popup LOV `P7501_SEARCH_CMPLT_CNTNR` (LOV_APX 047 `LOV_CNTNR_DATA_CMPLT`) |
| LOV_CNTNR_TRNST_DATA | Same region, Popup LOV `P7501_SEARCH_TRNST_CNTNR` (LOV_APX 047 `LOV_CNTNR_TRNST_DATA`); sets `P7501_EXCEPTION_RESULT_4` = 1 (Per Session) passed to `VC_INSPCTS_WHEN_CREATE_RECORD` |
| LOV_XRAY_CNTNR_IMG_HANG | Modal dialog page 750102: read-only IG with row selector, PB_OK → `SPSS7501.HANG_XRAY_IMAGES` (status 9 + activity 29), opened by function CD01_DEL_CNTNR_IMG |

Package SPSS7501 004 (members above), LOV_APX 047.

**D14 (deviations of this conversion, to confirm):**
- LOV_CNTNR_DATA_CMPLT does not return the mark to the caller in Forms (its COPY_SELECTED_VALUES sets no global); APEX fills SEARCH_CNTNR and queries.
- LOV_XRAY_CNTNR_IMG_HANG: the caller passes no station, so every station's waiting images are listed (as Forms); the Forms POST-QUERY that blanks repeated marks is not copied.
- `EXCEPTION_RESULT_4` stays 1 until the session ends or the transit list is not used again (as the Forms global).

Still open in D4 (LOV_PENDING_RSLTS converted 2026-12-15, dialog 750104): LOV_INSPCT_DEC_CNTNR and ocr_SPSS01 (XML not available), report SPSS8956 (D5).

## LOV_INSPCT_DEC_CNTNR (2026-12-13)

Function DSP_DEC_CNTNR_LOV → modal dialog 750103 `LOV_INSPCT_DEC_CNTNR` (read-only IG of SEA_DLVY_ITEMS of the declaration whose container is sent for inspection; POST-QUERY lookup as outer joins). `CALL_FUNCTION` gets `P_SDO_DCLTN_ISN` (package 005, v004 in rollback). PB_OK only sets `:GLOBAL.PRCSD_ITEM_SEQ`, which SPSS7501 does not use, so the dialog has a close button only. The Forms ORDER BY PRCSD_ITEM_SEQ is not set as column sorting yet (user can sort the column).

Remaining in D4: ocr_SPSS01 (full update form with images) and report SPSS8956 (RDF → SPSS8956_ARD) — each its own session (CLAUDE.md §6.3); LOV_PENDING_RSLTS likewise.

## Report SPSS8956 (2026-12-13)
| D | Forms / RDF | APEX | Status |
|---|---|---|---|
| D15 | RDF stamp images B_20 / B_24 / B_21 / B_23 (Oracle Reports internal image format) | text stamp with the result meaning, green / red by the same format triggers | to confirm |
| D16 | AfterPForm COPIES = SC_PORT_SETTING X-RAY-PRINT-RESULT; DESTYPE PRINTER | one PDF in a new tab (window.open on page load after the save - the browser may block the popup), copies chosen when printing | to confirm |
| D17 | TMPLT_MOD_CALL report name / number for PRINT_INSPCT_RESULT | title 'تقرير نتيجة فحص الحاوية بالأشعة' (SC 5903), report no empty | to confirm |

LOV_APX 048 (2026-12-13): LOV_CNTNR_DATA_CMPLT / LOV_CNTNR_TRNST_DATA rendering error fixed (the last-inspection subquery was passed to HIJRI_TEXT_SQL, DBMS_ASSERT.QUALIFIED_SQL_NAME → ORA-44004). HIJRI_TEXT_SQL takes a column name only.

## Search page 750101 SPSS7501_SEARCH (user decision 2026-12-13) — addition, Forms has no search screen

- Rows: containers of `VSSL_CNTNRS` in port `:P_CURR_PORT_CD` with a `VSSL_CNTNR_INSPCTS` row; columns mark (link), manifest, manifest date (Hijri), container seq, last action seq / date / action / result (names from the page's static lists). No ORDER BY, no grid sorting (rule 3c); every row on opening + one optional search text (rule 3b).
- Row link: `f?p=...:7501:...:SEARCH_LINK:...:P0_PAGE_PK:P7501_SEARCH_CNTNR:&CNTNR_MRK.` - clears only P0_PAGE_PK, sets the mark; the Before Header process `SEARCH_CNTNR KEY-NEXT-ITEM` now also runs on request SEARCH_LINK, so the Forms checks (modes, stage, D3 message) still apply.
- 2026-12-13 (ORA-01652 TEMP / ORA-12801 on opening, whole table): the list is limited to an inspection period P750101_FROM_DATE / TO_DATE (Hijri, default today-30 .. today, Before Header process INSPECTION PERIOD); last action by NOT EXISTS a later INSPCT_ACTN_SEQ instead of a correlated MAX over the whole table. Needs an index on VSSL_CNTNR_INSPCTS (PORT_CD, INSPCT_ACTN_DATE) to be fast - DBA to check.

## Opening from the menu (2026-12-13, user)
- Application process MODULE NAME (`scripts/module_name.py`, `MENU_RESET_FORMS = ['SPSS7501']`): a menu link (SYSOBJ_ID of this form) clears the page cache of 7501 and P0_PAGE_PK, so the page opens empty; reloads after save / functions keep the record.
- Package 006: `SEARCH_CNTNR_KEY_NEXT_ITEM` no longer raises (FORMS_APX.FORM_TRIGGER_FAILURE) for "not selected" / "wrong stage": `apex_error.add_error` in the notification + RETURN with P_PAGE_PK NULL, so the page still opens.
- 2026-12-14: BH process PARAMETERS INITIAL VALUES (seq 22) = Forms ParameterInitializeValue (OPRTN 1, WORK 0, DCLTN 0) when MODULE NAME did not know the module (page opened without SYSOBJ_ID / P7501_MODULE_ID).

## Search page 750101 = three lists (user request 2026-12-14)
The search Popup LOVs `P7501_SEARCH_INSP_CNTNR` (LOV_CNTNRS_INSP) and `P7501_SEARCH_XRAY_CNTNR` (LOV_XRAY_STATION_CNTNRS) are removed, with their DAs and shared LOVs. Page 750101 is one UNION ALL with a column "القائمة":
1. "فحص في الفترة" - containers of the user's port with an inspection action in the period (last action);
2. "حاويات البيان المحالة للفحص" - LOV form LOV_CNTNRS_INSP, only when SPSS7501 was opened for a declaration (P7501_P_DCLTN_ISN);
3. "تنتظر نتيجة الأشعة على الجهاز" - LOV form LOV_XRAY_CNTNRS, only in the automatic work mode (station XRAY_WS_ID2, status XRAY_REC_STATUS).
The caller values are copied into hidden items P750101_DCLTN_ISN / PORT_CD / WORK_MODE / WS_ID / REC_STATUS by the Before Header process INSPECTION PERIOD. LOV_APX functions LOV_CNTNRS_INSP and LOV_XRAY_STATION_CNTNRS stay in the package, unused by pages.
- 2026-12-14 package 007: ADJ_FUNS returns the codes separated by ',' (f345 Page Functions list splits by ','; it returned ':A:B:', so no function matched).
- 2026-12-14 package 008: function DSP_CNTNR_XRAY_IMG opens page 7505 (SPSS7505, module 5855) with P7505_P_MFST_PORT_CD / TYPE / NBR / DT (Hijri) / CNTNR_SEQ and request CALLER_PARAMETERS (SCREEN ENTRY RESET keeps URL items for that request, scripts/screen_entry_reset.py).

## Dialog 750104 LOV_PENDING_RSLTS (2026-12-15, package 010, LOV_APX 049)
Functions ADD_INTL_RSLT / ADD_INTL_RSLT_S: `CALL_FUNCTION` runs the EXEC_FUNS checks (result enterable 18-75, CHK_PENDING_RSLT(_SPRVSR) 1/2/3) and on 0 opens modal 750104 with P750104_P_PAGE_PK / P_OPRTN_MODE / P_WORK_MODE (PU CALL_PENDING_RSLTS_LOV). Static region CTR_BLK: RESULT_CD (Select List, shared LOV `LOV_PENDING_RESULTS` = `LOV_APX.REFERENCE_CODES(INSPCT_RESULTS, P_VALUES_ITEM => P750104_RESULT_LIST)`), REINSPCT_RSNS (static LOV_REINSPECTION_REASONS), REMARKS, INTRNL_INSPCT_REMARKS (200), buttons BTN_SND (label &P750104_SEND_LABEL.) / إلغاء.
- BH `WHEN-NEW-FORM-INSTANCE` → `SPSS7501.PENDING_RESULTS_PARAMETERS`: list '4' + label 'ارسال النتيجة' + REINSPCT locked (no declaration, RETRN_XRY_NO_DECLAR, no bound request); mode 3 '1,2,4,8'; mode 4 '1,2,4' + locked; else '1,2,4'.
- DA `RESULT_CD WHEN-LIST-CHANGED`: unlock REINSPCT_RSNS, clear it unless 4. DA `BTN_SND`: confirm 18-363 in mode 3, submit BTN_SND.
- AS `BTN_SND WHEN-BUTTON-PRESSED` → `SPSS7501.SEND_PENDING_RESULT` (SEND_RESULT_APPROVAL / SEND_RESULT_APPR_SPRVISR + INSERT_AUTO_INSPCT(_SPRVISR) + CHK_B4_SENDING_SEA(_SPRVISR), X-ray setAWSResultCall), then Close Dialog with the message.
- Page 7501 DA `LOV_PENDING_RSLTS DIALOG CLOSED` (dialog 750104 only) triggers `xraytimer` = GET_NEXT_PEND_CNTNR (CHECK_NEW_CNTNR in the automatic work mode).

| D | Forms | APEX | Status |
|---|---|---|---|
| D18 | Land (P_PORT_TYPE 3) and air (4) branches, CHK_B4_SENDING / _AIR, XRAYHOST_VHCL, SWITCH_WORK_MODE, CHECK_NEW_VHCLS | not converted: SPSS7501 always passes P_PORT_TYPE 1 | accepted by design - confirm |
| D19 | P_DCLTN_ISN / P_DCLTN_DT / P_MFST_PORT_CD from the current SEA_DLVY_ITEMS record, P_REQ_CNT from the current VBI record | first record (PRCSD_ITEM_SEQ / BL_SEQ, ITEM_SEQ order), read again by the package | to confirm |
| D20 | FORMS_DDL('COMMIT') after the X-ray web service, the request and the log; alerts shown one by one | one transaction committed by the page process; the texts joined in the Close Dialog message; confirm 18-363 asked before the submit (Forms asks it after the remaining / payment / reinspection checks) | to confirm |
| D21 | Mode 4 result 4: INSERT_AUTO_INSPCT_SPRVISR then (EXIT_FORM deferred to the end of the trigger) the supervisor request continues | kept as Forms: the remarks check and the stage-8 request still run after the automatic action | to confirm |
| D22 | :GLOBAL.IS_CNTNR_DELETED := 1 when the image was cancelled on the station | message + failure only (SPSS7501 does not read the global) | accepted |
| D23 | INTRNL_INSPCT_REMARKS visible / enterable set in mode 4 only | always visible and enterable (the item has no Visible = No in the XML) | as Forms |
| D24 | Forms 77: DSP_CNTNR_DATA_CMPLT_BZMS calls LOV form LOV_CNTNR_BZMS_DATA (BZMS containers with complete data) | converted 2026-12-17: Popup LOV P7501_SEARCH_BZMS_CNTNR in region CNTNR_LISTS (LOV_APX 061 LOV_CNTNR_BZMS_DATA; port = setting PORT_CD as the LOV form; ticket / BL of the first BZMS BL, where Forms SELECT DISTINCT INTO leaves them empty for two BLs); choice -> SEARCH_CNTNR + EXCEPTION_RESULT_4 = 1 + EXECUTE_QUERY | done - confirm the first-BL rule |

2026-12-15: ocr_SPSS01 converted → modal dialog 750105 (pkg 011: CALL_FUNCTION SHOW_OCR with P_SEARCH_CNTNR, USED_FLAG_CHECKBOX_CHANGED, OCR_CNTNR_IMAGES_SAVE_ROW; static LOV LOV_OCR_USED_FLAG). Spec: analysis/ocr_spss01/ocr_SPSS01_apex_page_spec.md (D1-D5 open). Still open in D4: INBOUND_REQ, MOD_CALL_BACK.

2026-12-17 (pkg 013): XML updated to Forms version 77 - selection result 9/8 + new text, export pending result PENDING_RSLT_EXP (POST-QUERY, result checks, PRE-INSERT, function ADD_INTL_RSLT_EXP -> dialog 750104 with the STATS_DCLTNS declaration), INBOUND_SEA (BZMS checks, then D4 like INBOUND_REQ), DSP_CNTNR_DATA_CMPLT_BZMS (D24).
forms_parity (Forms 77): the 57 new lines are the template blocks LSIDE (FN1-FN50 = Page Functions drawer), TITLE (hero / P0_MODULE_NAME / version badge), TOOLBAR (f345 page buttons) and EDI_MSG (not used in APEX); the XML now carries them visible. Covered by f345, no page item.
