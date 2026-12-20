# CLAUDE.md — Oracle Forms 12c → Oracle APEX 21.2 Migration Project

> Claude Code reads this file automatically when a session starts in this repository.
> Every rule here is **mandatory** unless a prompt explicitly overrides it for a single task.

---

## 1. Project Context

| Item | Value |
|---|---|
| Source technology | Oracle Forms **12c** (12.2.1.x) — `.fmb`, `.pll`, `.olb`, `.mmb` |
| Source format Claude works with | XML produced by `frmf2xml` (`<form>_fmb.xml`), text libraries (`.pld`) |
| Target technology | Oracle APEX **21.2** (release 21.2.x) |
| Database | Oracle Database **12.1.0.2** (exactly). Standard Oracle SQL and PL/SQL only — see §2a |
| Structure | **Forms-mirror** standard — see §4a and `docs/apex_structure_standard.md` |
| Reference application | **f345** — `apex/Reference/f345.sql`. Its templates and naming are mandatory — see §4b and `docs/f345_reference_standard.md` |
| Goal | Re-implement each Form as an APEX page set, moving all business logic into PL/SQL packages in the database |

Claude Code **cannot open `.fmb` files**. Always work from the XML exported by
`scripts/convert_forms_to_xml.sh` (folder `output/xml/`).

---

## 2. Target Version Lock — APEX 21.2 ONLY

Generate only features that exist in APEX 21.2. **Never** use or suggest:

| Do NOT use (introduced later) | Version | Use instead in 21.2 |
|---|---|---|
| `wwv_flow_imp` / `wwv_flow_imp_page` export API | 22.1+ | `wwv_flow_api` |
| Task Definitions / Approvals component, `APEX_APPROVAL` | 22.1 | Custom status table + PL/SQL package |
| "Invoke API" page process type | 22.2 | "Execute Code" (PL/SQL) process calling the package |
| Smart Filters region | 22.2 | Faceted Search (19.2+) or Interactive Report |
| Template Components | 23.1 | Classic Report with custom template / Cards region |
| Workflow component, `APEX_WORKFLOW` | 23.2 | Scheduler jobs + PL/SQL state machine |
| Combobox item type | 23.2 | Popup LOV (multi-select) / Select List |
| AI services, `APEX_AI`, vector search | 24.1+ | Not applicable |
| `apex_page.get_url` extensions / features documented only after 21.2 | — | Check 21.2 API reference before use |

If you are unsure whether a feature exists in 21.2, say so explicitly and propose a
21.2-safe alternative. Export headers must declare
`p_version_yyyy_mm_dd => '2021.10.15'` and `p_release => '21.2.x'`.

---

## 2a. Database Version Lock — Oracle 12.1.0.2 ONLY

All SQL and PL/SQL must compile on **12.1.0.2**. Never use:

| Do NOT use | Introduced | Use instead on 12.1.0.2 |
|---|---|---|
| Identifiers longer than **30 bytes** (tables, columns, packages, procedures, variables, constraints, indexes) | 12.2 | Abbreviate; keep ≤ 30 — check every generated name |
| `LISTAGG ... ON OVERFLOW TRUNCATE` | 12.2 | Plain `LISTAGG` (watch 4000-byte limit) or `XMLAGG` |
| `CAST(... DEFAULT ... ON CONVERSION ERROR)`, `VALIDATE_CONVERSION` | 12.2 | PL/SQL function with exception handler |
| `JSON_OBJECT`, `JSON_ARRAY`, `JSON_OBJECTAGG`, `JSON_ARRAYAGG` (SQL) | 12.2 | `APEX_JSON` package |
| `JSON_OBJECT_T`, `JSON_ARRAY_T`, `JSON_ELEMENT_T` (PL/SQL) | 12.2 | `APEX_JSON` |
| Qualified expressions `t_rec(a => 1, b => 2)` for records / assoc. arrays | 18c | Assign fields one by one |
| Private temporary tables (`ORA$PTT_`), polymorphic table functions | 18c | Global temporary tables / APEX collections |
| SQL macros, `JSON_MERGEPATCH`, `TO_UTC_TIMESTAMP_TZ`, `CHECKSUM` aggregate, `BOOLEAN` in SQL | 18c–23ai | Classic SQL / PL/SQL equivalents |
| A BOOLEAN parameter / variable / record field or a function `RETURN BOOLEAN` inside a SQL statement (`CASE WHEN p_export THEN`, `WHERE v_ok`) – ORA-00920 at compile | 23ai | A NUMBER local before the SQL: `v_export_flag NUMBER := CASE WHEN p_export THEN 1 ELSE 0 END;` then `CASE WHEN v_export_flag = 1`. Check: `parameter_names.boolean_in_sql` in every generator (user request 2026-11-30) |
| An exception that does not exist (`INVALID_ROWID`) in a handler – PLS-00201 | – | The predefined name (`SYS_INVALID_ROWID` = ORA-01410 of `CHARTOROWID`) or a declared `e_<name> EXCEPTION` + `PRAGMA EXCEPTION_INIT`. Check: `parameter_names.unknown_exceptions` |
| `APPROX_PERCENTILE`, `APPROX_*_DETAIL` | 12.2 | Exact functions |

Allowed on 12.1.0.2 (use freely): identity columns, `DEFAULT seq.NEXTVAL`, `DEFAULT ON NULL`,
`FETCH FIRST n ROWS`, `WITH FUNCTION` in SQL, `CROSS/OUTER APPLY`, `LATERAL`,
`JSON_VALUE/JSON_QUERY/JSON_TABLE/IS JSON`, `PRAGMA UDF`, `ACCESSIBLE BY`, `STANDARD_HASH`.

APEX 21.2 supports DB 12.1.0.2 (minimum version). Newer APEX releases (23.1+) need a newer
database — keep this in mind before suggesting an APEX upgrade.

---

## 3. Output Format Rules

1. **SQL / PL/SQL** — plain `.sql` files runnable in SQL*Plus / SQLcl.
   - Start with a header comment (purpose, form, author `Claude Code`, date, version).
   - Use `SET DEFINE OFF` unless substitution variables are intentionally used.
   - Terminate every PL/SQL unit with `/` on its own line.
   - End DDL scripts with `SHOW ERRORS` for each compiled unit.
2. **PL/SQL packages** — always two files: `<pkg>_spec.sql` and `<pkg>_body.sql`, built from
   `plsql_templates/pkg_template_spec.sql` / `_body.sql`:
   - Owner **`LIB_APX_USR`**: `CREATE OR REPLACE PACKAGE LIB_APX_USR.<FORM> AS` /
     `CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.<FORM>`.
   - The spec starts with the version block: `V_PKG_VERSION`, `V_PKG_VERSION_QC`, `V_PKG_VERSION_DEV`
     (`'VERSION NO. IS:' || '001'`), `FUNCTION PKG_VERSION RETURN VARCHAR2`, `V_PACKAGE_NAME`,
     `V_LAST_MODIFY_DT` (`DD-MM-YYYY`), `V_MODIFIED_BY` and `V_INFO`. The body ends with
     `PKG_VERSION` returning `V_INFO`. Raise the version and the date on every change.
   - The spec file ends with `CREATE OR REPLACE PUBLIC SYNONYM <FORM> FOR LIB_APX_USR.<FORM>;` and
     `GRANT EXECUTE ON LIB_APX_USR.<FORM> TO` `LIB_USR`, `SECURITY_DEFAULT`, `SECURITY_PROD` and
     `CUSTOMS` (the APEX parsing schema needs a direct grant, not one through a role).
   - `LIB_APX_USR` needs direct grants on every table and package the code uses (definer rights).
