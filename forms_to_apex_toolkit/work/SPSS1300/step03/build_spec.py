# -*- coding: utf-8 -*-
"""
build_spec.py - renders analysis/SPSS1300/SPSS1300_apex_page_spec.md from the design data of
scripts/gen_apex_spss1300.py (ITEMS, HIDDEN, LOVS, MESSAGES, PROCESSES, SEARCH_SQL) and the traceability of
work/SPSS1300/step03/trace.md (run build_trace.py first). Cloned from work/SPSS1200/step03/build_spec.py.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1300/step03/build_spec.py
"""
import os, sys, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
spec = importlib.util.spec_from_file_location('g', os.path.join(ROOT, 'scripts', 'gen_apex_spss1300.py'))
g = importlib.util.module_from_spec(spec)
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
spec.loader.exec_module(g)

def c(v):
    return '–' if v in (None, '') else str(v).replace('|', '\\|').replace('\n', ' ')

L = []
w = L.append
w('''# SPSS1300 – APEX 21.2 Page Specification (step 03)

- **Form:** SPSS1300 (module `SPSS1300`, title "MAINTAIN CONTAINERS TYPES.") – صيانة أنواع الحاويات (table `CNTNR_TYPES`)
- **Application:** **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`); reuses the page group
  `SPSS` and the LOV `LOV_REC_STATUS` of the SPSS1100 export; creates no LOV
- **Package:** `SPSS1300` version 001 (`plsql/SPSS1300/`), logic report `analysis/SPSS1300/SPSS1300_logic_extraction.md`;
  no change to `LOV_APX` / `FORMS_APX`
- **Standard:** f345 (`apex/Reference/f345.sql`), CLAUDE.md §4a–§4d, `docs/f345_reference_standard.md`
- **Design data:** `scripts/gen_apex_spss1300.py`; this file is rendered from it by `work/SPSS1300/step03/build_spec.py`,
  the traceability (§14) and `registry/SPSS1300_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-29 by Claude Code.

## 0. Decisions that shape the page

| # | Decision | Reason / source |
|---|---|---|
| 1 | **One record per page.** The Forms block shows 15 rows; page 1300 is a native **Form** region on one container type (key **ROWID** = `P0_PAGE_PK`), the search page **130001** lists every container type and opens one | user decision 2026-11-29 (option "one record + search"): the page 0 toolbar CREATE / SAVE / DELETE works on one key; same as SPSS1100 / SPSS1200 / IMPR1116 |
| 2 | Main page **1300** `SPSS1300`, search page **130001** `SPSS1300_SEARCH` (modal 1800×800), page group `SPSS` (id 8110000000010, from SPSS1100) | f345 standard §3; application plan |
| 3 | Operations `i:u:d`; `CNTNR_TYPE_CD` is entered on a new record and read only on a queried one (`:P0_PAGE_PK IS NOT NULL`) | block comment: CNTNR_TYPE_CD SEL INS; item Update Allowed = false |
| 4 | Pop list → Select List: `TYPE_STATUS` on `LOV_REC_STATUS` (default 1). `MIN_TARE_WGT` (decimal weight, -999999.9999 .. 999999.9999) → Number Field with Minimum / Maximum Value and **without** class `number_only` (that handler keeps digits only and would drop the decimal point and the sign) | CGDV$POPULATE_DYNAMIC_LISTS; item LowestAllowedValue / HighestAllowedValue. The `number_only` exception needs the project owner's review (inventory §15 #3) |
| 5 | Delete = page 0 DELETE (f345 Confirm) → `PRE-DELETE` (`SPSS1300.PRE_DELETE`: VSSL_CNTNRS / BA_STRG_CNTNRS) → `Process form - DELETE` → `P0_PAGE_PK` cleared | CNTNR_TYPES.KEY-DELREC (CGRI$CHK_CNTNR_TYPES + DELETE_RECORD). Forms itself asks nothing here (the block trigger overrides the form KEY-DELREC with the question); f345 always asks – kept |
| 6 | Constraint errors → Text Messages `CNTT_PK`, `VC_CT_FK`, `BSC_CT_FK` (APEX error handler of FORMS_APX) | CNTNR_TYPES.ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO |
| 7 | No validation, no computation, **no dynamic action** on page 1300: the form has no WHEN-VALIDATE-* / item trigger with business code; Required items = Value Required; a duplicate code = `CNTT_PK` at save | inventory §6 |
| 8 | Role rights of `KEY_CONTROL` (insert / update / delete per role from SC_SYSOBJ_ROLE_PRIVS) → f345 application privileges, no authorization scheme | CLAUDE.md §8, §13 below |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| CNTNR_TYPES | base table, 15 records shown, insert / update / delete, ORDER BY CNTNR_TYPE_CD | Form region on page 1300 (one record) + search IG on page 130001 (all rows) – decision 1 |
| TITLE, LSIDE, TOOLBAR | OLB frame | f345 page template, hero region, page 0 toolbar, FUNCS drawer |

## 2. Pages

| Page | Name / alias | Mode | Template / class | Source |
|---|---|---|---|---|
| 1300 | SPSS1300 / SPSS1300 | Normal, protection C, Warn on Unsaved Changes = Yes | Zatca-Minimal_No_Navigation, `zf` | window CGSO$WINDOW_1, canvas CG$PAGE_1 |
| 130001 | SPSS1300_SEARCH / SPSS1300-SEARCH | Modal 1800×800, protection C | theme dialog, `zf` | Enter-Query / Execute-Query (page 0 SEARCH) |

## 3. Regions

| Page | Region (static id) | Type / template | Source |
|---|---|---|---|
| 1300 | الهيدر (`CNTNR_TYPES_HERO`) | Static HTML, `cg-hero`, icon `fa-cubes`, title `&P1300_HERO_TITLE.` (default "صيانة أنواع الحاويات") | OLB block TITLE |
| 1300 | أنواع الحاويات (`CNTNR_TYPES`) | Form, table `CNTNR_TYPES`, ROWID, `i:u:d`, Interactive Report template, `zatca-forms cg-form cg-card` | block CNTNR_TYPES |
| 130001 | بحث (`CNTNR_TYPES_SEARCH_CRITERIA`) | Static, text `P130001_SEARCH` + buttons SEARCH / CLEAR | Enter-Query criteria |
| 130001 | أنواع الحاويات (`CNTNR_TYPES_SEARCH`) | read-only IG, lazy loading, every row on opening (process `CLEAR SEARCH`); link `CNTNR_TYPE_CD` → page 1300 | block query (no WHERE, ORDER BY CNTNR_TYPE_CD) + list meanings |

Search grid query:

```sql''')
w(g.SEARCH_SQL)
w('''```

## 4. Items (page 1300)

Canvas order. Read only `record` = `:P0_PAGE_PK IS NOT NULL`. No item is set by a process or DA, so no readonly Text Field
is needed (CLAUDE.md §4c 3b).

| Item | Type | Label | Column | Required | LOV / default | Read only | Source |
|---|---|---|---|---|---|---|---|''')
for name, col, kind, label, dt, newline, span, x in g.ITEMS:
    lov = x.get('lov')
    if x.get('default'):
        lov = '%s, default %s' % (lov, x['default'])
    w('| `P1300_%s` | %s | %s | %s | %s | %s | %s | %s |' % (
        name, kind.replace('NATIVE_', ''), c(label), c(col), 'Yes' if x.get('req') else '–', c(lov),
        'record' if x.get('read_only') == g.RECORD else 'no', c(x['src'])))
