# SPSS1200 – APEX 21.2 Page Specification (step 03)

- **Form:** SPSS1200 (module `SPSS1200`, title "MAINTAIN GOODS TYPES.") – صيانة أنواع البضاعة (table `SEA_GOODS_TYPES`)
- **Application:** **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`); reuses the page group
  `SPSS` and the LOV `LOV_REC_STATUS` of the SPSS1100 export, creates the LOV `LOV_CHASSIH_REQ_STA`
- **Package:** `SPSS1200` version 001 (`plsql/SPSS1200/`), logic report `analysis/SPSS1200/SPSS1200_logic_extraction.md`;
  no change to `LOV_APX` / `FORMS_APX`
- **Standard:** f345 (`apex/Reference/f345.sql`), CLAUDE.md §4a–§4d, `docs/f345_reference_standard.md`
- **Design data:** `scripts/gen_apex_spss1200.py`; this file is rendered from it by `work/SPSS1200/step03/build_spec.py`,
  the traceability (§14) and `registry/SPSS1200_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-29 by Claude Code.

## 0. Decisions that shape the page

| # | Decision | Reason / source |
|---|---|---|
| 1 | **One record per page.** The Forms block shows 15 rows; page 1200 is a native **Form** region on one goods type (key **ROWID** = `P0_PAGE_PK`), the search page **120001** lists every goods type and opens one | user decision 2026-11-29 (option "one record + search"): the page 0 toolbar CREATE / SAVE / DELETE works on one key; same as SPSS1100 / IMPR1116. SPSS1300 / SPSS1400 follow it |
| 2 | Main page **1200** `SPSS1200`, search page **120001** `SPSS1200_SEARCH` (modal 1800×800), page group `SPSS` (id 8110000000010, from SPSS1100) | f345 standard §3; application plan |
| 3 | Operations `i:u:d`; `GDS_TYPE_CD` is entered on a new record and read only on a queried one (`:P0_PAGE_PK IS NOT NULL`) | block comment: GDS_TYPE_CD SEL INS; item Update Allowed = false |
| 4 | Pop lists → Select Lists: `MARK_REQ` on the new `LOV_CHASSIH_REQ_STA` (domain `CHASSIH_REQ_STA`, default 0), `GDS_TYPE_STAT` on `LOV_REC_STATUS` (default 1) | CGDV$POPULATE_DYNAMIC_LISTS; LOV named after its CG_REF_CODES domain, as `LOV_SHIP_TYPE` of SPSS1100 |
| 5 | Delete = page 0 DELETE (f345 Confirm) → `PRE-DELETE` (`SPSS1200.PRE_DELETE`: VSSL_BL_ITEMS / BA_STRG_REQ_ITEMS) → `Process form - DELETE` → `P0_PAGE_PK` cleared | SEA_GOODS_TYPES.KEY-DELREC (CGRI$CHK_SEA_GOODS_TYPES + DELETE_RECORD). Forms itself asks nothing here (the block trigger overrides the form KEY-DELREC with the question); f345 always asks – kept |
| 6 | Constraint errors → Text Messages `GT_PK`, `VBI_SGT_FK`, `SRI_SGT_FK` (APEX error handler of FORMS_APX) | SEA_GOODS_TYPES.ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO |
| 7 | No validation, no computation, **no dynamic action** on page 1200: the form has no WHEN-VALIDATE-* / item trigger with business code; Required items = Value Required; a duplicate code = `GT_PK` at save | inventory §6 |
| 8 | Role rights of `KEY_CONTROL` (insert / update / delete per role from SC_SYSOBJ_ROLE_PRIVS) → f345 application privileges, no authorization scheme | CLAUDE.md §8, §13 below |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| SEA_GOODS_TYPES | base table, 15 records shown, insert / update / delete, ORDER BY GDS_TYPE_CD | Form region on page 1200 (one record) + search IG on page 120001 (all rows) – decision 1 |
| TITLE, LSIDE, TOOLBAR | OLB frame | f345 page template, hero region, page 0 toolbar, FUNCS drawer |

## 2. Pages

| Page | Name / alias | Mode | Template / class | Source |
|---|---|---|---|---|
| 1200 | SPSS1200 / SPSS1200 | Normal, protection C, Warn on Unsaved Changes = Yes | Zatca-Minimal_No_Navigation, `zf` | window CGSO$WINDOW_1, canvas CG$PAGE_1 |
| 120001 | SPSS1200_SEARCH / SPSS1200-SEARCH | Modal 1800×800, protection C | theme dialog, `zf` | Enter-Query / Execute-Query (page 0 SEARCH) |

