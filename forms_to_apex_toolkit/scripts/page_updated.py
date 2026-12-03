# -*- coding: utf-8 -*-
"""
page_updated.py - the date of the last change of each page in its footer (user request 2026-12-03).

Every converted page shows in the footer "آخر تحديث للصفحة DD-MM-YYYY HH24:MI", so after an import the user sees
that the page is the updated one.

  registry/page_updates.json   {"<app id>": {"<page id>": {"hash": sha1 of the page export, "updated": "DD-MM-YYYY HH24:MI"}}}
  stamp(app_id, bodies, comps) each page of the component exports (text from "prompt --application/pages/page_<n>" to
                               the next prompt) is hashed. Same hash -> the date stays; new or changed -> the build time.
                               A page not yet in the registry whose export file is unchanged since its last git commit
                               gets the date of that commit (first run), else the build time. The registry is written.
  application item    PAGE_LAST_UPDATE
  application process PAGE LAST UPDATE (Before Header): CASE on :APP_PAGE_ID -> the date
  page 0 region       PAGE LAST UPDATE in the footer (REGION_POSITION_05 of the f345 page template), shown when the
                      item has a value (normal pages).
  page 0 region       DIALOG PAGE INFO in the dialog footer (REGION_POSITION_03 of the f345 Modal Dialog template) of
                      every modal page (search pages <page>01, dialogs, LOV lists; user request 2026-12-03): the form
                      version (form_version.py, FORM_VERSION; hidden when empty) and the date of the last change.
scripts/build_full_app.py adds them (after form_version.py); apex/Reference/f345.sql stays unchanged.
Fixed ids in f345 numbering (the IMPR "9000" range: 01 region, 20 application item, 21 application process).
"""
import datetime, hashlib, json, os, re, subprocess
from functions_drawer import q

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REGISTRY = os.path.join(ROOT, 'registry', 'page_updates.json')
REGION_ID = '900001000992'
DIALOG_REGION_ID = '900001000993'
ITEM_ID = '900020000020'
PROCESS_ID = '900021000020'
BLANK_TEMPLATE = '11621859120066869682'   # f345 region template Blank with Attributes
ITEM = 'PAGE_LAST_UPDATE'
FORMAT = '%d-%m-%Y %H:%M'
HTML = ('<style>.cg-page-upd{display:inline-flex;align-items:center;gap:6px;font-size:12px;color:#6b7c8f;direction:rtl}'
        '.cg-page-upd b{font-weight:600;direction:ltr;unicode-bidi:isolate}</style>'
        '<span class="cg-page-upd"><span class="fa fa-clock-o" aria-hidden="true"></span>'
        'آخر تحديث للصفحة <b>&%s.</b></span>' % ITEM)
DIALOG_HTML = ('<style>.cg-dlg-info{display:flex;align-items:center;justify-content:flex-end;gap:16px;width:100%%;'
               'font-size:12px;color:#6b7c8f;direction:rtl}.cg-dlg-info>span{display:inline-flex;align-items:center;gap:6px}'
               '.cg-dlg-info b{font-weight:600;direction:ltr;unicode-bidi:isolate}'
               '.cg-dlg-info .fa{color:var(--app-primary,#1370b4)}.cg-dlg-info>span:has(> b:empty){display:none}</style>'
               '<div class="cg-dlg-info">'
               '<span><span class="fa fa-code-fork" aria-hidden="true"></span>الإصدار <b>&FORM_VERSION.</b></span>'
               '<span><span class="fa fa-clock-o" aria-hidden="true"></span>آخر تحديث للصفحة <b>&%s.</b></span>'
               '</div>' % ITEM)
COMMENT = 'Source: Claude Code - date of the last change of the page (registry/page_updates.json), user request 2026-12-03'


def page_blocks(body):
    """{page id: export text of the page} of one component body"""
    out = {}
    for m in re.finditer(r'^prompt --application/pages/page_(\d+)\n.*?(?=^prompt --|\Z)', body, re.M | re.S):
        out[str(int(m.group(1)))] = m.group(0)
    return out


def modal_pages(bodies):
    """page ids of the modal dialog pages of the component bodies"""
    return re.findall(r"wwv_flow_api\.create_page\(\n p_id=>(\d+)\n(?:,p_[^\n]*\n)*?,p_page_mode=>'MODAL'", '\n'.join(bodies))


def git_date(path):
    """date of the last commit of PATH when the file is unchanged since that commit, else None"""
    try:
        if subprocess.run(['git', 'diff', '--quiet', 'HEAD', '--', path], cwd=ROOT).returncode != 0:
            return None
        out = subprocess.run(['git', 'log', '-1', '--format=%ci', '--', path], cwd=ROOT,
                             capture_output=True, text=True).stdout.strip()
        return datetime.datetime.strptime(out[:16], '%Y-%m-%d %H:%M').strftime(FORMAT) if out else None
    except (OSError, ValueError):
        return None


