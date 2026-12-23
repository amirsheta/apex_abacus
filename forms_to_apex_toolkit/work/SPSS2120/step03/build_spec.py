# -*- coding: utf-8 -*-
"""
build_spec.py - renders analysis/SPSS2120/SPSS2120_apex_page_spec.md from the design data of scripts/gen_apex_spss2120.py
(+ the decisions below and work/SPSS2120/step03/trace.md). Re-run after a design change (and build_trace.py first).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2120/step03/build_spec.py
"""
import os, re, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
spec = importlib.util.spec_from_file_location('g', os.path.join(ROOT, 'scripts', 'gen_apex_spss2120.py'))
g = importlib.util.module_from_spec(spec)
spec.loader.exec_module(g)

def c(v):
    return '–' if v in (None, '') else str(v).replace('|', '\\|').replace('\n', ' ')
def code(v):
    return '–' if not v else '`%s`' % str(v).replace('|', '\\|').replace('\n', ' ').replace('`', "'")

L = []
W = L.append
W('''# SPSS2120 – APEX 21.2 Page Specification (step 03, phases 1 and 2)

- **Form:** SPSS2120 (Designer module) – تفاصيل المانفيست: manifest header `VSSL_MFSTS` (query only), details `VSSL_BLS`
  (البوالص), `VSSL_CNTNRS` (الحاويات), `VSSL_BL_ITEMS` (الأصناف), `BL_OWNER` (المالك, table BL_OWNERS)
- **Application:** **203530** (SPSS, built from f345); page group `SPSS` (SPSS1100 export); reuses %s; creates %d LOVs,
  %d Text Messages and %d application items (§6, §11, §13)
- **Package:** `SPSS2120` **002** (`plsql/SPSS2120/`; 001 = phase 1 in `rollback/SPSS2120/v001/`), logic report
  `analysis/SPSS2120/SPSS2120_logic_extraction.md`; `LOV_APX` **010** (009: 7 new functions, `LOV_SEA_FRGN_PORTS` renamed
  `SEA_FOREIGN_PORTS`; 010: `LOV_OPEN_MANIFESTS`, `LOV_MULTI_CNTNRS`, `LOV_MULTI_BL_ITEMS`); `FORMS_APX` unchanged; the SPSS2110
  list dialog 9003 LOV_VSSL_BLS gets the parameter `P_OWNER_NBR` (generator of SPSS2110)
- **Design data:** `scripts/gen_apex_spss2120.py`; this file is rendered from it by `work/SPSS2120/step03/build_spec.py`,
  the traceability (§14) and `registry/SPSS2120_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-30 by Claude Code (phase 1 and phase 2 the same day).

## 0. Decisions that shape the pages

| # | Decision | Reason / source |
|---|---|---|
| 1 | **Lists + modal forms** (user decision 2026-11-30): page **2120** = query-only manifest header + Tabs Container CG$M_TAB_1 with four **read-only** IGs; the link column of a grid row or an add button opens the modal **Form dialog** of the block: **212002** VSSL_BLS (with the five CG$TAB_1 sub-tabs), **212003** VSSL_CNTNRS, **212004** VSSL_BL_ITEMS, **212005** BL_OWNER. A dialog saves one record (Forms single-record blocks) and closes; page 2120 refreshes its grids | inventory 15 #1 |
| 2 | **Two phases** (user decision 2026-11-30). Phase 1 = manifest choice + the four blocks (queries, validations, LOVs, PRE / POST DML, read-only rules). Phase 2 = the 27 EXEC_FUNS functions (CRCT_*, SUP_*, TRNFR_BL_TO_ANTHR_MFST, RE_EXPORT_BILL, X-ray cancel, BL split, reports), ADJ_FUNS, the DSP_* lists, EDI timer | inventory 15 #2 |
| 3 | Search page **212001** `SPSS2120_SEARCH` (modal 1800×800, every row on opening, CLEAR SEARCH); component ids with the SPSS prefix 8 (`821200…`, `82120010…`, `82120020…` …) because pages 2120 / 212001 exist in 202530 (IMPR2120) | f345 standard §3 |
| 4 | Header VSSL_MFSTS = native Form region, **query only** (no DML process; page 0 DELETE runs `PRE-DELETE`, which refuses); MFST_NBR typed: FOS `MFST_NBR_WHEN_VALIDATE_ITEM` → `Y` Submit `EXECUTE_QUERY`, `M` the search dialog (LOV form LOV_VSSL_MFSTS) | MFST_NBR.KEY-NEXT-ITEM |
| 5 | Manifest key = `P0_PAGE_PK` (ROWID). f345 `SCREEN ENTRY RESET` clears it on entering another page; the dialogs keep it with the After Header process **`G_LAST_PAGE KEEP`** (`:G_LAST_PAGE := 2120`, as IMPR1110 111002) and read the manifest from it (package `manifest(P_PAGE_PK)`) | f345 application process |
| 6 | "Current BL" (`:VSSL_BLS.BL_SEQ`, Copy Value From of VSSL_BL_ITEMS) = the BL row selected in the BL grid: DA `VSSL_BLS SELECTION CHANGE` sets `P2120_BL_SEQ` (session state by an empty FOS) and refreshes the items grid; the dialogs copy it (`CURRENT BL` → `P2120nn_CURRENT_BL_SEQ`). Adding an item without a current BL is refused (`OPEN_DIALOG`, GO_BLOCK('VSSL_BLS') of WHEN-NEW-RECORD-INSTANCE) | VSSL_BL_ITEMS WHERE / WNRI |
| 7 | Layout by manifest type (SETUP_MNSFT_TYPE, DISABLE_PTROL, DISABLE_IMP) = region / item display conditions on MFST_TYPE; labels (CTRY_CD, FRGN_PORT_CD, DLVRY_PORT_CD, APP_NBR, APP_DT) = hidden label items computed Before Header (`&P212002_CTRY_LABEL.`) | SET_ITEM_PROPERTY VISIBLE / PROMPT_TEXT |
| 8 | Record rules (WHEN-NEW-RECORD-INSTANCE: MAKE_BLOCK_QUERY_ONLY, MAKE_FIELD_ENTRABLE, insert / update / delete allowed) = one member `<BLOCK>_NEW_RECORD_INSTANCE` per dialog returning Y / N flags (`INSERT_ALLOWED`, `UPDATE_ALLOWED`, `DELETE_ALLOWED`, `<ITEM>_LOCKED`, `<ITEM>_VISIBLE`); item Read Only conditions and dialog button conditions test them | CLAUDE.md §4c 1 |
| 9 | Add buttons on page 2120 (one per block, region DETAILS_ACTIONS): FOS `SPSS2120.OPEN_DIALOG` checks and returns the dialog URL, one line opens it; shown when `P2120_DETAILS_INSERT = Y` (`DETAILS_INSERT_ALLOWED`: port type 2, EDI manifest of an agent user) | CREATE_RECORD in the block |
| 10 | Caller parameters (SPSS2110 CD20_OPEN_DTLS_FRM) = new application items `P_MFST_PORT_CD`, `P_MFST_NBR`, `P_MFST_DT`, `P_MFST_STAT`, read once by `PARAMETERS ENTRY` (P_MFST_STAT <= 1 → 18-810) and cleared; menu parameter `P_MOSAFANEH` = new application item (menu link). set by SPSS2110 003 `open_module` (inventory 15 #3) | f345 reset clears page items |
| 11 | BL_STA_CD is display only: PNLTY_STA.WHEN-VALIDATE-ITEM (status 11 / 1) runs in `VSSL_BLS_PRE_INSERT` / `PRE_UPDATE` (`P_BL_STA_CD IN OUT`) | readonly rule (no DA sets a Display Only item) |
| 12 | Database items that are not entrable = readonly Text Fields (`readonly_text.py`); entrable rules = Read Only conditions; no Disable / Enable | user rules 2026-11-26 |
| 13 | KEY-DELREC confirmations = Text of `P2120nn_DELETE_CONFIRM` (computed; VSSL_CNTNRS with one X-ray inspection asks the Forms USR_CONFIRM question); BL_OWNER PRE-UPDATE 18-283 confirmation before SAVE when the owner has BLs (`SAVE_CONFIRM`) | STR.DispAlert / DISPARBMSG CONFIRM |
| 14 | No ORDER BY in the IG queries: block ORDER BY → column sorting of the PRIMARY report (`ig_sort.py`) | user request 2026-11-30 |
| 15 | No COMMIT in the package; MAFAME (EDI change capture) switched on in PRE-* and off in POST-* (`DISABLE_MAFAME`) of the same request | CLAUDE.md §7 |
| 16 | JavaScript: one-line actions only – `apex.navigation.redirect` (dialog URL), `apex.navigation.dialog` (search dialog), IG selection Set Value expression, success message after a dialog closes, the oil 18-885 alert condition | CLAUDE.md §4c 2 |
| 17 | **Functions on the drawer of page 2120** (user decision 2026-11-30): the f345 list *Page Functions* matches the page name and fires the events of that page, so the functions run on page 2120, never inside the dialogs. A function works on the rows selected in the grids (`P2120_BL_SEQ`, `P2120_CNTNR_SEQ`, `P2120_ITEM_BL_SEQ` / `P2120_ITEM_SEQ`, `P2120_OWNER_NBR`); the Forms current block (topmost tab, `CURR_BLOCK` of ADJ_FUNS) = the grid clicked last (`P2120_CURRENT_BLOCK`) | inventory 15 #7 |
| 18 | The drawer is filtered at manifest level (`SPSS2120.ADJ_FUNS` → `P2120_ADJ_FUNS`: tabs shown by type, ALLOW_BILL_TRANSFORM, X-ray gate); the record rules of ADJ_FUNS and the checks of EXEC_FUNS run when the function is chosen (`CHECK_FUNCTION`, Forms message; APEX-only «هذه الوظيفة غير متاحة للسجل المختار» for a record ADJ_FUNS disables) | the drawer is built with the page |
| 19 | One DA per code on its custom event: FOS `CHECK_FUNCTION` (returns the Forms CONFIRM question) + one line that confirms and triggers `FUNCTION_CONFIRMED`; DA `FUNCTION CONFIRMED`: FOS `CALL_FUNCTION` → `P2120_CALL_TARGET` = SUBMIT (process `EXECUTE-FUNCTION` → `EXEC_FUNS`), REDIRECT (list dialog, module page, the record dialog in the function mode), `_blank` (ARD report), SUPPORT (dialog 9001), NONE | SPSS2110 phase 2 pattern |
| 20 | Support / correction functions (CRCT_*, SUP_CHNG_*, CD20, CRCT_CNTNR_WT): SUPPORT_ENTRY 9001 first; on its close with a letter (`G_LETTER_NBR`) `CHOSEN_DIALOG` opens the record dialog with `P2120nn_CHOSEN_FUN`; `FUNCTION MODE` opens only the field(s) of the function (`FUNCTION_ITEMS`, `FUNCTION_ONLY` – every editable item's Read Only condition tests them); its SAVE gives PRE-UPDATE the function and the letter (journal, activity 34 / 35 / 48 / 49 / 50 / 63 / 65 / 66, container 4 / 5 / 6, item 25-1 … 25-5, BL 36) | `:<BLOCK>.CHOSEN_FUN`, WHEN-NEW-RECORD-INSTANCE |
| 21 | Functions that need data entered in the record run from the dialog in their mode with their own button: BL_DECOMP (DECOMP_BLS, then one round per new BL with a Checkbox Group of the items – collection `COLLECTION_BL_DECOMP`), CD_04453 (X-ray reason items of the BL / container), TRNFR_BL_TO_ANTHR_MFST / RE_EXPORT_PAYMENT (Popup LOV `LOV_OPEN_MANIFESTS` in place of LOV form LOV_VSSL_MFSTS; RE_EXPORT without a manifest = «للتسديد فقط», the second CONFIRM of the form), CD50 / CD55 (group of items from the new item: Checkbox Group of containers / chassis count), FORCE_SAVE_CNTNR (the save skips CHK_CNTNR_MRK_ENTRY, 18-5-21). CRRCT_CNTNR / CD40_CRCT_BL_UNLD_DT open the record for their correction (`:GLOBAL.CRRCT_CNTNR` 1 / 2, `:GLOBAL.BL_UNLD_DT`) | CALL_FORM of multi-select LOV forms |
| 22 | Display lists: CD10 → **9006** LOV_CNTNR_BLS, CD30 → **9007** LOV_BL_CNTNRS, SHOW_BL_INSTS → **9008** LOV_BL_INSTS (new read-only dialogs, as 9002 – 9005), CD60_DSP_OWNR_BLS / _CNTNRS → **9003** LOV_VSSL_BLS with `P_OWNER_NBR`; modules CD45_OPEN_JRNLS_FRM / OPEN_BL_ACTNS_FRM = the page named like the module (message when not converted); ISSUE / PRINT_SHORT_CERTFY: VSSL_BL_SHORTAGES row, then the ARD report of the module (report TODO) | TMPLT EXECUTE_FUNCTION |
| 23 | The data a function changes in the record and commits (BL_STG_CD, BL_STA_CD, CNTNR_STA_CD) also runs the block PRE-UPDATE of that commit: contractor 18-406, MAFAME, activity 18-4-2 / 18-5-2 (`bl_function_commit` / `cntnr_function_commit`); CRRCT_BL logs 18-4-5 in place of 18-4-2 (`:GLOBAL.BL_CRRCT`) | Forms COMMIT of a changed record |
| 24 | **Forms v19 (XML updated 2026-12-23)**: CG$TAB_1 pages 4 / 5 swapped in the form (tab 4 = المشتري, shown for types 3 / 5 by DISABLE_PTROL; tab 5 = نوع البيان, hidden for type 4) and tab 1 is «بلد الشحن»; HAWKMA: PU VALIDATE_HAWKMA gone, HAWKMA.IS_HAWKAMA_CNTNR_COMPLT per container of the BL items (POST-QUERY flag / BILL_TYPE 3 / 5 = مسافنة; PRE-INSERT, PRE-UPDATE, EXEC_FUNS refuse «لا يمكن إتمام الخدمة البوليصة تحت الإجراء الجمركي»); ENDORSEMENT list from CG_REF_CODES ENDORSEMENT_STATS (`LOV_ENDORSEMENT_STATS`); version badge 19 (form_version.py override removed). Package SPSS2120 007 | Forms v19 diff |
| 25 | **Open (v19)**: new block **MFST_ROUTES** (query-only, canvas CG$PAGE_2 in the Designer window WINDOW, no relation, no GO_BLOCK / button) – not converted until the user decides; **BL_OWNER.OWNER_NBR** is enterable on insert in v19 (KEY-NEXT-ITEM re-queries that owner, PRE-INSERT still numbers it) – dialog 212005 keeps it display only (the grid row link is the APEX way to open an owner) | Forms v19 diff |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| VSSL_MFSTS | base table, single record, master (query only here) | Form region on page 2120 (query only), search IG on 212001 |
| VSSL_BLS | base table, single record, 79 items, tab canvas CG$TAB_1 | read-only IG on 2120 + Form dialog 212002 with Tabs Container |
| VSSL_CNTNRS | base table, single record | read-only IG on 2120 + Form dialog 212003 |
| VSSL_BL_ITEMS | base table, single record, items of the current BL | read-only IG on 2120 + Form dialog 212004 |
| BL_OWNER | base table BL_OWNERS, single record | read-only IG on 2120 + Form dialog 212005 |
| TITLE, EDI_MSG, LSIDE, TOOLBAR, CG$CTRL | OLB / Designer frame | f345 page template, hero, page 0 toolbar, FUNCS drawer (phase 2) |

## 2. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2120 | SPSS2120 / SPSS2120 | Normal, protection C | window CGSO$WINDOW_1 (CG$PAGE_1, CG$M_TAB_1) |
| 212001 | SPSS2120_SEARCH / SPSS2120-SEARCH | Modal 1800×800 | Enter-Query / LOV form LOV_VSSL_MFSTS |
''' % (', '.join('`%s`' % n for n in g.REUSED_LOVS), len(g.LOVS), len(g.MESSAGES), len(g.APP_ITEMS)))
for d in g.DIALOGS:
    W('| %d | SPSS2120_%s / SPSS2120-%s | Modal %d×%d, Warn on Unsaved Changes | block %s |'
      % (d['page'], d['block'], d['block'].replace('_', '-'), d['width'], d['height'], d['block']))
