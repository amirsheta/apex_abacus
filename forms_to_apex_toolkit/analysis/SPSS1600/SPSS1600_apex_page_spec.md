# SPSS1600 – APEX 21.2 Page Specification (step 03)

- **Form:** SPSS1600 (module `SPSS1600`, "Maintain Data of Bonded Area Buildings and Warehouses") – صيانة بيانات مباني ومستودعات منطقة الإيداع
  (tables `BA_BUILDINGS` master, `BA_WAREHOUSES` detail)
- **Application:** **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`); reuses the page group
  `SPSS` (id 8110000000010) of the SPSS1100 export; creates the LOV `LOV_IMPR` in 203530 (same definition as in 202530)
- **Package:** `SPSS1600` version 001 (`plsql/SPSS1600/`), logic report `analysis/SPSS1600/SPSS1600_logic_extraction.md`;
  no change to `LOV_APX` / `FORMS_APX`
- **Standard:** f345 (`apex/Reference/f345.sql`), CLAUDE.md §4a–§4d, `docs/f345_reference_standard.md`
- **Design data:** `scripts/gen_apex_spss1600.py`; this file is rendered from it by `work/SPSS1600/step03/build_spec.py`,
  the traceability (§14) and `registry/SPSS1600_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-29 by Claude Code.

## 0. Decisions that shape the page

