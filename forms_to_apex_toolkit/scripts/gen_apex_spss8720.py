# -*- coding: utf-8 -*-
"""
gen_apex_spss8720.py - step 04: APEX 21.2 component export of SPSS8720 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard.

Form SPSS8720 (container inquiry for the reverse inspection, query only + 2 side-menu functions): control block
SEARCH_BLK (container mark) -> VC (VSSL_CNTNRS, CNTNR_MRK LIKE) -> VBI (VSSL_BL_ITEMS, relation CGFK$VBI_VC_FK) ->
SEA_DLVY_ITEMS (relation CGFK$SDI_VBI_FK) -> DCLTN_ITEMS (WHERE DCLTN_ISN = SEA_DLVY_ITEMS.SDO_DCLTN_ISN OR the export
BL declaration :GLOBAL.DO_DCLTN_ISN). Not a report screen (no RDF, no REP.Run_Product); not a copy of another form.
Layout: page 8720 = hero + static region SEARCH_BLK (button SEARCH) + read-only grid VC + Region Display Selector
(Show All) with the read-only grids VBI / SEA_DLVY_ITEMS / DCLTN_ITEMS, each filtered by the selected row of its
master (hidden ROWID items set by the selection-change DAs). Functions ADD_CNTNR_INST / ADD_DCLTN_INST = custom events
of the Page Functions drawer -> FOS SPSS8720.CHECK_FUNCTION -> confirm -> FOS SPSS8720.EXEC_FUNS. No search page.
Built on scripts/gen_common (clone of gen_apex_spss8700.py).

Design: this docstring + registry/SPSS8720_registry.sql (open decisions D1-D7 there). Usage: python3 -I scripts/gen_apex_spss8720.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS8720'
PG = 8720
PI = 'P8720_'
SHARED_BASE = 88720
TITLE = 'استعلام عن حاوية - التفتيش المعاكس'

gen_common.load(globals(), 'head')

LOVS = []
REUSED_LOVS = []
MESSAGES = []

R_HERO, R_SEARCH, R_RDS = '8720:plug:HERO', '8720:plug:SEARCH_BLK', '8720:plug:VC_DETAILS'
S = 'Source: SPSS8720.SEARCH_BLK.'

SEARCH_ITEMS = [
    dict(name='P8720_SEARCH_CNTNR', kind='NATIVE_TEXT_FIELD', label='رقم الحاوية', maxlen=200, span=4, req=True,
         comment=S + 'SEARCH_CNTNR (Required; VC WHERE CNTNR_MRK LIKE :SEARCH_CNTNR; KEY-NEXT-ITEM executes the query '
                     'of VC)'),
]
READONLY_ITEMS = []

HIDDEN = [('VC_ROW_ID', 'current record of VC (ROWID of the selected row of the grid VC; master of VBI)'),
          ('VBI_ROW_ID', 'current record of VBI (ROWID; master of SEA_DLVY_ITEMS and, for an export manifest, of '
                         'DCLTN_ITEMS through VSSL_BLS.DCLTN_ISN = :GLOBAL.DO_DCLTN_ISN)'),
          ('SDI_ROW_ID', 'current record of SEA_DLVY_ITEMS (ROWID; SDO_DCLTN_ISN = master of DCLTN_ITEMS)'),
          ('FUNCTION_CODE', 'function being executed (custom event of the Page Functions drawer)'),
          ('CONFIRM_TEXT', 'STR.DispALERT CONFIRM text of PU EXEC_FUNS (FOS CHECK_FUNCTION)'),
          ('FUNCTION_MESSAGE', 'STR.DISPALERT INFORMATION text of PU ADD_INSTRUCTION (FOS EXEC_FUNS)')]
HERO_ITEMS = [dict(name=PI + n, kind='NATIVE_HIDDEN', value_protected='N', comment='Source: SPSS8720 ' + c)
              for n, c in HIDDEN] + [
    dict(name='P8720_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8720 :PARAMETER.P_MODULE_ID (f345)'),
    dict(name='P8720_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8720.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME)'),
]

# ----------------------------------------------------------------------------- grids
def H(expr, alias):
    return 'FORMS_APX.HIJRI_TEXT(%s) AS %s' % (expr, alias)

MFST_TYPE_NAMES = [(1, 'مانفست وارد'), (2, 'مانفست صادر'), (3, 'صادر بترول'), (4, 'مسافنة وارد'), (5, 'مسافنة صادر')]
STI = ('(SELECT sti.%s FROM shpmts_trnfr_items sti, vssl_bl_items b WHERE sti.srce_port_cd = b.port_cd AND sti.mfst_type '
       '= b.mfst_type AND sti.vssl_mfst_nbr = b.mfst_nbr AND sti.vssl_mfst_dt = b.mfst_dt AND sti.bl_seq = b.bl_seq AND '
       'sti.bl_item_seq = b.item_seq AND b.port_cd = vc.port_cd AND b.mfst_type = vc.mfst_type AND b.mfst_nbr = vc.mfst_nbr '
       'AND b.mfst_dt = vc.mfst_dt AND b.cntnr_seq = vc.cntnr_seq AND ROWNUM = 1)')
VC_SQL = '\n'.join([
    '-- block VC (VSSL_CNTNRS, query only). WHERE CNTNR_MRK LIKE :SEARCH_CNTNR; no ORDER BY (Forms ORDER BY MFST_DT DESC',
    '-- -> grid column sorting, spec D2). POST-QUERY: transfer voyage (SHPMTS_TRNFR_ITEMS, first row), type names.',
    'SELECT ROWIDTOCHAR(vc.ROWID) AS row_id, vc.mfst_type AS mfst_type3, vc.mfst_nbr AS mfst_nbr3,',
    '       ' + H('vc.mfst_dt', 'mfst_dt3') + ',',
    '       CASE vc.mfst_type %s END AS mean_mfst_type3,' % ' '.join("WHEN %d THEN '%s'" % p for p in MFST_TYPE_NAMES),
    '       vc.cntnr_seq AS cntnr_seq2, vc.cntnr_mrk,',
    '       (SELECT t.cntnr_type FROM cntnr_types t WHERE t.cntnr_type_cd = vc.cntnr_type_cd) AS l_cntt_cntnr_type,',
    '       ' + STI % 'vyg_nbr' + ' AS vyg_nbr,',
    '       FORMS_APX.HIJRI_TEXT(' + STI % 'vyg_dt' + ') AS vyg_dt,',
    '       ' + STI % 'vyg_mfst_nbr' + ' AS vyg_mfst_nbr,',
    '       FORMS_APX.HIJRI_TEXT(' + STI % 'vyg_mfst_dt' + ') AS vyg_mfst_dt',
    '  FROM vssl_cntnrs vc',
    ' WHERE :P8720_SEARCH_CNTNR IS NOT NULL',
    '   AND vc.cntnr_mrk LIKE :P8720_SEARCH_CNTNR'])
VBI_SQL = '\n'.join([
    '-- block VBI (VSSL_BL_ITEMS, query only), relation CGFK$VBI_VC_FK on the selected VC row; POST-QUERY',
    '-- CGFK$QRY_VBI_VBI_VB_FK = BL number, shipping country and port.',
    'SELECT ROWIDTOCHAR(vbi.ROWID) AS row_id, vbi.item_seq AS item_seq2, vbi.bl_seq AS bl_seq2, vb.bl_nbr AS l_vb_bl_nbr,',
    '       (SELECT c.crty_arbc_name FROM countries c WHERE c.ctry_cd = vb.ctry_cd) AS l_ctry_crty_arbc_name,',
    '       (SELECT fp.port_eng_name FROM foriegn_ports fp WHERE fp.port_cd = vb.frgn_port_cd AND fp.ctry_cd = vb.ctry_cd',
    '           AND fp.port_type_cd = vb.frgn_port_type_cd) AS l_fp_port_eng_name,',
    '       vbi.item_gds_desc',
    '  FROM vssl_cntnrs vc, vssl_bl_items vbi, vssl_bls vb',
    ' WHERE vc.ROWID = CHARTOROWID(:P8720_VC_ROW_ID)',
    '   AND vbi.port_cd = vc.port_cd AND vbi.mfst_nbr = vc.mfst_nbr AND vbi.mfst_type = vc.mfst_type',
    '   AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq',
    '   AND vb.port_cd (+) = vbi.port_cd AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vb.mfst_dt (+) = vbi.mfst_dt AND vb.bl_seq (+) = vbi.bl_seq'])
SDI_SQL = '\n'.join([
    '-- block SEA_DLVY_ITEMS (query only), relation CGFK$SDI_VBI_FK on the selected VBI row; POST-QUERY',
    '-- CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD = delivery order, declaration, importer, status. No ORDER BY (Forms PRCSD_ITEM_SEQ).',
    'SELECT ROWIDTOCHAR(sdi.ROWID) AS row_id, sdi.do_nbr AS do_nbr2,',
    '       ' + H('sdi.do_iss_dt', 'do_iss_dt2') + ',',
    '       sdo.dcltn_isn AS sdo_dcltn_isn, imp.arbc_impr_name AS l_imp_arbc_impr_name, dc.dcltn_nbr,',
    '       ' + H('dc.dcltn_dt', 'dcltn_dt') + ',',
    '       st.dcltn_sta_desc AS l_dcltn_st_dcltn_sta_desc',
    '  FROM vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc, importers imp, dcltn_status st',
    ' WHERE vbi.ROWID = CHARTOROWID(:P8720_VBI_ROW_ID)',
    '   AND sdi.mfst_dt = vbi.mfst_dt AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_port_cd = vbi.port_cd',
    '   AND sdi.item_seq = vbi.item_seq AND sdi.bl_seq = vbi.bl_seq AND sdi.mfst_nbr = vbi.mfst_nbr',
    '   AND sdo.port_cd (+) = sdi.port_cd AND sdo.shpg_agnt_nbr (+) = sdi.shpg_agnt_nbr',
    '   AND sdo.do_nbr (+) = sdi.do_nbr AND sdo.do_iss_dt (+) = sdi.do_iss_dt',
    '   AND dc.port_cd (+) = sdo.port_cd AND dc.dcltn_isn (+) = sdo.dcltn_isn',
    '   AND imp.port_cd (+) = dc.port_cd AND imp.impr_nbr (+) = dc.agent_nbr',
    '   AND st.dcltn_sta_cd (+) = dc.dcltn_sta_cd AND st.dcltn_type_cd (+) = dc.dcltn_type_cd'])
DI_SQL = '\n'.join([
    '-- block DCLTN_ITEMS (query only): DCLTN_ISN = SEA_DLVY_ITEMS.SDO_DCLTN_ISN OR DCLTN_ISN = :GLOBAL.DO_DCLTN_ISN',
    '-- (VSSL_BLS.DCLTN_ISN of the selected VBI row when the manifest type is 2; VC / VBI WHEN-NEW-RECORD-INSTANCE).',
    '-- No port filter, as in Forms (spec D4). POST-QUERY lookups = country, measure unit, duty type meaning.',
    'SELECT ROWIDTOCHAR(di.ROWID) AS row_id, di.item_seq, di.item_desc,',
    '       (SELECT c.crty_arbc_name FROM countries c WHERE c.ctry_cd = di.ctry_cd) AS l_ctry_crty_arbc_name,',
    '       di.inv_qty,',
    '       (SELECT mu.msr_arbc_name FROM measure_units mu WHERE mu.msr_unit = di.inv_msr_unit) AS l_mu_msr_arbc_name,',
    '       di.final_tariff_cd, di.cif_cost,',
    "       (SELECT MAX(r.rv_meaning) FROM cg_ref_codes r WHERE r.rv_domain = 'DUTY_TYPE'",
    '           AND r.rv_low_value = TO_CHAR(di.duty_type)) AS mean_duty_type',
    '  FROM dcltn_items di',
    ' WHERE di.dcltn_isn IN (SELECT sdo.dcltn_isn',
    '                          FROM sea_dlvy_items sdi, sea_dlvy_orders sdo',
    '                         WHERE sdi.ROWID = CHARTOROWID(:P8720_SDI_ROW_ID)',
    '                           AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr',
    '                           AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt',
    '                        UNION ALL',
    '                        SELECT vb.dcltn_isn',
    '                          FROM vssl_bl_items vbi, vssl_bls vb',
    '                         WHERE vbi.ROWID = CHARTOROWID(:P8720_VBI_ROW_ID) AND vbi.mfst_type = 2',
    '                           AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type',
    '                           AND vb.mfst_nbr = vbi.mfst_nbr AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq)'])

T, V, N = 'text', 'VARCHAR2', 'NUMBER'
def grid(block, title, n, sql_, items, cols, empty, parent):
    return dict(key='8720:plug:' + block, block=block, title=title, seq=n * 10, parent=parent, uid='87200000%02d10' % n,
                sql=sql_, items=items, empty=empty, cols=[('ROW_ID', None, V, 'pk')] + cols,
                src='SPSS8720.%s (query only, canvas CG$PAGE_1; POST-QUERY names = joins)' % block)
VC_GRID = grid('VC', 'الحاويات', 2, VC_SQL, 'P8720_SEARCH_CNTNR', [
    ('MFST_TYPE3', None, N, 'hidden'), ('MFST_NBR3', 'مانفيست', N, T), ('MFST_DT3', 'تاريخ مانفيست', V, T),
    ('MEAN_MFST_TYPE3', 'نوعه', V, T), ('CNTNR_SEQ2', 'ت.حاوية', N, T), ('CNTNR_MRK', 'رقم الحاوية', V, T),
    ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', V, T), ('VYG_NBR', 'رحلة نقل', V, T), ('VYG_DT', 'تاريخها', V, T),
    ('VYG_MFST_NBR', 'مانفيست نقل', V, T), ('VYG_MFST_DT', 'تاريخه', V, T)], 'لا توجد حاويات بهذا الرقم', None)
DETAIL_GRIDS = [
    grid('VBI', 'أصناف البوليصة', 1, VBI_SQL, 'P8720_VC_ROW_ID', [
        ('ITEM_SEQ2', 'صنف', N, T), ('BL_SEQ2', 'ت. البوليصة', N, T), ('L_VB_BL_NBR', 'رقم البوليصة', V, T),
        ('L_CTRY_CRTY_ARBC_NAME', 'بلد الشحن', V, T), ('L_FP_PORT_ENG_NAME', 'ميناء الشحن', V, T),
        ('ITEM_GDS_DESC', 'وصف البضاعة حسب الشحن', V, T)], 'لا توجد أصناف', R_RDS),
    grid('SEA_DLVY_ITEMS', 'أذونات التسليم', 2, SDI_SQL, 'P8720_VBI_ROW_ID', [
        ('DO_NBR2', 'اذن التسليم', N, T), ('DO_ISS_DT2', 'تاريخ الأذن', V, T), ('SDO_DCLTN_ISN', 'مبدئي البيان', N, T),
        ('L_IMP_ARBC_IMPR_NAME', 'المستورد', V, T), ('DCLTN_NBR', 'رقم البيان', N, T), ('DCLTN_DT', 'تاريخ البيان', V, T),
        ('L_DCLTN_ST_DCLTN_STA_DESC', 'حالة البيان', V, T)], 'لا توجد أذونات تسليم', R_RDS),
    grid('DCLTN_ITEMS', 'أصناف البيان', 3, DI_SQL, 'P8720_SDI_ROW_ID,P8720_VBI_ROW_ID', [
        ('ITEM_SEQ', 'م.صنف', N, T), ('ITEM_DESC', 'وصف بضاعة صنف بيان الاستيراد', V, T),
        ('L_CTRY_CRTY_ARBC_NAME', 'المنشأ', V, T), ('INV_QTY', 'الكمية', N, T), ('L_MU_MSR_ARBC_NAME', 'وحدة', V, T),
        ('FINAL_TARIFF_CD', 'بند التعرفة', V, T), ('CIF_COST', 'القيمة سيف', N, T), ('MEAN_DUTY_TYPE', 'نوع الرسوم', V, T)],
        'لا توجد أصناف بيان', R_RDS),
]
GRIDS = [VC_GRID] + DETAIL_GRIDS

PROCESSES = [
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- inquiry page: no record key', None,
     'f345 P0_PAGE_PK CHECK - query-only inquiry'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8720_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8720_MODULE_ID, FORM_NAME => 'SPSS8720');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8720_MODULE_ID, P_HERO_TITLE => :P8720_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def R(block):
    return dict(action='NATIVE_REFRESH', region='8720:plug:' + block)

SELECTED = "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'ROW_ID') : ''"
SEARCH_ACTIONS = [FOS('SPSS8720.SEARCH_CHECK(P_SEARCH_CNTNR => :P8720_SEARCH_CNTNR);', ['P8720_SEARCH_CNTNR']),
                  dict(action='NATIVE_CLEAR', items='P8720_VC_ROW_ID,P8720_VBI_ROW_ID,P8720_SDI_ROW_ID'), R('VC')]
FUNCTIONS = ['ADD_CNTNR_INST', 'ADD_DCLTN_INST']
CONFIRM_JS = ("if ($v('P8720_CONFIRM_TEXT')) { apex.message.confirm($v('P8720_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); }")
MESSAGE_JS = "if ($v('P8720_FUNCTION_MESSAGE')) { apex.message.showPageSuccess($v('P8720_FUNCTION_MESSAGE')); }"
ROWS = ['P8720_VC_ROW_ID', 'P8720_SDI_ROW_ID']

DAS = [
    ('SEARCH', 'click', ('BUTTON', '8720:btn:SEARCH'), None, False, SEARCH_ACTIONS,
     'KEY-EXEQRY / EXECUTE_QUERY of VC with SEARCH_BLK.SEARCH_CNTNR'),
    ('SEARCH_CNTNR KEY-NEXT-ITEM', 'keyup', ('ITEM', 'P8720_SEARCH_CNTNR'),
     ('JAVASCRIPT_EXPRESSION', 'this.browserEvent.which === 13'), False, SEARCH_ACTIONS,
     'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM (GO_BLOCK VC, EXECUTE_QUERY)'),
    ('VC SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', '8720:plug:VC'), None, False,
     [dict(action='SET_VALUE', item='P8720_VC_ROW_ID', js=SELECTED), R('VBI')],
     'VC.WHEN-NEW-RECORD-INSTANCE / relation CGFK$VBI_VC_FK (VBI follows the current container)'),
    ('VBI SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', '8720:plug:VBI'), None,
     False, [dict(action='SET_VALUE', item='P8720_VBI_ROW_ID', js=SELECTED), R('SEA_DLVY_ITEMS'), R('DCLTN_ITEMS')],
     'VBI.WHEN-NEW-RECORD-INSTANCE (DCLTN_ITEMS of the export BL) / relation CGFK$SDI_VBI_FK'),
    ('SEA_DLVY_ITEMS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange',
     ('REGION', '8720:plug:SEA_DLVY_ITEMS'), None, False,
     [dict(action='SET_VALUE', item='P8720_SDI_ROW_ID', js=SELECTED), R('DCLTN_ITEMS')],
     'SEA_DLVY_ITEMS.WHEN-NEW-RECORD-INSTANCE (EXECUTE_QUERY of DCLTN_ITEMS when SDO_DCLTN_ISN is set)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [FOS(":P8720_FUNCTION_CODE := '%s';\nSPSS8720.CHECK_FUNCTION(FUNCTION_CODE => '%s', P_VC_ROW_ID => :P8720_VC_ROW_ID, "
          "P_SDI_ROW_ID => :P8720_SDI_ROW_ID, P_CONFIRM_TEXT => :P8720_CONFIRM_TEXT);" % (code, code),
          ROWS, ['P8720_FUNCTION_CODE', 'P8720_CONFIRM_TEXT']),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): CONFIRM of PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [FOS('SPSS8720.EXEC_FUNS(FUNCTION_CODE => :P8720_FUNCTION_CODE, P_VC_ROW_ID => :P8720_VC_ROW_ID, '
          'P_SDI_ROW_ID => :P8720_SDI_ROW_ID, ' + USERS + ', P_MESSAGE => :P8720_FUNCTION_MESSAGE);',
          ['P8720_FUNCTION_CODE'] + ROWS, ['P8720_FUNCTION_MESSAGE']),
      dict(action='JS', code=MESSAGE_JS), R('SEA_DLVY_ITEMS')],
     'PU EXEC_FUNS -> PU ADD_INSTRUCTION (COMMIT by the request; ADD_DCLTN_INST re-queries SEA_DLVY_ITEMS)'),
]

gen_common.load(globals(), 'body')


def header():
    return """-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8720/f345_spss8720.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8720.py, step 04), %s, form SPSS8720 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2, application 203530 (SPSS)
