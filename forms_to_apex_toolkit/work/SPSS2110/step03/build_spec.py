# -*- coding: utf-8 -*-
"""
build_spec.py - renders analysis/SPSS2110/SPSS2110_apex_page_spec.md from the design data of scripts/gen_apex_spss2110.py
(+ the decisions below and work/SPSS2110/step03/trace.md). Re-run after a design change.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2110/step03/build_spec.py
"""
import os, sys, importlib.util

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
spec = importlib.util.spec_from_file_location('g', os.path.join(ROOT, 'scripts', 'gen_apex_spss2110.py'))
g = importlib.util.module_from_spec(spec)
spec.loader.exec_module(g)

def c(v):
    return '–' if v in (None, '') else str(v).replace('|', '\\|').replace('\n', ' ')
def code(v):
    return '–' if not v else '`%s`' % str(v).replace('|', '\\|').replace('\n', ' ')

L = []
W = L.append
W('''# SPSS2110 – APEX 21.2 Page Specification (step 03, phases 1 and 2)

- **Form:** SPSS2110 (Designer module, version 6 of 19-06-2025) – vessel manifest المانفيست: header `VSSL_MFSTS`, details
  `MFST_FRAMES` (المحتويات), `VSSL_PSNGR_STATS` (الركاب), `MFST_ROUTES` (مسار الرحلة), `MFST_PCS` (متعهدوا التفريغ)
- **Application:** **203530** (SPSS, built from f345); page group `SPSS` (SPSS1100 export); reuses `LOV_SD_PORTS`,
  `LOV_COUNTRIES`; creates 9 LOVs and 8 application items (§6, §13)
- **Package:** `SPSS2110` **004** (`plsql/SPSS2110/`), logic report `analysis/SPSS2110/SPSS2110_logic_extraction.md`;
  `LOV_APX` raised to **008** (4 new functions); `FORMS_APX` / `SUPPORT_ENTRY` unchanged; ARD reports `SPSS8115_ARD`,
  `SPSS8116_ARD`, `SPSS8680_ARD` (`scripts/gen_ard_spss_reports.py`)
- **Design data:** `scripts/gen_apex_spss2110.py`; this file is rendered from it by `work/SPSS2110/step03/build_spec.py`,
  the traceability (§14) and `registry/SPSS2110_registry.sql` by `build_trace.py`.
- **Produced:** 2026-11-29 (phase 1), 2026-11-30 (phase 2), reviewed 2026-12-03 by Claude Code.

## 0. Decisions that shape the page

| # | Decision | Reason / source |
|---|---|---|
| 1 | Main page **2110** `SPSS2110`, search page **211001** `SPSS2110_SEARCH` (modal 1800×800); component ids with the SPSS prefix 8 (`821100…` page 2110, `82110010…` page 211001) because pages 2110 / 211001 exist in 202530 (IMPR2110) | f345 standard §3; id uniqueness per instance |
| 2 | **Two phases** (user decision 2026-11-29). Phase 1 = header, 4 grids, validations, LOVs, stage functions and SUPPORT_ENTRY functions; phase 2 (2026-11-30) = penalty / excess-BL functions, display lists, reports, module calls (decisions 15 – 20) | inventory 15 #2 |
| 3 | Master VSSL_MFSTS = native **Form** region, key ROWID (= `P0_PAGE_PK`), `i:u` (Delete Allowed = false; page 0 DELETE runs `PRE-DELETE`, which refuses); tab canvas CG$TAB_1 = Tabs Container with three tab-page sub-regions holding Form-region items | block properties |
| 4 | Details = four **editable IGs** in the Tabs Container CG$M_TAB_1, shown once the manifest is stored; IG DML Target Type PL/SQL Code, one `<BLOCK>_SAVE_ROW` call per row (IMPR1140 / SPSS1600 pattern). Block-level "query only" rules = flags `P2110_<BLOCK>_LOCKED` + row validation `<BLOCK> LOCKED` refusing added / deleted rows | WHEN-NEW-RECORD-INSTANCE of every block |
| 5 | The manifest type comes from the new application item **`P_MFST_TYPE`** (one navigation entry per type) and `P_TRNFRD_MFST`; the agent of a shipping-agent user from **`P_SHPG_AGNT_NBR`**, job from **`P_JOB_ID`** (set at login – TODO) | user decision 2026-11-29, inventory 15 #1 |
| 6 | The Forms property changes (MAKE_BLOCK_QUERY_ONLY, MAKE_FIELD_ENTRABLE, CHANGE_BLOCK_ITEMS_PROPS / RESET_ITEMS) = one server function `SPSS2110.ITEM_IS_READ_ONLY` used by the Read Only condition of every header item, with the flags `P2110_HEADER_LOCKED`, `P2110_CHOSEN_FUN`, `P2110_CHANGE_ACTIVITY` computed Before Header | CLAUDE.md §4c 1; the rules change only on page load (functions submit the page) |
| 7 | Functions = f345 Page Functions list filtered by `P2110_ADJ_FUNS` (`SPSS2110.ADJ_FUNS`); each phase-1 code has a DA on its custom event: Set Value `P2110_FUNCTION_CODE` + Submit `EXECUTE_FUNCTION` → process `EXECUTE-FUNCTION` (`SPSS2110.EXEC_FUNS`). SUP_CHNG_UNLD_DT / SUP_CHNG_DPTR_DT / SUP_RETURN_TO_MNFST open the SUPPORT_ENTRY dialog 9001 first (IMPR1110 pattern); on close the function runs, and goes on only when `G_LETTER_NBR` is set | TMPLT EXECUTE_FUNCTION, CALL_FORM SUPPORT_ENTRY |
| 8 | Support functions: `CHOSEN_FUN` opens only its item(s); the next SAVE logs activity 18-1-8 … 12 / 20 (+ DB_JOURNAL for unloading / departure dates) and clears it (`POST-UPDATE`) | VSSL_MFSTS.PRE-UPDATE / WHEN-NEW-RECORD-INSTANCE |
| 9 | VSSL_MFSTS.PRE-INSERT's "MFST_PCS required" check runs in the stage functions CD5 / CD10 / CD50 instead (the header is stored before its grids) | user decision 2026-11-29, inventory 15 #3 (`-- SUGGESTION` in the package) |
| 10 | MFST_NBR = Popup LOV `SPSS2110_MANIFEST_NUMBERS` (`LOV_APX.LOV_MANIFEST_NUMBERS`, cascade PORT_CD) in place of the LOV form LOV_VSSL_MFSTS: no manual entry (the number repeats every year; typing opens the list searched by it), `:GLOBAL.MFST_DT` = Additional Output; DA `MFST_NBR KEY-NEXT-ITEM` on the change of MFST_DT submits `EXECUTE_QUERY` only when a number was chosen and no record is open (the date typed for a new manifest does not query); `PRE_QUERY` uses the date. Review 2026-12-03 (user decision 2026-12-02, as SPSS3130) | MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL, CALL_MFSTS_LOV |
| 11 | Hijri dates (MFST_DT, ARRVL_DT, UNLD_DT, DPTR_DT) = Text Fields with the f345 Hijri picker, mask `&P2110_HIJRI_DATE_FORMAT.`; the grids carry MFST_DT as Hijri text (`FORMS_APX.HIJRI_TEXT`) and the package converts back | IMPR1110 decision §5 |
| 12 | The activity keys use the Forms session date format `YYYY/MM/DD HH24:MI:SS` (PRE-FORM NLS_DATE_FORMAT) so POST-QUERY / ADJ_FUNS find the Forms rows in ACTIVITY_TRANSACTIONS | package constant `c_key_date_format` |
| 13 | 203530 had no `G_PORT_CD`, `G_SUPP_TITLE_CD`, `G_LETTER_NBR`, `G_LETTER_DT` (created by IMPR1110 in 202530 only) although page 9001 writes them: this export creates them | gap found in step 04 |
| 14 | JavaScript: one-line actions only – `apex.navigation.redirect` (SUPPORT_ENTRY dialog, list / module URL), `window.open` (ARD report), `apex.message.confirm` (agent in the text), `apex.navigation.dialog` (search dialog), the IG selection Set Value expression; the f345 Enter-key condition and the dialog-closed condition – as IMPR1110 | CLAUDE.md §4c 2 |
| 15 | Display / module / report functions do not submit: FOS `SPSS2110.CALL_FUNCTION` checks as EXEC_FUNS did and returns `P2110_CALL_URL` + `P2110_CALL_TARGET`; one line opens it (REDIRECT = page or dialog, `_blank` = ARD PDF) | EXEC_FUNS / TMPLT EXECUTE_FUNCTION |
| 16 | The four LOV forms called by CALL_FORM (LOV_VSSL_CNTNRS, LOV_VSSL_BLS, LOV_SEA_MFST_LOG, LOV_SEA_LOAD_PERMITS) = read-only modal dialogs **9002 – 9005** named after the LOV form (as 9001 SUPPORT_ENTRY), items = the parameters SPSS2110 sends; later callers reuse them and add their parameters | CALL_CNTNRS_LOV, CALL_BLS_LOV, CALL_MFST_ERRS_LOV, CALL_LOAD_PERMITS_LOV |
| 17 | Module calls (CD20 → SPSS2120, CD35, DSP_MFST_STAT, DSP_BLS_DTLS): the target is the module of the function in `SC_SYSTEM_OBJECTS` (`FUN_MODULE` = TMPLT MID), opened as the APEX page with that name (f345 Page Functions rule) with its items `P<page>_MODULE_ID`, `P<page>_P_MFST_PORT_CD` … that exist; not converted yet → message. MOD_CALL_BACK (re-query after CD20) = page 2110 reloads on return | TMPLT EXECUTE_FUNCTION |
| 18 | Reports: PRINT_* → ARD report of the function's report module (standard 13-b / 13-c, as IMPR2110): spss8115 unload permit, spss8116 travel permit, spss8680 transshipped items (pairs from the report contents – UAT) | REP.Run_Product |
| 19 | "Cursor in MFST_FRAMES" (ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS, CD40 / CD45 agent filter) = the contents row the user selected: DA `MFST_FRAMES SELECTION CHANGE` sets `P2110_FRAME_AGNT_NBR` (the grid does not select its first row by itself); the confirmation names the agent, or the manifest when none is selected. ADJ_FUNS tests at manifest level (the drawer is built with the page) | :GLOBAL.CURR_BLOCK / :MFST_FRAMES.SHPG_AGNT_NBR |
| 20 | No COMMIT in the package: ACCPT_TRNSFR_BLS (Forms commits each accepted BL, then shows the invalid list as ERROR) shows the list as the page message so the accepted BLs are saved; penalties of APPROVE_EXCESS_BLS are part of the page commit | CLAUDE.md §7 |

## 1. Page type decision per block

| Block | Forms | APEX |
|---|---|---|
| VSSL_MFSTS | base table, single record, insert / update, master | Form region + tab sub-regions on page 2110, search IG on 211001 |
| MFST_FRAMES, VSSL_PSNGR_STATS, MFST_ROUTES, MFST_PCS | base table, 4 records, insert / update / delete, details | editable IGs in Tabs Container CG$M_TAB_1 |
| TITLE, EDI_MSG, LSIDE, TOOLBAR, CG$CTRL | OLB / Designer frame | f345 page template, hero, page 0 toolbar, FUNCS drawer |

## 2. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2110 | SPSS2110 / SPSS2110 | Normal, protection C, Warn on Unsaved Changes | window CGSO$WINDOW_1 |
| 211001 | SPSS2110_SEARCH / SPSS2110-SEARCH | Modal 1800×800 | Enter-Query / Execute-Query |
| 9002 – 9005 | LOV_VSSL_CNTNRS, LOV_VSSL_BLS, LOV_SEA_MFST_LOG, LOV_SEA_LOAD_PERMITS (alias with `-`) | Modal, read-only IG + PB_CANCEL | LOV forms of CALL_*_LOV (§3) |

## 3. Regions and grid queries
''')
W('| Region (static id) | Parent | Type | Shown when |')
W('|---|---|---|---|')
W('| الهيدر (VSSL_MFSTS_HERO) | – | Static, cg-hero | always |')
W('| المانفيست (VSSL_MFSTS) | – | Form on VSSL_MFSTS, ROWID, i:u | always |')
W('| بيانات المانفيست (CG$TAB_1) | – | Tabs Container | always |')
W('| وسيلة النقل (CG$TAB_PAGE_1) | CG$TAB_1 | Static (Form items) | always |')
W('| البترول (CG$TAB_PAGE_2) | CG$TAB_1 | Static (Form items) | `:P2110_MFST_TYPE = 3` |')
W('| بيانات التبادل الإلكتروني (CG$TAB_PAGE_3) | CG$TAB_1 | Static (Form items) | `:P2110_EDI_ACCOUNT_ID IS NOT NULL` |')
W('| تفاصيل المانفيست (CG$M_TAB_1) | – | Tabs Container | `P0_PAGE_PK` is not null |')
for gr in g.GRIDS:
    W('| %s (%s) | CG$M_TAB_1 | editable IG %s, %d rows | %s |' % (gr['title'], gr['block'], gr['ops'], gr['rows'], code(gr.get('display')) if gr.get('display') else 'always'))
