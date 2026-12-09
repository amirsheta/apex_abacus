# -*- coding: utf-8 -*-
"""
gen_apex_spss7507.py - step 04: APEX 21.2 component export of SPSS7507 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS7507 (manual inspection reasons of a container, opened by SPSS7504 PU OPEN_MANUAL_INSP_REASONS / _EXP with
CALL_FORM no_hide, P_PRIVILIGE_FLAG 1 = entry, 2 = query): control block CNTNR_INFO (container mark, declaration
number / date from the caller) + multi-record block CNTNR_INSPECT_RSNS (10 rows) of the container and declaration.
Page 7507 = modal dialog: header region CNTNR_INFO + editable Interactive Grid CNTNR_INSPECT_RSNS (row save
SPSS7507.CNTNR_INSPECT_RSNS_SAVE_ROW). Key = URL-safe ROWID of VSSL_CNTNRS in P7507_P_CNTNR_ROW_ID (never P0_PAGE_PK).
No search page. Cloned from scripts/gen_apex_spss7506.py (+ grid of gen_apex_spss6520.py) on scripts/gen_common/.

Design: analysis/SPSS7507/SPSS7507_apex_page_spec.md. Usage: python3 -I scripts/gen_apex_spss7507.py
"""


import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS7507'
PG = 7507
PI = 'P7507_'
SHARED_BASE = 87507                # SPSS forms: 8 + form number
TITLE = 'شاشة إدخال أسباب الفحص اليدوي'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('MANUAL_INSPECTION_REASONS', lov_apx.call('MANUAL_INSPECTION_REASONS'),
     [('D', 'رمز السبب', 'NUMBER'), ('RESON_DESC', 'وصف السبب', 'VARCHAR2')],
     'CNTNR_INSPECT_RSNS.RESON_CD.KEY-LISTVAL / REASON_LOV_BTN -> LOV form LOV_MANUAL_INSP_RSN (STATUS 1; '
     ':GLOBAL.REASON_DESC = Additional Output)'),
    ('MANUAL_INSPECTION_SUB_REASONS', lov_apx.call('MANUAL_INSPECTION_SUB_REASONS', P_REASON_ITEM='RESON_CD'),
     [('D', 'السبب الفرعي', 'NUMBER'), ('RESON_DESC', 'وصف السبب', 'VARCHAR2')],
     'CNTNR_INSPECT_RSNS.SUB_RESON_LOV_BTN -> LOV form LOV_MANUAL_SUB_RSN (P_RESON_CD = the row reason, STATUS 1; '
     ':GLOBAL.SUB_RESON_DESC = Additional Output)'),
]
REUSED_LOVS = []
MESSAGES = []   # CGTE$CHECK_CONSTRAINT_VIO lists no constraint of CNTNR_INSPECT_RSNS

R_INFO, R_GRID = '7507:plug:CNTNR_INFO', '7507:plug:CNTNR_INSPECT_RSNS'
HAS_CNTNR = ':P7507_CNTNR_ROW_ID IS NOT NULL'
EDITABLE = "NVL(:P7507_P_PRIVILIGE_FLAG, '0') = '1'"
READ_ONLY = "NVL(:P7507_P_PRIVILIGE_FLAG, '0') <> '1'"

ITEMS = [   # region, name, type, label, newline, span, source
    (R_INFO, 'CNTNR_MRK', 'رمز الحاوية', True, 4, 'CNTNR_INFO.CNTNR_MRK (:PARAMETER.P_CNTNR_MRK; read from VSSL_CNTNRS - spec D1)'),
    (R_INFO, 'DCLTN_NBR', 'رقم البيان', False, 4, 'CNTNR_INFO.DCLTN_NBR (:PARAMETER.P_DCLTN_NBR; read from DECLARATIONS - spec D1)'),
    (R_INFO, 'DCLTN_DT', 'تاريخ البيان', False, 4, 'CNTNR_INFO.DCLTN_DT (:PARAMETER.P_DCLTN_DT, Hijri text; read from DECLARATIONS - spec D1)'),
]