w('''
Not displayed:

| Item | Type | Column | Source |
|---|---|---|---|''')
for name, col, dt, kind, mask, vp, s in g.HIDDEN:
    w('| `P1300_%s` | %s%s | %s | %s |' % (name, kind.replace('NATIVE_', ''), ', protection S (URL)' if name in g.URL_ITEMS else '',
                                         c(col), c(s)))
w('''
## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 130001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action ("هل أنت متأكد من عملية الحذف", the text of FORM.KEY-DELREC).

## 6. LOVs

| LOV | Query | Used by | Source |
|---|---|---|---|''')
for name, call_text, cols, s in g.LOVS:
    used = [('`P1300_%s`' % n) for n, col, kind, label, dt, nl, sp, x in g.ITEMS if x.get('lov') == name]
    w('| `%s` (new) | `return %s;` (Select List) | %s | %s |' % (name, call_text, ', '.join(used), c(s)))
w('| `LOV_REC_STATUS` (SPSS1100 export) | `return LOV_APX.REFERENCE_CODES(P_DOMAIN => \'REC_STATUS\');` | `P1300_TYPE_STATUS` | '
  'pop list TYPE_STATUS (domain REC_STATUS) |')
w('''
## 7. Validations (page 1300)

| Validation | Item | Code | Condition | Source |
|---|---|---|---|---|
| (native) Value Required | `P1300_CNTNR_TYPE_CD`, `P1300_CNTNR_TYPE`, `P1300_MIN_TARE_WGT`, `P1300_TYPE_STATUS` | – | – | Required = true; `P1300_MIN_TARE_WGT` also Minimum / Maximum Value (native number check) |

No validation component: the form has no WHEN-VALIDATE-ITEM / WHEN-VALIDATE-RECORD with code. A duplicate CNTNR_TYPE_CD is
refused by the primary key `CNTT_PK` at save (Text Message, as Forms ON-ERROR).

## 8. Processes (page 1300, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|''')
for point, seq, name, code, cond, s, msg in g.PROCESSES:
    kind = 'NATIVE_FORM_DML' if code == g.FORM_DML else ('NATIVE_FORM_INIT' if name == 'Initialize form' else None)
    w('| %s | %d | %s | %s | %s | %s%s |' % (point, seq, name, kind or ('`%s`' % code if code else '–'), c(cond), c(s),
                                           (' – success "%s"' % msg) if msg else ''))
