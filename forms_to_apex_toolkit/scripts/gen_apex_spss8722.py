# -*- coding: utf-8 -*-
"""
gen_apex_spss8722.py - step 04: APEX 21.2 component export of SPSS8722 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard.

Form SPSS8722 (X-ray suspected containers of a declaration period, not yet sent to the means of inspection; query
only + 2 side-menu functions): control block SRCH_BLK (FROM_DT / TO_DT Gregorian, SRCH_BTN converts them to Hijri and
sets :PARAMETER.PORT_CD := GNRL.GET_CUSTOMS_SETTING('PORT_CD', 999) default 30) -> block VSSL_CNTNRS (EXISTS
declarations of the period with VSSL_CNTNR_INSPCTS action 1 result 2, an action 7 and no action 8) with POST-QUERY declaration /
suspicion / result columns, control block PORTS_NAME (SUSP_RMRKS + DCLTN_TYPE of the current record, PORT_NAME). Not a report screen (no RDF,
no REP.Run_Product). Near copy of SPSS8721 (8721: NOT EXISTS action 7; here EXISTS action 7 AND NOT EXISTS action 8, two
more columns INST_RSLT / MANUAL_RSLT = INSPCT_RESULTS meaning of actions 7 / 2, SUSP_RMRKS moved to PORTS_NAME,
functions SPSS2141 / SPSS2143, no ORDER BY).
Layout: page 8722 = hero + static region SRCH_BLK (button SEARCH) + read-only grid VSSL_CNTNRS + static region
PORTS_NAME (display only, filled from the selected grid row). Functions SPSS2141 / SPSS2143 = custom events of the
Page Functions drawer -> FOS SPSS8722.CALL_FUNCTION -> redirect to the converted page (TMPLT_MOD_CALL parameters).
No search page, no LOV (CGFK$VSSL_CNTNRS_PORT_CD is on a query-only column).
Built on scripts/gen_common (clone of gen_apex_spss8721.py).

Design: this docstring + registry/SPSS8722_registry.sql (open decisions D1-D7 there). Usage: python3 -I scripts/gen_apex_spss8722.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS8722'
PG = 8722
PI = 'P8722_'
SHARED_BASE = 88722
TITLE = 'الحاويات المشتبه بها بالأشعة المحولة للوسائل'
DATE_MASK = '&GREGORIAN_DATE_FORMAT.'                 # rule 3m: one application-wide format

gen_common.load(globals(), 'head')

LOVS = []
REUSED_LOVS = []
MESSAGES = []

R_HERO, R_SEARCH, R_PORTS = '8722:plug:HERO', '8722:plug:SRCH_BLK', '8722:plug:PORTS_NAME'
S = 'Source: SPSS8722.SRCH_BLK.'

SEARCH_ITEMS = [
    dict(name='P8722_FROM_DT', kind='NATIVE_DATE_PICKER_JET', label='من تاريخ', mask=DATE_MASK, maxlen=10, span=3,
         req=True, comment=S + 'FROM_DT (CGSO$GDATE_ARB Date DD-MM-YYYY Gregorian, Required, non-database; KEY-LISTVAL '
                               'Gregorian calendar; SRCH_BTN :PARAMETER.FROM_DT := HIJDATE_DB.TO_HIJRI(:FROM_DT))'),
    dict(name='P8722_TO_DT', kind='NATIVE_DATE_PICKER_JET', label='الي تاريخ:', mask=DATE_MASK, maxlen=10, span=3,
         req=True, newline=False,
         comment=S + 'TO_DT (CGSO$GDATE_ARB Date DD-MM-YYYY Gregorian, Required; WHEN-VALIDATE-ITEM TO_DT < FROM_DT -> '
                     'error; SRCH_BTN :PARAMETER.TO_DT := HIJDATE_DB.TO_HIJRI(:TO_DT))'),
]
PORTS_ITEMS = [
    dict(name='P8722_SUSP_RMRKS', kind='NATIVE_DISPLAY_ONLY', label='ملاحظات الاشتباه', span=12,
         comment='Source: SPSS8722.PORTS_NAME.SUSP_RMRKS (Text 60, non-database, Enabled No; VSSL_CNTNR_INSPCTS.INSPCT_RMRKS '
                 'of action 1 result 2 of the current VSSL_CNTNRS record: POST-QUERY / WHEN-NEW-RECORD-INSTANCE)'),
    dict(name='P8722_DCLTN_TYPE', kind='NATIVE_DISPLAY_ONLY', label='نوع البيان', span=4, newline=True,
         comment='Source: SPSS8722.PORTS_NAME.DCLTN_TYPE (Text 60, non-database, Enabled No; CG_REF_CODES DCLTN_TYPE '
                 'meaning of the current VSSL_CNTNRS record: VSSL_CNTNRS.POST-QUERY / WHEN-NEW-RECORD-INSTANCE)'),
    dict(name='P8722_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الجمرك', span=4, newline=False,
         comment='Source: SPSS8722.PORTS_NAME.PORT_NAME (Text 60, non-database, Enabled No; SD_PORTS.PORT_NAME of '
                 ':PARAMETER.PORT_CD, VSSL_CNTNRS.POST-QUERY -> FOS SPSS8722.SEARCH_CHECK)'),
]

HIDDEN = [('PORT_CD', ':PARAMETER.PORT_CD (SRCH_BTN: GNRL.GET_CUSTOMS_SETTING PORT_CD 999, default 30; FOS SEARCH_CHECK)'),
          ('VC_ROW_ID', 'current record of VSSL_CNTNRS (ROWID of the selected grid row; functions SPSS2141 / SPSS2143)'),
          ('FUNCTION_CODE', 'function being executed (custom event of the Page Functions drawer)'),
          ('CALL_URL', 'URL of the module of a function (FOS SPSS8722.CALL_FUNCTION, TMPLT_MOD_CALL parameters)'),
          ('CALL_TARGET', 'how to open P8722_CALL_URL (REDIRECT / NONE)')]
HERO_ITEMS = [dict(name=PI + n, kind='NATIVE_HIDDEN', value_protected='N', comment='Source: SPSS8722 ' + c)
              for n, c in HIDDEN] + [
    dict(name='P8722_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8722 :PARAMETER.P_MODULE_ID (f345)'),
    dict(name='P8722_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8722.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME)'),
]

# ----------------------------------------------------------------------------- grid
CHAIN = '\n'.join([
    '          FROM declarations dc, sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_cntnrs vc,',
    '               vssl_cntnr_inspcts vci',
    '         WHERE sdo.port_cd = :P8722_PORT_CD',
    '           AND dc.dcltn_dt BETWEEN (SELECT SPSS8722.HIJRI_DATE(P_DATE => :P8722_FROM_DT) FROM dual)',
    '                               AND (SELECT SPSS8722.HIJRI_DATE(P_DATE => :P8722_TO_DT) FROM dual)',
    "           AND (SELECT TO_NUMBER(NVL(gnrl.get_customs_setting('CNFRM_SSPCT_XRAY', 21), 0)) FROM dual) = 1",
    "           AND dc.dcltn_dt > (SELECT TO_DATE(NVL(gnrl.get_customs_setting('CNFRM_SSPCT_XRAY_DT', 21), '01-01-1450'),",
    "                                             'MI-MM-YYYY') FROM dual)",
    '           AND sdo.port_cd = dc.port_cd AND sdo.dcltn_isn = dc.dcltn_isn',
    '           AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr',
    '           AND sdo.do_iss_dt = sdi.do_iss_dt',
    '           AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr',
    '           AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq',
    '           AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr',
    '           AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq',
    '           AND vc.port_cd = vci.port_cd AND vc.mfst_type = vci.mfst_type AND vc.mfst_nbr = vci.mfst_nbr',
    '           AND vc.mfst_dt = vci.mfst_dt AND vc.cntnr_seq = vci.cntnr_seq',
    '           AND vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 2',
    '           AND EXISTS (SELECT 1 FROM vssl_cntnr_inspcts vci2',
    '                        WHERE vci2.port_cd = vci.port_cd AND vci2.mfst_type = vci.mfst_type',
    '                          AND vci2.mfst_nbr = vci.mfst_nbr AND vci2.mfst_dt = vci.mfst_dt',
    '                          AND vci2.cntnr_seq = vci.cntnr_seq AND vci2.inspct_actn_cd = 7)',
    '           AND NOT EXISTS (SELECT 1 FROM vssl_cntnr_inspcts vci3',
    '                            WHERE vci3.port_cd = vci.port_cd AND vci3.mfst_type = vci.mfst_type',
    '                              AND vci3.mfst_nbr = vci.mfst_nbr AND vci3.mfst_dt = vci.mfst_dt',
    '                              AND vci3.cntnr_seq = vci.cntnr_seq AND vci3.inspct_actn_cd = 8)'])
RSLT = ("(SELECT MIN(cg.rv_meaning) FROM vssl_cntnr_inspcts i, cg_ref_codes cg WHERE i.port_cd = vc.port_cd "
        "AND i.mfst_type = vc.mfst_type AND i.mfst_nbr = vc.mfst_nbr AND i.mfst_dt = vc.mfst_dt "
        "AND i.cntnr_seq = vc.cntnr_seq AND i.inspct_actn_cd = %d AND cg.rv_domain = 'INSPCT_RESULTS' "
        "AND cg.rv_low_value = TO_CHAR(i.inspct_result_cd))")
VSI = ('(SELECT MIN(i.%s) FROM vssl_cntnr_inspcts i WHERE i.port_cd = vc.port_cd AND i.mfst_type = vc.mfst_type '
       'AND i.mfst_nbr = vc.mfst_nbr AND i.mfst_dt = vc.mfst_dt AND i.cntnr_seq = vc.cntnr_seq AND i.inspct_actn_cd = 1 '
       'AND i.inspct_result_cd = 2)')
VC_SQL = '\n'.join([
    '-- block VSSL_CNTNRS (query only): Forms WHERE = EXISTS declaration of the period (Hijri of FROM_DT / TO_DT) of',
    '-- port :PARAMETER.PORT_CD with an X-ray suspicion (VCI action 1 result 2) and a means-of-inspection action 7 and no action 8.',
    '-- POST-QUERY (SELECT DISTINCT ... ROWNUM = 1, any row) -> the lowest declaration ISN of the period per container',
    '-- and the suspicion date / remarks of action 1 result 2 (spec D3); INST_RSLT / MANUAL_RSLT = INSPCT_RESULTS meaning',
    '-- of action 7 / 2 (ROWNUM = 1 -> MIN, D3). No ORDER BY (none in Forms either).',
    'SELECT ROWIDTOCHAR(vc.ROWID) AS row_id, vc.port_cd, vc.cntnr_mrk, FORMS_APX.HIJRI_TEXT(vc.mfst_dt) AS mfst_dt,',
    '       vc.mfst_type, vc.mfst_nbr, x.dcltn_isn2, FORMS_APX.HIJRI_TEXT(dc.dcltn_dt) AS dcltn_dt2,',
    '       FORMS_APX.HIJRI_TEXT(' + VSI % 'inspct_actn_date' + ') AS susp_dt,',
    '       ' + VSI % 'inspct_rmrks' + ' AS susp_rmrks,',
    '       ' + RSLT % 7 + ' AS inst_rslt,',
    '       ' + RSLT % 2 + ' AS manual_rslt,',
    '       vc.cntnr_seq,',
    "       (SELECT MAX(cg.rv_meaning) FROM cg_ref_codes cg WHERE cg.rv_domain = 'DCLTN_TYPE'",
    '           AND cg.rv_low_value = TO_CHAR(dc.dcltn_type_cd)) AS dcltn_type',
    '  FROM (SELECT vc.ROWID AS rid, sdo.port_cd AS dcltn_port_cd, MIN(dc.dcltn_isn) AS dcltn_isn2',
    CHAIN,
    '         GROUP BY vc.ROWID, sdo.port_cd) x, vssl_cntnrs vc, declarations dc',
    ' WHERE vc.ROWID = x.rid',
    '   AND dc.port_cd = x.dcltn_port_cd AND dc.dcltn_isn = x.dcltn_isn2'])

T, V, N = 'text', 'VARCHAR2', 'NUMBER'
VC_GRID = dict(key='8722:plug:VSSL_CNTNRS', block='VSSL_CNTNRS', title='الحاويات', seq=20, parent=None,
               uid='8722000001', sql=VC_SQL, items='P8722_PORT_CD,P8722_FROM_DT,P8722_TO_DT',
               empty='لا توجد حاويات مشتبه بها في الفترة', src='SPSS8722.VSSL_CNTNRS (query only, canvas CG$PAGE_1, '
               '10 rows; POST-QUERY columns = joins)',
               cols=[('ROW_ID', None, V, 'pk'), ('PORT_CD', 'الجمرك', N, T), ('CNTNR_MRK', 'رقم الحاوية', V, T),
                     ('MFST_DT', 'تاريخ المانفيست', V, T), ('MFST_TYPE', None, N, 'hidden'),
                     ('MFST_NBR', 'رقم المانفيست', N, T), ('DCLTN_ISN2', 'الرقم المبدئي', N, T),
                     ('DCLTN_DT2', 'تاريخ البيان', V, T), ('SUSP_DT', 'تاريخ الاشتباه', V, T),
                     ('INST_RSLT', 'نتيجة الوسائل', V, T), ('MANUAL_RSLT', 'معاينة يدوية', V, T),
                     ('CNTNR_SEQ', None, N, 'hidden'), ('DCLTN_TYPE', None, V, 'hidden'),
                     ('SUSP_RMRKS', None, V, 'hidden')])
GRIDS = [VC_GRID]

PROCESSES = [
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- inquiry page: no record key', None,
     'f345 P0_PAGE_PK CHECK - query-only inquiry'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8722_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8722_MODULE_ID, FORM_NAME => 'SPSS8722');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8722_MODULE_ID, P_HERO_TITLE => :P8722_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def R(block):
    return dict(action='NATIVE_REFRESH', region='8722:plug:' + block)

def SEL(col):
    return ("this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], '%s') : ''" % col)
SEARCH_ACTIONS = [FOS('SPSS8722.SEARCH_CHECK(P_FROM_DT => :P8722_FROM_DT, P_TO_DT => :P8722_TO_DT, '
                      'P_PORT_CD => :P8722_PORT_CD, P_PORT_NAME => :P8722_PORT_NAME);',
                      ['P8722_FROM_DT', 'P8722_TO_DT'], ['P8722_PORT_CD', 'P8722_PORT_NAME']),
                  dict(action='NATIVE_CLEAR', items='P8722_VC_ROW_ID,P8722_DCLTN_TYPE,P8722_SUSP_RMRKS'), R('VSSL_CNTNRS')]
FUNCTIONS = ['SPSS2141', 'SPSS2143']
DISPATCH_JS = "var u = $v('P8722_CALL_URL'); if ($v('P8722_CALL_TARGET') === 'REDIRECT' && u) { apex.navigation.redirect(u); }"

DAS = [
    ('SEARCH', 'click', ('BUTTON', '8722:btn:SEARCH'), None, False, SEARCH_ACTIONS,
     'SRCH_BLK.SRCH_BTN.WHEN-BUTTON-PRESSED (Hijri dates, port, GO_BLOCK VSSL_CNTNRS = EXECUTE_QUERY)'),
    ('TO_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8722_TO_DT'), ('NOT_NULL', None), False,
     [FOS('FORMS_APX.CHECK_ERROR(SPSS8722.TO_DT_VALIDATION(P_FROM_DT => :P8722_FROM_DT, P_TO_DT => :P8722_TO_DT));',
          ['P8722_FROM_DT', 'P8722_TO_DT'])],
     'SRCH_BLK.TO_DT.WHEN-VALIDATE-ITEM (TO_DT < FROM_DT -> error)'),
    ('VSSL_CNTNRS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange',
     ('REGION', '8722:plug:VSSL_CNTNRS'), None, False,
     [dict(action='SET_VALUE', item='P8722_VC_ROW_ID', js=SEL('ROW_ID')),
      dict(action='SET_VALUE', item='P8722_DCLTN_TYPE', js=SEL('DCLTN_TYPE')),
      dict(action='SET_VALUE', item='P8722_SUSP_RMRKS', js=SEL('SUSP_RMRKS'))],
     'VSSL_CNTNRS.WHEN-NEW-RECORD-INSTANCE (PORTS_NAME.DCLTN_TYPE / SUSP_RMRKS of the current record)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [FOS(":P8722_FUNCTION_CODE := '%s';\nSPSS8722.CALL_FUNCTION(FUNCTION_CODE => '%s', P_VC_ROW_ID => :P8722_VC_ROW_ID, "
          "P_MODULE_ID => :P8722_MODULE_ID, APP_ID => :APP_ID, P_CALL_URL => :P8722_CALL_URL, "
          "P_CALL_TARGET => :P8722_CALL_TARGET);" % (code, code),
          ['P8722_VC_ROW_ID', 'P8722_MODULE_ID'], ['P8722_FUNCTION_CODE', 'P8722_CALL_URL', 'P8722_CALL_TARGET']),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU EXEC_FUNS -> EXEC_%s (TMPLT_MOD_CALL parameters)' % (code, code))
    for code in FUNCTIONS]

gen_common.load(globals(), 'body')


def header():
    return """-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8722/f345_spss8722.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8722.py, step 04), %s, form SPSS8722 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2, application 203530 (SPSS)
