# SPSS1100 – APEX 21.2 Page Specification (step 03)

- **Form:** SPSS1100 (module `SPSS1100`) – صيانة بيانات البواخر (table `SHIPS`)
- **Application:** **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`); first SPSS form: this
  export creates the page group `SPSS` and the shared LOVs `LOV_REC_STATUS`, `LOV_SHIP_TYPE`, `LOV_COUNTRIES`
- **Package:** `SPSS1100` version 002 (`plsql/SPSS1100/`), logic report `analysis/SPSS1100/SPSS1100_logic_extraction.md`;
  no change to `LOV_APX` / `FORMS_APX`
- **Standard:** f345 (`apex/Reference/f345.sql`), CLAUDE.md §4a–§4d, `docs/f345_reference_standard.md`
- **Design data:** `scripts/gen_apex_spss1100.py` (ITEMS, PROCESSES, DAS …); this file is rendered from it by
  `work/SPSS1100/step03/build_spec.py`, the traceability (§14) and `registry/SPSS1100_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-29 by Claude Code.

## 0. Decisions that shape the page

| # | Decision | Reason / source |
|---|---|---|
| 1 | Main page **1100** `SPSS1100`, search page **110001** `SPSS1100_SEARCH` (modal 1800×800), page group `SPSS` (new, id 8110000000010, reused by the next SPSS exports) | f345 standard §3; application plan |
| 2 | Block SHIPS = native **Form** region on the table, key **ROWID** (= `P0_PAGE_PK`, URL-safe from the search page), operations `i:u:d` | the block inserts, updates (by rule) and deletes |
| 3 | Read only: PORT_CD always (readonly Text Field, WHEN-CREATE-RECORD disables it); SHIP_CD on a queried record (`record`); every other enterable item when `SPSS1100.SHIPS_IS_READ_ONLY` (`locked`: the ship has a vessel manifest); PRE_UPDATE checks the same rule on the server | WHEN-NEW-RECORD-INSTANCE `SET_BLOCK_PROPERTY UPDATE_ALLOWED` |
| 4 | Typing an existing SHIP_CD on a new record: DA check (18-43) + Submit `EXECUTE_QUERY`; process `EXECUTE-QUERY` sets `P0_PAGE_PK` | SHIP_CD.WHEN-VALIDATE-ITEM + PRE-QUERY + SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE (IMPR1210 pattern) |
| 5 | LOV form `LOV_CTR` → Popup LOV `LOV_COUNTRIES` (`LOV_APX.LOV_COUNTRIES`, active countries) on NTLY_CTRY_CD; DA on change = the WHEN-VALIDATE-ITEM (1-80, CRTY_ARBC_NAME) | KEY-LISTVAL → PU LOV_CTR, button NTLY_CTRY_CD2 |
| 6 | Pop lists SHIP_STATUS / SHIP_TYPE_CD → Select Lists on `LOV_REC_STATUS` / `LOV_SHIP_TYPE` (`LOV_APX.REFERENCE_CODES`), default 1 | CGDV$POPULATE_DYNAMIC_LISTS |
| 7 | Delete = page 0 DELETE (f345 Confirm "هل أنت متأكد من عملية الحذف") → `PRE-DELETE` (manifest check, activity 3) → `Process form - DELETE` → `P0_PAGE_PK` cleared | SHIPS.KEY-DELREC (TMPLT.KEY_DELETE_RECORD + CGRI$CHK_SHIPS) + PRE-DELETE (IMPR1140 pattern) |
| 8 | Forms parameter `P_SHPG_AGNT_NBR` → hidden page item `P1100_P_SHPG_AGNT_NBR` (URL, checksum); `PRE_UPDATE` refuses the update when it is set | SHIPS.PRE-UPDATE (to confirm, inventory §15 #3) |
| 9 | The search page and the key check show ships of **every** port | block SHIPS has no WHERE clause (to confirm, inventory §15 #2) |
| 10 | Constraint errors → Text Messages `SHP_PK`, `SHP_UK`, `SHP_SDP_FK`, `SHP_CTRY_FK`, `VM_SHP_FK` (APEX error handler of FORMS_APX); the dead check `CGUV$CHK_SHP_UK` is dropped | SHIPS.ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO (inventory §14 #3) |
| 11 | No JavaScript action (Submit / Refresh are native); the only JavaScript client-side condition is the f345 `this.browserEvent.which === 13` of SEARCH KEY-ENTER | CLAUDE.md §4c |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| SHIPS | base table, one record shown, insert; update by rule; delete | Form region on page 1100 + search IG on page 110001 |
| TITLE, EDI_MSG, LSIDE, TOOLBAR | OLB frame | f345 page template, hero region, page 0 toolbar, FUNCS drawer |

## 2. Pages

| Page | Name / alias | Mode | Template / class | Source |
|---|---|---|---|---|
| 1100 | SPSS1100 / SPSS1100 | Normal, protection C, Warn on Unsaved Changes = Yes | Zatca-Minimal_No_Navigation, `zf` | window CGSO$WINDOW_1, canvas CG$PAGE_1 |
| 110001 | SPSS1100_SEARCH / SPSS1100-SEARCH | Modal 1800×800, protection C | theme dialog, `zf` | Enter-Query / Execute-Query (page 0 SEARCH) |

## 3. Regions

| Page | Region (static id) | Type / template | Source |
|---|---|---|---|
| 1100 | الهيدر (`SHIPS_HERO`) | Static HTML, Blank with Attributes, `cg-hero`, title `&P1100_HERO_TITLE.` (default "صيانة بيانات البواخر") | OLB block TITLE |
| 1100 | بيانات البواخر (`SHIPS`) | Form, table `SHIPS`, ROWID, `i:u:d`, Interactive Report template, `zatca-forms cg-form cg-card` | block SHIPS |
| 110001 | بحث (`SHIPS_SEARCH_CRITERIA`) | Static, text `P110001_SEARCH` + buttons SEARCH / CLEAR | Enter-Query criteria |
| 110001 | بيانات البواخر (`SHIPS_SEARCH`) | read-only IG, lazy loading, every row on opening (process `CLEAR SEARCH`); link `SHIP_CD` → page 1100 | block query (no WHERE, ORDER BY SHIP_CD) + POST-QUERY names |

Search grid query:

```sql
-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).
-- Block SHIPS: no WHERE clause (ships of every port, inventory 14 #2), ORDER BY SHIP_CD; POST-QUERY names.
SELECT x.*
  FROM (SELECT TRANSLATE(ROWIDTOCHAR(s.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space
               s.port_cd, p.port_name, s.ship_cd, st.rv_meaning AS ship_status_name,
               s.vssl_arbc_name, s.vssl_eng_name, ty.rv_meaning AS ship_type_name,
               s.ntly_ctry_cd, c.crty_arbc_name, s.imo_cd, s.tanker_owner_arbc_name, s.tanker_owner_eng_name
          FROM ships s, sd_ports p, countries c, cg_ref_codes st, cg_ref_codes ty
         WHERE p.port_cd (+) = s.port_cd
           AND c.ctry_cd (+) = s.ntly_ctry_cd
           AND st.rv_domain (+) = 'REC_STATUS' AND st.rv_low_value (+) = TO_CHAR(s.ship_status)
           AND ty.rv_domain (+) = 'SHIP_TYPE' AND ty.rv_low_value (+) = TO_CHAR(s.ship_type_cd)) x
 WHERE (:P110001_SEARCH IS NULL OR INSTR(UPPER(x.port_cd || '|' || x.port_name || '|' || x.ship_cd || '|' ||
                   x.ship_status_name || '|' || x.vssl_arbc_name || '|' || x.vssl_eng_name || '|' || x.ship_type_name || '|' ||
                   x.ntly_ctry_cd || '|' || x.crty_arbc_name || '|' || x.imo_cd || '|' || x.tanker_owner_arbc_name || '|' ||
                   x.tanker_owner_eng_name), UPPER(TRIM(:P110001_SEARCH))) > 0)
 ORDER BY x.ship_cd
```

## 4. Items (page 1100)

Canvas order (rows by Y, then X). Read only: `always` (display / readonly Text Field), `record` = `:P0_PAGE_PK IS NOT NULL`,
`locked` = `SPSS1100.SHIPS_IS_READ_ONLY(P_PORT_CD => :P1100_PORT_CD, P_SHIP_CD => :P1100_SHIP_CD)`. Database items that the
user must not type in are readonly Text Fields (`readonly tabindex="-1"`, CLAUDE.md §4c 3b): P1100_PORT_CD.

| Item | Type | Label | Column | Required | LOV / default | Read only | Source |
|---|---|---|---|---|---|---|---|
| `P1100_PORT_CD` | TEXT_FIELD (readonly) | جمرك التسجيل | PORT_CD | – | – | always | SHIPS.PORT_CD (CGSO$CHAR_ARB Required, Update Allowed = false; WHEN-CREATE-RECORD := P_CURR_PORT_CD and disabled; LOV CGFK$SHIPS_PORT_CD / button PORT_CD2 unreachable) |
| `P1100_PORT_NAME` | DISPLAY_ONLY | اسم الميناء | – | – | – | always | SHIPS.PORT_NAME (non-database CGSO$CHAR_ARB_DO; WHEN-CREATE-RECORD / POST-QUERY) |
| `P1100_SHIP_CD` | NUMBER_FIELD | رمز الناقلة | SHIP_CD | – | – | record | SHIPS.SHIP_CD (Update Allowed = false; empty on a new ship: PRE-INSERT GNRL.GET_SEQUENCE_VALUE SEA_SHIP_CD; a typed code queries that ship) |
| `P1100_SHIP_STATUS` | SELECT_LIST | حالة فاعلية الناقلة | SHIP_STATUS | Yes | LOV_REC_STATUS, default 1 | locked | SHIPS.SHIP_STATUS (List Item Required, default 1; CGDV$POPULATE_DYNAMIC_LISTS CG_REF_CODES REC_STATUS) |
| `P1100_VSSL_ENG_NAME` | TEXT_FIELD | اسم الناقلة انجليزي | VSSL_ENG_NAME | Yes | – | locked | SHIPS.VSSL_ENG_NAME (CGSO$CHAR_EN Required, 100 characters) |
| `P1100_SHIP_TYPE_CD` | SELECT_LIST | نوع الناقلة | SHIP_TYPE_CD | Yes | LOV_SHIP_TYPE, default 1 | locked | SHIPS.SHIP_TYPE_CD (List Item Required, default 1; CGDV$POPULATE_DYNAMIC_LISTS CG_REF_CODES SHIP_TYPE) |
| `P1100_NTLY_CTRY_CD` | POPUP_LOV | الجنسية | NTLY_CTRY_CD | Yes | LOV_COUNTRIES | locked | SHIPS.NTLY_CTRY_CD (Required; KEY-LISTVAL / button NTLY_CTRY_CD2 -> PU LOV_CTR, LOV form LOV_CTR STATUS = 1) |
| `P1100_CRTY_ARBC_NAME` | DISPLAY_ONLY | اسم الدولة | – | – | – | always | SHIPS.CRTY_ARBC_NAME (non-database CGSO$CHAR_ARB_DO; NTLY_CTRY_CD WHEN-VALIDATE-ITEM / POST-QUERY) |
| `P1100_IMO_CD` | NUMBER_FIELD | رقم الباخرة - IMO | IMO_CD | – | – | locked | SHIPS.IMO_CD (7 digits when entered; required for a nationality of country group 15, PU CHECK_IMO) |
| `P1100_TANKER_OWNER_ARBC_NAME` | TEXT_FIELD | اسم مالك الناقلة عربي | TANKER_OWNER_ARBC_NAME | – | – | locked | SHIPS.TANKER_OWNER_ARBC_NAME (CGSO$CHAR_ARB, 100 characters) |
| `P1100_TANKER_OWNER_ENG_NAME` | TEXT_FIELD | اسم مالك الناقلة انجليزي | TANKER_OWNER_ENG_NAME | – | – | locked | SHIPS.TANKER_OWNER_ENG_NAME (CGSO$CHAR_EN, 100 characters) |
| `P1100_VSSL_ARBC_NAME` | TEXT_FIELD | اسم الناقلة عربي | VSSL_ARBC_NAME | Yes | – | locked | SHIPS.VSSL_ARBC_NAME (CGSO$CHAR_ARB Required, 100 characters; PRE-INSERT STR.STRFORMAT -> VSSL_STD_NAME) |

Not displayed:

| Item | Type | Column | Source |
|---|---|---|---|
| `P1100_ROW_ID` | HIDDEN | ROWID | SHIPS ROWID (Form region primary key, = P0_PAGE_PK) |
| `P1100_VSSL_STD_NAME` | HIDDEN | VSSL_STD_NAME | SHIPS.VSSL_STD_NAME (not displayed; PRE-INSERT := STR.STRFORMAT(VSSL_ARBC_NAME)) |
| `P1100_P_SHPG_AGNT_NBR` | HIDDEN, protection S (URL) | – | Forms parameter P_SHPG_AGNT_NBR (PRE-UPDATE: no update when set; set from the URL, no caller passes it) |
| `P1100_MODULE_ID` | HIDDEN, protection S (URL) | – | f345 Page Functions: P<page>_MODULE_ID |
| `P1100_HERO_TITLE` | HIDDEN | – | f345 hero title (FORMS_APX.HEADER_TITLE) |

## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 110001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action (same text as TMPLT.KEY_DELETE_RECORD).

## 6. LOVs (new in application 203530)

| LOV | Query | Used by | Source |
|---|---|---|---|
| `LOV_REC_STATUS` | `return LOV_APX.REFERENCE_CODES(P_DOMAIN => 'REC_STATUS');` (Select List) | `P1100_SHIP_STATUS` | pop list SHIPS.SHIP_STATUS (CGDV$POPULATE_DYNAMIC_LISTS, domain REC_STATUS; same LOV as IMPR1140 in 202530) |
| `LOV_SHIP_TYPE` | `return LOV_APX.REFERENCE_CODES(P_DOMAIN => 'SHIP_TYPE');` (Select List) | `P1100_SHIP_TYPE_CD` | pop list SHIPS.SHIP_TYPE_CD (CGDV$POPULATE_DYNAMIC_LISTS, domain SHIP_TYPE) |
| `LOV_COUNTRIES` | `return LOV_APX.LOV_COUNTRIES;` – columns D, CRTY_ARBC_NAME (+ R) | `P1100_NTLY_CTRY_CD` | LOV form LOV_CTR (STATUS = 1: active countries) / CGFK$SHIPS_NTLY_CTRY_CD; same LOV as IMPR1110 in 202530 |

## 7. Validations (page 1100)

| Validation | Item | Code | Condition | Source |
|---|---|---|---|---|
| SHIP_CD VALIDATION | `P1100_SHIP_CD` | `RETURN SPSS1100.SHIP_CD_VALIDATION(P_PORT_CD => :P1100_PORT_CD, P_SHIP_CD => :P1100_SHIP_CD);` | `:REQUEST = 'CREATE'` | SHIPS.SHIP_CD.WHEN-VALIDATE-ITEM |
| NTLY_CTRY_CD VALIDATION | `P1100_NTLY_CTRY_CD` | `RETURN SPSS1100.NTLY_CTRY_CD_VALIDATION(P_NTLY_CTRY_CD => :P1100_NTLY_CTRY_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | SHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (active country, message 1-80) |
| IMO_CD VALIDATION | `P1100_IMO_CD` | `RETURN SPSS1100.IMO_CD_VALIDATION(P_IMO_CD => :P1100_IMO_CD);` | `:REQUEST IN ('CREATE', 'SAVE')` | SHIPS.IMO_CD.WHEN-VALIDATE-ITEM (7 digits) |
| (native) Value Required | `P1100_SHIP_STATUS`, `P1100_VSSL_ENG_NAME`, `P1100_SHIP_TYPE_CD`, `P1100_NTLY_CTRY_CD`, `P1100_VSSL_ARBC_NAME` | – | – | Required = true (and the "must be entered" branch of CGUV$CHK_KEYS_ON_VAL_FLD) |
| (process) CHECK_IMO | `P1100_IMO_CD` | `SPSS1100.CHECK_IMO` in PRE_INSERT / PRE_UPDATE | – | PU CHECK_IMO (nationality in country group 15 needs an IMO number) |

## 8. Processes (page 1100, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|
| BEFORE_HEADER | 10 | New | – | NEVER | f345 session setup copied from AGR1100 (condition Never) / standard 6 |
| BEFORE_HEADER | 20 | P0_PAGE_PK CHECK | `SPSS1100.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);` | – | f345 key (ROWID of SHIPS, URL-safe from page 110001; block without WHERE clause) |
| BEFORE_HEADER | 40 | PARAMETERS | `:P1100_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P1100_MODULE_ID, FORM_NAME => 'SPSS1100');` | – | f345 module id of the Page Functions list |
| BEFORE_HEADER | 70 | P0_PAGE_PK | `:P1100_ROW_ID := :P0_PAGE_PK;` | – | f345 (key = ROWID) |
| BEFORE_HEADER | 80 | Initialize form | NATIVE_FORM_INIT | – | block SHIPS fetch |
| BEFORE_HEADER | 82 | POST-QUERY | `SPSS1100.POST_QUERY(P_PORT_CD => :P1100_PORT_CD, P_NTLY_CTRY_CD => :P1100_NTLY_CTRY_CD, P_PORT_NAME => :P1100_PORT_NAME, P_CRTY_ARBC_NAME => :P1100_CRTY_ARBC_NAME);` | :P1100_ROW_ID IS NOT NULL | SHIPS.POST-QUERY |
| BEFORE_HEADER | 84 | WHEN-CREATE-RECORD | `SPSS1100.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P1100_PORT_CD, P_PORT_NAME => :P1100_PORT_NAME);` | :P1100_ROW_ID IS NULL | SHIPS.WHEN-CREATE-RECORD (PORT_CD, PORT_NAME of a new record; after Initialize form, which would clear them) |
| BEFORE_HEADER | 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P1100_MODULE_ID, P_HERO_TITLE => :P1100_HERO_TITLE, DEFAULT_TITLE => 'صيانة بيانات البواخر');` | – | f345 hero title (module title; SPSS2110 OPEN_SHIPS_FRM window title) |
| AFTER_SUBMIT | 5 | EXECUTE-QUERY | `:P0_PAGE_PK := SPSS1100.PRE_QUERY(P_PORT_CD => :P1100_PORT_CD, P_SHIP_CD => :P1100_SHIP_CD);` | :REQUEST = 'EXECUTE_QUERY' | SHIPS.PRE-QUERY + SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE (EXEC_QUERY_NOW -> EXECUTE_QUERY) |
| AFTER_SUBMIT | 10 | PRE-INSERT | `SPSS1100.PRE_INSERT(P_PORT_CD => :P1100_PORT_CD, P_NTLY_CTRY_CD => :P1100_NTLY_CTRY_CD, P_IMO_CD => :P1100_IMO_CD, P_VSSL_ARBC_NAME => :P1100_VSSL_ARBC_NAME, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_VSSL_STD_NAME => :P1100_VSSL_STD_NAME, P_SHIP_CD => :P1100_SHIP_CD);` | :P0_PAGE_PK IS NULL AND :REQUEST = 'CREATE' | SHIPS.PRE-INSERT (+ PU CHECK_IMO) |
| AFTER_SUBMIT | 20 | PRE-UPDATE | `SPSS1100.PRE_UPDATE(P_PORT_CD => :P1100_PORT_CD, P_SHIP_CD => :P1100_SHIP_CD, P_NTLY_CTRY_CD => :P1100_NTLY_CTRY_CD, P_IMO_CD => :P1100_IMO_CD, P_SHPG_AGNT_NBR => :P1100_P_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE' | SHIPS.PRE-UPDATE (+ WHEN-NEW-RECORD-INSTANCE update rule, PU CHECK_IMO) |
| AFTER_SUBMIT | 30 | PRE-DELETE | `SPSS1100.PRE_DELETE(P_PORT_CD => :P1100_PORT_CD, P_SHIP_CD => :P1100_SHIP_CD, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE' | SHIPS.KEY-DELREC (CGRI$CHK_SHIPS) + SHIPS.PRE-DELETE |
| AFTER_SUBMIT | 40 | Process form | NATIVE_FORM_DML | :REQUEST IN ('CREATE', 'SAVE') | block SHIPS DML (insert / update) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 41 | Process form - DELETE | NATIVE_FORM_DML | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE' | block SHIPS DML (delete; TMPLT.KEY_DELETE_RECORD DELETE_RECORD + COMMIT) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 80 | P0_PAGE_PK AFTER INSERT | `:P0_PAGE_PK := :P1100_ROW_ID;` | :REQUEST = 'CREATE' | f345 |
| AFTER_SUBMIT | 85 | P0_PAGE_PK AFTER DELETE | `:P0_PAGE_PK := NULL;` | :REQUEST = 'DELETE' | f345 (as IMPR1140) |

Page 110001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions (page 1100)

| DA | Event | Element | Condition | Actions | Source |
|---|---|---|---|---|---|
| SHIP_CD WHEN-VALIDATE-ITEM | change | P1100_SHIP_CD | NOT_NULL | FOS `FORMS_APX.CHECK_ERROR(SPSS1100.SHIP_CD_VALIDATION(P_PORT_CD => :P1100_PORT_CD, P_SHIP_CD => :P1100_SHIP_CD));` (submit P1100_PORT_CD, P1100_SHIP_CD, return –); Submit Page `EXECUTE_QUERY` | SHIPS.SHIP_CD.WHEN-VALIDATE-ITEM (message 18-43; :GLOBAL.EXEC_QUERY_NOW -> SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE EXECUTE_QUERY) |
| NTLY_CTRY_CD WHEN-VALIDATE-ITEM | change | P1100_NTLY_CTRY_CD | NOT_NULL | FOS `SPSS1100.NTLY_CTRY_CD_VALIDATE_ITEM(P_NTLY_CTRY_CD => :P1100_NTLY_CTRY_CD, P_CRTY_ARBC_NAME => :P1100_CRTY_ARBC_NAME);` (submit P1100_NTLY_CTRY_CD, return P1100_CRTY_ARBC_NAME) | SHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (active country 1-80, CRTY_ARBC_NAME); also after the Popup LOV LOV_COUNTRIES (PU LOV_CTR) |
| IMO_CD WHEN-VALIDATE-ITEM | change | P1100_IMO_CD | NOT_NULL | FOS `FORMS_APX.CHECK_ERROR(SPSS1100.IMO_CD_VALIDATION(P_IMO_CD => :P1100_IMO_CD));` (submit P1100_IMO_CD, return –) | SHIPS.IMO_CD.WHEN-VALIDATE-ITEM (7 digits) |

JavaScript actions: **none**. Page 110001 has the f345 search DAs (SEARCH, SEARCH KEY-ENTER, CLEAR WHEN-BUTTON-PRESSED, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|
| `SHP_PK` = "يوجد سجل بنفس القيمه PORT_CD,SHIP_CD" | APEX error handler (constraint) | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6 = CIC_AMSG mess_list 6) |
| `SHP_UK` = "لا يمكن اضافة باخرة بنفس الاسم و الجنسية أكثر من مرة" | APEX error handler (constraint) | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001) |
| `SHP_SDP_FK` = "جمرك غير صحيح" | APEX error handler (constraint) | SHIPS.ON-ERROR (ORA-02291) |
| `SHP_CTRY_FK` = "خطأ في رمز دولة الجنسية" | APEX error handler (constraint) | SHIPS.ON-ERROR (ORA-02291) |
| `VM_SHP_FK` = "لا يمكن حذف  البواخر طالما أن التابع مانفيست الباخرة موجود" | APEX error handler (constraint) | SHIPS.ON-ERROR (ORA-02292, MSGGETTEXT 5 = CIC_AMSG mess_list 5) |
| 18-43 (`FORMS_APX.ARABIC_MESSAGE`) | `SHIP_CD_VALIDATION` | SHIP_CD WHEN-VALIDATE-ITEM |
| 1-80 | `NTLY_CTRY_CD_VALIDATION` | NTLY_CTRY_CD WHEN-VALIDATE-ITEM |
| " حقل رقم الباخرة"IMO" يجب ان يتألف من 7 ارقام.. يرجى ادخال الرقم الصحيح " | `IMO_CD_VALIDATION` | IMO_CD WHEN-VALIDATE-ITEM |
| "يجب أدخال رقم الباخرة -  IMO" | `CHECK_IMO` (PRE-INSERT / PRE-UPDATE) | PU CHECK_IMO |
| "لا يمكن حذف  البواخر طالما أن التابع مانفيست الباخرة موجود" (MSGGETTEXT 5, CIC_AMSG) | `PRE_DELETE` | CGRI$CHK_SHIPS |
| "لا يمكن تعديل بيانات الناقلة لوجود مانفيست مسجل عليها" (APEX text, to confirm) | `PRE_UPDATE` | WHEN-NEW-RECORD-INSTANCE (Forms: FRM-40200) |
| "لا يمكن تعديل بيانات الناقلة" (APEX text, to confirm) | `PRE_UPDATE` | PRE-UPDATE `P_SHPG_AGNT_NBR` (Forms: no text) |
| "هل أنت متأكد من عملية الحذف" | page 0 DELETE Confirm (f345) | TMPLT.KEY_DELETE_RECORD |

