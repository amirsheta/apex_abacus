# SPSS2150 – APEX Page Specification (step 03)

- **Form:** SPSS2150 (طلبات إغلاق الحاويات) → application **203530**, pages **2150** (`SPSS2150`) and **215001** (`SPSS2150_SEARCH`), page group `SPSS`
- **Package:** `SPSS2150` 001 · **Generator:** `scripts/gen_apex_spss2150.py` · **Export:** `apex/SPSS2150/f345_spss2150.sql`
- **Author / date:** Claude Code, 2026-11-30 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2150 | SPSS2150 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS2150.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |
| 215001 | SPSS2150_SEARCH / SPSS2150-SEARCH | modal 1800×800 (page 0 SEARCH) | PU CALL_ISN_LOV (general LOV form on CNTNR_CLOSING) |

## 2. Page 2150 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`CNTNR_CLOSING_HERO`) | Static, Hero | OLB TITLE → hero title `FORMS_APX.HEADER_TITLE` (default «طلبات إغلاق الحاويات») |
| 10 | طلب إغلاق الحاوية (`CNTNR_CLOSING`) | native Form region on CNTNR_CLOSING, key ROWID, edit operations **u**, template Interactive Report, `zatca-forms cg-form cg-card` | block CNTNR_CLOSING |
| 20 | مستندات طلب اغلاق حاوية (`CNTNR_CLOSING_DOC`) | read-only Interactive Grid, template Standard, `cg-card cg-grid`, shown while a request is open | block CNTNR_CLOSING_DOC |

## 3. Items

| Item | Type | Label | Rule | Source |
|---|---|---|---|---|
| P2150_PORT_CD | Number Field (4) | رمز الجمرك | typed only while no request is open (query key) | CNTNR_CLOSING.PORT_CD |
| P2150_PORT_NAME | Display Only | اسم الجمرك | POST-QUERY / PORT_CD WHEN-VALIDATE-ITEM | non-database |
| P2150_CNTNR_CLOSING_ISN | Number Field (5) | رقم الطلب | query key; typed number → EXECUTE_QUERY | CNTNR_CLOSING.CNTNR_CLOSING_ISN |
| P2150_CNTNR_CLOSING_DT | Text Field (Hijri, placeholder) | تاريخ الطلب | required, Hijri check, updatable (read only while no request) | CNTNR_CLOSING.CNTNR_CLOSING_DT |
| P2150_CNTNR_MRK | readonly Text Field | رقم الحاوية | – | CNTNR_CLOSING.CNTNR_MRK |
| P2150_CLOSING_REQ_STAT | Select List `LOV_CLOSING_REQ_STAT`, default 1 | حالة الطلب | read only unless the stored status is 1 (`CLOSING_REQ_STAT_IS_READ_ONLY`) | CNTNR_CLOSING.CLOSING_REQ_STAT |
| P2150_REP_NBR / REP_NAME | readonly Text Field / Display Only | وكيل الشحن / اسم الوكيل | POST-QUERY | CNTNR_CLOSING.REP_NBR |
| P2150_MFST_NBR / MFST_DT / MFST_TYPE | Display Only | رقم / تاريخ / نوع المانفيست | POST-QUERY (last open manifest of the container) | non-database |
| P2150_REQ_REASON | Text Field (60) | سبب طلب الاغلاق | read only unless stored status 1 | CNTNR_CLOSING.REQ_REASON |
| P2150_REQ_REJECT_REASON | Text Field (60) | سبب رفض الطلب | read only unless stored status 1; locked unless status 3; required for 3 | CNTNR_CLOSING.REQ_REJECT_REASON |
| P2150_ROW_ID, REQUEST_EXISTS (N), RECORD_CHANGED (N), MODULE_ID, HERO_TITLE, HIJRI_DATE_FORMAT | Hidden | – | f345 / flags | – |

Grid CNTNR_CLOSING_DOC: `ROW_ID` (key), `DOC_SEQ` (رقم الملف), `SHOW_DOC_BTN` (link «عرض المستند» → `&DOC_URL.`, new tab),
`DOC_URL` (hidden, `SPSS2150.DOCUMENT_URL(P_CURR_PORT_CD, DOC_PATH)`). Query: the documents of the open request.

Search page 215001: hidden `P215001_P_PORT_CD` (= P2150_PORT_CD, process PARAMETERS), search text `P215001_SEARCH`;
grid columns CNTNR_CLOSING_ISN (link → page 2150 with P0_PAGE_PK = URL-safe ROWID), CNTNR_CLOSING_DT (Hijri text),
CNTNR_MRK, hidden PORT_CD. Every row on opening, no sorting (CLAUDE.md 4c.3b / 3c).

## 4. Page 0 toolbar

`SAVE` (حفظ) saves the open request; `CREATE` and `DELETE` are refused (`PRE_INSERT` / `PRE_DELETE` messages: Insert /
Delete Allowed = false); `SEARCH` → 215001; `CLEAR` = KEY-CLRFRM; `FUNCS` → no function.