3. **APEX exports** — `f<appid>_<formname>.sql` built with `wwv_flow_api` calls: a **component
   export** into the application built from f345, wrapped in `wwv_flow_api.component_begin` /
   `component_end`, using f345's ID offset and template IDs (§4b). Mark as `-- REVIEW BEFORE IMPORT`.
4. **Analysis & design** — Markdown (`.md`) only. Never leave analysis only in the chat.
5. **Schema changes** — paired scripts: `NNN_<desc>.sql` and `NNN_<desc>_rollback.sql`.
6. Use UTF-8, Unix line endings, 4-space indentation in PL/SQL, UPPERCASE SQL keywords.

---

## 4. Naming Conventions

| Object | Pattern | Example |
|---|---|---|
| Package per form | `<FORM>` — upper-case form name, no prefix (f345) | `AGR1100` |
| Shared/library package | `LIB_<library_name>` | `LIB_COMMON` |
| Standalone procedure | `<VERB>_<OBJECT>` in full words, no prefix | `RECALCULATE_TOTALS` |
| Standalone function | `GET_<OBJECT>` / `<VERB>_<OBJECT>` in full words, no prefix | `GET_DISCOUNT` |
| Local variables | `v_<name>` | `v_customer_id` |
| Parameters of members called from APEX | bind name without `:` and **without** an `I_` / `IO_` / `O_` prefix (the mode is IN / IN OUT / OUT). A page item `P<page>_X` is passed as `P_X` (`P_AGRMNT_NO => :P11100_AGRMNT_NO`); the page item of a Forms parameter `P<page>_P_X` as `P_X` too (no doubled `P_P_`; if the same member also receives the application item `P_X`, that parameter is `APP_P_X`); `P0_PAGE_PK` as `P_PAGE_PK`; application items and IG columns keep their name. Inside SQL a parameter is qualified with its member name (`PRE_DELETE.P_AGRMNT_NO`), because an unqualified name that matches a column resolves to the column. Rule and checks: `scripts/parameter_names.py`. (Project rule of 2026-11-23; f345's AGR1100 still used `I_` / `IO_`.) | `P_AGRMNT_NO`, `MEMBER_ISN`, `SSO_APP_USER`, `P_PAGE_PK` |
| Parameters of internal-only members | `p_<name>` | `p_order_id` |
| Constants | `c_<name>` | `c_status_open` |
| Global (package) variables | `g_<name>` | `g_user_name` |
| Cursors | `cur_<name>` | `cur_order_lines` |
| Records / types | `t_<name>` / `tt_<name>` (collection) | `t_customer_rec` |
| Exceptions | `e_<name>` | `e_credit_limit` |
| Views for APEX | `<FORM>_<BLOCK>_VIEW` | `ORDERS_LINES_VIEW` |
| APEX page items | `P<page>_<FORMS_ITEM_NAME>` (see §4a) | `P120_CUSTOMER_ID` |
| APEX application items | Reuse the f345 item if one exists (`SSO_APP_USER`, `P_CURR_PORT_CD`, …); otherwise `:GLOBAL.X` → `G_X`, cross-page `:PARAMETER.X` → `P_X` (f345 convention). No `AI_` prefix | `G_LAST_PAGE`, `P_AGRMNT_NO` |
| APEX LOVs (shared) | `LOV_<NAME>` | `LOV_COUNTRIES` |
| APEX collections | `COLLECTION_<RECORD_GROUP>` | `COLLECTION_RG_PRICES` |
| Migration scripts | `NNN_<description>.sql` | `001_add_audit_columns.sql` |

Form name = the `.fmb` file name in lower case without extension.
All database identifiers ≤ 30 bytes (DB 12.1.0.2).

**Never abbreviate** object, package, procedure, function, type or APEX component names: write the
full words (`IMPORTERS_PRE_INSERT`, `BUS_ID_WHEN_VALIDATE_ITEM`, `CHECK_ERROR`, `<ITEM>_VALIDATION`,
full block names). This also replaces the abbreviated names of the f345 reference app (`CHK`, `_VAL`).
Only a name that would exceed 30 bytes is shortened: drop `WHEN_` first, then shorten the block part,
and keep the full name in the comment. Original Forms names (program units, items, columns, Forms
trigger names such as `KEY-DELREC`) stay exactly as in Forms; standard acronyms (`UI`, `DML`, `LOV`,
`JSON`, `AJAX`, `APEX`) are allowed. Variable prefixes (`v_`, `p_`, `c_`, `g_`) are not affected.

---

## 4a. Forms-Mirror Structure (MANDATORY)

Goal: a Forms developer must find every Forms object in APEX **by its original name**.
Full rules: `docs/apex_structure_standard.md`. Summary:

| Forms | APEX 21.2 — named / organised as |
|---|---|
| Forms application (main `.mmb`) | One APEX application; Navigation Menu mirrors the menu tree and labels |
| Form module `ORDERS.fmb` | Main page ID from `MIG_FORM_REGISTRY`, name and alias `ORDERS`; search modal page `<main page>01`, name `ORDERS_SEARCH`, alias `ORDERS-SEARCH`; Page Group = Forms subsystem |
| Block `ORDERS` | Region with Static ID `ORDERS`, title = block/canvas title (Arabic), same display order |
| Item `ORDERS.CUSTOMER_ID` | Page item `P<page>_CUSTOMER_ID` (IG column `CUSTOMER_ID`) — keep the Forms item name |
| Duplicate item names across blocks | `P<page>_<BLOCK>_<ITEM>` |
| Trigger `ORDERS.CUSTOMER_ID` WHEN-VALIDATE-ITEM | Dynamic Action `CUSTOMER_ID WHEN-VALIDATE-ITEM` (FOS plug-in: `FORMS_APX.CHECK_ERROR(ORDERS.CUSTOMER_ID_VALIDATION(...))`) + validation `CUSTOMER_ID VALIDATION` (`return ORDERS.CUSTOMER_ID_VALIDATION(...)`) |
| Trigger PRE-INSERT on the master block | Process `PRE-INSERT` calling `ORDERS.PRE_INSERT(...)` |
| Trigger PRE-INSERT on detail block `ORDER_LINES` | Process `ORDER_LINES PRE-INSERT` calling `ORDERS.LINES_PRE_INSERT(...)` |
| UI trigger (WHEN-LIST-CHANGED…) | Dynamic Action `ORDER_TYPE WHEN-LIST-CHANGED` (detail block: `<BLOCK> <ITEM> <TRIGGER>`) |
| Program unit `CALC_TOTAL` | `<FORM>.CALC_TOTAL` (same name) |
| LOV `LOV_CUSTOMERS` / record group `RG_X` | Shared LOV `LOV_CUSTOMERS` / collection `COLLECTION_RG_X` |
| Alert `AL_CONFIRM_DEL` | Text Message `AL_CONFIRM_DEL` (Shared Components) |
| `:GLOBAL.X` / `:PARAMETER.X` | Application Item `G_X` (reuse f345's if it exists) / page item `P<page>_P_X` (+ app item `P_X` when passed between pages) |
| Menu role `CLERK` | Application privileges (no Authorization Scheme generated, §8) |

Rules:
1. Every APEX component's **Comments** attribute = `Source: <FORM>.<BLOCK>.<ITEM>.<TRIGGER>`.
2. Package member names (full words, see §4): master-block trigger `PRE_INSERT`, detail block
   `<BLOCK>_PRE_INSERT`, validation function `<ITEM>_VALIDATION` (returns error text), side-effect
   procedure `<ITEM>_WHEN_VALIDATE_ITEM`; all ≤ 30 bytes. Details: `docs/f345_reference_standard.md` §5.
3. Use `FORMS_APX` (Forms-like server built-ins: `message`, `FORM_TRIGGER_FAILURE`, `alert`, `get_global`, …)
   so converted code reads like the original trigger code. **Common helpers live only in `FORMS_APX`**
   (version 004, user decision 2026-11-24; 005 2026-11-30: constraint messages `<constraint>_<ORA code>` first; 006 2026-12-03:
   `REPORT_NUMBER(P_MODULE_ID)` = `G_SYSTEM_OBJ || '-' || SEQ_NO`, the report number of every report form; 007 2026-12-03:
   `MODULE_PARAMETER(P_NAME, P_MODULE_ID, P_CURR_PORT_CD, P_DEFAULT)`, the one `SC_PORT_SETTING` lookup: user port row, else 99): `CHECK_ERROR`, `REQUIRED_VALIDATION`, `GET_MODULE_ID(P_MODULE_ID,
   FORM_NAME)`, `HEADER_TITLE(P_MODULE_ID, P_HERO_TITLE, DEFAULT_TITLE)`, `ROWID_FROM_URL`, `HIJRI_DATE_FORMAT`,
   `HIJRI_TEXT_TO_DATE`, `HIJRI_TEXT`, `HIJRI_DATE_ERROR`, `CUR_HIJ_DATE`, `ARABIC_MESSAGE`,
   `DISPLAY_ARABIC_ERROR` / `_INFO`, `CG_MESSAGE`. A form package never defines its own copy (or a one-line alias
   of a `FORMS_APX` built-in); it calls `FORMS_APX.<NAME>`, and pages call them directly
   (`FORMS_APX.CHECK_ERROR(<FORM>.<ITEM>_VALIDATION(...))`). Form-specific helpers (key check, activity log)
   stay in the form package. Check: `scripts/forms_apx_helpers.py` (`leftovers`, `unknown_calls`).
4. Register every form and every mapped object in `MIG_FORM_REGISTRY` / `MIG_OBJECT_MAP`
   (`scripts/create_migration_registry.sql`) — produce the INSERT script per form.
5. Standard buttons come from the **page 0 toolbar** of f345 (`CREATE` · `SAVE` · `DELETE` ·
   `SEARCH` · `CLEAR` · `FUNCS` / `REPORT_SHOW` · `REPORT_PRINT` · `BACK`). Form pages do **not**
   define their own copies; they keep the current record key in `P0_PAGE_PK` and handle the
   requests `CREATE`, `SAVE` and `DELETE`. The functions menu is also on page 0: one region `FUNCS`
   shown as a side drawer for all pages (`scripts/functions_drawer.py`, added by `build_full_app.py`);
   a form page never has its own `FUNCS` region.
   The drawer lists the functions of the current module only: `build_full_app.py` adds to the f345 list *Page Functions*
   the filter `SCREN.SYSOBJ_ID = P<page>_MODULE_ID` (when the item has a value), as Forms TMPLT loads the functions of
   `:PARAMETER.P_MODULE_ID`. A form opened from several menu entries has one screen row per entry, and without the filter
   each function was shown once per screen (user report 2026-11-30).
   The current form version is on every page too (user request 2026-12-03, `scripts/form_version.py`, added by
   `build_full_app.py`): the Forms version `:GLOBAL.current_ver` read from the XML (last live assignment of PRE-FORM, then
   WHEN-NEW-FORM-INSTANCE, also through a program unit they call such as `set_version;` (2026-12-10); none = 1, as WHEN-WINDOW-ACTIVATED; `OVERRIDES` for values the user gives, SPSS2120 = 6).
   The application process `FORM VERSION` (Before Header, CASE on the page ids of each form) sets the application item
   `FORM_VERSION` = `<FORM> · <version>`; the page 0 region `FORM VERSION` shows it, moved into the hero row
   `.cg-hero-row` by the page 0 DA `FORM VERSION PLACE`. Not the package version. A new version = rebuild the full app.
   The footer of every page shows the date of its last change, "آخر تحديث للصفحة DD-MM-YYYY HH24:MI" (user request
   2026-12-03, `scripts/page_updated.py`, added by `build_full_app.py`): each build hashes every page export and keeps
   hash + date in `registry/page_updates.json` (commit it); a changed page gets the build time, so after an import the
   footer proves the page is the new one. Application item `PAGE_LAST_UPDATE`, process `PAGE LAST UPDATE`, page 0
   region in `REGION_POSITION_05`. Never edit the dates by hand. Modal pages (search pages `<page>01`, dialogs, LOV
   lists) have no hero and no footer: the page 0 region `DIALOG PAGE INFO` shows version + date in the dialog footer
   (`REGION_POSITION_03`), and the hero badge is not shown there.
   The f345 application process `SCREEN ENTRY RESET` (clears `P0_PAGE_PK` and the page items on entering a screen from
   another one) **skips dialog pages** (user report 2026-12-03, SPSS3120 `P0_PAGE_PK` null after a function's list
   dialog): a dialog keeps the caller's record, its own URL parameters and `G_LAST_PAGE`; patched by `build_full_app.py`
   (`scripts/screen_entry_reset.py`). A dialog URL clears the dialog's cache itself (`p_clear_cache => <dialog page>`).
   The dialog test is a fixed list `:APP_PAGE_ID in (...)` of the modal pages (`fill_dialog_pages`), and the page 0
   FUNCS / REPORT_PRINT buttons and FUNCS region test a fixed list of report pages (`report_toolbar.fill_report_pages`):
   no APEX view query on every page render (review 2026-12-20).
   Header and browser title of every form page are **central in one application process `MODULE NAME`** (user requests
   2026-12-03, `scripts/module_name.py`, added by `build_full_app.py`): the header is the Forms `:PARAMETER.P_MODULE_NAME`
   in the global page 0 item `P0_MODULE_NAME` (hero `&P0_MODULE_NAME!HTML.`), so a form opened from several menu entries
   shows the entry its link came from. Before Header, seq 4, form pages only (not dialogs): the menu application passes `SYSOBJ_ID`, the key
   of `SC_SYSTEM_OBJECTS` (user 2026-12-03); when it is a module of this form it becomes `P<page>_MODULE_ID` (used once,
   cleared, so a later in-app link wins); a page that comes back without its module (the search page row link
   clears the page cache, `P<page>_MODULE_ID` too; user report 2026-12-03, SPSS2110 title changed) gets the screen's
   module back from the application item `P_MODULE_ID` (Forms `:PARAMETER.P_MODULE_ID`, set on every form page); name = `SYS_ANAME` of that module, else of `P<page>_MODULE_ID` (in-app link /
   drawer / function call), else of the form's first module, else the form name. It sets `P0_MODULE_NAME`, `SYS_ANAME`, `P<page>_HERO_TITLE` (report title argument) and
   the application item `PAGE_TITLE` = name ` | الإصدار ` `FORM_VERSION`; every main form page has
   `p_step_title=>'&PAGE_TITLE.'`, so **the title format is changed in that process only**. The page process
   `HEADER TITLE` is removed by the build (all forms are in `SC_SYSTEM_OBJECTS`, export `plsql/Shared/SC_SYSTEM_OBJECTS.md`;
   SPSS2410 has no row of its own and is named by the module its caller passes). Generators keep writing
   `&P<page>_HERO_TITLE.`, the `HEADER TITLE` process and `'&SYS_ANAME.'`; the build rewrites them and refuses leftovers.
   The **module parameters** are set by the next application process `MODULE PARAMETERS` (Before Header, seq 5, split
   from `MODULE NAME` by user request 2026-12-14; it reads the module from `P_MODULE_ID` and the menu-link flag from the
   application item `MODULE_FROM_MENU`, set by `MODULE NAME`, used once). That process passes the **module parameters** (user 2026-12-03, as SPSS2110 TMPLT `EXECUTE_FUNCTION`:
   `for i in c_modudle_parameter(MID) loop ADD_PARAMETER(i.VAR_NAME, i.VAR_VALUE)`): one form opened from several menu
   entries gets the `SC_PORT_SETTING` rows of the entry (`plsql/Shared/SC_PORT_SETTING.md`; SPSS2110 `P_MFST_TYPE` /
   `P_TRNFRD_MFST`, SPSS2120 `P_MOSAFANEH`, SPSS2210 `P_VYG_OPRTN`). Every `VAR_NAME` of any module of the form is set in
   the application item of that name (else page item `P<page>_<VAR_NAME>`) = the value of the current module (row of
   `P_CURR_PORT_CD`, else `PORT_CD` 99), NULL when the module has none; when the module is not known (only the form's
   first module) all are NULL (Forms Initial Value, the packages `NVL` to it). So a menu link only sends `SYSOBJ_ID`;
   a converted page reads its parameters from the application items `P_X` (never the URL), and a new parameter needs
   only the application item. Source of the whole parameter list: the Forms menu `forms/SC/button_last_fmb.xml`
   (`CALL_RUN_FORM` / `CALL_RUN_REPORT`): user parameters + `P_MODULE_ID` / `P_MODULE_NAME` (= `SYS_ANAME`) + the module's
   `SC_PORT_SETTING` rows. The same process sets `G_SYSTEM_OBJ` (`:GLOBAL.SYSTEM_OBJ`, the system button of
   `CALL_MENUES` = the `SYS_TYPE 2` ancestor of the menu link's module, e.g. 18) used in report numbers
   `P_SYS_ID || '-' || P_REP_NO`. The **user parameters** of the Forms login (`USER_LOGIN.USER_TERMINALS`, SC_USERS →
   `P_JOB_ID`, `P_SHPG_AGNT_NBR`, `P_BRKR_NBR` = `LIC_NBR`, `P_BRKR_PORT_CD`, `P_LIC_TYPE`, `P_BANK_CD`, `P_BANK_BRNCH_CD`,
   `P_USER_ID`, `P_USER_NAME`, `P_USER_TYPE`, `P_CLASS_CD`) are set once by the After Login process `USER PARAMETERS`
   (seq 2, after f345 `After Auth`; `scripts/user_parameters.py`, added by `build_full_app.py`), each only when its
   application item exists.
   **The PL/SQL of these build-script application processes lives in one package per application** (user requests
   2026-12-20, `scripts/shared_package.py`, called by `build_full_app.py`): SPSS 203530 → `LIB_APX_USR.SPSS_APP`
   (`plsql/SPSS_APP/`), IMPR 202530 → `LIB_APX_USR.IMPR_APP` (`plsql/IMPR_APP/`), map `PACKAGES` in the script. `PAGE LAST UPDATE`,
   `FORM VERSION`, `DATE FORMATS`, `USER PARAMETERS`, `MODULE NAME`, `MODULE PARAMETERS` and `ADJ_FUNS` each keep only
   `<PKG>.<PROCEDURE>(...)` (`SET_PAGE_LAST_UPDATE` / `SET_FORM_VERSION`: a parameter may not have its procedure's
   name, PLS-00487); packages are `AUTHID CURRENT_USER`. Generated - never edit them by hand; the version rises
   when the code changes (previous under `rollback/<PKG>/`), compile before importing. Since 2026-12-20 (user request)
   the f345 processes `After Auth`, `SCREEN ENTRY RESET` and `SET_THEME_STYLE` are in the package too (`SELECT ... INTO
   :X` = IN OUT; non-ASCII literals as `UNISTR`); only the f345 authorizations stay inline. The version block is `CONSTANT` with static expressions only (no `CHR`): the package
   keeps no state, so the recompile after a build gives no ORA-04068 on pooled connections (`FORMAT` in the script).
6. Every Text Field, Number Field, Popup LOV and Textarea item has an icon as Post Text
   `<span class="cg-ic fa fa-<icon>" aria-hidden="true"></span>` chosen from its name (`scripts/item_icons.py`,
   the convention of the real 21.2 export f202604; f345 styles `.cg-ic`). The generators check it.
   **The icon follows the CIC_OLB subclass of the Forms item (user request 2026-12-15):** `build_full_app.py` rewrites it
   with `scripts/subclass_icons.py` (CGSO$HDATE fa-moon-o, DATE / GDATE fa-calendar, DATETIME fa-clock-o, NUMBER fa-hashtag,
   NUM_CD fa-barcode, CHAR_ARB fa-language, CHAR / CHAR_EN fa-font, *_MLINE fa-sticky-note-o, LOV / POP fa-list, COMBO
   fa-caret-square-o-down, EMAIL fa-at, PSW fa-key, CHAR_CNTNR_MRK fa-cube; suffixes _MD/_MR/_DO/_CT ignored); an item with
   no Forms item keeps the name icon.

---

## 4b. f345 Reference Application (MANDATORY for every APEX export)

`apex/Reference/f345.sql` is the target application's shell: theme 42 (style **ZATCA Forms**,
RTL, `ar-sa`), page 0 toolbar, login, plug-ins, application items and app processes.
Full rules with every template ID: **`docs/f345_reference_standard.md`**. Summary:

1. Generate component exports **into** this application. Never regenerate its shared components
   (theme, templates, page 0, plug-ins, existing application items).
2. Copy template IDs exactly from f345 (`wwv_flow_api.id(<n>)`), with the same
   `p_default_id_offset` as the installed target app (f345: `64111868204433090374`).
   No `__TEMPLATE_ID_*__` placeholders.
3. Main page: name/alias `<FORM>`, page template *Zatca-Minimal_No_Navigation*
   (`11622270914969205733`), `p_step_title=>'&SYS_ANAME.'`, CSS class `zf`, protection `C`.
   Search page `<main page>01`, modal 1800×800. Page 0 finds the search page by that number.
4. Regions: master block = Form region with template *Interactive Report*
   (`11621909206693869707`) and classes `zatca-forms cg-form cg-card`; detail blocks = IG with
   template *Standard* (`11621913486616869708`), `t-Region--noPadding`, `cg-card cg-grid`.
   Items: *Required - Above* / *Optional - Above* with `t-Form-fieldContainer--stretchInputs`.
5. Processes, validations and DAs use space-separated Forms trigger names (`PRE-INSERT`,
   `AGRMNT_MEMBERS PRE-UPDATE`, `CTRY_CD WHEN-VALIDATE-ITEM`, `CTRY_CD VALIDATION`), each a
   one-line call into `<FORM>`, following the process order in the standard doc §6.
6. If f345 and `docs/apex_structure_standard.md` disagree, f345 wins.

---

## 4c. Declarative APEX, readable PL/SQL (MANDATORY)

Full rules: `docs/f345_reference_standard.md` §9 and §10. Summary:

1. **Declarative first.** Item triggers become a validation plus a DA built from the FOS plug-in
   (*Execute PL/SQL Code*, Items to Submit / Return) and native actions (Enable/Disable, Show/Hide,
   Set Value, Set Focus, Confirm, Refresh). Read-only and required rules are APEX conditions that call
   BOOLEAN package functions (`<ITEM>_IS_READ_ONLY`, `<ITEM>_IS_REQUIRED`).
2. **Minimal JavaScript.** No JavaScript file per form, no AJAX-callback "engine", no client-side UI
   state. An *Execute JavaScript Code* action may have at most 3 lines; anything more needs a reason in
   the page spec and the user's approval. Number Field items get the CSS class `number_only`, and editable grid number columns (Text / Number Field
   on NUMBER data) get it as column CSS class. The handler is one DA `NUMBER ONLY` on **page 0** (Page Load,
   one-line *Execute JavaScript Code*, `scripts/number_only.py`): while typing or pasting only digits stay
   (Arabic-Indic digits become 0-9); user decisions 2026-11-24. It is the one addition to f345's page 0:
   `scripts/build_full_app.py` adds it to the full application file; form pages never have a copy (the
   generators check it); a component-only import needs it added to page 0 once by hand (import notes).
3. **Items to Submit (user rule 2026-11-25).** Every page item that a component reads or sets is in that
   component's *Items to Submit*: the region query (IG / report) → region *Page Items to Submit*; the LOV query of a
   Popup LOV / Select List item (also the `P_X_ITEM => 'P<page>_X'` names of its LOV_APX call) → item *Items to Submit*;
   the PL/SQL of a FOS action (IN and OUT binds) → FOS *Items to Submit*. Application items and `P0_` items are session
   state and are not listed. Every generator runs `scripts/items_to_submit.py` (`fix` before writing, `check` in the
   self-check).
3a. **Client-side conditions need a value (user rule 2026-11-26).** An item tested by an item-type client-side
   condition of a DA (Item = Value, Item != Value, in list ...; event `p_triggering_condition_type` or action
   `p_client_condition_type`) names that item (`p_condition_element_type` + `p_condition_element` = the triggering
   item / column, as real 20.2 / 21.2 exports do; without them the condition's Item is empty) and always has a Default value: while the item is empty the comparison never matches and a
   Change event does not fire, so the actions do not run. Y / N flag items default to `N`. `NULL` / `NOT_NULL` (the
   "only when entered" guard) and JavaScript expressions are exempt. Every generator runs `scripts/client_condition.py`
   (`fix` before writing, `check` in the self-check).
3b. **Search pages show every row on opening (user requests 2026-11-26).** The IG SQL of every `<FORM>_SEARCH` page
   (`<main page>01`) has no `:P<page>01_SEARCH IS NOT NULL` gate: the search text filter is optional
   (`AND (:P<page>01_SEARCH IS NULL OR INSTR(...) > 0)`), so the dialog opens with every row and a search narrows them.
   The page has the Before Header process `CLEAR SEARCH` (*Clear Session State*, `CLEAR_CACHE_CURRENT_PAGE`, as the
   f345 login page), because the search text keeps its session state and page 0 opens the dialog without clearing
   the cache. Every generator with a search page runs `scripts/search_page.py` (`fix` before writing, `check` in the
   self-check).
3c. **No ORDER BY in an Interactive Grid query (user request 2026-11-30).** APEX: "ORDER BY clause is not supported,
   use column sorting instead". The block ORDER BY becomes the column sorting of the grid's PRIMARY report
   (`create_ig_report_column` `p_sort_order` / `p_sort_direction` / `p_sort_nulls`, as f345 exports it). Each term
   must be a grid column; a Hidden-type key column is made Display Only, sortable, hidden in the report; a computed
   key (a date shown as text) gets its own column. **Search pages (`<FORM>_SEARCH`) are not sorted at all** (user
   request 2026-11-30: the sort made opening the dialog slow): no ORDER BY and no column sorting; rows come in database
   order. Every generator runs
   `scripts/ig_sort.py` (`fix` before writing, `check` in the self-check).
3d. **No disabled processes (user request 2026-11-30).** A page process with condition *Never* (the `New` process
   copied from AGR1100, `NULL;`) is not generated. Every generator runs `scripts/never_process.py` (`fix` removes it,
   `check` refuses it).
3e. **Tabs Container children in the slot Tabs (user request 2026-11-30).** A child region of a *Tabs Container*
   (`11621923018393869712`) has `p_plug_display_point=>'SUB_REGIONS'` (slot *Tabs*, as the real 21.2 export f202604),
   not the default *Region Body* (`BODY`). Every generator runs `scripts/tabs_container.py` (`fix` before writing,
   `check` in the self-check).
3f. **Grid columns: native Execute Server-side Code (user report 2026-11-30).** The FOS *Execute PL/SQL Code* plug-in
   knows only page items: a grid column in its Items to Return fails with `Item <name> not found!`, and one in its Items
   to Submit arrives NULL. A DA action that submits or returns a column of a grid of its page (column WHEN-VALIDATE-ITEM /
   POST-CHANGE) is `NATIVE_EXECUTE_PLSQL_CODE` (`p_attribute_01` code, `02` submit, `03` return, `04` suppress change
   event, `05` `'PLSQL'`); its error text comes from `FORMS_APX.apex_error_handler`. Every generator runs
   `scripts/ig_column_action.py` (`fix` before writing, `check` in the self-check). Page-item actions stay FOS.
3g. **More than one detail block → Region Display Selector (user rule 2026-12-02).** When a page has two or more detail
   blocks (regions after the master block), they are the tabs of a **Region Display Selector**: one region
   `NATIVE_DISPLAY_SELECTOR` (class `cg-rds`, shown when `P0_PAGE_PK` is set, as the real 21.2 export f202604 page
   DCLN2150, but with **Show All** and the region template **Tabs Container** `11621923018393869712` (user request
   2026-12-02): `p_attribute_01` `STANDARD` (Mode), `02` `Y` (Include Show All), `03` `N` (Remember Last Selection)), and every
   detail region has `p_include_in_reg_disp_sel_yn => 'Y'`. Only when the Forms XML has a **tab canvas** are the blocks
   the tabs of a *Tabs Container* instead (rule 3e). One detail block stays a plain region. Every generator runs
   `scripts/region_display_selector.py` (`check` in the self-check).
3h. **Forms Database Item = No → Query Only = Yes (user request 2026-12-03).** Every Forms item with
   `DatabaseItem="false"` (POST-QUERY names, display copies, computed values) is *Query Only* in APEX: IG column
   (`create_region_column`, `DB_COLUMN`) and Form region item (`REGION_SOURCE_COLUMN`) get `p_is_query_only=>true`.
   The region is tied to its block by its comment `Source: <FORM>.<BLOCK>`; an editable region matches only its own
   block's items and never a merged item that is a database item of another block named in the comment (SPSS1900
   `PORT_CD`); a read-only region (search page, list) matches any non-database item of the form.
   `scripts/query_only.py`, applied to every page by `build_full_app.py` (`fix` + `check`), so new pages need nothing.
   Exception: a grid column that receives a value in the row (rule 3i) stays Query Only = No.
3i. **Popup LOV in an Interactive Grid; Static IDs (user instructions 2026-12-03, SPSS2110).** A Forms LOV form that
   fills a grid key returns the other values of the chosen row as the **Additional Outputs** of the column's Popup LOV
   (`p_attribute_10` = `LOV_COLUMN:COLUMN,...`, no second lookup). It works only when (1) **every grid column has a Static
   ID equal to its name** (`create_region_column p_static_id`, editable and read-only grids, not `APEX$ROW_*`): the
   outputs find their target by Static ID; and (2) **a column that receives a value in the row** (an Additional Output
   target, or an Items to Return column of a server-code DA on a column of the same grid) **can take it**: never
   Display Only, never Query Only - a Display Only target becomes a Text Field with `p_item_attributes
   'readonly tabindex="-1"'` (settable, not typeable); a column the user edits keeps its type. Such a column is allowed
   only in a grid that saves through PL/SQL code (NATIVE_IG_DML `PLSQL_CODE`). **No `$` in a Static ID**: a Forms canvas
   name `CG$M_TAB_1` is the Static ID `CG_M_TAB_1` (the template writes it into the HTML id; jQuery id selectors cannot
   take `$` - the Tabs Container did not switch). `scripts/ig_popup_lov.py` is applied to every page by
   `build_full_app.py` (`fix` + `check`); generators run `ig_popup_lov` and `scripts/static_ids.py` (`fix` before
   writing, `check` in the self-check).
3j. **Popup LOV page item: Additional Outputs, no second lookup (user request 2026-12-05, IMPR report pages).** The name /
   other values of the chosen row are the Additional Outputs of the item's Popup LOV (`p_attribute_10` =
   `LOV_COLUMN:P<page>_ITEM,...`; extra LOV columns hidden, `lov_apx.column_definitions` 4th value False). The
   WHEN-VALIDATE-ITEM member keeps only the Forms check (no name SELECT / OUT parameter); its change DA clears the targets
   first. A target is a readonly Text Field, never Display Only. Generators run `scripts/page_popup_lov.py` (`fix` before
   writing, `check` refuses a missing target / LOV column and a change DA that still returns a target).
