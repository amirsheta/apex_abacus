# SPSS1700 – APEX 21.2 Page Specification (step 03)

- **Form:** SPSS1700 (module `SPSS1700`, window "Oil Buyers") – بيانات مشتري البترول (table `OIL_BUYERS`)
- **Application:** **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`); reuses the page group
  `SPSS` (id 8110000000010) and the shared LOV `LOV_COUNTRIES` created by the SPSS1100 export
- **Package:** `SPSS1700` version 001 (`plsql/SPSS1700/`), logic report `analysis/SPSS1700/SPSS1700_logic_extraction.md`;
  no change to `LOV_APX` / `FORMS_APX`
- **Standard:** f345 (`apex/Reference/f345.sql`), CLAUDE.md §4a–§4d, `docs/f345_reference_standard.md`
- **Design data:** `scripts/gen_apex_spss1700.py` (ITEMS, PROCESSES, DAS …); this file is rendered from it by
  `work/SPSS1700/step03/build_spec.py`, the traceability (§14) and `registry/SPSS1700_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-29 by Claude Code. Model: SPSS1100 (same frame, same "type a key to query it" pattern).

## 0. Decisions that shape the page

| # | Decision | Reason / source |
|---|---|---|
| 1 | Main page **1700** `SPSS1700`, search page **170001** `SPSS1700_SEARCH` (modal 1800×800), page group `SPSS` (of the SPSS1100 export) | f345 standard §3; application plan |
| 2 | Block OIL_BUYERS = native **Form** region on the table, key **ROWID** (= `P0_PAGE_PK`, URL-safe from the search page), operations `i:u:d` | the block inserts, updates and deletes |
| 3 | Read only: PORT_CD always (readonly Text Field, WHEN-CREATE-RECORD disables it); BUYER_NBR on a queried record (`record`). Layout: CRTY_ARBC_NAME (canvas: above CTRY_CD2, no prompt) follows its code on the same row, as PORT_NAME follows PORT_CD | BUYER_NBR Update Allowed = false; layout only |
| 4 | Typing an existing BUYER_NBR on a new record: DA check (18-20) + Submit `EXECUTE_QUERY`; process `EXECUTE-QUERY` sets `P0_PAGE_PK` | BUYER_NBR.WHEN-VALIDATE-ITEM + PRE-QUERY + BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE (SPSS1100 pattern) |
| 5 | LOV form `LOV_CTR` → Popup LOV `LOV_COUNTRIES` (`LOV_APX.LOV_COUNTRIES`, active countries) on CTRY_CD2; DA on every change = the WHEN-VALIDATE-ITEM (1-80, CRTY_ARBC_NAME; an empty code empties the name) | KEY-LISTVAL → PU LOV_CTR, button CTRY_CD22, CGSF$CLRLU_OIL_BUYERS_OBYR_CTR |
| 6 | Page item `P1700_CTRY_CD2` keeps the Forms item name; its source column is `CTRY_CD` | CLAUDE.md §4a (Forms item name) |
| 7 | BUYER_EXT_NBR unique in the port (18-417) is checked in `PRE_INSERT` / `PRE_UPDATE` (as Forms: on commit, PRE-UPDATE only when the value changed) | OIL_BUYERS.PRE-INSERT / PRE-UPDATE |
| 8 | Delete = page 0 DELETE (f345 Confirm "هل أنت متأكد من عملية الحذف") → `PRE-DELETE` (bill of lading check, activity 3) → `Process form - DELETE` → `P0_PAGE_PK` cleared | OIL_BUYERS.KEY-DELREC (CGRI$CHK_OIL_BUYERS + TMPLT.KEY_DELETE_RECORD) + PRE-DELETE |
| 9 | The search page and the key check show buyers of **every** port | block OIL_BUYERS has no WHERE clause (to confirm, inventory §15 #2) |
| 10 | Constraint errors → Text Messages `OBYR_PK`, `OBYR_SDP_FK`, `OBYR_CTRY_FK`, `VB_OBYR_FK` (APEX error handler of FORMS_APX); MSGGETTEXT texts from CIC_AMSG (Arabic) | OIL_BUYERS.ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO |
| 11 | No JavaScript action (Submit / Refresh are native); the only JavaScript client-side condition is the f345 `this.browserEvent.which === 13` of SEARCH KEY-ENTER | CLAUDE.md §4c |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| OIL_BUYERS | base table, one record shown, insert, update, delete | Form region on page 1700 + search IG on page 170001 |
| TITLE, EDI_MSG, LSIDE, TOOLBAR | OLB frame | f345 page template, hero region, page 0 toolbar, FUNCS drawer |

## 2. Pages

| Page | Name / alias | Mode | Template / class | Source |
|---|---|---|---|---|
| 1700 | SPSS1700 / SPSS1700 | Normal, protection C, Warn on Unsaved Changes = Yes | Zatca-Minimal_No_Navigation, `zf` | window CGSO$WINDOW_1, canvas CG$PAGE_1 |
| 170001 | SPSS1700_SEARCH / SPSS1700-SEARCH | Modal 1800×800, protection C | theme dialog, `zf` | Enter-Query / Execute-Query (page 0 SEARCH) |

## 3. Regions

| Page | Region (static id) | Type / template | Source |
|---|---|---|---|
| 1700 | الهيدر (`OIL_BUYERS_HERO`) | Static HTML, Blank with Attributes, `cg-hero`, title `&P1700_HERO_TITLE.` (default "بيانات مشتري البترول") | OLB block TITLE |
| 1700 | بيانات مشتري البترول (`OIL_BUYERS`) | Form, table `OIL_BUYERS`, ROWID, `i:u:d`, Interactive Report template, `zatca-forms cg-form cg-card` | block OIL_BUYERS |
| 170001 | بحث (`OIL_BUYERS_SEARCH_CRITERIA`) | Static, text `P170001_SEARCH` + buttons SEARCH / CLEAR | Enter-Query criteria |
| 170001 | بيانات مشتري البترول (`OIL_BUYERS_SEARCH`) | read-only IG, lazy loading, every row on opening (process `CLEAR SEARCH`); link `BUYER_NBR` → page 1700 | block query (no WHERE) + POST-QUERY names |

Search grid query:

```sql
-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).
-- Block OIL_BUYERS: no WHERE clause (buyers of every port, inventory 14 #2), no ORDER BY (here port, buyer number);
-- POST-QUERY names.
SELECT x.*
  FROM (SELECT TRANSLATE(ROWIDTOCHAR(b.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space
               b.port_cd, p.port_name, b.buyer_nbr, b.buyer_ext_nbr, b.buyer_arbc_name, b.buyer_eng_name,
               b.ctry_cd, c.crty_arbc_name, b.rmrks
          FROM oil_buyers b, sd_ports p, countries c
         WHERE p.port_cd (+) = b.port_cd
           AND c.ctry_cd (+) = b.ctry_cd) x
 WHERE (:P170001_SEARCH IS NULL OR INSTR(UPPER(x.port_cd || '|' || x.port_name || '|' || x.buyer_nbr || '|' ||
                   x.buyer_ext_nbr || '|' || x.buyer_arbc_name || '|' || x.buyer_eng_name || '|' || x.ctry_cd || '|' ||
                   x.crty_arbc_name || '|' || x.rmrks), UPPER(TRIM(:P170001_SEARCH))) > 0)
 ORDER BY x.port_cd, x.buyer_nbr
```

## 4. Items (page 1700)

Canvas order (rows by Y, then X). Read only: `always` (display / readonly Text Field), `record` = `:P0_PAGE_PK IS NOT NULL`,
(no block-level update rule in this form). Database items that the
user must not type in are readonly Text Fields (`readonly tabindex="-1"`, CLAUDE.md §4c 3b): P1700_PORT_CD.

| Item | Type | Label | Column | Required | LOV / default | Read only | Source |
|---|---|---|---|---|---|---|---|
| `P1700_PORT_CD` | TEXT_FIELD (readonly) | جمرك التسجيل | PORT_CD | – | – | always | OIL_BUYERS.PORT_CD (CGSO$NUMBER_MD Required, Update Allowed = false; WHEN-CREATE-RECORD := P_CURR_PORT_CD and disabled; LOV CGFK$OIL_BUYERS_PORT_CD / button PORT_CD2 unreachable) |
| `P1700_PORT_NAME` | DISPLAY_ONLY | اسم الميناء | – | – | – | always | OIL_BUYERS.PORT_NAME (non-database CGSO$CHAR_ARB_DO; WHEN-CREATE-RECORD / POST-QUERY) |
| `P1700_BUYER_NBR` | NUMBER_FIELD | رقم المشتري | BUYER_NBR | – | – | record | OIL_BUYERS.BUYER_NBR (Update Allowed = false; empty on a new buyer: PRE-INSERT GNRL.GET_SEQUENCE_VALUE SEA_OIL_BUYER_NBR; a typed number queries that buyer) |
| `P1700_BUYER_EXT_NBR` | NUMBER_FIELD | رقم المشترى بأرامكو | BUYER_EXT_NBR | Yes | – | no | OIL_BUYERS.BUYER_EXT_NBR (Required, 7 digits; unique in the port: PRE-INSERT / PRE-UPDATE message 18-417) |
| `P1700_BUYER_ARBC_NAME` | TEXT_FIELD | اسم المشتري عربي | BUYER_ARBC_NAME | Yes | – | no | OIL_BUYERS.BUYER_ARBC_NAME (CGSO$CHAR_ARB Required, 60 characters; PRE-INSERT -> STD_NAME) |
| `P1700_BUYER_ENG_NAME` | TEXT_FIELD | اسم المشتري انجليزي | BUYER_ENG_NAME | Yes | – | no | OIL_BUYERS.BUYER_ENG_NAME (CGSO$CHAR_EN Required, 60 characters) |
| `P1700_CTRY_CD2` | POPUP_LOV | جنسية المشتري | CTRY_CD | – | LOV_COUNTRIES | no | OIL_BUYERS.CTRY_CD2 (column CTRY_CD, optional; KEY-LISTVAL / button CTRY_CD22 -> PU LOV_CTR, LOV form LOV_CTR STATUS = 1) |
| `P1700_CRTY_ARBC_NAME` | DISPLAY_ONLY | اسم الدولة | – | – | – | always | OIL_BUYERS.CRTY_ARBC_NAME (non-database CGSO$CHAR_ARB_DO; CTRY_CD2 WHEN-VALIDATE-ITEM / POST-QUERY) |
| `P1700_RMRKS` | TEXT_FIELD | ملاحظات | RMRKS | – | – | no | OIL_BUYERS.RMRKS (CGSO$CHAR_ARB, 200 characters of the property class; column NUL) |

Not displayed:

| Item | Type | Column | Source |
|---|---|---|---|
| `P1700_ROW_ID` | HIDDEN | ROWID | OIL_BUYERS ROWID (Form region primary key, = P0_PAGE_PK) |
| `P1700_STD_NAME` | HIDDEN | STD_NAME | OIL_BUYERS.STD_NAME (not displayed; PRE-INSERT := BUYER_ARBC_NAME) |
| `P1700_MODULE_ID` | HIDDEN, protection S (URL) | – | f345 Page Functions: P<page>_MODULE_ID |
| `P1700_HERO_TITLE` | HIDDEN | – | f345 hero title (FORMS_APX.HEADER_TITLE) |

## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 170001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action (same text as TMPLT.KEY_DELETE_RECORD).

## 6. LOVs (reused from the SPSS1100 export, application 203530)

| LOV | Query | Used by | Source |
|---|---|---|---|
| `LOV_COUNTRIES` | `return LOV_APX.LOV_COUNTRIES;` – columns D, CRTY_ARBC_NAME (+ R) | `P1700_CTRY_CD2` | LOV form LOV_CTR (STATUS = 1: active countries) / CGFK$OIL_BUYERS_CTRY_CD2; created by the SPSS1100 export |

## 7. Validations (page 1700)

| Validation | Item | Code | Condition | Source |
|---|---|---|---|---|
| BUYER_NBR VALIDATION | `P1700_BUYER_NBR` | `RETURN SPSS1700.BUYER_NBR_VALIDATION(P_PORT_CD => :P1700_PORT_CD, P_BUYER_NBR => :P1700_BUYER_NBR);` | `:REQUEST = 'CREATE'` | OIL_BUYERS.BUYER_NBR.WHEN-VALIDATE-ITEM |
| CTRY_CD2 VALIDATION | `P1700_CTRY_CD2` | `RETURN SPSS1700.CTRY_CD2_VALIDATION(P_CTRY_CD2 => :P1700_CTRY_CD2);` | `:REQUEST IN ('CREATE', 'SAVE')` | OIL_BUYERS.CTRY_CD2.WHEN-VALIDATE-ITEM (active country, message 1-80) |
| (native) Value Required | `P1700_BUYER_EXT_NBR`, `P1700_BUYER_ARBC_NAME`, `P1700_BUYER_ENG_NAME` | – | – | Required = true |
| (process) BUYER_EXT_NBR unique | `P1700_BUYER_EXT_NBR` | private `check_buyer_ext_nbr` in PRE_INSERT / PRE_UPDATE (18-417) | – | OIL_BUYERS.PRE-INSERT / PRE-UPDATE |

## 8. Processes (page 1700, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|
| BEFORE_HEADER | 10 | New | – | NEVER | f345 session setup copied from AGR1100 (condition Never) / standard 6 |
| BEFORE_HEADER | 20 | P0_PAGE_PK CHECK | `SPSS1700.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);` | – | f345 key (ROWID of OIL_BUYERS, URL-safe from page 170001; block without WHERE clause) |
| BEFORE_HEADER | 40 | PARAMETERS | `:P1700_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P1700_MODULE_ID, FORM_NAME => 'SPSS1700');` | – | f345 module id of the Page Functions list |
| BEFORE_HEADER | 70 | P0_PAGE_PK | `:P1700_ROW_ID := :P0_PAGE_PK;` | – | f345 (key = ROWID) |
| BEFORE_HEADER | 80 | Initialize form | NATIVE_FORM_INIT | – | block OIL_BUYERS fetch |
| BEFORE_HEADER | 82 | POST-QUERY | `SPSS1700.POST_QUERY(P_PORT_CD => :P1700_PORT_CD, P_CTRY_CD2 => :P1700_CTRY_CD2, P_PORT_NAME => :P1700_PORT_NAME, P_CRTY_ARBC_NAME => :P1700_CRTY_ARBC_NAME);` | :P1700_ROW_ID IS NOT NULL | OIL_BUYERS.POST-QUERY |
| BEFORE_HEADER | 84 | WHEN-CREATE-RECORD | `SPSS1700.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P1700_PORT_CD, P_PORT_NAME => :P1700_PORT_NAME);` | :P1700_ROW_ID IS NULL | OIL_BUYERS.WHEN-CREATE-RECORD (PORT_CD, PORT_NAME of a new record; after Initialize form, which would clear them) |
| BEFORE_HEADER | 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P1700_MODULE_ID, P_HERO_TITLE => :P1700_HERO_TITLE, DEFAULT_TITLE => 'بيانات مشتري البترول');` | – | f345 hero title (module title; window title Oil Buyers) |
| AFTER_SUBMIT | 5 | EXECUTE-QUERY | `:P0_PAGE_PK := SPSS1700.PRE_QUERY(P_PORT_CD => :P1700_PORT_CD, P_BUYER_NBR => :P1700_BUYER_NBR);` | :REQUEST = 'EXECUTE_QUERY' | OIL_BUYERS.PRE-QUERY + BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE (EXEC_QUERY_NOW -> EXECUTE_QUERY) |
| AFTER_SUBMIT | 10 | PRE-INSERT | `SPSS1700.PRE_INSERT(P_PORT_CD => :P1700_PORT_CD, P_BUYER_EXT_NBR => :P1700_BUYER_EXT_NBR, P_BUYER_ARBC_NAME => :P1700_BUYER_ARBC_NAME, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_STD_NAME => :P1700_STD_NAME, P_BUYER_NBR => :P1700_BUYER_NBR);` | :P0_PAGE_PK IS NULL AND :REQUEST = 'CREATE' | OIL_BUYERS.PRE-INSERT |
| AFTER_SUBMIT | 20 | PRE-UPDATE | `SPSS1700.PRE_UPDATE(P_PORT_CD => :P1700_PORT_CD, P_BUYER_NBR => :P1700_BUYER_NBR, P_BUYER_EXT_NBR => :P1700_BUYER_EXT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE' | OIL_BUYERS.PRE-UPDATE |
| AFTER_SUBMIT | 30 | PRE-DELETE | `SPSS1700.PRE_DELETE(P_PORT_CD => :P1700_PORT_CD, P_BUYER_NBR => :P1700_BUYER_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE' | OIL_BUYERS.KEY-DELREC (CGRI$CHK_OIL_BUYERS) + OIL_BUYERS.PRE-DELETE |
| AFTER_SUBMIT | 40 | Process form | NATIVE_FORM_DML | :REQUEST IN ('CREATE', 'SAVE') | block OIL_BUYERS DML (insert / update) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 41 | Process form - DELETE | NATIVE_FORM_DML | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE' | block OIL_BUYERS DML (delete; TMPLT.KEY_DELETE_RECORD DELETE_RECORD + COMMIT) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 80 | P0_PAGE_PK AFTER INSERT | `:P0_PAGE_PK := :P1700_ROW_ID;` | :REQUEST = 'CREATE' | f345 |
| AFTER_SUBMIT | 85 | P0_PAGE_PK AFTER DELETE | `:P0_PAGE_PK := NULL;` | :REQUEST = 'DELETE' | f345 (as SPSS1100) |

Page 170001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions (page 1700)

| DA | Event | Element | Condition | Actions | Source |
|---|---|---|---|---|---|
| BUYER_NBR WHEN-VALIDATE-ITEM | change | P1700_BUYER_NBR | NOT_NULL | FOS `FORMS_APX.CHECK_ERROR(SPSS1700.BUYER_NBR_VALIDATION(P_PORT_CD => :P1700_PORT_CD, P_BUYER_NBR => :P1700_BUYER_NBR));` (submit P1700_PORT_CD, P1700_BUYER_NBR, return –); Submit Page `EXECUTE_QUERY` | OIL_BUYERS.BUYER_NBR.WHEN-VALIDATE-ITEM (message 18-20; :GLOBAL.EXEC_QUERY_NOW -> BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE EXECUTE_QUERY) |
| CTRY_CD2 WHEN-VALIDATE-ITEM | change | P1700_CTRY_CD2 | – | FOS `SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM(P_CTRY_CD2 => :P1700_CTRY_CD2, P_CRTY_ARBC_NAME => :P1700_CRTY_ARBC_NAME);` (submit P1700_CTRY_CD2, return P1700_CRTY_ARBC_NAME) | OIL_BUYERS.CTRY_CD2.WHEN-VALIDATE-ITEM (active country 1-80, CRTY_ARBC_NAME; empty code -> empty name); also after the Popup LOV LOV_COUNTRIES (PU LOV_CTR) |

JavaScript actions: **none**. Page 170001 has the f345 search DAs (SEARCH, SEARCH KEY-ENTER, CLEAR WHEN-BUTTON-PRESSED, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|
| `OBYR_PK` = "يوجد سجل بنفس القيمه PORT_CD,BUYER_NBR" | APEX error handler (constraint) | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6 = CIC_AMSG mess_list 6) |
| `OBYR_SDP_FK` = "رمز الجمرك غير صحيح" | APEX error handler (constraint) | OIL_BUYERS.ON-ERROR (ORA-02291) |
| `OBYR_CTRY_FK` = "رمز الدولة غير صحيح" | APEX error handler (constraint) | OIL_BUYERS.ON-ERROR (ORA-02291) |
| `VB_OBYR_FK` = "لا يمكن حذف  مشتري البترول طالما أن التابع بوليصة الشحن البحري موجود" | APEX error handler (constraint) | OIL_BUYERS.ON-ERROR (ORA-02292, MSGGETTEXT 5 = CIC_AMSG mess_list 5) |
| 18-20 (`FORMS_APX.ARABIC_MESSAGE`) | `BUYER_NBR_VALIDATION` | BUYER_NBR WHEN-VALIDATE-ITEM |
| 18-417 | `PRE_INSERT` / `PRE_UPDATE` (`check_buyer_ext_nbr`) | OIL_BUYERS.PRE-INSERT / PRE-UPDATE |
| 1-80 | `CTRY_CD2_VALIDATION` | CTRY_CD2 WHEN-VALIDATE-ITEM |
| "لا يمكن حذف  مشتري البترول طالما أن التابع بوليصة الشحن البحري موجود" (MSGGETTEXT 5, CIC_AMSG) | `PRE_DELETE` | CGRI$CHK_OIL_BUYERS |
| "هل أنت متأكد من عملية الحذف" | page 0 DELETE Confirm (f345) | TMPLT.KEY_DELETE_RECORD |

## 12. Branches and navigation

| Branch | Point | Target | Source |
|---|---|---|---|
| SPSS1700 - stay in the form | After Processing | page 1700 with the success message (`P0_PAGE_PK` kept, set by EXECUTE-QUERY / AFTER INSERT, cleared AFTER DELETE) | Forms stays on the record after COMMIT / EXECUTE_QUERY |
| search link | – | `f?p=&APP_ID.:1700:&SESSION.::&DEBUG.:1700:P0_PAGE_PK:&ROW_ID.` (ROW_ID URL-safe) | Execute-Query |

Callers: none (menu only; SPSS2120 / SPSS4130 read OIL_BUYERS but do not call SPSS1700).

## 13. Shared components

Reused from f345 (application 203530): theme 42 / ZATCA Forms, page 0 (`P0_ACTIONS`, `P0_PAGE_PK`, `P0_SEARCH_URL`,
DELETE Confirm, FUNCS drawer, NUMBER ONLY), application items `P_CURR_PORT_CD`, `SSO_APP_USER`, `P_GLOBAL_V_WS_ID`,
`SYS_ANAME`, app process `SCREEN ENTRY RESET`, `APP_ERROR_HANDLER`, plug-in `COM.FOS.EXECUTE_PLSQL_CODE`. Reused from the
SPSS1100 export: page group `SPSS`, LOV `LOV_COUNTRIES`. New: Text Messages `OBYR_PK`, `OBYR_SDP_FK`, `OBYR_CTRY_FK`,
`VB_OBYR_FK`. No application item, LOV, authorization scheme or page 0 change.

Security (CLAUDE.md §8): page access by the application's privileges; Forms used the table grants (ORA-01031 messages of
ON-ERROR) – the privilege administrators decide who may add, change or delete oil buyers.

## 14. Traceability (every Forms object)

418 objects: DROPPED 354, MAPPED 63, TODO 1.

| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | BLOCK | `TITLE` | REGION | OIL_BUYERS_HERO | 1700 | - | MAPPED | OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE) |
| 2 | BLOCK | `EDI_MSG` | - | - | - | - | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19) |
| 3 | BLOCK | `LSIDE` | REGION | FUNCS (page 0 drawer) | 0 | - | MAPPED | OLB side function menu -> page 0 FUNCS, f345 list Page Functions |
| 4 | BLOCK | `TOOLBAR` | REGION | P0_ACTIONS (page 0 toolbar, f345) | 0 | - | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 5 | BLOCK | `OIL_BUYERS` | REGION | OIL_BUYERS (Form, key ROWID, i:u:d) | 1700 | - | MAPPED | single record, no WHERE clause, no ORDER BY; delete via page 0 DELETE |
| 6 | ITEM | `TITLE.CGSO$CHECK_BOX_U` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 7 | ITEM | `TITLE.CGSO$CHAR_ARB_ED` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 8 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 9 | ITEM | `TITLE.CGSO$CHAR_ARB_ORA_LOV` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 10 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 11 | ITEM | `TITLE.CGSO$CHAR_ARB_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 12 | ITEM | `TITLE.CGSO$CHAR_ARB` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 13 | ITEM | `TITLE.CGSO$CHAR_ARB_DO` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 14 | ITEM | `TITLE.SCREEN_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 15 | ITEM | `TITLE.USER_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 16 | ITEM | `TITLE.SYSTEM_DATE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 17 | ITEM | `TITLE.VERSION` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 18 | ITEM | `EDI_MSG.EDI_MSG_TXT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 19 | ITEM | `EDI_MSG.EDI_MSG_LOVE_BUT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 20 | ITEM | `LSIDE.FN1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 21 | ITEM | `LSIDE.FN50` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 22 | ITEM | `LSIDE.FN2` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 23 | ITEM | `LSIDE.FN49` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 24 | ITEM | `LSIDE.FN3` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 25 | ITEM | `LSIDE.FN48` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 26 | ITEM | `LSIDE.FN4` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 27 | ITEM | `LSIDE.FN47` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 28 | ITEM | `LSIDE.FN5` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 29 | ITEM | `LSIDE.FN46` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 30 | ITEM | `LSIDE.FN6` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 31 | ITEM | `LSIDE.FN45` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 32 | ITEM | `LSIDE.FN7` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 33 | ITEM | `LSIDE.FN44` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 34 | ITEM | `LSIDE.FN8` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 35 | ITEM | `LSIDE.FN43` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 36 | ITEM | `LSIDE.FN9` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 37 | ITEM | `LSIDE.FN42` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 38 | ITEM | `LSIDE.FN10` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 39 | ITEM | `LSIDE.FN41` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 40 | ITEM | `LSIDE.FN11` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 41 | ITEM | `LSIDE.FN40` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 42 | ITEM | `LSIDE.FN12` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 43 | ITEM | `LSIDE.FN39` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 44 | ITEM | `LSIDE.FN13` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 45 | ITEM | `LSIDE.FN38` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 46 | ITEM | `LSIDE.FN14` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 47 | ITEM | `LSIDE.FN37` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 48 | ITEM | `LSIDE.FN15` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 49 | ITEM | `LSIDE.FN36` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 50 | ITEM | `LSIDE.FN16` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 51 | ITEM | `LSIDE.FN17` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 52 | ITEM | `LSIDE.FN34` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 53 | ITEM | `LSIDE.FN35` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 54 | ITEM | `LSIDE.FN18` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 55 | ITEM | `LSIDE.FN33` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 56 | ITEM | `LSIDE.FN19` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 57 | ITEM | `LSIDE.FN32` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 58 | ITEM | `LSIDE.FN20` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 59 | ITEM | `LSIDE.FN31` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 60 | ITEM | `LSIDE.FN21` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 61 | ITEM | `LSIDE.FN30` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 62 | ITEM | `LSIDE.FN22` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 63 | ITEM | `LSIDE.FN29` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 64 | ITEM | `LSIDE.FN23` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 65 | ITEM | `LSIDE.FN28` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 66 | ITEM | `LSIDE.FN24` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 67 | ITEM | `LSIDE.FN27` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 68 | ITEM | `LSIDE.FN25` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 69 | ITEM | `LSIDE.FN26` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 70 | ITEM | `TOOLBAR.DUMMY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 71 | ITEM | `TOOLBAR.SAVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 72 | ITEM | `TOOLBAR.CLEAR_ALL` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 73 | ITEM | `TOOLBAR.EXIT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 74 | ITEM | `TOOLBAR.EXIT1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 75 | ITEM | `TOOLBAR.ENTER` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 76 | ITEM | `TOOLBAR.EXECUTE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 77 | ITEM | `TOOLBAR.REMOVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 78 | ITEM | `TOOLBAR.LIST_VALUE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 79 | ITEM | `TOOLBAR.HELP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 80 | ITEM | `TOOLBAR.LAST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 81 | ITEM | `TOOLBAR.RE_ENTER_QUERY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 82 | ITEM | `TOOLBAR.FIRST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 83 | ITEM | `TOOLBAR.PAGE_UP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 84 | ITEM | `TOOLBAR.PAGE_DOWN` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 85 | ITEM | `TOOLBAR.FUN_BUT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 86 | ITEM | `OIL_BUYERS.PORT_CD` | PAGE_ITEM | P1700_PORT_CD | 1700 | - | MAPPED | spec section 4 |
| 87 | ITEM | `OIL_BUYERS.PORT_CD2` | - | - | - | - | DROPPED | LOV button of PORT_CD: the item is never enterable |
| 88 | ITEM | `OIL_BUYERS.PORT_NAME` | PAGE_ITEM | P1700_PORT_NAME | 1700 | - | MAPPED | spec section 4 |
| 89 | ITEM | `OIL_BUYERS.BUYER_NBR` | PAGE_ITEM | P1700_BUYER_NBR | 1700 | - | MAPPED | spec section 4 |
| 90 | ITEM | `OIL_BUYERS.BUYER_EXT_NBR` | PAGE_ITEM | P1700_BUYER_EXT_NBR | 1700 | - | MAPPED | spec section 4 |
| 91 | ITEM | `OIL_BUYERS.BUYER_ARBC_NAME` | PAGE_ITEM | P1700_BUYER_ARBC_NAME | 1700 | - | MAPPED | spec section 4 |
| 92 | ITEM | `OIL_BUYERS.BUYER_ENG_NAME` | PAGE_ITEM | P1700_BUYER_ENG_NAME | 1700 | - | MAPPED | spec section 4 |
| 93 | ITEM | `OIL_BUYERS.STD_NAME` | PAGE_ITEM | P1700_STD_NAME | 1700 | - | MAPPED | spec section 4 |
| 94 | ITEM | `OIL_BUYERS.CRTY_ARBC_NAME` | PAGE_ITEM | P1700_CRTY_ARBC_NAME | 1700 | - | MAPPED | spec section 4 |
| 95 | ITEM | `OIL_BUYERS.CTRY_CD2` | PAGE_ITEM | P1700_CTRY_CD2 | 1700 | - | MAPPED | spec section 4 (column CTRY_CD) |
| 96 | ITEM | `OIL_BUYERS.CTRY_CD22` | - | - | - | - | DROPPED | LOV button of CTRY_CD2 -> Popup LOV button of P1700_CTRY_CD2 |
| 97 | ITEM | `OIL_BUYERS.RMRKS` | PAGE_ITEM | P1700_RMRKS | 1700 | - | MAPPED | spec section 4 |
| 98 | TRIGGER | `FORM.KEY-EDIT` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 99 | TRIGGER | `FORM.KEY-DUPREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 100 | TRIGGER | `FORM.PRE-FORM` | - | - | - | - | DROPPED | NIB.PRE_FORM, version globals, NLS date format, help globals |
| 101 | TRIGGER | `FORM.WHEN-NEW-FORM-INSTANCE` | PROCESS | PARAMETERS / HEADER TITLE | 1700 | - | MAPPED | NIB frame; globals it clears are unused |
| 102 | TRIGGER | `FORM.WHEN-WINDOW-ACTIVATED` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 103 | TRIGGER | `FORM.KEY-ENTQRY` | PAGE | SPSS1700_SEARCH | 170001 | - | MAPPED | NIB.KEY_ENTQRY -> page 0 SEARCH |
| 104 | TRIGGER | `FORM.ON-ERROR` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 105 | TRIGGER | `FORM.ON-MESSAGE` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 106 | TRIGGER | `FORM.KEY-CLRBLK` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_CLRBLK |
| 107 | TRIGGER | `FORM.KEY-DELREC` | PROCESS | Process form - DELETE | 1700 | - | MAPPED | NIB.KEY_DELREC; the block trigger OIL_BUYERS.KEY-DELREC runs instead |
| 108 | TRIGGER | `FORM.KEY-F5` | PROCESS | Process form | 1700 | - | MAPPED | NIB.KEY_F5 (commit) -> page 0 CREATE / SAVE |
| 109 | TRIGGER | `FORM.KEY-F4` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 110 | TRIGGER | `FORM.KEY-NXTREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 111 | TRIGGER | `FORM.KEY-PRVREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 112 | TRIGGER | `FORM.KEY-DOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 113 | TRIGGER | `FORM.KEY-UP` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 114 | TRIGGER | `FORM.KEY-SCRUP` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 115 | TRIGGER | `FORM.KEY-SCRDOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 116 | TRIGGER | `FORM.KEY-PRINT` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 117 | TRIGGER | `FORM.KEY-EXIT` | BUTTON | BACK (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_EXIT |
| 118 | TRIGGER | `FORM.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 119 | TRIGGER | `FORM.KEY-EXEQRY` | PAGE | SPSS1700_SEARCH | 170001 | - | MAPPED | NIB.KEY_EXEQRY -> search grid |
| 120 | TRIGGER | `FORM.KEY-F9` | REGION | FUNCS (page 0) | 0 | - | MAPPED | functions menu (no function of this form) |
| 121 | TRIGGER | `FORM.WHEN-TIMER-EXPIRED` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 122 | TRIGGER | `FORM.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 123 | TRIGGER | `TITLE.CGSO$CHAR_ARB_ED.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 124 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 125 | TRIGGER | `TITLE.CGSO$CHAR_ARB_MLINE.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 126 | TRIGGER | `TITLE.CGSO$CHAR_ARB.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 127 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 128 | TRIGGER | `TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 129 | TRIGGER | `EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 130 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 131 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 132 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 133 | TRIGGER | `LSIDE.FN50.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 134 | TRIGGER | `LSIDE.FN50.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 135 | TRIGGER | `LSIDE.FN50.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 136 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 137 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 138 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 139 | TRIGGER | `LSIDE.FN49.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 140 | TRIGGER | `LSIDE.FN49.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 141 | TRIGGER | `LSIDE.FN49.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 142 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 143 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 144 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 145 | TRIGGER | `LSIDE.FN48.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 146 | TRIGGER | `LSIDE.FN48.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 147 | TRIGGER | `LSIDE.FN48.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 148 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 149 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 150 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 151 | TRIGGER | `LSIDE.FN47.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 152 | TRIGGER | `LSIDE.FN47.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 153 | TRIGGER | `LSIDE.FN47.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 154 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 155 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 156 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 157 | TRIGGER | `LSIDE.FN46.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 158 | TRIGGER | `LSIDE.FN46.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 159 | TRIGGER | `LSIDE.FN46.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 160 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 161 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 162 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 163 | TRIGGER | `LSIDE.FN45.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 164 | TRIGGER | `LSIDE.FN45.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 165 | TRIGGER | `LSIDE.FN45.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 166 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 167 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 168 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 169 | TRIGGER | `LSIDE.FN44.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 170 | TRIGGER | `LSIDE.FN44.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 171 | TRIGGER | `LSIDE.FN44.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 172 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 173 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 174 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 175 | TRIGGER | `LSIDE.FN43.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 176 | TRIGGER | `LSIDE.FN43.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 177 | TRIGGER | `LSIDE.FN43.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 178 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 179 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 180 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 181 | TRIGGER | `LSIDE.FN42.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 182 | TRIGGER | `LSIDE.FN42.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 183 | TRIGGER | `LSIDE.FN42.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 184 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 185 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 186 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 187 | TRIGGER | `LSIDE.FN41.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 188 | TRIGGER | `LSIDE.FN41.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 189 | TRIGGER | `LSIDE.FN41.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 190 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 191 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 192 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 193 | TRIGGER | `LSIDE.FN40.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 194 | TRIGGER | `LSIDE.FN40.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 195 | TRIGGER | `LSIDE.FN40.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 196 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 197 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 198 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 199 | TRIGGER | `LSIDE.FN39.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 200 | TRIGGER | `LSIDE.FN39.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 201 | TRIGGER | `LSIDE.FN39.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 202 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 203 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 204 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 205 | TRIGGER | `LSIDE.FN38.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 206 | TRIGGER | `LSIDE.FN38.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 207 | TRIGGER | `LSIDE.FN38.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 208 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 209 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 210 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 211 | TRIGGER | `LSIDE.FN37.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 212 | TRIGGER | `LSIDE.FN37.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 213 | TRIGGER | `LSIDE.FN37.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 214 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 215 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 216 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 217 | TRIGGER | `LSIDE.FN36.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 218 | TRIGGER | `LSIDE.FN36.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 219 | TRIGGER | `LSIDE.FN36.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 220 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 221 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 222 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 223 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 224 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 225 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 226 | TRIGGER | `LSIDE.FN34.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 227 | TRIGGER | `LSIDE.FN34.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 228 | TRIGGER | `LSIDE.FN34.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 229 | TRIGGER | `LSIDE.FN35.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 230 | TRIGGER | `LSIDE.FN35.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 231 | TRIGGER | `LSIDE.FN35.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 232 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 233 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 234 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 235 | TRIGGER | `LSIDE.FN33.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 236 | TRIGGER | `LSIDE.FN33.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 237 | TRIGGER | `LSIDE.FN33.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 238 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 239 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 240 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 241 | TRIGGER | `LSIDE.FN32.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 242 | TRIGGER | `LSIDE.FN32.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 243 | TRIGGER | `LSIDE.FN32.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 244 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 245 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 246 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 247 | TRIGGER | `LSIDE.FN31.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 248 | TRIGGER | `LSIDE.FN31.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 249 | TRIGGER | `LSIDE.FN31.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 250 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 251 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 252 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 253 | TRIGGER | `LSIDE.FN30.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 254 | TRIGGER | `LSIDE.FN30.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 255 | TRIGGER | `LSIDE.FN30.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 256 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 257 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 258 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 259 | TRIGGER | `LSIDE.FN29.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 260 | TRIGGER | `LSIDE.FN29.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 261 | TRIGGER | `LSIDE.FN29.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 262 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 263 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 264 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 265 | TRIGGER | `LSIDE.FN28.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 266 | TRIGGER | `LSIDE.FN28.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 267 | TRIGGER | `LSIDE.FN28.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 268 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 269 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 270 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 271 | TRIGGER | `LSIDE.FN27.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 272 | TRIGGER | `LSIDE.FN27.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 273 | TRIGGER | `LSIDE.FN27.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 274 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 275 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 276 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 277 | TRIGGER | `LSIDE.FN26.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 278 | TRIGGER | `LSIDE.FN26.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 279 | TRIGGER | `LSIDE.FN26.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 280 | TRIGGER | `TOOLBAR.KEY-DOWN` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 281 | TRIGGER | `TOOLBAR.KEY-UP` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 282 | TRIGGER | `TOOLBAR.KEY-NEXT-ITEM` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 283 | TRIGGER | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 284 | TRIGGER | `TOOLBAR.CLEAR_ALL.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 285 | TRIGGER | `TOOLBAR.EXIT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 286 | TRIGGER | `TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 287 | TRIGGER | `TOOLBAR.ENTER.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 288 | TRIGGER | `TOOLBAR.EXECUTE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 289 | TRIGGER | `TOOLBAR.REMOVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 290 | TRIGGER | `TOOLBAR.LIST_VALUE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 291 | TRIGGER | `TOOLBAR.HELP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 292 | TRIGGER | `TOOLBAR.LAST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 293 | TRIGGER | `TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 294 | TRIGGER | `TOOLBAR.FIRST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 295 | TRIGGER | `TOOLBAR.PAGE_UP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 296 | TRIGGER | `TOOLBAR.PAGE_DOWN.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 297 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-UP` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 298 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 299 | TRIGGER | `OIL_BUYERS.ON-ERROR` | MESSAGE | OBYR_PK, OBYR_SDP_FK, OBYR_CTRY_FK, VB_OBYR_FK | - | - | MAPPED | constraint texts -> Text Messages (FORMS_APX.apex_error_handler); ORA-01031 texts dropped |
| 300 | TRIGGER | `OIL_BUYERS.POST-QUERY` | PROCESS | POST-QUERY | 1700 | SPSS1700.POST_QUERY | MAPPED | Before Header after Initialize form |
| 301 | TRIGGER | `OIL_BUYERS.KEY-DELREC` | PROCESS | PRE-DELETE + Process form - DELETE | 1700 | SPSS1700.PRE_DELETE | MAPPED | CGRI$CHK_OIL_BUYERS -> bill of lading check; TMPLT.KEY_DELETE_RECORD confirm -> page 0 DELETE Confirm |
| 302 | TRIGGER | `OIL_BUYERS.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 303 | TRIGGER | `OIL_BUYERS.PRE-DELETE` | PROCESS | PRE-DELETE | 1700 | SPSS1700.PRE_DELETE | MAPPED | activity 3 |
| 304 | TRIGGER | `OIL_BUYERS.PRE-INSERT` | PROCESS | PRE-INSERT | 1700 | SPSS1700.PRE_INSERT | MAPPED | BUYER_EXT_NBR unique (18-417), GNRL.GET_SEQUENCE_VALUE SEA_OIL_BUYER_NBR, STD_NAME, activity 1 |
| 305 | TRIGGER | `OIL_BUYERS.PRE-QUERY` | PROCESS | EXECUTE-QUERY | 1700 | SPSS1700.PRE_QUERY | MAPPED | globals of BUYER_NBR -> request EXECUTE_QUERY |
| 306 | TRIGGER | `OIL_BUYERS.PRE-UPDATE` | PROCESS | PRE-UPDATE | 1700 | SPSS1700.PRE_UPDATE | MAPPED | changed BUYER_EXT_NBR unique (18-417), activity 2 |
| 307 | TRIGGER | `OIL_BUYERS.WHEN-CREATE-RECORD` | PROCESS | WHEN-CREATE-RECORD | 1700 | SPSS1700.WHEN_CREATE_RECORD | MAPPED | PORT_CD, PORT_NAME; PORT_CD disabled -> readonly item |
| 308 | TRIGGER | `OIL_BUYERS.PORT_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | LOV of an item that is never enterable |
| 309 | TRIGGER | `OIL_BUYERS.PORT_CD.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | CGFK check of a never-entered item |
| 310 | TRIGGER | `OIL_BUYERS.PORT_CD2.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | LOV button of a non-enterable item |
| 311 | TRIGGER | `OIL_BUYERS.PORT_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 312 | TRIGGER | `OIL_BUYERS.BUYER_NBR.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 313 | TRIGGER | `OIL_BUYERS.BUYER_NBR.WHEN-VALIDATE-ITEM` | VALIDATION | BUYER_NBR VALIDATION + DA BUYER_NBR WHEN-VALIDATE-ITEM | 1700 | SPSS1700.BUYER_NBR_VALIDATION | MAPPED | message 18-20, then EXECUTE_QUERY |
| 314 | TRIGGER | `OIL_BUYERS.BUYER_EXT_NBR.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 315 | TRIGGER | `OIL_BUYERS.BUYER_ARBC_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 316 | TRIGGER | `OIL_BUYERS.BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE` | BRANCH | SPSS1700 - stay in the form | 1700 | - | MAPPED | EXEC_QUERY_NOW -> CLEAR_BLOCK + EXECUTE_QUERY = page reload with P0_PAGE_PK |
| 317 | TRIGGER | `OIL_BUYERS.BUYER_ENG_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 318 | TRIGGER | `OIL_BUYERS.CRTY_ARBC_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 319 | TRIGGER | `OIL_BUYERS.CTRY_CD2.KEY-LISTVAL` | LOV | LOV_COUNTRIES | 1700 | - | MAPPED | PU LOV_CTR (CALL_FORM LOV_CTR) -> Popup LOV |
| 320 | TRIGGER | `OIL_BUYERS.CTRY_CD2.WHEN-VALIDATE-ITEM` | VALIDATION | CTRY_CD2 VALIDATION + DA CTRY_CD2 WHEN-VALIDATE-ITEM | 1700 | SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM | MAPPED | active country 1-80, CRTY_ARBC_NAME; empty code clears the name (CGSF$CLRLU) |
| 321 | TRIGGER | `OIL_BUYERS.CTRY_CD22.WHEN-BUTTON-PRESSED` | LOV | LOV_COUNTRIES (Popup LOV button) | 1700 | - | MAPPED | GO_ITEM + LIST_VALUES |
| 322 | TRIGGER | `OIL_BUYERS.RMRKS.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 323 | PROGRAM_UNIT | `CHECK_TIMEOUT` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 324 | PROGRAM_UNIT | `MOUSE_CLICK` | REGION | FUNCS (page 0) | 0 | - | MAPPED | function list click |
| 325 | PROGRAM_UNIT | `TOGGEL_WND` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 326 | PROGRAM_UNIT | `PRINT_REPORT` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 327 | PROGRAM_UNIT | `EXECUTE_FUNCTION` | REGION | FUNCS (page 0) | 0 | - | MAPPED | f345 Page Functions (no function of this form) |
| 328 | PROGRAM_UNIT | `TERMINATE_FUN` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 329 | PROGRAM_UNIT | `CHECK_EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 330 | PROGRAM_UNIT | `CHECK_EDI_MSG_TIMER` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 331 | PROGRAM_UNIT | `CHECK_EDI_ROLE_ID` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 332 | PROGRAM_UNIT | `EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 333 | PROGRAM_UNIT | `FOR_EDI_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 334 | PROGRAM_UNIT | `RETURN_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 335 | PROGRAM_UNIT | `TURN_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 336 | PROGRAM_UNIT | `WHEN_TIMER_EXPIRED_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 337 | PROGRAM_UNIT | `CGFK$QRY_OIL_BUYERS_OBYR_SDP_F` | PACKAGE | SPSS1700.POST_QUERY | - | SPSS1700.POST_QUERY | MAPPED | port name (private port_name) |
| 338 | PROGRAM_UNIT | `CGFK$CHK_OIL_BUYERS_OBYR_SDP_F` | - | - | - | - | DROPPED | PORT_CD is never entered |
| 339 | PROGRAM_UNIT | `CGFK$QRY_OIL_BUYERS_OBYR_CTRY_` | PACKAGE | SPSS1700.POST_QUERY | - | SPSS1700.POST_QUERY | MAPPED | country name (private country_name) |
| 340 | PROGRAM_UNIT | `CGFK$CHK_OIL_BUYERS_OBYR_CTRY_` | PACKAGE | SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM | - | SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM | MAPPED | covered by the active-country check (private country_name) |
| 341 | PROGRAM_UNIT | `CGSF$CLRLU_OIL_BUYERS_OBYR_CTR` | PACKAGE | SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM | - | SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM | MAPPED | empty code -> empty name |
| 342 | PROGRAM_UNIT | `CGRI$CHK_OIL_BUYERS` | PACKAGE | SPSS1700.PRE_DELETE | - | SPSS1700.PRE_DELETE | MAPPED | VSSL_BLS check (private bill_of_lading_exists), message MSGGETTEXT 5 (CIC_AMSG mess_list 5, Arabic) |
| 343 | PROGRAM_UNIT | `CGTE$CHECK_CONSTRAINT_VIO` | MESSAGE | OBYR_PK | - | - | MAPPED | ORA-00001 text; SDP_PK / CTRY_PK are other tables |
| 344 | PROGRAM_UNIT | `LOV_CTR` | LOV | LOV_COUNTRIES | 1700 | - | MAPPED | CALL_FORM LOV_CTR (STATUS = 1) -> Popup LOV (LOV_APX.LOV_COUNTRIES); EXEC_QUERY_NOW := 1 dropped |
| 345 | PROGRAM_UNIT | `EXEC_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 346 | PROGRAM_UNIT | `ADJ_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 347 | LOV | `CGFK$OIL_BUYERS_PORT_CD` | - | - | - | - | DROPPED | LOV of PORT_CD, never shown (item not enterable) |
| 348 | LOV | `CGFK$OIL_BUYERS_CTRY_CD2` | LOV | LOV_COUNTRIES | 1700 | - | MAPPED | KEY-LISTVAL calls LOV_CTR instead; same list (active countries) |
| 349 | RECORD_GROUP | `CGFK$OIL_BUYERS_PORT_CD` | - | - | - | - | DROPPED | record group of the PORT_CD LOV |
| 350 | RECORD_GROUP | `CGFK$OIL_BUYERS_CTRY_CD2` | LOV | LOV_COUNTRIES | 1700 | - | MAPPED | COUNTRIES |
| 351 | LOV_FORM | `LOV_CTR` | LOV | LOV_COUNTRIES (LOV_APX.LOV_COUNTRIES, SPSS1100 export) | 1700 | - | MAPPED | CTRY_CD2, STATUS = 1 |
| 352 | ALERT | `USR_CONFIRM_B` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 353 | ALERT | `USR_CONFIRM` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | TMPLT.KEY_DELETE_RECORD STR.DispAlert WARNING / CONFIRM |
| 354 | ALERT | `USR_WARNING_C` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 355 | ALERT | `USR_WARNING_B` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | TMPLT.KEY_DELETE_RECORD STR.DispAlert WARNING / CONFIRM |
| 356 | ALERT | `CFG_WARNING_A` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 357 | ALERT | `CFG_INFORMATION` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispArbMsg / DispAlert ERROR / INFORMATION |
| 358 | ALERT | `CFG_ERROR` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispArbMsg / DispAlert ERROR / INFORMATION |
| 359 | ALERT | `CFG_SYSTEM_ERROR` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 360 | ALERT | `CFG_ASK_COMMIT` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 361 | PARAMETER | `P_SHPG_AGNT_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 362 | PARAMETER | `P_CTRL_LAST_EXEC_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 363 | PARAMETER | `P_BANK_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 364 | PARAMETER | `P_BANK_BRNCH_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 365 | PARAMETER | `P_BRKR_PORT_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 366 | PARAMETER | `P_LIC_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 367 | PARAMETER | `P_BRKR_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 368 | PARAMETER | `P_CLASS_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 369 | PARAMETER | `P_JOB_ID` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 370 | PARAMETER | `P_CURRENT_ITEM` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 371 | PARAMETER | `P_GROUP_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 372 | PARAMETER | `P_USER_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 373 | PARAMETER | `P_PORT_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 374 | PARAMETER | `P_CURR_PORT_CD` | APP_ITEM | P_CURR_PORT_CD | - | - | MAPPED | f345 application item |
| 375 | PARAMETER | `P_MODULE_ID` | PAGE_ITEM | P1700_MODULE_ID | 1700 | - | MAPPED | FORMS_APX.GET_MODULE_ID |
| 376 | PARAMETER | `P_MODULE_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 377 | PARAMETER | `P_APPLICATION_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 378 | PARAMETER | `P_USER_ID` | APP_ITEM | SSO_APP_USER | - | - | MAPPED | f345 application item |
| 379 | PARAMETER | `P_WS_ID` | APP_ITEM | P_GLOBAL_V_WS_ID | - | - | MAPPED | f345 application item |
| 380 | PARAMETER | `P_USER_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 381 | PARAMETER | `CG$STARTUP_MODE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 382 | CANVAS | `LSIDE` | - | - | - | - | DROPPED | OLB frame canvas |
| 383 | CANVAS | `EDI_MSG` | - | - | - | - | DROPPED | OLB frame canvas |
| 384 | CANVAS | `TITLE` | - | - | - | - | DROPPED | OLB frame canvas |
| 385 | CANVAS | `TOOLBAR` | - | - | - | - | DROPPED | OLB frame canvas |
| 386 | CANVAS | `CG$PAGE_1` | PAGE | SPSS1700 | 1700 | - | MAPPED | region OIL_BUYERS |
| 387 | WINDOW | `CGSO$WINDOW_1` | PAGE | SPSS1700 | 1700 | - | MAPPED | one page |
| 388 | LIBRARY | `OFGTEL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 389 | LIBRARY | `OFGMES` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 390 | LIBRARY | `OFGHPL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 391 | LIBRARY | `CIC_AMSG` | MESSAGE | OBYR_PK, VB_OBYR_FK / PRE_DELETE text | - | - | MAPPED | Des$Form_errors.MSGGETTEXT 5 / 6 -> Arabic mess_list texts (scripts/cic_amsg.py) |
| 392 | LIBRARY | `SEC_LIB` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 393 | LIBRARY | `CAPTION` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 394 | LIBRARY | `OFGBSL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 395 | LIBRARY | `D2KWUTIL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 396 | LIBRARY | `CUSTOMDLL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 397 | LIBRARY | `D2KWUTIL_PDF` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 398 | LIBRARY | `GETCOMP` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 399 | LIBRARY | `OFGTAB` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 400 | LIBRARY | `PICKLIST` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 401 | LIBRARY | `POS` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 402 | LIBRARY | `SCDLL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 403 | LIBRARY | `VCDLL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 404 | LIBRARY | `CIC_LIB` | PACKAGE | FORMS_APX / ACTIVITY_DB | - | - | MAPPED | STR -> FORMS_APX, ACTIVITY -> ACTIVITY_DB, TMPLT.KEY_DELETE_RECORD -> page 0 DELETE, TMPLT -> FUNCS |
| 405 | GLOBAL | `PORT_CD` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1700 | SPSS1700.PRE_QUERY | MAPPED | query key |
| 406 | GLOBAL | `BUYER_NBR` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1700 | SPSS1700.PRE_QUERY | MAPPED | query key |
| 407 | GLOBAL | `EXEC_QUERY_NOW` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1700 | SPSS1700.PRE_QUERY | MAPPED | query key |
| 408 | GLOBAL | `CTRY_CD` | - | - | - | - | DROPPED | return values of the LOV form LOV_CTR -> Popup LOV |
| 409 | GLOBAL | `CRTY_ARBC_NAME` | - | - | - | - | DROPPED | return values of the LOV form LOV_CTR -> Popup LOV |
| 410 | GLOBAL | `CURRENT_VER` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 411 | GLOBAL | `CG$HP_HFILE` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 412 | GLOBAL | `CG$HP_HPATH` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 413 | GLOBAL | `EXIT` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 414 | GLOBAL | `G_TIME_OUT` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 415 | GLOBAL | `SYSTEM_OBJ` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 416 | GLOBAL | `TIMER` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 417 | EXTERNAL | `GNRL.GET_SEQUENCE_VALUE` | PACKAGE | SPSS1700.PRE_INSERT | - | SPSS1700.PRE_INSERT | MAPPED | called unchanged (MISSING SOURCE) |
| 418 | EXTERNAL | `block OIL_BUYERS without WHERE clause` | PAGE | SPSS1700_SEARCH (every port) | 170001 | - | TODO | data scope to confirm (inventory 15 #2) |
