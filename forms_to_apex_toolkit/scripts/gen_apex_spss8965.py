# -*- coding: utf-8 -*-
"""
gen_apex_spss8965.py - step 04: APEX 21.2 component export of SPSS8965 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS8965 (report parameter form of SPSS8965.rdf, goods clearance notice per handling company: import
declarations with more than one container whose last X-ray inspection action / result is 5/9, 0/0 or 1/4, grouped by
the handling company (PORT_CNTRCTR_CD); Hijri declaration period, declaration number / type / group / status, three
action check boxes, handling company): control block CALLING_PARAMETERS + REP.Run_Product. Page 8965 = hero +
static region CALLING_PARAMETERS; page 0 shows PRINT, CLEAR, BACK only (P8965_REPORT exists, scripts/report_toolbar.py).
PRINT -> DA REPORT_PRINT -> SPSS8965.PRINT_CHECK_VAL returns the ardpdf link of SPSS8965_ARD (plsql/SPSS8965,
scripts/gen_ard_spss_reports.py). No search page, no DML. Clone of gen_apex_spss8957.py: port Select List, optional
Hijri dates, status Select List (LOV_APX 058 LOV_DECLARATION_STATUS_NAMES with P_STATUS_CODES 3,7,15,17), group number
checked by FOS (name returned), three check boxes, handling company Popup LOV (LOV form LOV_PORT_CONTRACTORS).

Design: analysis/SPSS8965/SPSS8965_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8965/f345_spss8965.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8965/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8965.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS8965'
PG = 8965
PI = 'P8965_'
SHARED_BASE = 88965                # SPSS forms: 8 + form number
TITLE = 'تقرير إشعار فسح بضاعة'   # XML P_MODULE_NAME

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS8965_PORT_CONTRACTORS', lov_apx.call('LOV_PORT_CONTRACTORS', P_PORT_ITEM='P8965_PORT'),
     [('D', 'رمز الشركة', 'VARCHAR2'), ('PORT_CNTRCTR_ANAME', 'اسم الشركة', 'VARCHAR2'),
      ('PORT_CNTRCTR_ENAME', 'الاسم بالإنجليزي', 'VARCHAR2')],
     'CALLING_PARAMETERS.PORT_CNTRCTR_CD.KEY-LISTVAL / CNTRCTR_BUT (LOV form LOV_PORT_CONTRACTORS with P_CURR_PORT_CD = '
     ':PORT; :GLOBAL.PORT_CNTRCTR_ANAME = Additional Output - own LOV: bound to P8965_PORT)'),
    ('SPSS8965_DECLARATION_STATUSES', lov_apx.call('LOV_DECLARATION_STATUS_NAMES', P_DECLARATION_TYPE='1',
                                                   P_STATUS_CODES='3,7,15,17'), None,
     'CALLING_PARAMETERS.P_DCLTN_STA (PU DCLTN_STA: record group DCLN_STA of DCLTN_STATUS type 1, DCLTN_STA_CD IN '
     '(7,15,3,17) -> Select List)'),
]

REUSED_LOVS = ['LOV_SD_PORTS']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 8965
R_HERO, R_PARAMS = '8965:plug:HERO', '8965:plug:CALLING_PARAMETERS'
S = 'Source: SPSS8965.CALLING_PARAMETERS.'

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P8965_PORT', kind='NATIVE_SELECT_LIST', label='الجمرك', lov='LOV_SD_PORTS', lov_null='NO', span=4,
         comment=S + 'PORT (List Item, non-database; PU PORTS fills it from SD_PORTS = shared LOV LOV_SD_PORTS; value '
                     'P_CURR_PORT_CD, hidden outside head office - WHEN-NEW-FORM-INSTANCE; report parameter P_CURR_PORT_CD '
                     '= declarations.port_cd filter of the RDF)'),
    dict(name='P8965_START_DT', kind='NATIVE_TEXT_FIELD', label='خلال الفترة من', maxlen=10, span=3, hijri=True,
         comment=S + "START_DT (Datetime10 MI-MM-RRRR Hijri, optional in Forms; the RDF BETWEEN needs both dates - spec D3)"),
    dict(name='P8965_END_DT', kind='NATIVE_TEXT_FIELD', label='إلى', maxlen=10, span=3, hijri=True, newline=False,
         comment=S + "END_DT (Datetime10 MI-MM-RRRR Hijri, optional; no END_DT < START_DT check in Forms)"),
    dict(name='P8965_P_DCLTN_NBR', kind='NATIVE_TEXT_FIELD', label='رقم البيان', maxlen=10, span=3,
         comment=S + 'P_DCLTN_NBR (Number, non-database, optional; report parameter P_DCLTN_NBR)'),
    dict(name='P8965_DCLTN_TYPE', kind='NATIVE_SELECT_LIST', label='نوع البيان', span=3, default='1', lov_null='NO',
         newline=False, static='STATIC2:وارد;1,صادر;2',
         comment=S + 'DCLTN_TYPE (List Item, non-database, initial 1: 1 وارد / 2 صادر; the RDF handles 1 only - spec D4)'),
    dict(name='P8965_P_GRP_ID', kind='NATIVE_TEXT_FIELD', label='المجموعه', maxlen=10, span=3,
         comment=S + 'P_GRP_ID (Number, non-database, optional; WHEN-VALIDATE-ITEM fills GRP_NAME from DCLTN_GRPS of '
                     'P_CURR_PORT_CD -> FOS P_GRP_ID_VALIDATION)'),
    dict(name='P8965_GRP_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم المجموعه', newline=False, span=9,
         comment=S + 'GRP_NAME (Text 100, non-database, not enterable; set by P_GRP_ID.WHEN-VALIDATE-ITEM)'),
    dict(name='P8965_P_DCLTN_STA', kind='NATIVE_SELECT_LIST', label='حالة البيان', lov='SPSS8965_DECLARATION_STATUSES',
         span=4,
         comment=S + 'P_DCLTN_STA (List Item, non-database, optional; PU DCLTN_STA: DCLTN_STATUS type 1, status 3 / 7 / '
                     '15 / 17; empty = these four statuses in the RDF)'),
    dict(name='P8965_ACT_5_9', kind='NATIVE_SINGLE_CHECKBOX', default='0', span=12,
         label='(العمليه : إختيار الحاوية للفحص بالأشعة) - (النتيجه : تحال للفحص بالأشعة)',
         comment=S + 'ACT_5_9 (Check Box 1 / 0, initial 0; report parameter P_ACT_5_9: last action 5 / result 9)'),
    dict(name='P8965_ACT_0_0', kind='NATIVE_SINGLE_CHECKBOX', default='0', span=12,
         label='(العمليه : ادخال الحاوية) - (النتيجه : دخلت الحاوية للفحص)',
         comment=S + 'ACT_0_0 (Check Box 1 / 0, initial 0; report parameter P_ACT_0_0: last action 0 / result 0)'),
    dict(name='P8965_ACT_1_4', kind='NATIVE_SINGLE_CHECKBOX', default='0', span=12,
         label='(العمليه : فحص بالأشعة) - (النتيجه : لم يتم الفحص-تعاد للأشعة)',
         comment=S + 'ACT_1_4 (Check Box 1 / 0, initial 0; report parameter P_ACT_1_4: last action 1 / result 4; none '
                     'ticked = the three pairs)'),
    dict(name='P8965_PORT_CNTRCTR_CD', kind='NATIVE_POPUP_LOV', label='شركة المناولة', lov='SPSS8965_PORT_CONTRACTORS',
         maxlen=3, span=3, req=True, outputs='PORT_CNTRCTR_ANAME:P8965_PORT_CNTRCTR_ANAME',
         comment=S + 'PORT_CNTRCTR_CD (Char, non-database, Required; KEY-LISTVAL / CNTRCTR_BUT -> LOV form '
                     'LOV_PORT_CONTRACTORS = Popup LOV, name = Additional Output; WHEN-VALIDATE-ITEM check kept: '
                     'PORT_CNTRCTR_CD_VALIDATION; report parameter P_PORT_CNTRCTR_CD - spec D1 / D2)'),
    dict(name='P8965_PORT_CNTRCTR_ANAME', kind='NATIVE_DISPLAY_ONLY', label='اسم شركة المناولة', newline=False, span=9,
         comment=S + 'PORT_CNTRCTR_ANAME (Text 2000, non-database, not enabled; :GLOBAL.PORT_CNTRCTR_ANAME)'),
]
HERO_ITEMS = [
    dict(name='P8965_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS8965 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P8965_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8965.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P8965_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8965 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P8965_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8965.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P8965_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8965 :P_CURR_PORT_NAME (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P8965_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8965 REP.Run_Product (CHECK_VAL) - ardpdf link of SPSS8965_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8965_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8965_MODULE_ID, FORM_NAME => 'SPSS8965');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS8965.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P8965_REPORT_NO, P_PORT => :P8965_PORT, '
     'P_CURR_PORT_NAME => :P8965_P_CURR_PORT_NAME, P_MODULE_ID => :P8965_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8965_MODULE_ID, P_HERO_TITLE => :P8965_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items, result='TRUE'):
    return dict(action='NATIVE_CLEAR', items=','.join(items), result=result)

PRINT_ARGS = ('P_PORT => :P8965_PORT, P_START_DT => :P8965_START_DT, P_END_DT => :P8965_END_DT, '
              'P_DCLTN_NBR => :P8965_P_DCLTN_NBR, P_DCLTN_TYPE => :P8965_DCLTN_TYPE, P_GRP_ID => :P8965_P_GRP_ID, '
              'P_DCLTN_STA => :P8965_P_DCLTN_STA, P_ACT_5_9 => :P8965_ACT_5_9, P_ACT_0_0 => :P8965_ACT_0_0, '
              'P_ACT_1_4 => :P8965_ACT_1_4, P_PORT_CNTRCTR_CD => :P8965_PORT_CNTRCTR_CD, '
              'P_REPORT_NO => :P8965_REPORT_NO, P_HERO_TITLE => :P8965_HERO_TITLE, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
              'P_REPORT_URL => :P8965_REPORT_URL')
PRINT_SUBMIT = ['P8965_PORT', 'P8965_START_DT', 'P8965_END_DT', 'P8965_P_DCLTN_NBR', 'P8965_DCLTN_TYPE',
                'P8965_P_GRP_ID', 'P8965_P_DCLTN_STA', 'P8965_ACT_5_9', 'P8965_ACT_0_0', 'P8965_ACT_1_4',
                'P8965_PORT_CNTRCTR_CD', 'P8965_REPORT_NO', 'P8965_HERO_TITLE', 'P8965_REPORT_URL']
OPEN_URL = "var u = $v('P8965_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

GRP_CHECK = ('SPSS8965.P_GRP_ID_VALIDATION(P_GRP_ID => :P8965_P_GRP_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
             'P_GRP_NAME => :P8965_GRP_NAME);')
CNTRCTR_CHECK = ('FORMS_APX.CHECK_ERROR(SPSS8965.PORT_CNTRCTR_CD_VALIDATION('
                 'P_PORT_CNTRCTR_CD => :P8965_PORT_CNTRCTR_CD));')

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    # port items always rendered, hidden on page load outside head office (conditional_parent_items.py, user 2026-12-09)
    ('PORT HIDE', 'ready', None, ('SERVER', 'NOT SPSS8965.PORT_IS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='NATIVE_HIDE', items='P8965_PORT')],
     'WHEN-NEW-FORM-INSTANCE (PORT invisible when P_CURR_PORT_CD != 99)'),
    ('START_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8965_START_DT'), None, False,
     [DATE_CHECK('P8965_START_DT')],
     'CALLING_PARAMETERS.START_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('END_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8965_END_DT'), None, False,
     [DATE_CHECK('P8965_END_DT')],
     'CALLING_PARAMETERS.END_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('P_GRP_ID WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8965_P_GRP_ID'), None, False,
     [FOS(GRP_CHECK, ['P8965_P_GRP_ID', 'P8965_GRP_NAME'], ['P8965_GRP_NAME'])],
     'CALLING_PARAMETERS.P_GRP_ID.WHEN-VALIDATE-ITEM (GRP_NAME from DCLTN_GRPS of P_CURR_PORT_CD; not found / empty: '
     'Forms keeps the old name - spec D6)'),
    ('PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8965_PORT_CNTRCTR_CD'), ('NOT_NULL', None), False,
     [FOS(CNTRCTR_CHECK, ['P8965_PORT_CNTRCTR_CD'])],
     'CALLING_PARAMETERS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV, check only: '
     'PORT_CONTRACTORS joined with DCLTN_CONTRACTOR_GRP, else رقم شركة المناولة غير صحيح)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P8965_REPORT_URL']),
      FOS('SPSS8965.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P8965_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F5 -> PU CHECK_VAL (KEY-PRINT / KEY-F4 PU PRINT_CHECK_VAL: the same + P_PORT_CNTRCTR_CD, DESTYPE PRINTER - '
     'spec D1) -> report '
     'SPSS8965_ARD (page 0 button REPORT_PRINT triggers the custom event; standard 13-b)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8965/f345_spss8965.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8965.py, step 04) from
--               analysis/SPSS8965/SPSS8965_apex_page_spec.md, %s, form SPSS8965 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P8965_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS8965_ARD). One-line calls
--               into package SPSS8965 (version 001), FORMS_APX and LOV_APX (version 058).
-- Contents    : component export INTO application 203530: page 8965 (report parameters)%s.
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
        ('p_page_comment', src('SPSS8965.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS8965.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8965.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير الفحص بالأشعة</div><div class="cg-hero-t">&P8965_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P8965_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P8965_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8965.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8965.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('8965:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS8965 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_08965', '\n'.join(P_))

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
    # GRP_NAME is set by the FOS of P_GRP_ID (Items to Return): readonly Text Field, never Display Only (memory rule)
    text = page_popup_lov.ITEM.sub(
        lambda m: m.group(1) + (readonly_text._convert(m.group(2)) if "p_name=>'P8965_GRP_NAME'" in m.group(2)
                                else m.group(2)) + m.group(3), text)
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
