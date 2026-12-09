# -*- coding: utf-8 -*-
"""
gen_apex_spss8195.py - step 04: APEX 21.2 component export of SPSS8195 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS8195 (report parameter form of SPSS8195.rdf, manifests of a vessel chosen by name + nationality or by
IMO, every port): control block CALLING_PARAMETERS (port, report type, vessel name, nationality, IMO, period) +
REP.Run_Product.
Page 8195 = hero + static region CALLING_PARAMETERS; page 0 shows PRINT, CLEAR, BACK only (P8195_REPORT exists,
scripts/report_toolbar.py). PRINT -> DA REPORT_PRINT -> SPSS8195.PRINT_CHECK_VAL returns the ardpdf link of
SPSS8195_ARD (plsql/SPSS8195, scripts/gen_ard_spss_reports.py). No search page, no DML.
Clone of gen_apex_spss8170.py (scripts/gen_common/).

Design: analysis/SPSS8195/SPSS8195_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8195/f345_spss8195.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8195/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8195.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS8195'
PG = 8195
PI = 'P8195_'
SHARED_BASE = 88195                # SPSS forms: 8 + form number
TITLE = 'تقرير مانفيستات باخرة (حسب الاسم أو رقم IMO)'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS8195_SHIP_NAMES', lov_apx.call('LOV_SHIP_NAMES_ALL_PORTS'),
     [('D', 'اسم الباخرة', 'VARCHAR2'), ('IMO_CD', 'رقم IMO', 'NUMBER'), ('NTLY_CTRY_CD', 'رمز الجنسية', 'NUMBER'),
      ('CRTY_ARBC_NAME', 'الجنسية', 'VARCHAR2')],
     'CALLING_PARAMETERS.VSSL_ARBC_NAME.KEY-LISTVAL / B_VSL_NAME -> PU CALL_SHIP_LOV (LOV form LOV_SHIPS_ALL_PORTS, '
     'P_STD_NAME = the search; :GLOBAL.VSSL_ARBC_NAME / NTLY_CTRY_CD = Additional Outputs - LOV_APX 039)'),
    ('SPSS8195_SHIP_IMO', lov_apx.call('LOV_SHIP_IMO_ALL_PORTS'),
     [('D', 'رقم IMO', 'NUMBER'), ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('NTLY_CTRY_CD', 'رمز الجنسية', 'NUMBER'),
      ('CRTY_ARBC_NAME', 'الجنسية', 'VARCHAR2')],
     'CALLING_PARAMETERS.IMO.KEY-LISTVAL / B_IMO -> PU CALL_SHIP_LOV (LOV form LOV_SHIPS_ALL_PORTS, P_IMO; '
     ':GLOBAL.VSSL_ARBC_NAME = Additional Output - LOV_APX 039)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_COUNTRIES']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 8195
R_HERO, R_PARAMS = '8195:plug:HERO', '8195:plug:CALLING_PARAMETERS'
S = 'Source: SPSS8195.CALLING_PARAMETERS.'

NAME_ITEMS = 'P8195_VSSL_ARBC_NAME,P8195_NTLY_CTRY_CD'
IMO_ITEMS = 'P8195_IMO'
PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P8195_P_PORT_CD', kind='NATIVE_POPUP_LOV', label='رمز الجمرك', lov='LOV_SD_PORTS', maxlen=4, span=3,
         outputs='PORT_NAME:P8195_P_PORT_NAME',
         comment=S + 'P_PORT_CD (WHEN-CREATE-RECORD := P_CURR_PORT_CD; P_LOV_PORT -> REP_LOV_SD_PORTS = Popup LOV, name = '
                     'Additional Output; locked outside head office (the LOV form got P_CURR_PORT_CD); report header '
                     'only: the RDF has no port filter - spec D3)'),
    dict(name='P8195_P_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الجمرك', newline=False, span=9,
         comment=S + 'P_PORT_NAME (POST-CHANGE of P_PORT_CD / :GLOBAL.PORT_NAME)'),
    dict(name='P8195_REP_TYPE', kind='NATIVE_RADIOGROUP', label='نوع البحث', span=6, default='1',
         static='STATIC2:حسب اسم الباخرة;1,حسب رقم IMO;2', lov_null='NO',
         comment=S + 'REP_TYPE (Radio Group SHIP_NAME = 1 / IMO = 2, initial 1)'),
    dict(name='P8195_VSSL_ARBC_NAME', kind='NATIVE_POPUP_LOV', label='اسم الباخرة', lov='SPSS8195_SHIP_NAMES',
         maxlen=600, span=6, manual=True, outputs='NTLY_CTRY_CD:P8195_NTLY_CTRY_CD,CRTY_ARBC_NAME:P8195_L_CTRY_CRTY_ARBC_NAME',
         comment=S + 'VSSL_ARBC_NAME (KEY-LISTVAL / B_VSL_NAME -> CALL_SHIP_LOV = Popup LOV; a part of a name may be '
                     'typed: manual entry, LIKE in the report)'),
    dict(name='P8195_NTLY_CTRY_CD', kind='NATIVE_POPUP_LOV', label='جنسيتها', lov='LOV_COUNTRIES', maxlen=6, span=3,
         outputs='CRTY_ARBC_NAME:P8195_L_CTRY_CRTY_ARBC_NAME',
         comment=S + 'NTLY_CTRY_CD (KEY-LISTVAL / B_NTLTY -> LOV form LOV_COUNTRIES = Popup LOV, name = Additional Output)'),
    dict(name='P8195_L_CTRY_CRTY_ARBC_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الدولة', newline=False, span=6,
         comment=S + 'L_CTRY_CRTY_ARBC_NAME (Display Item; :GLOBAL.CRTY_ARBC_NAME)'),
    dict(name='P8195_IMO', kind='NATIVE_POPUP_LOV', label='رقم IMO', lov='SPSS8195_SHIP_IMO', maxlen=20, span=3,
         manual=True, outputs='VSSL_ARBC_NAME:P8195_VSSL_ARBC_NAME',
         comment=S + 'IMO (KEY-LISTVAL / B_IMO -> CALL_SHIP_LOV = Popup LOV; vessel name = Additional Output - spec D4)'),
    dict(name='P8195_P_FROM', kind='NATIVE_TEXT_FIELD', label='من تاريخ', maxlen=10, span=3, hijri=True, req_label=True,
         comment=S + 'P_FROM (non-database; Hijri calendar KEY-LISTVAL; required in CHECK_VALUE)'),
    dict(name='P8195_P_TO', kind='NATIVE_TEXT_FIELD', label='الى تاريخ', maxlen=10, span=3, newline=False, hijri=True,
         req_label=True, comment=S + 'P_TO (non-database; required in CHECK_VALUE)'),
]
HERO_ITEMS = [
    dict(name='P8195_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS8195 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P8195_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8195.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P8195_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8195 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P8195_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8195.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P8195_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8195 REP.Run_Product (CHECK_VALUE) - ardpdf link of SPSS8195_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8195_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8195_MODULE_ID, FORM_NAME => 'SPSS8195');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS8195.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P8195_REPORT_NO, P_PORT_CD => :P8195_P_PORT_CD, '
     'P_PORT_NAME => :P8195_P_PORT_NAME, P_MODULE_ID => :P8195_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE + WHEN-CREATE-RECORD'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8195_MODULE_ID, P_HERO_TITLE => :P8195_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items):
    return dict(action='NATIVE_CLEAR', items=','.join(items))

PRINT_ARGS = ('P_PORT_CD => :P8195_P_PORT_CD, P_VSSL_ARBC_NAME => :P8195_VSSL_ARBC_NAME, '
              'P_NTLY_CTRY_CD => :P8195_NTLY_CTRY_CD, P_IMO => :P8195_IMO, P_FROM => :P8195_P_FROM, P_TO => :P8195_P_TO, '
              'P_REPORT_NO => :P8195_REPORT_NO, P_HERO_TITLE => :P8195_HERO_TITLE, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
              'P_REPORT_URL => :P8195_REPORT_URL')
PRINT_SUBMIT = ['P8195_P_PORT_CD', 'P8195_VSSL_ARBC_NAME', 'P8195_NTLY_CTRY_CD', 'P8195_IMO', 'P8195_P_FROM',
                'P8195_P_TO', 'P8195_REPORT_NO', 'P8195_HERO_TITLE', 'P8195_REPORT_URL']
OPEN_URL = "var u = $v('P8195_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

BY_NAME, BY_IMO = ('EQUALS', 'P8195_REP_TYPE', '1'), ('EQUALS', 'P8195_REP_TYPE', '2')

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    ('PORT LOCK', 'ready', None, ('SERVER', 'NOT SPSS8195.PORT_IS_CHANGEABLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='LOCK', items='P8195_P_PORT_CD')],
     'P_LOV_PORT (REP_LOV_SD_PORTS gets P_CURR_PORT_CD when it is not 99: only the user port)'),
    ('REP_TYPE WHEN-RADIO-CHANGED', 'change', ('ITEM', 'P8195_REP_TYPE'), None, False,
     [CLEAR(['P8195_VSSL_ARBC_NAME', 'P8195_NTLY_CTRY_CD', 'P8195_L_CTRY_CRTY_ARBC_NAME', 'P8195_IMO'])],
     'CALLING_PARAMETERS.REP_TYPE.WHEN-RADIO-CHANGED (VSSL_ARBC_NAME / NTLY_CTRY_CD / IMO := NULL)'),
    ('REP_TYPE LOCK', 'change', ('ITEM', 'P8195_REP_TYPE'), None, True,
     [dict(action='LOCK', items=NAME_ITEMS + ',' + IMO_ITEMS),
      dict(action='UNLOCK', items=NAME_ITEMS, when=BY_NAME), dict(action='UNLOCK', items=IMO_ITEMS, when=BY_IMO)],
     'REP_TYPE.WHEN-RADIO-CHANGED Make_Field_Entrable (1: name + nationality, 2: IMO) + WHEN-CREATE-RECORD (IMO '
     'locked); lock class, never Disable'),
    ('P_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8195_P_PORT_CD'), None, False,
     [CLEAR(['P8195_P_PORT_NAME']),
      FOS('FORMS_APX.CHECK_ERROR(SPSS8195.P_PORT_CD_VALIDATION(P_PORT_CD => :P8195_P_PORT_CD));', ['P8195_P_PORT_CD'])],
     'CALLING_PARAMETERS.P_PORT_CD.POST-CHANGE (name = Additional Output, unknown code refused)'),
    ('VSSL_ARBC_NAME WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8195_VSSL_ARBC_NAME'), None, False,
     [FOS('FORMS_APX.CHECK_ERROR(SPSS8195.VSSL_ARBC_NAME_VALIDATION(P_VSSL_ARBC_NAME => :P8195_VSSL_ARBC_NAME));',
          ['P8195_VSSL_ARBC_NAME'])],
     'CALLING_PARAMETERS.VSSL_ARBC_NAME.WHEN-VALIDATE-ITEM (STRFORMAT name LIKE in SHIPS_CD)'),
    ('NTLY_CTRY_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8195_NTLY_CTRY_CD'), None, False,
     [FOS('FORMS_APX.CHECK_ERROR(SPSS8195.NTLY_CTRY_CD_VALIDATION(P_NTLY_CTRY_CD => :P8195_NTLY_CTRY_CD));',
          ['P8195_NTLY_CTRY_CD'])],
     'CALLING_PARAMETERS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (COUNTRIES CTRY_STATUS 1; name = Additional Output)'),
    ('IMO WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8195_IMO'), None, False,
     [FOS('FORMS_APX.CHECK_ERROR(SPSS8195.IMO_VALIDATION(P_IMO => :P8195_IMO));', ['P8195_IMO'])],
     'CALLING_PARAMETERS.IMO.WHEN-VALIDATE-ITEM (count 0 refused; name = Additional Output - spec D4)'),
    ('P_FROM WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8195_P_FROM'), None, False,
     [DATE_CHECK('P8195_P_FROM')], 'CALLING_PARAMETERS.P_FROM.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('P_TO WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8195_P_TO'), None, False,
     [DATE_CHECK('P8195_P_TO')], 'CALLING_PARAMETERS.P_TO.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P8195_REPORT_URL']),
      FOS('SPSS8195.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P8195_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F5 CHECK_VALUE(1) (SCREEN) / KEY-PRINT + KEY-F4 CHECK_VALUE(2) (PRINTER) -> report SPSS8195_ARD (page 0 '
     'button REPORT_PRINT triggers the custom event; standard 13-b - spec D1)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8195/f345_spss8195.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8195.py, step 04) from
--               analysis/SPSS8195/SPSS8195_apex_page_spec.md, %s, form SPSS8195 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P8195_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS8195_ARD). One-line calls
--               into package SPSS8195 (version 001), FORMS_APX and LOV_APX (unchanged).
-- Contents    : component export INTO application 203530: LOVs %s, page 8195 (report parameters).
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
''' % (DATE, TITLE, ', '.join(l[0] for l in LOVS), ', '.join(REUSED_LOVS))

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS8195.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS8195.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8195.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير المانفيست</div><div class="cg-hero-t">&P8195_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P8195_P_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P8195_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8195.TITLE (SCREEN_NAME, REPORT_NO, P_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8195.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('8195:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS8195 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_08195', '\n'.join(P_))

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
