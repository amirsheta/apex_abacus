# -*- coding: utf-8 -*-
"""
gen_apex_spss9206.py - step 04: APEX 21.2 component export of SPSS9206 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS9206 (report parameter form of SPSS9206.rdf: X-ray suspicion feedback - suspected containers (action 1 result 2)
checked by live means (8) and investigation (7), declarations of a Gregorian period, port P_CURR_PORT_CD): control block
CALLING_PARAMETERS + REP.Run_Product. Page 9206 = hero + static region CALLING_PARAMETERS; page 0 shows PRINT, CLEAR,
BACK only (P9206_REPORT exists, scripts/report_toolbar.py). PRINT -> DA REPORT_PRINT -> SPSS9206.PRINT_CHECK_VAL returns
the ardpdf link of SPSS9206_ARD (plsql/SPSS9206, scripts/gen_ard_spss_reports.py). No search page, no DML.
Clone of gen_apex_spss8968.py with the Gregorian date pickers of gen_apex_spss8960.py; no LOV, no count.

Design: analysis/SPSS9206/SPSS9206_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS9206/f345_spss9206.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS9206/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss9206.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS9206'
PG = 9206
PI = 'P9206_'
SHARED_BASE = 89206                # SPSS forms: 8 + form number
TITLE = 'تقرير التغذية العكسية لموظف اشتباه الاشعة'   # RDF V_TIT (form P_MODULE_NAME default is another report: spec D1)

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = []        # no LOV in the form

REUSED_LOVS = []

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 9206
R_HERO, R_PARAMS = '9206:plug:HERO', '9206:plug:CALLING_PARAMETERS'
S = 'Source: SPSS9206.CALLING_PARAMETERS.'

DATE_MASK = '&GREGORIAN_DATE_FORMAT.'                 # rule 3m: one application-wide format

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1); START_DT / END_DT (Hijri copies) have no canvas: computed
    dict(name='P9206_START_G_DT', kind='NATIVE_DATE_PICKER_JET', label='من تاريخ ميلادي', mask=DATE_MASK, maxlen=10,
         span=3, req=True,
         comment=S + "START_G_DT (Date10 Gregorian, required; KEY-LISTVAL Gregorian calendar; WHEN-VALIDATE-ITEM / "
                     "POST-CHANGE HIJDATE.TO_HIJRI -> START_DT (no canvas) = report parameter START_DT)"),
    dict(name='P9206_END_G_DT', kind='NATIVE_DATE_PICKER_JET', label='إلى تاريخ ميلادي', mask=DATE_MASK, maxlen=10,
         span=3, req=True, newline=False,
         comment=S + "END_G_DT (Date10 Gregorian, required; WHEN-VALIDATE-ITEM 'يجب ادخال التواريخ' / END < START "
                     "'تاريخ النهاية اصغر من تاريخ البدايه'; TO_HIJRI -> END_DT = report parameter END_DT)"),
]
HERO_ITEMS = [
    dict(name='P9206_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS9206 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P9206_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS9206.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P9206_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS9206 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P9206_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS9206.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P9206_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS9206 :P_CURR_PORT_NAME (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P9206_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS9206 REP.Run_Product (CHECK_VAL / PRINT_CHECK_VAL) - ardpdf link of SPSS9206_ARD returned '
                 'by FOS, opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P9206_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P9206_MODULE_ID, FORM_NAME => 'SPSS9206');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS9206.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P9206_REPORT_NO, '
     'P_CURR_PORT_NAME => :P9206_P_CURR_PORT_NAME, P_MODULE_ID => :P9206_MODULE_ID, '
     'P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P9206_MODULE_ID, P_HERO_TITLE => :P9206_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items, result='TRUE'):
    return dict(action='NATIVE_CLEAR', items=','.join(items), result=result)

PRINT_ARGS = ('P_START_G_DT => :P9206_START_G_DT, P_END_G_DT => :P9206_END_G_DT, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
              'P_MODULE_NAME => :P9206_HERO_TITLE, P_REPORT_NO => :P9206_REPORT_NO, P_REPORT_URL => :P9206_REPORT_URL')
PRINT_SUBMIT = ['P9206_START_G_DT', 'P9206_END_G_DT', 'P9206_HERO_TITLE', 'P9206_REPORT_NO', 'P9206_REPORT_URL']
OPEN_URL = "var u = $v('P9206_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

def DATE_CHECK(item, both):
    return FOS('FORMS_APX.CHECK_ERROR(SPSS9206.DATE_VALIDATION(P_DATE => :%s, P_START_G_DT => :P9206_START_G_DT, '
               'P_END_G_DT => :P9206_END_G_DT, P_BOTH_REQUIRED => \'%s\'));' % (item, both),
               sorted({item, 'P9206_START_G_DT', 'P9206_END_G_DT'}))

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    ('START_G_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9206_START_G_DT'), ('NOT_NULL', None), False,
     [DATE_CHECK('P9206_START_G_DT', 'N')],
     'CALLING_PARAMETERS.START_G_DT.WHEN-VALIDATE-ITEM (END < START message; TO_HIJRI done by PRINT_CHECK_VAL)'),
    ('END_G_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9206_END_G_DT'), None, False,
     [DATE_CHECK('P9206_END_G_DT', 'Y')],
     'CALLING_PARAMETERS.END_G_DT.WHEN-VALIDATE-ITEM (both dates required + END < START message)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P9206_REPORT_URL']),
      FOS('SPSS9206.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P9206_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F5 -> PU CHECK_VAL / KEY-F4 -> PU PRINT_CHECK_VAL (dates required, no COUNT) -> report '
     'SPSS9206_ARD (page 0 button REPORT_PRINT triggers the custom event; standard 13-b)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS9206/f345_spss9206.sql
-- Generated by: Claude Code (scripts/gen_apex_spss9206.py, step 04) from
--               analysis/SPSS9206/SPSS9206_apex_page_spec.md, %s, form SPSS9206 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P9206_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS9206_ARD). One-line calls
--               into package SPSS9206 (version 001) and FORMS_APX.
-- Contents    : component export INTO application 203530: page 9206 (report parameters)%s.
--               Reuses the page group SPSS (SPSS1100) and the LOV %s. No search page, no DML.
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
''' % (DATE, TITLE, ''.join(', LOV ' + l[0] for l in LOVS), ', '.join(REUSED_LOVS))

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS9206.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS9206.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS9206.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير الفحص بالأشعة</div><div class="cg-hero-t">&P9206_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P9206_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P9206_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS9206.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS9206.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('9206:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS9206 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_09206', '\n'.join(P_))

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