w('''
Page 130001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions

Page 1300: **none** (no item trigger with business code; `CNTNR_TYPE.KEY-LISTVAL` is the Designer LOV guard of an item
without LOV). JavaScript actions: **none**. Page 130001 has the f345 search DAs (SEARCH, SEARCH KEY-ENTER,
CLEAR WHEN-BUTTON-PRESSED, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|''')
for name, text, s in g.MESSAGES:
    w('| `%s` = "%s" | APEX error handler (constraint) | %s |' % (name, text, s))
w('''| "Cannot delete أنواع الحاويات while dependent حاوية شحن exists" | `PRE_DELETE` | CGRI$CHK_CNTNR_TYPES (VSSL_CNTNRS) |
| "Cannot delete CNTNR_TYPES while dependent BA_STRG_CNTNRS exists" | `PRE_DELETE` | CGRI$CHK_CNTNR_TYPES (BA_STRG_CNTNRS) |
| "هل أنت متأكد من عملية الحذف" | page 0 DELETE Confirm (f345) | FORM.KEY-DELREC |

## 12. Branches and navigation

| Branch | Point | Target | Source |
|---|---|---|---|
| SPSS1300 - stay in the form | After Processing | page 1300 with the success message (`P0_PAGE_PK` kept, set AFTER INSERT, cleared AFTER DELETE) | Forms stays on the block after COMMIT |
| search link | – | `f?p=&APP_ID.:1300:&SESSION.::&DEBUG.:1300:P0_PAGE_PK:&ROW_ID.` (ROW_ID URL-safe) | Execute-Query |

No other form calls SPSS1300 (it is opened from the menu).

## 13. Shared components and security

Reused from f345 (application 203530): theme 42 / ZATCA Forms, page 0 (`P0_ACTIONS`, `P0_PAGE_PK`, DELETE Confirm, FUNCS
drawer, NUMBER ONLY), `SYS_ANAME`, `APP_ERROR_HANDLER`. Reused from the SPSS1100 export: page group `SPSS`, LOV
`LOV_REC_STATUS`. New: Text Messages `CNTT_PK`, `VC_CT_FK`, `BSC_CT_FK`. No application item,
authorization scheme or page 0 change.

Security (CLAUDE.md §8): Forms `KEY_CONTROL.FOUND_KEY` (PRE-FORM) reads the roles of the user in the port
(`SC_USER_ROLES`) and of the group (`SC_GROUP_ROLES`) and the rights `RL_SYS_INSERT / RL_SYS_UPDATE / RL_SYS_DELETE` of
module `P_MODULE_ID` (1143) in `SC_SYSOBJ_ROLE_PRIVS`; without insert and update the SAVE button is disabled, without delete
the REMOVE button. In APEX the page is opened through the application's privileges; the privilege administrators grant
module 1143 / SPSS1300 with the same rights. No authorization scheme is generated.

## 14. Traceability (every Forms object)
''')
L.append(open(os.path.join(ROOT, 'work', 'SPSS1300', 'step03', 'trace.md'), encoding='utf-8').read())
os.makedirs(os.path.join(ROOT, 'analysis', 'SPSS1300'), exist_ok=True)
open(os.path.join(ROOT, 'analysis', 'SPSS1300', 'SPSS1300_apex_page_spec.md'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
print('written analysis/SPSS1300/SPSS1300_apex_page_spec.md', sum(x.count('\n') + 1 for x in L), 'lines')