for gr in g.GRIDS:
    W('\n%s grid query (Page Items to Submit `%s`):\n\n```sql\n%s\n```' % (gr['block'], gr['items'], gr['sql']))
W('\nSearch grid query (211001):\n\n```sql\n%s\n```\n' % g.SEARCH_SQL)
for d in g.LIST_DIALOGS:
    W('Dialog %d `%s` – %s, called by %s; items %s; region %s (read-only IG):\n\n```sql\n%s\n```\n' % (
        d['page'], d['form'], d['title'], d['caller'], ', '.join('`P%d_%s`' % (d['page'], k) for k in d['keys']), d['block'], d['sql']))

W('## 4. Items\n\n### 4.1 Page items (VSSL_MFSTS)\n')
W('Read only = `SPSS2110.ITEM_IS_READ_ONLY(P_ITEM_NAME => \'<ITEM>\', …)` unless stated. Database items the user cannot type in '
  'are readonly Text Fields (`scripts/readonly_text.py`).\n')
W('| Item | Region | Type | Label | Column | Required | Read only | Shown when | Source |')
W('|---|---|---|---|---|---|---|---|---|')
for region, name, col, kind, label, dt, nl, span, x in g.ITEMS:
    r = x.get('read_only')
    W('| `P2110_%s` | %s | %s%s | %s | %s | %s | %s | %s | %s |' % (
        name, region.split(':')[-1], kind.replace('NATIVE_', ''), ' (%s)' % x['lov'] if x.get('lov') else '', c(label), c(col),
        'Yes' if x.get('req') else '–', '–' if not r else ('ITEM_IS_READ_ONLY' if 'ITEM_IS_READ_ONLY' in r else code(r)),
        code(x.get('display_when')), c(x['src'])))