## 12. Branches and navigation

| Branch | Point | Target | Source |
|---|---|---|---|
| SPSS1100 - stay in the form | After Processing | page 1100 with the success message (`P0_PAGE_PK` kept, set by EXECUTE-QUERY / AFTER INSERT, cleared AFTER DELETE) | Forms stays on the record after COMMIT / EXECUTE_QUERY |
| search link | – | `f?p=&APP_ID.:1100:&SESSION.::&DEBUG.:1100:P0_PAGE_PK:&ROW_ID.` (ROW_ID URL-safe) | Execute-Query |

Callers: SPSS2110 (`OPEN_SHIPS_FRM`, CALL_FORM with the manifest's port) will link to page 1100 when it is converted.

## 13. Shared components

Reused from f345 (application 203530): theme 42 / ZATCA Forms, page 0 (`P0_ACTIONS`, `P0_PAGE_PK`, `P0_SEARCH_URL`,
DELETE Confirm, FUNCS drawer, NUMBER ONLY), application items `P_CURR_PORT_CD`, `SSO_APP_USER`, `P_GLOBAL_V_WS_ID`,
`SYS_ANAME`, app process `SCREEN ENTRY RESET`, `APP_ERROR_HANDLER`, plug-in `COM.FOS.EXECUTE_PLSQL_CODE`. New: page group
`SPSS`, LOVs `LOV_REC_STATUS`, `LOV_SHIP_TYPE`, `LOV_COUNTRIES` (same names and LOV_APX calls as in 202530), Text Messages
`SHP_PK`, `SHP_UK`, `SHP_SDP_FK`, `SHP_CTRY_FK`, `VM_SHP_FK`. No application item, authorization scheme or page 0 change.

Security (CLAUDE.md §8): page access by the application's privileges; Forms used the table grants (ORA-01031 messages of
ON-ERROR) – the privilege administrators decide who may add, change or delete ships.

