# -*- coding: utf-8 -*-
"""
gen_apex_spss8725.py - step 04: APEX 21.2 component export of SPSS8725 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard.

Form SPSS8725 (export container inquiry, query only, no functions): control block SEARCH_BLK (container mark) ->
VSSL_CNTNRS (WHERE MFST_DT = MAX(MFST_DT) of the mark AND MFST_TYPE = 2; PRE-QUERY CNTNR_MRK = :SEARCH_CNTNR) ->
VSSL_BL_ITEMS (relation CGFK$VBI_VC_FK). Not a report (no RDF), not a copy.
Layout: page 8725 = hero + static region SEARCH_BLK (button SEARCH) + read-only grid VSSL_CNTNRS + read-only grid
VSSL_BL_ITEMS filtered by the selected container (hidden ROWID item set by the selection-change DA). One detail block,
so no Region Display Selector. No search page, no LOV, LOV_APX unchanged (060).
Built on scripts/gen_common (clone of gen_apex_spss8725.py).

Design: this docstring + registry/SPSS8725_registry.sql (open decisions D1-D5 there). Usage: python3 -I scripts/gen_apex_spss8725.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS8725'
PG = 8725
PI = 'P8725_'
SHARED_BASE = 88725
TITLE = 'استعلام عن حاوية صادر'

gen_common.load(globals(), 'head')

LOVS = []
REUSED_LOVS = []
MESSAGES = []

R_HERO, R_SEARCH = '8725:plug:HERO', '8725:plug:SEARCH_BLK'
S = 'Source: SPSS8725.SEARCH_BLK.'

SEARCH_ITEMS = [
    dict(name='P8725_SEARCH_CNTNR', kind='NATIVE_TEXT_FIELD', label='رقم الحاوية', maxlen=200, span=4, req=True,
         comment=S + 'SEARCH_CNTNR (Required; VSSL_CNTNRS.PRE-QUERY CNTNR_MRK = :SEARCH_CNTNR; KEY-NEXT-ITEM executes '
                     'the query of VSSL_CNTNRS)'),
]
READONLY_ITEMS = []

HIDDEN = [('VC_ROW_ID', 'current record of VSSL_CNTNRS (ROWID of the selected row; master of VSSL_BL_ITEMS)')]
HERO_ITEMS = [dict(name=PI + n, kind='NATIVE_HIDDEN', value_protected='N', comment='Source: SPSS8725 ' + c)
              for n, c in HIDDEN] + [
    dict(name='P8725_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8725 :PARAMETER.P_MODULE_ID (f345)'),
    dict(name='P8725_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8725.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME)'),
]

# ----------------------------------------------------------------------------- grids
def H(expr, alias):
    return 'FORMS_APX.HIJRI_TEXT(%s) AS %s' % (expr, alias)

VC_SQL = '\n'.join([
    '-- block VSSL_CNTNRS (query only, 1 record in Forms). WHERE clause of the block: latest MFST_DT of the mark (any',
    '-- manifest type, as Forms, spec D2) AND MFST_TYPE = 2; PRE-QUERY CNTNR_MRK = :SEARCH_CNTNR (equality).',
    '-- POST-QUERY: ship name + departure date (VSSL_MFSTS / SHIPS), agent (SHPG_AGNTS), container type.',
    'SELECT ROWIDTOCHAR(vc.ROWID) AS row_id, vc.mfst_nbr,',
    '       ' + H('vc.mfst_dt', 'mfst_dt') + ',',
    '       (SELECT MAX(sh.vssl_arbc_name) FROM vssl_mfsts m, ships sh WHERE m.port_cd = vc.port_cd',
    '           AND m.mfst_nbr = vc.mfst_nbr AND m.mfst_type = vc.mfst_type AND m.mfst_dt = vc.mfst_dt',
    '           AND sh.ship_cd = m.ship_cd AND sh.port_cd = m.port_cd) AS vssl_arbc_name,',
    '       (SELECT t.cntnr_type FROM cntnr_types t WHERE t.cntnr_type_cd = vc.cntnr_type_cd) AS cntnr_type,',
    '       FORMS_APX.HIJRI_TEXT((SELECT MAX(m.dptr_dt) FROM vssl_mfsts m WHERE m.port_cd = vc.port_cd',
    '           AND m.mfst_nbr = vc.mfst_nbr AND m.mfst_type = vc.mfst_type AND m.mfst_dt = vc.mfst_dt)) AS dptr_dt,',
    '       (SELECT MAX(a.agnt_arbc_name) FROM shpg_agnts a WHERE a.shpg_agnt_nbr = vc.shpg_agnt_nbr) AS agnt_arbc_name,',
    '       vc.cntnr_mrk, vc.cntnr_seq',
    '  FROM vssl_cntnrs vc',
    ' WHERE :P8725_SEARCH_CNTNR IS NOT NULL',
    '   AND vc.cntnr_mrk = :P8725_SEARCH_CNTNR',
    '   AND vc.mfst_type = 2',
    '   AND vc.mfst_dt = (SELECT MAX(x.mfst_dt) FROM vssl_cntnrs x WHERE x.cntnr_mrk = :P8725_SEARCH_CNTNR)'])
VBI_SQL = '\n'.join([
    '-- block VSSL_BL_ITEMS (query only), relation CGFK$VBI_VC_FK on the selected container; POST-QUERY = BL number,',
    '-- goods description (30 chars), declaration of the BL (VSSL_BLS.DCLTN_ISN), its status and broker (29 chars).',
    'SELECT ROWIDTOCHAR(vbi.ROWID) AS row_id, vb.bl_nbr, SUBSTR(vb.bl_shpmt_gnrl_desc, 1, 30) AS bl_shpmt_gnrl_desc,',
    '       dc.dcltn_nbr,',
    '       ' + H('dc.dcltn_dt', 'dcltn__dt') + ',',
    '       (SELECT MAX(st.dcltn_sta_desc) FROM dcltn_status st WHERE st.dcltn_type_cd = dc.dcltn_type_cd',
    '           AND st.dcltn_sta_cd = dc.dcltn_sta_cd AND st.rec_status = 1) AS dcltn_status,',
    '       (SELECT MAX(SUBSTR(bm.brkr_name, 1, 29)) FROM brkr_mstr bm WHERE bm.lic_type = dc.lic_type',
    '           AND bm.lic_nbr = dc.lic_nbr) AS brkr_mstr',
    '  FROM vssl_cntnrs vc, vssl_bl_items vbi, vssl_bls vb, declarations dc',
    ' WHERE vc.ROWID = CHARTOROWID(:P8725_VC_ROW_ID)',
    '   AND vbi.port_cd = vc.port_cd AND vbi.mfst_nbr = vc.mfst_nbr AND vbi.mfst_type = vc.mfst_type',
    '   AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq',
    '   AND vb.port_cd (+) = vbi.port_cd AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vb.mfst_dt (+) = vbi.mfst_dt AND vb.bl_seq (+) = vbi.bl_seq',
    '   AND dc.port_cd (+) = vbi.port_cd AND dc.dcltn_isn (+) = vb.dcltn_isn'])

T, V, N = 'text', 'VARCHAR2', 'NUMBER'
def grid(block, title, n, sql_, items, cols, empty, parent):
    return dict(key='8725:plug:' + block, block=block, title=title, seq=n * 10, parent=parent, uid='87250000%02d10' % n,
                sql=sql_, items=items, empty=empty, cols=[('ROW_ID', None, V, 'pk')] + cols,
                src='SPSS8725.%s (query only, canvas CG$PAGE_1; POST-QUERY names = joins)' % block)
VC_GRID = grid('VSSL_CNTNRS', 'الحاوية', 2, VC_SQL, 'P8725_SEARCH_CNTNR', [
    ('MFST_NBR', 'رقم المانفيست', N, T), ('MFST_DT', 'تاريخه', V, T), ('VSSL_ARBC_NAME', 'اسـم الباخرة', V, T),
    ('CNTNR_TYPE', 'نوع الحاوية', V, T), ('DPTR_DT', 'تاريخ المغادرة', V, T), ('AGNT_ARBC_NAME', 'وكيل الشـــحن', V, T),
    ('CNTNR_MRK', None, V, 'hidden'), ('CNTNR_SEQ', None, N, 'hidden')], 'لا توجد حاوية صادر بهذا الرقم', None)
DETAIL_GRIDS = [
    grid('VSSL_BL_ITEMS', 'أصناف البوالص', 4, VBI_SQL, 'P8725_VC_ROW_ID', [
        ('BL_NBR', 'رقم البوليصة', V, T), ('BL_SHPMT_GNRL_DESC', 'وصف البضاعة بالبوليصة', V, T),
        ('DCLTN_NBR', 'رقم البيان', N, T), ('DCLTN__DT', 'تاريخ البيان', V, T), ('DCLTN_STATUS', 'حالة البيان', V, T),
        ('BRKR_MSTR', 'اسم المخلص', V, T)], 'لا توجد أصناف', None),
]
GRIDS = [VC_GRID] + DETAIL_GRIDS

PROCESSES = [
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- inquiry page: no record key', None,
     'f345 P0_PAGE_PK CHECK - query-only inquiry'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8725_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8725_MODULE_ID, FORM_NAME => 'SPSS8725');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8725_MODULE_ID, P_HERO_TITLE => :P8725_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def R(block):
    return dict(action='NATIVE_REFRESH', region='8725:plug:' + block)

SELECTED = "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'ROW_ID') : ''"
SEARCH_ACTIONS = [FOS('SPSS8725.SEARCH_CHECK(P_SEARCH_CNTNR => :P8725_SEARCH_CNTNR);', ['P8725_SEARCH_CNTNR']),
                  dict(action='NATIVE_CLEAR', items='P8725_VC_ROW_ID'), R('VSSL_CNTNRS')]

DAS = [
    ('SEARCH', 'click', ('BUTTON', '8725:btn:SEARCH'), None, False, SEARCH_ACTIONS,
     'KEY-EXEQRY / EXECUTE_QUERY of VSSL_CNTNRS with SEARCH_BLK.SEARCH_CNTNR'),
    ('SEARCH_CNTNR KEY-NEXT-ITEM', 'keyup', ('ITEM', 'P8725_SEARCH_CNTNR'),
     ('JAVASCRIPT_EXPRESSION', 'this.browserEvent.which === 13'), False, SEARCH_ACTIONS,
     'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM (GO_BLOCK VSSL_CNTNRS, EXECUTE_QUERY; :SEARCH_CNTNR := NULL dropped, D3)'),
    ('VSSL_CNTNRS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange',
     ('REGION', '8725:plug:VSSL_CNTNRS'), None, False,
     [dict(action='SET_VALUE', item='P8725_VC_ROW_ID', js=SELECTED), R('VSSL_BL_ITEMS')],
     'relation CGFK$VBI_VC_FK (VSSL_BL_ITEMS follows the current container)'),
]

gen_common.load(globals(), 'body')


def header():
    return """-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8725/f345_spss8725.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8725.py, step 04), %s, form SPSS8725 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2, application 203530 (SPSS)
