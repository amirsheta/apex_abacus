# -*- coding: utf-8 -*-
"""
gen_apex_spss8730.py - step 04: APEX 21.2 component export of SPSS8730 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard.

Form SPSS8730 (declaration inquiry: delivery orders and items of a declaration, query only, no functions): block DCLTN
(DECLARATIONS, insert/query, used only by query-by-example on PORT_CD4 / DCLTN_ISN2 / DCLTN_TYPE_CD / DCLTN_NBR /
DCLTN_DT; ORDER BY DCLTN_DT DESC) -> SDO (SEA_DLVY_ORDERS, relation CGFK$SDO_DCLTN_FK) -> SEA_DLVY_ITEMS (relation
CGFK$SDI_SDO_FK); block DCLTN_ITEMS (no relation in Forms, spec D1). Not a report (no RDF / REP.Run_Product), not a copy
of another form (closest: SPSS8720, whose SEA_DLVY_ITEMS / DCLTN_ITEMS blocks start from a container instead).
Layout: page 8730 = hero + static region DCLTN_SEARCH (key items of DCLTN, button SEARCH) + read-only grid DCLTN +
Region Display Selector (Show All) with the read-only grids DCLTN_ITEMS / SDO / SEA_DLVY_ITEMS, each filtered by the
selected row of its master (hidden ROWID items set by the selection-change DAs). No search page, no functions
(EXEC_FUNS / ADJ_FUNS NULL). LOV_APX unchanged (060); reused LOVs LOV_SD_PORTS (PORTS_LOV form), LOV_DCLTN_TYPE.
Built on scripts/gen_common (clone of gen_apex_spss8720.py).

Design: this docstring + registry/SPSS8730_registry.sql (open decisions D1-D8 there). Usage: python3 -I scripts/gen_apex_spss8730.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS8730'
PG = 8730
PI = 'P8730_'
SHARED_BASE = 88730
TITLE = 'استعلام عن أذونات تسليم البيان'

gen_common.load(globals(), 'head')

LOVS = []
REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_DCLTN_TYPE']   # SPSS7502 / SPSS8193 exports
MESSAGES = []

R_HERO, R_SEARCH, R_RDS = '8730:plug:HERO', '8730:plug:SEARCH_BLK', '8730:plug:DCLTN_DETAILS'
S = 'Source: SPSS8730.DCLTN.'
DATE_SRC = (' (Hijri date, OLB CGSO$HDATE_ARB; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE -> FORMS_APX.HIJRI_DATE_ERROR; '
            'KEY-LISTVAL / KEY-F4 calendar -> Hijri picker hijri-date-default)')

SEARCH_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P8730_PORT_CD4', kind='NATIVE_POPUP_LOV', label='رمز الجمرك', lov='LOV_SD_PORTS', maxlen=4, span=3,
         req=True, manual=True, outputs='PORT_NAME:P8730_L_SDP_PORT_NAME',
         comment=S + 'PORT_CD4 (Required; WHEN-CREATE-RECORD := P_CURR_PORT_CD; KEY-LISTVAL / button PORT_CD42 -> '
                     'PORTS_LOV form = Popup LOV LOV_SD_PORTS, name = Additional Output; WHEN-VALIDATE-ITEM = DA)'),
    dict(name='P8730_L_SDP_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الجمرك', newline=False, span=5,
         comment=S + 'L_SDP_PORT_NAME (non-database, SD_PORTS.PORT_NAME)'),
    dict(name='P8730_DCLTN_ISN2', kind='NATIVE_NUMBER_FIELD', label='الرقم المبدئي', maxlen=11, span=3,
         comment=S + 'DCLTN_ISN2 (query criterion, equality)'),
    dict(name='P8730_DCLTN_TYPE_CD', kind='NATIVE_SELECT_LIST', label='نوع البيان', lov='LOV_DCLTN_TYPE', span=3,
         newline=False, comment=S + 'DCLTN_TYPE_CD (LOV CGFK$DCLTN_DCLTN_TYPE_CD on DCLTN_TYPES / button DCLTN_TYPE_CD2 '
                                    '-> Select List LOV_DCLTN_TYPE, spec D3)'),
    dict(name='P8730_DCLTN_NBR', kind='NATIVE_NUMBER_FIELD', label='رقم البيان', maxlen=11, span=3, newline=False,
         comment=S + 'DCLTN_NBR (query criterion, equality)'),
    dict(name='P8730_DCLTN_DT', kind='NATIVE_TEXT_FIELD', label='تاريخ البيان', maxlen=10, hijri=True, span=3,
         newline=False, comment=S + 'DCLTN_DT (query criterion)' + DATE_SRC),
]
READONLY_ITEMS = []

HIDDEN = [('QUERIED', 'execute query done (Forms starts in enter-query mode, CGBS2$.SET_QRY_ON_ENTRY; spec D2)'),
          ('DCLTN_ROW_ID', 'current record of DCLTN (ROWID of the selected row; master of SDO and DCLTN_ITEMS)'),
          ('SDO_ROW_ID', 'current record of SDO (ROWID; master of SEA_DLVY_ITEMS, relation CGFK$SDI_SDO_FK)')]
HERO_ITEMS = [dict(name=PI + n, kind='NATIVE_HIDDEN', value_protected='N', comment='Source: SPSS8730 ' + c)
              for n, c in HIDDEN] + [
    dict(name='P8730_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8730 :PARAMETER.P_MODULE_ID (f345)'),
    dict(name='P8730_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8730.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME)'),
]

# ----------------------------------------------------------------------------- grids
def H(expr, alias):
    return 'FORMS_APX.HIJRI_TEXT(%s) AS %s' % (expr, alias)

DCLTN_SQL = '\n'.join([
    '-- block DCLTN (DECLARATIONS, query by example on the key items; Forms ORDER BY DCLTN_DT DESC -> no ORDER BY in',
    '-- the grid, column sorting). POST-QUERY CGFK$QRY_DCLTN_DCLTN_STATUS_FK (type name, status) and',
    '-- CGFK$QRY_DCLTN_DCLTN_AGNT_IMPR (name of IMPORTERS by AGENT_NBR, shown beside DCLTN_IMPR_NBR as in Forms, D4).',
    'SELECT ROWIDTOCHAR(d.ROWID) AS row_id, d.port_cd AS port_cd4, d.dcltn_isn AS dcltn_isn2, d.dcltn_type_cd,',
    '       (SELECT MAX(t.type_name) FROM dcltn_types t WHERE t.type_id = d.dcltn_type_cd) AS l_dcltnt_type_name,',
    '       d.dcltn_nbr,',
    '       ' + H('d.dcltn_dt', 'dcltn_dt') + ',',
    '       d.dcltn_sta_cd,',
    '       (SELECT MAX(st.dcltn_sta_desc) FROM dcltn_status st WHERE st.dcltn_sta_cd = d.dcltn_sta_cd',
    '           AND st.dcltn_type_cd = d.dcltn_type_cd) AS l_dcltn_st_dcltn_sta_desc,',
    '       d.impr_nbr AS dcltn_impr_nbr,',
    '       (SELECT MAX(imp.arbc_impr_name) FROM importers imp WHERE imp.port_cd = d.port_cd',
    '           AND imp.impr_nbr = d.agent_nbr) AS l_imp_arbc_impr_name',
    '  FROM declarations d',
    " WHERE :P8730_QUERIED = 'Y'",
    '   AND d.port_cd = :P8730_PORT_CD4',
    '   AND (:P8730_DCLTN_ISN2 IS NULL OR d.dcltn_isn = :P8730_DCLTN_ISN2)',
    '   AND (:P8730_DCLTN_TYPE_CD IS NULL OR d.dcltn_type_cd = :P8730_DCLTN_TYPE_CD)',
    '   AND (:P8730_DCLTN_NBR IS NULL OR d.dcltn_nbr = :P8730_DCLTN_NBR)',
    '   AND (:P8730_DCLTN_DT IS NULL OR d.dcltn_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P8730_DCLTN_DT))'])
DI_SQL = '\n'.join([
    '-- block DCLTN_ITEMS (query only). No relation in the form (spec D1): filtered here by the selected declaration.',
    'SELECT ROWIDTOCHAR(di.ROWID) AS row_id, di.item_seq, di.final_tariff_cd, di.item_desc, di.inv_qty, di.gross_wt',
    '  FROM declarations d, dcltn_items di',
    ' WHERE d.ROWID = CHARTOROWID(:P8730_DCLTN_ROW_ID)',
    '   AND di.port_cd = d.port_cd AND di.dcltn_isn = d.dcltn_isn'])
SDO_SQL = '\n'.join([
    '-- block SDO (SEA_DLVY_ORDERS, query only), relation CGFK$SDO_DCLTN_FK (PORT_CD4 = PORT_CD, DCLTN_ISN2 = DCLTN_ISN);',
    '-- POST-QUERY CGFK$QRY_SDO_SDO_VM_FK (unloading date) and CGFK$QRY_SDO_SDO_SHAG_FK (shipping agent name).',
    'SELECT ROWIDTOCHAR(sdo.ROWID) AS row_id, sdo.shpg_agnt_nbr AS sdo_shpg_agnt_nbr,',
    '       (SELECT MAX(a.agnt_arbc_name) FROM shpg_agnts a WHERE a.shpg_agnt_nbr = sdo.shpg_agnt_nbr) AS l_shag_agnt_arbc_name,',
    '       sdo.do_nbr,',
    '       ' + H('sdo.do_iss_dt', 'do_iss_dt') + ',',
    '       sdo.mfst_nbr,',
    '       ' + H('sdo.mfst_dt', 'mfst_dt') + ',',
    '       FORMS_APX.HIJRI_TEXT((SELECT MAX(vm.unld_dt) FROM vssl_mfsts vm WHERE vm.mfst_type = sdo.mfst_type',
    '           AND vm.port_cd = sdo.mfst_port_cd AND vm.mfst_nbr = sdo.mfst_nbr AND vm.mfst_dt = sdo.mfst_dt)) AS l_vm_unld_dt,',
    '       sdo.mfst_type',
    '  FROM declarations d, sea_dlvy_orders sdo',
    ' WHERE d.ROWID = CHARTOROWID(:P8730_DCLTN_ROW_ID)',
    '   AND sdo.port_cd = d.port_cd AND sdo.dcltn_isn = d.dcltn_isn'])
SDI_SQL = '\n'.join([
    '-- block SEA_DLVY_ITEMS (query only), relation CGFK$SDI_SDO_FK on the selected SDO row; POST-QUERY',
    '-- CGFK$QRY_SEA_DLVY_ITEMS_SDI_VB = BL number, goods, mark, container, container type. No ORDER BY (Forms PRCSD_ITEM_SEQ).',
    'SELECT ROWIDTOCHAR(sdi.ROWID) AS row_id, sdi.bl_seq, vb.bl_nbr AS l_vb_bl_nbr, vbi.item_gds_desc,',
    '       vbi.item_mark AS vbi_item_mark, vbi.cntnr_seq, vc.cntnr_mrk, l_cntt.cntnr_type AS l_cntt_cntnr_type',
    '  FROM sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_cntnrs vc, cntnr_types l_cntt, vssl_bls vb',
    ' WHERE sdo.ROWID = CHARTOROWID(:P8730_SDO_ROW_ID)',
    '   AND sdi.do_iss_dt = sdo.do_iss_dt AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr',
    '   AND sdi.port_cd = sdo.port_cd AND sdi.do_nbr = sdo.do_nbr',
    '   AND vbi.mfst_dt (+) = sdi.mfst_dt AND vbi.mfst_type (+) = sdi.mfst_type AND vbi.port_cd (+) = sdi.mfst_port_cd',
    '   AND vbi.item_seq (+) = sdi.item_seq AND vbi.bl_seq (+) = sdi.bl_seq AND vbi.mfst_nbr (+) = sdi.mfst_nbr',
    '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_nbr (+) = vbi.mfst_nbr AND vc.mfst_type (+) = vbi.mfst_type',
    '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq',
    '   AND l_cntt.cntnr_type_cd (+) = vc.cntnr_type_cd',
    '   AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr AND vb.mfst_dt (+) = vbi.mfst_dt',
    '   AND vb.bl_seq (+) = vbi.bl_seq AND vb.port_cd (+) = vbi.port_cd'])

T, V, N = 'text', 'VARCHAR2', 'NUMBER'
def grid(block, title, n, sql_, items, cols, empty, parent):
    return dict(key='8730:plug:' + block, block=block, title=title, seq=n * 10, parent=parent, uid='87300000%02d10' % n,
                sql=sql_, items=items, empty=empty, cols=[('ROW_ID', None, V, 'pk')] + cols,
                src='SPSS8730.%s (query only, canvas CG$PAGE_1; POST-QUERY names = joins)' % block)
SEARCH_SUBMIT = 'P8730_QUERIED,P8730_PORT_CD4,P8730_DCLTN_ISN2,P8730_DCLTN_TYPE_CD,P8730_DCLTN_NBR,P8730_DCLTN_DT'
MASTER_GRID = grid('DCLTN', 'البيانات', 2, DCLTN_SQL, SEARCH_SUBMIT, [
    ('PORT_CD4', 'رمز الجمرك', N, T), ('DCLTN_ISN2', 'الرقم المبدئي', N, T), ('DCLTN_TYPE_CD', None, N, 'hidden'),
    ('L_DCLTNT_TYPE_NAME', 'نوع البيان', V, T), ('DCLTN_NBR', 'رقم البيان', N, T), ('DCLTN_DT', 'تاريخ البيان', V, T),
    ('DCLTN_STA_CD', 'حالة البيان', N, T), ('L_DCLTN_ST_DCLTN_STA_DESC', 'وصف الحالة', V, T),
    ('DCLTN_IMPR_NBR', 'المســـتورد', N, T), ('L_IMP_ARBC_IMPR_NAME', 'اسم الشركة', V, T)],
    'لا توجد بيانات بهذه البيانات', None)
DETAIL_GRIDS = [
    grid('DCLTN_ITEMS', 'أصناف البيان', 1, DI_SQL, 'P8730_DCLTN_ROW_ID', [
        ('ITEM_SEQ', None, N, 'hidden'), ('FINAL_TARIFF_CD', 'التعرفة', V, T), ('ITEM_DESC', 'وصف بضاعة الصنف', V, T),
        ('INV_QTY', 'الكمية', N, T), ('GROSS_WT', 'الوزن', N, T)], 'لا توجد أصناف بيان', R_RDS),
    grid('SDO', 'أذونات التسليم', 2, SDO_SQL, 'P8730_DCLTN_ROW_ID', [
        ('SDO_SHPG_AGNT_NBR', 'الوكيل', N, T), ('L_SHAG_AGNT_ARBC_NAME', 'اسم وكيل الشحن', V, T),
        ('DO_NBR', 'اذن التسليم', N, T), ('DO_ISS_DT', 'تاريخ الأذن', V, T), ('MFST_NBR', 'المانفيست', N, T),
        ('MFST_DT', 'تاريخ المانفيست', V, T), ('L_VM_UNLD_DT', 'تاريخ التفريغ', V, T), ('MFST_TYPE', None, N, 'hidden')],
        'لا توجد أذونات تسليم', R_RDS),
    grid('SEA_DLVY_ITEMS', 'أصناف إذن التسليم', 3, SDI_SQL, 'P8730_SDO_ROW_ID', [
        ('BL_SEQ', 'م.بوليصة', N, T), ('L_VB_BL_NBR', 'رقم البوليصة', V, T), ('ITEM_GDS_DESC', 'وصف البضاعة', V, T),
        ('VBI_ITEM_MARK', 'علامة/شاسيه', V, T), ('CNTNR_SEQ', 'م.حاوية', N, T), ('CNTNR_MRK', 'رقم الحاوية', V, T),
        ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', V, T)], 'لا توجد أصناف', R_RDS),
]
GRIDS = [MASTER_GRID] + DETAIL_GRIDS

PROCESSES = [
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- inquiry page: no record key', None,
     'f345 P0_PAGE_PK CHECK - query-only inquiry'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8730_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8730_MODULE_ID, FORM_NAME => 'SPSS8730');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS8730.WHEN_CREATE_RECORD(P_PORT_CD4 => :P8730_PORT_CD4, P_L_SDP_PORT_NAME => :P8730_L_SDP_PORT_NAME, '
     'P_CURR_PORT_CD => :P_CURR_PORT_CD);', None, 'DCLTN.WHEN-CREATE-RECORD (default port = user port + name)'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8730_MODULE_ID, P_HERO_TITLE => :P8730_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def R(block):
    return dict(action='NATIVE_REFRESH', region='8730:plug:' + block)

SELECTED = "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'ROW_ID') : ''"
SEARCH_ACTIONS = [FOS('SPSS8730.SEARCH_CHECK(P_PORT_CD4 => :P8730_PORT_CD4, P_DCLTN_DT => :P8730_DCLTN_DT);',
                      ['P8730_PORT_CD4', 'P8730_DCLTN_DT']),
                  dict(action='SET_VALUE', item='P8730_QUERIED', static='Y'),
                  dict(action='NATIVE_CLEAR', items='P8730_DCLTN_ROW_ID,P8730_SDO_ROW_ID'), R('DCLTN')]

DAS = [
    ('SEARCH', 'click', ('BUTTON', '8730:btn:SEARCH'), None, False, SEARCH_ACTIONS,
     'execute query of DCLTN with the key items (KEY-EXEQRY of the toolbar)'),
    ('PORT_CD4 WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8730_PORT_CD4'), None, False,
     [FOS('FORMS_APX.CHECK_ERROR(SPSS8730.PORT_CD4_VALIDATION(P_PORT_CD4 => :P8730_PORT_CD4));', ['P8730_PORT_CD4'])],
     'DCLTN.PORT_CD4.WHEN-VALIDATE-ITEM (active port check; the name = Additional Output of the Popup LOV; the importer / agent checks need no query criteria, D5)'),
    ('DCLTN_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8730_DCLTN_DT'), None, False,
     [FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:P8730_DCLTN_DT));', ['P8730_DCLTN_DT'])],
     'DCLTN.DCLTN_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('DCLTN SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', '8730:plug:DCLTN'), None,
     False, [dict(action='SET_VALUE', item='P8730_DCLTN_ROW_ID', js=SELECTED), dict(action='NATIVE_CLEAR', items='P8730_SDO_ROW_ID'),
             R('DCLTN_ITEMS'), R('SDO'), R('SEA_DLVY_ITEMS')],
     'relation CGFK$SDO_DCLTN_FK (SDO follows the current declaration; DCLTN_ITEMS too, D1)'),
    ('SDO SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', '8730:plug:SDO'), None,
     False, [dict(action='SET_VALUE', item='P8730_SDO_ROW_ID', js=SELECTED), R('SEA_DLVY_ITEMS')],
     'relation CGFK$SDI_SDO_FK (SEA_DLVY_ITEMS follows the current delivery order)'),
]

gen_common.load(globals(), 'body')


def header():
    return """-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8730/f345_spss8730.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8730.py, step 04), %s, form SPSS8730 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2, application 203530 (SPSS)
