# -*- coding: utf-8 -*-
"""
build_spec.py - renders analysis/SPSS1900/SPSS1900_apex_page_spec.md from the design data of
scripts/gen_apex_spss1900.py (ITEMS, HIDDEN, LOVS, MESSAGES, VALIDATIONS, PROCESSES, DAS, SEARCH_SQL) and the
traceability of work/SPSS1900/step03/trace.md (run build_trace.py first). Cloned from work/SPSS1800/step03/build_spec.py.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1900/step03/build_spec.py
"""
import os, sys, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
spec = importlib.util.spec_from_file_location('g', os.path.join(ROOT, 'scripts', 'gen_apex_spss1900.py'))
g = importlib.util.module_from_spec(spec)
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
spec.loader.exec_module(g)

def c(v):
    return '–' if v in (None, '') else str(v).replace('|', '\\|').replace('\n', ' ')

def action_text(a):
    if a['action'] == 'FOS':
        return 'FOS `%s` (submit %s%s)' % (a['code'], ', '.join(a['submit']),
                                          '; return %s' % ', '.join(a['ret']) if a['ret'] else '')
    if a['action'] == 'NATIVE_CLEAR':
        return 'Clear `%s`' % a['items']
    return a['action']

L = []
w = L.append
w('''# SPSS1900 – APEX 21.2 Page Specification (step 03)

- **Form:** SPSS1900 (module `SPSS1900`, title "CR1989", no module description) – متغيرات رسوم الأرضيات (table
  `STRG_FEES_SETTINGS` by port; Arabic title = assumption, inventory §15 #1)
- **Application:** **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`); reuses the page group
  `SPSS` of the SPSS1100 export; creates the LOVs `LOV_SD_PORTS` (first use in 203530) and `LOV_FIELD_DATATYPE`
- **Package:** `SPSS1900` version 001 (`plsql/SPSS1900/`), logic report `analysis/SPSS1900/SPSS1900_logic_extraction.md`;
  no change to `LOV_APX` (existing functions `LOV_SD_PORTS`, `REFERENCE_CODES`) / `FORMS_APX`
- **Standard:** f345 (`apex/Reference/f345.sql`), CLAUDE.md §4a–§4d, `docs/f345_reference_standard.md`
- **Design data:** `scripts/gen_apex_spss1900.py`; this file is rendered from it by `work/SPSS1900/step03/build_spec.py`,
  the traceability (§14) and `registry/SPSS1900_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-29 by Claude Code.

## 0. Decisions that shape the page

| # | Decision | Reason / source |
|---|---|---|
| 1 | **One record per page.** The Forms block shows 10 settings of the port chosen in the control block `SC_PORTS`; page 1900 is a native **Form** region on one setting (key **ROWID** = `P0_PAGE_PK`), the search page **190001** lists the settings, filtered by port, and opens one | user decision 2026-11-29 for multi-record code tables (SPSS1200 – SPSS1800): the page 0 toolbar CREATE / SAVE / DELETE works on one key |
| 2 | **SC_PORTS.PORT_CD = item `P1900_PORT_CD` on the column PORT_CD** (Popup LOV `LOV_SD_PORTS`, required) + `P1900_PORT_NAME` (Display Only); on page 190001 it is the port filter `P190001_PORT_CD` (empty = every port, as the WHERE clause `... OR :SC_PORTS.PORT_CD IS NULL`) | PRE-INSERT / PRE-UPDATE copy SC_PORTS.PORT_CD into the row, the WHERE clause filters by it; the hidden STRG_FEES_SETTINGS.PORT_CD has no other role |
| 3 | Main page **1900** `SPSS1900`, search page **190001** `SPSS1900_SEARCH` (modal 1800×800), page group `SPSS` (id 8110000000010, from SPSS1100) | f345 standard §3; application plan |
| 4 | Operations `i:u:d`; `STRG_FEE_STNG_ISN` is a Hidden column filled by process `PRE-INSERT` (`GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'STRG_FEE_STNG_SEQ')`) | block comment (ISN SEL only), PRE-INSERT |
| 5 | START_DATE / END_DATE → **Date Picker** (`NATIVE_DATE_PICKER_JET`, format `DD-MM-YYYY` = Forms mask); the package takes DATE parameters, the page passes `TO_DATE(:P1900_X, 'DD-MM-YYYY')` | Forms calendar KEY-LISTVAL / KEY-F4 (intrface) |
| 6 | Pop list → Select List `SETTING_DATATYPE` on `LOV_FIELD_DATATYPE` (CG_REF_CODES FIELD_DATATYPE), required, no null entry, default 1; check box `REC_STATUS` → Checkbox (1 / 0, default 1) | CGDV$POPULATE_DYNAMIC_LISTS; item properties |
| 7 | Item triggers → DA (FOS, CLAUDE.md §4a) + validation at save: `SETTING_NAME` (English characters, UPPER), `START_DATE` / `END_DATE` (end before start: one validation `END_DATE VALIDATION`, the same condition), `SETTING_VALUE` (digits / date by data type; dd-mm-yyyy). The name / port / start date duplicate is a **warning** (`FORMS_APX.MESSAGE`, as Forms PUSH 'W'); at save the unique key `OCO_4790756` refuses it (Text Message) | WHEN-VALIDATE-ITEM triggers, CGUV$CHK_OCO_4790756 |
| 8 | `SETTING_VALUE_VALIDATION` also accepts the stored form dd-mm-yyyy (Forms checks a changed item only; APEX validates every submit) | **deviation, inventory §15 #3** |
| 9 | `PRE-UPDATE`: a setting with START_DATE before SYSDATE cannot be changed (`SPSS1900.PRE_UPDATE`, kept with SYSDATE) | STRG_FEES_SETTINGS.PRE-UPDATE |
| 10 | Delete = page 0 DELETE (f345 Confirm) → `Process form - DELETE` → `P0_PAGE_PK` cleared; no check in the form | FORM.KEY-DELREC (NIB.KEY_DELREC) |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| SC_PORTS | control block: port code (LOV form LOV_SD_PORTS), LOV button, port name | item `P1900_PORT_CD` / `P1900_PORT_NAME` of the record; port filter region `SC_PORTS` on page 190001 – decision 2 |
| STRG_FEES_SETTINGS | base table, 10 records shown, insert / update / delete, WHERE = port, ORDER BY SETTING_NAME, START_DATE | Form region on page 1900 (one record) + search IG on page 190001 – decision 1 |
| TITLE, EDI_MSG, LSIDE, TOOLBAR | OLB / NIB frame | f345 page template, hero region, page 0 toolbar, FUNCS drawer; EDI ticker dropped |

## 2. Pages

| Page | Name / alias | Mode | Template / class | Source |
|---|---|---|---|---|
| 1900 | SPSS1900 / SPSS1900 | Normal, protection C, Warn on Unsaved Changes = Yes | Zatca-Minimal_No_Navigation, `zf` | window CGSO$WINDOW_1, canvas CG$PAGE_1 |
| 190001 | SPSS1900_SEARCH / SPSS1900-SEARCH | Modal 1800×800, protection C | theme dialog, `zf` | SC_PORTS + Enter-Query / Execute-Query (page 0 SEARCH) |

## 3. Regions

| Page | Region (static id) | Type / template | Source |
|---|---|---|---|
| 1900 | الهيدر (`STRG_FEES_SETTINGS_HERO`) | Static HTML, `cg-hero`, icon `fa-sliders`, title `&P1900_HERO_TITLE.` (default "%s") | OLB block TITLE |
| 1900 | %s (`STRG_FEES_SETTINGS`) | Form, table `STRG_FEES_SETTINGS`, ROWID, `i:u:d`, Interactive Report template, `zatca-forms cg-form cg-card` | blocks SC_PORTS + STRG_FEES_SETTINGS |
| 190001 | بحث (`SC_PORTS`) | Static, port `P190001_PORT_CD` (Popup LOV) + text `P190001_SEARCH` + buttons SEARCH / CLEAR | SC_PORTS + Enter-Query criteria |
| 190001 | %s (`STRG_FEES_SETTINGS_SEARCH`) | read-only IG, lazy loading, every row on opening (process `CLEAR SEARCH`); link `SETTING_NAME` → page 1900 | block query (port filter, ORDER BY) + port name and list meanings |

Search grid query (Page Items to Submit `P190001_PORT_CD,P190001_SEARCH`):

```sql''' % (g.TITLE, g.TITLE, g.TITLE))
w(g.SEARCH_SQL)
w('''```

## 4. Items (page 1900)

Canvas order. `PORT_NAME` is a non-database Display Only item set by the FOS of `PORT_CD WHEN-VALIDATE-ITEM` and by the
Before Header process of the same name (as SPSS1700 `CRTY_ARBC_NAME`); every database item is entered by the user, so no
readonly Text Field is needed (CLAUDE.md §4c 3b).

| Item | Type | Label | Column | Required | LOV / default | Source |
|---|---|---|---|---|---|---|''')
for name, col, kind, label, dt, newline, span, x in g.ITEMS:
    lov = x.get('lov')
    if x.get('default'):
        lov = '%s, default %s' % (lov or '–', x['default'])
    if x.get('mask'):
        lov = 'format %s' % x['mask']
    w('| `P1900_%s` | %s | %s | %s | %s | %s | %s |' % (
        name, kind.replace('NATIVE_', ''), c(label), c(col), 'Yes' if x.get('req') else '–', c(lov), c(x['src'])))