## 3. Regions

| Page | Region (static id) | Type / template | Source |
|---|---|---|---|
| 1200 | الهيدر (`SEA_GOODS_TYPES_HERO`) | Static HTML, `cg-hero`, icon `fa-cubes`, title `&P1200_HERO_TITLE.` (default "صيانة أنواع البضاعة") | OLB block TITLE |
| 1200 | أنواع البضاعة (`SEA_GOODS_TYPES`) | Form, table `SEA_GOODS_TYPES`, ROWID, `i:u:d`, Interactive Report template, `zatca-forms cg-form cg-card` | block SEA_GOODS_TYPES |
| 120001 | بحث (`SEA_GOODS_TYPES_SEARCH_CRITERIA`) | Static, text `P120001_SEARCH` + buttons SEARCH / CLEAR | Enter-Query criteria |
| 120001 | أنواع البضاعة (`SEA_GOODS_TYPES_SEARCH`) | read-only IG, lazy loading, every row on opening (process `CLEAR SEARCH`); link `GDS_TYPE_CD` → page 1200 | block query (no WHERE, ORDER BY GDS_TYPE_CD) + list meanings |

Search grid query:

```sql
-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).
-- Block SEA_GOODS_TYPES: no WHERE clause, ORDER BY GDS_TYPE_CD; list meanings from CG_REF_CODES.
SELECT x.*
  FROM (SELECT TRANSLATE(ROWIDTOCHAR(gt.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space
               gt.gds_type_cd, gt.gds_type_desc, mr.rv_meaning AS mark_req_name, st.rv_meaning AS gds_type_stat_name
          FROM sea_goods_types gt, cg_ref_codes mr, cg_ref_codes st
         WHERE mr.rv_domain (+) = 'CHASSIH_REQ_STA' AND mr.rv_low_value (+) = TO_CHAR(gt.mark_req)
           AND st.rv_domain (+) = 'REC_STATUS' AND st.rv_low_value (+) = TO_CHAR(gt.gds_type_stat)) x
 WHERE (:P120001_SEARCH IS NULL OR INSTR(UPPER(x.gds_type_cd || '|' || x.gds_type_desc || '|' || x.mark_req_name || '|' ||
                   x.gds_type_stat_name), UPPER(TRIM(:P120001_SEARCH))) > 0)
 ORDER BY x.gds_type_cd
```

## 4. Items (page 1200)

Canvas order. Read only `record` = `:P0_PAGE_PK IS NOT NULL`. No item is set by a process or DA, so no readonly Text Field
is needed (CLAUDE.md §4c 3b).

| Item | Type | Label | Column | Required | LOV / default | Read only | Source |
|---|---|---|---|---|---|---|---|
| `P1200_GDS_TYPE_CD` | NUMBER_FIELD | الرمز | GDS_TYPE_CD | Yes | – | record | SEA_GOODS_TYPES.GDS_TYPE_CD (CGSO$NUMBER_MR_MD Required, 3 digits, Update Allowed = false; hint رمز نوع البضاعة; primary key GT_PK) |
| `P1200_GDS_TYPE_DESC` | TEXT_FIELD | نوع البضاعة | GDS_TYPE_DESC | Yes | – | no | SEA_GOODS_TYPES.GDS_TYPE_DESC (CGSO$CHAR_ARB Required, 60 characters) |
| `P1200_MARK_REQ` | SELECT_LIST | مطلوب شاسيه؟ | MARK_REQ | Yes | LOV_CHASSIH_REQ_STA, default 0 | no | SEA_GOODS_TYPES.MARK_REQ (CGSO$POP_MR List Item Required, default 0; CGDV$POPULATE_DYNAMIC_LISTS CG_REF_CODES CHASSIH_REQ_STA: 1 = رقم الشاسيه مطلوب, 0 = رقم الشاسيه غير مطلوب) |
| `P1200_GDS_TYPE_STAT` | SELECT_LIST | حالة فاعلية النوع | GDS_TYPE_STAT | Yes | LOV_REC_STATUS, default 1 | no | SEA_GOODS_TYPES.GDS_TYPE_STAT (CGSO$POP_MR List Item Required, default 1; CGDV$POPULATE_DYNAMIC_LISTS CG_REF_CODES REC_STATUS: 1 = فعال, 0 = غير فعال) |

Not displayed:

| Item | Type | Column | Source |
|---|---|---|---|
| `P1200_ROW_ID` | HIDDEN | ROWID | SEA_GOODS_TYPES ROWID (Form region primary key, = P0_PAGE_PK) |
| `P1200_MODULE_ID` | HIDDEN, protection S (URL) | – | f345 Page Functions: P<page>_MODULE_ID (Forms P_MODULE_ID 1143) |
| `P1200_HERO_TITLE` | HIDDEN | – | f345 hero title (FORMS_APX.HEADER_TITLE) |

## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 120001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action ("هل أنت متأكد من عملية الحذف", the text of FORM.KEY-DELREC).

## 6. LOVs

| LOV | Query | Used by | Source |
|---|---|---|---|
| `LOV_CHASSIH_REQ_STA` (new) | `return LOV_APX.REFERENCE_CODES(P_DOMAIN => 'CHASSIH_REQ_STA');` (Select List) | `P1200_MARK_REQ` | pop list SEA_GOODS_TYPES.MARK_REQ (CGDV$POPULATE_DYNAMIC_LISTS, domain CHASSIH_REQ_STA) |
| `LOV_REC_STATUS` (SPSS1100 export) | `return LOV_APX.REFERENCE_CODES(P_DOMAIN => 'REC_STATUS');` | `P1200_GDS_TYPE_STAT` | pop list GDS_TYPE_STAT (domain REC_STATUS) |

## 7. Validations (page 1200)

| Validation | Item | Code | Condition | Source |
|---|---|---|---|---|
| (native) Value Required | `P1200_GDS_TYPE_CD`, `P1200_GDS_TYPE_DESC`, `P1200_MARK_REQ`, `P1200_GDS_TYPE_STAT` | – | – | Required = true |

No validation component: the form has no WHEN-VALIDATE-ITEM / WHEN-VALIDATE-RECORD with code. A duplicate GDS_TYPE_CD is
refused by the primary key `GT_PK` at save (Text Message, as Forms ON-ERROR).

