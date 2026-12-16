# -*- coding: utf-8 -*-
"""
gen_apex_spss8958.py - step 04: APEX 21.2 component export of SPSS8958 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS8958 (report parameter form of SPSS8958.rdf / SPSS8961.rdf, containers selected for the X-ray device and
not inspected yet, detailed or statistics, Hijri period, declaration, broker licence, import or export): control block
CALLING_PARAMETERS + REP.Run_Product. Page 8958 = hero + static region CALLING_PARAMETERS; page 0 shows
PRINT, CLEAR, BACK only (P8958_REPORT exists, scripts/report_toolbar.py). PRINT -> DA REPORT_PRINT ->
SPSS8958.PRINT_CHECK_VAL returns the ardpdf link of SPSS8958_ARD or SPSS8961_ARD by REPORT_TYPE (plsql/SPSS8958,
scripts/gen_ard_spss_reports.py). No search page, no DML. Clone of gen_apex_spss8952.py + licence type / broker Popup
LOV of gen_apex_spss8951.py (LOV_APX 057 LOV_BROKERS without importer) + radio REPORT_TYPE.

Design: analysis/SPSS8958/SPSS8958_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8958/f345_spss8958.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8958/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8958.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS8958'
PG = 8958
PI = 'P8958_'
SHARED_BASE = 88958                # SPSS forms: 8 + form number
# the form XML P_MODULE_NAME is a copy of SPSS8951; CHECK_VAL names the report by REPORT_TYPE (spec D1)
TITLE = 'تقرير تفصيلى بالحاويات المختارة للفحص بالأشعة ولم يتم فحصها'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS8958_DECLARATIONS', lov_apx.call('LOV_DIRECTION_DECLARATIONS', P_PORT_ITEM='P_CURR_PORT_CD',
                                           P_DIRECTION_ITEM='P8958_DCLTN_TYPE'),
     [('D', 'رقم البيان', 'VARCHAR2'), ('DCLTN_DT', 'تاريخ البيان', 'VARCHAR2'), ('TYPE_NAME', 'نوع البيان', 'VARCHAR2'),
      ('DCLTN_STA_DESC', 'حالة البيان', 'VARCHAR2'), ('IMPR_NAME', 'المستورد/المصدر', 'VARCHAR2'),
      ('DCLTN_ISN', 'الرقم المبدئي', 'VARCHAR2', False)],
     'CALLING_PARAMETERS.DCLTN_NBR.KEY-LISTVAL / LOV_DECLT_NBR -> PU CHECK_LIST_VAL -> LOV form LOV_DCLTN (PORT_CD = '
     ':PARAMETER.P_CURR_PORT_CD, ONLY_IMP_OR_EXP = :DCLTN_TYPE; :GLOBAL.DCLTN_DT / DCLTN_ISN = Additional Outputs - '
     'own LOV)'),
    ('SPSS8958_BROKERS', lov_apx.call('LOV_BROKERS', P_PORT_ITEM='P8958_P_PORT_CD', P_DEFAULT_PORT_ITEM='P_CURR_PORT_CD',
                                      P_LIC_TYPE_ITEM='P8958_P_LIC_TYPE'),
     [('D', 'رقم الرخصة', 'VARCHAR2'), ('BRKR_NAME', 'اسم المخلص', 'VARCHAR2')],
     'CALLING_PARAMETERS.P_LIC_NBR.KEY-LISTVAL / BRKR_B (LOV form LOV_BRKR with LIC_TYPE, PORT_CD; BRKR_NAME = '
     'Additional Output - own LOV; LOV_APX 057: no importer item)'),
    ('SPSS8958_LICENSE_TYPES', lov_apx.call('REFERENCE_CODES', P_DOMAIN='LICENSE TYPE'), None,
     'CALLING_PARAMETERS.P_LIC_TYPE (PU LIC_TYPE: CG_REF_CODES LICENSE TYPE -> Select List)'),
]

REUSED_LOVS = ['LOV_SD_PORTS']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 8958
R_HERO, R_PARAMS = '8958:plug:HERO', '8958:plug:CALLING_PARAMETERS'
S = 'Source: SPSS8958.CALLING_PARAMETERS.'

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1); DCLTN_TYPE first: the declaration needs it (spec 4)
    dict(name='P8958_P_PORT_CD', kind='NATIVE_POPUP_LOV', label='رمز الجمرك', lov='LOV_SD_PORTS', maxlen=4, span=3,
         outputs='PORT_NAME:P8958_P_PORT_NAME',
         comment=S + 'P_PORT_CD (P_LOV_PORT / KEY-LISTVAL -> REP_LOV_SD_PORTS = Popup LOV, name = Additional Output; '
                     'hidden outside head office - WHEN-NEW-FORM-INSTANCE; report parameter P_CURR_PORT_CD; empty at head office = '
                     'no port name and zero declaration counts in the report, spec D3)'),
    dict(name='P8958_P_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الجمرك', newline=False, span=9,
         comment=S + 'P_PORT_NAME (not enterable; :GLOBAL.PORT_NAME of REP_LOV_SD_PORTS)'),
    dict(name='P8958_DCLTN_TYPE', kind='NATIVE_SELECT_LIST', label='نوع البيان', span=3, default='1', lov_null='NO',
         static='STATIC2:وارد;1,صادر;2',
         comment=S + 'DCLTN_TYPE (List Item, non-database, initial 1: 1 وارد / 2 صادر; report parameter P_DCLTN_TYPE: '
                     'branch 1 of Q_1 for 1, branch 2 for 2)'),
    dict(name='P8958_DCLTN_NBR', kind='NATIVE_POPUP_LOV', label='رقم البيان', lov='SPSS8958_DECLARATIONS', maxlen=11,
         span=3, newline=False, cascade='P8958_DCLTN_TYPE',
         outputs='DCLTN_ISN:P8958_P_DCLTN_ISN,DCLTN_DT:P8958_DCLTN_DT',
         comment=S + 'DCLTN_NBR (Number 6, non-database, optional; KEY-LISTVAL / LOV_DECLT_NBR -> PU CHECK_LIST_VAL -> '
                     'LOV form LOV_DCLTN = Popup LOV, DCLTN_ISN / DCLTN_DT = Additional Outputs; WHEN-NEW-ITEM-INSTANCE '
                     'type first = cascading parent DCLTN_TYPE; WHEN-VALIDATE-ITEM kept: DCLTN_NBR_VALIDATION)'),
    dict(name='P8958_DCLTN_DT', kind='NATIVE_TEXT_FIELD', label='تاريخ البيان', maxlen=10, span=3, newline=False,
         comment=S + 'DCLTN_DT (Datetime10, non-database; filled by the declaration LOV / WHEN-VALIDATE-ITEM of '
                     'DCLTN_NBR; not sent to the report - readonly Text Field, spec D10)'),
    dict(name='P8958_P_DCLTN_ISN', kind='NATIVE_HIDDEN', value_protected='N',
         comment=S + 'P_DCLTN_ISN (not on a canvas; :GLOBAL.DCLTN_ISN / WHEN-VALIDATE-ITEM of DCLTN_NBR; report '
                     'parameter P_DCLTN_ISN)'),
    dict(name='P8958_START_DT', kind='NATIVE_TEXT_FIELD', label='من تاريخ', maxlen=10, span=3, hijri=True,
         comment=S + "START_DT (Datetime10 MI-MM-RRRR Hijri, WHEN-VALIDATE-ITEM VALID_HIJ_DATE; optional; inspection "
                     "date INSPCT_ACTN_DATE)"),
    dict(name='P8958_END_DT', kind='NATIVE_TEXT_FIELD', label='إلى تاريخ', maxlen=10, span=3, hijri=True,
         newline=False,
         comment=S + "END_DT (Datetime10 MI-MM-RRRR Hijri, WHEN-VALIDATE-ITEM VALID_HIJ_DATE; END_DT < START_DT -> "
                     "CHECK_VAL stops, spec D7)"),
    dict(name='P8958_P_LIC_TYPE', kind='NATIVE_SELECT_LIST', label='نوع رخصة المخلص', lov='SPSS8958_LICENSE_TYPES',
         span=3,
         comment=S + 'P_LIC_TYPE (List Item, non-database, optional; PU LIC_TYPE fills it from CG_REF_CODES LICENSE TYPE)'),
    dict(name='P8958_P_LIC_NBR', kind='NATIVE_POPUP_LOV', label='رقمها', lov='SPSS8958_BROKERS', maxlen=10, span=3,
         newline=False, outputs='BRKR_NAME:P8958_BRKR_NAME',
         comment=S + 'P_LIC_NBR (Number, non-database, not enabled until a licence type is chosen - WHEN-LIST-CHANGED -> '
                     'locked by DA; KEY-LISTVAL / BRKR_B -> LOV_BRKR = Popup LOV, BRKR_NAME = Additional Output; '
                     'WHEN-VALIDATE-ITEM check kept: LIC_NBR_VALIDATION)'),
    dict(name='P8958_BRKR_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم المخلص', newline=False, span=6,
         comment=S + 'BRKR_NAME (Text 100, non-database, not enterable)'),
    dict(name='P8958_REPORT_TYPE', kind='NATIVE_RADIOGROUP', label='نوع التقرير', span=6, default='1', lov_null='NO',
         static='STATIC2:تفصيلي;1,إحصائي;2',
         comment=S + 'REPORT_TYPE (Radio Group, initial 1: 1 -> SPSS8958.rdf detailed, 2 -> SPSS8961.rdf statistics; '
                     'P_MODULE_NAME of the report by the type)'),
]
HERO_ITEMS = [
    dict(name='P8958_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS8958 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P8958_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8958.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P8958_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8958 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P8958_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8958.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P8958_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8958 :P_CURR_PORT_NAME (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P8958_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8958 REP.Run_Product (CHECK_VAL) - ardpdf link of SPSS8958_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8958_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8958_MODULE_ID, FORM_NAME => 'SPSS8958');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS8958.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P8958_REPORT_NO, P_PORT_CD => :P8958_P_PORT_CD, '
     'P_CURR_PORT_NAME => :P8958_P_CURR_PORT_NAME, P_MODULE_ID => :P8958_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8958_MODULE_ID, P_HERO_TITLE => :P8958_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items, result='TRUE'):
    return dict(action='NATIVE_CLEAR', items=','.join(items), result=result)

PRINT_ARGS = ('P_PORT_CD => :P8958_P_PORT_CD, P_START_DT => :P8958_START_DT, P_END_DT => :P8958_END_DT, '
              'P_DCLTN_NBR => :P8958_DCLTN_NBR, P_DCLTN_ISN => :P8958_P_DCLTN_ISN, P_DCLTN_TYPE => :P8958_DCLTN_TYPE, '
              'P_LIC_TYPE => :P8958_P_LIC_TYPE, P_LIC_NBR => :P8958_P_LIC_NBR, P_REPORT_TYPE => :P8958_REPORT_TYPE, '
              'P_REPORT_NO => :P8958_REPORT_NO, P_CURR_PORT_CD => :P_CURR_PORT_CD, P_REPORT_URL => :P8958_REPORT_URL')
PRINT_SUBMIT = ['P8958_P_PORT_CD', 'P8958_START_DT', 'P8958_END_DT', 'P8958_DCLTN_NBR', 'P8958_P_DCLTN_ISN',
                'P8958_DCLTN_TYPE', 'P8958_P_LIC_TYPE', 'P8958_P_LIC_NBR', 'P8958_REPORT_TYPE', 'P8958_REPORT_NO',
                'P8958_REPORT_URL']
OPEN_URL = "var u = $v('P8958_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

DCLTN_CHECK = ('FORMS_APX.CHECK_ERROR(SPSS8958.DCLTN_NBR_VALIDATION(P_DCLTN_NBR => :P8958_DCLTN_NBR, '
               'P_DCLTN_TYPE => :P8958_DCLTN_TYPE, P_DCLTN_ISN => :P8958_P_DCLTN_ISN));')
DCLTN_ITEMS = ['P8958_DCLTN_NBR', 'P8958_DCLTN_TYPE', 'P8958_P_DCLTN_ISN']
LIC_CHECK = ('FORMS_APX.CHECK_ERROR(SPSS8958.LIC_NBR_VALIDATION(P_PORT_CD => :P8958_P_PORT_CD, '
             'P_LIC_TYPE => :P8958_P_LIC_TYPE, P_LIC_NBR => :P8958_P_LIC_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD));')
LIC_ITEMS = ['P8958_P_PORT_CD', 'P8958_P_LIC_TYPE', 'P8958_P_LIC_NBR']

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    # port items always rendered, hidden on page load outside head office (conditional_parent_items.py, user 2026-12-09)
    ('PORT HIDE', 'ready', None, ('SERVER', 'NOT SPSS8958.PORT_IS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='NATIVE_HIDE', items='P8958_P_PORT_CD,P8958_P_PORT_NAME')],
     'WHEN-NEW-FORM-INSTANCE (P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible when P_CURR_PORT_CD != 99)'),
    ('P_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8958_P_PORT_CD'), None, False,
     [CLEAR(['P8958_P_PORT_NAME'])],
     'CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV; the Popup LOV '
     'refuses an unknown port)'),
    ('DCLTN_TYPE WHEN-LIST-CHANGED', 'change', ('ITEM', 'P8958_DCLTN_TYPE'), None, False,
     [CLEAR(['P8958_DCLTN_NBR', 'P8958_P_DCLTN_ISN', 'P8958_DCLTN_DT'])],
     'CALLING_PARAMETERS.DCLTN_NBR / DCLTN_DT.WHEN-NEW-ITEM-INSTANCE (type first): a declaration of the other '
     'direction no longer matches - cleared (cascading parent of the Popup LOV)'),
    ('DCLTN_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8958_DCLTN_NBR'), ('NOT_NULL', None), False,
     [FOS(DCLTN_CHECK, DCLTN_ITEMS), CLEAR(['P8958_P_DCLTN_ISN', 'P8958_DCLTN_DT'], 'FALSE')],
     'CALLING_PARAMETERS.DCLTN_NBR.WHEN-VALIDATE-ITEM (COUNT of DECLARATIONS of the number and direction: 1 -> '
     'P_DCLTN_ISN / DCLTN_DT, 0 -> DispArbMsg(1,120), > 1 -> CHECK_LIST_VAL list = pick from the Popup LOV, spec D6; '
     'empty -> ISN / date emptied)'),
    ('START_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8958_START_DT'), None, False,
     [DATE_CHECK('P8958_START_DT')],
     'CALLING_PARAMETERS.START_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('END_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8958_END_DT'), None, False,
     [DATE_CHECK('P8958_END_DT')],
     'CALLING_PARAMETERS.END_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('P_LIC_TYPE WHEN-LIST-CHANGED', 'change', ('ITEM', 'P8958_P_LIC_TYPE'), ('NOT_NULL', None), True,
     [dict(action='UNLOCK', items='P8958_P_LIC_NBR'),
      CLEAR(['P8958_P_LIC_NBR', 'P8958_BRKR_NAME'], 'FALSE'), dict(action='LOCK', items='P8958_P_LIC_NBR', result='FALSE')],
     'CALLING_PARAMETERS.P_LIC_TYPE.WHEN-LIST-CHANGED / WHEN-VALIDATE-ITEM (empty: P_LIC_NBR / BRKR_NAME := NULL, '
     'P_LIC_NBR not enabled -> locked; else enabled; on page load as P_LIC_NBR Enabled = false)'),
    ('P_LIC_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8958_P_LIC_NBR'), ('NOT_NULL', None), False,
     [FOS(LIC_CHECK, LIC_ITEMS), CLEAR(['P8958_BRKR_NAME'], 'FALSE')],
     'CALLING_PARAMETERS.P_LIC_NBR.WHEN-VALIDATE-ITEM (BRKR_NAME = Additional Output; the check stays: BRKR_MSTR '
     '-> DispArbMsg(25,20); empty P_LIC_NBR: Forms empties P_LIC_TYPE - spec D9)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P8958_REPORT_URL']),
      FOS('SPSS8958.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P8958_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F5 -> PU CHECK_VAL (KEY-PRINT / KEY-F4 PU PRINT_CHECK_VAL is the same with DESTYPE PRINTER) -> report '
     'SPSS8958_ARD (REPORT_TYPE 1) / SPSS8961_ARD (REPORT_TYPE 2) (page 0 button REPORT_PRINT triggers the custom '
     'event; standard 13-b)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8958/f345_spss8958.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8958.py, step 04) from
--               analysis/SPSS8958/SPSS8958_apex_page_spec.md, %s, form SPSS8958 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P8958_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS8958_ARD). One-line calls
--               into package SPSS8958 (version 001), FORMS_APX and LOV_APX (version 057).
-- Contents    : component export INTO application 203530: page 8958 (report parameters)%s.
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
        ('p_page_comment', src('SPSS8958.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS8958.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8958.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير الفحص بالأشعة</div><div class="cg-hero-t">&P8958_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P8958_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P8958_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8958.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8958.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('8958:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS8958 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_08958', '\n'.join(P_))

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
