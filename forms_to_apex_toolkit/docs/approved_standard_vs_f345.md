# APPROVED_STANDARD.md vs f345 standard — comparison

Date: 2026-12-02. Compared: `APPROVED_STANDARD.md` (STD-1.0.60, 1,888 lines, Arabic) against
`docs/f345_reference_standard.md` + `CLAUDE.md` §2–§4d (the rules the SPSS generators follow).
Rule of precedence today: CLAUDE.md / f345 standard win; APPROVED_STANDARD.md is cited only by the IMPR generators.

Legend: **=** same rule · **≠** conflict (f345 wins) · **+** only in APPROVED (gap in the f345 doc)

---

## 1. Same rule in both (=)

| Topic | Both say |
|---|---|
| Business logic | Not changed; improvements only as suggestions |
| Native DML | Form `Automatic Row Processing`, IG `Save Interactive Grid Data`; no hand-written INSERT/UPDATE/DELETE |
| Master process names / order | `PRE-INSERT` 10 · `PRE-UPDATE` 20 · `PRE-DELETE` 30 · DML 40 · `POST-*` 50–70; IG `<BLOCK> PRE-INSERT` on `:APEX$ROW_STATUS` |
| `<BLOCK> MASTER KEYS` | FK columns of new detail rows set on the server from master items |
| `P0_PAGE_PK` | Empty = insert mode, filled = update / delete; `P0_PAGE_PK CHECK` clears an invalid key; set after insert |
| `SCREEN ENTRY RESET` | App process clears `P0_PAGE_PK` + page items except `P<page>_MODULE_ID`; page and its `01` page count as one screen |
| Search page | `<page>01`, `<FORM>_SEARCH`, modal 1800×800, `&SYS_ANAME.`, class `zf`; filter `:SEARCH IS NULL OR …` (all rows on open) |
| Page 0 toolbar | CREATE / SAVE / DELETE / CLEAR / SEARCH / FUNCS / BACK on page 0 only, *Text with Icon* + `t-Button--iconLeft`; BACK = `REDIRECT_APP` to 202214:101 (also in f345.sql) |
| Main page | Template *Zatca-Minimal_No_Navigation*, theme 42, style ZATCA Forms, RTL |
| Form region | Template *Interactive Report*, classes `zatca-forms cg-form cg-card` |
| Hero | `Blank with Attributes` + `cg-hero`, title `&P<page>_HERO_TITLE.` |
| Package shell | Owner `LIB_APX_USR`, package = form name, version block + `PKG_VERSION`, public synonym + grant, raise version on every change |
| Names ≤ 30 bytes | Shorten the block part first, full name in a comment |
| No `v('ITEM')` in packages | Items passed as parameters |
| Items to Submit | Every page item that a FOS action / region query / LOV reads is listed; app items are not |
| Item icons | Post Text `<span class="cg-ic fa fa-…">` by meaning of the field |
| Locked DB items | `readonly tabindex="-1"`, not APEX Read Only (session state protection / not submitted) — APPROVED §24 = CLAUDE 3b |
| IG toolbar | `SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET`, no Save button in the grid toolbar |
| Popup LOV columns | Every column defined, return column hidden, otherwise the popup shows nothing |
| Server calls from DAs | FOS *Execute PL/SQL Code*, error shown from `#SQLERRM#`, `APP_ERROR_HANDLER` strips `ORA-20xxx` |
| APEX 21.2 lock | No 22.1+ API (e.g. `apex.message.setDismissPreferences`) |
| Report screens | `P<page>_REPORT` flag item, page 0 `REPORT_PRINT` custom event, report = `<REPORT>_ARD` package |

## 2. Conflicts (≠ — the f345 / CLAUDE.md rule is the one in force)

