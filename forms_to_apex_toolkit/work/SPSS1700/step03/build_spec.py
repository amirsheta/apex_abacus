# -*- coding: utf-8 -*-
"""
build_spec.py - renders analysis/SPSS1700/SPSS1700_apex_page_spec.md from the design data of
scripts/gen_apex_spss1700.py (ITEMS, HIDDEN, LOVS, MESSAGES, VALIDATIONS, PROCESSES, DAS, SEARCH_SQL) and the
traceability of work/SPSS1700/step03/trace.md (run build_trace.py first). Cloned from work/SPSS1100/step03/build_spec.py.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1700/step03/build_spec.py
"""
import os, sys, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
spec = importlib.util.spec_from_file_location('g', os.path.join(ROOT, 'scripts', 'gen_apex_spss1700.py'))
g = importlib.util.module_from_spec(spec)
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
spec.loader.exec_module(g)

def c(v):
    return '–' if v in (None, '') else str(v).replace('|', '\\|').replace('\n', ' ')

def read_only(kind, x):
    if kind == 'NATIVE_DISPLAY_ONLY':
        return 'always'
    ro = x.get('read_only')
    return 'record' if ro == g.RECORD else ('locked' if ro and ro == g.LOCKED else 'no')

L = []
w = L.append
w('''# SPSS1700 – APEX 21.2 Page Specification (step 03)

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

```sql''')
w(g.SEARCH_SQL)
w('''```

## 4. Items (page 1700)

Canvas order (rows by Y, then X). Read only: `always` (display / readonly Text Field), `record` = `:P0_PAGE_PK IS NOT NULL`,
(no block-level update rule in this form). Database items that the
user must not type in are readonly Text Fields (`readonly tabindex="-1"`, CLAUDE.md §4c 3b): P1700_PORT_CD.

| Item | Type | Label | Column | Required | LOV / default | Read only | Source |
|---|---|---|---|---|---|---|---|''')
for name, col, kind, label, dt, newline, span, x in g.ITEMS:
    lov = x.get('lov') or x.get('static') or x.get('mask')
    if x.get('default'):
        lov = '%s, default %s' % (lov, x['default'])
    k = 'TEXT_FIELD (readonly)' if (kind == 'NATIVE_DISPLAY_ONLY' and col) else kind.replace('NATIVE_', '')
    w('| `P1700_%s` | %s | %s | %s | %s | %s | %s | %s |' % (
        name, k, c(label), c(col), 'Yes' if x.get('req') else '–', c(lov), read_only(kind, x), c(x['src'])))
w('''
Not displayed:

| Item | Type | Column | Source |
|---|---|---|---|''')
for name, col, dt, kind, mask, vp, s in g.HIDDEN:
    w('| `P1700_%s` | %s%s | %s | %s |' % (name, kind.replace('NATIVE_', ''), ', protection S (URL)' if name in g.URL_ITEMS else '',
                                         c(col), c(s)))
w('''
## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 170001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action (same text as TMPLT.KEY_DELETE_RECORD).

## 6. LOVs (reused from the SPSS1100 export, application 203530)

| LOV | Query | Used by | Source |
|---|---|---|---|''')
for name, fn, item, s in g.REUSED_LOVS:
    w('| `%s` | `return %s;` – columns D, CRTY_ARBC_NAME (+ R) | `%s` | %s |' % (name, fn, item, c(s)))
w('''
## 7. Validations (page 1700)

| Validation | Item | Code | Condition | Source |
|---|---|---|---|---|''')
for name, item, code, cond, s in g.VALIDATIONS:
    w('| %s | `P1700_%s` | `%s` | `%s` | %s |' % (name, item, code, cond, c(s)))
w('| (native) Value Required | `P1700_BUYER_EXT_NBR`, `P1700_BUYER_ARBC_NAME`, `P1700_BUYER_ENG_NAME` | – | – | Required = true |')
w('| (process) BUYER_EXT_NBR unique | `P1700_BUYER_EXT_NBR` | private `check_buyer_ext_nbr` in PRE_INSERT / PRE_UPDATE (18-417) | – | OIL_BUYERS.PRE-INSERT / PRE-UPDATE |')
w('''
## 8. Processes (page 1700, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|''')
for point, seq, name, code, cond, s, msg in g.PROCESSES:
    kind = 'NATIVE_FORM_DML' if code == g.FORM_DML else ('NATIVE_FORM_INIT' if name == 'Initialize form' else None)
    w('| %s | %d | %s | %s | %s | %s%s |' % (point, seq, name, kind or ('`%s`' % code if code else '–'), c(cond), c(s),
                                           (' – success "%s"' % msg) if msg else ''))
w('''
Page 170001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions (page 1700)

| DA | Event | Element | Condition | Actions | Source |
|---|---|---|---|---|---|''')
def act(x):
    if x['action'] == 'FOS':
        return 'FOS `%s` (submit %s, return %s)' % (x['code'], ', '.join(x['submit']), ', '.join(x['ret']) or '–')
    if x['action'] == 'SUBMIT':
        return 'Submit Page `%s`' % x['request']
    return '%s %s' % (x['action'], x.get('items', ''))
for name, event, sel, cond, init, acts, s in g.DAS:
    cnd = cond and (cond[0] + ((' `%s`' % cond[1]) if cond[1] else ''))
    w('| %s | %s | %s | %s | %s | %s |' % (name, event, sel[1] or 'document', c(cnd), c('; '.join(act(x) for x in acts)), c(s)))
w('''
JavaScript actions: **none**. Page 170001 has the f345 search DAs (SEARCH, SEARCH KEY-ENTER, CLEAR WHEN-BUTTON-PRESSED, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|''')
for name, text, s in g.MESSAGES:
    w('| `%s` = "%s" | APEX error handler (constraint) | %s |' % (name, text, s))
w('''| 18-20 (`FORMS_APX.ARABIC_MESSAGE`) | `BUYER_NBR_VALIDATION` | BUYER_NBR WHEN-VALIDATE-ITEM |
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
''')
L.append(open(os.path.join(ROOT, 'work', 'SPSS1700', 'step03', 'trace.md'), encoding='utf-8').read())
os.makedirs(os.path.join(ROOT, 'analysis', 'SPSS1700'), exist_ok=True)
open(os.path.join(ROOT, 'analysis', 'SPSS1700', 'SPSS1700_apex_page_spec.md'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
print('written analysis/SPSS1700/SPSS1700_apex_page_spec.md', sum(x.count('\n') + 1 for x in L), 'lines')