3k. **No server-side condition on an item that other components depend on (user rule 2026-12-09, SPSS8110 D2).** An
   item with a Server-side Condition that is false is not rendered, so a Popup LOV / Select List / region that names it as
   a cascading parent, in Items to Submit or in its LOV_APX call gets no value (the port hidden outside head office: no
   manifest in the list). Such an item is always rendered; a page-load DA (`ready`, NATIVE_HIDE) with the **server-side
   condition on the DA** (`gen_common.da` condition `('SERVER', 'NOT <FORM>.<ITEM>_IS_VISIBLE(...)')`) hides it, so it
   keeps its value and is submitted. Every generator runs `scripts/conditional_parent_items.py` (`check` in the self-check).
3l. **Forms properties inherited from CIC_OLB (user request 2026-12-10, SPSS6510 SHPG_AGNT_NBR).** Every Forms item is a
   subclass of a `cic_olb.olb` object (`ParentName CGSO$...`, `forms/COMMON/olb/CIC_OLB_OLB.xml`); a property not written
   on the item is **inherited**: `CGSO$NUMBER_MD` / `CHAR_MD` / `POP_MD` → Required = true, `CGSO$*_DO` → Enabled = false,
   `CGSO$LOV_BUT` = Push Button (its Required means nothing). Always read Required / Enabled with inheritance
   (`forms_digest.prop()`; the digest shows `req=Y` and `!e` = disabled). In APEX: a Required database item (own or
   inherited) that the user enters in the region saving its block is **Required** (page item `p_is_required` + label
   *Required*, or its own `<ITEM> REQUIRED` validation; grid column `p_is_required`); an Enabled = false item that no
   `SET_ITEM_PROPERTY` enables and that has no read-only condition / LOCK DA is **locked** (`readonly tabindex="-1"
   style="pointer-events:none"`, still submitted). An item / grid column with its own `<ITEM> REQUIRED` (or `<BLOCK> <ITEM> REQUIRED`)
   validation whose condition is only the save request / row status / `P0_PAGE_PK` also has **Value Required = Yes** +
   label *Required* (user request 2026-12-10); a business condition (`<ITEM>_IS_REQUIRED`, an item value) or a search
   request (`EXECUTE_QUERY`, `ADD_BL`) keeps only the validation (Value Required is checked on every submit). `scripts/inherited_required.py`, applied to every page of both
   apps by `build_full_app.py` (`fix` + `check`), so new pages need nothing; generators should still set it themselves.
   Also inherited (2026-12-10): **Database Item = false** (`CGSO$*_CT`, `CONTEXT`, `LABEL` ...) → Query Only (rule 3g,
   `query_only.py` reads it through `forms_digest.prop`); **Case Restriction = Upper** (`CGSO$CHAR_EN_CAP` / `CHAR_EN_UP` /
   `CHAR_CNTNR_MRK` / `PSW_EN`) → Text Field *Text Case* = Upper (`p_attribute_03=>'UPPER'`) on every entered Text Field,
   search fields included (`inherited_required.upper`).