HIDDEN = [   # region, name, value protected, persistent, source
    (R_INFO, 'P_CNTNR_ROW_ID', 'N', False, 'caller: URL-safe ROWID of VSSL_CNTNRS instead of P_PORT_CD / P_MFST_TYPE / '
     'P_MFST_NBR / P_MFST_DT / P_CNTNR_SEQ / P_CNTNR_MRK - spec D1'),
    (R_INFO, 'P_DCLTN_PORT_CD', 'Y', True, 'caller :PARAMETER.P_DCLTN_PORT_CD (block WHERE, PRE-INSERT, PRE-DELETE; Per Session: '
     'the grid and the save read it after the redirect)'),
    (R_INFO, 'P_DCLTN_ISN', 'Y', True, 'caller :PARAMETER.P_DCLTN_ISN (block WHERE, PRE-INSERT, PRE-DELETE; Per Session)'),
    (R_INFO, 'P_PRIVILIGE_FLAG', 'Y', True, 'caller :PARAMETER.P_PRIVILIGE_FLAG (1 = entry, else query only; Per Session)'),
    (R_INFO, 'CNTNR_ROW_ID', 'Y', True, 'ROWID of VSSL_CNTNRS set by PARAMETERS ENTRY (Per Session: the grid query and the save '
     'read it after the redirect)'),
    (R_INFO, 'MODULE_ID', 'Y', False, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_INFO, 'HERO_TITLE', 'Y', False, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]

GRID_SQL = '\n'.join([
    '-- block CNTNR_INSPECT_RSNS of the container (VSSL_CNTNRS ROWID P7507_CNTNR_ROW_ID) and of the declaration or none;',
    '-- POST-QUERY descriptions = scalar subqueries. No ORDER BY (Forms ORDER BY RESON_CD = grid column sorting).',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.reson_cd,',
    '       (SELECT r.reson_desc FROM manual_inspct_resons r WHERE r.reson_cd = x.reson_cd) AS reason_desc,',
    '       x.sub_reson_cd,',
    '       (SELECT s.reson_desc FROM manual_insp_sub_rsns s',
    '         WHERE s.reson_cd = x.reson_cd AND s.sub_reson_cd = x.sub_reson_cd) AS sub_reson_desc,',
    '       x.reson_rmrks, x.auto_inserted',
    '  FROM cntnr_inspect_rsns x, vssl_cntnrs vc',
    ' WHERE vc.ROWID = CHARTOROWID(:P7507_CNTNR_ROW_ID)',
    '   AND x.port_cd = vc.port_cd AND x.mfst_type = vc.mfst_type AND x.mfst_nbr = vc.mfst_nbr',
    '   AND x.mfst_dt = vc.mfst_dt AND x.cntnr_seq = vc.cntnr_seq',
    '   AND (x.dcltn_isn = :P7507_P_DCLTN_ISN OR x.dcltn_isn IS NULL)',
    '   AND (x.dcltn_port_cd = :P7507_P_DCLTN_PORT_CD OR x.dcltn_port_cd IS NULL)'])

S_ = 'Source: SPSS7507.CNTNR_INSPECT_RSNS.'
GRID_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (grid key)'),
    dict(name='RESON_CD', kind='POPUP', data_type='NUMBER', heading='رمز السبب', maxlen=3,
         lov='MANUAL_INSPECTION_REASONS', outputs='RESON_DESC:REASON_DESC', read_only=READ_ONLY,
         comment=S_ + 'RESON_CD (KEY-LISTVAL / REASON_LOV_BTN LOV form LOV_MANUAL_INSP_RSN = Popup LOV, :GLOBAL.REASON_DESC '
                      '= Additional Output; WHEN-VALIDATE-ITEM = grid validation; insert / update only with flag 1)'),
    dict(name='REASON_DESC', kind='OUTPUT', data_type='VARCHAR2', heading='وصف السبب', query_only=True,
         comment=S_ + 'REASON_DESC (non-database, MANUAL_INSPCT_RESONS.RESON_DESC; Additional Output of RESON_CD)'),
    dict(name='SUB_RESON_CD', kind='POPUP', data_type='NUMBER', heading='الفرعي', maxlen=3, cascade='RESON_CD',
         lov='MANUAL_INSPECTION_SUB_REASONS', outputs='RESON_DESC:SUB_RESON_DESC', read_only=READ_ONLY,
         comment=S_ + 'SUB_RESON_CD (not on the canvas; SUB_RESON_LOV_BTN LOV form LOV_MANUAL_SUB_RSN = Popup LOV cascading '
                      'on RESON_CD, :GLOBAL.SUB_RESON_DESC = Additional Output)'),
    dict(name='SUB_RESON_DESC', kind='OUTPUT', data_type='VARCHAR2', heading='السبب الفرعي', query_only=True,
         comment=S_ + 'SUB_RESON_DESC (non-database, MANUAL_INSP_SUB_RSNS.RESON_DESC; Additional Output of SUB_RESON_CD)'),
    dict(name='RESON_RMRKS', kind='TEXT', data_type='VARCHAR2', heading='الملاحظات', maxlen=80, read_only=READ_ONLY,
         comment=S_ + 'RESON_RMRKS (80 characters; insert / update only with flag 1)'),
    dict(name='AUTO_INSERTED', kind='HIDDEN', data_type='NUMBER', query_only=True,
         comment=S_ + 'AUTO_INSERTED (not on the canvas; 1 = added by PU CHK_DCLTN_EXPLAIN, PRE-DELETE check)'),
]