W('\nNot displayed:\n\n| Item | Column | Protected | Default | Source |\n|---|---|---|---|---|')
for name, col, dt, vp, d, s in g.HIDDEN:
    W('| `P2110_%s` | %s | %s | %s | %s |' % (name, c(col), vp, c(d), c(s)))
W('\n### 4.2 Grid columns\n')
for gr in g.GRIDS:
    W('\n**%s** (hidden: %s)\n\n| Column | Type | Heading | Required | Default | Read only | Source |\n|---|---|---|---|---|---|---|' % (
        gr['block'], ', '.join(gr['hidden'])))
    for col in gr['cols']:
        W('| `%s` | %s | %s | %s | %s | %s | %s |' % (col['name'], col['kind'], c(col.get('heading')), 'Yes' if col.get('req') else '–',
                                                    c(col.get('default') or col.get('default_item')), code(col.get('read_only')),
                                                    c(col.get('comment'))))
W('''
## 5. Buttons

CREATE / SAVE / DELETE / SEARCH / CLEAR / FUNCS / BACK from the page 0 toolbar (f345); DELETE always ends in the
`PRE-DELETE` refusal (manifests are never deleted). Search page: SEARCH, CLEAR (Defined by DA).

## 6. LOVs

| LOV | Query (LOV_APX) | Columns | Source |
|---|---|---|---|''')
for name, sql, cols, s in g.LOVS:
    W('| %s | `%s` | %s | %s |' % (name, sql, ', '.join(x[0] for x in cols) if cols else 'Select List / Display Only', c(s)))
