# -*- coding: utf-8 -*-
"""
gen_apex_spss8966.py - step 04: APEX 21.2 component export of SPSS8966 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS8966 (report parameter form of SPSS8966.rdf, goods clearance notice per handling company: import manifest
containers unloaded in a Hijri period whose last X-ray inspection action / result is 5/9, 0/0 or 1/4, grouped by the
handling company and the manifest; port, period, manifest number, three action check boxes, handling company): control
block CALLING_PARAMETERS + REP.Run_Product. Page 8966 = hero + static region CALLING_PARAMETERS; page 0 shows PRINT,
CLEAR, BACK only (P8966_REPORT exists, scripts/report_toolbar.py). PRINT -> DA REPORT_PRINT -> SPSS8966.PRINT_CHECK_VAL
returns the ardpdf link of SPSS8966_ARD (plsql/SPSS8966, scripts/gen_ard_spss_reports.py). No search page, no DML.
Clone of gen_apex_spss8965.py: port Select List, required Hijri dates, manifest number Popup LOV (LOV_MANIFEST_NUMBERS,
as SPSS8412), three check boxes, handling company Popup LOV (LOV form LOV_PORT_CONTRACTORS). LOV_APX unchanged (058).

Design: analysis/SPSS8966/SPSS8966_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8966/f345_spss8966.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8966/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8966.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS8966'
PG = 8966
PI = 'P8966_'
SHARED_BASE = 88966                # SPSS forms: 8 + form number
TITLE = 'تقرير إشعار فسح بضاعة'   # XML P_MODULE_NAME

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS8966_PORT_CONTRACTORS', lov_apx.call('LOV_PORT_CONTRACTORS', P_PORT_ITEM='P8966_PORT'),
     [('D', 'رمز الشركة', 'VARCHAR2'), ('PORT_CNTRCTR_ANAME', 'اسم الشركة', 'VARCHAR2'),
      ('PORT_CNTRCTR_ENAME', 'الاسم بالإنجليزي', 'VARCHAR2')],
     'CALLING_PARAMETERS.PORT_CNTRCTR_CD.KEY-LISTVAL / CNTRCTR_BUT (LOV form LOV_PORT_CONTRACTORS with P_CURR_PORT_CD = '
     ':PORT; :GLOBAL.PORT_CNTRCTR_ANAME = Additional Output - own LOV: bound to P8966_PORT)'),
    ('SPSS8966_MANIFESTS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P8966_PORT',
                                        P_MFST_TYPE_ITEM='P8966_P_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'السنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'),
      ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'CALLING_PARAMETERS.LOV_MFST_NBR.WHEN-BUTTON-PRESSED (PU CALL_MFST_LOV -> LOV form LOV_VSSL_MFSTS_REP, P_MFST_TYPE 1, '
     'P_PORT_CD, UNLD_DT between P_START_DT / P_END_DT; :GLOBAL.MFST_NBR; bound to P8966_PORT / P8966_P_MFST_TYPE - '
     'own LOV, no period filter: spec D2)'),
]

REUSED_LOVS = ['LOV_SD_PORTS']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 8966
R_HERO, R_PARAMS = '8966:plug:HERO', '8966:plug:CALLING_PARAMETERS'
S = 'Source: SPSS8966.CALLING_PARAMETERS.'

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P8966_PORT', kind='NATIVE_SELECT_LIST', label='الــجـمــــــــرك', lov='LOV_SD_PORTS', lov_null='NO', span=4,
         comment=S + 'PORT (List Item, non-database; PU PORTS fills it from SD_PORTS = shared LOV LOV_SD_PORTS; value '
                     'P_CURR_PORT_CD, hidden outside head office - WHEN-NEW-FORM-INSTANCE; report parameter P_CURR_PORT_CD '
                     '= vssl_mfsts.port_cd filter of the RDF)'),
    dict(name='P8966_START_DT', kind='NATIVE_TEXT_FIELD', label='خلال الفترة (تاريخ التفريغ) من', maxlen=10, span=3,
         hijri=True, req=True,
         comment=S + "START_DT (Datetime10 MI-MM-RRRR Hijri, Required; report parameter START_DT, UNLD_DT period)"),
    dict(name='P8966_END_DT', kind='NATIVE_TEXT_FIELD', label='إلــــى', maxlen=10, span=3, hijri=True, req=True,
         newline=False,
         comment=S + "END_DT (Datetime10 MI-MM-RRRR Hijri, Required; no END_DT < START_DT check in Forms)"),
    dict(name='P8966_P_MFST_NBR', kind='NATIVE_POPUP_LOV', label='رقم المنافست', lov='SPSS8966_MANIFESTS', maxlen=10,
         span=3, cascade='P8966_PORT,P8966_P_MFST_TYPE',
         comment=S + 'P_MFST_NBR (Number10, non-database, optional; LOV_MFST_NBR -> PU CALL_MFST_LOV -> LOV form '
                     'LOV_VSSL_MFSTS_REP = Popup LOV (spec D2); report parameter P_MFST_NBR, empty = all manifests)'),
    dict(name='P8966_ACT_5_9', kind='NATIVE_SINGLE_CHECKBOX', default='0', span=12,
         label='(العمليه : إختيار الحاوية للفحص بالأشعة) - (النتيجه : تحال للفحص بالأشعة)',
         comment=S + 'ACT_5_9 (Check Box 1 / 0, initial 0; report parameter P_ACT_5_9: last action 5 / result 9)'),
    dict(name='P8966_ACT_0_0', kind='NATIVE_SINGLE_CHECKBOX', default='0', span=12,
         label='(العمليه : ادخال الحاوية) - (النتيجه : دخلت الحاوية للفحص)',
         comment=S + 'ACT_0_0 (Check Box 1 / 0, initial 0; report parameter P_ACT_0_0: last action 0 / result 0)'),
    dict(name='P8966_ACT_1_4', kind='NATIVE_SINGLE_CHECKBOX', default='0', span=12,
         label='(العمليه : فحص بالأشعة) - (النتيجه : لم يتم الفحص-تعاد للأشعة)',
         comment=S + 'ACT_1_4 (Check Box 1 / 0, initial 0; report parameter P_ACT_1_4: last action 1 / result 4; none '
                     'ticked = the three pairs)'),
    dict(name='P8966_PORT_CNTRCTR_CD', kind='NATIVE_POPUP_LOV', label='شركة المناولة', lov='SPSS8966_PORT_CONTRACTORS',
         maxlen=3, span=3, req=True, outputs='PORT_CNTRCTR_ANAME:P8966_PORT_CNTRCTR_ANAME',
         comment=S + 'PORT_CNTRCTR_CD (Char, non-database, Required; KEY-LISTVAL / CNTRCTR_BUT -> LOV form '
                     'LOV_PORT_CONTRACTORS = Popup LOV, name = Additional Output; WHEN-VALIDATE-ITEM check kept: '
                     'PORT_CNTRCTR_CD_VALIDATION; report parameter P_PORT_CNTRCTR_CD - spec D1)'),
    dict(name='P8966_PORT_CNTRCTR_ANAME', kind='NATIVE_DISPLAY_ONLY', label='اسم شركة المناولة', newline=False, span=9,
         comment=S + 'PORT_CNTRCTR_ANAME (Text 2000, non-database, not enabled; :GLOBAL.PORT_CNTRCTR_ANAME)'),
]
HERO_ITEMS = [
    dict(name='P8966_P_MFST_TYPE', kind='NATIVE_HIDDEN', value_protected='Y', default='1',
         comment='Source: SPSS8966 PU CALL_MFST_LOV (P_MFST_TYPE 1 sent to LOV_VSSL_MFSTS_REP) and the fixed '
                 'vsm.mfst_type = 1 of CHECK_VAL / the RDF - cascade parent of the manifest list; no Forms item'),
    dict(name='P8966_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS8966 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P8966_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8966.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P8966_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8966 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P8966_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8966.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P8966_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8966 :P_CURR_PORT_NAME (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P8966_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8966 REP.Run_Product (CHECK_VAL) - ardpdf link of SPSS8966_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8966_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8966_MODULE_ID, FORM_NAME => 'SPSS8966');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS8966.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P8966_REPORT_NO, P_PORT => :P8966_PORT, '
     'P_CURR_PORT_NAME => :P8966_P_CURR_PORT_NAME, P_MODULE_ID => :P8966_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8966_MODULE_ID, P_HERO_TITLE => :P8966_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items, result='TRUE'):
    return dict(action='NATIVE_CLEAR', items=','.join(items), result=result)

PRINT_ARGS = ('P_PORT => :P8966_PORT, P_START_DT => :P8966_START_DT, P_END_DT => :P8966_END_DT, '
              'P_MFST_NBR => :P8966_P_MFST_NBR, P_ACT_5_9 => :P8966_ACT_5_9, P_ACT_0_0 => :P8966_ACT_0_0, '
              'P_ACT_1_4 => :P8966_ACT_1_4, P_PORT_CNTRCTR_CD => :P8966_PORT_CNTRCTR_CD, '
              'P_REPORT_NO => :P8966_REPORT_NO, P_HERO_TITLE => :P8966_HERO_TITLE, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
              'P_REPORT_URL => :P8966_REPORT_URL')
PRINT_SUBMIT = ['P8966_PORT', 'P8966_START_DT', 'P8966_END_DT', 'P8966_P_MFST_NBR', 'P8966_ACT_5_9', 'P8966_ACT_0_0',
                'P8966_ACT_1_4', 'P8966_PORT_CNTRCTR_CD', 'P8966_REPORT_NO', 'P8966_HERO_TITLE', 'P8966_REPORT_URL']
OPEN_URL = "var u = $v('P8966_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

CNTRCTR_CHECK = ('FORMS_APX.CHECK_ERROR(SPSS8966.PORT_CNTRCTR_CD_VALIDATION('
                 'P_PORT_CNTRCTR_CD => :P8966_PORT_CNTRCTR_CD, P_CURR_PORT_CD => :P_CURR_PORT_CD));')

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    # port items always rendered, hidden on page load outside head office (conditional_parent_items.py, user 2026-12-09)
    ('PORT HIDE', 'ready', None, ('SERVER', 'NOT SPSS8966.PORT_IS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='NATIVE_HIDE', items='P8966_PORT')],
     'WHEN-NEW-FORM-INSTANCE (PORT invisible when P_CURR_PORT_CD != 99)'),
    ('START_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8966_START_DT'), None, False,
     [DATE_CHECK('P8966_START_DT')],
     'CALLING_PARAMETERS.START_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('END_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8966_END_DT'), None, False,
     [DATE_CHECK('P8966_END_DT')],
     'CALLING_PARAMETERS.END_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('PORT CHANGE', 'change', ('ITEM', 'P8966_PORT'), None, False,
     [CLEAR(['P8966_P_MFST_NBR', 'P8966_PORT_CNTRCTR_CD', 'P8966_PORT_CNTRCTR_ANAME'])],
     'CALLING_PARAMETERS.PORT (another port: the manifest / handling company lists are bound to it)'),
    ('PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8966_PORT_CNTRCTR_CD'), ('NOT_NULL', None), False,
     [FOS(CNTRCTR_CHECK, ['P8966_PORT_CNTRCTR_CD'])],
     'CALLING_PARAMETERS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV, check only: '
     'PORT_CONTRACTORS status 1 with a PORT_CNTRCTR_DSCHRG_AREAS row of P_CURR_PORT_CD, else رقم شركة المناولة غير صحيح)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P8966_REPORT_URL']),
      FOS('SPSS8966.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P8966_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F5 -> PU CHECK_VAL (KEY-PRINT / KEY-F4 PU PRINT_CHECK_VAL: the same + P_PORT_CNTRCTR_CD, DESTYPE PRINTER - '
     'spec D1) -> report '
     'SPSS8966_ARD (page 0 button REPORT_PRINT triggers the custom event; standard 13-b)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8966/f345_spss8966.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8966.py, step 04) from
--               analysis/SPSS8966/SPSS8966_apex_page_spec.md, %s, form SPSS8966 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P8966_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS8966_ARD). One-line calls
--               into package SPSS8966 (version 001), FORMS_APX and LOV_APX (version 058, unchanged).
-- Contents    : component export INTO application 203530: page 8966 (report parameters)%s.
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
        ('p_page_comment', src('SPSS8966.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS8966.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8966.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير الفحص بالأشعة</div><div class="cg-hero-t">&P8966_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P8966_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P8966_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8966.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8966.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('8966:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS8966 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_08966', '\n'.join(P_))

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