3m. **Forms Hijri date = Hijri date in APEX (user request 2026-12-10, SPSS6510 ENTRY_DT).** A Forms item whose CIC_OLB
   parent is `CGSO$HDATE*` or whose format mask has the day `MI` without `HH` (`MI-MM-RRRR`, `MI-MM-YYYY`, `YYYY-MM-MI`)
   is a Hijri date: value = Hijri text (`FORMS_APX.HIJRI_TEXT` in the query, `HIJRI_TEXT_TO_DATE` on save, validation with
   `HIJRI_DATE_ERROR`), never a Date Picker. An item / grid column the user enters is a Text Field with class
   `hijri-date-default` (f345 Hijri calendar) + the `سنة-شهر-يوم` placeholder; readonly / locked / Display Only items
   only show the text. `scripts/hijri_items.py`, applied to every page of both apps by `build_full_app.py` (`fix` +
   `check`, after rule 3l so locked items keep no calendar). **One date format for the whole application (user request 2026-12-10), never one per page:** a
   Forms Gregorian date is an item with parent `CGSO$GDATE*` / mask `DD-MM-RRRR` (any non-Hijri Date / Datetime). Format
   masks: Hijri `&HIJRI_DATE_FORMAT.`, Gregorian `&GREGORIAN_DATE_FORMAT.`, with time (Forms mask with `HH`, or
   `date_formats.KEEP_TIME`) `&GREGORIAN_DATETIME_FORMAT.` - application items set by the application process
   `DATE FORMATS` from `FORMS_APX.HIJRI_DATE_FORMAT` / `GREGORIAN_DATE_FORMAT` / `GREGORIAN_DATETIME_FORMAT` (FORMS_APX
   008, APEX Application Settings of the same name). No page item `P<page>_HIJRI_DATE_FORMAT` / computation. A date
   shown as text: `TO_CHAR(<date>, :GREGORIAN_DATE_FORMAT)` in the region SQL; packages convert with the FORMS_APX
   functions (never a literal mask), so page and package agree. `scripts/date_formats.py` in `build_full_app.py`
   (`patch` + `fix` + `check`, refuses a literal Gregorian mask / TO_CHAR). A column the conversion made Hijri while
   Forms shows a Gregorian mask stays Hijri.