for d in g.LIST_DIALOGS:
    W('| %d | %s / %s | Modal %d×600, read-only IG + PB_CANCEL | LOV form %s (%s) |'
      % (d['page'], d['form'], d['form'].replace('_', '-'), d['width'], d['form'], c(d['caller'])))

W('\n## 3. Regions and grid queries\n')
W('### Page 2120\n')
W('| Region (static id) | Parent | Type | Shown when |')
W('|---|---|---|---|')
W('| الهيدر (VSSL_MFSTS_HERO) | – | Static, cg-hero | always |')
W('| المانفيست (VSSL_MFSTS) | – | Form on VSSL_MFSTS, ROWID, query only | always |')
W('| إضافة (DETAILS_ACTIONS) | – | Static (add buttons) | `P0_PAGE_PK` not null |')
W('| %s (CG_M_TAB_1; Forms canvas CG$M_TAB_1) | – | Tabs Container, simple tabs | `P0_PAGE_PK` not null |' % g.TITLE)
for gr in g.GRIDS:
    W('| %s (%s) | CG_M_TAB_1 | read-only IG, link column → %d | %s |' % (gr['title'], gr['block'], gr['page'], code(gr['display'])))
for gr in g.GRIDS:
    W('\n**%s** – %s. Page Items to Submit: `%s`. Columns: %s.\n' % (
        gr['block'], c(gr['src']), gr['items'], ', '.join('%s%s' % (col, ' (%s)' % h if h else '') for col, h, dt, kd in gr['cols'])))
    W('```sql\n%s\n```' % gr['sql'])
