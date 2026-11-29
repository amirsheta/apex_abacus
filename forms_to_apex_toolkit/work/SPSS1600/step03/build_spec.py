# -*- coding: utf-8 -*-
"""
build_spec.py - renders analysis/SPSS1600/SPSS1600_apex_page_spec.md from the design data of
scripts/gen_apex_spss1600.py (ITEMS, HIDDEN, LOVS, MESSAGES, VALIDATIONS, GRID_*, PROCESSES, DAS, SEARCH_SQL) and the
traceability of work/SPSS1600/step03/trace.md (run build_trace.py first). Cloned from work/SPSS1100/step03/build_spec.py.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1600/step03/build_spec.py
"""
import os, sys, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
spec = importlib.util.spec_from_file_location('g', os.path.join(ROOT, 'scripts', 'gen_apex_spss1600.py'))
g = importlib.util.module_from_spec(spec)
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
spec.loader.exec_module(g)

def c(v):
    return '–' if v in (None, '') else str(v).replace('|', '\\|').replace('\n', ' ')

def read_only(kind, x):
    if kind == 'NATIVE_DISPLAY_ONLY':
        return 'always'
    return 'record' if x.get('read_only') == g.RECORD else 'no'

L = []
w = L.append
w('''# SPSS1600 – APEX 21.2 Page Specification (step 03)

- **Form:** SPSS1600 (module `SPSS1600`, "Maintain Data of Bonded Area Buildings and Warehouses") – %s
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
| 1600 | الهيدر (`BA_BUILDINGS_HERO`) | Static HTML, `cg-hero`, title `&P1600_HERO_TITLE.` (default "%s") | OLB block TITLE |
| 1600 | مباني منطقة الايداع (`BA_BUILDINGS`) | Form, table `BA_BUILDINGS`, ROWID, `i:u:d`, Interactive Report template, `zatca-forms cg-form cg-card` | block BA_BUILDINGS |
| 1600 | مستودعات منطقة الايداع (`BA_WAREHOUSES`) | editable IG `i:u:d`, Standard, `t-Region--noPadding`, `cg-card cg-grid`, Page Items to Submit `P1600_PORT_CD,P1600_BLDG_CD`, shown when `P0_PAGE_PK` is not null | block BA_WAREHOUSES |
| 160001 | بحث (`BA_BUILDINGS_SEARCH_CRITERIA`) | Static, text `P160001_SEARCH` + buttons SEARCH / CLEAR | Enter-Query criteria |
| 160001 | مباني منطقة الايداع (`BA_BUILDINGS_SEARCH`) | read-only IG, lazy loading, every row on opening (process `CLEAR SEARCH`); link `BLDG_CD` → page 1600 | block query + POST-QUERY name |

Warehouse grid query:

```sql''' % (g.TITLE, g.TITLE))
w(g.GRID_SQL)
w('''```

Search grid query:

```sql''')
w(g.SEARCH_SQL)
w('''```

## 4. Items

### 4.1 Page items (BA_BUILDINGS)

Read only: `always` (display / readonly Text Field), `record` = `:P0_PAGE_PK IS NOT NULL`. Database items the user must
not type in are readonly Text Fields (`readonly tabindex="-1"`, CLAUDE.md §4c 3b): P1600_PORT_CD.

| Item | Type | Label | Column | Required | Read only | Source |
|---|---|---|---|---|---|---|''')
for name, col, kind, label, dt, newline, span, x in g.ITEMS:
    k = 'TEXT_FIELD (readonly)' if (kind == 'NATIVE_DISPLAY_ONLY' and col) else kind.replace('NATIVE_', '')
    req = 'Yes' if x.get('req') else ('Yes (validation)' if x.get('req_label') else '–')
    w('| `P1600_%s` | %s | %s | %s | %s | %s | %s |' % (name, k, c(label), c(col), req, read_only(kind, x), c(x['src'])))
w('''
Not displayed:

| Item | Type | Column | Default | Source |
|---|---|---|---|---|''')
for name, col, dt, kind, mask, vp, s in g.HIDDEN:
    w('| `P1600_%s` | %s%s | %s | %s | %s |' % (name, kind.replace('NATIVE_', ''), ', protection S (URL)' if name in g.URL_ITEMS else '',
                                              c(col), c(g.HIDDEN_DEFAULTS.get(name)), c(s)))