3n. **A region row never exceeds 12 grid columns (user request 2026-12-13, SPSS7501 P7501_CLEARED_CNTNRS).** APEX refuses to
   render an item placed past column 12 ("cannot be rendered as the grid settings for this component are invalid"). A row
   starts at an item with Start New Row = Yes; the Column Span of its visible items (hidden items take none) adds up to 12
   or less - when an item is added to a row, check the row's total and start a new row or reduce a span.
   `scripts/grid_columns.py` (`check`) in every generator self-check (gen_common) and in `build_full_app.py`, which refuses
   such a page.
3a. **Never Disable / Enable items (user decision 2026-11-26).** A disabled field is not submitted (its column is
   saved as NULL, REQUIRED fails). A DA *locks* an item instead: one-line *Execute JavaScript Code* on the affected
   items that adds class `apex_disabled` + `tabindex="-1"` and sets `pointer-events:none` on the field container
   (unlock removes them); the item stays enabled and is submitted. `scripts/lock_items.py` (`fix` turns every
   NATIVE_DISABLE / NATIVE_ENABLE item action into lock / unlock, `check` refuses them) in every generator that
   locks items (1110, 1130, 1140, 2170, 2310). No "enable before submit" DA.
3b. **Database items are never Display Only (user request 2026-11-26).** A Display Only item is not submitted, so
   its column is saved as NULL. Every item whose source is a table column and that the user must not edit is a
   **Text Field with `p_tag_attributes => 'readonly tabindex="-1"'`** (sent on submit, not typeable; f345 styles
   `input[readonly]`). Not APEX *Read Only = Always* (its posted value is ignored). Only an item that shows an LOV
   meaning stays Display Only, with Send On Page Submit = Yes, and no DA may set it. `scripts/readonly_text.py`
   (`fix` before writing, `check` in the self-check) in every generator.
