# SPSS1900 – APEX 21.2 Page Specification (step 03)

- **Form:** SPSS1900 (module `SPSS1900`, title "CR1989", no module description) – متغيرات رسوم الأرضيات (table
  `STRG_FEES_SETTINGS` by port; Arabic title = assumption, inventory §15 #1)
- **Application:** **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`); reuses the page group
  `SPSS` of the SPSS1100 export; creates the LOVs `LOV_SD_PORTS` (first use in 203530) and `LOV_FIELD_DATATYPE`
- **Package:** `SPSS1900` version 001 (`plsql/SPSS1900/`), logic report `analysis/SPSS1900/SPSS1900_logic_extraction.md`;
  no change to `LOV_APX` (existing functions `LOV_SD_PORTS`, `REFERENCE_CODES`) / `FORMS_APX`
- **Standard:** f345 (`apex/Reference/f345.sql`), CLAUDE.md §4a–§4d, `docs/f345_reference_standard.md`
- **Design data:** `scripts/gen_apex_spss1900.py`; this file is rendered from it by `work/SPSS1900/step03/build_spec.py`,
  the traceability (§14) and `registry/SPSS1900_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-29 by Claude Code.

## 0. Decisions that shape the page

| # | Decision | Reason / source |
|---|---|---|
| 1 | **One record per page.** The Forms block shows 10 settings of the port chosen in the control block `SC_PORTS`; page 1900 is a native **Form** region on one setting (key **ROWID** = `P0_PAGE_PK`), the search page **190001** lists the settings, filtered by port, and opens one | user decision 2026-11-29 for multi-record code tables (SPSS1200 – SPSS1800): the page 0 toolbar CREATE / SAVE / DELETE works on one key |
| 2 | **SC_PORTS.PORT_CD = item `P1900_PORT_CD` on the column PORT_CD** (Popup LOV `LOV_SD_PORTS`, required) + `P1900_PORT_NAME` (Display Only); on page 190001 it is the port filter `P190001_PORT_CD` (empty = every port, as the WHERE clause `... OR :SC_PORTS.PORT_CD IS NULL`) | PRE-INSERT / PRE-UPDATE copy SC_PORTS.PORT_CD into the row, the WHERE clause filters by it; the hidden STRG_FEES_SETTINGS.PORT_CD has no other role |
| 3 | Main page **1900** `SPSS1900`, search page **190001** `SPSS1900_SEARCH` (modal 1800×800), page group `SPSS` (id 8110000000010, from SPSS1100) | f345 standard §3; application plan |
| 4 | Operations `i:u:d`; `STRG_FEE_STNG_ISN` is a Hidden column filled by process `PRE-INSERT` (`GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'STRG_FEE_STNG_SEQ')`) | block comment (ISN SEL only), PRE-INSERT |
| 5 | START_DATE / END_DATE → **Date Picker** (`NATIVE_DATE_PICKER_JET`, format `DD-MM-YYYY` = Forms mask); the package takes DATE parameters, the page passes `TO_DATE(:P1900_X, 'DD-MM-YYYY')` | Forms calendar KEY-LISTVAL / KEY-F4 (intrface) |
| 6 | Pop list → Select List `SETTING_DATATYPE` on `LOV_FIELD_DATATYPE` (CG_REF_CODES FIELD_DATATYPE), required, no null entry, default 1; check box `REC_STATUS` → Checkbox (1 / 0, default 1) | CGDV$POPULATE_DYNAMIC_LISTS; item properties |
| 7 | Item triggers → DA (FOS, CLAUDE.md §4a) + validation at save: `SETTING_NAME` (English characters, UPPER), `START_DATE` / `END_DATE` (end before start: one validation `END_DATE VALIDATION`, the same condition), `SETTING_VALUE` (digits / date by data type; dd-mm-yyyy). The name / port / start date duplicate is a **warning** (`FORMS_APX.MESSAGE`, as Forms PUSH 'W'); at save the unique key `OCO_4790756` refuses it (Text Message) | WHEN-VALIDATE-ITEM triggers, CGUV$CHK_OCO_4790756 |
| 8 | `SETTING_VALUE_VALIDATION` also accepts the stored form dd-mm-yyyy (Forms checks a changed item only; APEX validates every submit) | **deviation, inventory §15 #3** |
| 9 | `PRE-UPDATE`: a setting with START_DATE before SYSDATE cannot be changed (`SPSS1900.PRE_UPDATE`, kept with SYSDATE) | STRG_FEES_SETTINGS.PRE-UPDATE |
| 10 | Delete = page 0 DELETE (f345 Confirm) → `Process form - DELETE` → `P0_PAGE_PK` cleared; no check in the form | FORM.KEY-DELREC (NIB.KEY_DELREC) |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| SC_PORTS | control block: port code (LOV form LOV_SD_PORTS), LOV button, port name | item `P1900_PORT_CD` / `P1900_PORT_NAME` of the record; port filter region `SC_PORTS` on page 190001 – decision 2 |
| STRG_FEES_SETTINGS | base table, 10 records shown, insert / update / delete, WHERE = port, ORDER BY SETTING_NAME, START_DATE | Form region on page 1900 (one record) + search IG on page 190001 – decision 1 |
| TITLE, EDI_MSG, LSIDE, TOOLBAR | OLB / NIB frame | f345 page template, hero region, page 0 toolbar, FUNCS drawer; EDI ticker dropped |

## 2. Pages

| Page | Name / alias | Mode | Template / class | Source |
|---|---|---|---|---|
| 1900 | SPSS1900 / SPSS1900 | Normal, protection C, Warn on Unsaved Changes = Yes | Zatca-Minimal_No_Navigation, `zf` | window CGSO$WINDOW_1, canvas CG$PAGE_1 |
| 190001 | SPSS1900_SEARCH / SPSS1900-SEARCH | Modal 1800×800, protection C | theme dialog, `zf` | SC_PORTS + Enter-Query / Execute-Query (page 0 SEARCH) |

## 3. Regions

| Page | Region (static id) | Type / template | Source |
|---|---|---|---|
| 1900 | الهيدر (`STRG_FEES_SETTINGS_HERO`) | Static HTML, `cg-hero`, icon `fa-sliders`, title `&P1900_HERO_TITLE.` (default "متغيرات رسوم الأرضيات") | OLB block TITLE |
| 1900 | متغيرات رسوم الأرضيات (`STRG_FEES_SETTINGS`) | Form, table `STRG_FEES_SETTINGS`, ROWID, `i:u:d`, Interactive Report template, `zatca-forms cg-form cg-card` | blocks SC_PORTS + STRG_FEES_SETTINGS |
| 190001 | بحث (`SC_PORTS`) | Static, port `P190001_PORT_CD` (Popup LOV) + text `P190001_SEARCH` + buttons SEARCH / CLEAR | SC_PORTS + Enter-Query criteria |
| 190001 | متغيرات رسوم الأرضيات (`STRG_FEES_SETTINGS_SEARCH`) | read-only IG, lazy loading, every row on opening (process `CLEAR SEARCH`); link `SETTING_NAME` → page 1900 | block query (port filter, ORDER BY) + port name and list meanings |

Search grid query (Page Items to Submit `P190001_PORT_CD,P190001_SEARCH`):

```sql
-- the port filter of SC_PORTS (block WHERE clause PORT_CD = :SC_PORTS.PORT_CD OR :SC_PORTS.PORT_CD IS NULL) and one
-- search text over every shown column; every row while both are empty (user request 2026-11-26).
-- Block ORDER BY SETTING_NAME, START_DATE (here after the port, as rows of every port can be shown).
SELECT x.*
  FROM (SELECT TRANSLATE(ROWIDTOCHAR(sfs.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space
               sfs.port_cd, sdp.port_name, sfs.setting_name, sfs.setting_description,
               TO_CHAR(sfs.start_date, 'DD-MM-YYYY') AS start_date, TO_CHAR(sfs.end_date, 'DD-MM-YYYY') AS end_date,
               dt.rv_meaning AS setting_datatype_name, sfs.setting_value, st.rv_meaning AS rec_status_name
          FROM strg_fees_settings sfs, sd_ports sdp, cg_ref_codes dt, cg_ref_codes st
         WHERE sdp.port_cd (+) = sfs.port_cd
           AND dt.rv_domain (+) = 'FIELD_DATATYPE' AND dt.rv_low_value (+) = TO_CHAR(sfs.setting_datatype)
           AND st.rv_domain (+) = 'REC_STATUS' AND st.rv_low_value (+) = TO_CHAR(sfs.rec_status)
           AND (:P190001_PORT_CD IS NULL OR sfs.port_cd = :P190001_PORT_CD)) x
 WHERE (:P190001_SEARCH IS NULL OR INSTR(UPPER(x.port_cd || '|' || x.port_name || '|' || x.setting_name || '|' ||
                   x.setting_description || '|' || x.start_date || '|' || x.end_date || '|' || x.setting_datatype_name
                   || '|' || x.setting_value || '|' || x.rec_status_name), UPPER(TRIM(:P190001_SEARCH))) > 0)
 ORDER BY x.port_cd, x.setting_name, TO_DATE(x.start_date, 'DD-MM-YYYY')
```

## 4. Items (page 1900)

Canvas order. `PORT_NAME` is a non-database Display Only item set by the FOS of `PORT_CD WHEN-VALIDATE-ITEM` and by the
Before Header process of the same name (as SPSS1700 `CRTY_ARBC_NAME`); every database item is entered by the user, so no
readonly Text Field is needed (CLAUDE.md §4c 3b).

| Item | Type | Label | Column | Required | LOV / default | Source |
|---|---|---|---|---|---|---|
| `P1900_PORT_CD` | POPUP_LOV | المنفذ | PORT_CD | Yes | LOV_SD_PORTS | SC_PORTS.PORT_CD (control block, CGSO$CHAR_ARB Required; KEY-LISTVAL / button BUTT -> PU CALL_SD_PORTS_LOV, LOV form LOV_SD_PORTS) = STRG_FEES_SETTINGS.PORT_CD (CGSO$NUMBER_MR_MD, not displayed, hint رمز المنفذ) |
| `P1900_PORT_NAME` | DISPLAY_ONLY | اسم المنفذ | – | – | – | SC_PORTS.PORT_NAME (non-database CGSO$CHAR_ARB_DO; SC_PORTS.PORT_CD.WHEN-VALIDATE-ITEM, :GLOBAL.PORT_NAME of CALL_SD_PORTS_LOV) |
| `P1900_SETTING_NAME` | TEXT_FIELD | إسم المتغير | SETTING_NAME | Yes | – | STRG_FEES_SETTINGS.SETTING_NAME (CGSO$CHAR_EN Required, 50 characters; hint إسم المتغير; English characters, upper case: WHEN-VALIDATE-ITEM) |
| `P1900_SETTING_DESCRIPTION` | TEXT_FIELD | وصف المتغير | SETTING_DESCRIPTION | Yes | – | STRG_FEES_SETTINGS.SETTING_DESCRIPTION (CGSO$CHAR_ARB Required; no Maximum Length in the XML: OLB property class, MISSING SOURCE; hint وصف المتغير) |
| `P1900_START_DATE` | DATE_PICKER_JET | تاريخ البداية(م) | START_DATE | Yes | format DD-MM-YYYY | STRG_FEES_SETTINGS.START_DATE (CGSO$GDATE_ARB Required, mask dd-mm-yyyy; KEY-LISTVAL / KEY-F4 calendar intrface.Disp_Calendar; hint تاريخ بداية المتغير) |
| `P1900_END_DATE` | DATE_PICKER_JET | تاريخ النهاية(م) | END_DATE | – | format DD-MM-YYYY | STRG_FEES_SETTINGS.END_DATE (CGSO$GDATE_ARB optional (NUL), mask dd-mm-yyyy; calendar; hint تاريخ نهاية المتغير) |
| `P1900_SETTING_DATATYPE` | SELECT_LIST | نوع البيانات | SETTING_DATATYPE | Yes | LOV_FIELD_DATATYPE, default 1 | STRG_FEES_SETTINGS.SETTING_DATATYPE (CGSO$POP_MR List Item Required, default 1; static 1 حروف, 2 أرقام, 3 تاريخ replaced at runtime by CGDV$POPULATE_DYNAMIC_LISTS CG_REF_CODES FIELD_DATATYPE; hint نوع البيانات) |
| `P1900_SETTING_VALUE` | TEXT_FIELD | قيمة المتغير | SETTING_VALUE | Yes | – | STRG_FEES_SETTINGS.SETTING_VALUE (CGSO$CHAR_ARB Required, 100 characters; checked by the data type: WHEN-VALIDATE-ITEM; hint قيمة المتغير) |
| `P1900_REC_STATUS` | SINGLE_CHECKBOX | حالة السجل | REC_STATUS | – | –, default 1 | STRG_FEES_SETTINGS.REC_STATUS (CGSO$CHECK_BOX Required, checked 1 / unchecked 0, default 1; hint حالة السجل) |

Not displayed:

| Item | Type | Column | Source |
|---|---|---|---|
| `P1900_ROW_ID` | HIDDEN | ROWID | STRG_FEES_SETTINGS ROWID (Form region primary key, = P0_PAGE_PK) |
| `P1900_STRG_FEE_STNG_ISN` | HIDDEN | STRG_FEE_STNG_ISN | STRG_FEES_SETTINGS.STRG_FEE_STNG_ISN (CGSO$NUMBER_MR_MD, not displayed; PRE-INSERT GNRL.GET_SEQUENCE_VALUE STRG_FEE_STNG_SEQ; key SFS_PK with PORT_CD) |
| `P1900_MODULE_ID` | HIDDEN, protection S (URL) | – | f345 Page Functions: P<page>_MODULE_ID |
| `P1900_HERO_TITLE` | HIDDEN | – | f345 hero title (FORMS_APX.HEADER_TITLE) |

Page 190001: `P190001_PORT_CD` (Popup LOV `LOV_SD_PORTS`, optional = every port), `P190001_SEARCH` (text over all columns).

## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 190001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action. The Forms LOV button `SC_PORTS.BUTT` is the Popup LOV button of `P1900_PORT_CD`.

## 6. LOVs

| LOV | Query | Used by | Source |
|---|---|---|---|
| `LOV_SD_PORTS` (new in 203530) | `return LOV_APX.LOV_SD_PORTS(P_PORT_TYPE_ITEM => 'P_PORT_TYPE');` | `P1900_PORT_CD`, `P190001_PORT_CD` | LOV form LOV_SD_PORTS (PU CALL_SD_PORTS_LOV, SC_PORTS.PORT_CD); same LOV as IMPR1110 in 202530, first use in 203530 |
| `LOV_FIELD_DATATYPE` (new in 203530) | `return LOV_APX.REFERENCE_CODES(P_DOMAIN => 'FIELD_DATATYPE');` | `P1900_SETTING_DATATYPE` | pop list STRG_FEES_SETTINGS.SETTING_DATATYPE (CGDV$POPULATE_DYNAMIC_LISTS, domain FIELD_DATATYPE) |

`LOV_APX.LOV_SD_PORTS` returns active ports (`PORT_STATUS = 1`) of the application item `P_PORT_TYPE` (all types when it is
empty) – the same function and parameter as the IMPR pages; no LOV_APX change.

## 7. Validations (page 1900)

| Validation | Item | Code | Condition | Source |
|---|---|---|---|---|
| (native) Value Required | `P1900_PORT_CD`, `P1900_SETTING_NAME`, `P1900_SETTING_DESCRIPTION`, `P1900_START_DATE`, `P1900_SETTING_DATATYPE`, `P1900_SETTING_VALUE` | – | – | Required = true (Forms Required) |
| SETTING_NAME VALIDATION | `P1900_SETTING_NAME` | `RETURN SPSS1900.SETTING_NAME_VALIDATION(P_SETTING_NAME => :P1900_SETTING_NAME);` | `:REQUEST IN ('CREATE', 'SAVE')` | STRG_FEES_SETTINGS.SETTING_NAME.WHEN-VALIDATE-ITEM (English characters) |
| END_DATE VALIDATION | `P1900_END_DATE` | `RETURN SPSS1900.END_DATE_VALIDATION(P_START_DATE => TO_DATE(:P1900_START_DATE, 'DD-MM-YYYY'), P_END_DATE => TO_DATE(:P1900_END_DATE, 'DD-MM-YYYY'));` | `:REQUEST IN ('CREATE', 'SAVE')` | STRG_FEES_SETTINGS.END_DATE.WHEN-VALIDATE-ITEM (= the date check of START_DATE.WHEN-VALIDATE-ITEM) |
| SETTING_VALUE VALIDATION | `P1900_SETTING_VALUE` | `RETURN SPSS1900.SETTING_VALUE_VALIDATION(P_SETTING_DATATYPE => :P1900_SETTING_DATATYPE, P_SETTING_VALUE => :P1900_SETTING_VALUE);` | `:REQUEST IN ('CREATE', 'SAVE')` | STRG_FEES_SETTINGS.SETTING_VALUE.WHEN-VALIDATE-ITEM (value by data type; stored dd-mm-yyyy accepted, inventory 15 #3) |

A duplicate name / port / start date is refused by the unique key `OCO_4790756` at save (Text Message, as Forms ON-ERROR).

## 8. Processes (page 1900, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|
| BEFORE_HEADER | 10 | New | – | NEVER | f345 session setup copied from AGR1100 (condition Never) / standard 6 |
| BEFORE_HEADER | 20 | P0_PAGE_PK CHECK | `SPSS1900.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);` | – | f345 key (ROWID of STRG_FEES_SETTINGS, URL-safe from page 190001; the WHERE clause is the port filter of 190001) |
| BEFORE_HEADER | 40 | PARAMETERS | `:P1900_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P1900_MODULE_ID, FORM_NAME => 'SPSS1900');` | – | f345 module id of the Page Functions list |
| BEFORE_HEADER | 70 | P0_PAGE_PK | `:P1900_ROW_ID := :P0_PAGE_PK;` | – | f345 (key = ROWID) |
| BEFORE_HEADER | 80 | Initialize form | NATIVE_FORM_INIT | – | block STRG_FEES_SETTINGS fetch |
| BEFORE_HEADER | 82 | PORT_CD WHEN-VALIDATE-ITEM | `SPSS1900.PORT_CD_WHEN_VALIDATE_ITEM(P_PORT_CD => :P1900_PORT_CD, P_PORT_NAME => :P1900_PORT_NAME);` | :P1900_ROW_ID IS NOT NULL | SC_PORTS.PORT_CD.WHEN-VALIDATE-ITEM (the name of the port of a queried record; after Initialize form) |
| BEFORE_HEADER | 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P1900_MODULE_ID, P_HERO_TITLE => :P1900_HERO_TITLE, DEFAULT_TITLE => 'متغيرات رسوم الأرضيات');` | – | f345 hero title (module title; Forms title CR1989, table comment متغيرات رسوم الأرضسيات) |
| AFTER_SUBMIT | 10 | PRE-INSERT | `SPSS1900.PRE_INSERT(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_STRG_FEE_STNG_ISN => :P1900_STRG_FEE_STNG_ISN);` | :P0_PAGE_PK IS NULL AND :REQUEST = 'CREATE' | STRG_FEES_SETTINGS.PRE-INSERT (+ CGUI$GET_NEXT_STRG_FEE_STNG_SE) |
| AFTER_SUBMIT | 20 | PRE-UPDATE | `SPSS1900.PRE_UPDATE(P_START_DATE => TO_DATE(:P1900_START_DATE, 'DD-MM-YYYY'), P_SETTING_NAME => :P1900_SETTING_NAME);` | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE' | STRG_FEES_SETTINGS.PRE-UPDATE (start date in the past) |
| AFTER_SUBMIT | 40 | Process form | NATIVE_FORM_DML | :REQUEST IN ('CREATE', 'SAVE') | block STRG_FEES_SETTINGS DML (insert / update) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 41 | Process form - DELETE | NATIVE_FORM_DML | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE' | block STRG_FEES_SETTINGS DML (delete; FORM.KEY-DELREC NIB.KEY_DELREC, committed by the page) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 80 | P0_PAGE_PK AFTER INSERT | `:P0_PAGE_PK := :P1900_ROW_ID;` | :REQUEST = 'CREATE' | f345 |
| AFTER_SUBMIT | 85 | P0_PAGE_PK AFTER DELETE | `:P0_PAGE_PK := NULL;` | :REQUEST = 'DELETE' | f345 (as IMPR1140) |

Page 190001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions

| Page | DA | Event / element | Client condition | Actions | Source |
|---|---|---|---|---|---|
| 1900 | PORT_CD WHEN-VALIDATE-ITEM | change `P1900_PORT_CD` | – | FOS `SPSS1900.PORT_CD_WHEN_VALIDATE_ITEM(P_PORT_CD => :P1900_PORT_CD, P_PORT_NAME => :P1900_PORT_NAME);` (submit P1900_PORT_CD, P1900_PORT_NAME; return P1900_PORT_NAME) | SC_PORTS.PORT_CD.WHEN-VALIDATE-ITEM (port name of SD_PORTS); also after the Popup LOV LOV_SD_PORTS (PU CALL_SD_PORTS_LOV) |
| 1900 | SETTING_NAME WHEN-VALIDATE-ITEM | change `P1900_SETTING_NAME` | NOT_NULL | FOS `SPSS1900.SETTING_NAME_VALIDATE_ITEM(P_SETTING_NAME => :P1900_SETTING_NAME, P_START_DATE => TO_DATE(:P1900_START_DATE, 'DD-MM-YYYY'), P_PORT_CD => :P1900_PORT_CD, P_PAGE_PK => :P0_PAGE_PK);` (submit P1900_SETTING_NAME, P1900_START_DATE, P1900_PORT_CD; return P1900_SETTING_NAME) | STRG_FEES_SETTINGS.SETTING_NAME.WHEN-VALIDATE-ITEM (English characters, UPPER, CGUV$CHK_OCO_4790756 warning MSGGETTEXT 6) |
| 1900 | START_DATE WHEN-VALIDATE-ITEM | change `P1900_START_DATE` | NOT_NULL | FOS `SPSS1900.START_DATE_WHEN_VALIDATE_ITEM(P_SETTING_NAME => :P1900_SETTING_NAME, P_START_DATE => TO_DATE(:P1900_START_DATE, 'DD-MM-YYYY'), P_END_DATE => TO_DATE(:P1900_END_DATE, 'DD-MM-YYYY'), P_PORT_CD => :P1900_PORT_CD, P_PAGE_PK => :P0_PAGE_PK);` (submit P1900_SETTING_NAME, P1900_START_DATE, P1900_PORT_CD, P1900_END_DATE) | STRG_FEES_SETTINGS.START_DATE.WHEN-VALIDATE-ITEM (end date before the start date, CGUV$CHK_OCO_4790756 warning) |
| 1900 | END_DATE WHEN-VALIDATE-ITEM | change `P1900_END_DATE` | NOT_NULL | FOS `FORMS_APX.CHECK_ERROR(SPSS1900.END_DATE_VALIDATION(P_START_DATE => TO_DATE(:P1900_START_DATE, 'DD-MM-YYYY'), P_END_DATE => TO_DATE(:P1900_END_DATE, 'DD-MM-YYYY')));` (submit P1900_START_DATE, P1900_END_DATE) | STRG_FEES_SETTINGS.END_DATE.WHEN-VALIDATE-ITEM (end date before the start date) |
| 1900 | SETTING_DATATYPE WHEN-LIST-CHANGED | change `P1900_SETTING_DATATYPE` | – | Clear `P1900_SETTING_VALUE` | STRG_FEES_SETTINGS.SETTING_DATATYPE.WHEN-LIST-CHANGED (:SETTING_VALUE := NULL) |
| 1900 | SETTING_VALUE WHEN-VALIDATE-ITEM | change `P1900_SETTING_VALUE` | NOT_NULL | FOS `SPSS1900.SETTING_VALUE_VALIDATE_ITEM(P_SETTING_DATATYPE => :P1900_SETTING_DATATYPE, P_SETTING_VALUE => :P1900_SETTING_VALUE);` (submit P1900_SETTING_DATATYPE, P1900_SETTING_VALUE; return P1900_SETTING_VALUE) | STRG_FEES_SETTINGS.SETTING_VALUE.WHEN-VALIDATE-ITEM (digits / date by data type, STR_DB.RemoveRepeat, dd-mm-yyyy) |
| 190001 | PORT_CD KEY-NEXT-ITEM | change `P190001_PORT_CD` | – | Refresh the grid | SC_PORTS.PORT_CD.KEY-NEXT-ITEM → WHEN-NEW-BLOCK-INSTANCE EXECUTE_QUERY |

The KEY-LISTVAL "may the LOV be shown" checks of items without LOV, the calendars (KEY-LISTVAL / KEY-F4 of the dates),
KEY-NEXT-ITEM of page 1900 and KEY-DUPREC are dropped. JavaScript actions: **none**. Page 190001 also has the f345 search
DAs (SEARCH, SEARCH KEY-ENTER, CLEAR WHEN-BUTTON-PRESSED – clears port and text, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|
| `SFS_PK` = "يوجد سجل بنفس القيمه رمز المنفذ,مسلسل المتغير" | APEX error handler (constraint) | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6) |
| `OCO_4790756` = "يوجد سجل بنفس القيمه تاريخ البداية(م),رمز المنفذ,إسم المتغير" | APEX error handler (constraint) | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6) |
| "يوجد سجل بنفس القيمه START_DATE,PORT_CD,SETTING_NAME" (warning) | `SETTING_NAME_VALIDATE_ITEM`, `START_DATE_WHEN_VALIDATE_ITEM` (FORMS_APX.MESSAGE) | CGUV$CHK_KEYS_ON_VAL_FLD (MSGGETTEXT 6, PUSH 'W') |
| "فضلا .. يجب إدخال اسم المتغير باللغة الانجليزية" | `SETTING_NAME_VALIDATION` | SETTING_NAME.WHEN-VALIDATE-ITEM |
| "تاريخ البداية اكبر من تاريخ النهاية" | `START_DATE_VALIDATION`, `END_DATE_VALIDATION` | START_DATE / END_DATE WHEN-VALIDATE-ITEM |
| "يسمح بإدخال الارقام فقط", "صيغة إدخال التاريخ خاطئة", "يوم خارج المدي", "شهر خارج المدي" | `SETTING_VALUE_VALIDATION` | SETTING_VALUE.WHEN-VALIDATE-ITEM |
| "لا يمكن التعديل علي هذا المتغير...تاريخ البداية أقل من تاريخ اليوم " + name | `PRE_UPDATE` | STRG_FEES_SETTINGS.PRE-UPDATE |
| "هل أنت متأكد من عملية الحذف" | page 0 DELETE Confirm (f345) | FORM.KEY-DELREC (NIB) |

## 12. Branches and navigation

| Branch | Point | Target | Source |
|---|---|---|---|
| SPSS1900 - stay in the form | After Processing | page 1900 with the success message (`P0_PAGE_PK` kept, set AFTER INSERT, cleared AFTER DELETE) | Forms stays on the block after COMMIT |
| search link | – | `f?p=&APP_ID.:1900:&SESSION.::&DEBUG.:1900:P0_PAGE_PK:&ROW_ID.` (ROW_ID URL-safe) | Execute-Query |

No other form calls SPSS1900 (menu only) and no other SPSS form reads STRG_FEES_SETTINGS.

## 13. Shared components and security

Reused from f345 (application 203530): theme 42 / ZATCA Forms, page 0 (`P0_ACTIONS`, `P0_PAGE_PK`, DELETE Confirm, FUNCS
drawer, NUMBER ONLY), application items `P_CURR_PORT_CD`, `P_PORT_TYPE`, `SYS_ANAME`, `APP_ERROR_HANDLER`. Reused from the
SPSS1100 export: page group `SPSS`. New: LOVs `LOV_SD_PORTS`, `LOV_FIELD_DATATYPE`, Text Messages `SFS_PK`, `OCO_4790756`.
No application item, authorization scheme or page 0 change.

Security (CLAUDE.md §8): the form has no role check of its own (no KEY_CONTROL); the page is opened through the
application's privileges. Any active port can be chosen, as in Forms (inventory §15 #5); the sequence uses the user's
port `P_CURR_PORT_CD`. No authorization scheme is generated.

## 14. Traceability (every Forms object)

415 objects: DROPPED 355, MAPPED 60.

| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | BLOCK | `TITLE` | REGION | STRG_FEES_SETTINGS_HERO | 1900 | - | MAPPED | OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE) |
| 2 | BLOCK | `EDI_MSG` | - | - | - | - | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19) |
| 3 | BLOCK | `LSIDE` | REGION | FUNCS (page 0 drawer) | 0 | - | MAPPED | OLB side function menu -> page 0 FUNCS, f345 list Page Functions |
| 4 | BLOCK | `TOOLBAR` | REGION | P0_ACTIONS (page 0 toolbar, f345) | 0 | - | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 5 | BLOCK | `SC_PORTS` | REGION | SC_PORTS (search criteria of page 190001) + item P1900_PORT_CD | 190001 | - | MAPPED | control block: its PORT_CD is the port filter of the block WHERE clause (page 190001) and the port of the record (PRE-INSERT / PRE-UPDATE := SC_PORTS.PORT_CD -> one item on the column PORT_CD of page 1900) |
| 6 | BLOCK | `STRG_FEES_SETTINGS` | REGION | STRG_FEES_SETTINGS (Form, key ROWID, i:u:d) | 1900 | - | MAPPED | 10 records of the chosen port in Forms -> one record per page + search page 190001 (decision 1); ORDER BY SETTING_NAME, START_DATE in the search grid after the port |
| 7 | ITEM | `TITLE.CGSO$CHECK_BOX_U` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 8 | ITEM | `TITLE.CGSO$CHAR_ARB_ED` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 9 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 10 | ITEM | `TITLE.CGSO$CHAR_ARB_ORA_LOV` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 11 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 12 | ITEM | `TITLE.CGSO$CHAR_ARB_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 13 | ITEM | `TITLE.CGSO$CHAR_ARB` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 14 | ITEM | `TITLE.CGSO$CHAR_ARB_DO` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 15 | ITEM | `TITLE.SCREEN_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 16 | ITEM | `TITLE.USER_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 17 | ITEM | `TITLE.SYSTEM_DATE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 18 | ITEM | `TITLE.VERSION` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 19 | ITEM | `EDI_MSG.EDI_MSG_TXT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 20 | ITEM | `EDI_MSG.EDI_MSG_LOVE_BUT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 21 | ITEM | `LSIDE.FN1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 22 | ITEM | `LSIDE.FN50` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 23 | ITEM | `LSIDE.FN2` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 24 | ITEM | `LSIDE.FN49` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 25 | ITEM | `LSIDE.FN3` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 26 | ITEM | `LSIDE.FN48` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 27 | ITEM | `LSIDE.FN4` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 28 | ITEM | `LSIDE.FN47` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 29 | ITEM | `LSIDE.FN5` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 30 | ITEM | `LSIDE.FN46` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 31 | ITEM | `LSIDE.FN6` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 32 | ITEM | `LSIDE.FN45` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 33 | ITEM | `LSIDE.FN7` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 34 | ITEM | `LSIDE.FN44` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 35 | ITEM | `LSIDE.FN8` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 36 | ITEM | `LSIDE.FN43` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 37 | ITEM | `LSIDE.FN9` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 38 | ITEM | `LSIDE.FN42` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 39 | ITEM | `LSIDE.FN10` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 40 | ITEM | `LSIDE.FN41` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 41 | ITEM | `LSIDE.FN11` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 42 | ITEM | `LSIDE.FN40` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 43 | ITEM | `LSIDE.FN12` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 44 | ITEM | `LSIDE.FN39` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 45 | ITEM | `LSIDE.FN13` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 46 | ITEM | `LSIDE.FN38` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 47 | ITEM | `LSIDE.FN14` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 48 | ITEM | `LSIDE.FN37` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 49 | ITEM | `LSIDE.FN15` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 50 | ITEM | `LSIDE.FN36` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 51 | ITEM | `LSIDE.FN16` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 52 | ITEM | `LSIDE.FN17` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 53 | ITEM | `LSIDE.FN34` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 54 | ITEM | `LSIDE.FN35` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 55 | ITEM | `LSIDE.FN18` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 56 | ITEM | `LSIDE.FN33` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 57 | ITEM | `LSIDE.FN19` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 58 | ITEM | `LSIDE.FN32` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 59 | ITEM | `LSIDE.FN20` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 60 | ITEM | `LSIDE.FN31` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 61 | ITEM | `LSIDE.FN21` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 62 | ITEM | `LSIDE.FN30` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 63 | ITEM | `LSIDE.FN22` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 64 | ITEM | `LSIDE.FN29` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 65 | ITEM | `LSIDE.FN23` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 66 | ITEM | `LSIDE.FN28` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 67 | ITEM | `LSIDE.FN24` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 68 | ITEM | `LSIDE.FN27` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 69 | ITEM | `LSIDE.FN25` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 70 | ITEM | `LSIDE.FN26` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 71 | ITEM | `TOOLBAR.DUMMY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 72 | ITEM | `TOOLBAR.SAVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 73 | ITEM | `TOOLBAR.CLEAR_ALL` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 74 | ITEM | `TOOLBAR.EXIT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 75 | ITEM | `TOOLBAR.EXIT1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 76 | ITEM | `TOOLBAR.ENTER` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 77 | ITEM | `TOOLBAR.EXECUTE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 78 | ITEM | `TOOLBAR.REMOVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 79 | ITEM | `TOOLBAR.LIST_VALUE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 80 | ITEM | `TOOLBAR.HELP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 81 | ITEM | `TOOLBAR.LAST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 82 | ITEM | `TOOLBAR.RE_ENTER_QUERY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 83 | ITEM | `TOOLBAR.FIRST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 84 | ITEM | `TOOLBAR.PAGE_UP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 85 | ITEM | `TOOLBAR.PAGE_DOWN` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 86 | ITEM | `TOOLBAR.FUN_BUT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 87 | ITEM | `SC_PORTS.PORT_CD` | PAGE_ITEM | P1900_PORT_CD + P190001_PORT_CD | 1900 | - | MAPPED | Popup LOV LOV_SD_PORTS: the port of the record (column PORT_CD) / the port filter of the search page |
| 88 | ITEM | `SC_PORTS.BUTT` | - | - | - | - | DROPPED | LOV button -> the Popup LOV button of P1900_PORT_CD |
| 89 | ITEM | `SC_PORTS.PORT_NAME` | PAGE_ITEM | P1900_PORT_NAME | 1900 | SPSS1900.PORT_CD_WHEN_VALIDATE_ITEM | MAPPED | non-database Display Only; search grid column PORT_NAME |
| 90 | ITEM | `STRG_FEES_SETTINGS.PORT_CD` | PAGE_ITEM | P1900_PORT_CD | 1900 | - | MAPPED | not displayed in Forms; = SC_PORTS.PORT_CD (one item) |
| 91 | ITEM | `STRG_FEES_SETTINGS.STRG_FEE_STNG_ISN` | PAGE_ITEM | P1900_STRG_FEE_STNG_ISN | 1900 | SPSS1900.PRE_INSERT | MAPPED | Hidden column, filled by PRE-INSERT |
| 92 | ITEM | `STRG_FEES_SETTINGS.SETTING_NAME` | PAGE_ITEM | P1900_SETTING_NAME | 1900 | - | MAPPED | spec section 4 |
| 93 | ITEM | `STRG_FEES_SETTINGS.SETTING_DESCRIPTION` | PAGE_ITEM | P1900_SETTING_DESCRIPTION | 1900 | - | MAPPED | spec section 4 |
| 94 | ITEM | `STRG_FEES_SETTINGS.START_DATE` | PAGE_ITEM | P1900_START_DATE | 1900 | - | MAPPED | spec section 4 |
| 95 | ITEM | `STRG_FEES_SETTINGS.END_DATE` | PAGE_ITEM | P1900_END_DATE | 1900 | - | MAPPED | spec section 4 |
| 96 | ITEM | `STRG_FEES_SETTINGS.SETTING_DATATYPE` | PAGE_ITEM | P1900_SETTING_DATATYPE | 1900 | - | MAPPED | spec section 4 |
| 97 | ITEM | `STRG_FEES_SETTINGS.SETTING_VALUE` | PAGE_ITEM | P1900_SETTING_VALUE | 1900 | - | MAPPED | spec section 4 |
| 98 | ITEM | `STRG_FEES_SETTINGS.REC_STATUS` | PAGE_ITEM | P1900_REC_STATUS | 1900 | - | MAPPED | spec section 4 |
| 99 | TRIGGER | `FORM.KEY-EDIT` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 100 | TRIGGER | `FORM.KEY-DUPREC` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 101 | TRIGGER | `FORM.PRE-FORM` | - | - | - | - | DROPPED | NIB.PRE_FORM, NLS date format, help globals |
| 102 | TRIGGER | `FORM.WHEN-NEW-FORM-INSTANCE` | PROCESS | PARAMETERS / HEADER TITLE | 1900 | - | MAPPED | NIB frame + CG$WHEN_NEW_FORM_INSTANCE (list SETTING_DATATYPE -> shared LOV) |
| 103 | TRIGGER | `FORM.WHEN-WINDOW-ACTIVATED` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 104 | TRIGGER | `FORM.KEY-ENTQRY` | PAGE | SPSS1900_SEARCH | 190001 | - | MAPPED | NIB.KEY_ENTQRY -> page 0 SEARCH |
| 105 | TRIGGER | `FORM.ON-ERROR` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 106 | TRIGGER | `FORM.ON-MESSAGE` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 107 | TRIGGER | `FORM.KEY-CLRBLK` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_CLRBLK |
| 108 | TRIGGER | `FORM.KEY-DELREC` | PROCESS | Process form - DELETE | 1900 | - | MAPPED | NIB.KEY_DELREC (confirmation + delete) -> page 0 DELETE (f345 Confirm); no delete check in the form |
| 109 | TRIGGER | `FORM.KEY-F5` | PROCESS | Process form | 1900 | - | MAPPED | NIB.KEY_F5 (commit) -> page 0 CREATE / SAVE |
| 110 | TRIGGER | `FORM.KEY-F4` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 111 | TRIGGER | `FORM.KEY-NXTREC` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 112 | TRIGGER | `FORM.KEY-PRVREC` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 113 | TRIGGER | `FORM.KEY-DOWN` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 114 | TRIGGER | `FORM.KEY-UP` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 115 | TRIGGER | `FORM.KEY-SCRUP` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 116 | TRIGGER | `FORM.KEY-SCRDOWN` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 117 | TRIGGER | `FORM.KEY-PRINT` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 118 | TRIGGER | `FORM.KEY-EXIT` | BUTTON | BACK (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_EXIT |
| 119 | TRIGGER | `FORM.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 120 | TRIGGER | `FORM.KEY-EXEQRY` | PAGE | SPSS1900_SEARCH | 190001 | - | MAPPED | NIB.KEY_EXEQRY -> search grid |
| 121 | TRIGGER | `FORM.KEY-F9` | REGION | FUNCS (page 0) | 0 | - | MAPPED | functions menu (no function of this form) |
| 122 | TRIGGER | `FORM.WHEN-TIMER-EXPIRED` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 123 | TRIGGER | `FORM.KEY-HELP` | - | - | - | - | DROPPED | screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 124 | TRIGGER | `FORM.KEY-CLRFRM` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | clear_form + CG$WHEN_NEW_FORM_INSTANCE (lists: shared LOVs) |
| 125 | TRIGGER | `TITLE.CGSO$CHAR_ARB_ED.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 126 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 127 | TRIGGER | `TITLE.CGSO$CHAR_ARB_MLINE.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 128 | TRIGGER | `TITLE.CGSO$CHAR_ARB.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 129 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 130 | TRIGGER | `TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 131 | TRIGGER | `EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 132 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 133 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 134 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 135 | TRIGGER | `LSIDE.FN50.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 136 | TRIGGER | `LSIDE.FN50.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 137 | TRIGGER | `LSIDE.FN50.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 138 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 139 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 140 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 141 | TRIGGER | `LSIDE.FN49.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 142 | TRIGGER | `LSIDE.FN49.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 143 | TRIGGER | `LSIDE.FN49.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 144 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 145 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 146 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 147 | TRIGGER | `LSIDE.FN48.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 148 | TRIGGER | `LSIDE.FN48.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 149 | TRIGGER | `LSIDE.FN48.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 150 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 151 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 152 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 153 | TRIGGER | `LSIDE.FN47.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 154 | TRIGGER | `LSIDE.FN47.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 155 | TRIGGER | `LSIDE.FN47.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 156 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 157 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 158 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 159 | TRIGGER | `LSIDE.FN46.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 160 | TRIGGER | `LSIDE.FN46.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 161 | TRIGGER | `LSIDE.FN46.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 162 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 163 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 164 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 165 | TRIGGER | `LSIDE.FN45.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 166 | TRIGGER | `LSIDE.FN45.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 167 | TRIGGER | `LSIDE.FN45.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 168 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 169 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 170 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 171 | TRIGGER | `LSIDE.FN44.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 172 | TRIGGER | `LSIDE.FN44.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 173 | TRIGGER | `LSIDE.FN44.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 174 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 175 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 176 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 177 | TRIGGER | `LSIDE.FN43.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 178 | TRIGGER | `LSIDE.FN43.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 179 | TRIGGER | `LSIDE.FN43.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 180 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 181 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 182 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 183 | TRIGGER | `LSIDE.FN42.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 184 | TRIGGER | `LSIDE.FN42.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 185 | TRIGGER | `LSIDE.FN42.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 186 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 187 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 188 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 189 | TRIGGER | `LSIDE.FN41.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 190 | TRIGGER | `LSIDE.FN41.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 191 | TRIGGER | `LSIDE.FN41.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 192 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 193 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 194 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 195 | TRIGGER | `LSIDE.FN40.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 196 | TRIGGER | `LSIDE.FN40.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 197 | TRIGGER | `LSIDE.FN40.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 198 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 199 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 200 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 201 | TRIGGER | `LSIDE.FN39.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 202 | TRIGGER | `LSIDE.FN39.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 203 | TRIGGER | `LSIDE.FN39.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 204 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 205 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 206 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 207 | TRIGGER | `LSIDE.FN38.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 208 | TRIGGER | `LSIDE.FN38.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 209 | TRIGGER | `LSIDE.FN38.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 210 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 211 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 212 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 213 | TRIGGER | `LSIDE.FN37.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 214 | TRIGGER | `LSIDE.FN37.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 215 | TRIGGER | `LSIDE.FN37.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 216 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 217 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 218 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 219 | TRIGGER | `LSIDE.FN36.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 220 | TRIGGER | `LSIDE.FN36.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 221 | TRIGGER | `LSIDE.FN36.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 222 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 223 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 224 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 225 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 226 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 227 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 228 | TRIGGER | `LSIDE.FN34.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 229 | TRIGGER | `LSIDE.FN34.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 230 | TRIGGER | `LSIDE.FN34.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 231 | TRIGGER | `LSIDE.FN35.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 232 | TRIGGER | `LSIDE.FN35.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 233 | TRIGGER | `LSIDE.FN35.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 234 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 235 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 236 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 237 | TRIGGER | `LSIDE.FN33.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 238 | TRIGGER | `LSIDE.FN33.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 239 | TRIGGER | `LSIDE.FN33.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 240 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 241 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 242 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 243 | TRIGGER | `LSIDE.FN32.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 244 | TRIGGER | `LSIDE.FN32.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 245 | TRIGGER | `LSIDE.FN32.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 246 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 247 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 248 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 249 | TRIGGER | `LSIDE.FN31.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 250 | TRIGGER | `LSIDE.FN31.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 251 | TRIGGER | `LSIDE.FN31.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 252 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 253 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 254 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 255 | TRIGGER | `LSIDE.FN30.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 256 | TRIGGER | `LSIDE.FN30.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 257 | TRIGGER | `LSIDE.FN30.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 258 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 259 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 260 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 261 | TRIGGER | `LSIDE.FN29.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 262 | TRIGGER | `LSIDE.FN29.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 263 | TRIGGER | `LSIDE.FN29.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 264 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 265 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 266 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 267 | TRIGGER | `LSIDE.FN28.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 268 | TRIGGER | `LSIDE.FN28.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 269 | TRIGGER | `LSIDE.FN28.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 270 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 271 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 272 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 273 | TRIGGER | `LSIDE.FN27.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 274 | TRIGGER | `LSIDE.FN27.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 275 | TRIGGER | `LSIDE.FN27.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 276 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 277 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 278 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 279 | TRIGGER | `LSIDE.FN26.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 280 | TRIGGER | `LSIDE.FN26.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 281 | TRIGGER | `LSIDE.FN26.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 282 | TRIGGER | `TOOLBAR.KEY-DOWN` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 283 | TRIGGER | `TOOLBAR.KEY-UP` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 284 | TRIGGER | `TOOLBAR.KEY-NEXT-ITEM` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 285 | TRIGGER | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 286 | TRIGGER | `TOOLBAR.CLEAR_ALL.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 287 | TRIGGER | `TOOLBAR.EXIT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 288 | TRIGGER | `TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 289 | TRIGGER | `TOOLBAR.ENTER.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 290 | TRIGGER | `TOOLBAR.EXECUTE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 291 | TRIGGER | `TOOLBAR.REMOVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 292 | TRIGGER | `TOOLBAR.LIST_VALUE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 293 | TRIGGER | `TOOLBAR.HELP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 294 | TRIGGER | `TOOLBAR.LAST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 295 | TRIGGER | `TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 296 | TRIGGER | `TOOLBAR.FIRST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 297 | TRIGGER | `TOOLBAR.PAGE_UP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 298 | TRIGGER | `TOOLBAR.PAGE_DOWN.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 299 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-UP` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 300 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 301 | TRIGGER | `SC_PORTS.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 302 | TRIGGER | `SC_PORTS.PORT_CD.KEY-LISTVAL` | LOV | LOV_SD_PORTS (Popup LOV of P1900_PORT_CD / P190001_PORT_CD) | 1900 | - | MAPPED | LOV guard + PU CALL_SD_PORTS_LOV |
| 303 | TRIGGER | `SC_PORTS.PORT_CD.KEY-NEXT-ITEM` | DA | PORT_CD KEY-NEXT-ITEM (page 190001, refresh the grid) | 190001 | - | MAPPED | GO_ITEM SETTING_NAME -> WHEN-NEW-BLOCK-INSTANCE EXECUTE_QUERY of the port |
| 304 | TRIGGER | `SC_PORTS.PORT_CD.WHEN-VALIDATE-ITEM` | DA | PORT_CD WHEN-VALIDATE-ITEM + Before Header process of the same name | 1900 | SPSS1900.PORT_CD_WHEN_VALIDATE_ITEM | MAPPED | port name of SD_PORTS |
| 305 | TRIGGER | `SC_PORTS.BUTT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | GO_ITEM + LIST_VALUES -> Popup LOV button |
| 306 | TRIGGER | `SC_PORTS.PORT_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV (non-database name) |
| 307 | TRIGGER | `STRG_FEES_SETTINGS.PRE-INSERT` | PROCESS | PRE-INSERT | 1900 | SPSS1900.PRE_INSERT | MAPPED | GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, STRG_FEE_STNG_SEQ); PORT_CD := SC_PORTS.PORT_CD = the item itself |
| 308 | TRIGGER | `STRG_FEES_SETTINGS.KEY-DUPREC` | - | - | - | - | DROPPED | Duplicate Record keeping the ISN: no Duplicate Record in APEX |
| 309 | TRIGGER | `STRG_FEES_SETTINGS.ON-ERROR` | MESSAGE | SFS_PK, OCO_4790756 | - | - | MAPPED | constraint texts -> Text Messages (FORMS_APX.apex_error_handler); other errors keep the database text |
| 310 | TRIGGER | `STRG_FEES_SETTINGS.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 311 | TRIGGER | `STRG_FEES_SETTINGS.PRE-UPDATE` | PROCESS | PRE-UPDATE | 1900 | SPSS1900.PRE_UPDATE | MAPPED | START_DATE < SYSDATE refused |
| 312 | TRIGGER | `STRG_FEES_SETTINGS.WHEN-NEW-BLOCK-INSTANCE` | PAGE | SPSS1900_SEARCH (grid refresh) | 190001 | - | MAPPED | EXECUTE_QUERY of the chosen port |
| 313 | TRIGGER | `STRG_FEES_SETTINGS.SETTING_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 314 | TRIGGER | `STRG_FEES_SETTINGS.SETTING_NAME.WHEN-VALIDATE-ITEM` | DA | SETTING_NAME WHEN-VALIDATE-ITEM + validation SETTING_NAME VALIDATION | 1900 | SPSS1900.SETTING_NAME_VALIDATE_ITEM / SETTING_NAME_VALIDATION | MAPPED | English characters, UPPER, CGUV$CHK_OCO_4790756 warning (FORMS_APX.MESSAGE) |
| 315 | TRIGGER | `STRG_FEES_SETTINGS.SETTING_DESCRIPTION.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 316 | TRIGGER | `STRG_FEES_SETTINGS.START_DATE.WHEN-VALIDATE-ITEM` | DA | START_DATE WHEN-VALIDATE-ITEM (+ validation END_DATE VALIDATION) | 1900 | SPSS1900.START_DATE_WHEN_VALIDATE_ITEM | MAPPED | end date before the start date, CGUV$CHK_OCO_4790756 warning; year check commented out in Forms |
| 317 | TRIGGER | `STRG_FEES_SETTINGS.START_DATE.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer calendar (intrface.Disp_Calendar / Disp_date_con) -> Date Picker item |
| 318 | TRIGGER | `STRG_FEES_SETTINGS.START_DATE.KEY-F4` | - | - | - | - | DROPPED | Designer calendar (intrface.Disp_Calendar / Disp_date_con) -> Date Picker item (Hijri / Gregorian converter) |
| 319 | TRIGGER | `STRG_FEES_SETTINGS.END_DATE.WHEN-VALIDATE-ITEM` | DA | END_DATE WHEN-VALIDATE-ITEM + validation END_DATE VALIDATION | 1900 | SPSS1900.END_DATE_VALIDATION | MAPPED | end date before the start date |
| 320 | TRIGGER | `STRG_FEES_SETTINGS.END_DATE.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer calendar (intrface.Disp_Calendar / Disp_date_con) -> Date Picker item |
| 321 | TRIGGER | `STRG_FEES_SETTINGS.END_DATE.KEY-F4` | - | - | - | - | DROPPED | Designer calendar (intrface.Disp_Calendar / Disp_date_con) -> Date Picker item (Hijri / Gregorian converter) |
| 322 | TRIGGER | `STRG_FEES_SETTINGS.SETTING_DATATYPE.WHEN-LIST-CHANGED` | DA | SETTING_DATATYPE WHEN-LIST-CHANGED (native Clear) | 1900 | - | MAPPED | :SETTING_VALUE := NULL |
| 323 | TRIGGER | `STRG_FEES_SETTINGS.SETTING_VALUE.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 324 | TRIGGER | `STRG_FEES_SETTINGS.SETTING_VALUE.WHEN-VALIDATE-ITEM` | DA | SETTING_VALUE WHEN-VALIDATE-ITEM + validation SETTING_VALUE VALIDATION | 1900 | SPSS1900.SETTING_VALUE_VALIDATE_ITEM / SETTING_VALUE_VALIDATION | MAPPED | digits (type 2) / date ddmmyyyy -> dd-mm-yyyy (type 3), STR_DB.RemoveRepeat |
| 325 | PROGRAM_UNIT | `CHECK_TIMEOUT` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 326 | PROGRAM_UNIT | `MOUSE_CLICK` | REGION | FUNCS (page 0) | 0 | - | MAPPED | function list click |
| 327 | PROGRAM_UNIT | `TOGGEL_WND` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 328 | PROGRAM_UNIT | `PRINT_REPORT` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 329 | PROGRAM_UNIT | `EXECUTE_FUNCTION` | REGION | FUNCS (page 0) | 0 | - | MAPPED | f345 Page Functions (no function of this form) |
| 330 | PROGRAM_UNIT | `TERMINATE_FUN` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 331 | PROGRAM_UNIT | `CHECK_EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 332 | PROGRAM_UNIT | `CHECK_EDI_MSG_TIMER` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 333 | PROGRAM_UNIT | `CHECK_EDI_ROLE_ID` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 334 | PROGRAM_UNIT | `EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 335 | PROGRAM_UNIT | `FOR_EDI_MSG` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 336 | PROGRAM_UNIT | `RETURN_MSG` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 337 | PROGRAM_UNIT | `TURN_MSG` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 338 | PROGRAM_UNIT | `WHEN_TIMER_EXPIRED_MSG` | - | - | - | - | DROPPED | NIB frame unit (timers, window caption, print, EDI messages, parameter list) |
| 339 | PROGRAM_UNIT | `CG$WHEN_NEW_FORM_INSTANCE` | - | - | - | - | DROPPED | lists -> shared LOVs |
| 340 | PROGRAM_UNIT | `CGDV$POPULATE_DYNAMIC_LISTS` | LOV | LOV_FIELD_DATATYPE | 1900 | - | MAPPED | CG_REF_CODES FIELD_DATATYPE (SETTING_DATATYPE; LOV_APX.REFERENCE_CODES) |
| 341 | PROGRAM_UNIT | `CGUI$GET_NEXT_STRG_FEE_STNG_SE` | PACKAGE | SPSS1900.PRE_INSERT | - | SPSS1900.PRE_INSERT | MAPPED | the same GNRL.GET_SEQUENCE_VALUE call (never reached after the first statement) |
| 342 | PROGRAM_UNIT | `CGUV$CHK_OCO_4790756` | PACKAGE | private setting_exists / warn_setting_exists | - | SPSS1900.SETTING_NAME_VALIDATE_ITEM, START_DATE_WHEN_VALIDATE_ITEM | MAPPED | name / port / start date of a new record; the queried-record branch never finds a row |
| 343 | PROGRAM_UNIT | `CGTE$CHECK_CONSTRAINT_VIO` | MESSAGE | SFS_PK, OCO_4790756 | - | - | MAPPED | ORA-00001 texts (MSGGETTEXT 6, CIC_AMSG); ORA-2290 / -20xxx keep the database text |
| 344 | PROGRAM_UNIT | `EXEC_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 345 | PROGRAM_UNIT | `CALL_SD_PORTS_LOV` | LOV | LOV_SD_PORTS | 1900 | - | MAPPED | CALL_FORM LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME) -> Popup LOV (LOV_APX.LOV_SD_PORTS) + FOS port name |
| 346 | PROGRAM_UNIT | `ADJ_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 347 | RECORD_GROUP | `CGDV$DLRG (runtime, 1 list)` | LOV | LOV_FIELD_DATATYPE | 1900 | - | MAPPED | CG_REF_CODES FIELD_DATATYPE |
| 348 | ALERT | `USR_CONFIRM_B` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 349 | ALERT | `USR_CONFIRM` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | NIB.KEY_DELREC confirmation |
| 350 | ALERT | `USR_WARNING_C` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 351 | ALERT | `USR_WARNING_B` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | NIB.KEY_DELREC confirmation |
| 352 | ALERT | `CFG_WARNING_A` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 353 | ALERT | `CFG_INFORMATION` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispAlert ERROR / INFORMATION |
| 354 | ALERT | `CFG_ERROR` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispAlert ERROR / INFORMATION |
| 355 | ALERT | `CFG_SYSTEM_ERROR` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 356 | ALERT | `CFG_ASK_COMMIT` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 357 | PARAMETER | `P_SHPG_AGNT_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 358 | PARAMETER | `P_CTRL_LAST_EXEC_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 359 | PARAMETER | `P_BANK_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 360 | PARAMETER | `P_BANK_BRNCH_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 361 | PARAMETER | `P_BRKR_PORT_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 362 | PARAMETER | `P_LIC_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 363 | PARAMETER | `P_BRKR_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 364 | PARAMETER | `P_CLASS_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 365 | PARAMETER | `P_JOB_ID` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 366 | PARAMETER | `P_CURRENT_ITEM` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 367 | PARAMETER | `P_GROUP_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 368 | PARAMETER | `P_USER_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 369 | PARAMETER | `P_PORT_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 370 | PARAMETER | `P_CURR_PORT_CD` | APP_ITEM | P_CURR_PORT_CD | - | SPSS1900.PRE_INSERT | MAPPED | f345 application item; sequence port of PRE-INSERT |
| 371 | PARAMETER | `P_MODULE_ID` | PAGE_ITEM | P1900_MODULE_ID | 1900 | - | MAPPED | FORMS_APX.GET_MODULE_ID |
| 372 | PARAMETER | `P_MODULE_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 373 | PARAMETER | `P_APPLICATION_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 374 | PARAMETER | `P_USER_ID` | APP_ITEM | SSO_APP_USER | - | - | MAPPED | f345 application item (frame only) |
| 375 | PARAMETER | `P_WS_ID` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 376 | PARAMETER | `P_USER_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 377 | PARAMETER | `CG$STARTUP_MODE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 378 | CANVAS | `LSIDE` | - | - | - | - | DROPPED | OLB frame canvas |
| 379 | CANVAS | `EDI_MSG` | - | - | - | - | DROPPED | OLB frame canvas |
| 380 | CANVAS | `TITLE` | - | - | - | - | DROPPED | OLB frame canvas |
| 381 | CANVAS | `TOOLBAR` | - | - | - | - | DROPPED | OLB frame canvas |
| 382 | CANVAS | `CG$PAGE_1` | PAGE | SPSS1900 | 1900 | - | MAPPED | regions STRG_FEES_SETTINGS (+ SC_PORTS on page 190001) |
| 383 | WINDOW | `CGSO$WINDOW_1` | PAGE | SPSS1900 | 1900 | - | MAPPED | one page |
| 384 | LIBRARY | `OFGTEL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 385 | LIBRARY | `OFGMES` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 386 | LIBRARY | `OFGHPL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 387 | LIBRARY | `CIC_AMSG` | MESSAGE | SFS_PK, OCO_4790756 / warning text | - | - | MAPPED | Des$Form_errors.MSGGETTEXT 6 -> Arabic mess_list text (scripts/cic_amsg.py) |
| 388 | LIBRARY | `SEC_LIB` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 389 | LIBRARY | `CAPTION` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 390 | LIBRARY | `OFGBSL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 391 | LIBRARY | `D2KWUTIL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 392 | LIBRARY | `CUSTOMDLL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 393 | LIBRARY | `D2KWUTIL_PDF` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 394 | LIBRARY | `GETCOMP` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 395 | LIBRARY | `OFGTAB` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 396 | LIBRARY | `PICKLIST` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 397 | LIBRARY | `POS` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 398 | LIBRARY | `SCDLL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 399 | LIBRARY | `VCDLL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 400 | LIBRARY | `CIC_LIB` | PACKAGE | FORMS_APX | - | - | MAPPED | STR.DispAlert -> FORMS_APX texts, NIB / TMPLT -> page 0 toolbar / FUNCS, intrface calendars -> Date Picker |
| 401 | GLOBAL | `PORT_CD` | - | - | - | - | DROPPED | return values of the LOV form LOV_SD_PORTS -> Popup LOV + FOS port name |
| 402 | GLOBAL | `PORT_NAME` | - | - | - | - | DROPPED | return values of the LOV form LOV_SD_PORTS -> Popup LOV + FOS port name |
| 403 | GLOBAL | `CG$TEMP_0` | - | - | - | - | DROPPED | KEY-DUPREC ISN copy |
| 404 | GLOBAL | `CURRENT_VER` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 405 | GLOBAL | `CG$HP_HFILE` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 406 | GLOBAL | `CG$HP_HPATH` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 407 | GLOBAL | `EXIT` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 408 | GLOBAL | `G_TIME_OUT` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 409 | GLOBAL | `ITEM_NAME` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 410 | GLOBAL | `SYSTEM_OBJ` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 411 | GLOBAL | `TIMER` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 412 | EXTERNAL | `GNRL.GET_SEQUENCE_VALUE` | PACKAGE | SPSS1900.PRE_INSERT | - | SPSS1900.PRE_INSERT | MAPPED | DB package, MISSING SOURCE, called unchanged |
| 413 | EXTERNAL | `STR_DB.RemoveRepeat` | PACKAGE | SPSS1900.SETTING_VALUE_VALIDATE_ITEM | - | SPSS1900.SETTING_VALUE_VALIDATE_ITEM | MAPPED | DB package, MISSING SOURCE, called unchanged |
| 414 | EXTERNAL | `LOV form LOV_SD_PORTS` | LOV | LOV_SD_PORTS | 1900 | - | MAPPED | LOV_APX.LOV_SD_PORTS (as IMPR1110) |
| 415 | EXTERNAL | `block STRG_FEES_SETTINGS 10 records` | PAGE | SPSS1900 + SPSS1900_SEARCH | 1900 | - | MAPPED | one record per page, the rows of a port on the search page (user decision 2026-11-29) |
