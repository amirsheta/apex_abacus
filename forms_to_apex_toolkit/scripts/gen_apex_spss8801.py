# -*- coding: utf-8 -*-
"""
gen_apex_spss8801.py - step 04: APEX 21.2 component export of SPSS8801 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS8801 (report parameter form of SPSS8801.rdf, the declarations with a sea delivery order of a Hijri period
and their container marks, optional declaration status, inspection group and broker licence): control block
CALLING_PARAMETERS + REP.Run_Product. Page 8801 = hero + static region CALLING_PARAMETERS; page 0 shows
PRINT, CLEAR, BACK only (P8801_REPORT exists, scripts/report_toolbar.py). PRINT -> DA REPORT_PRINT ->
SPSS8801.PRINT_CHECK_VAL returns the ardpdf link of SPSS8801_ARD (plsql/SPSS8801, scripts/gen_ard_spss_reports.py).
No search page, no DML. Clone of gen_apex_spss8690.py + 2 own Popup LOVs (LOV_APX 051) + licence type list.

Design: analysis/SPSS8801/SPSS8801_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8801/f345_spss8801.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8801/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8801.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-15', '20261215000000'
FORM = 'SPSS8801'
PG = 8801
PI = 'P8801_'
SHARED_BASE = 88801                # SPSS forms: 8 + form number
TITLE = 'تقرير البيانات الجمركية وحاوياتها'   # XML P_MODULE_NAME is the SPSS8220 text (spec D5)

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS8801_DECLARATION_STATUSES', lov_apx.call('LOV_DECLARATION_STATUSES', P_DECLARATION_TYPE='1'),
     [('D', 'رمز حالة البيان', 'NUMBER'), ('DCLTN_STA_DESC', 'مسمي حالة البيان', 'VARCHAR2')],
     'CALLING_PARAMETERS.LOV_DCLTN_STA_CD.WHEN-BUTTON-PRESSED / P_DCLTN_STA_CD.KEY-LISTVAL (LOV form LOV_DCLTN_STATUS, '
     'DCLTN_TYPE 1; :GLOBAL.DCLTN_STA_DESC = Additional Output - own LOV)'),
    ('SPSS8801_DECLARATION_GROUPS', lov_apx.call('LOV_DECLARATION_GROUPS', P_USER_ITEM='SSO_APP_USER',
                                                 P_USER_TYPE_ITEM='V_USR_TYPE'),
     [('D', 'رقم المجموعة', 'NUMBER'), ('GRP_NAME', 'اسم المجموعه', 'VARCHAR2')],
     'CALLING_PARAMETERS.P_GRP_LOV.WHEN-BUTTON-PRESSED / P_GRP_ID.KEY-LISTVAL (LOV form LOV_GROUP_ID; Forms passes no '
     'P_USER_ID / P_USR_TYPE - spec D2; :GLOBAL.GRP_NAME = Additional Output - own LOV)'),
    ('SPSS8801_LICENSE_TYPES', lov_apx.call('REFERENCE_CODES', P_DOMAIN='LICENSE TYPE'), None,
     'CALLING_PARAMETERS.P_LIC_TYPE (PU LIC_TYPE: CG_REF_CODES LICENSE TYPE -> Select List)'),
]

REUSED_LOVS = ['LOV_SD_PORTS']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 8801
R_HERO, R_PARAMS = '8801:plug:HERO', '8801:plug:CALLING_PARAMETERS'
S = 'Source: SPSS8801.CALLING_PARAMETERS.'

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P8801_P_PORT_CD', kind='NATIVE_POPUP_LOV', label='رقم الجمرك', lov='LOV_SD_PORTS', maxlen=4, span=3,
         outputs='PORT_NAME:P8801_P_PORT_NAME',
         comment=S + 'P_PORT_CD (P_LOV_PORT / KEY-LISTVAL -> REP_LOV_SD_PORTS = Popup LOV, name = Additional Output; '
                     'hidden outside head office - WHEN-NEW-FORM-INSTANCE; optional: only the report heading - spec D3)'),
    dict(name='P8801_P_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الجمرك', newline=False, span=9,
         comment=S + 'P_PORT_NAME (not enterable; :GLOBAL.PORT_NAME of REP_LOV_SD_PORTS)'),
    dict(name='P8801_P_DCLTN_STA_CD', kind='NATIVE_POPUP_LOV', label='حالة البيان', lov='SPSS8801_DECLARATION_STATUSES',
         maxlen=3, span=3, outputs='DCLTN_STA_DESC:P8801_P_DCLTN_STA_DESC',
         comment=S + 'P_DCLTN_STA_CD (optional; LOV_DCLTN_STA_CD / KEY-LISTVAL -> LOV form LOV_DCLTN_STATUS = Popup LOV, '
                     'description = Additional Output; WHEN-VALIDATE-ITEM is the port trigger copy - spec D4)'),
    dict(name='P8801_P_DCLTN_STA_DESC', kind='NATIVE_DISPLAY_ONLY', label='مسمى حالة البيان', newline=False, span=9,
         comment=S + 'P_DCLTN_STA_DESC (Text 300, not enterable; :GLOBAL.DCLTN_STA_DESC = Additional Output)'),
    dict(name='P8801_START_DT', kind='NATIVE_TEXT_FIELD', label='من تاريخ', maxlen=10, span=3, hijri=True, req_label=True,
         comment=S + "START_DT (Datetime10 MI-MM-RRRR Hijri, WHEN-VALIDATE-ITEM VALID_HIJ_DATE; required by CHECK_VAL; "
                     "declaration date DCLTN_DT)"),
    dict(name='P8801_END_DT', kind='NATIVE_TEXT_FIELD', label='إلى تاريخ', maxlen=10, span=3, hijri=True, req_label=True,
         newline=False,
         comment=S + "END_DT (Datetime10 MI-MM-RRRR Hijri, WHEN-VALIDATE-ITEM VALID_HIJ_DATE; required by CHECK_VAL)"),
    dict(name='P8801_P_GRP_ID', kind='NATIVE_POPUP_LOV', label='مجموعة المعاينة', lov='SPSS8801_DECLARATION_GROUPS',
         maxlen=4, span=3, outputs='GRP_NAME:P8801_P_GRP_DESC',
         comment=S + 'P_GRP_ID (optional; P_GRP_LOV / KEY-LISTVAL -> LOV form LOV_GROUP_ID = Popup LOV, GRP_NAME = '
                     'Additional Output; WHEN-VALIDATE-ITEM NO_DATA_FOUND message 150: the Popup LOV refuses an unknown group)'),
    dict(name='P8801_P_GRP_DESC', kind='NATIVE_DISPLAY_ONLY', label='اسم المجموعة', newline=False, span=9,
         comment=S + 'P_GRP_DESC (not enterable; :GLOBAL.GRP_NAME = Additional Output)'),
    dict(name='P8801_P_LIC_TYPE', kind='NATIVE_SELECT_LIST', label='نوع رخصة المخلص', lov='SPSS8801_LICENSE_TYPES',
         span=3,
         comment=S + 'P_LIC_TYPE (List Item, non-database, optional; PU LIC_TYPE fills it from CG_REF_CODES LICENSE TYPE)'),
    dict(name='P8801_P_LIC_NBR', kind='NATIVE_NUMBER_FIELD', label='رقم الرخصة', maxlen=10, span=3, newline=False,
         comment=S + 'P_LIC_NBR (Number, non-database, invisible until a licence type is chosen - WHEN-LIST-CHANGED)'),
]
HERO_ITEMS = [
    dict(name='P8801_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS8801 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P8801_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8801.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P8801_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8801 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P8801_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8801.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P8801_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8801 :P_CURR_PORT_NAME (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P8801_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8801 REP.Run_Product (CHECK_VAL) - ardpdf link of SPSS8801_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8801_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8801_MODULE_ID, FORM_NAME => 'SPSS8801');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS8801.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P8801_REPORT_NO, P_PORT_CD => :P8801_P_PORT_CD, '
     'P_CURR_PORT_NAME => :P8801_P_CURR_PORT_NAME, P_MODULE_ID => :P8801_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8801_MODULE_ID, P_HERO_TITLE => :P8801_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items, result='TRUE'):
    return dict(action='NATIVE_CLEAR', items=','.join(items), result=result)

PRINT_ARGS = ('P_PORT_CD => :P8801_P_PORT_CD, P_DCLTN_STA_CD => :P8801_P_DCLTN_STA_CD, '
              'P_START_DT => :P8801_START_DT, P_END_DT => :P8801_END_DT, P_GRP_ID => :P8801_P_GRP_ID, '
              'P_LIC_TYPE => :P8801_P_LIC_TYPE, P_LIC_NBR => :P8801_P_LIC_NBR, P_REPORT_NO => :P8801_REPORT_NO, '
              'P_HERO_TITLE => :P8801_HERO_TITLE, P_CURR_PORT_CD => :P_CURR_PORT_CD, P_REPORT_URL => :P8801_REPORT_URL')
PRINT_SUBMIT = ['P8801_P_PORT_CD', 'P8801_P_DCLTN_STA_CD', 'P8801_START_DT', 'P8801_END_DT', 'P8801_P_GRP_ID',
                'P8801_P_LIC_TYPE', 'P8801_P_LIC_NBR', 'P8801_REPORT_NO', 'P8801_HERO_TITLE', 'P8801_REPORT_URL']
OPEN_URL = "var u = $v('P8801_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    # port items always rendered, hidden on page load outside head office (conditional_parent_items.py, user 2026-12-09)
    ('PORT HIDE', 'ready', None, ('SERVER', 'NOT SPSS8801.PORT_IS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='NATIVE_HIDE', items='P8801_P_PORT_CD,P8801_P_PORT_NAME')],
     'WHEN-NEW-FORM-INSTANCE (P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible when P_CURR_PORT_CD != 99)'),
    ('P_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8801_P_PORT_CD'), None, False,
     [CLEAR(['P8801_P_PORT_NAME'])],
     'CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV; the Popup LOV '
     'refuses an unknown port)'),
    ('P_DCLTN_STA_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8801_P_DCLTN_STA_CD'), None, False,
     [CLEAR(['P8801_P_DCLTN_STA_DESC'])],
     'CALLING_PARAMETERS.P_DCLTN_STA_CD (description = Additional Output; the Forms WHEN-VALIDATE-ITEM is a copy of the '
     'port trigger - spec D4)'),
    ('START_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8801_START_DT'), None, False,
     [DATE_CHECK('P8801_START_DT')],
     'CALLING_PARAMETERS.START_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('END_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8801_END_DT'), None, False,
     [DATE_CHECK('P8801_END_DT')],
     'CALLING_PARAMETERS.END_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('P_GRP_ID WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8801_P_GRP_ID'), None, False,
     [CLEAR(['P8801_P_GRP_DESC'])],
     'CALLING_PARAMETERS.P_GRP_ID.WHEN-VALIDATE-ITEM (GRP_NAME = Additional Output; NO_DATA_FOUND message 150 -> the '
     'Popup LOV refuses an unknown group)'),
    ('P_LIC_TYPE WHEN-LIST-CHANGED', 'change', ('ITEM', 'P8801_P_LIC_TYPE'), ('NOT_NULL', None), True,
     [dict(action='NATIVE_SHOW', items='P8801_P_LIC_NBR'),
      CLEAR(['P8801_P_LIC_NBR'], 'FALSE'), dict(action='NATIVE_HIDE', items='P8801_P_LIC_NBR', result='FALSE')],
     'CALLING_PARAMETERS.P_LIC_TYPE.WHEN-LIST-CHANGED (empty: P_LIC_NBR := NULL, invisible; else visible; on page load '
     'as P_LIC_NBR Visible = false)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P8801_REPORT_URL']),
      FOS('SPSS8801.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P8801_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F5 -> PU CHECK_VAL (DESTYPE SCREEN; KEY-F4 PU PRINT_CHECK_VAL differs - spec D1) -> report SPSS8801_ARD '
     '(page 0 button REPORT_PRINT triggers the custom event; standard 13-b)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8801/f345_spss8801.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8801.py, step 04) from
--               analysis/SPSS8801/SPSS8801_apex_page_spec.md, %s, form SPSS8801 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P8801_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS8801_ARD). One-line calls
--               into package SPSS8801 (version 001), FORMS_APX and LOV_APX (unchanged).
-- Contents    : component export INTO application 203530: page 8801 (report parameters)%s.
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
        ('p_page_comment', src('SPSS8801.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS8801.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8801.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير البيانات</div><div class="cg-hero-t">&P8801_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P8801_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P8801_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8801.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8801.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('8801:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS8801 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_08801', '\n'.join(P_))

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