W('\n### Page 212001\n\nRead-only IG `VSSL_MFSTS_SEARCH`, link `MFST_NBR` → page 2120 with `P0_PAGE_PK` = URL-safe ROWID.\n')
W('```sql\n%s\n```' % g.SEARCH_SQL)
W('\n### Dialogs 212002 – 212005\n')
W('| Page | Region (static id) | Type | Shown when |')
W('|---|---|---|---|')
for d in g.DIALOGS:
    W('| %d | %s (CTRL_BLK) | Static hero: CREATE / SAVE / DELETE / CANCEL | always |' % (d['page'], d['title']))
    W('| %d | المانفيست (VSSL_MFSTS) | Static: manifest keys of the row | always |' % d['page'])
    W('| %d | %s (%s) | Form on %s, ROWID, i:u:d | always |' % (d['page'], d['title'], d['block'], d['table']))
    if d['tabs']:
        W('| %d | تفاصيل البوليصة (CG_TAB_1; Forms canvas CG$TAB_1) | Tabs Container, simple tabs | always |' % d['page'])
        for t, sid, name, cond in d['tabs']:
            W('| %d | %s (%s; Forms tab page %s) | Static tab page, Blank with Attributes | %s |' % (d['page'], name, sid, sid.replace('CG_', 'CG$'), code(cond) if cond else 'always'))

