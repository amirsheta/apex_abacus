# -*- coding: utf-8 -*-
"""
gen_apex_spss8951.py - step 04: APEX 21.2 component export of SPSS8951 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS8951 (report parameter form of SPSS8951.rdf, every container inspected by the X-ray device in a Hijri
period: detailed list or statistics per day, optional importer and broker licence): control block
CALLING_PARAMETERS + REP.Run_Product. Page 8951 = hero + static region CALLING_PARAMETERS; page 0 shows
PRINT, CLEAR, BACK only (P8951_REPORT exists, scripts/report_toolbar.py). PRINT -> DA REPORT_PRINT ->
SPSS8951.PRINT_CHECK_VAL returns the ardpdf link of SPSS8951_ARD (plsql/SPSS8951, scripts/gen_ard_spss_reports.py).
No search page, no DML. Clone of gen_apex_spss8801.py + importer / broker Popup LOVs (LOV_APX 053) + radio P_REP_SELECT.

Design: analysis/SPSS8951/SPSS8951_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8951/f345_spss8951.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8951/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8951.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS8951'
PG = 8951
PI = 'P8951_'
SHARED_BASE = 88951                # SPSS forms: 8 + form number
TITLE = 'تقرير بجميع الحاويات التي تم فحصها بجهاز الأشعة'   # XML P_MODULE_NAME

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS8951_IMPORTERS', lov_apx.call('LOV_BROKER_IMPORTERS', P_PORT_ITEM='P8951_P_PORT_CD',
                                        P_DEFAULT_PORT_ITEM='P_CURR_PORT_CD', P_LIC_TYPE_ITEM='P8951_P_LIC_TYPE',
                                        P_LIC_NBR_ITEM='P8951_P_LIC_NBR'),
     [('D', 'رقم المستورد', 'VARCHAR2'), ('ARBC_IMPR_NAME', 'اسم المستورد', 'VARCHAR2')],
     'CALLING_PARAMETERS.P_IMPR_NBR.KEY-LISTVAL / IMPR_NBR_B (LOV form LOV_IMPR of the port, or LOV_BRKR_IMPR when a '
     'licence is chosen; :GLOBAL.IMPR_NAME = Additional Output - own LOV)'),
    ('SPSS8951_BROKERS', lov_apx.call('LOV_BROKERS', P_PORT_ITEM='P8951_P_PORT_CD', P_DEFAULT_PORT_ITEM='P_CURR_PORT_CD',
                                      P_LIC_TYPE_ITEM='P8951_P_LIC_TYPE', P_IMPR_ITEM='P8951_P_IMPR_NBR'),
     [('D', 'رقم الرخصة', 'VARCHAR2'), ('BRKR_NAME', 'اسم المخلص', 'VARCHAR2')],
     'CALLING_PARAMETERS.P_LIC_NBR.KEY-LISTVAL / BRKR_B (LOV form LOV_BRKR, or LOV_BRKR_IMPR when an importer is chosen; '
     'BRKR_NAME = Additional Output - own LOV)'),
    ('SPSS8951_LICENSE_TYPES', lov_apx.call('REFERENCE_CODES', P_DOMAIN='LICENSE TYPE'), None,
     'CALLING_PARAMETERS.P_LIC_TYPE (PU LIC_TYPE: CG_REF_CODES LICENSE TYPE -> Select List)'),
]

REUSED_LOVS = ['LOV_SD_PORTS']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 8951
R_HERO, R_PARAMS = '8951:plug:HERO', '8951:plug:CALLING_PARAMETERS'
S = 'Source: SPSS8951.CALLING_PARAMETERS.'

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P8951_P_PORT_CD', kind='NATIVE_POPUP_LOV', label='رمز الجمرك', lov='LOV_SD_PORTS', maxlen=4, span=3,
         outputs='PORT_NAME:P8951_P_PORT_NAME',
         comment=S + 'P_PORT_CD (P_LOV_PORT / KEY-LISTVAL -> REP_LOV_SD_PORTS = Popup LOV, name = Additional Output; '
                     'hidden outside head office - WHEN-NEW-FORM-INSTANCE; empty at head office = no rows, spec D3)'),
    dict(name='P8951_P_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الجمرك', newline=False, span=9,
         comment=S + 'P_PORT_NAME (not enterable; :GLOBAL.PORT_NAME of REP_LOV_SD_PORTS)'),
    dict(name='P8951_START_DT', kind='NATIVE_TEXT_FIELD', label='من تاريخ', maxlen=10, span=3, hijri=True, req_label=True,
         comment=S + "START_DT (Datetime10 MI-MM-RRRR Hijri, WHEN-VALIDATE-ITEM VALID_HIJ_DATE; required by CHECK_VAL "
                     "DispArbMsg(1,90); inspection date INSPCT_ACTN_DATE)"),
    dict(name='P8951_END_DT', kind='NATIVE_TEXT_FIELD', label='إلى تاريخ', maxlen=10, span=3, hijri=True, req_label=True,
         newline=False,
         comment=S + "END_DT (Datetime10 MI-MM-RRRR Hijri, WHEN-VALIDATE-ITEM VALID_HIJ_DATE; END_DT < START_DT -> "
                     "DispArbMsg(1,50))"),
    dict(name='P8951_P_IMPR_NBR', kind='NATIVE_POPUP_LOV', label='رقم المستورد', lov='SPSS8951_IMPORTERS', maxlen=11,
         span=3, outputs='ARBC_IMPR_NAME:P8951_P_IMPR_NAME',
         comment=S + 'P_IMPR_NBR (Number, non-database, optional; KEY-LISTVAL / IMPR_NBR_B -> LOV_IMPR or LOV_BRKR_IMPR = '
                     'Popup LOV, name = Additional Output; WHEN-VALIDATE-ITEM check kept: IMPR_NBR_VALIDATION)'),
    dict(name='P8951_P_IMPR_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم المستورد', newline=False, span=9,
         comment=S + 'P_IMPR_NAME (Text 100, non-database, not enterable)'),
    dict(name='P8951_P_LIC_TYPE', kind='NATIVE_SELECT_LIST', label='نوع رخصة المخلص', lov='SPSS8951_LICENSE_TYPES',
         span=3,
         comment=S + 'P_LIC_TYPE (List Item, non-database, optional; PU LIC_TYPE fills it from CG_REF_CODES LICENSE TYPE)'),
    dict(name='P8951_P_LIC_NBR', kind='NATIVE_POPUP_LOV', label='رقم الرخصة', lov='SPSS8951_BROKERS', maxlen=10, span=3,
         newline=False, outputs='BRKR_NAME:P8951_BRKR_NAME',
         comment=S + 'P_LIC_NBR (Number, non-database, not enabled until a licence type is chosen - WHEN-LIST-CHANGED -> '
                     'locked by DA; KEY-LISTVAL / BRKR_B -> LOV_BRKR or LOV_BRKR_IMPR = Popup LOV, BRKR_NAME = Additional '
                     'Output; WHEN-VALIDATE-ITEM check kept: LIC_NBR_VALIDATION)'),
    dict(name='P8951_BRKR_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم المخلص', newline=False, span=6,
         comment=S + 'BRKR_NAME (Text 100, non-database, not enterable)'),
    dict(name='P8951_P_REP_SELECT', kind='NATIVE_RADIOGROUP', label='نوع التقرير', span=6, default='1', lov_null='NO',
         static='STATIC2:تفصيلي;1,إحصائي;2',
         comment=S + 'P_REP_SELECT (Radio Group R1 = 1 تفصيلي / R2 = 2 إحصائي, initial 1; report section M_CG$G_MAS_G_GRPFR '
                     'for 1, M_1 for 2)'),
]
HERO_ITEMS = [
    dict(name='P8951_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS8951 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P8951_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8951.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P8951_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8951 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P8951_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8951.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P8951_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8951 :P_CURR_PORT_NAME (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P8951_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8951 REP.Run_Product (CHECK_VAL) - ardpdf link of SPSS8951_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8951_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8951_MODULE_ID, FORM_NAME => 'SPSS8951');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS8951.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P8951_REPORT_NO, P_PORT_CD => :P8951_P_PORT_CD, '
     'P_CURR_PORT_NAME => :P8951_P_CURR_PORT_NAME, P_MODULE_ID => :P8951_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8951_MODULE_ID, P_HERO_TITLE => :P8951_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items, result='TRUE'):
    return dict(action='NATIVE_CLEAR', items=','.join(items), result=result)

PRINT_ARGS = ('P_PORT_CD => :P8951_P_PORT_CD, P_START_DT => :P8951_START_DT, P_END_DT => :P8951_END_DT, '
              'P_IMPR_NBR => :P8951_P_IMPR_NBR, P_LIC_TYPE => :P8951_P_LIC_TYPE, P_LIC_NBR => :P8951_P_LIC_NBR, '
              'P_REP_SELECT => :P8951_P_REP_SELECT, P_REPORT_NO => :P8951_REPORT_NO, '
              'P_HERO_TITLE => :P8951_HERO_TITLE, P_CURR_PORT_CD => :P_CURR_PORT_CD, P_REPORT_URL => :P8951_REPORT_URL')
PRINT_SUBMIT = ['P8951_P_PORT_CD', 'P8951_START_DT', 'P8951_END_DT', 'P8951_P_IMPR_NBR', 'P8951_P_LIC_TYPE',
                'P8951_P_LIC_NBR', 'P8951_P_REP_SELECT', 'P8951_REPORT_NO', 'P8951_HERO_TITLE', 'P8951_REPORT_URL']
OPEN_URL = "var u = $v('P8951_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

IMPR_CHECK = ('FORMS_APX.CHECK_ERROR(SPSS8951.IMPR_NBR_VALIDATION(P_PORT_CD => :P8951_P_PORT_CD, '
              'P_IMPR_NBR => :P8951_P_IMPR_NBR, P_LIC_TYPE => :P8951_P_LIC_TYPE, P_LIC_NBR => :P8951_P_LIC_NBR, '
              'P_CURR_PORT_CD => :P_CURR_PORT_CD));')
LIC_CHECK = ('FORMS_APX.CHECK_ERROR(SPSS8951.LIC_NBR_VALIDATION(P_PORT_CD => :P8951_P_PORT_CD, '
             'P_IMPR_NBR => :P8951_P_IMPR_NBR, P_LIC_TYPE => :P8951_P_LIC_TYPE, P_LIC_NBR => :P8951_P_LIC_NBR, '
             'P_CURR_PORT_CD => :P_CURR_PORT_CD));')
CHECK_ITEMS = ['P8951_P_PORT_CD', 'P8951_P_IMPR_NBR', 'P8951_P_LIC_TYPE', 'P8951_P_LIC_NBR']

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    # port items always rendered, hidden on page load outside head office (conditional_parent_items.py, user 2026-12-09)
    ('PORT HIDE', 'ready', None, ('SERVER', 'NOT SPSS8951.PORT_IS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='NATIVE_HIDE', items='P8951_P_PORT_CD,P8951_P_PORT_NAME')],
     'WHEN-NEW-FORM-INSTANCE (P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible when P_CURR_PORT_CD != 99)'),
    ('P_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8951_P_PORT_CD'), None, False,
     [CLEAR(['P8951_P_PORT_NAME'])],
     'CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV; the Popup LOV '
     'refuses an unknown port)'),
    ('START_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8951_START_DT'), None, False,
     [DATE_CHECK('P8951_START_DT')],
     'CALLING_PARAMETERS.START_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('END_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8951_END_DT'), None, False,
     [DATE_CHECK('P8951_END_DT')],
     'CALLING_PARAMETERS.END_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('P_IMPR_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8951_P_IMPR_NBR'), ('NOT_NULL', None), False,
     [FOS(IMPR_CHECK, CHECK_ITEMS), CLEAR(['P8951_P_IMPR_NAME'], 'FALSE')],
     'CALLING_PARAMETERS.P_IMPR_NBR.WHEN-VALIDATE-ITEM (name = Additional Output; the check stays: BRKIMPS of the '
     'licence -> DispArbMsg(21,965), else IMPORTERS of the port -> DispArbMsg(1,130); empty -> name NULL)'),
    ('P_LIC_TYPE WHEN-LIST-CHANGED', 'change', ('ITEM', 'P8951_P_LIC_TYPE'), ('NOT_NULL', None), True,
     [dict(action='UNLOCK', items='P8951_P_LIC_NBR'),
      CLEAR(['P8951_P_LIC_NBR', 'P8951_BRKR_NAME'], 'FALSE'), dict(action='LOCK', items='P8951_P_LIC_NBR', result='FALSE')],
     'CALLING_PARAMETERS.P_LIC_TYPE.WHEN-LIST-CHANGED / WHEN-VALIDATE-ITEM (empty: P_LIC_NBR / BRKR_NAME := NULL, '
     'P_LIC_NBR not enabled -> locked; else enabled; on page load as P_LIC_NBR Enabled = false)'),
    ('P_LIC_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8951_P_LIC_NBR'), ('NOT_NULL', None), False,
     [FOS(LIC_CHECK, CHECK_ITEMS), CLEAR(['P8951_BRKR_NAME'], 'FALSE')],
     'CALLING_PARAMETERS.P_LIC_NBR.WHEN-VALIDATE-ITEM (BRKR_NAME = Additional Output; the check stays: BRKR_MSTR '
     '-> DispArbMsg(25,20), BRKIMPS of the importer -> DispArbMsg(21,960); empty P_LIC_NBR: Forms empties P_LIC_TYPE - '
     'spec D6)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P8951_REPORT_URL']),
      FOS('SPSS8951.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P8951_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F4 / KEY-F5 -> PU CHECK_VAL (KEY-PRINT PU PRINT_CHECK_VAL is the same with DESTYPE PRINTER) -> report '
     'SPSS8951_ARD (page 0 button REPORT_PRINT triggers the custom event; standard 13-b)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8951/f345_spss8951.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8951.py, step 04) from
--               analysis/SPSS8951/SPSS8951_apex_page_spec.md, %s, form SPSS8951 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P8951_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS8951_ARD). One-line calls
--               into package SPSS8951 (version 001), FORMS_APX and LOV_APX (version 053).
-- Contents    : component export INTO application 203530: page 8951 (report parameters)%s.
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
        ('p_page_comment', src('SPSS8951.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS8951.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8951.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير الفحص بالأشعة</div><div class="cg-hero-t">&P8951_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P8951_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P8951_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8951.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8951.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('8951:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS8951 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_08951', '\n'.join(P_))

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