## 14. Traceability (every Forms object)

437 objects: DROPPED 363, MAPPED 72, TODO 2.

| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | BLOCK | `TITLE` | REGION | SHIPS_HERO | 1100 | - | MAPPED | OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE) |
| 2 | BLOCK | `EDI_MSG` | - | - | - | - | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19) |
| 3 | BLOCK | `LSIDE` | REGION | FUNCS (page 0 drawer) | 0 | - | MAPPED | OLB side function menu -> page 0 FUNCS, f345 list Page Functions |
| 4 | BLOCK | `TOOLBAR` | REGION | P0_ACTIONS (page 0 toolbar, f345) | 0 | - | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 5 | BLOCK | `SHIPS` | REGION | SHIPS (Form, key ROWID, i:u:d) | 1100 | - | MAPPED | single record, no WHERE clause, ORDER BY SHIP_CD; update rule SHIPS_IS_READ_ONLY; delete via page 0 DELETE |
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
| 86 | ITEM | `SHIPS.PORT_CD` | PAGE_ITEM | P1100_PORT_CD | 1100 | - | MAPPED | spec section 4 |
| 87 | ITEM | `SHIPS.PORT_CD2` | - | - | - | - | DROPPED | LOV button of PORT_CD: the item is never enterable |
| 88 | ITEM | `SHIPS.PORT_NAME` | PAGE_ITEM | P1100_PORT_NAME | 1100 | - | MAPPED | spec section 4 |
| 89 | ITEM | `SHIPS.SHIP_CD` | PAGE_ITEM | P1100_SHIP_CD | 1100 | - | MAPPED | spec section 4 |
| 90 | ITEM | `SHIPS.SHIP_STATUS` | PAGE_ITEM | P1100_SHIP_STATUS | 1100 | - | MAPPED | spec section 4 |
| 91 | ITEM | `SHIPS.VSSL_ENG_NAME` | PAGE_ITEM | P1100_VSSL_ENG_NAME | 1100 | - | MAPPED | spec section 4 |
| 92 | ITEM | `SHIPS.SHIP_TYPE_CD` | PAGE_ITEM | P1100_SHIP_TYPE_CD | 1100 | - | MAPPED | spec section 4 |
| 93 | ITEM | `SHIPS.NTLY_CTRY_CD` | PAGE_ITEM | P1100_NTLY_CTRY_CD | 1100 | - | MAPPED | spec section 4 |
| 94 | ITEM | `SHIPS.NTLY_CTRY_CD2` | - | - | - | - | DROPPED | LOV button of NTLY_CTRY_CD -> Popup LOV button of P1100_NTLY_CTRY_CD |
| 95 | ITEM | `SHIPS.CRTY_ARBC_NAME` | PAGE_ITEM | P1100_CRTY_ARBC_NAME | 1100 | - | MAPPED | spec section 4 |
| 96 | ITEM | `SHIPS.IMO_CD` | PAGE_ITEM | P1100_IMO_CD | 1100 | - | MAPPED | spec section 4 |
| 97 | ITEM | `SHIPS.TANKER_OWNER_ARBC_NAME` | PAGE_ITEM | P1100_TANKER_OWNER_ARBC_NAME | 1100 | - | MAPPED | spec section 4 |
| 98 | ITEM | `SHIPS.TANKER_OWNER_ENG_NAME` | PAGE_ITEM | P1100_TANKER_OWNER_ENG_NAME | 1100 | - | MAPPED | spec section 4 |
| 99 | ITEM | `SHIPS.VSSL_ARBC_NAME` | PAGE_ITEM | P1100_VSSL_ARBC_NAME | 1100 | - | MAPPED | spec section 4 |
| 100 | ITEM | `SHIPS.VSSL_STD_NAME` | PAGE_ITEM | P1100_VSSL_STD_NAME | 1100 | - | MAPPED | spec section 4 |
| 101 | TRIGGER | `FORM.KEY-EDIT` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 102 | TRIGGER | `FORM.KEY-DUPREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 103 | TRIGGER | `FORM.PRE-FORM` | - | - | - | - | DROPPED | NIB.PRE_FORM, version globals, NLS date format, help globals |
| 104 | TRIGGER | `FORM.WHEN-NEW-FORM-INSTANCE` | PROCESS | PARAMETERS / HEADER TITLE | 1100 | - | MAPPED | NIB frame + CG$WHEN_NEW_FORM_INSTANCE (lists); globals it clears are unused |
| 105 | TRIGGER | `FORM.WHEN-WINDOW-ACTIVATED` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 106 | TRIGGER | `FORM.KEY-ENTQRY` | PAGE | SPSS1100_SEARCH | 110001 | - | MAPPED | NIB.KEY_ENTQRY -> page 0 SEARCH |
| 107 | TRIGGER | `FORM.ON-ERROR` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 108 | TRIGGER | `FORM.ON-MESSAGE` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 109 | TRIGGER | `FORM.KEY-CLRBLK` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_CLRBLK |
| 110 | TRIGGER | `FORM.KEY-DELREC` | PROCESS | Process form - DELETE | 1100 | - | MAPPED | NIB.KEY_DELREC; the block trigger SHIPS.KEY-DELREC runs instead |
| 111 | TRIGGER | `FORM.KEY-F5` | PROCESS | Process form | 1100 | - | MAPPED | NIB.KEY_F5 (commit) -> page 0 CREATE / SAVE |
| 112 | TRIGGER | `FORM.KEY-F4` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 113 | TRIGGER | `FORM.KEY-NXTREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 114 | TRIGGER | `FORM.KEY-PRVREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 115 | TRIGGER | `FORM.KEY-DOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 116 | TRIGGER | `FORM.KEY-UP` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 117 | TRIGGER | `FORM.KEY-SCRUP` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 118 | TRIGGER | `FORM.KEY-SCRDOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 119 | TRIGGER | `FORM.KEY-PRINT` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 120 | TRIGGER | `FORM.KEY-EXIT` | BUTTON | BACK (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_EXIT |
| 121 | TRIGGER | `FORM.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 122 | TRIGGER | `FORM.KEY-EXEQRY` | PAGE | SPSS1100_SEARCH | 110001 | - | MAPPED | NIB.KEY_EXEQRY -> search grid |
| 123 | TRIGGER | `FORM.KEY-F9` | REGION | FUNCS (page 0) | 0 | - | MAPPED | functions menu (no function of this form) |
| 124 | TRIGGER | `FORM.WHEN-TIMER-EXPIRED` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 125 | TRIGGER | `FORM.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 126 | TRIGGER | `FORM.KEY-CLRFRM` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | clear_form + CG$WHEN_NEW_FORM_INSTANCE (lists: shared LOVs) |
| 127 | TRIGGER | `TITLE.CGSO$CHAR_ARB_ED.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 128 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 129 | TRIGGER | `TITLE.CGSO$CHAR_ARB_MLINE.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 130 | TRIGGER | `TITLE.CGSO$CHAR_ARB.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 131 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 132 | TRIGGER | `TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 133 | TRIGGER | `EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 134 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 135 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 136 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 137 | TRIGGER | `LSIDE.FN50.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 138 | TRIGGER | `LSIDE.FN50.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 139 | TRIGGER | `LSIDE.FN50.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 140 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 141 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 142 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 143 | TRIGGER | `LSIDE.FN49.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 144 | TRIGGER | `LSIDE.FN49.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 145 | TRIGGER | `LSIDE.FN49.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 146 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 147 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 148 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 149 | TRIGGER | `LSIDE.FN48.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 150 | TRIGGER | `LSIDE.FN48.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 151 | TRIGGER | `LSIDE.FN48.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 152 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 153 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 154 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 155 | TRIGGER | `LSIDE.FN47.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 156 | TRIGGER | `LSIDE.FN47.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 157 | TRIGGER | `LSIDE.FN47.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 158 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 159 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 160 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 161 | TRIGGER | `LSIDE.FN46.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 162 | TRIGGER | `LSIDE.FN46.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 163 | TRIGGER | `LSIDE.FN46.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 164 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 165 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 166 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 167 | TRIGGER | `LSIDE.FN45.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 168 | TRIGGER | `LSIDE.FN45.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 169 | TRIGGER | `LSIDE.FN45.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 170 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 171 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 172 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 173 | TRIGGER | `LSIDE.FN44.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 174 | TRIGGER | `LSIDE.FN44.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 175 | TRIGGER | `LSIDE.FN44.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 176 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 177 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 178 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 179 | TRIGGER | `LSIDE.FN43.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 180 | TRIGGER | `LSIDE.FN43.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 181 | TRIGGER | `LSIDE.FN43.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 182 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 183 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 184 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 185 | TRIGGER | `LSIDE.FN42.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 186 | TRIGGER | `LSIDE.FN42.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 187 | TRIGGER | `LSIDE.FN42.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 188 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 189 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 190 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 191 | TRIGGER | `LSIDE.FN41.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 192 | TRIGGER | `LSIDE.FN41.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 193 | TRIGGER | `LSIDE.FN41.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 194 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 195 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 196 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 197 | TRIGGER | `LSIDE.FN40.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 198 | TRIGGER | `LSIDE.FN40.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 199 | TRIGGER | `LSIDE.FN40.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 200 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 201 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 202 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 203 | TRIGGER | `LSIDE.FN39.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 204 | TRIGGER | `LSIDE.FN39.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 205 | TRIGGER | `LSIDE.FN39.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 206 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 207 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 208 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 209 | TRIGGER | `LSIDE.FN38.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 210 | TRIGGER | `LSIDE.FN38.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 211 | TRIGGER | `LSIDE.FN38.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 212 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 213 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 214 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 215 | TRIGGER | `LSIDE.FN37.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 216 | TRIGGER | `LSIDE.FN37.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 217 | TRIGGER | `LSIDE.FN37.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 218 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 219 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 220 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 221 | TRIGGER | `LSIDE.FN36.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 222 | TRIGGER | `LSIDE.FN36.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 223 | TRIGGER | `LSIDE.FN36.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 224 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 225 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 226 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 227 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 228 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 229 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 230 | TRIGGER | `LSIDE.FN34.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 231 | TRIGGER | `LSIDE.FN34.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 232 | TRIGGER | `LSIDE.FN34.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 233 | TRIGGER | `LSIDE.FN35.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 234 | TRIGGER | `LSIDE.FN35.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 235 | TRIGGER | `LSIDE.FN35.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 236 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 237 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 238 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 239 | TRIGGER | `LSIDE.FN33.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 240 | TRIGGER | `LSIDE.FN33.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 241 | TRIGGER | `LSIDE.FN33.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 242 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 243 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 244 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 245 | TRIGGER | `LSIDE.FN32.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 246 | TRIGGER | `LSIDE.FN32.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 247 | TRIGGER | `LSIDE.FN32.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 248 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 249 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 250 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 251 | TRIGGER | `LSIDE.FN31.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 252 | TRIGGER | `LSIDE.FN31.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 253 | TRIGGER | `LSIDE.FN31.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 254 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 255 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 256 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 257 | TRIGGER | `LSIDE.FN30.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 258 | TRIGGER | `LSIDE.FN30.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 259 | TRIGGER | `LSIDE.FN30.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 260 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 261 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 262 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 263 | TRIGGER | `LSIDE.FN29.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 264 | TRIGGER | `LSIDE.FN29.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 265 | TRIGGER | `LSIDE.FN29.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 266 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 267 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 268 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 269 | TRIGGER | `LSIDE.FN28.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 270 | TRIGGER | `LSIDE.FN28.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 271 | TRIGGER | `LSIDE.FN28.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 272 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 273 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 274 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 275 | TRIGGER | `LSIDE.FN27.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 276 | TRIGGER | `LSIDE.FN27.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 277 | TRIGGER | `LSIDE.FN27.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 278 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 279 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 280 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 281 | TRIGGER | `LSIDE.FN26.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 282 | TRIGGER | `LSIDE.FN26.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 283 | TRIGGER | `LSIDE.FN26.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 284 | TRIGGER | `TOOLBAR.KEY-DOWN` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 285 | TRIGGER | `TOOLBAR.KEY-UP` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 286 | TRIGGER | `TOOLBAR.KEY-NEXT-ITEM` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 287 | TRIGGER | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 288 | TRIGGER | `TOOLBAR.CLEAR_ALL.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 289 | TRIGGER | `TOOLBAR.EXIT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 290 | TRIGGER | `TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 291 | TRIGGER | `TOOLBAR.ENTER.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 292 | TRIGGER | `TOOLBAR.EXECUTE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 293 | TRIGGER | `TOOLBAR.REMOVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 294 | TRIGGER | `TOOLBAR.LIST_VALUE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 295 | TRIGGER | `TOOLBAR.HELP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 296 | TRIGGER | `TOOLBAR.LAST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 297 | TRIGGER | `TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 298 | TRIGGER | `TOOLBAR.FIRST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 299 | TRIGGER | `TOOLBAR.PAGE_UP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 300 | TRIGGER | `TOOLBAR.PAGE_DOWN.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 301 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-UP` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 302 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 303 | TRIGGER | `SHIPS.ON-ERROR` | MESSAGE | SHP_PK, SHP_UK, SHP_SDP_FK, SHP_CTRY_FK, VM_SHP_FK | - | - | MAPPED | constraint texts -> Text Messages (FORMS_APX.apex_error_handler); ORA-01031 texts dropped |
| 304 | TRIGGER | `SHIPS.POST-QUERY` | PROCESS | POST-QUERY | 1100 | SPSS1100.POST_QUERY | MAPPED | Before Header after Initialize form |
| 305 | TRIGGER | `SHIPS.KEY-DELREC` | PROCESS | PRE-DELETE + Process form - DELETE | 1100 | SPSS1100.PRE_DELETE | MAPPED | TMPLT.KEY_DELETE_RECORD confirm -> page 0 DELETE Confirm; CGRI$CHK_SHIPS -> manifest check |
| 306 | TRIGGER | `SHIPS.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 307 | TRIGGER | `SHIPS.PRE-DELETE` | PROCESS | PRE-DELETE | 1100 | SPSS1100.PRE_DELETE | MAPPED | activity 3 |
| 308 | TRIGGER | `SHIPS.PRE-INSERT` | PROCESS | PRE-INSERT | 1100 | SPSS1100.PRE_INSERT | MAPPED | CHECK_IMO, VSSL_STD_NAME, GNRL.GET_SEQUENCE_VALUE SEA_SHIP_CD, activity 1 |
| 309 | TRIGGER | `SHIPS.PRE-QUERY` | PROCESS | EXECUTE-QUERY | 1100 | SPSS1100.PRE_QUERY | MAPPED | globals of SHIP_CD -> request EXECUTE_QUERY |
| 310 | TRIGGER | `SHIPS.PRE-UPDATE` | PROCESS | PRE-UPDATE | 1100 | SPSS1100.PRE_UPDATE | MAPPED | manifest rule, P_SHPG_AGNT_NBR, activity 2, CHECK_IMO |
| 311 | TRIGGER | `SHIPS.WHEN-CREATE-RECORD` | PROCESS | WHEN-CREATE-RECORD | 1100 | SPSS1100.WHEN_CREATE_RECORD | MAPPED | PORT_CD, PORT_NAME; PORT_CD disabled -> readonly item |
| 312 | TRIGGER | `SHIPS.WHEN-NEW-RECORD-INSTANCE` | PAGE_ITEM | Read Only condition SHIPS_IS_READ_ONLY | 1100 | SPSS1100.SHIPS_IS_READ_ONLY | MAPPED | UPDATE_ALLOWED false when a vessel manifest exists (+ PRE_UPDATE check) |
| 313 | TRIGGER | `SHIPS.PORT_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | LOV of an item that is never enterable |
| 314 | TRIGGER | `SHIPS.PORT_CD.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | CGFK check of a never-entered item + CGUV$CHK_SHP_UK never finds a row (inventory 14 #3): dropped; DB constraint SHP_UK -> Text Message |
| 315 | TRIGGER | `SHIPS.PORT_CD2.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | LOV button of a non-enterable item |
| 316 | TRIGGER | `SHIPS.PORT_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 317 | TRIGGER | `SHIPS.SHIP_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 318 | TRIGGER | `SHIPS.SHIP_CD.WHEN-VALIDATE-ITEM` | VALIDATION | SHIP_CD VALIDATION + DA SHIP_CD WHEN-VALIDATE-ITEM | 1100 | SPSS1100.SHIP_CD_VALIDATION | MAPPED | message 18-43, then EXECUTE_QUERY |
| 319 | TRIGGER | `SHIPS.SHIP_STATUS.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 320 | TRIGGER | `SHIPS.SHIP_STATUS.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | CGUV$CHK_SHP_UK never finds a row (inventory 14 #3): dropped; DB constraint SHP_UK -> Text Message |
| 321 | TRIGGER | `SHIPS.SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE` | BRANCH | SPSS1100 - stay in the form | 1100 | - | MAPPED | EXEC_QUERY_NOW -> CLEAR_BLOCK + EXECUTE_QUERY = page reload with P0_PAGE_PK |
| 322 | TRIGGER | `SHIPS.VSSL_ENG_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 323 | TRIGGER | `SHIPS.SHIP_TYPE_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 324 | TRIGGER | `SHIPS.SHIP_TYPE_CD.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | CGUV$CHK_SHP_UK never finds a row (inventory 14 #3): dropped; DB constraint SHP_UK -> Text Message |
| 325 | TRIGGER | `SHIPS.NTLY_CTRY_CD.KEY-LISTVAL` | LOV | LOV_COUNTRIES | 1100 | - | MAPPED | PU LOV_CTR (CALL_FORM LOV_CTR) -> Popup LOV |
| 326 | TRIGGER | `SHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM` | VALIDATION | NTLY_CTRY_CD VALIDATION + DA NTLY_CTRY_CD WHEN-VALIDATE-ITEM | 1100 | SPSS1100.NTLY_CTRY_CD_VALIDATE_ITEM | MAPPED | active country 1-80, CRTY_ARBC_NAME; CGUV part dropped (inventory 14 #3) |
| 327 | TRIGGER | `SHIPS.NTLY_CTRY_CD2.WHEN-BUTTON-PRESSED` | LOV | LOV_COUNTRIES (Popup LOV button) | 1100 | - | MAPPED | GO_ITEM + LIST_VALUES |
| 328 | TRIGGER | `SHIPS.CRTY_ARBC_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 329 | TRIGGER | `SHIPS.IMO_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 330 | TRIGGER | `SHIPS.IMO_CD.WHEN-VALIDATE-ITEM` | VALIDATION | IMO_CD VALIDATION + DA IMO_CD WHEN-VALIDATE-ITEM | 1100 | SPSS1100.IMO_CD_VALIDATION | MAPPED | 7 digits |
| 331 | TRIGGER | `SHIPS.TANKER_OWNER_ARBC_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 332 | TRIGGER | `SHIPS.TANKER_OWNER_ENG_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 333 | TRIGGER | `SHIPS.VSSL_ARBC_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 334 | TRIGGER | `SHIPS.VSSL_STD_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 335 | PROGRAM_UNIT | `CHECK_TIMEOUT` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 336 | PROGRAM_UNIT | `MOUSE_CLICK` | REGION | FUNCS (page 0) | 0 | - | MAPPED | function list click |
| 337 | PROGRAM_UNIT | `TOGGEL_WND` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 338 | PROGRAM_UNIT | `PRINT_REPORT` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 339 | PROGRAM_UNIT | `EXECUTE_FUNCTION` | REGION | FUNCS (page 0) | 0 | - | MAPPED | f345 Page Functions (no function of this form) |
| 340 | PROGRAM_UNIT | `TERMINATE_FUN` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 341 | PROGRAM_UNIT | `CHECK_EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 342 | PROGRAM_UNIT | `CHECK_EDI_MSG_TIMER` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 343 | PROGRAM_UNIT | `CHECK_EDI_ROLE_ID` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 344 | PROGRAM_UNIT | `EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 345 | PROGRAM_UNIT | `FOR_EDI_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 346 | PROGRAM_UNIT | `RETURN_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 347 | PROGRAM_UNIT | `TURN_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 348 | PROGRAM_UNIT | `WHEN_TIMER_EXPIRED_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by active code (timers, EDI ticker, window, print) |
| 349 | PROGRAM_UNIT | `CG$WHEN_NEW_FORM_INSTANCE` | - | - | - | - | DROPPED | lists -> shared LOVs |
| 350 | PROGRAM_UNIT | `CGDV$POPULATE_DYNAMIC_LISTS` | LOV | LOV_REC_STATUS, LOV_SHIP_TYPE | 1100 | - | MAPPED | CG_REF_CODES REC_STATUS (SHIP_STATUS), SHIP_TYPE (SHIP_TYPE_CD) |
| 351 | PROGRAM_UNIT | `CGFK$QRY_SHIPS_SHP_SDP_FK` | PACKAGE | SPSS1100.POST_QUERY | - | SPSS1100.POST_QUERY | MAPPED | port name (private port_name) |
| 352 | PROGRAM_UNIT | `CGFK$CHK_SHIPS_SHP_SDP_FK` | - | - | - | - | DROPPED | PORT_CD is never entered |
| 353 | PROGRAM_UNIT | `CGFK$QRY_SHIPS_SHP_CTRY_FK` | PACKAGE | SPSS1100.POST_QUERY | - | SPSS1100.POST_QUERY | MAPPED | country name (private country_name) |
| 354 | PROGRAM_UNIT | `CGFK$CHK_SHIPS_SHP_CTRY_FK` | PACKAGE | SPSS1100.NTLY_CTRY_CD_VALIDATE_ITEM | - | SPSS1100.NTLY_CTRY_CD_VALIDATE_ITEM | MAPPED | covered by the active-country check (private country_name) |
| 355 | PROGRAM_UNIT | `CGUV$CHK_SHP_UK` | - | - | - | - | DROPPED | CGUV$CHK_SHP_UK never finds a row (inventory 14 #3): dropped; DB constraint SHP_UK -> Text Message |
| 356 | PROGRAM_UNIT | `CGRI$CHK_SHIPS` | PACKAGE | SPSS1100.PRE_DELETE | - | SPSS1100.PRE_DELETE | MAPPED | manifest check (private manifest_exists), message MSGGETTEXT 5 (CIC_AMSG mess_list 5, Arabic) |
| 357 | PROGRAM_UNIT | `CGTE$CHECK_CONSTRAINT_VIO` | MESSAGE | SHP_PK, SHP_UK | - | - | MAPPED | ORA-00001 texts; SDP_PK / CTRY_PK are other tables |
| 358 | PROGRAM_UNIT | `LOV_CTR` | LOV | LOV_COUNTRIES | 1100 | - | MAPPED | CALL_FORM LOV_CTR (STATUS = 1) -> Popup LOV (LOV_APX.LOV_COUNTRIES); EXEC_QUERY_NOW := 1 dropped |
| 359 | PROGRAM_UNIT | `EXEC_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 360 | PROGRAM_UNIT | `CHECK_IMO` | PACKAGE | SPSS1100.CHECK_IMO | - | SPSS1100.CHECK_IMO | MAPPED | called by PRE_INSERT / PRE_UPDATE |
| 361 | PROGRAM_UNIT | `ADJ_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 362 | LOV | `CGFK$SHIPS_PORT_CD` | - | - | - | - | DROPPED | LOV of PORT_CD, never shown (item not enterable) |
| 363 | LOV | `CGFK$SHIPS_NTLY_CTRY_CD` | LOV | LOV_COUNTRIES | 1100 | - | MAPPED | KEY-LISTVAL calls LOV_CTR instead; same list (active countries) |
| 364 | RECORD_GROUP | `CGFK$SHIPS_PORT_CD` | - | - | - | - | DROPPED | record group of the PORT_CD LOV |
| 365 | RECORD_GROUP | `CGFK$SHIPS_NTLY_CTRY_CD` | LOV | LOV_COUNTRIES | 1100 | - | MAPPED | COUNTRIES |
| 366 | RECORD_GROUP | `CGDV$DLRG (runtime, 2 lists)` | LOV | LOV_REC_STATUS, LOV_SHIP_TYPE | 1100 | - | MAPPED | CG_REF_CODES REC_STATUS / SHIP_TYPE |
| 367 | LOV_FORM | `LOV_CTR` | LOV | LOV_COUNTRIES (LOV_APX.LOV_COUNTRIES) | 1100 | - | MAPPED | NTLY_CTRY_CD, STATUS = 1 |
| 368 | ALERT | `USR_CONFIRM_B` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 369 | ALERT | `USR_CONFIRM` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | TMPLT.KEY_DELETE_RECORD STR.DispAlert WARNING / CONFIRM |
| 370 | ALERT | `USR_WARNING_C` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 371 | ALERT | `USR_WARNING_B` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | TMPLT.KEY_DELETE_RECORD STR.DispAlert WARNING / CONFIRM |
| 372 | ALERT | `CFG_WARNING_A` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 373 | ALERT | `CFG_INFORMATION` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispArbMsg / DispAlert ERROR / INFORMATION |
| 374 | ALERT | `CFG_ERROR` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispArbMsg / DispAlert ERROR / INFORMATION |
| 375 | ALERT | `CFG_SYSTEM_ERROR` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 376 | ALERT | `CFG_ASK_COMMIT` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 377 | PARAMETER | `P_SHPG_AGNT_NBR` | PAGE_ITEM | P1100_P_SHPG_AGNT_NBR | 1100 | SPSS1100.PRE_UPDATE | MAPPED | no update when set (URL; no caller passes it, inventory 15 #3) |
| 378 | PARAMETER | `P_CTRL_LAST_EXEC_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 379 | PARAMETER | `P_BANK_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 380 | PARAMETER | `P_BANK_BRNCH_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 381 | PARAMETER | `P_BRKR_PORT_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 382 | PARAMETER | `P_LIC_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 383 | PARAMETER | `P_BRKR_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 384 | PARAMETER | `P_CLASS_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 385 | PARAMETER | `P_JOB_ID` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 386 | PARAMETER | `P_CURRENT_ITEM` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 387 | PARAMETER | `P_GROUP_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 388 | PARAMETER | `P_USER_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 389 | PARAMETER | `P_PORT_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 390 | PARAMETER | `P_CURR_PORT_CD` | APP_ITEM | P_CURR_PORT_CD | - | - | MAPPED | f345 application item |
| 391 | PARAMETER | `P_MODULE_ID` | PAGE_ITEM | P1100_MODULE_ID | 1100 | - | MAPPED | FORMS_APX.GET_MODULE_ID |
| 392 | PARAMETER | `P_MODULE_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 393 | PARAMETER | `P_APPLICATION_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 394 | PARAMETER | `P_USER_ID` | APP_ITEM | SSO_APP_USER | - | - | MAPPED | f345 application item |
| 395 | PARAMETER | `P_WS_ID` | APP_ITEM | P_GLOBAL_V_WS_ID | - | - | MAPPED | f345 application item |
| 396 | PARAMETER | `P_USER_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 397 | PARAMETER | `CG$STARTUP_MODE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 398 | CANVAS | `LSIDE` | - | - | - | - | DROPPED | OLB frame canvas |
| 399 | CANVAS | `EDI_MSG` | - | - | - | - | DROPPED | OLB frame canvas |
| 400 | CANVAS | `TITLE` | - | - | - | - | DROPPED | OLB frame canvas |
| 401 | CANVAS | `TOOLBAR` | - | - | - | - | DROPPED | OLB frame canvas |
| 402 | CANVAS | `CG$PAGE_1` | PAGE | SPSS1100 | 1100 | - | MAPPED | region SHIPS |
| 403 | WINDOW | `CGSO$WINDOW_1` | PAGE | SPSS1100 | 1100 | - | MAPPED | one page |
| 404 | LIBRARY | `OFGTEL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 405 | LIBRARY | `OFGMES` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 406 | LIBRARY | `OFGHPL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 407 | LIBRARY | `CIC_AMSG` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 408 | LIBRARY | `SEC_LIB` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 409 | LIBRARY | `CAPTION` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 410 | LIBRARY | `OFGBSL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 411 | LIBRARY | `D2KWUTIL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 412 | LIBRARY | `CUSTOMDLL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 413 | LIBRARY | `D2KWUTIL_PDF` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 414 | LIBRARY | `GETCOMP` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 415 | LIBRARY | `OFGTAB` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 416 | LIBRARY | `PICKLIST` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 417 | LIBRARY | `POS` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 418 | LIBRARY | `SCDLL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 419 | LIBRARY | `VCDLL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 420 | LIBRARY | `CIC_LIB` | PACKAGE | FORMS_APX / ACTIVITY_DB / STR_DB | - | - | MAPPED | STR -> FORMS_APX / STR_DB.STRFORMAT, ACTIVITY -> ACTIVITY_DB, TMPLT.KEY_DELETE_RECORD -> page 0 DELETE, TMPLT -> FUNCS |
| 421 | GLOBAL | `PORT_CD` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1100 | SPSS1100.PRE_QUERY | MAPPED | query key |
| 422 | GLOBAL | `SHIP_CD` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1100 | SPSS1100.PRE_QUERY | MAPPED | query key |
| 423 | GLOBAL | `EXEC_QUERY_NOW` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1100 | SPSS1100.PRE_QUERY | MAPPED | query key |
| 424 | GLOBAL | `CTRY_CD` | - | - | - | - | DROPPED | return values of the LOV form LOV_CTR -> Popup LOV |
| 425 | GLOBAL | `CRTY_ARBC_NAME` | - | - | - | - | DROPPED | return values of the LOV form LOV_CTR -> Popup LOV |
| 426 | GLOBAL | `CURRENT_VER` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 427 | GLOBAL | `CG$HP_HFILE` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 428 | GLOBAL | `CG$HP_HPATH` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 429 | GLOBAL | `EXIT` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 430 | GLOBAL | `G_TIME_OUT` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 431 | GLOBAL | `ITEM_NAME` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 432 | GLOBAL | `SYSTEM_OBJ` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 433 | GLOBAL | `TIMER` | - | - | - | - | DROPPED | versions / help / frame / timers |
| 434 | EXTERNAL | `GNRL.GET_SEQUENCE_VALUE` | PACKAGE | SPSS1100.PRE_INSERT | - | SPSS1100.PRE_INSERT | MAPPED | called unchanged (MISSING SOURCE) |
| 435 | EXTERNAL | `STR_DB.STRFORMAT` | PACKAGE | SPSS1100.PRE_INSERT | - | SPSS1100.PRE_INSERT | MAPPED | STR.StrFormat(x) = STR_DB.StrFormat(x, 0), called unchanged (MISSING SOURCE) |
| 436 | EXTERNAL | `block SHIPS without WHERE clause` | PAGE | SPSS1100_SEARCH (every port) | 110001 | - | TODO | data scope to confirm (inventory 15 #2) |
| 437 | EXTERNAL | `P_SHPG_AGNT_NBR message` | PROCESS | PRE-UPDATE | 1100 | SPSS1100.PRE_UPDATE | TODO | APEX text for a refused update, to confirm (inventory 15 #3 / #4) |