W('| LOV_SD_PORTS, LOV_COUNTRIES | reused (SPSS1900 / SPSS1100 exports) | – | PORTS_LOV, LOV_CTR / LOV_COUNTRIES |')
W('\n## 7. Validations\n\n| Name | Item / column | Code | Condition | Source |\n|---|---|---|---|---|')
for name, item, cd, cond, s in g.VALIDATIONS:
    W('| %s | P2110_%s | %s | %s | %s |' % (name, item, code(cd), code(cond), c(s)))
for gr in g.GRIDS:
    for name, col, cd, cond, s in gr['validations']:
        W('| %s | %s.%s | %s | %s | %s |' % (name, gr['block'], c(col), code(cd), code(cond), c(s)))
W('\n## 8. Processes\n\n| Point | Seq | Name | Code | Condition | Source |\n|---|---|---|---|---|---|')
for point, seq, name, cd, cond, s, msg in g.PROCESSES:
    if cd == g.IG_DML:
        cd = [gr['save'] for gr in g.GRIDS if name.startswith(gr['block'] + ' ')][0]
    W('| %s | %d | %s | %s | %s | %s |' % (point, seq, name, 'Process form (NATIVE_FORM_DML)' if cd == g.FORM_DML else
                                           ('NATIVE_FORM_INIT' if name == 'Initialize form' else code(cd)), code(cond), c(s)))