4. **One readable package per form.** No adapter packages and no all-items record copied through
   session state: each member takes only the items it uses (IN / IN OUT parameters named by §4). Fixed section order
   (version → helpers → form level → each block: query, record, items in navigation order, DML,
   buttons → program units → private helpers → UI comments). One Forms trigger = one member,
   about 80 lines at most.

## 4d. Shared LOVs in LOV_APX (MANDATORY, user decision 2026-11-24)

Full rules: `docs/f345_reference_standard.md` §9a; code and check: `scripts/lov_apx.py`.

1. Every SQL shared LOV has the type **PL/SQL Function Body returning SQL Query** and only calls one function
   of the common package **`LOV_APX`** (`plsql_templates/lov_apx.sql`, owner `LIB_APX_USR`, public synonym,
   grants as §3), e.g. `return LOV_APX.CITIES(P_COUNTRY_ITEM => 'P1110_ADD_CTRY_CD');`. Return column `R`,
   display column `D`. Static LOVs (fixed values from the XML) stay Static.
   Column definitions always include `D` (visible) and `R` (hidden): a Popup LOV fetches only the defined
   columns and shows no rows without them (`lov_apx.column_definitions()`).
2. LOVs are common to all systems: one function per list; reuse a function before adding one, and add parameters
   rather than a copy. **Function names (user decision 2026-11-25):** a function used by one shared LOV only has the
   name of that LOV (`LOV_APX.LOV_SD_PORTS` for `LOV_SD_PORTS`, `LOV_APX.LOV_HARMONIZED_TARIFF` ...); a function shared by
   several LOVs keeps a generic full-word name (`REFERENCE_CODES`, `CITIES`, `IMPORTERS`, `BUSINESS_ID_TYPES`,
   `GULF_COUNTRIES`). When a second LOV starts using a LOV-named function, rename it to a generic name.