GRID_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')"
GRID_VALIDATIONS = [   # region, name, column, code, condition, source
    (R_GRID, 'CNTNR_INSPECT_RSNS RESON_CD VALIDATION', 'RESON_CD',
     'RETURN SPSS7507.RESON_CD_VALIDATION(RESON_CD => :RESON_CD);', GRID_ROW,
     'CNTNR_INSPECT_RSNS.RESON_CD.WHEN-VALIDATE-ITEM'),
    (R_GRID, 'CNTNR_INSPECT_RSNS RECORD VALIDATION', 'SUB_RESON_CD',
     'RETURN SPSS7507.RECORD_VALIDATION(RESON_CD => :RESON_CD, SUB_RESON_CD => :SUB_RESON_CD, RESON_RMRKS => :RESON_RMRKS);',
     GRID_ROW, 'CNTNR_INSPECT_RSNS.WHEN-VALIDATE-RECORD + PU CHK_PRE_COMMIT'),
]

GRID_SAVE = ('SPSS7507.CNTNR_INSPECT_RSNS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
             'P_CNTNR_ROW_ID => :P7507_CNTNR_ROW_ID, P_DCLTN_PORT_CD => :P7507_P_DCLTN_PORT_CD, '
             'P_DCLTN_ISN => :P7507_P_DCLTN_ISN, P_PRIVILIGE_FLAG => :P7507_P_PRIVILIGE_FLAG, '
             'P_CURR_PORT_CD => :P_CURR_PORT_CD, RESON_CD => :RESON_CD, SUB_RESON_CD => :SUB_RESON_CD, '
             'RESON_RMRKS => :RESON_RMRKS);')

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 10, 'PARAMETERS ENTRY',
     ':P7507_CNTNR_ROW_ID := SPSS7507.PARAMETERS_ENTRY(P_CNTNR_ROW_ID => :P7507_P_CNTNR_ROW_ID, '
     'P_DCLTN_PORT_CD => :P7507_P_DCLTN_PORT_CD, P_DCLTN_ISN => :P7507_P_DCLTN_ISN, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     ':P7507_P_CNTNR_ROW_ID IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE (PU CHK_DCLTN_EXPLAIN + EXECUTE_QUERY; only when the caller sent the container: the '
     'redirect after SAVE keeps the Per Session P7507_CNTNR_ROW_ID) - spec D1'),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P7507_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P7507_MODULE_ID, FORM_NAME => 'SPSS7507');", None,
     'f345 module id of the Page Functions list'),
    ('BEFORE_HEADER', 30, 'CNTNR_INFO',
     'SPSS7507.CONTAINER_INFO(P_CNTNR_ROW_ID => :P7507_CNTNR_ROW_ID, P_DCLTN_PORT_CD => :P7507_P_DCLTN_PORT_CD, '
     'P_DCLTN_ISN => :P7507_P_DCLTN_ISN, P_CNTNR_MRK => :P7507_CNTNR_MRK, P_DCLTN_NBR => :P7507_DCLTN_NBR, '
     'P_DCLTN_DT => :P7507_DCLTN_DT);', HAS_CNTNR,
     'FORM.WHEN-NEW-FORM-INSTANCE (:CNTNR_INFO.* := caller parameters) - spec D1'),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P7507_MODULE_ID, P_HERO_TITLE => :P7507_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)'),
]