w('''
Not displayed:

| Item | Type | Column | Source |
|---|---|---|---|''')
for name, col, dt, kind, mask, vp, s in g.HIDDEN:
    w('| `P1900_%s` | %s%s | %s | %s |' % (name, kind.replace('NATIVE_', ''), ', protection S (URL)' if name in g.URL_ITEMS else '',
                                         c(col), c(s)))
w('''
Page 190001: `P190001_PORT_CD` (Popup LOV `LOV_SD_PORTS`, optional = every port), `P190001_SEARCH` (text over all columns).

## 5. Buttons

| Button | Region | Action | Source |
|---|---|---|---|
| SEARCH, CLEAR | 190001 criteria | Defined by Dynamic Action | Execute-Query / CLEAR_ALL |

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK come from the page 0 toolbar (f345); DELETE has the f345 Confirm
action. The Forms LOV button `SC_PORTS.BUTT` is the Popup LOV button of `P1900_PORT_CD`.

## 6. LOVs

| LOV | Query | Used by | Source |
|---|---|---|---|''')
for name, call_text, cols, s in g.LOVS:
    used = [('`P1900_%s`' % n) for n, col, kind, label, dt, nl, sp, x in g.ITEMS if x.get('lov') == name]
    if name == 'LOV_SD_PORTS':
        used.append('`P190001_PORT_CD`')
    w('| `%s` (new in 203530) | `return %s;` | %s | %s |' % (name, call_text, ', '.join(used), c(s)))