w('''
### 4.2 Grid columns (BA_WAREHOUSES)

| Column | Type | Heading | Required | Max | LOV / default | Read only | Source |
|---|---|---|---|---|---|---|---|''')
for col in g.GRID_COLUMNS:
    lov = (col.get('lov_key') or '').split(':')[-1] or (('default ' + col['default_item']) if col.get('default_item') else None)
    w('| `%s` | %s%s | %s | %s | %s | %s | %s | %s |' % (
        col['name'], col['kind'], ' (query only)' if col.get('query_only') else '', c(col.get('heading')),
        'Yes' if col.get('req') else '–', c(col.get('maxlen')), c(lov), 'stored rows' if col.get('read_only') else '–',
        c(col['comment'].replace('Source: ', ''))))
w('''
Row selector and row actions (APEX$ROW_SELECTOR, APEX$ROW_ACTION) as AGR1100. Hidden in the grid: %s.

## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 160001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action (same text as TMPLT.KEY_DELETE_RECORD). Grid rows are added / deleted with the IG toolbar and row actions and saved
by page 0 SAVE.

## 6. LOVs (new in application 203530)

| LOV | Query | Used by | Source |
|---|---|---|---|''' % ', '.join(g.GRID_HIDDEN))
for name, call_text, cols, s in g.LOVS:
    w('| `%s` | `return %s;` – columns %s (+ R) | grid column `IMPR_NBR` | %s |' % (name, call_text, ', '.join(cc[0] for cc in cols), c(s)))
w('''
## 7. Validations (page 1600)

| Validation | Item / column | Code | Condition | Source |
|---|---|---|---|---|''')
for name, item, code, cond, s in g.VALIDATIONS:
    w('| %s | `P1600_%s` | `%s` | `%s` | %s |' % (name, item, code, cond, c(s)))
for name, col, code, cond, s in g.GRID_VALIDATIONS:
    w('| %s | grid `%s` (each row) | `%s` | `%s` | %s |' % (name, col, code, cond, c(s)))
w('| (native) Value Required | `P1600_BLDG_CD`, grid `WHSE_CD` | – | – | Required = true |')
w('''
## 8. Processes (page 1600, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|''')
for point, seq, name, code, cond, s, msg in g.PROCESSES:
    kind = ('NATIVE_FORM_DML' if code == g.FORM_DML else 'NATIVE_IG_DML `%s`' % g.GRID_SAVE if code == g.IG_DML
            else ('NATIVE_FORM_INIT' if name == 'Initialize form' else None))
    w('| %s | %d | %s | %s | %s | %s%s |' % (point, seq, name, kind or ('`%s`' % code if code else '–'), c(cond), c(s),
                                           (' – success "%s"' % msg) if msg else ''))
w('''
Page 160001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions (page 1600)

| DA | Event | Element | Condition | Actions | Source |
|---|---|---|---|---|---|''')
def act(x):
    if x['action'] == 'FOS':
        return 'FOS `%s` (submit %s, return %s)' % (x['code'], ', '.join(x['submit']), ', '.join(x['ret']) or '–')
    if x['action'] == 'SUBMIT':
        return 'Submit Page `%s`%s' % (x['request'], (' when %s %s %s' % (x['when'][1], x['when'][0], x['when'][2])) if x.get('when') else '')
    return '%s %s' % (x['action'], x.get('items', ''))
for name, event, sel, cond, init, acts, s in g.DAS:
    el = sel[1] if sel[0] == 'ITEM' else 'grid column %s' % sel[2]
    cnd = cond and (cond[0] + ((' `%s`' % cond[1]) if cond[1] else ''))
    w('| %s | %s | %s | %s | %s | %s |' % (name, event, el, c(cnd), c('; '.join(act(x) for x in acts)), c(s)))
w('''
JavaScript actions: **none**. Page 160001 has the f345 search DAs (SEARCH, SEARCH KEY-ENTER, CLEAR WHEN-BUTTON-PRESSED, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|''')
for name, text, s in g.MESSAGES:
    w('| `%s` = "%s" | APEX error handler (constraint) | %s |' % (name, text, s))
w('''| "يوجد سجل بنفس القيمه الرمز,رمز الجمرك للمستورد" (MSGGETTEXT 6) | `WHSE_CD_VALIDATION` | WHSE_CD WHEN-VALIDATE-ITEM |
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
''')
L.append(open(os.path.join(ROOT, 'work', 'SPSS1600', 'step03', 'trace.md'), encoding='utf-8').read())
os.makedirs(os.path.join(ROOT, 'analysis', 'SPSS1600'), exist_ok=True)
open(os.path.join(ROOT, 'analysis', 'SPSS1600', 'SPSS1600_apex_page_spec.md'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
print('written analysis/SPSS1600/SPSS1600_apex_page_spec.md', sum(x.count('\n') + 1 for x in L), 'lines')