VALIDATIONS = []
COMPUTATIONS = []
FUNCTIONS = []   # PU EXEC_FUNS / ADJ_FUNS are NULL
DAS = []         # LOV buttons = Popup LOV columns; KEY-LISTVAL guards only

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS7507/f345_spss7507.sql
-- Generated by: Claude Code (scripts/gen_apex_spss7507.py, step 04) from
--               analysis/SPSS7507/SPSS7507_apex_page_spec.md, %s, form SPSS7507 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: modal dialog, header region CNTNR_INFO
--               (container from P7507_P_CNTNR_ROW_ID) + editable Interactive Grid CNTNR_INSPECT_RSNS (PL/SQL row save),
--               no search page, no side-menu function, one-line calls into package SPSS7507 (version 001),
--               LOV_APX (034) and FORMS_APX.
-- Contents    : component export INTO application 203530: page 7507 (modal dialog), LOVs %s,
--               no Text Message. Reuses the page group SPSS (SPSS1100)%s.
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
        ('p_page_mode', q('MODAL')), ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('750')),
        ('p_dialog_width', q('1200')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS7507.fmb (canvas CG$PAGE_1; CALL_FORM no_hide from SPSS7504 -> modal dialog) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS7507.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-list-ul" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الفحص اليدوي</div><div class="cg-hero-t">&P7507_HERO_TITLE.</div>'
            '<div class="cg-hero-d">أسباب الفحص اليدوي للحاوية في البيان</div></div></div></div>')
    nid('7507:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7507:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('CNTNR_INFO_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS7507.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(static_region(R_INFO, 'بيانات الحاوية', 'CNTNR_INFO', 10, None,
                    'SPSS7507.CNTNR_INFO (control block, caller parameters) / spec 3'))
    nid(R_GRID, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_GRID)), ('p_plug_name', q('أسباب الفحص اليدوي')), ('p_region_name', q('CNTNR_INSPECT_RSNS')),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', '20'),
        ('p_query_type', q('SQL')), ('p_plug_source', lit(GRID_SQL)), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P7507_CNTNR_ROW_ID')),
        ('p_plug_comment', src('SPSS7507.CNTNR_INSPECT_RSNS (base table CNTNR_INSPECT_RSNS, 10 rows, insert / update / '
                               'delete with P_PRIVILIGE_FLAG 1, else query only) / spec 3'))]))
    P_.extend(grid_row_columns(R_GRID))
    for i, c in enumerate(GRID_COLUMNS):
        A(grid_column(R_GRID, c, (i + 3) * 10))
    P_.extend(editable_grid(R_GRID, '750700000210', 'i:u:d', [c['name'] for c in GRID_COLUMNS],
                            [c['name'] for c in GRID_COLUMNS if c['kind'] == 'HIDDEN'], 'لا توجد أسباب فحص يدوي لهذه الحاوية', 10))
    A(button(PG, '7507:btn:SAVE', R_INFO, 10, 'SAVE', 'حفظ', 'fa-save', 'cg-b-save', 'SUBMIT',
             'SPSS7507 TOOLBAR.SAVE (enabled only with P_PRIVILIGE_FLAG 1) / spec 3', condition=EDITABLE + ' AND ' + HAS_CNTNR))
    nid('7507:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('7507:branch:STAY')), ('p_branch_name', q('SPSS7507 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:7507:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the reasons after COMMIT (P7507_CNTNR_ROW_ID Per Session) / spec 8'))]))
    seq = 0
    for region, name, label, newline, span, s in ITEMS:
        seq += 10
        A(page_item(PG, region, seq, dict(name=PI + name, kind='NATIVE_DISPLAY_ONLY', label=label, newline=newline,
                                          span=span, comment='Source: %s.%s' % (FORM, s))))
    seq = 1000
    for region, name, vp, persistent, s in HIDDEN:
        seq += 10
        A(page_item(PG, region, seq, dict(name=PI + name, kind='NATIVE_HIDDEN', value_protected=vp, persistent=persistent,
                                          protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))))
    for n, (rk, name, col, code, cond, s) in enumerate(GRID_VALIDATIONS, 1):
        key = '7507:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_tabular_form_region_id', ref(rk)), ('p_validation_name', q(name)),
            ('p_validation_sequence', str(100 + n * 10)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
            ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS7507.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)')
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('7507:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS7507 ' + s + ' / spec 8'))
    A(process('7507:proc:AFTER_SUBMIT:CNTNR_INSPECT_RSNS SAVE', 10, 'AFTER_SUBMIT', 'CNTNR_INSPECT_RSNS - Save Interactive Grid Data',
              None, ":REQUEST = 'SAVE' AND " + EDITABLE,
              'SPSS7507 block CNTNR_INSPECT_RSNS DML (PRE-INSERT / PRE-UPDATE / PRE-DELETE) / spec 8', ptype='NATIVE_IG_DML',
              region=R_GRID, extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID_SAVE)),
                                    ('p_attribute_05', q('Y')), ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))],
              success=None))
    UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 (as SPSS1600 / IMPR1140)')
    A(hide_toolbar(PG, 20))
    return block('application/pages/page_07507', '\n'.join(P_))

def gen():
    out = [header()]
    W = out.append
    out.extend(shared_components())
    W(main_page())
    W('''prompt --application/end_environment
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
    print('uncertain parameters (import_notes.md):')
    for u in sorted(UNCERTAIN):
        print('  -', u)
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS7507', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS7507', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