-- Standard    : CLAUDE.md 4b / 4c / 4d: static region SEARCH_BLK + read-only grids VSSL_CNTNRS and VSSL_BL_ITEMS
--               (master-detail by the selected row); one-line calls into package SPSS8725 (version 001), FORMS_APX.
--               LOV_APX (060) unchanged. No search page, no LOV, no functions.
-- Placeholders: __WORKSPACE_ID__, __APP_ID__, __SCHEMA_NAME__, __ID_OFFSET__ (filled by scripts/build_full_app.py)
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
""" % (DATE, TITLE)

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS8725.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8725.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-search" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">استعلامات الحاويات</div><div class="cg-hero-t">&P8725_HERO_TITLE.</div>'
            '<div class="cg-hero-d">آخر مانفيست صادر للحاوية وأصناف البوالص المحملة عليها</div></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS8725.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_SEARCH, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_SEARCH)), ('p_plug_name', q('البحث')), ('p_region_name', q('SEARCH_BLK')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '10'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8725.SEARCH_BLK (control block, container mark) / spec 3'))]))
    A(button(PG, '8725:btn:SEARCH', R_SEARCH, 10, 'SEARCH_BLK_QUERY', 'بحث', 'fa-search', 'cg-b-search', 'DEFINED_BY_DA',
             'SPSS8725 KEY-EXEQRY / SEARCH_CNTNR KEY-NEXT-ITEM (execute the query of VC) / spec 3'))
    P_.extend(list_grid(PG, VC_GRID, None, None))
    for g in DETAIL_GRIDS:
        P_.extend(list_grid(PG, g, None, None))
    for i, it in enumerate(SEARCH_ITEMS, 1):
        A(page_item(PG, R_SEARCH, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq_, name, code, cond_, s in PROCESSES:
        A(process('8725:proc:%s:%s' % (point, name), seq_, point, name, code, cond_, 'SPSS8725 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_08725', '\n'.join(P_))

def lock(text):
    """CIC_OLB Case Upper on the container mark"""
    def f(m):
        b = m.group(0)
        nm = re.search(r"p_name=>'([A-Z0-9_]+)'", b).group(1)
        if nm == 'P8725_SEARCH_CNTNR' and "p_attribute_03=>'UPPER'" not in b:
            b = b.replace(",p_attribute_02=>'N'", ",p_attribute_02=>'N'\n,p_attribute_03=>'UPPER'", 1)
        return b
    return re.sub(r'wwv_flow_api\.create_page_item\(.*?\n\);', f, text, flags=re.S)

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
    text = lock('\n'.join(out))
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
    os.makedirs(os.path.join(ROOT, 'work', FORM, 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', FORM, 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
