# -*- coding: utf-8 -*-
"""
build_spec.py - renders analysis/SPSS1100/SPSS1100_apex_page_spec.md from the design data of
scripts/gen_apex_spss1100.py (ITEMS, HIDDEN, LOVS, MESSAGES, VALIDATIONS, PROCESSES, DAS, SEARCH_SQL) and the
traceability of work/SPSS1100/step03/trace.md (run build_trace.py first). Cloned from work/IMPR1210/step03/build_spec.py.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1100/step03/build_spec.py
"""
import os, sys, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
spec = importlib.util.spec_from_file_location('g', os.path.join(ROOT, 'scripts', 'gen_apex_spss1100.py'))
g = importlib.util.module_from_spec(spec)
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
spec.loader.exec_module(g)

def c(v):
    return '–' if v in (None, '') else str(v).replace('|', '\\|').replace('\n', ' ')

def read_only(kind, x):
    if kind == 'NATIVE_DISPLAY_ONLY':
        return 'always'
    ro = x.get('read_only')
    return 'record' if ro == g.RECORD else ('locked' if ro == g.LOCKED else 'no')

L = []
w = L.append
w('''# SPSS1100 – APEX 21.2 Page Specification (step 03)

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

```sql''')
w(g.SEARCH_SQL)
w('''```

## 4. Items (page 1100)

Canvas order (rows by Y, then X). Read only: `always` (display / readonly Text Field), `record` = `:P0_PAGE_PK IS NOT NULL`,
`locked` = `SPSS1100.SHIPS_IS_READ_ONLY(P_PORT_CD => :P1100_PORT_CD, P_SHIP_CD => :P1100_SHIP_CD)`. Database items that the
user must not type in are readonly Text Fields (`readonly tabindex="-1"`, CLAUDE.md §4c 3b): P1100_PORT_CD.

| Item | Type | Label | Column | Required | LOV / default | Read only | Source |
|---|---|---|---|---|---|---|---|''')
for name, col, kind, label, dt, newline, span, x in g.ITEMS:
    lov = x.get('lov') or x.get('static') or x.get('mask')
    if x.get('default'):
        lov = '%s, default %s' % (lov, x['default'])
    k = 'TEXT_FIELD (readonly)' if (kind == 'NATIVE_DISPLAY_ONLY' and col) else kind.replace('NATIVE_', '')
    w('| `P1100_%s` | %s | %s | %s | %s | %s | %s | %s |' % (
        name, k, c(label), c(col), 'Yes' if x.get('req') else '–', c(lov), read_only(kind, x), c(x['src'])))
w('''
Not displayed:

| Item | Type | Column | Source |
|---|---|---|---|''')
for name, col, dt, kind, mask, vp, s in g.HIDDEN:
    w('| `P1100_%s` | %s%s | %s | %s |' % (name, kind.replace('NATIVE_', ''), ', protection S (URL)' if name in g.URL_ITEMS else '',
                                         c(col), c(s)))
w('''
## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 110001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action (same text as TMPLT.KEY_DELETE_RECORD).

## 6. LOVs (new in application 203530)

| LOV | Query | Used by | Source |
|---|---|---|---|''')
for name, call_text, cols, s in g.LOVS:
    used = [('`P1100_%s`' % n) for n, col, kind, label, dt, nl, sp, x in g.ITEMS if x.get('lov') == name]
    w('| `%s` | `return %s;`%s | %s | %s |' % (name, call_text, (' – columns ' + ', '.join(cc[0] for cc in cols) + ' (+ R)') if cols else
                                             ' (Select List)', ', '.join(used), c(s)))
w('''
## 7. Validations (page 1100)

| Validation | Item | Code | Condition | Source |
|---|---|---|---|---|''')
for name, item, code, cond, s in g.VALIDATIONS:
    w('| %s | `P1100_%s` | `%s` | `%s` | %s |' % (name, item, code, cond, c(s)))
w('| (native) Value Required | `P1100_SHIP_STATUS`, `P1100_VSSL_ENG_NAME`, `P1100_SHIP_TYPE_CD`, `P1100_NTLY_CTRY_CD`, `P1100_VSSL_ARBC_NAME` | – | – | Required = true (and the "must be entered" branch of CGUV$CHK_KEYS_ON_VAL_FLD) |')
w('| (process) CHECK_IMO | `P1100_IMO_CD` | `SPSS1100.CHECK_IMO` in PRE_INSERT / PRE_UPDATE | – | PU CHECK_IMO (nationality in country group 15 needs an IMO number) |')
w('''
## 8. Processes (page 1100, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|''')
for point, seq, name, code, cond, s, msg in g.PROCESSES:
    kind = 'NATIVE_FORM_DML' if code == g.FORM_DML else ('NATIVE_FORM_INIT' if name == 'Initialize form' else None)
    w('| %s | %d | %s | %s | %s | %s%s |' % (point, seq, name, kind or ('`%s`' % code if code else '–'), c(cond), c(s),
                                           (' – success "%s"' % msg) if msg else ''))
w('''
Page 110001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions (page 1100)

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
JavaScript actions: **none**. Page 110001 has the f345 search DAs (SEARCH, SEARCH KEY-ENTER, CLEAR WHEN-BUTTON-PRESSED, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|''')
for name, text, s in g.MESSAGES:
    w('| `%s` = "%s" | APEX error handler (constraint) | %s |' % (name, text, s))
w('''| 18-43 (`FORMS_APX.ARABIC_MESSAGE`) | `SHIP_CD_VALIDATION` | SHIP_CD WHEN-VALIDATE-ITEM |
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
''')
L.append(open(os.path.join(ROOT, 'work', 'SPSS1100', 'step03', 'trace.md'), encoding='utf-8').read())
os.makedirs(os.path.join(ROOT, 'analysis', 'SPSS1100'), exist_ok=True)
open(os.path.join(ROOT, 'analysis', 'SPSS1100', 'SPSS1100_apex_page_spec.md'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
print('written analysis/SPSS1100/SPSS1100_apex_page_spec.md', sum(x.count('\n') + 1 for x in L), 'lines')