-- Standard    : CLAUDE.md 4b / 4c / 4d: static region DCLTN (declaration key items = query by example) + read-only
--               grid DCLTN + Region Display Selector (DCLTN_ITEMS / SDO / SEA_DLVY_ITEMS read-only grids); one-line
--               calls into package SPSS8730 (version 001), FORMS_APX. LOV_APX (060) unchanged; shared LOVs reused:
--               LOV_SD_PORTS, LOV_DCLTN_TYPE. No search page, no functions.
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

def rds_child(text):
    """the first create_page_plug of text gets p_include_in_reg_disp_sel_yn Y (detail of the Region Display Selector)"""
    t = re.sub(r"(,p_plug_display_sequence=>\d+\n)", r"\1,p_include_in_reg_disp_sel_yn=>'Y'\n", text, count=1)
    assert "p_include_in_reg_disp_sel_yn=>'Y'" in t, 'RDS flag'
    return t

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS8730.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8730.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-search" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">استعلامات البيانات</div><div class="cg-hero-t">&P8730_HERO_TITLE.</div>'
            '<div class="cg-hero-d">البيان الجمركي وأصنافه وأذونات التسليم وأصنافها</div></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS8730.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_SEARCH, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_SEARCH)), ('p_plug_name', q('البحث')), ('p_region_name', q('DCLTN_SEARCH')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '10'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8730.DCLTN key items (Forms enter-query on the block DCLTN) / spec 3'))]))
    A(button(PG, '8730:btn:SEARCH', R_SEARCH, 10, 'DCLTN_QUERY', 'بحث', 'fa-search', 'cg-b-search', 'DEFINED_BY_DA',
             'SPSS8730 execute query of DCLTN (toolbar) / spec 3'))
    P_.extend(list_grid(PG, MASTER_GRID, None, None))
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('التفاصيل')), ('p_region_name', q('DCLTN_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '30'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS8730 detail blocks DCLTN_ITEMS / SDO / SEA_DLVY_ITEMS of canvas CG$PAGE_1 (no tab '
                               'canvas) -> Region Display Selector with Show All (template Tabs Container) / spec 2'))]))
    UNCERTAIN.add('Region Display Selector without display condition (inquiry page, no P0_PAGE_PK; as SPSS6100 otherwise)')
    for g in DETAIL_GRIDS:
        gg = dict(g, parent=None, seq=40 + g['seq'])
        out = list_grid(PG, gg, None, None)
        out[0] = rds_child(out[0])
        P_.extend(out)
    for i, it in enumerate(SEARCH_ITEMS, 1):
        A(page_item(PG, R_SEARCH, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq_, name, code, cond_, s in PROCESSES:
        A(process('8730:proc:%s:%s' % (point, name), seq_, point, name, code, cond_, 'SPSS8730 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_08730', '\n'.join(P_))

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