3. The functions never read session state: the caller passes the item **name** (`P_<X>_ITEM => 'P1110_CTRY_CD'`)
   and the returned SQL keeps it as a bind variable; names go through `DBMS_ASSERT`.
4. Every generator calls `lov_apx.check()`: the function and its parameter names must exist in `lov_apx.sql`.
   A new or changed function raises the LOV_APX version (previous version under `rollback/LOV_APX/`).

---

## 5. Key Mapping (Forms → APEX 21.2)

Full reference: `docs/forms_to_apex_mapping.md`.

| Oracle Forms | APEX 21.2 equivalent |
|---|---|
| Form module | Application page(s) (one main page + modal dialogs) |
| Menu module (`.mmb`) | Navigation Menu (list); roles → application privileges (§8) |
| Data block (single record) | Form region (native Form, 19.1+) |
| Data block (multi record, editable) | Interactive Grid |
| Data block (multi record, read-only) | Interactive / Classic Report |
| Master–detail relation | Master-Detail page (Form + IG, or IG + IG) |
| Control block (non-base-table) | Static Content region with page items |
| Canvas (content) | Page / region |
| Tab canvas | Region Display Selector or Tabs Container template |
| Stacked canvas / popup window | Inline Dialog or Modal Dialog page |
| LOV + Record Group | Shared Component LOV / Popup LOV / Select List |
| Record Group (runtime) | `APEX_COLLECTION` |
| Alert | Native Confirm action / `apex_error` / page message (JavaScript only as a one-line exception, §4c) |
| Parameter list / `:PARAMETER` | Page items set via URL (`apex_page.get_url`) |
| `:GLOBAL.*` | Application Items |
| Program unit | Package procedure/function in `<FORM>` |
| PL/SQL library (`.pll`) | Shared database package `LIB_<name>` |
| Object library (`.olb`) | Theme templates, Shared Components, Template Options |
| Visual attributes | Template Options / CSS classes |
| WHEN-VALIDATE-ITEM | Validation (item-level) |
| WHEN-VALIDATE-RECORD | Validation (page/row-level) |
| PRE-INSERT / PRE-UPDATE / PRE-DELETE | Process before Automatic Row Processing, or IG/Form custom DML |
| POST-QUERY | SQL in view / computed column, or After Header computation |
| WHEN-NEW-FORM-INSTANCE | Before Header process / computations |
| WHEN-BUTTON-PRESSED | Button + Process or Dynamic Action |
| WHEN-LIST-CHANGED / WHEN-RADIO-CHANGED | Dynamic Action (Change) |
| KEY-* triggers | Page 0 toolbar buttons / page buttons (no keyboard-shortcut scripts) |

---

## 6. Rules Claude Code MUST Follow

1. **Never alter the schema without a migration script.** No ad-hoc `ALTER`/`CREATE TABLE`.
   Every DDL change goes into `migration/NNN_<desc>.sql`.
2. **Always produce a rollback script** (`migration/NNN_<desc>_rollback.sql`) for every
   migration script, and for every package (keep the previous version under `rollback/`).
3. **One form per session.** Do not analyse or convert more than one form in a single
   Claude Code session. Start a new session (`/clear`) for the next form.
4. **Save analysis as Markdown** in `analysis/<form_name>/`. Every step writes its result to a file.
5. **Business logic lives in the database.** APEX pages call `<FORM>` package procedures;
   no business logic duplicated in page-level anonymous blocks longer than ~5 lines.
6. **Preserve behaviour first, improve second.** Flag improvements as `-- SUGGESTION:` comments;
   do not silently change business rules.
7. **Never invent missing code.** If a trigger references a program unit or library not
   present in the XML, mark it `-- TODO: MISSING SOURCE <name>` and list it in the inventory.
8. **Mark UI-only logic** as `-- APEX-DA:` comments (to become Dynamic Actions), not PL/SQL.
9. **Bind variables only** — never concatenate user input into dynamic SQL; use
   `DBMS_ASSERT` for unavoidable identifiers.
10. **Do not run DDL/DML against any database** unless the user explicitly asks in that session.
11. **Cite the source.** Every generated procedure includes a comment naming the Forms
    trigger/program unit it came from (`-- Source: BLOCK.ITEM.WHEN-VALIDATE-ITEM`).