W('\n## 9. Computations\n\n| Item | Expression | Source |\n|---|---|---|')
for item, expr, s in g.COMPUTATIONS:
    W('| P2110_%s | `%s` | %s |' % (item, expr, c(s)))
W('\n## 10. Dynamic actions\n\n### 10.1 Items and grid columns\n\n| Name | Selection | Actions | Source |\n|---|---|---|---|')
for name, ev, sel, cond, init, acts, s in g.DAS:
    W('| %s | %s | %s | %s |' % (name, sel[1], '<br>'.join('%s %s' % (a['action'], code(a.get('code') or a.get('request'))) for a in acts), c(s)))
for gr in g.GRIDS:
    for name, col, fl, s in gr['das']:
        W('| %s | column %s | %s | %s |' % (name, col, '<br>'.join('FOS %s' % code(f[0]) for f in fl), c(s)))
W('\n### 10.2 Functions\n\n| Function code | Kind | Confirm | Actions |\n|---|---|---|---|')
ACTS = {'RUN': 'Set Value P2110_FUNCTION_CODE + Submit EXECUTE_FUNCTION (`SPSS2110.EXEC_FUNS`)',
        'LETTER': 'Set Value P2110_FUNCTION_PENDING + FOS SUPPORT_ENTRY.OPEN_DIALOG + redirect; DA SUPPORT_ENTRY DIALOG CLOSED → Submit EXECUTE_FUNCTION',
        'CONFIRM_JS': 'Set Value P2110_FUNCTION_CODE + one line `apex.message.confirm(text, …apex.page.submit EXECUTE_FUNCTION)`',
        'CALL': 'FOS `SPSS2110.CALL_FUNCTION` → P2110_CALL_URL / P2110_CALL_TARGET + one line redirect / window.open'}
for cd, kind, conf in g.FUNCTIONS:
    W('| %s | %s | %s | %s |' % (cd, kind, '18-372 (`&P2110_CONFIRM_372.`)' if conf == 18372 else (c(conf) if conf else '–'), ACTS[kind]))
W('''
## 11. Text Messages

| Name | Text | Source |
|---|---|---|''')
for name, text, s in g.MESSAGES:
    W('| %s | %s | %s |' % (name, c(text), c(s)))
