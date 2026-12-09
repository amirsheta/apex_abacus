# -*- coding: utf-8 -*-
"""
gen_apex_spss7506.py - step 04: APEX 21.2 component export of SPSS7506 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS7506 (enlarged X-ray image, opened by SPSS7505 button SHOW_PIC 'تكبير الصورة' with CALL_FORM no_hide):
one query-only block XRAY_IMG_BLK on XRAY_CNTNR_INSPCTS fetched by the caller parameters (port / manifest / container);
POST-QUERY SHOW_IMAGE reads the file XRAY_IMAGE_PATH into the image item. No side-menu function (EXEC_FUNS / ADJ_FUNS
NULL). Page 7506 = modal dialog: query-only Form region XRAY_IMG_BLK (key ROWID, sent by the 7505 grid link in
P7506_XRAY_ROW_ID, never P0_PAGE_PK) + image region (Display Image item, BLOB returned by SQL). No search page.
Cloned from scripts/gen_apex_spss7503.py on scripts/gen_common/.

Design: analysis/SPSS7506/SPSS7506_apex_page_spec.md. Usage: python3 -I scripts/gen_apex_spss7506.py
"""


import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS7506'
PG = 7506
PI = 'P7506_'
SHARED_BASE = 87506                # SPSS forms: 8 + form number
TITLE = 'صورة الفحص بالأشعة'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = []
REUSED_LOVS = []
MESSAGES = []   # query-only block: no constraint message (ON-ERROR only insert / update / delete privileges)

R_X, R_IMG = '7506:plug:XRAY_IMG_BLK', '7506:plug:XRAY_IMAGE'