w('''
`LOV_APX.LOV_SD_PORTS` returns active ports (`PORT_STATUS = 1`) of the application item `P_PORT_TYPE` (all types when it is
empty) – the same function and parameter as the IMPR pages; no LOV_APX change.

## 7. Validations (page 1900)

| Validation | Item | Code | Condition | Source |
|---|---|---|---|---|
| (native) Value Required | `P1900_PORT_CD`, `P1900_SETTING_NAME`, `P1900_SETTING_DESCRIPTION`, `P1900_START_DATE`, `P1900_SETTING_DATATYPE`, `P1900_SETTING_VALUE` | – | – | Required = true (Forms Required) |''')
for name, item, code, cond, src_ in g.VALIDATIONS:
    w('| %s | `P1900_%s` | `%s` | `%s` | %s |' % (name, item, code, cond, c(src_)))
w('''
A duplicate name / port / start date is refused by the unique key `OCO_4790756` at save (Text Message, as Forms ON-ERROR).

## 8. Processes (page 1900, f345 standard §6)

| Point | Seq | Name | Code | Condition | Source |
|---|---|---|---|---|---|''')
for point, seq, name, code, cond, s, msg in g.PROCESSES:
    kind = 'NATIVE_FORM_DML' if code == g.FORM_DML else ('NATIVE_FORM_INIT' if name == 'Initialize form' else None)
    w('| %s | %d | %s | %s | %s | %s%s |' % (point, seq, name, kind or ('`%s`' % code if code else '–'), c(cond), c(s),
                                           (' – success "%s"' % msg) if msg else ''))
w('''
Page 190001: Before Header process `CLEAR SEARCH` (Clear Session State of the page, `scripts/search_page.py`).

## 9. Computations

None.

## 10. Dynamic Actions

| Page | DA | Event / element | Client condition | Actions | Source |
|---|---|---|---|---|---|''')
for name, event, sel, cond, init, acts, src_ in g.DAS:
    w('| 1900 | %s | %s `%s` | %s | %s | %s |' % (name, event, sel[1], cond[0] if cond else '–',
        '; '.join(action_text(a) for a in acts), c(src_)))
