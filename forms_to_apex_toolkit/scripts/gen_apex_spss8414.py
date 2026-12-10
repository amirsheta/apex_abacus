# -*- coding: utf-8 -*-
"""
gen_apex_spss8414.py - step 04: APEX 21.2 component export of SPSS8414 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS8414 (report parameter form of SPSS8414.rdf, unclaimed import BLs closed by a chosen action - sale,
re-export, destruction ... - in a Hijri period, SC_SYSTEM_OBJECTS 2533): control block CALLING_PARAMETERS (action,
port - head office only -, period Hijri) + REP.Run_Product.
Page 8414 = hero + static region CALLING_PARAMETERS; page 0 shows PRINT, CLEAR, BACK only (P8414_REPORT exists,
scripts/report_toolbar.py). PRINT -> DA REPORT_PRINT -> SPSS8414.PRINT_CHECK_VAL returns the ardpdf link of
SPSS8414_ARD (plsql/SPSS8414, scripts/gen_ard_spss_reports.py). No search page, no DML.
Clone of gen_apex_spss8190.py: manifest type list -> action list (static), no Gregorian display items (scripts/gen_common/).

Design: analysis/SPSS8414/SPSS8414_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8414/f345_spss8414.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8414/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8414.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-10', '20261210000000'
FORM = 'SPSS8414'
PG = 8414
PI = 'P8414_'
SHARED_BASE = 88414                # SPSS forms: 8 + form number
TITLE = 'تقرير البوالص المتروكة و المسددة بطريقة محددة خلال فترة'   # SC_SYSTEM_OBJECTS 2533 (spec D8)

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = []   # no own LOV: port Popup LOV shared, action list static

REUSED_LOVS = ['LOV_SD_PORTS']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 8414
R_HERO, R_PARAMS = '8414:plug:HERO', '8414:plug:CALLING_PARAMETERS'
S = 'Source: SPSS8414.CALLING_PARAMETERS.'

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P8414_P_ACTN_CD', kind='NATIVE_SELECT_LIST', label='طـريقـة السداد', span=4, req_label=True,
         default='4', static='STATIC2:البيع;4,إعادة تصدير;5,الإتلاف;6,تسديد بوليصة سيارات;14,تسديد بوليصة ترانزيت;12,'
                             'بوليصة لم ترد فعليا;11', lov_null='NO',
         comment=S + 'P_ACTN_CD (List Item, required, initial 4; SEA_BL_ACTNS.ACTN_CD; 11 = ACTIVITY_TRANSACTIONS branch '
                     'that never returns a row - spec D2)'),
    dict(name='P8414_P_PORT_CD', kind='NATIVE_POPUP_LOV', label='رقـم الـجـمـرك', lov='LOV_SD_PORTS', maxlen=4, span=3,
         outputs='PORT_NAME:P8414_P_PORT_NAME',
         comment=S + 'P_PORT_CD (P_LOV_PORT / KEY-LISTVAL -> REP_LOV_SD_PORTS = Popup LOV, name = Additional Output; '
                     'hidden and set to P_CURR_PORT_CD outside head office - WHEN-CREATE-RECORD; empty = every port - spec D3)'),
    dict(name='P8414_P_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الجمرك', newline=False, span=9,
         comment=S + 'P_PORT_NAME (:GLOBAL.PORT_NAME of REP_LOV_SD_PORTS / WHEN-VALIDATE-ITEM of P_PORT_CD)'),
    dict(name='P8414_START_DT', kind='NATIVE_TEXT_FIELD', label='من تاريخ', maxlen=10, span=3, hijri=True,
         req_label=True,
         comment=S + 'START_DT (Datetime10, Hijri calendar KEY-LISTVAL, HIJDATE.VALID_HIJ_DATE; required in CHECK_VAL)'),
    dict(name='P8414_END_DT', kind='NATIVE_TEXT_FIELD', label='إلى تاريخ', maxlen=10, span=3, hijri=True,
         req_label=True, newline=False,
         comment=S + 'END_DT (Datetime10, Hijri calendar KEY-LISTVAL, HIJDATE.VALID_HIJ_DATE; required in CHECK_VAL)'),
]
HERO_ITEMS = [
    dict(name='P8414_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS8414 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P8414_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8414.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P8414_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8414 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P8414_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8414.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P8414_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8414 :P_CURR_PORT_NAME (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P8414_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8414 REP.Run_Product (CHECK_VAL) - ardpdf link of SPSS8414_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8414_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8414_MODULE_ID, FORM_NAME => 'SPSS8414');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS8414.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P8414_REPORT_NO, P_PORT_CD => :P8414_P_PORT_CD, '
     'P_CURR_PORT_NAME => :P8414_P_CURR_PORT_NAME, P_MODULE_ID => :P8414_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8414_MODULE_ID, P_HERO_TITLE => :P8414_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items):
    return dict(action='NATIVE_CLEAR', items=','.join(items))

PRINT_ARGS = ('P_ACTN_CD => :P8414_P_ACTN_CD, P_PORT_CD => :P8414_P_PORT_CD, P_START_DT => :P8414_START_DT, '
              'P_END_DT => :P8414_END_DT, P_REPORT_NO => :P8414_REPORT_NO, P_HERO_TITLE => :P8414_HERO_TITLE, '
              'P_CURR_PORT_CD => :P_CURR_PORT_CD, P_REPORT_URL => :P8414_REPORT_URL')
PRINT_SUBMIT = ['P8414_P_ACTN_CD', 'P8414_P_PORT_CD', 'P8414_START_DT', 'P8414_END_DT', 'P8414_REPORT_NO',
                'P8414_HERO_TITLE', 'P8414_REPORT_URL']
OPEN_URL = "var u = $v('P8414_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    # port items always rendered, hidden on page load outside head office (conditional_parent_items.py, user 2026-12-09)
    ('PORT HIDE', 'ready', None, ('SERVER', 'NOT SPSS8414.PORT_IS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='NATIVE_HIDE', items='P8414_P_PORT_CD,P8414_P_PORT_NAME')],
     'WHEN-NEW-FORM-INSTANCE (port hidden when P_CURR_PORT_CD != 99)'),
    ('P_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8414_P_PORT_CD'), None, False,
     [CLEAR(['P8414_P_PORT_NAME']),
      FOS('FORMS_APX.CHECK_ERROR(SPSS8414.P_PORT_CD_VALIDATION(P_PORT_CD => :P8414_P_PORT_CD));', ['P8414_P_PORT_CD'])],
     'CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (SELECT PORT_NAME: name = Additional Output, unknown code refused)'),
    ('START_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8414_START_DT'), None, False,
     [DATE_CHECK('P8414_START_DT')],
     'CALLING_PARAMETERS.START_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('END_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8414_END_DT'), None, False,
     [DATE_CHECK('P8414_END_DT')],
     'CALLING_PARAMETERS.END_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P8414_REPORT_URL']),
      FOS('SPSS8414.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P8414_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F5 CHECK_VAL (SCREEN) / KEY-F4 PRINT_CHECK_VAL (PRINTER); KEY-PRINT = NULL -> report SPSS8414_ARD (page 0 '
     'button REPORT_PRINT triggers the custom event; standard 13-b - spec D1)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8414/f345_spss8414.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8414.py, step 04) from
--               analysis/SPSS8414/SPSS8414_apex_page_spec.md, %s, form SPSS8414 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P8414_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS8414_ARD). One-line calls
--               into package SPSS8414 (version 001), FORMS_APX and LOV_APX (unchanged).
-- Contents    : component export INTO application 203530: LOVs %s, page 8414 (report parameters).
--               Reuses the page group SPSS (SPSS1100) and the LOVs %s. No search page, no DML.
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
''' % (DATE, TITLE, ', '.join(l[0] for l in LOVS) or 'none', ', '.join(REUSED_LOVS))

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS8414.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS8414.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8414.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير البوالص</div><div class="cg-hero-t">&P8414_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P8414_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P8414_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8414.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8414.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('8414:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS8414 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_08414', '\n'.join(P_))

def gen():
    out = [header()]
    out.extend(shared_components())
    out.append(main_page())
    out.append('''prompt --application/end_environment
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
    print('uncertain parameters:')
    for u in sorted(UNCERTAIN):
        print('  -', u)
    os.makedirs(os.path.join(ROOT, 'work', FORM, 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', FORM, 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