ITEMS = [   # region, name, column, type, label, data type, newline, span, extra
    (R_X, 'PORT_CD', 'PORT_CD', 'NATIVE_DISPLAY_ONLY', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(src='XRAY_IMG_BLK.PORT_CD (not on the canvas; shown read-only so the record is known)')),
    (R_X, 'MFST_NBR', 'MFST_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم المانفيست', 'NUMBER', False, 2,
     dict(src='XRAY_IMG_BLK.MFST_NBR (not on the canvas)')),
    (R_X, 'CNTNR_SEQ', 'CNTNR_SEQ', 'NATIVE_DISPLAY_ONLY', 'مسلسل الحاوية', 'NUMBER', False, 2,
     dict(src='XRAY_IMG_BLK.CNTNR_SEQ (not on the canvas)')),
    (R_X, 'XRAY_SCAN_ID', 'XRAY_SCAN_ID', 'NATIVE_DISPLAY_ONLY', 'رقم تعريف الصورة', 'VARCHAR2', False, 3,
     dict(src='XRAY_IMG_BLK.XRAY_SCAN_ID (canvas CG$PAGE_1, query only)')),
    (R_X, 'XRAY_IMAGE_FILE_NAME', 'XRAY_IMAGE_FILE_NAME', 'NATIVE_DISPLAY_ONLY', 'اسم ملف الصورة', 'VARCHAR2', False, 3,
     dict(src='XRAY_IMG_BLK.XRAY_IMAGE_FILE_NAME (canvas CG$PAGE_1, query only)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_X, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'XRAY_CNTNR_INSPCTS ROWID (Form region primary key, from P7506_XRAY_ROW_ID)'),
    (R_X, 'XRAY_IMAGE_PATH', 'XRAY_IMAGE_PATH', 'VARCHAR2', 'Y', None, 'XRAY_IMG_BLK.XRAY_IMAGE_PATH (not on the canvas; READ_IMAGE_FILE source)'),
    (R_X, 'XRAY_ROW_ID', None, None, 'N', None, 'caller (SPSS7505 XRAY_IMG_BLK link): URL-safe ROWID of the image record '
     'instead of the parameters P_CURR_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT / P_CNTNR_SEQ - spec D2'),
    (R_X, 'IMAGE_MESSAGE', None, None, 'Y', None, "PU SHOW_IMAGE STR.DISPALERT('ملف الصورة غير موجود ' || XRAY_IMAGE_PATH)"),
    (R_X, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_X, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]
PERSISTENT_HIDDEN = {'ROW_ID'}   # Per Session: the Display Image request reads it after the page is shown

FORM_INIT = "'INIT'"
HAS_ROW = ':P7506_ROW_ID IS NOT NULL'

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'PARAMETERS ENTRY',
     ':P7506_ROW_ID := SPSS7506.PARAMETERS_ENTRY(P_XRAY_ROW_ID => :P7506_XRAY_ROW_ID);', ':P7506_XRAY_ROW_ID IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE (EXECUTE_QUERY only when the caller sent the record; the 7505 link clears the page cache, so P7506_ROW_ID is never stale) - spec D2', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P7506_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P7506_MODULE_ID, FORM_NAME => 'SPSS7506');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form XRAY_IMG_BLK', FORM_INIT, None, 'block XRAY_IMG_BLK fetch (query only)', None, R_X),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS7506.POST_QUERY(P_ROW_ID => :P7506_ROW_ID, P_XRAY_IMAGE_PATH => :P7506_XRAY_IMAGE_PATH, '
     'P_IMAGE_MESSAGE => :P7506_IMAGE_MESSAGE);', HAS_ROW,
     'XRAY_IMG_BLK.POST-QUERY (PU SHOW_IMAGE) - spec D1', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P7506_MODULE_ID, P_HERO_TITLE => :P7506_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
]

IMAGE_SQL = 'SELECT x.xray_image FROM xray_cntnr_inspcts x WHERE x.ROWID = CHARTOROWID(:P7506_ROW_ID)'

VALIDATIONS = []
COMPUTATIONS = []
FUNCTIONS = []   # PU EXEC_FUNS / ADJ_FUNS are NULL
DAS = []         # no item trigger with UI logic (KEY-LISTVAL guards only)

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS7506/f345_spss7506.sql
-- Generated by: Claude Code (scripts/gen_apex_spss7506.py, step 04) from
--               analysis/SPSS7506/SPSS7506_apex_page_spec.md, %s, form SPSS7506 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: modal dialog, query-only native Form region on
--               XRAY_CNTNR_INSPCTS (key ROWID from P7506_XRAY_ROW_ID) + image region (page Ajax callback),
--               no search page, no side-menu function, one-line calls into package SPSS7506 (version 001)
--               and FORMS_APX.
-- Contents    : component export INTO application 203530: page 7506 (modal dialog). No LOV%s,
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
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('900')),
        ('p_dialog_width', q('1400')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS7506.fmb (canvas CG$PAGE_1; CALL_FORM no_hide from SPSS7505 SHOW_PIC -> modal dialog) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS7506.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-image" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الفحص بالأشعة</div><div class="cg-hero-t">&P7506_HERO_TITLE.</div>'
            '<div class="cg-hero-d">عرض صورة الأشعة للحاوية بالحجم الكامل</div></div></div></div>')
    nid('7506:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7506:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('XRAY_IMG_BLK_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS7506.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region(R_X, 'بيانات صورة الأشعة', 'XRAY_IMG_BLK', 10, 'XRAY_CNTNR_INSPCTS', '',
                  'SPSS7506.XRAY_IMG_BLK (single record, base table XRAY_CNTNR_INSPCTS, query only; key mode ROWID) / spec 3'))
    nid(R_IMG, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_IMG)), ('p_plug_name', q('صـــــورة الأشعـــــة')), ('p_region_name', q('XRAY_IMAGE')),
        ('p_region_css_classes', q('cg-card')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_FORM')),
        ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(HAS_ROW + ' AND :P7506_IMAGE_MESSAGE IS NULL')),
        ('p_plug_display_when_cond2', q('PLSQL')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS7506.XRAY_IMG_BLK.XRAY_IMAGE (image item 8000 x 4200, READ_IMAGE_FILE) - spec D1'))]))
    nid('7506:plug:NO_IMAGE', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7506:plug:NO_IMAGE')), ('p_plug_name', q('رسالة الصورة')), ('p_region_name', q('XRAY_IMAGE_MESSAGE')),
        ('p_region_css_classes', q('cg-card')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_FORM')),
        ('p_plug_display_sequence', '30'), ('p_plug_source', q('<div class="cg-alert">&P7506_IMAGE_MESSAGE.</div>')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P7506_IMAGE_MESSAGE')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src("PU SHOW_IMAGE STR.DISPALERT('ملف الصورة غير موجود ' || V_XRAY_IMAGE_PATH) - spec D1"))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        A(page_item(PG, region, seq, it, form_region=True))
    seq = 1000
    for region, name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(col == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=bool(col)))
    img = page_item(PG, R_IMG, 10, dict(
        name=PI + 'XRAY_IMAGE', kind='NATIVE_DISPLAY_IMAGE', label='صـــــورة الأشعـــــة', newline=True, span=12,
        comment='Source: SPSS7506.XRAY_IMG_BLK.XRAY_IMAGE (image item, READ_IMAGE_FILE of XRAY_IMAGE_PATH) - spec D1'))
    img = img.replace(",p_item_comment=>", ",p_attribute_01=>'SQL'\n,p_attribute_04=>%s\n,p_item_comment=>" % q(IMAGE_SQL), 1)
    UNCERTAIN.add("NATIVE_DISPLAY_IMAGE p_attribute_01 SQL (BLOB column returned by SQL) / p_attribute_04 query (not in f345 / f202604)")
    A(img)
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '7506:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS7506 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS7506 ' + s + ' / spec 8', success=success))
    A(hide_toolbar(PG, 20))
    return block('application/pages/page_07506', '\n'.join(P_))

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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS7506', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS7506', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