| # | Topic | APPROVED_STANDARD.md | f345 standard / CLAUDE.md |
|---|---|---|---|
| 1 | Reference export / ID offset | `f202604.sql`, offset `63663726719803362397`, app 202604 | `apex/Reference/f345.sql`, offset `64111868204433090374` (target instance offsets per memory) |
| 2 | Parameter names | `I_<ITEM>` / `IO_<ITEM>`, `I_P0_PAGE_PK`, `I_P_CURR_PORT_CD` | No mode prefix: `P_X => :P<page>_X`, `P_PAGE_PK`, app items keep their name (2026-11-23) |
| 3 | Member names | Abbreviations `_WVI`, `_WLC`, `_PQ`, `_VAL`, `_WBP` … | Full words: `<ITEM>_WHEN_VALIDATE_ITEM`, `<ITEM>_VALIDATION`, `<BLOCK>_POST_QUERY` |
| 4 | Where IG trigger code lives | IG PRE/POST/validation code stays on the page (§3); later §19-ز moves it to the package | Always a one-line call into `<FORM>.<BLOCK>_<TRIGGER>` |
| 5 | Functions menu | Per-page Classic Report `FUNCS` (Badge List stacked, Inline Dialog 600×400, seq 990, inline CSS), later side list UI-FUN-012; **Media List forbidden**; `ADJ_FUNS` / `EXEC_FUNS` / `ENABLE_FUN` / `DISABLE_FUN` / `ENABLE_ALL_FUNS` in every package | One `FUNCS` drawer on **page 0** (Inline Dialog, Media List of the f345 list *Page Functions*, filter `SYSOBJ_ID = P<page>_MODULE_ID`); a form page never has its own `FUNCS` region |
| 6 | Module id | `:P<page>_MODULE_ID := :SYSOBJ_ID`; `GET_MODULE_ID` forbidden | `FORMS_APX.GET_MODULE_ID(P_MODULE_ID, FORM_NAME)` in process `PARAMETERS` |
| 7 | Before Header order | `P0_PAGE_PK CHECK` 1 → `PARAMETERS` 2 → `P0_PAGE_PK` 5 → `Initialize form` 10 → `PRE-FORM` → `WHEN-NEW-FORM-INSTANCE` → `POST-QUERY` … | CHECK 20 → PARAMETERS 40 → PARAMETERS ENTRY 50 → WHEN-NEW-FORM-INSTANCE 60 → P0_PAGE_PK 70 → Initialize form 80 → PRE-FORM 90 → HEADER TITLE 100 |
| 8 | Empty trigger processes | The 6 PRE/POST processes exist in every block even with no Forms code (`NULL;` + comment) | Not required; and no process with condition *Never* (`never_process.py`) |
| 9 | Detail region template | 2+ details in a Region Display Selector (`cg-rds`), IGs with *Interactive Report*; 1 detail = *Standard* | IG always *Standard* + `t-Region--noPadding` + `cg-card cg-grid`; tabs = *Tabs Container* with children in slot `SUB_REGIONS` |
| 10 | Item label template | *Optional - Above* for all | *Required - Above* / *Optional - Above* |
| 11 | Required check | `Value Required = Yes` on the item | Validation `<ITEM> REQUIRED` → `FORMS_APX.REQUIRED_VALIDATION` (server condition `<ITEM>_IS_REQUIRED` if dynamic) |
| 12 | Raising errors | `ERR(...)` / `RAISE_APPLICATION_ERROR(-20001, …)` per package, `Z_ERR` | `FORMS_APX.CHECK_ERROR` / `FORMS_APX.FORM_TRIGGER_FAILURE`; no own copy in the form package |
| 13 | Comments | Comments attribute empty or one business line; **forbidden**: trigger names, "source", original code, English | Every component: `Source: <FORM>.<BLOCK>.<ITEM>.<TRIGGER>`; `-- Original Forms code:` above each member |
| 14 | Dependent Popup LOV | `Cascading LOV Parent Item` | Popup LOV: *Items to Submit*, **never** cascade (cascade clears the item); Select List keeps cascade |
| 15 | LOV SQL | Query inline in the shared LOV / `p_lov` = the same query | *Function body returning SQL* calling `LOV_APX.<FUNCTION>` |
| 16 | JavaScript | Page-0 scripts `grid-status.js` (status pills, auto column width, Hijri picker fix), success-message auto-hide, `apx_ask_init.js`; big screens: JSON `P<page>_UI` state applied by JS, `Z_LOAD_ITEMS` with `v()` | Declarative first; no client UI-state engine, no JSON of item properties, *Execute JavaScript* ≤ 3 lines; only page-0 additions are `NUMBER ONLY` + `FUNCS` |
| 17 | Confirm questions | Shared `APX_ASK` package (`ASK`, `E_ASK`, savepoint + rerun) and `ASK_DLG` 3-button dialog; `apex.message.confirm` not used (later UI-ASK-001 moves the question out of the package) | Native *Confirm* action (Text Message); one-line `apex.message.confirm` when the text comes from the server |
| 18 | Hide Create/Delete | Hidden `P<page>_NO_INSERT` / `P<page>_NO_DELETE` checked by page-0 button conditions | Not in f345 page 0 (`f345.sql` has no `_NO_INSERT`) — needs a page-0 change before it can be used |
| 19 | Package layout | Master first, then IG POST-QUERY functions in block order | Fixed 7 sections: version → helpers → form level → each block (query, record, items, DML, buttons) → program units → private helpers → UI comments |
| 20 | Enable / Disable | Switch locked by DA adding `cg-sw-ro`; regions not Read Only | Never Disable/Enable: lock = `apex_disabled` + `tabindex -1` (`lock_items.py`) — compatible in spirit, different mechanism |
| 21 | IG sorting | `ORDER BY` mentioned as breaking Region Source save, no general rule | No `ORDER BY` in any IG query; ORDER BY → column sorting; search pages not sorted |