W('\n## 4. Items\n')
def item_rows(pg, items, hidden):
    W('| Item | Region | Type | Label | Column | Required | LOV | Read Only when | Shown when | Source |')
    W('|---|---|---|---|---|---|---|---|---|---|')
    for region, name, col, kind, label, dt, newline, span, x in items:
        W('| P%d_%s | %s | %s | %s | %s | %s | %s | %s | %s | %s |' % (
            pg, name, region.split(':')[-1], kind.replace('NATIVE_', ''), c(label), c(col), 'Y' if x.get('req') else '',
            c(x.get('lov') or x.get('static')), code(x.get('read_only')), code(x.get('display_when')), c(x['src'])))
    W('\nHidden items: ' + ', '.join('`P%d_%s`%s' % (pg, n, ' (default %s)' % d_ if d_ else '') for n, col, dt, vp, d_, s in hidden) + '.\n')
W('### Page 2120\n')
item_rows(g.PG, g.HEADER_ITEMS, g.HEADER_HIDDEN)
for d in g.DIALOGS:
    W('### Page %d (%s)\n' % (d['page'], d['block']))
    item_rows(d['page'], d['items'] + d.get('fun_items', []), d['hidden'])
W('Display Only items that are table columns become readonly Text Fields in the export (`scripts/readonly_text.py`); '
  'Number Fields get the class `number_only` except the decimal items %s.\n' % ', '.join(g.DECIMAL_ITEMS))