12. Keep file sizes manageable: read large XML files in chunks (grep for
    `<Trigger`, `<Block`, `<Item`, `<ProgramUnit`) rather than loading them whole.

---

## 7. Forms Built-ins to Avoid → APEX Replacements

Forms built-ins **must not appear** in generated PL/SQL (they do not exist in the database).

| Forms built-in | APEX 21.2 replacement |
|---|---|
| `MESSAGE('...')` | `apex_application.g_print_success_message` / Success Message of process |
| `SHOW_ALERT` / `SET_ALERT_PROPERTY` | Native Confirm action, `FORMS_APX.CHECK_ERROR` / `apex_error.add_error` |
| `RAISE FORM_TRIGGER_FAILURE` | `apex_error.add_error(...)` or `raise_application_error(-20xxx, ...)` |
| `GO_BLOCK` / `GO_ITEM` / `GO_RECORD` | Native DA action "Set Focus" / region navigation |
| `NEXT_RECORD` / `PREVIOUS_RECORD` | IG navigation, or Form region "Next/Previous" buttons |
| `EXECUTE_QUERY` | Region refresh (DA "Refresh") / page submit |
| `ENTER_QUERY` | Faceted Search, IR/IG search, or filter page items |
| `COMMIT_FORM` / `DO_KEY('COMMIT_FORM')` | Page submit + Automatic Row Processing (APEX commits) |
| `CLEAR_FORM` / `CLEAR_BLOCK` | "Clear Cache" on branch / DA "Clear" |
| `SET_ITEM_PROPERTY(..., ENABLED/VISIBLE)`, `Make_Field_Entrable` | Item Read Only condition (`<FORM>.<ITEM>_IS_READ_ONLY`), native DA Enable/Disable / Show/Hide, server-side conditions |
| `SET_ITEM_PROPERTY(..., REQUIRED)` | Validation `<ITEM> REQUIRED` with a server-side condition (`<FORM>.<ITEM>_IS_REQUIRED`) — see `plsql_templates/dynamic_action_patterns.sql` |
| `SET_BLOCK_PROPERTY(..., DEFAULT_WHERE)` | Region SQL with bind filters on page items |
| `GET_ITEM_PROPERTY` | Read item value via `:P1_ITEM` / `apex_util.get_session_state` |
| `CALL_FORM` / `OPEN_FORM` / `NEW_FORM` | Branch / link to page, Modal Dialog page, `apex_page.get_url` |
| `CREATE_RECORD_GROUP` / `POPULATE_GROUP` | `apex_collection.create_collection_from_query_b` |
| `GET_GROUP_CHAR_CELL` etc. | `SELECT c001 ... FROM apex_collections WHERE collection_name = ...` |
| `HOST` / `WEB.SHOW_DOCUMENT` | `DBMS_SCHEDULER` job / URL redirect / `apex_util.redirect_url` |
| `RUN_REPORT_OBJECT` (Reports) | BI Publisher / Report Query / PL/PDF / APEX Office Print (flag for decision) |
| `TEXT_IO` / `CLIENT_TEXT_IO` | File Browse item + `apex_application_temp_files`, `UTL_FILE` |
| `SYNCHRONIZE` | Not needed |
| `:SYSTEM.CURSOR_ITEM`, `:SYSTEM.MODE` etc. | See mapping doc (§System Variables) |
| `USER` / `GET_APPLICATION_PROPERTY(USERNAME)` | `:APP_USER` / `v('APP_USER')` (not DB `USER`) |
| `DEFAULT_VALUE`, `COPY`, `NAME_IN` | Item Default, `apex_util.set_session_state`, `v('ITEM')` |

---

## 8. Security Rules

- **No hardcoded credentials** anywhere: no passwords, wallet passwords, API keys, or
  connect strings in code, comments, or Markdown. Use SQL*Plus substitution variables
  (`&password`), Web Credentials, or DBA-managed wallets.
- Authentication: APEX Authentication Schemes (DB accounts / LDAP / SSO). Never port
  custom Forms login screens that compare plaintext passwords.
- Authorization: **do not generate Authorization Schemes** for pages, buttons or menu entries.
  Who may open a page is controlled by the application's existing privileges (f345 login /
  user privileges, decision 2026-11-18); function rights come from the f345 *Page Functions*
  list. Record the Forms menu roles / `SET_MENU_ITEM_PROPERTY` logic in the page spec so the
  privilege administrators can grant them. Add a scheme only if the user asks for one.
- Use `:APP_USER` for auditing, not `USER` (the parsing schema).
- Escape output: keep "Escape special characters" = Yes on report columns; use
  `apex_escape.html` in PL/SQL-generated HTML.
- Session State Protection: enable on pages; items set via URL must use checksums.
- Least privilege: the parsing schema gets only object grants it needs.

---

## 9. Expected Output File Structure

```
forms_to_apex_toolkit/
├── CLAUDE.md
├── input/fmb/                      # original .fmb/.pll/.olb (read-only, not edited)
├── output/xml/                     # frmf2xml output (<form>_fmb.xml)
├── analysis/<form_name>/
│   ├── <form_name>_inventory.md            # step 01
│   ├── <form_name>_logic_extraction.md     # step 02
│   ├── <form_name>_apex_page_spec.md       # step 03
│   └── <form_name>_review_notes.md
├── plsql/<form_name>/
│   ├── <form_name>_spec.sql                # step 02 (package <FORM>)
│   └── <form_name>_body.sql                # step 02
├── apex/Reference/f345.sql         # reference application (templates + naming, §4b)
├── apex/<form_name>/
│   └── f<appid>_<form_name>.sql            # step 04 (REVIEW BEFORE IMPORT)
├── registry/<form_name>_registry.sql       # step 03: INSERTs into MIG_FORM_REGISTRY / MIG_OBJECT_MAP
├── tests/<form_name>/
│   ├── test_<form_name>.sql                # step 05 (utPLSQL package TEST_<FORM>)
│   ├── uat_checklist_<form_name>.md
│   └── data_compare_<form_name>.sql
├── migration/
│   ├── NNN_<desc>.sql
│   └── NNN_<desc>_rollback.sql
├── rollback/                       # previous package versions
├── prompt_templates/               # prompts 01–05
├── plsql_templates/                # package + DA pattern templates
├── scripts/                        # helper scripts
└── docs/                           # checklist, mapping, getting started
```

---

## 10. Workflow per Form (summary)

1. `prompt_templates/01_inventory_analysis.md` → inventory + risk assessment
2. `prompt_templates/02_logic_extraction.md` → package `<FORM>` spec/body
3. `prompt_templates/03_apex_page_design.md` → page spec
4. `prompt_templates/04_apex_export_generation.md` → APEX export (review before import)
5. `prompt_templates/05_test_generation.md` → utPLSQL, UAT, data compare

Before finishing any step: list the files written, open TODOs, and assumptions made.

**Token-saving setup (user decision 2026-12-05) - read `docs/conversion_checklist.md` first.** Read the digest of
`scripts/forms_digest.py` (`work/<FORM>/digest.txt`) instead of the XML; clone the slim generator that loads the shared
code of `scripts/gen_common/` (`gen_common.load(globals(), 'head' / 'body')`, model `gen_apex_spss4200.py`) and never
copy that code into a generator; the self-check includes `scripts/per_request_items.py` (a Before Header process never
reads a Per Request item emptied by the redirect after SAVE / a function).