## 3. Only in APPROVED_STANDARD.md (+) — one by one, for a later decision

Status = what the SPSS generators / scripts do today (grep of `scripts/gen_apex_spss*.py`, 2026-12-02).
Decision column left empty on purpose.

| # | Rule (APPROVED §) | What it says | Status today | Decision |
|---|---|---|---|---|
| 1 | Relations from the XML (§7) | Detail grid WHERE = the `<Relation JoinCondition>` with master columns replaced by master page items; master grid → detail grid by *Master Region* + *Master Column* (no bind WHERE); never `ROWID = :P0_PAGE_PK` subquery; package code on detail rows uses the same join columns | Bind WHERE on master items used; *Master Region* never used (no IG→IG screen yet); some grids filter by `P0_PAGE_PK` (SPSS3120) | |
| 2 | Grid key and save target (§7) | Hidden `ROWID` first column = IG primary key; table PK columns stay normal columns; save process *Target Type = Table/View* (Region Source fails with "Set column attribute Query Only"); query = table columns only, computed values as *SQL Expression* columns (else ORA-01733) | ROWID key: done (25 generators). Save target: SPSS2130 uses *PL/SQL Code* target, not Table/View | |
| 3 | Generated numbers (§1, §7) | MAX+1 / sequence only in PRE-INSERT (form: OUT parameter; grid: own process `<REGION> <COLUMN>` before the save, condition `ROW_STATUS IN ('C','U')`); such a column Read Only on `:REQUEST is null`, never *Always* (else ORA-01400); not Required | Read-only conditions used (25); the `<REGION> <COLUMN>` process pattern not checked | |
| 4 | Export order of grid columns (§7) | `create_region_column` right after its IG region (no region in between); one `create_ig_report_column` per column incl. `APEX$ROW_ACTION` / `APEX$ROW_SELECTOR`, else ORA-01403 in `WWV_FLOW_INTERACTIVE_GRID` | Done (report columns in 25, row action in 13 editable-grid generators); not written in the f345 doc | |
| 5 | Switch in 21.2 (§9) | Only for yes/no; attributes `01=CUSTOM, 02 on value, 03 on label, 04 off value, 05 off label` (22.1 order sends the label → ORA-01722); no APEX Read Only on a Switch; two-value list that may be NULL stays a Popup LOV; named values stay a list | No SPSS screen uses a Switch yet | |
| 6 | LOV forms (§10, §10-أ) | `CALL_FORM('LOV_x')` → shared LOV built from the LOV form XML (same WHERE, columns, titles); extra values the LOV returns (`:GLOBAL`) → LOV columns + *Additional Outputs* from the chosen row (no second lookup); duplicate return value → composite key `<no>-<ISN>`; sort newest first by a hidden numeric column; never invent a query when the LOV form is missing | Followed: Additional Outputs in 21 generators, LOV forms in `forms/COMMON/lov_forms` | |
| 7 | Soft delete (§2) | Grid `ON-DELETE` doing `UPDATE … SOFT_DLTD_DT` → process `<REGION> ON-DELETE` (row status D) and save only `C,U`; master `KEY-DELREC` marking the row → process switches request to `SAVE`, second `Process form - DELETE`, message «تم الحذف بنجاح» | `ON-DELETE` handled in 2 generators | |
| 8 | POST-QUERY / POST-CHANGE (§5, §6) | Master POST-QUERY = process after *Initialize form* when `P0_PAGE_PK` is set; grid POST-QUERY = package function called in a SQL Expression column; items it fills are Query Only; POST-CHANGE that computes a **saved** value moves to PRE-UPDATE comparing with the stored row | Pattern in use; not written in the f345 doc | |
| 9 | `ORA-01403` (§19) | Every `SELECT … INTO` without a Forms handler gets `WHEN NO_DATA_FOUND` with an Arabic message and stops (as Forms stops the trigger); a script must find zero uncovered selects; null checks of the form moved before the select | Handlers written by hand (e.g. 6 in SPSS2130 body); no check script | |
| 10 | PL/SQL vs SQL (§19, LL-122/123) | No `DECODE`, `NVL2`, aggregates or scalar subqueries inside PL/SQL expressions (`PLS-00204` / `PLS-00103`); `EXISTS` via `COUNT(*) … ROWNUM = 1`; all body declarations before the first subprogram | Only `boolean_in_sql` / `unknown_exceptions` are checked | |
| 11 | Forms library replacements (§19-أ, §19-ج) | `FORMS_DDL('COMMIT')` → `COMMIT`, DML in `FORMS_DDL` → plain SQL, DDL dropped; `CGTE$…` dropped (`RAISE`); `CGDV$REF_CODES.SOFT_VAL` → package check; `WIN_API_UTILITY`, `SET_CONTEXT_VALUE` dropped; `STR.STRFORMAT(x)` → `x`; missing DB function → dynamic-call stub | Partly through `FORMS_APX`; table not written anywhere current | |
| 12 | Hijri / Gregorian dates (§27) | Mask with `MI` = Hijri → Text Field, `hijri-date-default` in `p_tag_css_classes` (input, not wrapper), mask `YYYY-MM-MI`, validation `VALID_HIJ_DATE`; mask with `DD` = Gregorian → `NATIVE_DATE_PICKER_JET` `DD-MM-YYYY`; empty mask → property class `CGSO$HDATE*` / `CGSO$DATE*`; `HIJDATE` → `HIJDATE_DB` | Followed (hijri class in 25, date picker in 18); validation goes through `FORMS_APX` Hijri helpers | |
| 13 | 4000-byte limit (§21, appendix) | Non-CLOB export parameters (`p_list_query`, Exists conditions, `p_lov`, JS, validations) < 4000 bytes (Arabic = 2 bytes/char) else ORA-01461; generator rejects > 3800 bytes; fix by moving logic to the package | Byte checks present in the generators; not written in the f345 doc | |
| 14 | Search page details (§16) | `Warn on Unsaved Changes = N`; pagination *Page* (`SET`), not scroll; row link sets `P0_PAGE_PK = #PK#`, clears the main page, `target="_top"`; no JavaScript redirect | Done in all 25 | |
| 15 | Messages, loader, internet (§18, §23, §25) | «تم الحفظ بنجاح» / «تم الحذف بنجاح» on the DML processes; no loader / spinner; nothing loaded from a CDN or `http(s)://`; images and fonts as Static Application Files | Save message in 24 generators, delete message in none; loader and fonts handled by the f345 theme | |
| 16 | Current port (§3) | Any `WHERE … PORT_CD` uses `:P_CURR_PORT_CD` (package: parameter); the screen's `PORT_CD` item only shows and saves it | Followed (25) | |
| 17 | Trigger coverage (§1) | Every Forms trigger with code is listed in the delivery summary: where it went (process / DA / validation / package) or why it was dropped | No script; done in analysis files by hand | |
| 18 | Report screens and ARD (§13-ب, §13-ج) | `CHECK_VAL` / `PRINT_CHECK_VAL` repeat required and item validations; `PRINT_<FORM>` builds the RDF URL through `SC_PORT_SETTINGS_PKG.GET_SC_PORT_REPORT_URL` with the system number asked per report; `ARD_<REPORT>` returns HTML (`@page`, repeated header, «صفحة X من Y») | Followed by `gen_ard_spss_reports.py` and the report memory note; not in the f345 doc | |
| 19 | Real export signatures (appendix) | `create_page_validation` uses `p_tabular_form_region_id`, `p_exec_cond_for_each_row` 'Y'/'N', `p_associated_item` number; Classic Report via `create_report_region`; `p_begin_on_new_line` text; never guess a newer signature | Generators follow f345 / f202604; not written | |
| 20 | DCLN2210 lessons (§28) | Screen-specific: field widths (2/4/12), «code - name» single field, functions side list, `FUNIN` function dialogs, row buttons, compile each unit alone, synonym script DROP before CREATE, Select List `attribute_01` must be NONE/SUBMIT (ORA-06592) | Mostly superseded by the page-0 drawer; only the last items are general | |

## 4. Summary

- About 25 rules are the same; the core screen model (page 0 toolbar, `P0_PAGE_PK`, search `01`, package per form, native DML) is shared.
- 21 conflicts, in naming (`I_/IO_`, abbreviations), the functions menu, process order, comments, LOV technique and the amount of JavaScript. In each case the f345 / CLAUDE.md rule is the one the SPSS generators enforce.
- About 20 technical rules exist only in APPROVED_STANDARD.md. They are candidates to copy into `docs/f345_reference_standard.md` (or a `docs/conversion_rules.md`) so that the file in force is complete and APPROVED_STANDARD.md can be marked "legacy, IMPR only".