| # | Decision | Reason / source |
|---|---|---|
| 1 | Main page **1600** `SPSS1600`, search page **160001** `SPSS1600_SEARCH` (modal 1800×800), page group `SPSS` | f345 standard §3; application plan |
| 2 | Master BA_BUILDINGS = native **Form** region, key **ROWID** (= `P0_PAGE_PK`, URL-safe from the search page), `i:u:d` | single-record base-table block |
| 3 | Detail BA_WAREHOUSES = **editable Interactive Grid** (`i:u:d`, 5 rows per page) on `PORT_CD` / `BLDG_CD` of the master; shown only once the building is stored (`P0_PAGE_PK` set) | relation CGFK$BW_BB_FK, Prevent Masterless Operations (FRM-41105 / 41106); AGR1100 / IMPR1140 pattern |
| 4 | Grid DML = one package call per row (`SPSS1600.BA_WAREHOUSES_SAVE_ROW`, IG DML Target Type PL/SQL Code), request SAVE: C = PRE-INSERT (activity, WHSE_NBR = MAX + 1) → INSERT, U = PRE-UPDATE → UPDATE, D = ownership check + activity → DELETE | PRE-INSERT / PRE-UPDATE / KEY-DELREC / PRE-DELETE of BA_WAREHOUSES (IMPR1140 pattern) |
| 5 | Typing an existing BLDG_CD on a new record loads it: DA FOS sets `P1600_BLDG_EXISTS` (Y / N, default N), then Submit `EXECUTE_QUERY` **only when Y** (action client condition); process `EXECUTE-QUERY` sets `P0_PAGE_PK`. A new code keeps the entered record | BLDG_CD.WHEN-VALIDATE-ITEM (globals) + BLDG_NAME.WHEN-NEW-ITEM-INSTANCE (COUNT(*), EXECUTE_QUERY) |
| 6 | BLDG_NAME is required through the validation `BLDG_NAME REQUIRED` (CREATE / SAVE), not the item's Value Required: the Submit `EXECUTE_QUERY` of #5 would otherwise be stopped by the empty name | CGSO$CHAR_MD Required = true |
| 7 | Read only: PORT_CD always (readonly Text Field, WHEN-CREATE-RECORD disables it), BLDG_CD on a queried record; grid WHSE_CD on stored rows | Update Allowed = false / column usage SEL INS |
| 8 | Owner IMPR_NBR: Popup LOV column on `LOV_IMPR` (`LOV_APX.IMPORTERS`, importers of the user's port, as 202530); DA on change = name + check "لا يوجد مستورد بهذا الرقم"; row validation before the DML | KEY-LISTVAL / LOV_BUT → PU LOV_IMPR (LOV form, no port given = every port); FK BW_IMP_FK (inventory §15 #2) |
| 9 | Delete of a building = page 0 DELETE (f345 Confirm) → `PRE-DELETE` (warehouses check, activity 3) → `Process form - DELETE` | KEY-DELREC (CGRI$CHK_BA_BUILDINGS + TMPLT.KEY_DELETE_RECORD) + PRE-DELETE |
| 10 | `PRE-UPDATE` of the building logs the activity only when BLDG_NAME / BLDG_RMRKS changed (Forms posts changed records only; the page saves the master on every SAVE) | BA_BUILDINGS.PRE-UPDATE |
| 11 | Search page and key check show buildings of **every** port | block BA_BUILDINGS has no WHERE clause (inventory §15 #1) |
| 12 | Constraint errors → Text Messages `BB_PK`, `BW_PK`, `BW_BW_UK_UK`, `BW_IMP_FK`, `BW_BB_FK`, `BOW_BW_FK` (CIC_AMSG texts) | ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO |
| 13 | No JavaScript action; the only JavaScript client condition is the f345 `this.browserEvent.which === 13` of SEARCH KEY-ENTER | CLAUDE.md §4c |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| BA_BUILDINGS | base table, one record shown, insert / update / delete, master | Form region on page 1600 + search IG on page 160001 |
| BA_WAREHOUSES | base table, 5 records shown, insert / update / delete, detail (relation CGFK$BW_BB_FK) | editable IG on page 1600 |
| TITLE, EDI_MSG, LSIDE, TOOLBAR | OLB frame | f345 page template, hero region, page 0 toolbar, FUNCS drawer |

## 2. Pages

| Page | Name / alias | Mode | Template / class | Source |
|---|---|---|---|---|
| 1600 | SPSS1600 / SPSS1600 | Normal, protection C, Warn on Unsaved Changes = Yes | Zatca-Minimal_No_Navigation, `zf` | window CGSO$WINDOW_1, canvas CG$PAGE_1 |
| 160001 | SPSS1600_SEARCH / SPSS1600-SEARCH | Modal 1800×800, protection C | theme dialog, `zf` | Enter-Query / Execute-Query (page 0 SEARCH) |

## 3. Regions

| Page | Region (static id) | Type / template | Source |
|---|---|---|---|
| 1600 | الهيدر (`BA_BUILDINGS_HERO`) | Static HTML, `cg-hero`, title `&P1600_HERO_TITLE.` (default "صيانة بيانات مباني ومستودعات منطقة الإيداع") | OLB block TITLE |
| 1600 | مباني منطقة الايداع (`BA_BUILDINGS`) | Form, table `BA_BUILDINGS`, ROWID, `i:u:d`, Interactive Report template, `zatca-forms cg-form cg-card` | block BA_BUILDINGS |
| 1600 | مستودعات منطقة الايداع (`BA_WAREHOUSES`) | editable IG `i:u:d`, Standard, `t-Region--noPadding`, `cg-card cg-grid`, Page Items to Submit `P1600_PORT_CD,P1600_BLDG_CD`, shown when `P0_PAGE_PK` is not null | block BA_WAREHOUSES |
| 160001 | بحث (`BA_BUILDINGS_SEARCH_CRITERIA`) | Static, text `P160001_SEARCH` + buttons SEARCH / CLEAR | Enter-Query criteria |
| 160001 | مباني منطقة الايداع (`BA_BUILDINGS_SEARCH`) | read-only IG, lazy loading, every row on opening (process `CLEAR SEARCH`); link `BLDG_CD` → page 1600 | block query + POST-QUERY name |

Warehouse grid query:

```sql
-- relation CGFK$BW_BB_FK: BA_WAREHOUSES.BLDG_CD = BA_BUILDINGS.BLDG_CD AND BA_WAREHOUSES.PORT_CD = BA_BUILDINGS.PORT_CD;
-- ORDER BY WHSE_CD; POST-QUERY CGFK$QRY_BA_WAREHOUSES_BW_IMP_ -> outer join on IMPORTERS (IMPR_NBR, PORT_CD).
SELECT ROWIDTOCHAR(bw.ROWID) AS row_id, bw.port_cd, bw.bldg_cd, bw.whse_nbr, bw.whse_cd, bw.whse_name,
       bw.impr_nbr, l_imp.arbc_impr_name AS l_imp_arbc_impr_name2, bw.whse_rmrks
  FROM ba_warehouses bw, importers l_imp
 WHERE bw.port_cd = :P1600_PORT_CD
   AND bw.bldg_cd = :P1600_BLDG_CD
   AND l_imp.impr_nbr (+) = bw.impr_nbr
   AND l_imp.port_cd (+) = bw.port_cd
 ORDER BY bw.whse_cd
```

Search grid query:

```sql
-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).
-- Block BA_BUILDINGS: no WHERE clause (buildings of every port, inventory 14 #2), ORDER BY BLDG_CD; POST-QUERY name.
SELECT x.*
  FROM (SELECT TRANSLATE(ROWIDTOCHAR(bb.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space
               bb.port_cd, l_sdp.port_name AS l_sdp_port_name, bb.bldg_cd, bb.bldg_name, bb.bldg_rmrks,
               (SELECT COUNT(*) FROM ba_warehouses bw WHERE bw.port_cd = bb.port_cd AND bw.bldg_cd = bb.bldg_cd) AS whse_count
          FROM ba_buildings bb, sd_ports l_sdp
         WHERE l_sdp.port_cd (+) = bb.port_cd) x
 WHERE (:P160001_SEARCH IS NULL OR INSTR(UPPER(x.port_cd || '|' || x.l_sdp_port_name || '|' || x.bldg_cd || '|' ||
                   x.bldg_name || '|' || x.bldg_rmrks), UPPER(TRIM(:P160001_SEARCH))) > 0)
 ORDER BY x.bldg_cd
```

## 4. Items

### 4.1 Page items (BA_BUILDINGS)

Read only: `always` (display / readonly Text Field), `record` = `:P0_PAGE_PK IS NOT NULL`. Database items the user must
not type in are readonly Text Fields (`readonly tabindex="-1"`, CLAUDE.md §4c 3b): P1600_PORT_CD.

| Item | Type | Label | Column | Required | Read only | Source |
|---|---|---|---|---|---|---|
| `P1600_PORT_CD` | TEXT_FIELD (readonly) | الجمرك | PORT_CD | – | always | BA_BUILDINGS.PORT_CD (CGSO$NUMBER Required, Update Allowed = false; WHEN-CREATE-RECORD := P_CURR_PORT_CD and disabled; LOV CGFK$BA_BUILDINGS_PORT_CD / button PORT_CD2 unreachable) |
| `P1600_L_SDP_PORT_NAME` | DISPLAY_ONLY | اسم الميناء | – | – | always | BA_BUILDINGS.L_SDP_PORT_NAME (non-database CGSO$CHAR_ARB_DO; WHEN-CREATE-RECORD / POST-QUERY) |
| `P1600_BLDG_CD` | TEXT_FIELD | رقم المبنى | BLDG_CD | Yes | record | BA_BUILDINGS.BLDG_CD (CGSO$CHAR_MD Required, 20 characters, Update Allowed = false; a typed existing code queries that building) |
| `P1600_BLDG_NAME` | TEXT_FIELD | اسم المبنى | BLDG_NAME | Yes (validation) | no | BA_BUILDINGS.BLDG_NAME (CGSO$CHAR_MD Required, 100 characters; validation BLDG_NAME REQUIRED, so the Submit EXECUTE_QUERY is not stopped by Value Required) |
| `P1600_BLDG_RMRKS` | TEXT_FIELD | ملاحظات | BLDG_RMRKS | – | no | BA_BUILDINGS.BLDG_RMRKS (CGSO$CHAR, 200 characters) |

Not displayed:

| Item | Type | Column | Default | Source |
|---|---|---|---|---|
| `P1600_ROW_ID` | HIDDEN | ROWID | – | BA_BUILDINGS ROWID (Form region primary key, = P0_PAGE_PK) |
| `P1600_BLDG_EXISTS` | HIDDEN | – | N | BLDG_CD.WHEN-VALIDATE-ITEM / BLDG_NAME.WHEN-NEW-ITEM-INSTANCE: Y = the typed building exists (set by the FOS of DA BLDG_CD WHEN-VALIDATE-ITEM, tested by its Submit action; default N, user rule 2026-11-26) |
| `P1600_MODULE_ID` | HIDDEN, protection S (URL) | – | – | f345 Page Functions: P<page>_MODULE_ID |
| `P1600_HERO_TITLE` | HIDDEN | – | – | f345 hero title (FORMS_APX.HEADER_TITLE) |

### 4.2 Grid columns (BA_WAREHOUSES)

| Column | Type | Heading | Required | Max | LOV / default | Read only | Source |
|---|---|---|---|---|---|---|---|
| `ROW_ID` | HIDDEN | – | – | – | – | – | SPSS1600.BA_WAREHOUSES ROWID (grid key) |
| `PORT_CD` | HIDDEN | – | – | – | default P1600_PORT_CD | – | SPSS1600.BA_WAREHOUSES.PORT_CD (not displayed, CopyValueFrom BA_BUILDINGS.PORT_CD) |
| `BLDG_CD` | HIDDEN | – | – | – | default P1600_BLDG_CD | – | SPSS1600.BA_WAREHOUSES.BLDG_CD (not displayed, CopyValueFrom BA_BUILDINGS.BLDG_CD) |
| `WHSE_NBR` | HIDDEN | – | – | – | – | – | SPSS1600.BA_WAREHOUSES.WHSE_NBR (not displayed; PRE-INSERT CGSP$DERIVE_BA_WAREHOUSES_WHSE MAX + 1) |
| `WHSE_CD` | TEXT | الرمز | Yes | 25 | – | stored rows | SPSS1600.BA_WAREHOUSES.WHSE_CD (CGSO$CHAR_MR_MD Required, 25 characters, Update Allowed = false) |
| `WHSE_NAME` | TEXT | اسم المستودع | – | 100 | – | – | SPSS1600.BA_WAREHOUSES.WHSE_NAME (CGSO$CHAR_MR, 100 characters) |
| `IMPR_NBR` | POPUP | المالك | – | 11 | LOV_IMPR | – | SPSS1600.BA_WAREHOUSES.IMPR_NBR (KEY-LISTVAL / button LOV_BUT -> PU LOV_IMPR, LOV form LOV_IMPR) |
| `L_IMP_ARBC_IMPR_NAME2` | DISPLAY (query only) | اسم المالك | – | – | – | – | SPSS1600.BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2 (non-database; POST-QUERY / IMPR_NBR WHEN-VALIDATE-ITEM) |
| `WHSE_RMRKS` | TEXT | ملاحظات | – | 200 | – | – | SPSS1600.BA_WAREHOUSES.WHSE_RMRKS (CGSO$CHAR_MR, 200 characters) |

Row selector and row actions (APEX$ROW_SELECTOR, APEX$ROW_ACTION) as AGR1100. Hidden in the grid: ROW_ID, PORT_CD, BLDG_CD, WHSE_NBR.

## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 160001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action (same text as TMPLT.KEY_DELETE_RECORD). Grid rows are added / deleted with the IG toolbar and row actions and saved
by page 0 SAVE.

## 6. LOVs (new in application 203530)

| LOV | Query | Used by | Source |
|---|---|---|---|
| `LOV_IMPR` | `return LOV_APX.IMPORTERS(P_PORT_ITEM => 'P_CURR_PORT_CD');` – columns D, ARBC_IMPR_NAME, BUS_ID (+ R) | grid column `IMPR_NBR` | LOV form LOV_IMPR (PU LOV_IMPR, KEY-LISTVAL / button LOV_BUT of BA_WAREHOUSES.IMPR_NBR); same LOV as IMPR1110 in 202530 (importers of the user's port: FK BW_IMP_FK needs an importer of the port, inventory 15 #2) |

## 7. Validations (page 1600)

| Validation | Item / column | Code | Condition | Source |
|---|---|---|---|---|
| BLDG_NAME REQUIRED | `P1600_BLDG_NAME` | `RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P1600_BLDG_NAME, ITEM_LABEL => 'اسم المبنى');` | `:REQUEST IN ('CREATE', 'SAVE')` | BA_BUILDINGS.BLDG_NAME (CGSO$CHAR_MD Required = true) |
| BA_WAREHOUSES WHSE_CD VALIDATION | grid `WHSE_CD` (each row) | `RETURN SPSS1600.WHSE_CD_VALIDATION(PORT_CD => :PORT_CD, WHSE_CD => :WHSE_CD);` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'` | BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM (CGUV$CHK_BW_PK) |
| BA_WAREHOUSES IMPR_NBR VALIDATION | grid `IMPR_NBR` (each row) | `RETURN SPSS1600.IMPR_NBR_VALIDATION(PORT_CD => :PORT_CD, IMPR_NBR => :IMPR_NBR);` | `:REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')` | BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM (CGFK$CHK_BA_WAREHOUSES_BW_IMP_; FK BW_IMP_FK) |
| (native) Value Required | `P1600_BLDG_CD`, grid `WHSE_CD` | – | – | Required = true |

## 8. Processes (page 1600, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|
| BEFORE_HEADER | 10 | New | – | NEVER | f345 session setup copied from AGR1100 (condition Never) / standard 6 |
| BEFORE_HEADER | 20 | P0_PAGE_PK CHECK | `SPSS1600.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);` | – | f345 key (ROWID of BA_BUILDINGS, URL-safe from page 160001; block without WHERE clause) |
| BEFORE_HEADER | 40 | PARAMETERS | `:P1600_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P1600_MODULE_ID, FORM_NAME => 'SPSS1600');` | – | f345 module id of the Page Functions list |
| BEFORE_HEADER | 70 | P0_PAGE_PK | `:P1600_ROW_ID := :P0_PAGE_PK;` | – | f345 (key = ROWID) |
| BEFORE_HEADER | 80 | Initialize form | NATIVE_FORM_INIT | – | block BA_BUILDINGS fetch |
| BEFORE_HEADER | 82 | POST-QUERY | `SPSS1600.POST_QUERY(P_PORT_CD => :P1600_PORT_CD, P_L_SDP_PORT_NAME => :P1600_L_SDP_PORT_NAME);` | :P1600_ROW_ID IS NOT NULL | BA_BUILDINGS.POST-QUERY |
| BEFORE_HEADER | 84 | WHEN-CREATE-RECORD | `SPSS1600.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P1600_PORT_CD, P_L_SDP_PORT_NAME => :P1600_L_SDP_PORT_NAME);` | :P1600_ROW_ID IS NULL | BA_BUILDINGS.WHEN-CREATE-RECORD (PORT_CD, L_SDP_PORT_NAME of a new record; after Initialize form, which would clear them) |
| BEFORE_HEADER | 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P1600_MODULE_ID, P_HERO_TITLE => :P1600_HERO_TITLE, DEFAULT_TITLE => 'صيانة بيانات مباني ومستودعات منطقة الإيداع');` | – | f345 hero title (module title; Forms module description) |
| AFTER_SUBMIT | 5 | EXECUTE-QUERY | `:P0_PAGE_PK := SPSS1600.PRE_QUERY(P_PORT_CD => :P1600_PORT_CD, P_BLDG_CD => :P1600_BLDG_CD);` | :REQUEST = 'EXECUTE_QUERY' | BA_BUILDINGS.PRE-QUERY + BLDG_NAME.WHEN-NEW-ITEM-INSTANCE (Exec_Query_Now -> EXECUTE_QUERY) |
| AFTER_SUBMIT | 10 | PRE-INSERT | `SPSS1600.PRE_INSERT(P_PORT_CD => :P1600_PORT_CD, P_BLDG_CD => :P1600_BLDG_CD, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | :P0_PAGE_PK IS NULL AND :REQUEST = 'CREATE' | BA_BUILDINGS.PRE-INSERT |
| AFTER_SUBMIT | 20 | PRE-UPDATE | `SPSS1600.PRE_UPDATE(P_PORT_CD => :P1600_PORT_CD, P_BLDG_CD => :P1600_BLDG_CD, P_BLDG_NAME => :P1600_BLDG_NAME, P_BLDG_RMRKS => :P1600_BLDG_RMRKS, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE' | BA_BUILDINGS.PRE-UPDATE (activity only for a changed building) |
| AFTER_SUBMIT | 30 | PRE-DELETE | `SPSS1600.PRE_DELETE(P_PORT_CD => :P1600_PORT_CD, P_BLDG_CD => :P1600_BLDG_CD, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);` | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE' | BA_BUILDINGS.KEY-DELREC (CGRI$CHK_BA_BUILDINGS) + BA_BUILDINGS.PRE-DELETE |
| AFTER_SUBMIT | 40 | Process form | NATIVE_FORM_DML | :REQUEST IN ('CREATE', 'SAVE') | block BA_BUILDINGS DML (insert / update) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 41 | Process form - DELETE | NATIVE_FORM_DML | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE' | block BA_BUILDINGS DML (delete; TMPLT.KEY_DELETE_RECORD DELETE_RECORD + COMMIT) – success "تم الحفظ بنجاح" |
| AFTER_SUBMIT | 80 | P0_PAGE_PK AFTER INSERT | `:P0_PAGE_PK := :P1600_ROW_ID;` | :REQUEST = 'CREATE' | f345 |
| AFTER_SUBMIT | 85 | P0_PAGE_PK AFTER DELETE | `:P0_PAGE_PK := NULL;` | :REQUEST = 'DELETE' | f345 (as IMPR1140) |
| AFTER_SUBMIT | 110 | BA_WAREHOUSES - Save Interactive Grid Data | NATIVE_IG_DML `SPSS1600.BA_WAREHOUSES_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, PORT_CD => NVL(:PORT_CD, :P1600_PORT_CD), BLDG_CD => NVL(:BLDG_CD, :P1600_BLDG_CD), WHSE_CD => :WHSE_CD, WHSE_NAME => :WHSE_NAME, IMPR_NBR => :IMPR_NBR, WHSE_RMRKS => :WHSE_RMRKS, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, WHSE_NBR => :WHSE_NBR);` | :P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE' | BA_WAREHOUSES PRE-INSERT, PRE-UPDATE, KEY-DELREC + PRE-DELETE + row DML (BA_WAREHOUSES_SAVE_ROW) – success "تم الحفظ بنجاح" |

Page 160001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions (page 1600)

| DA | Event | Element | Condition | Actions | Source |
|---|---|---|---|---|---|
| BLDG_CD WHEN-VALIDATE-ITEM | change | P1600_BLDG_CD | NOT_NULL | FOS `SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM(P_PORT_CD => :P1600_PORT_CD, P_BLDG_CD => :P1600_BLDG_CD, P_BLDG_EXISTS => :P1600_BLDG_EXISTS);` (submit P1600_PORT_CD, P1600_BLDG_CD, return P1600_BLDG_EXISTS); Submit Page `EXECUTE_QUERY` when P1600_BLDG_EXISTS EQUALS Y | BA_BUILDINGS.BLDG_CD.WHEN-VALIDATE-ITEM (:GLOBAL.Exec_Query_Now) + BLDG_NAME.WHEN-NEW-ITEM-INSTANCE (COUNT(*) > 0 -> CLEAR_BLOCK + EXECUTE_QUERY) |
| BA_WAREHOUSES WHSE_CD WHEN-VALIDATE-ITEM | change | grid column WHSE_CD | – | FOS `FORMS_APX.CHECK_ERROR(SPSS1600.WHSE_CD_VALIDATION(PORT_CD => :PORT_CD, WHSE_CD => :WHSE_CD));` (submit PORT_CD, WHSE_CD, return –) | BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM (CGUV$CHK_BW_PK, MSGGETTEXT 6) |
| BA_WAREHOUSES IMPR_NBR WHEN-VALIDATE-ITEM | change | grid column IMPR_NBR | – | FOS `SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM(PORT_CD => :PORT_CD, IMPR_NBR => :IMPR_NBR, L_IMP_ARBC_IMPR_NAME2 => :L_IMP_ARBC_IMPR_NAME2);` (submit PORT_CD, IMPR_NBR, return L_IMP_ARBC_IMPR_NAME2); FOS `FORMS_APX.CHECK_ERROR(SPSS1600.IMPR_NBR_VALIDATION(PORT_CD => :PORT_CD, IMPR_NBR => :IMPR_NBR));` (submit PORT_CD, IMPR_NBR, return –) | BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM (L_IMP_ARBC_IMPR_NAME2, warning "لا يوجد مستورد بهذا الرقم"); also after the Popup LOV LOV_IMPR (PU LOV_IMPR) |

JavaScript actions: **none**. Page 160001 has the f345 search DAs (SEARCH, SEARCH KEY-ENTER, CLEAR WHEN-BUTTON-PRESSED, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|
| `BB_PK` = "يوجد سجل بنفس القيمه رقم المبنـى,الجمــــــرك" | APEX error handler (constraint) | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6) |
| `BW_PK` = "يوجد سجل بنفس القيمه الرمز,رمز الجمرك للمستورد" | APEX error handler (constraint) | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6) |
| `BW_BW_UK_UK` = "لا يمكن تكرار رقم المستودع في نفس المبنى بنفس الجمرك" | APEX error handler (constraint) | CGTE$CHECK_CONSTRAINT_VIO (ORA-00001) |
| `BW_IMP_FK` = "لا يوجد مستورد بهذا الرقم" | APEX error handler (constraint) | BA_WAREHOUSES.ON-ERROR (ORA-02291) |
| `BW_BB_FK` = "لا يمكن حذف  BA_BUILDINGS طالما أن التابع BA_WAREHOUSES موجود" | APEX error handler (constraint) | BA_BUILDINGS.ON-ERROR (ORA-02292, MSGGETTEXT 5; the ORA-02291 text of BA_WAREHOUSES.ON-ERROR cannot occur) |
| `BOW_BW_FK` = "لا يمكن حذف  BA_WAREHOUSES طالما أن التابع BA_OWNERSHIPS موجود" | APEX error handler (constraint) | BA_WAREHOUSES.ON-ERROR (ORA-02292, MSGGETTEXT 5) |
| "يوجد سجل بنفس القيمه الرمز,رمز الجمرك للمستورد" (MSGGETTEXT 6) | `WHSE_CD_VALIDATION` | WHSE_CD WHEN-VALIDATE-ITEM |
| "لا يوجد مستورد بهذا الرقم" | `IMPR_NBR_VALIDATION` | IMPR_NBR WHEN-VALIDATE-ITEM (Forms: warning) |
| "لا يمكن حذف  BA_BUILDINGS طالما أن التابع BA_WAREHOUSES موجود" (MSGGETTEXT 5) | `PRE_DELETE` | CGRI$CHK_BA_BUILDINGS |
| "لا يمكن حذف  BA_WAREHOUSES طالما أن التابع BA_OWNERSHIPS موجود" (MSGGETTEXT 5) | `BA_WAREHOUSES_PRE_DELETE` | CGRI$CHK_BA_WAREHOUSES |
| "هل أنت متأكد من عملية الحذف" | page 0 DELETE Confirm (f345) | TMPLT.KEY_DELETE_RECORD |

Dropped: STR.DISPARBMSG(18, 220) of BA_WAREHOUSES.POST-QUERY (owner not found while querying; FK BW_IMP_FK keeps the
owner valid, the name stays empty); the ORA-01031 "ليس لديك صلاحية ..." texts (APEX runs as the parsing schema).

## 12. Branches and navigation

| Branch | Point | Target | Source |
|---|---|---|---|
| SPSS1600 - stay in the form | After Processing | page 1600 with the success message (`P0_PAGE_PK` kept, set by EXECUTE-QUERY / AFTER INSERT, cleared AFTER DELETE) | Forms stays on the record after COMMIT / EXECUTE_QUERY |
| search link | – | `f?p=&APP_ID.:1600:&SESSION.::&DEBUG.:1600:P0_PAGE_PK:&ROW_ID.` (ROW_ID URL-safe) | Execute-Query |

Callers: menu only (no SPSS form calls SPSS1600).

## 13. Shared components

Reused from f345 (application 203530): theme 42 / ZATCA Forms, page 0 (`P0_ACTIONS`, `P0_PAGE_PK`, DELETE Confirm, FUNCS
drawer, NUMBER ONLY), application items `P_CURR_PORT_CD`, `SSO_APP_USER`, `P_GLOBAL_V_WS_ID`, `SYS_ANAME`, plug-in
`COM.FOS.EXECUTE_PLSQL_CODE`; page group `SPSS` of the SPSS1100 export. New: LOV `LOV_IMPR`, Text Messages `BB_PK`,
`BW_PK`, `BW_BW_UK_UK`, `BW_IMP_FK`, `BW_BB_FK`, `BOW_BW_FK`. No application item, authorization scheme or page 0 change.

Security (CLAUDE.md §8): page access by the application's privileges; Forms used the role rights of `KEY_CONTROL`
(SC_SYSOBJ_ROLE_PRIVS insert / update / delete) and the table grants – the privilege administrators decide who may add,
change or delete buildings and warehouses.

## 14. Traceability (every Forms object)

349 objects: DROPPED 268, MAPPED 79, TODO 2.

| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | BLOCK | `EDI_MSG` | - | - | - | - | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19) |
| 2 | BLOCK | `LSIDE` | REGION | FUNCS (page 0 drawer) | 0 | - | MAPPED | OLB side function menu -> page 0 FUNCS, f345 list Page Functions |
| 3 | BLOCK | `TITLE` | REGION | BA_BUILDINGS_HERO | 1600 | - | MAPPED | OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE) |
| 4 | BLOCK | `TOOLBAR` | REGION | P0_ACTIONS (page 0 toolbar, f345) | 0 | - | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 5 | BLOCK | `BA_BUILDINGS` | REGION | BA_BUILDINGS (Form, key ROWID, i:u:d) | 1600 | - | MAPPED | master, single record, no WHERE clause, ORDER BY BLDG_CD; delete via page 0 DELETE |
| 6 | RELATION | `BA_BUILDINGS.CGFK$BW_BB_FK` | REGION | BA_WAREHOUSES grid SQL WHERE + column defaults | 1600 | - | MAPPED | BW.BLDG_CD = BB.BLDG_CD AND BW.PORT_CD = BB.PORT_CD; Prevent Masterless Operations -> grid shown only when P0_PAGE_PK is set; master delete refused while warehouses exist (PRE_DELETE) |
| 7 | BLOCK | `BA_WAREHOUSES` | REGION | BA_WAREHOUSES (editable IG, i:u:d) | 1600 | SPSS1600.BA_WAREHOUSES_SAVE_ROW | MAPPED | detail (5 rows), WHERE PORT_CD / BLDG_CD of the master, ORDER BY WHSE_CD; shown once the building is stored |
| 8 | ITEM | `EDI_MSG.EDI_MSG_TXT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 9 | ITEM | `EDI_MSG.EDI_MSG_LOVE_BUT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 10 | ITEM | `LSIDE.FN1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 11 | ITEM | `LSIDE.FN2` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 12 | ITEM | `LSIDE.FN3` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 13 | ITEM | `LSIDE.FN4` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 14 | ITEM | `LSIDE.FN5` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 15 | ITEM | `LSIDE.FN6` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 16 | ITEM | `LSIDE.FN7` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 17 | ITEM | `LSIDE.FN8` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 18 | ITEM | `LSIDE.FN9` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 19 | ITEM | `LSIDE.FN10` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 20 | ITEM | `LSIDE.FN11` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 21 | ITEM | `LSIDE.FN12` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 22 | ITEM | `LSIDE.FN13` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 23 | ITEM | `LSIDE.FN14` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 24 | ITEM | `LSIDE.FN15` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 25 | ITEM | `LSIDE.FN16` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 26 | ITEM | `LSIDE.FN17` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 27 | ITEM | `LSIDE.FN18` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 28 | ITEM | `LSIDE.FN19` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 29 | ITEM | `LSIDE.FN20` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 30 | ITEM | `LSIDE.FN21` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 31 | ITEM | `LSIDE.FN22` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 32 | ITEM | `LSIDE.FN23` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 33 | ITEM | `LSIDE.FN24` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 34 | ITEM | `LSIDE.FN25` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 35 | ITEM | `TITLE.CGSO$CHECK_BOX_U` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 36 | ITEM | `TITLE.CGSO$CHAR_ARB_ED` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 37 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 38 | ITEM | `TITLE.CGSO$CHAR_ARB_ORA_LOV` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 39 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 40 | ITEM | `TITLE.CGSO$CHAR_ARB_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 41 | ITEM | `TITLE.CGSO$CHAR_ARB` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 42 | ITEM | `TITLE.CGSO$CHAR_ARB_DO` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 43 | ITEM | `TITLE.SCREEN_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 44 | ITEM | `TITLE.USER_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 45 | ITEM | `TITLE.SYSTEM_DATE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 46 | ITEM | `TOOLBAR.DUMMY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 47 | ITEM | `TOOLBAR.SAVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 48 | ITEM | `TOOLBAR.CLEAR_ALL` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 49 | ITEM | `TOOLBAR.EXIT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 50 | ITEM | `TOOLBAR.EXIT1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 51 | ITEM | `TOOLBAR.ENTER` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 52 | ITEM | `TOOLBAR.EXECUTE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 53 | ITEM | `TOOLBAR.REMOVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 54 | ITEM | `TOOLBAR.LIST_VALUE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 55 | ITEM | `TOOLBAR.HELP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 56 | ITEM | `TOOLBAR.LAST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 57 | ITEM | `TOOLBAR.RE_ENTER_QUERY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 58 | ITEM | `TOOLBAR.FIRST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 59 | ITEM | `TOOLBAR.PAGE_UP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 60 | ITEM | `TOOLBAR.PAGE_DOWN` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 61 | ITEM | `TOOLBAR.FUN_BUT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 62 | ITEM | `BA_BUILDINGS.PORT_CD` | PAGE_ITEM | P1600_PORT_CD | 1600 | - | MAPPED | spec section 4.1 |
| 63 | ITEM | `BA_BUILDINGS.PORT_CD2` | - | - | - | - | DROPPED | LOV button of PORT_CD: the item is never enterable |
| 64 | ITEM | `BA_BUILDINGS.L_SDP_PORT_NAME` | PAGE_ITEM | P1600_L_SDP_PORT_NAME | 1600 | - | MAPPED | spec section 4.1 |
| 65 | ITEM | `BA_BUILDINGS.BLDG_CD` | PAGE_ITEM | P1600_BLDG_CD | 1600 | - | MAPPED | spec section 4.1 |
| 66 | ITEM | `BA_BUILDINGS.BLDG_NAME` | PAGE_ITEM | P1600_BLDG_NAME | 1600 | - | MAPPED | spec section 4.1 |
| 67 | ITEM | `BA_BUILDINGS.BLDG_RMRKS` | PAGE_ITEM | P1600_BLDG_RMRKS | 1600 | - | MAPPED | spec section 4.1 |
| 68 | ITEM | `BA_WAREHOUSES.WHSE_CD` | IG_COLUMN | WHSE_CD | 1600 | - | MAPPED | spec section 4.2 |
| 69 | ITEM | `BA_WAREHOUSES.WHSE_NAME` | IG_COLUMN | WHSE_NAME | 1600 | - | MAPPED | spec section 4.2 |
| 70 | ITEM | `BA_WAREHOUSES.WHSE_NBR` | IG_COLUMN | WHSE_NBR | 1600 | - | MAPPED | spec section 4.2 |
| 71 | ITEM | `BA_WAREHOUSES.IMPR_NBR` | IG_COLUMN | IMPR_NBR | 1600 | - | MAPPED | spec section 4.2 |
| 72 | ITEM | `BA_WAREHOUSES.LOV_BUT` | - | - | - | - | DROPPED | LOV button of IMPR_NBR -> Popup LOV button of the grid column IMPR_NBR |
| 73 | ITEM | `BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2` | IG_COLUMN | L_IMP_ARBC_IMPR_NAME2 | 1600 | - | MAPPED | spec section 4.2 |
| 74 | ITEM | `BA_WAREHOUSES.WHSE_RMRKS` | IG_COLUMN | WHSE_RMRKS | 1600 | - | MAPPED | spec section 4.2 |
| 75 | ITEM | `BA_WAREHOUSES.BLDG_CD` | IG_COLUMN | BLDG_CD | 1600 | - | MAPPED | spec section 4.2 |
| 76 | ITEM | `BA_WAREHOUSES.PORT_CD` | IG_COLUMN | PORT_CD | 1600 | - | MAPPED | spec section 4.2 |
| 77 | ITEM | `P1600_BLDG_EXISTS (new)` | PAGE_ITEM | P1600_BLDG_EXISTS | 1600 | SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM | MAPPED | :GLOBAL.Exec_Query_Now + COUNT(*) of BLDG_NAME.WHEN-NEW-ITEM-INSTANCE (Y = existing building) |
| 78 | TRIGGER | `FORM.KEY-EDIT` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 79 | TRIGGER | `FORM.KEY-DUPREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 80 | TRIGGER | `FORM.PRE-FORM` | - | - | - | - | DROPPED | NIB.PRE_FORM, version globals, NLS date format, help globals |
| 81 | TRIGGER | `FORM.WHEN-NEW-FORM-INSTANCE` | PROCESS | PARAMETERS / HEADER TITLE | 1600 | - | MAPPED | NIB frame, EDI timers, CGBS2$ coordination; Exec_Query_Now / PORT_CD / BLDG_CD reset -> request EXECUTE_QUERY |
| 82 | TRIGGER | `FORM.WHEN-WINDOW-ACTIVATED` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 83 | TRIGGER | `FORM.KEY-ENTQRY` | PAGE | SPSS1600_SEARCH | 160001 | - | MAPPED | NIB.KEY_ENTQRY -> page 0 SEARCH |
| 84 | TRIGGER | `FORM.ON-ERROR` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 85 | TRIGGER | `FORM.ON-MESSAGE` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 86 | TRIGGER | `FORM.KEY-CLRBLK` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_CLRBLK |
| 87 | TRIGGER | `FORM.KEY-DELREC` | PROCESS | Process form - DELETE | 1600 | - | MAPPED | NIB.KEY_DELREC; the block triggers KEY-DELREC run instead |
| 88 | TRIGGER | `FORM.KEY-F5` | PROCESS | Process form + BA_WAREHOUSES - Save Interactive Grid Data | 1600 | - | MAPPED | NIB.KEY_F5 (commit) -> page 0 CREATE / SAVE |
| 89 | TRIGGER | `FORM.KEY-F4` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 90 | TRIGGER | `FORM.KEY-NXTREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 91 | TRIGGER | `FORM.KEY-PRVREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 92 | TRIGGER | `FORM.KEY-DOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 93 | TRIGGER | `FORM.KEY-UP` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 94 | TRIGGER | `FORM.KEY-SCRUP` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 95 | TRIGGER | `FORM.KEY-SCRDOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 96 | TRIGGER | `FORM.KEY-PRINT` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 97 | TRIGGER | `FORM.KEY-EXIT` | BUTTON | BACK (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_EXIT |
| 98 | TRIGGER | `FORM.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 99 | TRIGGER | `FORM.KEY-EXEQRY` | PAGE | SPSS1600_SEARCH | 160001 | - | MAPPED | NIB.KEY_EXEQRY -> search grid |
| 100 | TRIGGER | `FORM.KEY-F9` | REGION | FUNCS (page 0) | 0 | - | MAPPED | functions menu (no function of this form) |
| 101 | TRIGGER | `FORM.WHEN-TIMER-EXPIRED` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 102 | TRIGGER | `FORM.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 103 | TRIGGER | `FORM.WHEN-NEW-BLOCK-INSTANCE` | - | - | - | - | DROPPED | CGBS$ block coordination (query mode A) |
| 104 | TRIGGER | `FORM.ON-CLEAR-DETAILS` | REGION | BA_WAREHOUSES (grid SQL on the master items) | 1600 | - | MAPPED | relation coordination (CGBS$ / Forms default) |
| 105 | TRIGGER | `FORM.ON-POPULATE-DETAILS` | REGION | BA_WAREHOUSES (grid SQL on the master items) | 1600 | - | MAPPED | relation coordination: the grid queries the building's warehouses |
| 106 | TRIGGER | `FORM.KEY-CQUERY` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 107 | TRIGGER | `FORM.KEY-CLRREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 108 | TRIGGER | `FORM.KEY-NXTKEY` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 109 | TRIGGER | `FORM.KEY-MENU` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 110 | TRIGGER | `FORM.KEY-CLRFRM` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | clear_form |
| 111 | TRIGGER | `EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 112 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 113 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 114 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 115 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 116 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 117 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 118 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 119 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 120 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 121 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 122 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 123 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 124 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 125 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 126 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 127 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 128 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 129 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 130 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 131 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 132 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 133 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 134 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 135 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 136 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 137 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 138 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 139 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 140 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 141 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 142 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 143 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 144 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 145 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 146 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 147 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 148 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 149 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 150 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 151 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 152 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 153 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 154 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 155 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 156 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 157 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 158 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 159 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 160 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 161 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 162 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 163 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 164 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 165 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 166 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 167 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 168 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 169 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 170 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 171 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 172 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 173 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 174 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 175 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 176 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 177 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 178 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 179 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 180 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 181 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 182 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 183 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 184 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 185 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 186 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 187 | TRIGGER | `TITLE.CGSO$CHAR_ARB_ED.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 188 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 189 | TRIGGER | `TITLE.CGSO$CHAR_ARB_MLINE.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 190 | TRIGGER | `TITLE.CGSO$CHAR_ARB.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 191 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 192 | TRIGGER | `TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 193 | TRIGGER | `TOOLBAR.KEY-DOWN` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 194 | TRIGGER | `TOOLBAR.KEY-UP` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 195 | TRIGGER | `TOOLBAR.KEY-NEXT-ITEM` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 196 | TRIGGER | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 197 | TRIGGER | `TOOLBAR.CLEAR_ALL.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 198 | TRIGGER | `TOOLBAR.EXIT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 199 | TRIGGER | `TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 200 | TRIGGER | `TOOLBAR.ENTER.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 201 | TRIGGER | `TOOLBAR.EXECUTE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 202 | TRIGGER | `TOOLBAR.REMOVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 203 | TRIGGER | `TOOLBAR.LIST_VALUE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 204 | TRIGGER | `TOOLBAR.HELP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 205 | TRIGGER | `TOOLBAR.LAST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 206 | TRIGGER | `TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 207 | TRIGGER | `TOOLBAR.FIRST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 208 | TRIGGER | `TOOLBAR.PAGE_UP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 209 | TRIGGER | `TOOLBAR.PAGE_DOWN.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 210 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-UP` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 211 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 212 | TRIGGER | `BA_BUILDINGS.ON-ERROR` | MESSAGE | BB_PK, BW_BB_FK | - | - | MAPPED | constraint texts -> Text Messages (FORMS_APX.apex_error_handler); ORA-01031 texts dropped |
| 213 | TRIGGER | `BA_BUILDINGS.POST-QUERY` | PROCESS | POST-QUERY | 1600 | SPSS1600.POST_QUERY | MAPPED | Before Header after Initialize form |
| 214 | TRIGGER | `BA_BUILDINGS.PRE-QUERY` | PROCESS | EXECUTE-QUERY | 1600 | SPSS1600.PRE_QUERY | MAPPED | globals of BLDG_CD -> request EXECUTE_QUERY; L_SDP_PORT_NAME criteria -> search page text |
| 215 | TRIGGER | `BA_BUILDINGS.KEY-DELREC` | PROCESS | PRE-DELETE + Process form - DELETE | 1600 | SPSS1600.PRE_DELETE | MAPPED | CGRI$CHK_BA_BUILDINGS -> warehouses check; TMPLT.KEY_DELETE_RECORD confirm -> page 0 DELETE Confirm |
| 216 | TRIGGER | `BA_BUILDINGS.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 217 | TRIGGER | `BA_BUILDINGS.PRE-DELETE` | PROCESS | PRE-DELETE | 1600 | SPSS1600.PRE_DELETE | MAPPED | activity (18, 17, 3) |
| 218 | TRIGGER | `BA_BUILDINGS.PRE-INSERT` | PROCESS | PRE-INSERT | 1600 | SPSS1600.PRE_INSERT | MAPPED | activity (18, 17, 1) |
| 219 | TRIGGER | `BA_BUILDINGS.PRE-UPDATE` | PROCESS | PRE-UPDATE | 1600 | SPSS1600.PRE_UPDATE | MAPPED | activity (18, 17, 2) for a changed building |
| 220 | TRIGGER | `BA_BUILDINGS.WHEN-CREATE-RECORD` | PROCESS | WHEN-CREATE-RECORD | 1600 | SPSS1600.WHEN_CREATE_RECORD | MAPPED | PORT_CD, L_SDP_PORT_NAME; PORT_CD disabled -> readonly item |
| 221 | TRIGGER | `BA_BUILDINGS.PORT_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | LOV of an item that is never enterable |
| 222 | TRIGGER | `BA_BUILDINGS.PORT_CD.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | CGFK check of a never-entered item |
| 223 | TRIGGER | `BA_BUILDINGS.PORT_CD2.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | LOV button of a non-enterable item |
| 224 | TRIGGER | `BA_BUILDINGS.L_SDP_PORT_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 225 | TRIGGER | `BA_BUILDINGS.BLDG_CD.WHEN-VALIDATE-ITEM` | DA | BLDG_CD WHEN-VALIDATE-ITEM | 1600 | SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM | MAPPED | existing building -> Submit EXECUTE_QUERY |
| 226 | TRIGGER | `BA_BUILDINGS.BLDG_NAME.WHEN-NEW-ITEM-INSTANCE` | BRANCH | SPSS1600 - stay in the form | 1600 | SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM | MAPPED | COUNT(*) + CLEAR_BLOCK + EXECUTE_QUERY = page reload with P0_PAGE_PK |
| 227 | TRIGGER | `BA_WAREHOUSES.POST-QUERY` | REGION | BA_WAREHOUSES (outer join IMPORTERS) | 1600 | - | MAPPED | L_IMP_ARBC_IMPR_NAME2; message 18-220 for a missing importer dropped (FK BW_IMP_FK keeps it valid) |
| 228 | TRIGGER | `BA_WAREHOUSES.PRE-QUERY` | - | - | - | - | DROPPED | CGFK$DEFAULT_WHERE: query by owner name -> IG search field |
| 229 | TRIGGER | `BA_WAREHOUSES.PRE-INSERT` | PROCESS | BA_WAREHOUSES - Save Interactive Grid Data | 1600 | SPSS1600.BA_WAREHOUSES_PRE_INSERT | MAPPED | activity (18, 18, 1), WHSE_NBR = MAX + 1 (CGSP$DERIVE_SEQ) |
| 230 | TRIGGER | `BA_WAREHOUSES.PRE-UPDATE` | PROCESS | BA_WAREHOUSES - Save Interactive Grid Data | 1600 | SPSS1600.BA_WAREHOUSES_PRE_UPDATE | MAPPED | activity (18, 18, 2) |
| 231 | TRIGGER | `BA_WAREHOUSES.KEY-DELREC` | PROCESS | BA_WAREHOUSES - Save Interactive Grid Data | 1600 | SPSS1600.BA_WAREHOUSES_PRE_DELETE | MAPPED | CGRI$CHK_BA_WAREHOUSES (ownerships); TMPLT.KEY_DELETE_RECORD -> IG row Delete + SAVE |
| 232 | TRIGGER | `BA_WAREHOUSES.ON-ERROR` | MESSAGE | BW_PK, BW_BW_UK_UK, BW_IMP_FK, BOW_BW_FK | - | - | MAPPED | constraint texts -> Text Messages; FRM-41105 / 41106 (masterless) -> grid only with a stored building |
| 233 | TRIGGER | `BA_WAREHOUSES.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 234 | TRIGGER | `BA_WAREHOUSES.PRE-DELETE` | PROCESS | BA_WAREHOUSES - Save Interactive Grid Data | 1600 | SPSS1600.BA_WAREHOUSES_PRE_DELETE | MAPPED | activity (18, 18, 3) |
| 235 | TRIGGER | `BA_WAREHOUSES.WHSE_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 236 | TRIGGER | `BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM` | VALIDATION | BA_WAREHOUSES WHSE_CD VALIDATION + DA | 1600 | SPSS1600.WHSE_CD_VALIDATION | MAPPED | CGUV$CHK_BW_PK (MSGGETTEXT 6) |
| 237 | TRIGGER | `BA_WAREHOUSES.WHSE_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 238 | TRIGGER | `BA_WAREHOUSES.IMPR_NBR.KEY-LISTVAL` | LOV | LOV_IMPR | 1600 | - | MAPPED | PU LOV_IMPR (CALL_FORM LOV_IMPR) -> Popup LOV column |
| 239 | TRIGGER | `BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM` | VALIDATION | BA_WAREHOUSES IMPR_NBR VALIDATION + DA | 1600 | SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM | MAPPED | importer of the port, owner name |
| 240 | TRIGGER | `BA_WAREHOUSES.IMPR_NBR.KEY-NEXT-ITEM` | - | - | - | - | DROPPED | GO_ITEM to the owner name (navigation) |
| 241 | TRIGGER | `BA_WAREHOUSES.LOV_BUT.WHEN-BUTTON-PRESSED` | LOV | LOV_IMPR (Popup LOV button) | 1600 | - | MAPPED | PU LOV_IMPR |
| 242 | TRIGGER | `BA_WAREHOUSES.WHSE_RMRKS.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 243 | TRIGGER | `BA_WAREHOUSES.BLDG_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 244 | TRIGGER | `BA_WAREHOUSES.PORT_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 245 | TRIGGER | `BA_WAREHOUSES.PORT_CD.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | CGFK$WVI_CLR_DEPS_OVF: never runs (PORT_CD copied from the building) |
| 246 | PROGRAM_UNIT | `KEY_CONTROL` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 247 | PROGRAM_UNIT | `KEY_CONTROL` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 248 | PROGRAM_UNIT | `CHECK_TIMEOUT` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 249 | PROGRAM_UNIT | `MOUSE_CLICK` | REGION | FUNCS (page 0) | 0 | - | MAPPED | function list click |
| 250 | PROGRAM_UNIT | `TOGGEL_WND` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 251 | PROGRAM_UNIT | `PRINT_REPORT` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 252 | PROGRAM_UNIT | `EXECUTE_FUNCTION` | REGION | FUNCS (page 0) | 0 | - | MAPPED | f345 Page Functions (no function of this form) |
| 253 | PROGRAM_UNIT | `TERMINATE_FUN` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 254 | PROGRAM_UNIT | `CHECK_EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 255 | PROGRAM_UNIT | `CHECK_EDI_MSG_TIMER` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 256 | PROGRAM_UNIT | `CHECK_EDI_ROLE_ID` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 257 | PROGRAM_UNIT | `EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 258 | PROGRAM_UNIT | `FOR_EDI_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 259 | PROGRAM_UNIT | `RETURN_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 260 | PROGRAM_UNIT | `TURN_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 261 | PROGRAM_UNIT | `WHEN_TIMER_EXPIRED_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 262 | PROGRAM_UNIT | `CGFK$QRY_BA_BUILDINGS_BB_SDP_F` | PACKAGE | SPSS1600.POST_QUERY | - | SPSS1600.POST_QUERY | MAPPED | private port_name |
| 263 | PROGRAM_UNIT | `CGFK$CHK_BA_BUILDINGS_BB_SDP_F` | - | - | - | - | DROPPED | PORT_CD is never entered |
| 264 | PROGRAM_UNIT | `CG$SPSS1600_GLOBALS` | - | - | - | - | DROPPED | saved DEFAULT_WHERE of the blocks (QBE) -> region SQL |
| 265 | PROGRAM_UNIT | `CGFK$QRY_BA_WAREHOUSES_BW_IMP_` | REGION | BA_WAREHOUSES (outer join IMPORTERS) | 1600 | - | MAPPED | owner name |
| 266 | PROGRAM_UNIT | `CGFK$CHK_BA_WAREHOUSES_BW_IMP_` | PACKAGE | SPSS1600.IMPR_NBR_VALIDATION | - | SPSS1600.IMPR_NBR_VALIDATION | MAPPED | private importer_name |
| 267 | PROGRAM_UNIT | `CGSF$CLRLU_BA_WAREHOUSES_BW_IM` | PACKAGE | SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM | - | SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM | MAPPED | empty IMPR_NBR clears the name |
| 268 | PROGRAM_UNIT | `CGFK$CHK_BA_WAREHOUSES_BW_BB_F` | - | - | - | - | DROPPED | never called; BLDG_CD comes from the master |
| 269 | PROGRAM_UNIT | `CGUV$CHK_BW_PK` | PACKAGE | SPSS1600.WHSE_CD_VALIDATION | - | SPSS1600.WHSE_CD_VALIDATION | MAPPED | PORT_CD, WHSE_CD |
| 270 | PROGRAM_UNIT | `CGUV$CHK_BW_BW_UK_UK` | - | - | - | - | DROPPED | never called; Text Message BW_BW_UK_UK |
| 271 | PROGRAM_UNIT | `CGSP$DERIVE_BA_WAREHOUSES_WHSE` | PACKAGE | SPSS1600.BA_WAREHOUSES_PRE_INSERT | - | SPSS1600.BA_WAREHOUSES_PRE_INSERT | MAPPED | WHSE_NBR = MAX + 1 in the building |
| 272 | PROGRAM_UNIT | `CGRI$CHK_BA_BUILDINGS` | PACKAGE | SPSS1600.PRE_DELETE | - | SPSS1600.PRE_DELETE | MAPPED | private warehouses_exist, MSGGETTEXT 5 (CIC_AMSG) |
| 273 | PROGRAM_UNIT | `CGRI$CHK_BA_WAREHOUSES` | PACKAGE | SPSS1600.BA_WAREHOUSES_PRE_DELETE | - | SPSS1600.BA_WAREHOUSES_PRE_DELETE | MAPPED | private ownerships_exist, MSGGETTEXT 5 (CIC_AMSG) |
| 274 | PROGRAM_UNIT | `CGTE$CHECK_CONSTRAINT_VIO` | MESSAGE | BB_PK, BW_PK, BW_BW_UK_UK | - | - | MAPPED | ORA-00001 texts; SDP_PK / IMP_PK / IMP_BUSID_UK are other tables |
| 275 | PROGRAM_UNIT | `CG$WHEN_NEW_FORM_INSTANCE` | - | - | - | - | DROPPED | CGBS$ block synchronisation start-up |
| 276 | PROGRAM_UNIT | `CGBS$TOGGLE` | - | - | - | - | DROPPED | CGBS$ query mode (always A) |
| 277 | PROGRAM_UNIT | `CGBS$SET_QUERY_MODE` | - | - | - | - | DROPPED | body NULL; |
| 278 | PROGRAM_UNIT | `CGBS$MESSAGE_QUERY_MODE` | - | - | - | - | DROPPED | status-line message |
| 279 | PROGRAM_UNIT | `LOV_IMPR` | LOV | LOV_IMPR | 1600 | - | MAPPED | CALL_FORM LOV_IMPR -> Popup LOV (LOV_APX.IMPORTERS) |
| 280 | PROGRAM_UNIT | `EXEC_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 281 | PROGRAM_UNIT | `ADJ_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 282 | LOV | `CGFK$BA_BUILDINGS_PORT_CD` | - | - | - | - | DROPPED | LOV of PORT_CD, never shown (item not enterable) |
| 283 | RECORD_GROUP | `CGFK$BA_BUILDINGS_PORT_CD` | - | - | - | - | DROPPED | record group of the PORT_CD LOV |
| 284 | LOV_FORM | `LOV_IMPR` | LOV | LOV_IMPR (LOV_APX.IMPORTERS) | 1600 | - | MAPPED | IMPR_NBR; importers of the user's port |
| 285 | ALERT | `CG$ASK_COMMIT` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 286 | ALERT | `CFG_ASK_COMMIT` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 287 | ALERT | `CFG_SYSTEM_ERROR` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 288 | ALERT | `CFG_ERROR` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispArbMsg / DispAlert ERROR / INFORMATION |
| 289 | ALERT | `CFG_INFORMATION` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispArbMsg / DispAlert ERROR / INFORMATION |
| 290 | ALERT | `CFG_WARNING_A` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 291 | ALERT | `USR_WARNING_B` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | TMPLT.KEY_DELETE_RECORD STR.DispAlert WARNING / CONFIRM |
| 292 | ALERT | `USR_WARNING_C` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 293 | ALERT | `USR_CONFIRM` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | TMPLT.KEY_DELETE_RECORD STR.DispAlert WARNING / CONFIRM |
| 294 | ALERT | `USR_CONFIRM_B` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 295 | PARAMETER | `P_SHPG_AGNT_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 296 | PARAMETER | `P_CTRL_LAST_EXEC_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 297 | PARAMETER | `P_BANK_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 298 | PARAMETER | `P_BANK_BRNCH_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 299 | PARAMETER | `P_BRKR_PORT_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 300 | PARAMETER | `P_LIC_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 301 | PARAMETER | `P_BRKR_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 302 | PARAMETER | `P_CLASS_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 303 | PARAMETER | `P_JOB_ID` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 304 | PARAMETER | `P_CURRENT_ITEM` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 305 | PARAMETER | `P_GROUP_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 306 | PARAMETER | `P_USER_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 307 | PARAMETER | `P_PORT_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 308 | PARAMETER | `P_CURR_PORT_CD` | APP_ITEM | P_CURR_PORT_CD | - | - | MAPPED | f345 application item |
| 309 | PARAMETER | `P_MODULE_ID` | PAGE_ITEM | P1600_MODULE_ID | 1600 | - | MAPPED | FORMS_APX.GET_MODULE_ID |
| 310 | PARAMETER | `P_MODULE_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 311 | PARAMETER | `P_APPLICATION_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 312 | PARAMETER | `P_USER_ID` | APP_ITEM | SSO_APP_USER | - | - | MAPPED | f345 application item |
| 313 | PARAMETER | `P_WS_ID` | APP_ITEM | P_GLOBAL_V_WS_ID | - | - | MAPPED | f345 application item |
| 314 | PARAMETER | `P_USER_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 315 | PARAMETER | `CG$STARTUP_MODE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 316 | CANVAS | `EDI_MSG` | - | - | - | - | DROPPED | OLB frame canvas |
| 317 | CANVAS | `LSIDE` | - | - | - | - | DROPPED | OLB frame canvas |
| 318 | CANVAS | `TITLE` | - | - | - | - | DROPPED | OLB frame canvas |
| 319 | CANVAS | `TOOLBAR` | - | - | - | - | DROPPED | OLB frame canvas |
| 320 | CANVAS | `CG$PAGE_1` | PAGE | SPSS1600 | 1600 | - | MAPPED | regions BA_BUILDINGS, BA_WAREHOUSES |
| 321 | WINDOW | `CGSO$WINDOW_1` | PAGE | SPSS1600 | 1600 | - | MAPPED | one page |
| 322 | LIBRARY | `OFGTEL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 323 | LIBRARY | `OFGMES` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 324 | LIBRARY | `OFGHPL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 325 | LIBRARY | `CIC_AMSG` | MESSAGE | texts in SPSS1600 constants / Text Messages | - | - | MAPPED | Des$Form_errors.MSGGETTEXT -> CIC_AMSG mess_list (scripts/cic_amsg.py) |
| 326 | LIBRARY | `SEC_LIB` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 327 | LIBRARY | `CAPTION` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 328 | LIBRARY | `OFGBSL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 329 | LIBRARY | `CIC_LIB` | PACKAGE | FORMS_APX / ACTIVITY_DB | - | - | MAPPED | STR -> FORMS_APX, ACTIVITY -> ACTIVITY_DB, TMPLT.KEY_DELETE_RECORD -> page 0 DELETE, TMPLT -> FUNCS |
| 330 | LIBRARY | `D2KWUTIL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 331 | GLOBAL | `PORT_CD` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1600 | SPSS1600.PRE_QUERY | MAPPED | query key |
| 332 | GLOBAL | `BLDG_CD` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1600 | SPSS1600.PRE_QUERY | MAPPED | query key |
| 333 | GLOBAL | `EXEC_QUERY_NOW` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1600 | SPSS1600.PRE_QUERY | MAPPED | query key |
| 334 | GLOBAL | `IMPR_NBR` | - | - | - | - | DROPPED | return values of the LOV form LOV_IMPR -> Popup LOV |
| 335 | GLOBAL | `IMPR_NAME` | - | - | - | - | DROPPED | return values of the LOV form LOV_IMPR -> Popup LOV |
| 336 | GLOBAL | `SHIP_CD` | - | - | - | - | DROPPED | written by BLDG_NAME.WHEN-NEW-ITEM-INSTANCE, never read (copy of SPSS1100) |
| 337 | GLOBAL | `CG$HP_HFILE` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 338 | GLOBAL | `CG$HP_HPATH` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 339 | GLOBAL | `CG$QUERY_MODE` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 340 | GLOBAL | `EXIT` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 341 | GLOBAL | `G_TIME_OUT` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 342 | GLOBAL | `ITEM_NAME` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 343 | GLOBAL | `SYSTEM_OBJ` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 344 | GLOBAL | `TIMER` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 345 | GLOBAL | `V_INSERT` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 346 | GLOBAL | `V_UPDATE` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 347 | GLOBAL | `V_DELETE` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 348 | EXTERNAL | `block BA_BUILDINGS without WHERE clause` | PAGE | SPSS1600_SEARCH (every port) | 160001 | - | TODO | data scope to confirm (inventory 15 #1) |
| 349 | EXTERNAL | `LOV_IMPR port` | LOV | LOV_IMPR (P_CURR_PORT_CD) | 1600 | - | TODO | LOV form lists importers of every port; FK BW_IMP_FK needs the building's port (inventory 15 #2) |