W('## 5. Buttons\n')
W('| Page | Button | Action | Condition | Source |')
W('|---|---|---|---|---|')
for b, label, icon, blk, cond, s in g.ADD_BUTTONS:
    W('| 2120 | %s (%s) | DA `%s CREATE-RECORD` | %s | %s |' % (b, label, blk, code(cond + " AND :P2120_DETAILS_INSERT = 'Y'"), c(s)))
W('| 212001 | SEARCH / CLEAR | DA refresh / clear | – | search page |')
for d in g.DIALOGS:
    pg = d['page']
    W('| %d | CREATE | Submit CREATE | `ROW_ID IS NULL AND INSERT_ALLOWED = Y` | %s insert |' % (pg, d['block']))
    W('| %d | SAVE | %s | `ROW_ID IS NOT NULL AND UPDATE_ALLOWED = Y` | %s update |'
      % (pg, 'DA confirm 18-283 + Submit' if pg == g.O else 'Submit SAVE', d['block']))
    W('| %d | DELETE | DA confirm `&P%d_DELETE_CONFIRM.` + Submit DELETE | `ROW_ID IS NOT NULL AND DELETE_ALLOWED = Y` | KEY-DELREC |' % (pg, pg))
    W('| %d | CANCEL | DA Cancel Dialog | – | EXIT |' % pg)