def stamp(app_id, bodies, comps):
    """[(date, [page ids])] for the pages of BODIES (one text per component file of COMPS); writes the registry"""
    reg = json.load(open(REGISTRY, encoding='utf-8')) if os.path.exists(REGISTRY) else {}
    app = reg.setdefault(str(app_id), {})
    now = datetime.datetime.now().strftime(FORMAT)
    dates = {}
    for body, comp in zip(bodies, comps):
        for page_id, text in page_blocks(body).items():
            h = hashlib.sha1(text.encode('utf-8')).hexdigest()
            old = app.get(page_id)
            if not old or old['hash'] != h:
                app[page_id] = {'hash': h, 'updated': (git_date(comp) if not old else None) or now}
            dates.setdefault(app[page_id]['updated'], []).append(page_id)
    with open(REGISTRY, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(reg, f, indent=1, sort_keys=True)
        f.write('\n')
    return sorted(dates.items(), key=lambda d: datetime.datetime.strptime(d[0], FORMAT))


def patch(ref, dates, modal_ids):
    """f345 text with the application item, the application process and the page 0 footer region"""
    if "p_name=>'%s'" % ITEM in ref:
        raise SystemExit('f345.sql already has %s' % ITEM)
    lines = [':%s := case' % ITEM]
    lines += ["    when :APP_PAGE_ID in (%s) then '%s'" % (', '.join(ids), d) for d, ids in dates]
    lines.append('end;')
    item = '\n'.join([
        'prompt --application/shared_components/logic/application_items/page_last_update',
        'begin',
        'wwv_flow_api.create_flow_item(',
        ' p_id=>wwv_flow_api.id(%s)' % ITEM_ID,
        ",p_name=>'%s'" % ITEM,
        ",p_protection_level=>'I'",
        ');',
        'end;',
        '/'])
    process = '\n'.join([
        'prompt --application/shared_components/logic/application_processes/page_last_update',
        'begin',
        'wwv_flow_api.create_flow_process(',
        ' p_id=>wwv_flow_api.id(%s)' % PROCESS_ID,
        ',p_process_sequence=>3',
        ",p_process_point=>'BEFORE_HEADER'",
        ",p_process_type=>'NATIVE_PLSQL'",
        ",p_process_name=>'PAGE LAST UPDATE'",
        ',p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(',
        ',\n'.join(q(line) for line in lines) + '))',
        ",p_process_clob_language=>'PLSQL'",
        ');',
        'end;',
        '/'])
    for marker, block in [('prompt --application/shared_components/logic/application_items/', item),
                          ('prompt --application/shared_components/logic/application_processes/', process)]:
        i = ref.find(marker)
        if i < 0:
            raise SystemExit('f345.sql: %s not found' % marker)
        ref = ref[:i] + block + '\n' + ref[i:]
    region = '\n'.join([
        'wwv_flow_api.create_page_plug(',
        ' p_id=>wwv_flow_api.id(%s)' % REGION_ID,
        ",p_plug_name=>'PAGE LAST UPDATE'",
        ",p_region_name=>'PAGE_LAST_UPDATE'",
        ",p_region_template_options=>'#DEFAULT#'",
        ',p_plug_template=>wwv_flow_api.id(%s)' % BLANK_TEMPLATE,
        ',p_plug_display_sequence=>10',
        ",p_plug_display_point=>'REGION_POSITION_05'",
        ',p_plug_source=>%s' % q(HTML),
        ",p_plug_query_options=>'DERIVED_REPORT_COLUMNS'",
        ",p_plug_display_condition_type=>'ITEM_IS_NOT_NULL'",
        ",p_plug_display_when_condition=>'%s'" % ITEM,
        ",p_attribute_01=>'N'",
        ",p_attribute_02=>'HTML'",
        ',p_plug_comment=>%s' % q(COMMENT),
        ');',
        'wwv_flow_api.create_page_plug(',
        ' p_id=>wwv_flow_api.id(%s)' % DIALOG_REGION_ID,
        ",p_plug_name=>'DIALOG PAGE INFO'",
        ",p_region_name=>'DIALOG_PAGE_INFO'",
        ",p_region_template_options=>'#DEFAULT#'",
        ',p_plug_template=>wwv_flow_api.id(%s)' % BLANK_TEMPLATE,
        ',p_plug_display_sequence=>10',
        ",p_plug_display_point=>'REGION_POSITION_03'",
        ',p_plug_source=>%s' % q(DIALOG_HTML),
        ",p_plug_query_options=>'DERIVED_REPORT_COLUMNS'",
        ",p_plug_display_condition_type=>'CURRENT_PAGE_IN_CONDITION'",
        ",p_plug_display_when_condition=>'%s'" % ','.join(modal_ids),
        ",p_attribute_01=>'N'",
        ",p_attribute_02=>'HTML'",
        ',p_plug_comment=>%s' % q(COMMENT + '; modal pages: version + date in the dialog footer'),
        ');'])
    p0 = ref.index('prompt --application/pages/page_00000\n')
    p0_end = ref.index('\nend;\n/\nprompt --', p0)
    return ref[:p0_end] + '\n' + region + ref[p0_end:]