W('''
## 12. Branches

`SPSS2110 - stay in the form` (After Processing): back to 2110 with the success message; P0_PAGE_PK kept.

## 13. Security, application items, menu

| Application item | Source |
|---|---|''')
for name, s in g.APP_ITEMS:
    W('| %s | %s |' % (name, c(s)))
W('''
Existing f345 items used: `SSO_APP_USER`, `P_CURR_PORT_CD`, `P_GLOBAL_V_WS_ID`, `V_USR_TYPE`, `P_PORT_TYPE`, `P_CLASS_CD`.
Navigation menu: one entry per manifest type that sets `P_MFST_TYPE` (and `P_TRNFRD_MFST` for a transferred land manifest)
– TODO when the 203530 menu is built. No authorization scheme (CLAUDE.md §8).

## 14. Traceability

Rendered by `work/SPSS2110/step03/build_trace.py` (also `registry/SPSS2110_registry.sql`).

''')
L.append(open(os.path.join(ROOT, 'work', 'SPSS2110', 'step03', 'trace.md'), encoding='utf-8').read())
W('''
## 15. Open points

| # | Point | Status |
|---|---|---|
| 1 | Penalty / excess-BL functions ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS (SEA_SHPMT_SCREEN), ACCPT_TRNSFR_BLS | done (phase 2); SUGGESTION in the package: Forms never resets VALID_BL in ACCPT_TRNSFR_BLS (after the first invalid BL the rest are skipped) – kept |
| 2 | Display lists CD40, CD45, DSP_MFST_ERRS, DISP_LPS; several manifests with one number | done (dialogs 9002 – 9005; search dialog). CD10 / CD50 on error show 18-60 / 18-65 only: the error list (Forms opened it too) is the function DSP_MFST_ERRS – review at UAT |
| 3 | Module calls CD20 (SPSS2120), CD35, DSP_MFST_STAT, DSP_BLS_DTLS | done; the target forms are not converted yet (message «الشاشة … لم يتم تحويلها إلى APEX بعد» until they are); SHIPS_BUT is not displayed in Forms (dropped) |
| 4 | Reports PRINT_MNFST_DTLS (spss8680), PRINT_TRAVEL_PERMIT (spss8116), PRINT_UNLOAD_PERMIT (spss8115) | done (ARD); confirm the function → report pairs in SC_SYSTEM_OBJECTS at UAT; `window.open` after the FOS call may meet a pop-up blocker (as the IMPR reports) |
| 5 | Login sets `P_SHPG_AGNT_NBR`, `P_JOB_ID`; menu sets `P_MFST_TYPE`, `P_TRNFRD_MFST` | TODO (f345 login / menu owner) |
| 6 | Signatures of SEA_SHPMT (+ CHK_CNTNR_CONTENTS, ACCEPT_SPECIAL_BL), GNRL, SADAD4PORT, REVENUE.GET_FISCAL_YEAR_START; DDL of the tables | MISSING SOURCE (DBA) |
| 9 | APEX-only text «اختر وكيل الشحن من محتويات المانفيست أولاً» (ACCPT_EXCESS_BLS without a selected agent; Forms disabled the function outside MFST_FRAMES) | review at UAT |
| 10 | DSP_MFST_ERRS / DISP_LPS "nothing to show" (18-333 / 18-322, INFORMATION in Forms) are shown by FOS as an error box, so the list does not open | review at UAT |
| 7 | The unique-key warnings (CGUV$CHK_VM_UK / VM_ARVL_UK, 'W') are not shown on change; the constraints VM_UK / VM_ARVL_UK still refuse the insert with the same text | SUGGESTION: a warning DA if wanted |
| 8 | Information texts of FOS calls (18-80 on a number without manifest) are success messages, which a FOS call does not show | review at UAT |
''')
out = os.path.join(ROOT, 'analysis', 'SPSS2110', 'SPSS2110_apex_page_spec.md')
open(out, 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
print('written', out, len('\n'.join(L).splitlines()), 'lines')