-- Standard    : CLAUDE.md 4b / 4c / 4d: static region SRCH_BLK + read-only grid VSSL_CNTNRS + static region
--               PORTS_NAME; side-menu functions as custom events; one-line calls into package SPSS8722 (version 001),
--               FORMS_APX. LOV_APX (060) unchanged. No search page, no LOV, no RDF / ARD.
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
        ('p_page_comment', src('SPSS8722.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8722.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-search" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">استعلامات الأشعة</div><div class="cg-hero-t">&P8722_HERO_TITLE.</div>'
            '<div class="cg-hero-d">حاويات البيانات المشتبه بها بالأشعة خلال الفترة</div></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS8722.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_SEARCH, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_SEARCH)), ('p_plug_name', q('البحث')), ('p_region_name', q('SRCH_BLK')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '10'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8722.SRCH_BLK (control block, declaration period) / spec 3'))]))
    A(button(PG, '8722:btn:SEARCH', R_SEARCH, 10, 'SRCH_BTN', 'بحث', 'fa-search', 'cg-b-search', 'DEFINED_BY_DA',
             'SPSS8722 SRCH_BLK.SRCH_BTN (WHEN-BUTTON-PRESSED: execute the query of VSSL_CNTNRS) / spec 3'))
    P_.extend(list_grid(PG, VC_GRID, None, None))
    nid(R_PORTS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PORTS)), ('p_plug_name', q('بيانات الحاوية المختارة')), ('p_region_name', q('PORTS_NAME')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '30'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8722.PORTS_NAME (control block, 1 row: SUSP_RMRKS, DCLTN_TYPE, PORT_NAME) / spec 3'))]))
    for i, it in enumerate(SEARCH_ITEMS, 1):
        A(page_item(PG, R_SEARCH, i * 10, it))
    for i, it in enumerate(PORTS_ITEMS, 1):
        A(page_item(PG, R_PORTS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq_, name, code, cond_, s in PROCESSES:
        A(process('8722:proc:%s:%s' % (point, name), seq_, point, name, code, cond_, 'SPSS8722 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_08722', '\n'.join(P_))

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