W('\n## 6. Shared LOVs (LOV_APX 009)\n')
W('| LOV | Function call | Columns | Source |')
W('|---|---|---|---|')
for name, sql, cols, s in g.LOVS:
    W('| %s | %s | %s | %s |' % (name, code(sql), ', '.join(x[0] for x in cols) if cols else 'D, R', c(s)))
W('\nReused: %s.\n' % ', '.join(g.REUSED_LOVS))

W('## 7. Validations\n')
W('| Page | Validation | Item | Code | Condition | Source |')
W('|---|---|---|---|---|---|')
for d in g.DIALOGS:
    for name, item, cd, cond, s in d['validations']:
        W('| %d | %s | %s | %s | %s | %s |' % (d['page'], name, c(item), code(cd), code(cond), c(s)))

W('\n## 8. Processes\n')
W('| Page | Point | Seq | Process | Code | Condition | Source |')
W('|---|---|---|---|---|---|---|')
for row in g.PROCESSES:
    point, seq, name, cd, cond, s = row[:6]
    W('| 2120 | %s | %d | %s | %s | %s | %s |' % (point, seq, name, code(cd), code(cond), c(s)))
W('| 212001 | BEFORE_HEADER | – | CLEAR SEARCH | Clear Session State | – | standard 3b |')
for d in g.DIALOGS:
    pg = d['page']
    rows = [('BEFORE_HEADER', 20, 'Initialize form', 'NATIVE_FORM_INIT', None, 'fetch of the row')]
    rows += [('BEFORE_HEADER', seq, n, cd, cond, s) for seq, n, cd, cond, s in d['before']]
    rows += [('AFTER_HEADER', 10, 'G_LAST_PAGE KEEP', ':G_LAST_PAGE := 2120;', None, 'f345 reset')]
    rows += [('AFTER_SUBMIT', seq, n, cd, cond, s) for seq, n, cd, cond, s in d['after'] + d.get('fun_after', [])]
    rows += [('AFTER_SUBMIT', 40, 'Process form', 'NATIVE_FORM_DML', g.DML_REQ, 'DML of the row'),
             ('AFTER_SUBMIT', 90, 'Close Dialog', 'NATIVE_CLOSE_WINDOW + success message', g.DML_REQ, 'COMMIT, back to 2120')]
    for point, seq, n, cd, cond, s in sorted(rows, key=lambda r: (['BEFORE_HEADER', 'AFTER_HEADER', 'AFTER_SUBMIT'].index(r[0]), r[1])):
        W('| %d | %s | %d | %s | %s | %s | %s |' % (pg, point, seq, n, code(cd), code(cond), c(s)))