## 6. Shared components (new)

LOV `LOV_CLOSING_REQ_STAT` (`LOV_APX.REFERENCE_CODES(P_DOMAIN => 'CLOSING_REQ_STAT')`, no LOV_APX change). No application
item, no Text Message (the FK texts of ON-ERROR are the server message itself).

## 7. Validations (request SAVE, a request open)

| Name | Code |
|---|---|
| CNTNR_CLOSING_DT REQUIRED | `FORMS_APX.REQUIRED_VALIDATION` |
| CNTNR_CLOSING_DT VALIDATION | `SPSS2150.CNTNR_CLOSING_DT_VALIDATION` (FORMS_APX.HIJRI_DATE_ERROR) |
| REQ_REJECT_REASON VALIDATION | `SPSS2150.REQ_REJECT_REASON_VALIDATION` – status 3 needs a reason «يجب إدخال سبب الرفض» |

## 8. Processes (page 2150)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 20 | P0_PAGE_PK CHECK | `SPSS2150.P0_PAGE_PK_CHECK` | – |
| Before Header 40 | PARAMETERS | `FORMS_APX.GET_MODULE_ID` | – |
| Before Header 70 / 80 | P0_PAGE_PK / Initialize form | `:P2150_ROW_ID := :P0_PAGE_PK` / NATIVE_FORM_INIT | – |
| Before Header 82 | POST-QUERY | `SPSS2150.POST_QUERY(...)` | a request open |
| Before Header 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE` | – |
| After Submit 5 | EXECUTE-QUERY | `:P0_PAGE_PK := SPSS2150.PRE_QUERY(...)` | request EXECUTE_QUERY |
| After Submit 10 | PRE-INSERT | `SPSS2150.PRE_INSERT` (refused) | request CREATE |
| After Submit 20 | PRE-UPDATE | `SPSS2150.PRE_UPDATE(...)` (change check, reject-reason rule, container close + movements) | SAVE, request open |
| After Submit 30 | PRE-DELETE | `SPSS2150.PRE_DELETE` (refused) | request DELETE |
| After Submit 40 | Process form | NATIVE_FORM_DML (update), «تم الحفظ بنجاح» | SAVE, request open |
| After Submit 50 | SEND_TO_TABADUL | `SPSS2150.SEND_TO_TABADUL` (message of the Tabadul result) | SAVE and P2150_RECORD_CHANGED = Y |

Computation (Before Header): `P2150_HIJRI_DATE_FORMAT := FORMS_APX.HIJRI_DATE_FORMAT`. Page 215001: `CLEAR SEARCH`, `PARAMETERS`.

## 10. Dynamic actions (page 2150)

| Name | Event | Actions |
|---|---|---|
| PORT_CD WHEN-VALIDATE-ITEM | change of P2150_PORT_CD (not null) | FOS `PORT_CD_WHEN_VALIDATE_ITEM` → P2150_PORT_NAME |
| CNTNR_CLOSING_ISN WHEN-VALIDATE-ITEM | change of P2150_CNTNR_CLOSING_ISN (not null) | FOS `CLOSING_ISN_VALIDATE_ITEM` → P2150_REQUEST_EXISTS; Submit EXECUTE_QUERY (Y) / search dialog (M, one-line JS) |
| CNTNR_CLOSING_DT WHEN-VALIDATE-ITEM | change (not null) | FOS `FORMS_APX.CHECK_ERROR(SPSS2150.CNTNR_CLOSING_DT_VALIDATION(...))` |
| CLOSING_REQ_STAT WHEN-LIST-CHANGED | change + page load; client condition = 3 | TRUE: unlock REQ_REJECT_REASON; FALSE: lock it (lock_items one-line JS, never Disable) |

## 12. Branch

After processing → page 2150 with `#SUCCESS_MSG#` (P0_PAGE_PK kept: Forms stays on the request).

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | query on entry: every request of every port, browsed with next / previous record | page opens empty: page 0 SEARCH (215001, every request) or a typed request number |
| D2 | SEND_TO_TABADUL in PRE-UPDATE, before the row is updated | process after "Process form" (only a saved answer is sent); still only for a changed record |
| D3 | `FORMS_DDL('commit')` after every container movement | no commit in the package: the page commits once |
| D4 | Tabadul alert, then the Forms commit message | the Tabadul text is the success message |
| D5 | SHOW_DOC_BTN: HOST `cmd /c start <share path>` | link to the `file:` URL in a new tab – open question O1 |
| – | kept as Forms | CNTNR_CLOSING_DT updatable for every request; each change re-sends the answer to Tabadul |

JavaScript (CLAUDE.md 4c.2): 3 one-line actions – search dialog (as SPSS2130) and lock / unlock (lock_items).

## 14. Traceability (Forms object → APEX)

