# -*- coding: utf-8 -*-
"""
gen_apex_spss6050.py - step 04: APEX 21.2 component export of SPSS6050 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard.

Form SPSS6050 (open / delivered BLs unloaded more than 60 days ago): control block SD_PORTS (port of the user + CHOICE),
block VSSL_BLS (query only, CHECK_BL tick) and the function CD10_BLS_REV (ticked BLs of one manifest -> SPSS6100).
Layout: page 6050 = hero + Static region SD_PORTS + editable Interactive Grid VSSL_BLS (CHECK_BL only, collection
SPSS6050_SELECTED_BLS). No master record: no P0_PAGE_PK, no search page. Data part new, writers cloned from
scripts/gen_apex_spss6300.py, editable grid as scripts/gen_apex_spss6100.py (shared code in scripts/gen_common/).

Design: analysis/SPSS6050/SPSS6050_apex_page_spec.md.
Writes apex/SPSS6050/f345_spss6050.sql (imported only through apex/f203530_full.sql) and work/SPSS6050/step04/uncertain.json
Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss6050.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS6050'
PG = 6050
PI = 'P6050_'
SHARED_BASE = 86050                # SPSS forms: 8 + form number
TITLE = 'بيانات بوالص المفتحات والمتروكات بالميناء البحري'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

import os, re, sys, json, glob

LOVS = []   # no new shared LOV (CGFK$VSSL_BLS_MFST_NBR is an enter-query LOV: grid search, spec D5)

REUSED_LOVS = ['LOV_YES_NO']

MESSAGES = []  # the page writes nothing to a table (CHECK_BL lives in a collection)

# ----------------------------------------------------------------------------- page 6050
R_PORT, R_BLS = '6050:plug:SD_PORTS', '6050:plug:VSSL_BLS'

CHOICE_LOV = ('STATIC2:مفتحة غير مربوطة على اذن تسليم;1,مفتحة مربوطة بإذن تسليم;2,'
              'مفتحة مربوطة ببيان جمركي;3')

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
PORT_ITEMS = [
    (R_PORT, 'PORT_CD', None, 'NATIVE_DISPLAY_ONLY', 'رمز الجمرك', None, True, 2,
     dict(send=True, src='SD_PORTS.PORT_CD (query only, block WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD)')),
    (R_PORT, 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 4,
     dict(src='SD_PORTS.PORT_NAME (query only, Enabled = false)')),
    (R_PORT, 'CHOICE', None, 'NATIVE_SELECT_LIST', 'نوع البوليصة', None, False, 4,
     dict(static=CHOICE_LOV, default='1', persistent=True,
          src='SD_PORTS.CHOICE (non-database list item, Initial Value 1; KEY-NEXT-ITEM EXECUTE_QUERY of VSSL_BLS)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_PORT, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_PORT, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of the function (none in PU EXEC_FUNS)'),
    (R_PORT, 'CALL_URL', None, None, 'N', None, 'URL of SPSS6100 (process EXECUTE-FUNCTION; branch CALL SPSS6100)'),
    (R_PORT, 'CALL_TARGET', None, None, 'N', None, 'how the function runs (SUBMIT)'),
    (R_PORT, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS6050.ADJ_FUNS)'),
    (R_PORT, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_PORT, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]

PERSISTENT_HIDDEN = set()

_IN_DO = ('(vb.port_cd, vb.mfst_type, vb.mfst_nbr, vb.mfst_dt, vb.bl_seq) IN (SELECT sdi.mfst_port_cd, sdi.mfst_type, '
          'sdi.mfst_nbr, sdi.mfst_dt, sdi.bl_seq FROM sea_dlvy_items sdi WHERE (sdi.port_cd, sdi.shpg_agnt_nbr, sdi.do_nbr, '
          'sdi.do_iss_dt) IN (SELECT sdo.port_cd, sdo.shpg_agnt_nbr, sdo.do_nbr, sdo.do_iss_dt FROM sea_dlvy_orders sdo '
          'WHERE sdo.dcltn_isn IS %s))')
BLS_SQL = '\n'.join([
    '-- block VSSL_BLS (query only, 12 rows): WHERE / PRE-QUERY DEFAULT_WHERE by SD_PORTS.CHOICE (BLs unloaded more than',
    '-- 60 Hijri days ago; 1 open, 2 delivered on a DO without declaration, 3 delivered on a DO with declaration, NULL',
    '-- open or delivered). No port filter: the Forms block has none (spec D2). POST-QUERY: DO_NBR (BL_STA_CD 4) and',
    '-- OWNER_NAME. CHECK_BL 1 = ticked (collection SPSS6050_SELECTED_BLS), 2 = not.',
    'SELECT ROWIDTOCHAR(vb.ROWID) AS row_id,',
    "       CASE WHEN EXISTS (SELECT 1 FROM apex_collections ac WHERE ac.collection_name = 'SPSS6050_SELECTED_BLS'",
    "                            AND ac.c001 = ROWIDTOCHAR(vb.ROWID)) THEN '1' ELSE '2' END AS check_bl,",
    '       vb.mfst_nbr, FORMS_APX.HIJRI_TEXT(vb.mfst_dt) AS mfst_dt, vb.bl_seq,',
    '       (SELECT MIN(bo.owner_name) FROM bl_owners bo WHERE bo.port_cd = vb.port_cd AND bo.mfst_type = vb.mfst_type',
    '           AND bo.mfst_nbr = vb.mfst_nbr AND bo.mfst_dt = vb.mfst_dt AND bo.owner_nbr = vb.owner_nbr) AS owner_name,',
    '       vb.bl_shpmt_gnrl_desc, vb.bl_tot_items,',
    '       CASE WHEN vb.bl_sta_cd = 4 THEN (SELECT MIN(sdi.do_nbr) FROM sea_dlvy_items sdi WHERE sdi.mfst_port_cd = vb.port_cd',
    '           AND sdi.mfst_type = vb.mfst_type AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt',
    '           AND sdi.bl_seq = vb.bl_seq) END AS do_nbr',
    '  FROM vssl_bls vb',
    ' WHERE HIJDATE_DB.HIJ_DATE_DIFF_IN_DAYS(vb.bl_unld_dt, HIJDATE_DB.CUR_HIJ_DATE) > 60',
    "   AND ((:P6050_CHOICE IS NULL AND vb.bl_sta_cd IN (1, 4))",
    "        OR (:P6050_CHOICE = '1' AND vb.bl_sta_cd = 1)",
    "        OR (:P6050_CHOICE = '2' AND vb.bl_sta_cd = 4 AND " + _IN_DO % 'NULL' + ')',
    "        OR (:P6050_CHOICE = '3' AND vb.bl_sta_cd = 4 AND " + _IN_DO % 'NOT NULL' + '))'])

S_ = 'Source: SPSS6050.VSSL_BLS.'
BLS_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (grid key)'),
    dict(name='CHECK_BL', kind='SELECT', data_type='VARCHAR2', heading='اختيار', lov='LOV_YES_NO', default='2',
         comment=S_ + 'CHECK_BL (non-database check box 1 / 0, Initial Value 0; WHEN-VALIDATE-ITEM -> collection '
                      'SPSS6050_SELECTED_BLS; values of LOV_YES_NO 1 yes, 2 no - spec D4)'),
    dict(name='MFST_NBR', kind='DISPLAY', data_type='NUMBER', heading='رقم المانفيست', comment=S_ + 'MFST_NBR (query only)'),
    dict(name='MFST_DT', kind='DISPLAY', data_type='VARCHAR2', heading='تاريخه', comment=S_ + 'MFST_DT (Hijri, query only)'),
    dict(name='BL_SEQ', kind='DISPLAY', data_type='NUMBER', heading='م. البوليصة', comment=S_ + 'BL_SEQ (query only)'),
    dict(name='OWNER_NAME', kind='DISPLAY', data_type='VARCHAR2', heading='اسم المالك',
         comment=S_ + 'OWNER_NAME (non-database, POST-QUERY from BL_OWNERS)'),
    dict(name='BL_SHPMT_GNRL_DESC', kind='DISPLAY', data_type='VARCHAR2', heading='وصف البضائع', comment=S_ + 'BL_SHPMT_GNRL_DESC'),
    dict(name='BL_TOT_ITEMS', kind='DISPLAY', data_type='NUMBER', heading='عدد الأصناف', comment=S_ + 'BL_TOT_ITEMS'),
    dict(name='DO_NBR', kind='DISPLAY', data_type='NUMBER', heading='اذن تسليم',
         comment=S_ + 'DO_NBR (non-database, POST-QUERY from SEA_DLVY_ITEMS when BL_STA_CD = 4)'),
]

BLS_SAVE = 'SPSS6050.VSSL_BLS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, CHECK_BL => :CHECK_BL);'

GRID = dict(key=R_BLS, block='VSSL_BLS', title='بوالص الشحن البحري', sql=BLS_SQL, cols=BLS_COLUMNS,
            ops='u', uid='605000000210', empty='لا توجد بوالص', save=BLS_SAVE, seq=20,
            src='SPSS6050.VSSL_BLS (base table VSSL_BLS, 12 rows, query only; CHECK_BL made entrable by '
                'WHEN-NEW-FORM-INSTANCE is the one editable column)')

EXECUTE_FUNCTION = ":REQUEST = 'EXECUTE_FUNCTION'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P6050_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P6050_MODULE_ID, FORM_NAME => 'SPSS6050');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS6050.WHEN_NEW_FORM_INSTANCE(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P6050_PORT_CD, '
     'P_PORT_NAME => :P6050_PORT_NAME);', None,
     'FORM.WHEN-NEW-FORM-INSTANCE / WHEN-WINDOW-ACTIVATED (SD_PORTS of P_CURR_PORT_CD, no BL ticked)', None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS', ':P6050_ADJ_FUNS := SPSS6050.ADJ_FUNS(P_CLASS_CD => :P_CLASS_CD);',
     None, 'PU ADJ_FUNS (allow-list of the side menu)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P6050_MODULE_ID, P_HERO_TITLE => :P6050_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 10, 'VSSL_BLS - Save Interactive Grid Data', 'IG:' + R_BLS, None,
     'block VSSL_BLS: CHECK_BL.WHEN-VALIDATE-ITEM (ticked BLs of one manifest)', None, None),
    ('AFTER_SUBMIT', 20, 'EXECUTE-FUNCTION',
     'SPSS6050.EXEC_FUNS(FUNCTION_CODE => :P6050_FUNCTION_CODE, P_CLASS_CD => :P_CLASS_CD, APP_ID => :APP_ID, '
     'P_CALL_URL => :P6050_CALL_URL);',
     EXECUTE_FUNCTION, 'PU EXEC_FUNS (CD10_BLS_REV: CALL_FORM SPSS6100 with the ticked BLs)', None, None),
]

VALIDATIONS = []
GRID_VALIDATIONS = []
COMPUTATIONS = []

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

I = lambda *names: [PI + n for n in names]

FUNCTIONS = ['CD10_BLS_REV']

FUN_ARGS = 'P_CLASS_CD => :P_CLASS_CD'

CONFIRM_JS = ("if ($v('P6050_CONFIRM_TEXT')) { apex.message.confirm($v('P6050_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("if ($v('P6050_CALL_TARGET') === 'SUBMIT') { apex.page.submit({request: 'EXECUTE_FUNCTION', showWait: true}); }")

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('CHOICE KEY-NEXT-ITEM', 'change', ('ITEM', 'P6050_CHOICE'), None, False,
     [dict(action='NATIVE_REFRESH', region=R_BLS)],
     'SD_PORTS.CHOICE.KEY-NEXT-ITEM (GO_BLOCK VSSL_BLS + EXECUTE_QUERY; PRE-QUERY by CHOICE)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P6050_FUNCTION_CODE := '%s';\nSPSS6050.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, "
          "P_CONFIRM_TEXT => :P6050_CONFIRM_TEXT);" % (code, code, FUN_ARGS),
          [], I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s)' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS6050.CALL_FUNCTION(FUNCTION_CODE => :P6050_FUNCTION_CODE, %s, P_CALL_TARGET => :P6050_CALL_TARGET);' % FUN_ARGS,
          I('FUNCTION_CODE'), I('CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: submit (the grid saves CHECK_BL, EXEC_FUNS opens SPSS6100)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS6050/f345_spss6050.sql
-- Generated by: Claude Code (scripts/gen_apex_spss6050.py, step 04) from
--               analysis/SPSS6050/SPSS6050_apex_page_spec.md, %s, form SPSS6050 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: fetch-only native Form region on
--               VSSL_MFSTS (key ROWID) + read-only Interactive Grid MFST_BLS (BL counts per status), side-menu
--               functions (custom events, EXECUTE_FUNCTION), one-line calls into package SPSS6050 (version 001),
--               FORMS_APX and LOV_APX (030, unchanged).
-- Contents    : component export INTO application 203530: LOVs %s,
--               pages 6300 (main), 630001 (search = LOV_VSSL_MFSTS).
--               Reuses the page group SPSS (SPSS1100) and the LOVs %s.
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

def items(P_, rows, seq, form_region):
    for region, name, col, kind, label, dt, newline, span, x in rows:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        P_.append(page_item(PG, region, seq, it, form_region=form_region))
    return seq

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS6050.fmb (canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS6050.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-file-text-o" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">البوالص</div><div class="cg-hero-t">&P6050_HERO_TITLE.</div>'
            '<div class="cg-hero-d">البوالص المفتحة والمسلمة التي مضى على تفريغها أكثر من 60 يوماً</div></div></div></div>')
    nid('6050:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('6050:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('SD_PORTS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS6050.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(static_region(R_PORT, 'الجمرك', 'SD_PORTS', 10, None,
                    'SPSS6050.SD_PORTS (control block, 1 row, query only by P_CURR_PORT_CD; CHOICE the BL kind) / spec 3'))
    g = GRID
    nid(g['key'], 1)
    A(call('create_page_plug', [
        ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_ajax_items_to_submit', q('P6050_CHOICE')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_comment', src(g['src'] + ' / spec 3'))]))
    P_.extend(grid_row_columns(g['key']))
    for i, c in enumerate(g['cols']):
        A(grid_column(g['key'], c, (i + 3) * 10))
    P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                            [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], 12))
    UNCERTAIN.add('editable IG VSSL_BLS with the non-database column CHECK_BL (Query Only by query_only.py): the '
                  'PL/SQL code of NATIVE_IG_DML still binds :CHECK_BL - check at import (as SPSS6100 INCLUDE_FLAG)')
    nid('6050:branch:CALL', 3)
    A(call('create_page_branch', [
        ('p_id', ref('6050:branch:CALL')), ('p_branch_name', q('SPSS6050 - CD10_BLS_REV opens SPSS6100')),
        ('p_branch_action', q('&P6050_CALL_URL.')), ('p_branch_point', q('AFTER_PROCESSING')),
        ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '10'),
        ('p_branch_condition_type', q('ITEM_IS_NOT_NULL')), ('p_branch_condition', q('P6050_CALL_URL')),
        ('p_branch_comment', src('PU EXEC_FUNS CALL_FORM SPSS6100 (DO_REPLACE) / spec 12'))]))
    UNCERTAIN.add('page branch REDIRECT_URL &P6050_CALL_URL. with condition ITEM_IS_NOT_NULL')
    nid('6050:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('6050:branch:STAY')), ('p_branch_name', q('SPSS6050 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:6050:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the BL list / spec 12'))]))
    items(P_, PORT_ITEMS, 0, False)
    seq = 1000
    for region, name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it))
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '6050:proc:%s:%s' % (point, name)
        if code.startswith('IG:'):
            A(process(key, seq_, point, name, None, cond_, 'SPSS6050 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS6050 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_06050', '\n'.join(P_))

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
    text = page_popup_lov.fix(text)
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS6050', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS6050', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