W('\n## 9. Computations\n')
W('| Page | Item | Expression | Source |')
W('|---|---|---|---|')
for item, expr, s in g.COMPUTATIONS_2120:
    W('| 2120 | P2120_%s | %s | %s |' % (item, code(expr), c(s)))
for d in g.DIALOGS:
    W('| %d | P%d_HIJRI_DATE_FORMAT | `FORMS_APX.HIJRI_DATE_FORMAT` | Hijri items |' % (d['page'], d['page']))
    if d['page'] != g.C:
        W("| %d | P%d_DELETE_CONFIRM | `'%s'` | KEY-DELREC |" % (d['page'], d['page'], g.DELETE_CONFIRM))

W('\n## 10. Dynamic actions\n')
W('| Page | Dynamic action | Event / element | Actions | Source |')
W('|---|---|---|---|---|')
def acts(a_list):
    out = []
    for a in a_list:
        if a['action'] == 'FOS':
            out.append('FOS %s' % code(a['code']))
        elif a['action'] == 'SET_VALUE':
            out.append('Set Value %s' % a['item'])
        elif a['action'] == 'SUBMIT':
            out.append('Submit %s' % a['request'])
        elif a['action'] == 'JS':
            out.append('JS (1 line)')
        elif a['action'] == 'NATIVE_REFRESH':
            out.append('Refresh %s' % a['region'].split(':')[-1])
        else:
            out.append(a['action'].replace('NATIVE_', ''))
        if a.get('when'):
            out[-1] += ' when %s' % c(a['when'][1] or '') + ' ' + c(a['when'][2] or '')
    return '; '.join(out)
for name, ev, sel, cond, init, a_list, s in g.DAS_2120:
    W('| 2120 | %s | %s %s | %s | %s |' % (name, ev, c(sel[-1] if sel else ''), acts(a_list), c(s)))
for d in g.DIALOGS:
    for name, item, a_list, s in d['das']:
        W('| %d | %s | change P%d_%s | %s | %s |' % (d['page'], name, d['page'], item, acts(a_list), c(s)))
    W('| %d | DELETE / CANCEL WHEN-BUTTON-PRESSED, Hide | click / ready | Confirm + Submit DELETE; Cancel Dialog; hide P0_ACTIONS | KEY-DELREC / EXIT |' % d['page'])

W('\n## 11. Text Messages (constraint names, f345 error handler)\n')
W('A constraint whose name another form already uses for its ORA-02292 (delete) text gets the suffix of its error '
  '(`VB_OBYR_FK_02291`): `FORMS_APX` 005 `apex_error_handler` looks up `<constraint>_<ORA code>` first, then '
  '`<constraint>`; APEX allows one Text Message per name and language (WWV_FLOW_MESSAGES$_UQ).\n')
W('| Name | Text | Source |')
W('|---|---|---|')
taken = g.other_message_names()
for name, text, s in g.MESSAGES:
    if name in taken:
        name = '%s_%s' % (name, re.search(r'ORA-(\d{5})', s).group(1))
    W('| %s | %s | %s |' % (name, c(text), c(s)))

