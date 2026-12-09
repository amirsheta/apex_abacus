# -*- coding: utf-8 -*-
"""
gen_apex_spss8196.py - step 04: APEX 21.2 component export of SPSS8196 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS8196 (report parameter form of SPSS8196.rdf, the endorsed BLs (ENDORSEMENT = 1) of an owner or a shipping
agent, in one manifest or in an endorsement-date period; twin of SPSS8140 + OWNERNAMEPART): control block CALLING_PARAMETERS (port - head office only -, manifest type, period,
manifest number / date, owner, shipping agent) + REP.Run_Product.
Page 8196 = hero + static region CALLING_PARAMETERS; page 0 shows PRINT, CLEAR, BACK only (P8196_REPORT exists,
scripts/report_toolbar.py). PRINT -> DA REPORT_PRINT -> SPSS8196.PRINT_CHECK_VAL returns the ardpdf link of
SPSS8196_ARD. No search page, no DML. Clone of gen_apex_spss8140.py (scripts/gen_common/).

Design: analysis/SPSS8196/SPSS8196_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8196/f345_spss8196.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8196/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8196.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS8196'
PG = 8196
PI = 'P8196_'
SHARED_BASE = 88196                # SPSS forms: 8 + form number
TITLE = 'تقرير البوالص المجيرة خلال فترة'   # SC_SYSTEM_OBJECTS 8608 (the XML P_MODULE_NAME is the SPSS8140 text)

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS8196_MANIFESTS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P8196_PORT',
                                        P_MFST_TYPE_ITEM='P8196_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'السنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'),
      ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'CALLING_PARAMETERS.LOV_MFST_NBR / MFST_NBR.KEY-LISTVAL / WHEN-VALIDATE-ITEM (LOV form LOV_VSSL_MFSTS: P_MFST_TYPE, '
     'P_PORT_CD; :GLOBAL.MFST_NBR / MFST_DT = Additional Output; bound to P8196_PORT / P8196_MFST_TYPE - own LOV, '
     'SPSS8110/8115/8130_MANIFESTS are bound to other page items)'),
    ('SPSS8196_OWNERS', lov_apx.call('LOV_MANIFEST_OWNERS', P_PORT_ITEM='P8196_PORT', P_MFST_TYPE_ITEM='P8196_MFST_TYPE',
                                     P_MFST_NBR_ITEM='P8196_MFST_NBR', P_MFST_DT_ITEM='P8196_MFST_DT'),
     [('D', 'رقم المالك', 'NUMBER'), ('OWNER_NAME', 'اسم المالك', 'VARCHAR2'), ('OWNER_ENG_NAME', 'الاسم الإنجليزي', 'VARCHAR2'),
      ('IMPR_NBR', 'المستورد', 'NUMBER')],
     'CALLING_PARAMETERS.LOV_MFST_OWNER (LOV form LOV_BL_OWNERS: P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT; '
     ':GLOBAL.OWNER_NBR; LOV_APX 035 LOV_MANIFEST_OWNERS; LOV_BL_OWNERS of SPSS2120 reads P0_PAGE_PK)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_MFST_TYPES', 'LOV_SHPG_AGNTS']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 8196
R_HERO, R_PARAMS = '8196:plug:HERO', '8196:plug:CALLING_PARAMETERS'
S = 'Source: SPSS8196.CALLING_PARAMETERS.'

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P8196_PORT', kind='NATIVE_POPUP_LOV', label='الجمرك', lov='LOV_SD_PORTS', maxlen=4, span=4,
         req_label=True,
         comment=S + 'PORT (List Item, PU PORTS: SD_PORTS; hidden and set to P_CURR_PORT_CD outside head office - '
                     'WHEN-NEW-FORM-INSTANCE; Popup LOV as the SPSS report pages - spec D2)'),
    dict(name='P8196_MFST_TYPE', kind='NATIVE_SELECT_LIST', label='نوع المانفيست', lov='LOV_MFST_TYPES', span=3,
         req_label=True, comment=S + 'MFST_TYPE (List Item, required, PU MNFST_TYPE: CG_REF_CODES MFST_TYPES)'),
    dict(name='P8196_START_DT', kind='NATIVE_TEXT_FIELD', label='الفترة من', maxlen=10, span=3, hijri=True,
         comment=S + 'START_DT (Datetime, non-database; with END_DT = the period mode of CHECK_VAL - spec D4)'),
    dict(name='P8196_END_DT', kind='NATIVE_TEXT_FIELD', label='إلى', maxlen=10, span=2, newline=False, hijri=True,
         comment=S + 'END_DT (Datetime, non-database)'),
    dict(name='P8196_MFST_NBR', kind='NATIVE_POPUP_LOV', label='رقم المانفيست', lov='SPSS8196_MANIFESTS', maxlen=7,
         span=4, cascade='P8196_PORT,P8196_MFST_TYPE', outputs='MFST_DT:P8196_MFST_DT',
         comment=S + 'MFST_NBR (Number; WHEN-VALIDATE-ITEM / KEY-LISTVAL / LOV_MFST_NBR -> LOV form LOV_VSSL_MFSTS = '
                     'Popup LOV; the number repeats every year: no manual entry)'),
    dict(name='P8196_MFST_DT', kind='NATIVE_DISPLAY_ONLY', label='تاريخ المانفيست', span=3, newline=False,
         comment=S + 'MFST_DT (Datetime, non-database; :GLOBAL.MFST_DT of the LOV form, Hijri text)'),
    dict(name='P8196_OWNER_NBR', kind='NATIVE_POPUP_LOV', label='رقم المالك', lov='SPSS8196_OWNERS', maxlen=10, span=4,
         cascade='P8196_MFST_NBR',
         comment=S + 'OWNER_NBR (Number; LOV_MFST_OWNER -> LOV form LOV_BL_OWNERS of the manifest = Popup LOV; the owner '
                     'name sent to the report is read by PRINT_CHECK_VAL - spec D5)'),
    dict(name='P8196_OWNER_NAME', kind='NATIVE_TEXT_FIELD', label='المالك', maxlen=100, span=5, newline=False,
         comment=S + 'OWNER_NAME (Text 100; with the period: LIKE %name% filter of CHECK_VAL; the LOV form search of '
                     'OWNER_NAME.WHEN-VALIDATE-ITEM is not kept - spec D5)'),
    dict(name='P8196_OWNERNAMEPART', kind='NATIVE_TEXT_FIELD', label='جزء من اسم المالك', maxlen=100, span=9,
         comment=S + 'OWNERNAMEPART (Text 100, non-database; sent to the report as P_OWNERNAMEPART, not used by the RDF '
                     'query - spec D3)'),
    dict(name='P8196_SHIP_AGENT_NBR', kind='NATIVE_POPUP_LOV', label='وكيل الشحن', lov='LOV_SHPG_AGNTS', maxlen=10,
         span=4, outputs='AGNT_ARBC_NAME:P8196_SHMNT_AGNT_NAME',
         read_only=':P8196_P_SHPG_AGNT_NBR IS NOT NULL',
         comment=S + 'SHIP_AGENT_NBR (Number; WHEN-VALIDATE-ITEM / LOV_SPMT_AGNT -> LOV form LOV_SHPG_AGNTS (type 9, '
                     'status 2) = Popup LOV; locked when :PARAMETER.P_SHPG_AGNT_NBR is set - spec D6)'),
    dict(name='P8196_SHMNT_AGNT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم وكيل الشحن', span=5, newline=False,
         comment=S + 'SHMNT_AGNT_NAME (Text 300, non-database; :GLOBAL.AGNT_ARBC_NAME = Additional Output)'),
]
HERO_ITEMS = [
    dict(name='P8196_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS8196 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P8196_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8196.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P8196_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8196 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P8196_P_SHPG_AGNT_NBR', kind='NATIVE_HIDDEN', value_protected='Y', protect='S', persistent=True,
         comment='Source: SPSS8196 :PARAMETER.P_SHPG_AGNT_NBR (agent of a shipping-agent user; set from the URL as '
                 'SPSS1100, no caller passes it - spec D6)'),
    dict(name='P8196_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8196.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P8196_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8196 :PORT_TITLE (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P8196_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8196 REP.Run_Product (CHECK_VAL) - ardpdf link of SPSS8196_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8196_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8196_MODULE_ID, FORM_NAME => 'SPSS8196');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS8196.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P8196_REPORT_NO, P_PORT => :P8196_PORT, '
     'P_CURR_PORT_NAME => :P8196_P_CURR_PORT_NAME, P_SHIP_AGENT_NBR => :P8196_SHIP_AGENT_NBR, '
     'P_SHMNT_AGNT_NAME => :P8196_SHMNT_AGNT_NAME, P_MODULE_ID => :P8196_MODULE_ID, '
     'P_P_SHPG_AGNT_NBR => :P8196_P_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8196_MODULE_ID, P_HERO_TITLE => :P8196_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items):
    return dict(action='NATIVE_CLEAR', items=','.join(items))

PRINT_ARGS = ('P_PORT => :P8196_PORT, P_MFST_TYPE => :P8196_MFST_TYPE, P_START_DT => :P8196_START_DT, '
              'P_END_DT => :P8196_END_DT, P_MFST_NBR => :P8196_MFST_NBR, P_MFST_DT => :P8196_MFST_DT, '
              'P_OWNER_NBR => :P8196_OWNER_NBR, P_OWNER_NAME => :P8196_OWNER_NAME, '
              'P_SHIP_AGENT_NBR => :P8196_SHIP_AGENT_NBR, P_SHMNT_AGNT_NAME => :P8196_SHMNT_AGNT_NAME, '
              'P_REPORT_NO => :P8196_REPORT_NO, P_HERO_TITLE => :P8196_HERO_TITLE, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
              'P_OWNERNAMEPART => :P8196_OWNERNAMEPART, P_REPORT_URL => :P8196_REPORT_URL')
PRINT_SUBMIT = ['P8196_PORT', 'P8196_MFST_TYPE', 'P8196_START_DT', 'P8196_END_DT', 'P8196_MFST_NBR', 'P8196_MFST_DT',
                'P8196_OWNER_NBR', 'P8196_OWNER_NAME', 'P8196_SHIP_AGENT_NBR', 'P8196_SHMNT_AGNT_NAME',
                'P8196_REPORT_NO', 'P8196_HERO_TITLE', 'P8196_OWNERNAMEPART', 'P8196_REPORT_URL']
OPEN_URL = "var u = $v('P8196_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    # port items always rendered, hidden on page load outside head office (conditional_parent_items.py, user 2026-12-09)
    ('PORT HIDE', 'ready', None, ('SERVER', 'NOT SPSS8196.PORT_IS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='NATIVE_HIDE', items='P8196_PORT')],
     'WHEN-NEW-FORM-INSTANCE (port hidden when P_CURR_PORT_CD != 99)'),
    ('MFST_TYPE WHEN-LIST-CHANGED', 'change', ('ITEM', 'P8196_MFST_TYPE'), None, False,
     [CLEAR(['P8196_MFST_DT', 'P8196_OWNER_NAME'])],
     'CALLING_PARAMETERS.MFST_TYPE.WHEN-LIST-CHANGED (MFST_DT, MFST_NBR, OWNER_NBR, OWNER_NAME := NULL; number and '
     'owner number are cleared by the cascading LOVs; the agent of P_SHPG_AGNT_NBR is kept)'),
    ('START_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8196_START_DT'), None, False,
     [DATE_CHECK('P8196_START_DT')], 'START_DT (Datetime item: Forms refused a wrong date)'),
    ('END_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8196_END_DT'), None, False,
     [DATE_CHECK('P8196_END_DT')], 'END_DT (Datetime item: Forms refused a wrong date)'),
    ('MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8196_MFST_NBR'), None, False,
     [CLEAR(['P8196_START_DT', 'P8196_END_DT'])],
     'CALLING_PARAMETERS.LOV_MFST_NBR / KEY-LISTVAL: a picked manifest clears START_DT / END_DT (the date comes as '
     'Additional Output, the owner number is cleared by its cascading LOV) - spec D4'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P8196_REPORT_URL']),
      FOS('SPSS8196.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P8196_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F4 / KEY-F5 -> PU CHECK_VAL (count, report SPSS8196_ARD with the chosen port - spec D2); KEY-PRINT ran the report without the count and '
     'PU PRINT_CHECK_VAL is never called - spec D1 (page 0 button REPORT_PRINT triggers the custom event; standard 13-b)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8196/f345_spss8196.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8196.py, step 04) from
--               analysis/SPSS8196/SPSS8196_apex_page_spec.md, %s, form SPSS8196 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P8196_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS8196_ARD). One-line calls
--               into package SPSS8196 (version 001), FORMS_APX and LOV_APX (unchanged).
-- Contents    : component export INTO application 203530: LOVs %s, page 8196 (report parameters).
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
        ('p_page_comment', src('SPSS8196.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS8196.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8196.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير المانفيست</div><div class="cg-hero-t">&P8196_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P8196_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P8196_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8196.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8196.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('8196:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS8196 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_08196', '\n'.join(P_))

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