-- Standard    : CLAUDE.md 4b / 4c / 4d: static region SEARCH_BLK + read-only grid VC + Region Display Selector (VBI /
--               SEA_DLVY_ITEMS / DCLTN_ITEMS read-only grids); side-menu functions as custom events; one-line calls
--               into package SPSS8720 (version 001), FORMS_APX. LOV_APX (060) unchanged. No search page, no LOV.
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
        ('p_page_comment', src('SPSS8720.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8720.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-search" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">استعلامات الحاويات</div><div class="cg-hero-t">&P8720_HERO_TITLE.</div>'
            '<div class="cg-hero-d">الحاوية وأصناف البوالص وأذونات التسليم وأصناف البيان</div></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS8720.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_SEARCH, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_SEARCH)), ('p_plug_name', q('البحث')), ('p_region_name', q('SEARCH_BLK')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '10'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8720.SEARCH_BLK (control block, container mark) / spec 3'))]))
    A(button(PG, '8720:btn:SEARCH', R_SEARCH, 10, 'SEARCH_BLK_QUERY', 'بحث', 'fa-search', 'cg-b-search', 'DEFINED_BY_DA',
             'SPSS8720 KEY-EXEQRY / SEARCH_CNTNR KEY-NEXT-ITEM (execute the query of VC) / spec 3'))
    P_.extend(list_grid(PG, VC_GRID, None, None))
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('التفاصيل')), ('p_region_name', q('VC_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '30'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS8720 detail blocks VBI / SEA_DLVY_ITEMS / DCLTN_ITEMS of canvas CG$PAGE_1 (no tab '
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
        A(process('8720:proc:%s:%s' % (point, name), seq_, point, name, code, cond_, 'SPSS8720 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_08720', '\n'.join(P_))

def lock(text):
    """CIC_OLB Case Upper on the container mark"""
    def f(m):
        b = m.group(0)
        nm = re.search(r"p_name=>'([A-Z0-9_]+)'", b).group(1)
        if nm == 'P8720_SEARCH_CNTNR' and "p_attribute_03=>'UPPER'" not in b:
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