## 8. Processes (page 1200, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|
| BEFORE_HEADER | 10 | New | – | NEVER | f345 session setup copied from AGR1100 (condition Never) / standard 6 |
| BEFORE_HEADER | 20 | P0_PAGE_PK CHECK | `SPSS1200.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);` | – | f345 key (ROWID of SEA_GOODS_TYPES, URL-safe from page 120001; block without WHERE clause) |
| BEFORE_HEADER | 40 | PARAMETERS | `:P1200_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P1200_MODULE_ID, FORM_NAME => 'SPSS1200');` | – | f345 module id of the Page Functions list |
| BEFORE_HEADER | 70 | P0_PAGE_PK | `:P1200_ROW_ID := :P0_PAGE_PK;` | – | f345 (key = ROWID) |
| BEFORE_HEADER | 80 | Initialize form | NATIVE_FORM_INIT | – | block SEA_GOODS_TYPES fetch |
| BEFORE_HEADER | 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P1200_MODULE_ID, P_HERO_TITLE => :P1200_HERO_TITLE, DEFAULT_TITLE => 'صيانة أنواع البضاعة');` | – | f345 hero title (module title; Forms title MAINTAIN GOODS TYPES.) |
| AFTER_SUBMIT | 30 | PRE-DELETE | `SPSS1200.PRE_DELETE(P_GDS_TYPE_CD => :P1200_GDS_TYPE_CD);` | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE' | SEA_GOODS_TYPES.KEY-DELREC (CGRI$CHK_SEA_GOODS_TYPES: VSSL_BL_ITEMS, BA_STRG_REQ_ITEMS) |
| AFTER_SUBMIT | 40 | Process form | NATIVE_FORM_DML | :REQUEST IN ('CREATE', 'SAVE') | block SEA_GOODS_TYPES DML (insert / update) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 41 | Process form - DELETE | NATIVE_FORM_DML | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE' | block SEA_GOODS_TYPES DML (delete; KEY-DELREC DELETE_RECORD, committed by the page) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 80 | P0_PAGE_PK AFTER INSERT | `:P0_PAGE_PK := :P1200_ROW_ID;` | :REQUEST = 'CREATE' | f345 |
| AFTER_SUBMIT | 85 | P0_PAGE_PK AFTER DELETE | `:P0_PAGE_PK := NULL;` | :REQUEST = 'DELETE' | f345 (as IMPR1140) |

Page 120001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions

Page 1200: **none** (no item trigger with business code; `GDS_TYPE_DESC.KEY-LISTVAL` is the Designer LOV guard of an item
without LOV). JavaScript actions: **none**. Page 120001 has the f345 search DAs (SEARCH, SEARCH KEY-ENTER,
CLEAR WHEN-BUTTON-PRESSED, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|
| `GT_PK` = "Row exists already with same الرمز" | APEX error handler (constraint) | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6) |
| `VBI_SGT_FK` = "Cannot delete أنواع البضاعة while dependent أصناف بوليصة شحن exists" | APEX error handler (constraint) | SEA_GOODS_TYPES.ON-ERROR (ORA-02292, MSGGETTEXT 5) |
| `SRI_SGT_FK` = "Cannot delete SEA_GOODS_TYPES while dependent BA_STRG_REQ_ITEMS exists" | APEX error handler (constraint) | SEA_GOODS_TYPES.ON-ERROR (ORA-02292, MSGGETTEXT 5) |
| "Cannot delete أنواع البضاعة while dependent أصناف بوليصة شحن exists" | `PRE_DELETE` | CGRI$CHK_SEA_GOODS_TYPES (VSSL_BL_ITEMS) |
| "Cannot delete SEA_GOODS_TYPES while dependent BA_STRG_REQ_ITEMS exists" | `PRE_DELETE` | CGRI$CHK_SEA_GOODS_TYPES (BA_STRG_REQ_ITEMS) |
| "هل أنت متأكد من عملية الحذف" | page 0 DELETE Confirm (f345) | FORM.KEY-DELREC |

## 12. Branches and navigation

| Branch | Point | Target | Source |
|---|---|---|---|
| SPSS1200 - stay in the form | After Processing | page 1200 with the success message (`P0_PAGE_PK` kept, set AFTER INSERT, cleared AFTER DELETE) | Forms stays on the block after COMMIT |
| search link | – | `f?p=&APP_ID.:1200:&SESSION.::&DEBUG.:1200:P0_PAGE_PK:&ROW_ID.` (ROW_ID URL-safe) | Execute-Query |

No other form calls SPSS1200 (it is opened from the menu).

## 13. Shared components and security

Reused from f345 (application 203530): theme 42 / ZATCA Forms, page 0 (`P0_ACTIONS`, `P0_PAGE_PK`, DELETE Confirm, FUNCS
drawer, NUMBER ONLY), `SYS_ANAME`, `APP_ERROR_HANDLER`. Reused from the SPSS1100 export: page group `SPSS`, LOV
`LOV_REC_STATUS`. New: LOV `LOV_CHASSIH_REQ_STA`, Text Messages `GT_PK`, `VBI_SGT_FK`, `SRI_SGT_FK`. No application item,
authorization scheme or page 0 change.

Security (CLAUDE.md §8): Forms `KEY_CONTROL.FOUND_KEY` (PRE-FORM) reads the roles of the user in the port
(`SC_USER_ROLES`) and of the group (`SC_GROUP_ROLES`) and the rights `RL_SYS_INSERT / RL_SYS_UPDATE / RL_SYS_DELETE` of
module `P_MODULE_ID` (1143) in `SC_SYSOBJ_ROLE_PRIVS`; without insert and update the SAVE button is disabled, without delete
the REMOVE button. In APEX the page is opened through the application's privileges; the privilege administrators grant
module 1143 / SPSS1200 with the same rights. No authorization scheme is generated.

## 14. Traceability (every Forms object)

257 objects: DROPPED 214, MAPPED 43.

| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | BLOCK | `LSIDE` | REGION | FUNCS (page 0 drawer) | 0 | - | MAPPED | OLB side function menu -> page 0 FUNCS, f345 list Page Functions |
| 2 | BLOCK | `TITLE` | REGION | SEA_GOODS_TYPES_HERO | 1200 | - | MAPPED | OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE) |
| 3 | BLOCK | `TOOLBAR` | REGION | P0_ACTIONS (page 0 toolbar, f345) | 0 | - | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 4 | BLOCK | `SEA_GOODS_TYPES` | REGION | SEA_GOODS_TYPES (Form, key ROWID, i:u:d) | 1200 | - | MAPPED | 15 records shown in Forms -> one record per page + search page 120001 (decision 1); ORDER BY GDS_TYPE_CD |
| 5 | ITEM | `LSIDE.FN1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 6 | ITEM | `LSIDE.FN2` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 7 | ITEM | `LSIDE.FN3` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 8 | ITEM | `LSIDE.FN4` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 9 | ITEM | `LSIDE.FN5` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 10 | ITEM | `LSIDE.FN6` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 11 | ITEM | `LSIDE.FN7` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 12 | ITEM | `LSIDE.FN8` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 13 | ITEM | `LSIDE.FN9` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 14 | ITEM | `LSIDE.FN10` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 15 | ITEM | `LSIDE.FN11` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 16 | ITEM | `LSIDE.FN12` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 17 | ITEM | `LSIDE.FN13` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 18 | ITEM | `LSIDE.FN14` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 19 | ITEM | `LSIDE.FN15` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 20 | ITEM | `LSIDE.FN16` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 21 | ITEM | `LSIDE.FN17` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 22 | ITEM | `LSIDE.FN18` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 23 | ITEM | `LSIDE.FN19` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 24 | ITEM | `LSIDE.FN20` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 25 | ITEM | `LSIDE.FN21` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 26 | ITEM | `LSIDE.FN22` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 27 | ITEM | `LSIDE.FN23` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 28 | ITEM | `LSIDE.FN24` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 29 | ITEM | `LSIDE.FN25` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 30 | ITEM | `TITLE.CGSO$CHECK_BOX_U` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 31 | ITEM | `TITLE.CGSO$CHAR_ARB_ED` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 32 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 33 | ITEM | `TITLE.CGSO$CHAR_ARB_ORA_LOV` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 34 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 35 | ITEM | `TITLE.CGSO$CHAR_ARB_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 36 | ITEM | `TITLE.CGSO$CHAR_ARB` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 37 | ITEM | `TITLE.CGSO$CHAR_ARB_DO` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 38 | ITEM | `TITLE.SCREEN_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 39 | ITEM | `TITLE.USER_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 40 | ITEM | `TITLE.SYSTEM_DATE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 41 | ITEM | `TOOLBAR.DUMMY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 42 | ITEM | `TOOLBAR.SAVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 43 | ITEM | `TOOLBAR.CLEAR_ALL` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 44 | ITEM | `TOOLBAR.EXIT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 45 | ITEM | `TOOLBAR.EXIT1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 46 | ITEM | `TOOLBAR.ENTER` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 47 | ITEM | `TOOLBAR.EXECUTE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 48 | ITEM | `TOOLBAR.REMOVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 49 | ITEM | `TOOLBAR.LIST_VALUE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 50 | ITEM | `TOOLBAR.HELP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 51 | ITEM | `TOOLBAR.LAST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 52 | ITEM | `TOOLBAR.RE_ENTER_QUERY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 53 | ITEM | `TOOLBAR.FIRST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 54 | ITEM | `TOOLBAR.PAGE_UP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 55 | ITEM | `TOOLBAR.PAGE_DOWN` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 56 | ITEM | `TOOLBAR.FUN_BUT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 57 | ITEM | `SEA_GOODS_TYPES.GDS_TYPE_CD` | PAGE_ITEM | P1200_GDS_TYPE_CD | 1200 | - | MAPPED | spec section 4 |
| 58 | ITEM | `SEA_GOODS_TYPES.GDS_TYPE_DESC` | PAGE_ITEM | P1200_GDS_TYPE_DESC | 1200 | - | MAPPED | spec section 4 |
| 59 | ITEM | `SEA_GOODS_TYPES.MARK_REQ` | PAGE_ITEM | P1200_MARK_REQ | 1200 | - | MAPPED | spec section 4 |
| 60 | ITEM | `SEA_GOODS_TYPES.GDS_TYPE_STAT` | PAGE_ITEM | P1200_GDS_TYPE_STAT | 1200 | - | MAPPED | spec section 4 |
| 61 | TRIGGER | `FORM.KEY-EDIT` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 62 | TRIGGER | `FORM.KEY-DUPREC` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 63 | TRIGGER | `FORM.PRE-FORM` | PAGE | SPSS1200 (application privileges) | 1200 | - | MAPPED | KEY_CONTROL.FOUND_KEY role rights -> f345 privileges (spec 13); window title, NLS date format, help globals dropped |
| 64 | TRIGGER | `FORM.WHEN-NEW-FORM-INSTANCE` | PROCESS | PARAMETERS / HEADER TITLE | 1200 | - | MAPPED | frame (windows, toolbar, timers) + CG$WHEN_NEW_FORM_INSTANCE (lists -> shared LOVs) |
| 65 | TRIGGER | `FORM.WHEN-WINDOW-ACTIVATED` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 66 | TRIGGER | `FORM.KEY-ENTQRY` | PAGE | SPSS1200_SEARCH | 120001 | - | MAPPED | Enter-Query -> page 0 SEARCH |
| 67 | TRIGGER | `FORM.ON-ERROR` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 68 | TRIGGER | `FORM.ON-MESSAGE` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 69 | TRIGGER | `FORM.KEY-CLRBLK` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | clear block |
| 70 | TRIGGER | `FORM.KEY-DELREC` | BUTTON | DELETE (page 0 toolbar, Confirm) | 0 | - | MAPPED | STR.DispAlert confirm + DELETE_RECORD + COMMIT; the block trigger SEA_GOODS_TYPES.KEY-DELREC runs instead |
| 71 | TRIGGER | `FORM.KEY-F5` | PROCESS | Process form | 1200 | - | MAPPED | commit -> page 0 CREATE / SAVE |
| 72 | TRIGGER | `FORM.KEY-F4` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 73 | TRIGGER | `FORM.KEY-NXTREC` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 74 | TRIGGER | `FORM.KEY-PRVREC` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 75 | TRIGGER | `FORM.KEY-DOWN` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 76 | TRIGGER | `FORM.KEY-UP` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 77 | TRIGGER | `FORM.KEY-SCRUP` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 78 | TRIGGER | `FORM.KEY-SCRDOWN` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 79 | TRIGGER | `FORM.KEY-PRINT` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 80 | TRIGGER | `FORM.KEY-EXIT` | BUTTON | BACK (page 0 toolbar) | 0 | - | MAPPED | exit form |
| 81 | TRIGGER | `FORM.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 82 | TRIGGER | `FORM.KEY-EXEQRY` | PAGE | SPSS1200_SEARCH | 120001 | - | MAPPED | Execute-Query -> search grid |
| 83 | TRIGGER | `FORM.KEY-F9` | REGION | FUNCS (page 0) | 0 | - | MAPPED | functions menu (no function of this form) |
| 84 | TRIGGER | `FORM.WHEN-TIMER-EXPIRED` | - | - | - | - | DROPPED | screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 85 | TRIGGER | `FORM.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 86 | TRIGGER | `FORM.KEY-CLRFRM` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | clear_form + CG$WHEN_NEW_FORM_INSTANCE (lists: shared LOVs) |
| 87 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 88 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 89 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 90 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 91 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 92 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 93 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 94 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 95 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 96 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 97 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 98 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 99 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 100 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 101 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 102 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 103 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 104 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 105 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 106 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 107 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 108 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 109 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 110 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 111 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 112 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 113 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 114 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 115 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 116 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 117 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 118 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 119 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 120 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 121 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 122 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 123 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 124 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 125 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 126 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 127 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 128 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 129 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 130 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 131 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 132 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 133 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 134 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 135 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 136 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 137 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 138 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 139 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 140 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 141 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 142 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 143 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 144 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 145 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 146 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 147 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 148 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 149 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 150 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 151 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 152 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 153 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 154 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 155 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 156 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 157 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 158 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 159 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 160 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 161 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 162 | TRIGGER | `TITLE.CGSO$CHAR_ARB_ED.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 163 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 164 | TRIGGER | `TITLE.CGSO$CHAR_ARB_MLINE.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 165 | TRIGGER | `TITLE.CGSO$CHAR_ARB.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 166 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 167 | TRIGGER | `TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 168 | TRIGGER | `TOOLBAR.KEY-DOWN` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 169 | TRIGGER | `TOOLBAR.KEY-UP` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 170 | TRIGGER | `TOOLBAR.KEY-NEXT-ITEM` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 171 | TRIGGER | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 172 | TRIGGER | `TOOLBAR.CLEAR_ALL.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 173 | TRIGGER | `TOOLBAR.EXIT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 174 | TRIGGER | `TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 175 | TRIGGER | `TOOLBAR.ENTER.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 176 | TRIGGER | `TOOLBAR.EXECUTE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 177 | TRIGGER | `TOOLBAR.REMOVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 178 | TRIGGER | `TOOLBAR.LIST_VALUE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 179 | TRIGGER | `TOOLBAR.HELP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 180 | TRIGGER | `TOOLBAR.LAST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 181 | TRIGGER | `TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 182 | TRIGGER | `TOOLBAR.FIRST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 183 | TRIGGER | `TOOLBAR.PAGE_UP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 184 | TRIGGER | `TOOLBAR.PAGE_DOWN.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 185 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-UP` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 186 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 187 | TRIGGER | `SEA_GOODS_TYPES.KEY-DELREC` | PROCESS | PRE-DELETE + Process form - DELETE | 1200 | SPSS1200.PRE_DELETE | MAPPED | CGRI$CHK_SEA_GOODS_TYPES (VSSL_BL_ITEMS, BA_STRG_REQ_ITEMS) then DELETE_RECORD; confirmation = page 0 DELETE |
| 188 | TRIGGER | `SEA_GOODS_TYPES.ON-ERROR` | MESSAGE | GT_PK, VBI_SGT_FK, SRI_SGT_FK | - | - | MAPPED | constraint texts -> Text Messages (FORMS_APX error handler); other errors keep the database text |
| 189 | TRIGGER | `SEA_GOODS_TYPES.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 190 | TRIGGER | `SEA_GOODS_TYPES.GDS_TYPE_DESC.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 191 | PROGRAM_UNIT | `CHECK_TIMEOUT` | - | - | - | - | DROPPED | frame unit (timers, window caption, print, parameter list) |
| 192 | PROGRAM_UNIT | `KEY_CONTROL` | PAGE | SPSS1200 (application privileges) | 1200 | - | MAPPED | SC_SYSOBJ_ROLE_PRIVS insert / update / delete of module 1143 -> f345 privileges, no authorization scheme (spec 13) |
| 193 | PROGRAM_UNIT | `KEY_CONTROL` | PAGE | SPSS1200 (application privileges) | 1200 | - | MAPPED | SC_SYSOBJ_ROLE_PRIVS insert / update / delete of module 1143 -> f345 privileges, no authorization scheme (spec 13) |
| 194 | PROGRAM_UNIT | `MOUSE_CLICK` | REGION | FUNCS (page 0) | 0 | - | MAPPED | function list click |
| 195 | PROGRAM_UNIT | `TOGGEL_WND` | - | - | - | - | DROPPED | frame unit (timers, window caption, print, parameter list) |
| 196 | PROGRAM_UNIT | `PRINT_REPORT` | - | - | - | - | DROPPED | frame unit (timers, window caption, print, parameter list) |
| 197 | PROGRAM_UNIT | `EXECUTE_FUNCTION` | REGION | FUNCS (page 0) | 0 | - | MAPPED | f345 Page Functions (no function of this form) |
| 198 | PROGRAM_UNIT | `TERMINATE_FUN` | - | - | - | - | DROPPED | frame unit (timers, window caption, print, parameter list) |
| 199 | PROGRAM_UNIT | `CG$WHEN_NEW_FORM_INSTANCE` | - | - | - | - | DROPPED | lists -> shared LOVs |
| 200 | PROGRAM_UNIT | `CGDV$POPULATE_DYNAMIC_LISTS` | LOV | LOV_CHASSIH_REQ_STA, LOV_REC_STATUS | 1200 | - | MAPPED | CG_REF_CODES CHASSIH_REQ_STA (MARK_REQ), REC_STATUS (GDS_TYPE_STAT, LOV of SPSS1100) |
| 201 | PROGRAM_UNIT | `CGRI$CHK_SEA_GOODS_TYPES` | PACKAGE | SPSS1200.PRE_DELETE | - | SPSS1200.PRE_DELETE | MAPPED | two child checks (private bl_items_exist, storage_items_exist), message MSGGETTEXT 5 |
| 202 | PROGRAM_UNIT | `CGTE$CHECK_CONSTRAINT_VIO` | MESSAGE | GT_PK | - | - | MAPPED | ORA-00001 text; ORA-2290 / -20xxx keep the database text |
| 203 | PROGRAM_UNIT | `EXEC_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 204 | PROGRAM_UNIT | `ADJ_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 205 | RECORD_GROUP | `CGDV$DLRG (runtime, 2 lists)` | LOV | LOV_CHASSIH_REQ_STA, LOV_REC_STATUS | 1200 | - | MAPPED | CG_REF_CODES CHASSIH_REQ_STA / REC_STATUS |
| 206 | ALERT | `CFG_ASK_COMMIT` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 207 | ALERT | `CFG_SYSTEM_ERROR` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 208 | ALERT | `CFG_ERROR` | APP_ITEM | page messages (FORMS_APX.FORM_TRIGGER_FAILURE / Text Messages) | - | - | MAPPED | ON-ERROR / ON-MESSAGE alerts |
| 209 | ALERT | `CFG_INFORMATION` | APP_ITEM | page messages (FORMS_APX.FORM_TRIGGER_FAILURE / Text Messages) | - | - | MAPPED | ON-ERROR / ON-MESSAGE alerts |
| 210 | ALERT | `CFG_WARNING_A` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 211 | ALERT | `USR_WARNING_B` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | STR.DispAlert WARNING / CONFIRM |
| 212 | ALERT | `USR_CONFIRM` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | STR.DispAlert WARNING / CONFIRM |
| 213 | PARAMETER | `P_SHPG_AGNT_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 214 | PARAMETER | `P_CTRL_LAST_EXEC_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 215 | PARAMETER | `P_BANK_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 216 | PARAMETER | `P_BANK_BRNCH_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 217 | PARAMETER | `P_BRKR_PORT_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 218 | PARAMETER | `P_LIC_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 219 | PARAMETER | `P_BRKR_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 220 | PARAMETER | `P_CLASS_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 221 | PARAMETER | `P_JOB_ID` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 222 | PARAMETER | `P_CURRENT_ITEM` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 223 | PARAMETER | `P_GROUP_CD` | APP_ITEM | f345 session (privileges) | - | - | MAPPED | f345 application item; used only by KEY_CONTROL (role rights) |
| 224 | PARAMETER | `P_USER_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 225 | PARAMETER | `P_PORT_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 226 | PARAMETER | `P_CURR_PORT_CD` | APP_ITEM | P_CURR_PORT_CD | - | - | MAPPED | f345 application item; used only by KEY_CONTROL (role rights) |
| 227 | PARAMETER | `P_MODULE_ID` | PAGE_ITEM | P1200_MODULE_ID | 1200 | - | MAPPED | FORMS_APX.GET_MODULE_ID (Forms default 1143) |
| 228 | PARAMETER | `P_MODULE_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 229 | PARAMETER | `P_APPLICATION_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 230 | PARAMETER | `P_USER_ID` | APP_ITEM | SSO_APP_USER | - | - | MAPPED | f345 application item; used only by KEY_CONTROL (role rights) |
| 231 | PARAMETER | `P_WS_ID` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 232 | PARAMETER | `P_USER_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 233 | PARAMETER | `CG$STARTUP_MODE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers) |
| 234 | CANVAS | `LSIDE` | - | - | - | - | DROPPED | OLB frame canvas |
| 235 | CANVAS | `TITLE` | - | - | - | - | DROPPED | OLB frame canvas |
| 236 | CANVAS | `TOOLBAR` | - | - | - | - | DROPPED | OLB frame canvas |
| 237 | CANVAS | `CG$PAGE_1` | PAGE | SPSS1200 | 1200 | - | MAPPED | region SEA_GOODS_TYPES |
| 238 | WINDOW | `CGSO$WINDOW_1` | PAGE | SPSS1200 | 1200 | - | MAPPED | one page |
| 239 | LIBRARY | `OFGTEL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 240 | LIBRARY | `OFGMES` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 241 | LIBRARY | `OFGHPL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 242 | LIBRARY | `D2KWUTIL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 243 | LIBRARY | `CIC_AMSG` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 244 | LIBRARY | `CIC_LIB` | PACKAGE | FORMS_APX | - | - | MAPPED | STR.DispAlert -> page 0 Confirm / FORMS_APX, TMPLT -> FUNCS, HIJDATE -> f345 page template |
| 245 | LIBRARY | `SEC_LIB` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 246 | LIBRARY | `CAPTION` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 247 | LIBRARY | `OFGBSL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 248 | LIBRARY | `GETCOMP` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 249 | GLOBAL | `V_INSERT` | PAGE | SPSS1200 (application privileges) | 1200 | - | MAPPED | KEY_CONTROL role rights (spec 13) |
| 250 | GLOBAL | `V_UPDATE` | PAGE | SPSS1200 (application privileges) | 1200 | - | MAPPED | KEY_CONTROL role rights (spec 13) |
| 251 | GLOBAL | `V_DELETE` | PAGE | SPSS1200 (application privileges) | 1200 | - | MAPPED | KEY_CONTROL role rights (spec 13) |
| 252 | GLOBAL | `CG$HP_HFILE` | - | - | - | - | DROPPED | help / frame / timers / function list |
| 253 | GLOBAL | `CG$HP_HPATH` | - | - | - | - | DROPPED | help / frame / timers / function list |
| 254 | GLOBAL | `EXIT` | - | - | - | - | DROPPED | help / frame / timers / function list |
| 255 | GLOBAL | `G_TIME_OUT` | - | - | - | - | DROPPED | help / frame / timers / function list |
| 256 | GLOBAL | `SYSTEM_OBJ` | - | - | - | - | DROPPED | help / frame / timers / function list |
| 257 | EXTERNAL | `block SEA_GOODS_TYPES 15 records` | PAGE | SPSS1200 + SPSS1200_SEARCH | 1200 | - | MAPPED | one record per page, all rows on the search page (user decision 2026-11-29) |