w('''| 190001 | PORT_CD KEY-NEXT-ITEM | change `P190001_PORT_CD` | – | Refresh the grid | SC_PORTS.PORT_CD.KEY-NEXT-ITEM → WHEN-NEW-BLOCK-INSTANCE EXECUTE_QUERY |

The KEY-LISTVAL "may the LOV be shown" checks of items without LOV, the calendars (KEY-LISTVAL / KEY-F4 of the dates),
KEY-NEXT-ITEM of page 1900 and KEY-DUPREC are dropped. JavaScript actions: **none**. Page 190001 also has the f345 search
DAs (SEARCH, SEARCH KEY-ENTER, CLEAR WHEN-BUTTON-PRESSED – clears port and text, Hide).

## 11. Alerts and messages

| Text Message / text | Where | Source |
|---|---|---|''')
for name, text, s in g.MESSAGES:
    w('| `%s` = "%s" | APEX error handler (constraint) | %s |' % (name, text, s))
w('''| "يوجد سجل بنفس القيمه START_DATE,PORT_CD,SETTING_NAME" (warning) | `SETTING_NAME_VALIDATE_ITEM`, `START_DATE_WHEN_VALIDATE_ITEM` (FORMS_APX.MESSAGE) | CGUV$CHK_KEYS_ON_VAL_FLD (MSGGETTEXT 6, PUSH 'W') |
| "فضلا .. يجب إدخال اسم المتغير باللغة الانجليزية" | `SETTING_NAME_VALIDATION` | SETTING_NAME.WHEN-VALIDATE-ITEM |
| "تاريخ البداية اكبر من تاريخ النهاية" | `START_DATE_VALIDATION`, `END_DATE_VALIDATION` | START_DATE / END_DATE WHEN-VALIDATE-ITEM |
| "يسمح بإدخال الارقام فقط", "صيغة إدخال التاريخ خاطئة", "يوم خارج المدي", "شهر خارج المدي" | `SETTING_VALUE_VALIDATION` | SETTING_VALUE.WHEN-VALIDATE-ITEM |
| "لا يمكن التعديل علي هذا المتغير...تاريخ البداية أقل من تاريخ اليوم " + name | `PRE_UPDATE` | STRG_FEES_SETTINGS.PRE-UPDATE |
| "هل أنت متأكد من عملية الحذف" | page 0 DELETE Confirm (f345) | FORM.KEY-DELREC (NIB) |

## 12. Branches and navigation

| Branch | Point | Target | Source |
|---|---|---|---|
| SPSS1900 - stay in the form | After Processing | page 1900 with the success message (`P0_PAGE_PK` kept, set AFTER INSERT, cleared AFTER DELETE) | Forms stays on the block after COMMIT |
| search link | – | `f?p=&APP_ID.:1900:&SESSION.::&DEBUG.:1900:P0_PAGE_PK:&ROW_ID.` (ROW_ID URL-safe) | Execute-Query |

No other form calls SPSS1900 (menu only) and no other SPSS form reads STRG_FEES_SETTINGS.

## 13. Shared components and security

Reused from f345 (application 203530): theme 42 / ZATCA Forms, page 0 (`P0_ACTIONS`, `P0_PAGE_PK`, DELETE Confirm, FUNCS
drawer, NUMBER ONLY), application items `P_CURR_PORT_CD`, `P_PORT_TYPE`, `SYS_ANAME`, `APP_ERROR_HANDLER`. Reused from the
SPSS1100 export: page group `SPSS`. New: LOVs `LOV_SD_PORTS`, `LOV_FIELD_DATATYPE`, Text Messages `SFS_PK`, `OCO_4790756`.
No application item, authorization scheme or page 0 change.

Security (CLAUDE.md §8): the form has no role check of its own (no KEY_CONTROL); the page is opened through the
application's privileges. Any active port can be chosen, as in Forms (inventory §15 #5); the sequence uses the user's
port `P_CURR_PORT_CD`. No authorization scheme is generated.

## 14. Traceability (every Forms object)
''')
L.append(open(os.path.join(ROOT, 'work', 'SPSS1900', 'step03', 'trace.md'), encoding='utf-8').read())
os.makedirs(os.path.join(ROOT, 'analysis', 'SPSS1900'), exist_ok=True)
open(os.path.join(ROOT, 'analysis', 'SPSS1900', 'SPSS1900_apex_page_spec.md'), 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
print('written analysis/SPSS1900/SPSS1900_apex_page_spec.md', sum(x.count('\n') + 1 for x in L), 'lines')
