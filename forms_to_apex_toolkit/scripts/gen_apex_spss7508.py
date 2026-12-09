# -*- coding: utf-8 -*-
"""
gen_apex_spss7508.py - step 04: APEX 21.2 component export of SPSS7508 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS7508 (manual inspection reasons, module title 'أسباب الفحص اليدوي'): one block MANUAL_INSPCT_RESONS (17 rows,
insert / query only - block Update / Delete Allowed = false; key RESON_CD numbered by PRE-INSERT MAX + 1). No side-menu
function (PU EXEC_FUNS / ADJ_FUNS are NULL). Layout: multi-record code table -> one record per page (user decision
2026-11-29, SPSS1200): page 7508 = hero + Form region MANUAL_INSPCT_RESONS (i); search page 750801 lists every reason.
Cloned from scripts/gen_apex_spss7503.py on scripts/gen_common/.

Design: analysis/SPSS7508/SPSS7508_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS7508/f345_spss7508.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS7508/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss7508.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS7508'
PG, PG_SEARCH = 7508, 750801
PI = 'P7508_'
SHARED_BASE = 87508                # SPSS forms: 8 + form number
TITLE = 'أسباب الفحص اليدوي'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = []   # STATUS reuses LOV_REC_STATUS (SPSS1100); no LOV form

REUSED_LOVS = ['LOV_REC_STATUS']

MESSAGES = [  # ON-ERROR texts of the constraints of the table written here; name, text, source (ORA code)
    ('MIR_PK', cic_amsg.msg_get_text(6, 'Row exists already with same <p1>', 'رمز السبب'),
     'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
    ('MIR_DSDR_FK', cic_amsg.msg_get_text(13, C13, 'SPCL_DEPT_ID'), 'MANUAL_INSPCT_RESONS.ON-ERROR (ORA-02291)'),
]

# ----------------------------------------------------------------------------- page 7508
R_XCS = '7508:plug:MANUAL_INSPCT_RESONS'

RECORD = ':P0_PAGE_PK IS NOT NULL'   # block Update Allowed = false: a saved reason is read-only

ITEMS = [
    (R_XCS, 'RESON_CD', 'RESON_CD', 'NATIVE_TEXT_FIELD', 'رمز السبب', 'NUMBER', True, 2,
     dict(read_only='1 = 1', src='MANUAL_INSPCT_RESONS.RESON_CD (CGSO$CHAR_ARB_DO display only, 3 digits; '
                                 'PRE-INSERT NVL(MAX) + 1 -> process PRE-INSERT)')),
    (R_XCS, 'RESON_DESC', 'RESON_DESC', 'NATIVE_TEXT_FIELD', 'وصف سبب الفحص اليدوى', 'VARCHAR2', False, 7,
     dict(req=True, maxlen=80, read_only=RECORD, src='MANUAL_INSPCT_RESONS.RESON_DESC (Required, 80, insert only)')),
    (R_XCS, 'STATUS', 'STATUS', 'NATIVE_SELECT_LIST', 'حالة السجل', 'NUMBER', False, 3,
     dict(req=True, lov='LOV_REC_STATUS', lov_null='NO', default='1', read_only=RECORD,
          src='MANUAL_INSPCT_RESONS.STATUS (CGSO$COMBO_DO Required, default 1, insert only; CGDV$POPULATE_DYNAMIC_LISTS '
              'CG_REF_CODES REC_STATUS: 1 = فعال, 0 = غير فعال)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_XCS, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'MANUAL_INSPCT_RESONS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_XCS, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_XCS, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]

PERSISTENT_HIDDEN = set()

FORM_DML = "'DML'"   # marker: Process form (NATIVE_FORM_DML)

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS7508.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of MANUAL_INSPCT_RESONS, URL-safe from page 750801)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P7508_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P7508_MODULE_ID, FORM_NAME => 'SPSS7508');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P7508_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form MANUAL_INSPCT_RESONS', FORM_INIT, None, 'block MANUAL_INSPCT_RESONS fetch',
     None, R_XCS),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P7508_MODULE_ID, P_HERO_TITLE => :P7508_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 10, 'PRE-INSERT', ':P7508_RESON_CD := SPSS7508.NEXT_REASON_CODE;', CREATE,
     'MANUAL_INSPCT_RESONS.PRE-INSERT (NVL(MAX(RESON_CD), 0) + 1)', None, None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML, CREATE,
     'block MANUAL_INSPCT_RESONS insert (Insert Allowed only; TOOLBAR.SAVE / KEY-F5 COMMIT) - spec D1', SAVED, R_XCS),
    ('AFTER_SUBMIT', 50, 'P0_PAGE_PK', ':P0_PAGE_PK := SPSS7508.REASON_PAGE_PK(P_RESON_CD => :P7508_RESON_CD);',
     CREATE, 'f345 key of the inserted reason (the record stays current after COMMIT_FORM)', None, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P7508_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

VALIDATIONS = [   # name, item, code, condition, source
    required('RESON_DESC', 'وصف سبب الفحص اليدوى', CREATE, 'MANUAL_INSPCT_RESONS.RESON_DESC (Required = true)'),
    required('STATUS', 'حالة السجل', CREATE, 'MANUAL_INSPCT_RESONS.STATUS (Required = true)'),
]

COMPUTATIONS = []

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every reason while the search text is empty (search page rule).',
    '-- The Forms block has no WHERE (ORDER BY RESON_CD dropped: search pages have no sorting); status from CG_REF_CODES.',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(mir.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               mir.reson_cd, mir.reson_desc, st.rv_meaning AS status_name',
    '          FROM manual_inspct_resons mir, cg_ref_codes st',
    "         WHERE st.rv_domain (+) = 'REC_STATUS' AND st.rv_low_value (+) = TO_CHAR(mir.status)) x",
    " WHERE (:P750801_SEARCH IS NULL OR INSTR(UPPER(x.reson_cd || '|' || x.reson_desc || '|' || x.status_name),",
    "                   UPPER(TRIM(:P750801_SEARCH))) > 0)"])

SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('RESON_CD', 'رمز السبب', 'NUMBER', 'link'),
    ('RESON_DESC', 'وصف سبب الفحص اليدوى', 'VARCHAR2', 'text'), ('STATUS_NAME', 'حالة السجل', 'VARCHAR2', 'text')]

FUNCTIONS = []   # PU EXEC_FUNS / ADJ_FUNS are NULL: no side-menu function

DAS = []         # no item trigger with UI logic

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

def form_region_child(key, name, sid, seq, table, edit_ops, comment):
    """native Form region (as gen_apex_spss4200.form_region_child)"""
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)),
         ('p_query_type', q('TABLE')), ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
         ('p_is_editable', 'true'), ('p_edit_operations', q(edit_ops)),
         ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
         ('p_plug_comment', src(comment))]
    return call('create_page_plug', p)

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS7508/f345_spss7508.sql
-- Generated by: Claude Code (scripts/gen_apex_spss7508.py, step 04) from
--               analysis/SPSS7508/SPSS7508_apex_page_spec.md, %s, form SPSS7508 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: native Form region on MANUAL_INSPCT_RESONS
--               (key ROWID, insert only, one record per page) + search page 750801, no side-menu
--               function, one-line calls into package SPSS7508 (version 001),
--               FORMS_APX.
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 7508 (main), 750801 (search).
--               Reuses the page group SPSS (SPSS1100) and the LOVs %s.
--               Imported through the full application apex/f203530_full.sql only.
-- Placeholders: __WORKSPACE_ID__, __APP_ID__, __SCHEMA_NAME__, __ID_OFFSET__ (filled by scripts/build_full_app.py)
-- WARNING     : generated wwv_flow_api code is not an officially supported way to build APEX
--               applications. Import into a DEV workspace first, back up the application,
--               review every page in Page Designer.
-- Status      : NOT IMPORTED.
-- =============================================================================
prompt --application/set_environment
set define off verify off feedback off
whenever sqlerror exit sql.sqlcode rollback
--------------------------------------------------------------------------------
begin
wwv_flow_api.component_begin (
 p_version_yyyy_mm_dd=>'2021.10.15'
,p_release=>'21.2.0'
,p_default_workspace_id=>__WORKSPACE_ID__
,p_default_application_id=>__APP_ID__
,p_default_id_offset=>__ID_OFFSET__
,p_default_owner=>'__SCHEMA_NAME__'
);
end;
/
''' % (DATE, TITLE, ', '.join(l[0] for l in LOVS), ', '.join(REUSED_LOVS))

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS7508.fmb (canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS7508.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-list-ul" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الفحص بالأشعة</div><div class="cg-hero-t">&P7508_HERO_TITLE.</div>'
            '<div class="cg-hero-d">رموز أسباب الفحص اليدوي للحاويات وحالة فاعليتها</div></div></div></div>')
    nid('7508:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7508:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('MANUAL_INSPCT_RESONS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS7508.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_XCS, 'سبب الفحص اليدوي', 'MANUAL_INSPCT_RESONS', 10, 'MANUAL_INSPCT_RESONS', 'i',
                        'SPSS7508.MANUAL_INSPCT_RESONS (17 rows in Forms -> one record per page, base table '
                        'MANUAL_INSPCT_RESONS, insert only; key mode ROWID) / spec 3'))
    nid('7508:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('7508:branch:STAY')), ('p_branch_name', q('SPSS7508 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:7508:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the reason after COMMIT (P0_PAGE_PK kept) / spec 8'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        A(page_item(PG, region, seq, it, form_region=True))
    seq = 1000
    for region, name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(col == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '7508:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS7508 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS7508 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        elif False:
            A(process(key, seq, point, name, None, cond, 'SPSS7508 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit('')), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS7508 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_07508', '\n'.join(P_))

def search_page_block():
    P_ = []
    A = P_.append
    pg = PG_SEARCH
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM + '_SEARCH')), ('p_alias', q(FORM + '-SEARCH')),
        ('p_page_mode', q('MODAL')), ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('800')),
        ('p_dialog_width', q('1800')), ('p_protection_level', q('C')), ('p_first_item', q('AUTO_FIRST_ITEM')),
        ('p_page_comment', src('SPSS7508 every row of MANUAL_INSPCT_RESONS (block without WHERE) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('أسباب الفحص اليدوي')),
        ('p_region_name', q('MANUAL_INSPCT_RESONS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('MANUAL_INSPCT_RESONS query criteria as one search text / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='MANUAL_INSPCT_RESONS_SEARCH', title='الأسباب', seq=20, uid='750801000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL, items='P750801_SEARCH', cols=SEARCH_COLUMNS,
             src='MANUAL_INSPCT_RESONS (every reason); one search text over all columns')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:7508:&SESSION.::&DEBUG.:7508:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P750801_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: MANUAL_INSPCT_RESONS query criteria (RESON_CD, RESON_DESC, STATUS) as one text')))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of MANUAL_INSPCT_RESONS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS7508 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'MANUAL_INSPCT_RESONS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P750801_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'MANUAL_INSPCT_RESONS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P750801_SEARCH'))], refresh],
             'MANUAL_INSPCT_RESONS new search criteria / spec 3')]:
        nid(ek, 8)
        A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(seq))] + trig + extra
               + [('p_da_event_comment', src(s))]))
        for i, a in enumerate(acts, 1):
            nid('%s:%d' % (ek, i * 10), 9)
            A(call('create_page_da_action', [('p_id', ref('%s:%d' % (ek, i * 10))), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                             ('p_action_sequence', str(i * 10)), ('p_execute_on_page_init', q('N'))] + a))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%d' % pg, '\n'.join(P_))

def gen():
    out = [header()]
    W = out.append
    out.extend(shared_components())
    W(main_page())
    W(search_page_block())
    W('''prompt --application/end_environment
begin
wwv_flow_api.component_end;
end;
/
set verify on feedback on define on
prompt  ...done
''')
    text = '\n'.join(out)
    text = lock_items.fix(text) if hasattr(lock_items, 'fix') else text
    text = never_process.fix(ig_sort.fix(search_page.fix(client_condition.fix(items_to_submit.fix(readonly_text.fix(text))))))
    text = tabs_container.fix(text)
    text = ig_column_action.fix(text)
    text = static_ids.fix(ig_popup_lov.fix(text))
    text = page_popup_lov.fix(text)   # Additional Output targets settable (user request 2026-12-05)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    return text

if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    t = gen()
    probs, counts, ph = selfcheck(t)
    print('written', OUT, len(t.splitlines()), 'lines')
    for k_, v in counts.items():
        print('  %-32s %d' % (k_, v))
    print('placeholders:', ', '.join(ph))
    print('uncertain parameters (import_notes.md):')
    for u in sorted(UNCERTAIN):
        print('  -', u)
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS7508', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS7508', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