W('''
## 12. Navigation

| From | To | How |
|---|---|---|
| menu (P_MFST_TYPE, P_MOSAFANEH) | 2120 | navigation link (TODO menu owner) |
| SPSS2110 CD20_OPEN_DTLS_FRM | 2120 | application items P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT / P_MFST_STAT (set by SPSS2110 003; stage <= 1: 18-810 on 2110) |
| page 0 SEARCH / MFST_NBR (several) | 212001 | f345 search dialog |
| 212001 row link | 2120 | `P0_PAGE_PK` = URL-safe ROWID (decoded by `P0_PAGE_PK CHECK`) |
| 2120 grid link / add button | 212002 – 212005 | modal dialog; `P2120nn_ROW_ID` = URL-safe ROWID (process `ROW_ID FROM URL`) |
| dialog CREATE / SAVE / DELETE | 2120 | Close Dialog → DA `DIALOG CLOSED` refreshes the four grids and shows the message |
| 2120 after EXECUTE_QUERY | 2120 | branch "stay in the form" |

## 13. Application items

| Item | Created by | Source |
|---|---|---|''')
for name, s in g.APP_ITEMS:
    W('| %s | this export | %s |' % (name, c(s)))
W('| P_MFST_TYPE, P_SHPG_AGNT_NBR, P_JOB_ID | SPSS2110 export | menu / login |')
W('| SSO_APP_USER, P_CURR_PORT_CD, P_GLOBAL_V_WS_ID, V_USR_TYPE, P_PORT_TYPE, G_LAST_PAGE | f345 | login / application processes |')

W('\n## 14. Traceability (Forms object → APEX)\n')
W(open(os.path.join(ROOT, 'work', 'SPSS2120', 'step03', 'trace.md'), encoding='utf-8').read())
import re as _re
body = open(os.path.join(ROOT, 'plsql', 'SPSS2120', 'spss2120_body.sql'), encoding='utf-8').read()
def _case(fn):
    seg = body[body.index('FUNCTION %s (p_code' % fn):]
    seg = seg[:seg.index('END %s;' % fn)]
    out = {}
    for m in _re.finditer(r"WHEN p_code IN \(([^)]*)\)\s*(?:THEN)?\s*'?([A-Z_]*)'?", seg, _re.S):
        for code in _re.findall(r"'([A-Z0-9_]+)'", m.group(1)):
            out[code] = m.group(2) or None
    return out
kinds, blocks = _case('function_kind'), _case('function_block')
HOW = {'RUN': 'submit `EXECUTE_FUNCTION` → `EXEC_FUNS`', 'LIST': 'list dialog (`CALL_FUNCTION`)',
       'MODULE': 'page of the module (`CALL_FUNCTION`)', 'REPORT': 'shortage certificate + ARD report (`CALL_FUNCTION`)',
       'LETTER': 'SUPPORT_ENTRY 9001 → `CHOSEN_DIALOG` → dialog with only its field open',
       'DIALOG': 'record dialog in the function mode (`CALL_FUNCTION`, `FUNCTION_MODE`)'}
W('\n## 15. Functions of the side menu (phase 2)\n')
W('| # | Code | Block (current record) | Kind | APEX |')
W('|---|---|---|---|---|')
for i, code_ in enumerate(g.FUNCTIONS, 1):
    kind = kinds.get(code_, 'RUN')
    W('| %d | %s | %s | %s | %s |' % (i, code_, blocks.get(code_, 'VSSL_BLS') or 'VSSL_BLS / VSSL_CNTNRS (current block)', kind,
                                      HOW[kind]))
W("""
CD5_TRNFR2REVIEW is never enabled (ADJ_FUNS disables it in every block, its EXEC_FUNS body is commented out). Not converted
(no source / outside the form): the report module of ISSUE / PRINT_SHORT_CERTFY, the journals and BL-actions forms (message
«لم يتم تحويلها إلى APEX بعد» until they are converted), the EDI message ticker (OLB, dropped as in IMPR1110).
""")

out = os.path.join(ROOT, 'analysis', 'SPSS2120', 'SPSS2120_apex_page_spec.md')
open(out, 'w', encoding='utf-8', newline='\n').write('\n'.join(L) + '\n')
print('written', out, len(L), 'blocks')
