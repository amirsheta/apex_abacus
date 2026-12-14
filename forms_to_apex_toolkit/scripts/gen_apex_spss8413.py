# -*- coding: utf-8 -*-
"""
gen_apex_spss8413.py - step 04: APEX 21.2 component export of SPSS8413 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS8413 (report parameter form of SPSS8413.rdf, the notice to the owner of an unclaimed BL - إخطار بمضي المدة
النظامية - one BL of a manifest of type 1 with its items): control block CALLING_PARAMETERS (port - head office only -,
manifest, BL) + REP.Run_Product. Page 8413 = hero + static region CALLING_PARAMETERS; page 0 shows PRINT, CLEAR, BACK only
(P8413_REPORT exists, scripts/report_toolbar.py). PRINT -> DA REPORT_PRINT -> SPSS8413.PRINT_CHECK_VAL returns the
ardpdf link of SPSS8413_ARD (plsql/SPSS8413, scripts/gen_ard_spss_reports.py). No search page, no DML.
Clone of gen_apex_spss8412.py (head-office port, manifest Popup LOV) + the BL Popup LOV of gen_apex_spss8110.py.

Design: analysis/SPSS8413/SPSS8413_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8413/f345_spss8413.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8413/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8413.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-10', '20261210000000'
FORM = 'SPSS8413'
PG = 8413
PI = 'P8413_'
SHARED_BASE = 88413                # SPSS forms: 8 + form number
TITLE = 'طباعة إشعار لمالك بوليصة مفتحة بالجمرك'   # SC_SYSTEM_OBJECTS 2532; XML P_MODULE_NAME = SPSS8411 text (spec D8)

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS8413_MANIFESTS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P8413_P_PORT_CD',
                                        P_MFST_TYPE_ITEM='P8413_P_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'السنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'),
      ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'CALLING_PARAMETERS.LOV_MFST_NBR.WHEN-BUTTON-PRESSED / P_MFST_NBR.KEY-LISTVAL (LOV form LOV_VSSL_MFSTS, P_MFST_TYPE; '
     ':GLOBAL.MFST_NBR / MFST_DT = Additional Output; bound to P8413_P_PORT_CD / P8413_P_MFST_TYPE - own LOV)'),
    ('SPSS8413_MANIFEST_BLS', lov_apx.call('LOV_MANIFEST_BLS', P_PORT_ITEM='P8413_P_PORT_CD',
                                           P_MFST_TYPE_ITEM='P8413_P_MFST_TYPE', P_MFST_NBR_ITEM='P8413_P_MFST_NBR',
                                           P_MFST_DT_ITEM='P8413_START_DT'),
     [('D', 'مسلسل البوليصة', 'NUMBER'), ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2'), ('OWNER_NAME', 'المالك', 'VARCHAR2'),
      ('AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2'), ('BL_SHPMT_GNRL_DESC', 'الوصف العام', 'VARCHAR2')],
     'CALLING_PARAMETERS.ITEM465.WHEN-BUTTON-PRESSED / P_BL_SEQ.KEY-LISTVAL (LOV form LOV_VSSL_BLS: P_MFST_TYPE, '
     'P_MFST_NBR, P_MFST_DT, NVL(P_PORT_CD, P_CURR_PORT_CD); :GLOBAL.BL_SEQ; bound to the P8413_ manifest items - own LOV)'),
]

REUSED_LOVS = ['LOV_SD_PORTS']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 8413
R_HERO, R_PARAMS = '8413:plug:HERO', '8413:plug:CALLING_PARAMETERS'
S = 'Source: SPSS8413.CALLING_PARAMETERS.'

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P8413_P_PORT_CD', kind='NATIVE_POPUP_LOV', label='رمـز الـجمـرك', lov='LOV_SD_PORTS', maxlen=4, span=3,
         req_label=True, outputs='PORT_NAME:P8413_P_PORT_NAME',
         comment=S + 'P_PORT_CD (P_LOV_PORT / KEY-LISTVAL -> REP_LOV_SD_PORTS = Popup LOV, name = Additional Output; '
                     'hidden outside head office and set to P_CURR_PORT_CD there - WHEN-NEW-FORM-INSTANCE / PU CHECK_VAL; '
                     'required at head office - spec D4)'),
    dict(name='P8413_P_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الجمرك', newline=False, span=9,
         comment=S + 'P_PORT_NAME (:GLOBAL.PORT_NAME of REP_LOV_SD_PORTS)'),
    dict(name='P8413_P_MFST_NBR', kind='NATIVE_POPUP_LOV', label='رقم المانفيست', lov='SPSS8413_MANIFESTS', maxlen=7,
         span=3, req_label=True, cascade='P8413_P_PORT_CD,P8413_P_MFST_TYPE', outputs='MFST_DT:P8413_START_DT',
         comment=S + 'P_MFST_NBR (Text Item + KEY-LISTVAL / LOV_MFST_NBR -> LOV form LOV_VSSL_MFSTS = Popup LOV; the '
                     'number repeats every year: no manual entry, the date comes with it - spec D5)'),
    dict(name='P8413_START_DT', kind='NATIVE_DISPLAY_ONLY', label='تاريخ المانفيست', span=3, newline=False,
         req_label=True,
         comment=S + "START_DT (Datetime MI-MM-RRRR, non-database; :GLOBAL.MFST_DT of the LOV form, Hijri text; PU "
                     "CHECK_VAL: ' يجب إدخال رقم وتاريخ المانفيست ' when empty - spec D5)"),
    dict(name='P8413_P_BL_SEQ', kind='NATIVE_POPUP_LOV', label='مسلسل البوليصة', lov='SPSS8413_MANIFEST_BLS', maxlen=6,
         span=3, manual=True, req_label=True,
         cascade='P8413_P_PORT_CD,P8413_P_MFST_TYPE,P8413_P_MFST_NBR,P8413_START_DT',
         comment=S + "P_BL_SEQ (Text Item + KEY-LISTVAL / ITEM465 -> LOV form LOV_VSSL_BLS = Popup LOV, typed value "
                     "allowed as in Forms; PU CHECK_VAL: ' يجب إدخال مسلسل البوليصة ' when empty)"),
]
HERO_ITEMS = [
    dict(name='P8413_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS8413 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P8413_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8413.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P8413_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8413 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P8413_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8413.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P8413_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8413 :P_CURR_PORT_NAME (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P8413_P_MFST_TYPE', kind='NATIVE_HIDDEN', value_protected='Y', default='1',  # fixed MFST_TYPE 1 of CHECK_VAL / the RDF, not the Forms initial 2 (user 2026-12-14)
        
         comment='Source: SPSS8413 CALLING_PARAMETERS.P_MFST_TYPE (List Item, not enabled, initial 2, list filled by PU '
                 'V_MFST_TYPE) - the value 1 of the fixed VB.MFST_TYPE = 1 of CHECK_VAL / the RDF, cascade parent of the '
                 'manifest and BL lists (spec D4)'),
    dict(name='P8413_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8413 REP.Run_Product (CHECK_VAL) - ardpdf link of SPSS8413_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8413_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8413_MODULE_ID, FORM_NAME => 'SPSS8413');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS8413.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P8413_REPORT_NO, P_PORT_CD => :P8413_P_PORT_CD, '
     'P_CURR_PORT_NAME => :P8413_P_CURR_PORT_NAME, P_MODULE_ID => :P8413_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8413_MODULE_ID, P_HERO_TITLE => :P8413_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items):
    return dict(action='NATIVE_CLEAR', items=','.join(items))

PRINT_ARGS = ('P_PORT_CD => :P8413_P_PORT_CD, P_MFST_NBR => :P8413_P_MFST_NBR, P_START_DT => :P8413_START_DT, '
              'P_BL_SEQ => :P8413_P_BL_SEQ, P_REPORT_NO => :P8413_REPORT_NO, '
              'P_HERO_TITLE => :P8413_HERO_TITLE, P_CURR_PORT_CD => :P_CURR_PORT_CD, P_REPORT_URL => :P8413_REPORT_URL')
PRINT_SUBMIT = ['P8413_P_PORT_CD', 'P8413_P_MFST_NBR', 'P8413_START_DT', 'P8413_P_BL_SEQ',
                'P8413_REPORT_NO', 'P8413_HERO_TITLE', 'P8413_REPORT_URL']
OPEN_URL = "var u = $v('P8413_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    # port items always rendered, hidden on page load outside head office (conditional_parent_items.py, user 2026-12-09)
    ('PORT HIDE', 'ready', None, ('SERVER', 'NOT SPSS8413.PORT_IS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='NATIVE_HIDE', items='P8413_P_PORT_CD,P8413_P_PORT_NAME')],
     'WHEN-NEW-FORM-INSTANCE (P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible when P_CURR_PORT_CD != 99)'),
    ('P_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8413_P_PORT_CD'), None, False,
     [CLEAR(['P8413_P_PORT_NAME', 'P8413_P_MFST_NBR', 'P8413_START_DT', 'P8413_P_BL_SEQ']),
      FOS('FORMS_APX.CHECK_ERROR(SPSS8413.P_PORT_CD_VALIDATION(P_PORT_CD => :P8413_P_PORT_CD));', ['P8413_P_PORT_CD'])],
     'CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV, check only)'),
    ('P_MFST_NBR CHANGE', 'change', ('ITEM', 'P8413_P_MFST_NBR'), None, False,
     [CLEAR(['P8413_START_DT', 'P8413_P_BL_SEQ'])],
     'CALLING_PARAMETERS.P_MFST_NBR (a new manifest: its date comes again as Additional Output, the BL is chosen again)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P8413_REPORT_URL']),
      FOS('SPSS8413.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P8413_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F5 -> PU CHECK_VAL (SCREEN) / KEY-F4 -> PU PRINT_CHECK_VAL (PRINTER) -> report SPSS8413_ARD '
     '(page 0 button REPORT_PRINT triggers the custom event; standard 13-b - spec D1)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8413/f345_spss8413.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8413.py, step 04) from
--               analysis/SPSS8413/SPSS8413_apex_page_spec.md, %s, form SPSS8413 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P8413_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS8413_ARD). One-line calls
--               into package SPSS8413 (version 001), FORMS_APX and LOV_APX (unchanged).
-- Contents    : component export INTO application 203530: LOVs %s, page 8413 (report parameters).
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
        ('p_page_comment', src('SPSS8413.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS8413.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8413.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير المانفيست</div><div class="cg-hero-t">&P8413_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P8413_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P8413_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8413.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8413.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('8413:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS8413 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_08413', '\n'.join(P_))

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
