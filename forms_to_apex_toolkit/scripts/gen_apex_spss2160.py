# -*- coding: utf-8 -*-
"""
gen_apex_spss2160.py - step 04: APEX 21.2 component export of SPSS2160 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS2160 (bill of lading endorsement requests, module title 'طلبات تجيير البوالص'): one single-record block
BILL_TRANSFORM_RQSTS. Requests are created outside the form (Tabadul); the form only decides them in four stages
(manifest section employee / head, central operations employee / manager; head office port 99 only). No side-menu
function (PU EXEC_FUNS / ADJ_FUNS are NULL). Page 2160 = hero + fetch-only Form region BILL_TRANSFORM_RQSTS (saved by
SPSS2160.PRE_UPDATE); search page 216001 = LOV form LOV_TRANSFORM_NBRS (REP_BTN: requests waiting for the user's role).
Cloned from scripts/gen_apex_spss7508.py on scripts/gen_common/.

Design: analysis/SPSS2160/SPSS2160_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS2160/f345_spss2160.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS2160/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss2160.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS2160'
PG, PG_SEARCH = 2160, 216001
PI = 'P2160_'
SHARED_BASE = 82160                # SPSS forms: 8 + form number
TITLE = 'طلبات تجيير البوالص'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call (None = static), columns, source
    ('LOV_TRANSFORM_REQ_STAT', lov_apx.call('REFERENCE_CODES', P_DOMAIN='TRANSFORM_REQ_STAT'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS (CG_REF_CODES TRANSFORM_REQ_STAT: 1 قيد المراجعه, 2 تمت الموافقة, 3 الطلب مرفوض)'),
]

REUSED_LOVS = []

MESSAGES = [  # ON-ERROR texts of the constraints of BILL_TRANSFORM_RQSTS; name, text, source (ORA code)
    ('TBILR_PK', cic_amsg.msg_get_text(6, 'Row exists already with same <p1>', 'PORT_CD,BILL_TRNSFRM_REQ_ISN'),
     'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
    ('TBILR_VB_FK', cic_amsg.msg_get_text(13, C13, 'مسلسل البوليصة,رقــم المنافـيـسـت, تار'),
     'BILL_TRANSFORM_RQSTS.ON-ERROR (ORA-02291)'),
    ('TBILR_SHAG_FK', cic_amsg.msg_get_text(13, C13, 'رقـم وكيل الشحن'), 'BILL_TRANSFORM_RQSTS.ON-ERROR (ORA-02291)'),
    ('TBILR_REP_FK', cic_amsg.msg_get_text(13, C13, ' رقم المعقب'), 'BILL_TRANSFORM_RQSTS.ON-ERROR (ORA-02291)'),
    ('TBILR_IMP_FK2', cic_amsg.msg_get_text(13, C13, ' المشتري'), 'BILL_TRANSFORM_RQSTS.ON-ERROR (ORA-02291)'),
    ('TBILR_IMP_FK', cic_amsg.msg_get_text(13, C13, ' البائع'), 'BILL_TRANSFORM_RQSTS.ON-ERROR (ORA-02291)'),
]

# ----------------------------------------------------------------------------- page 2160
R_XCS = '2160:plug:BILL_TRANSFORM_RQSTS'

LOCKED = '1 = 1'   # Forms query-only / display items (Insert / Update Allowed = false, or Enabled = false)

def stage(s):
    return "SPSS2160.STAGE_IS_READ_ONLY(P_STAGE => '%s', P_PAGE_PK => :P0_PAGE_PK, SSO_APP_USER => :SSO_APP_USER)" % s

def ro(name, label, span, newline=False, col=None, dt='VARCHAR2', s=None, **x):
    return (R_XCS, name, col, 'NATIVE_TEXT_FIELD', label, dt, newline, span,
            dict(locked=True, src=s or 'BILL_TRANSFORM_RQSTS.%s (%s)' % (name, 'database item, not enterable' if col
                                                                                else 'POST-QUERY, not a database item'), **x))

def decision(name, label, st, newline=False):
    return (R_XCS, name, name, 'NATIVE_SELECT_LIST', label, 'NUMBER', newline, 4,
            dict(req=True, lov='LOV_TRANSFORM_REQ_STAT', lov_null='NO', default='1', read_only=stage(st),
                 src='BILL_TRANSFORM_RQSTS.%s (List Item, Required, init 1; enterable only in the stage %s - PU '
                     'DISABLE_*_REGION / DISABLE_FULL_BLOCK)' % (name, st)))

ITEMS = [
    ro('PORT_NAME', 'الجمرك', 4, True),
    ro('BILL_TRNSFRM_REQ_ISN', 'رقـــــم الطلــــــب', 3, col='BILL_TRNSFRM_REQ_ISN', dt='NUMBER'),
    ro('TRNSFRM_REQ_DATE', 'تاريخه', 3, col='TRNSFRM_REQ_DATE', dt='DATE', mask='&GREGORIAN_DATE_FORMAT.'),
    (R_XCS, 'TRNSFORM_REQ_STATUS', 'TRNSFORM_REQ_STATUS', 'NATIVE_SELECT_LIST', 'حـالة الطلب', 'NUMBER', False, 2,
     dict(lov='LOV_TRANSFORM_REQ_STAT', lov_null='NO', default='1', locked=True,
          src='BILL_TRANSFORM_RQSTS.TRNSFORM_REQ_STATUS (List Item, Enabled = false; set by PU DECISION_STAGING)')),
    ro('SHPG_AGNT_NBR', 'رقـم وكيل الشحن', 3, True, col='SHPG_AGNT_NBR', dt='NUMBER'),
    ro('REP_NBR', 'رقم المعقب', 3, col='REP_NBR', dt='NUMBER'),
    ro('SALES_IMPR_NBR', 'البائع', 3, True, col='SALLER_IMPR_NBR', dt='NUMBER'),
    ro('SALLER_CR', 'سجل تجاري', 3),
    ro('SALES_IMPR_NAME', 'اسم البائع', 6),
    ro('BUYER_IMPR_NBR', 'المشتري', 3, True, col='BUYER_IMPR_NBR', dt='NUMBER'),
    ro('BUYER_CR', 'سجل تجارى', 3),
    ro('BUYER_IMPR_NAME', 'اسم المشتري', 6),
    ro('BL_SEQ', 'مسلسل البوليصة', 2, True, col='BL_SEQ', dt='NUMBER'),
    ro('BL_NBR', 'رقم البوليصة', 3),
    ro('MFST_NBR', 'رقــم المنافـيـسـت', 2, col='MFST_NBR', dt='NUMBER'),
    ro('MFST_DT', 'تاريخه', 2, s='BILL_TRANSFORM_RQSTS.MFST_DT (Hijri CGSO$HDATE_ARB_DO, not enterable: shown as Hijri text '
                                 'by POST-QUERY, not written back)'),
    ro('MFST_TYPE', 'نوع المانفيست', 1, col='MFST_TYPE', dt='NUMBER'),
    ro('MFST_TYPE_NAME', 'وصف النوع', 2),
    ro('SECURITY_EMP', 'موظف قسم المنافيست', 3, True, col='SECURITY_EMP',
       s='BILL_TRANSFORM_RQSTS.SECURITY_EMP (SET_ITEM_PROPERTY ENABLED FALSE in every branch; current user by POST-QUERY)'),
    ro('SECURITY_EMP_NAME', 'اسم الموظف', 5),
    decision('SECURITY_DECISION_EMP', 'قرار موظف قسم المنافيست', 'SEC_EMP'),
    ro('SECURITY_MNGR', 'رئيس قـسم المنافيست', 3, True, col='SECURITY_MNGR',
       s='BILL_TRANSFORM_RQSTS.SECURITY_MNGR (Enabled = false by SET_ITEM_PROPERTY; current user by POST-QUERY)'),
    ro('SECURITY_MNGR_NAME', 'اسم رئيس القسم', 5),
    decision('SECURITY_DECISION_MNGR', 'قرار رئيس قسم المنافيست', 'SEC_MGR'),
    (R_XCS, 'REJECT_REASON_SECURITY', None, 'NATIVE_TEXT_FIELD', 'سبب الرفـض', 'VARCHAR2', True, 8,
     dict(maxlen=60, read_only=stage('SECURITY'),
          src='BILL_TRANSFORM_RQSTS.REJECT_DESCRIPTION_SECURITY (not a database item; enterable when a manifest section '
              'decision is 3 - WHEN-LIST-CHANGED; saved into REJECT_DESCRIPTION by PRE-UPDATE)')),
    ro('SECURITY_DECISION_DATE', 'تاريخ قرار قسم المنافيست', 4, col='SECURITY_DECISION_MGR_DATE', dt='DATE',
       mask='&GREGORIAN_DATE_FORMAT.'),
    ro('FINANCIAL_EMP', 'موظف العمليات المركزيه', 3, True, col='FINANCIAL_EMP',
       s='BILL_TRANSFORM_RQSTS.FINANCIAL_EMP (Enabled = false by SET_ITEM_PROPERTY; current user by POST-QUERY)'),
    ro('FINANCIAL_EMP_NAME', 'اسم الموظف', 5),
    decision('FINANCIAL_DECISION_EMP', 'قرار موظف العمليات المركزية', 'FIN_EMP'),
    ro('FINANCIAL_MNGR', 'مـديـر العمـليات المركزيـة', 3, True, col='FINANCIAL_MNGR',
       s='BILL_TRANSFORM_RQSTS.FINANCIAL_MNGR (Enabled = false by SET_ITEM_PROPERTY; current user by POST-QUERY)'),
    ro('FINANCIAL_MGR_NAME', 'اسم المدير', 5),
    decision('FINANCIAL_DECISION_MNGR', 'قرار مـدير العمليـات المركزية', 'FIN_MGR'),
    (R_XCS, 'REJECT_REASON_FINANCE', None, 'NATIVE_TEXT_FIELD', 'سبب الرفـض', 'VARCHAR2', True, 8,
     dict(maxlen=60, read_only=stage('FINANCE'),
          src='BILL_TRANSFORM_RQSTS.REJECT_DESCRIPTION_FINANCE (not a database item; enterable when a central operations '
              'decision is 3 - WHEN-LIST-CHANGED; saved into REJECT_DESCRIPTION by PRE-UPDATE)')),
    ro('FINANCIAL_DECISION_DATE', 'تاريخ قرار العمليات المركزية', 4, col='FINANCIAL_DECISION_MGR_DATE', dt='DATE',
       mask='&GREGORIAN_DATE_FORMAT.'),
    (R_XCS, 'WAITING_MESSAGE', None, 'NATIVE_DISPLAY_ONLY', 'تنبيه', 'VARCHAR2', True, 12,
     dict(display_when=':P2160_WAITING_MESSAGE IS NOT NULL',
          src='POST-QUERY STR.DISPALERT ERROR texts ("المعاملة في انتظار ...") shown on the page (spec D2)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_XCS, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'BILL_TRANSFORM_RQSTS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_XCS, 'PORT_CD', 'PORT_CD', 'NUMBER', 'Y', None, 'BILL_TRANSFORM_RQSTS.PORT_CD (no canvas)'),
    (R_XCS, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_XCS, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]

PERSISTENT_HIDDEN = set()

FORM_DML = "'DML'"   # marker: Process form (NATIVE_FORM_DML) - not used: PRE_UPDATE writes the row (spec D3)

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"

POST_QUERY = ('SPSS2160.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, '
              'P_PORT_NAME => :P2160_PORT_NAME, P_MFST_TYPE_NAME => :P2160_MFST_TYPE_NAME, P_MFST_DT => :P2160_MFST_DT, '
              'P_SALES_IMPR_NAME => :P2160_SALES_IMPR_NAME, P_SALLER_CR => :P2160_SALLER_CR, '
              'P_BUYER_IMPR_NAME => :P2160_BUYER_IMPR_NAME, P_BUYER_CR => :P2160_BUYER_CR, P_BL_NBR => :P2160_BL_NBR, '
              'P_SECURITY_EMP => :P2160_SECURITY_EMP, P_SECURITY_MNGR => :P2160_SECURITY_MNGR, '
              'P_FINANCIAL_EMP => :P2160_FINANCIAL_EMP, P_FINANCIAL_MNGR => :P2160_FINANCIAL_MNGR, '
              'P_SECURITY_EMP_NAME => :P2160_SECURITY_EMP_NAME, P_SECURITY_MNGR_NAME => :P2160_SECURITY_MNGR_NAME, '
              'P_FINANCIAL_EMP_NAME => :P2160_FINANCIAL_EMP_NAME, P_FINANCIAL_MGR_NAME => :P2160_FINANCIAL_MGR_NAME, '
              'P_REJECT_REASON_SECURITY => :P2160_REJECT_REASON_SECURITY, '
              'P_REJECT_REASON_FINANCE => :P2160_REJECT_REASON_FINANCE, P_WAITING_MESSAGE => :P2160_WAITING_MESSAGE);')

PRE_UPDATE = ('SPSS2160.PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, SSO_APP_USER => :SSO_APP_USER, '
              'P_SECURITY_DECISION_EMP => :P2160_SECURITY_DECISION_EMP, P_SECURITY_DECISION_MNGR => :P2160_SECURITY_DECISION_MNGR, '
              'P_FINANCIAL_DECISION_EMP => :P2160_FINANCIAL_DECISION_EMP, '
              'P_FINANCIAL_DECISION_MNGR => :P2160_FINANCIAL_DECISION_MNGR, '
              'P_REJECT_REASON_SECURITY => :P2160_REJECT_REASON_SECURITY, '
              'P_REJECT_REASON_FINANCE => :P2160_REJECT_REASON_FINANCE);')

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS2160.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of BILL_TRANSFORM_RQSTS, URL-safe from page 216001)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P2160_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P2160_MODULE_ID, FORM_NAME => 'SPSS2160');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 25, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS2160.WHEN_NEW_FORM_INSTANCE(SSO_APP_USER => :SSO_APP_USER, P_PORT_NAME => :P2160_PORT_NAME);', None,
     'FORM.WHEN-NEW-FORM-INSTANCE (port name, user allowed - spec D1)', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P2160_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form BILL_TRANSFORM_RQSTS', FORM_INIT, None, 'block BILL_TRANSFORM_RQSTS fetch',
     None, R_XCS),
    ('BEFORE_HEADER', 50, 'POST-QUERY', POST_QUERY, RECORD, 'BILL_TRANSFORM_RQSTS.POST-QUERY', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P2160_MODULE_ID, P_HERO_TITLE => :P2160_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 10, 'PRE-INSERT / PRE-DELETE', 'SPSS2160.REFUSE_INSERT_DELETE(P_REQUEST => :REQUEST);',
     CREATE + ' OR ' + DELETE_, 'DISABLE_FULL_BLOCK (Insert / Delete Allowed = false) + ON-ERROR FRM-40508 / 40510', None, None),
    ('AFTER_SUBMIT', 20, 'PRE-UPDATE', PRE_UPDATE, SAVE_ + ' AND ' + RECORD,
     'BILL_TRANSFORM_RQSTS.PRE-UPDATE + PU DECISION_STAGING + update of the record (TOOLBAR.SAVE / KEY-F5 COMMIT) - spec D3',
     SAVED, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P2160_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

VALIDATIONS = []   # the decision lists have no NULL entry; reject reasons are checked by PRE_UPDATE (Forms PRE-UPDATE)

COMPUTATIONS = []

SEARCH_SQL = '\n'.join([
    '-- LOV form LOV_TRANSFORM_NBRS: requests under review (status 1) waiting for the decision of the user\'s role',
    '-- (:GLOBAL.EMP_SEC / MNGR_SEC / FIN_EMP / FIN_MNGR = SPSS2160.USER_ROLE). ORDER BY TRNSFRM_REQ_DATE DESC dropped',
    '-- (search pages have no sorting). One optional search text over every shown column.',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(btr.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               btr.bill_trnsfrm_req_isn, TO_CHAR(btr.trnsfrm_req_date, :GREGORIAN_DATE_FORMAT) AS trnsfrm_req_date,',
    '               se.rv_meaning AS security_decision_emp_desc, sm.rv_meaning AS security_decision_mngr_desc,',
    '               fe.rv_meaning AS financial_decision_emp_desc, fm.rv_meaning AS financial_decision_mngr_desc,',
    '               st.rv_meaning AS trnsform_req_status_desc',
    '          FROM bill_transform_rqsts btr, cg_ref_codes se, cg_ref_codes sm, cg_ref_codes fe, cg_ref_codes fm, cg_ref_codes st',
    "         WHERE se.rv_domain (+) = 'TRANSFORM_REQ_STAT' AND se.rv_low_value (+) = TO_CHAR(btr.security_decision_emp)",
    "           AND sm.rv_domain (+) = 'TRANSFORM_REQ_STAT' AND sm.rv_low_value (+) = TO_CHAR(btr.security_decision_mngr)",
    "           AND fe.rv_domain (+) = 'TRANSFORM_REQ_STAT' AND fe.rv_low_value (+) = TO_CHAR(btr.financial_decision_emp)",
    "           AND fm.rv_domain (+) = 'TRANSFORM_REQ_STAT' AND fm.rv_low_value (+) = TO_CHAR(btr.financial_decision_mngr)",
    "           AND st.rv_domain (+) = 'TRANSFORM_REQ_STAT' AND st.rv_low_value (+) = TO_CHAR(btr.trnsform_req_status)",
    '           AND btr.trnsform_req_status = 1',
    "           AND (   btr.security_decision_emp = SPSS2160.USER_ROLE('SEC_EMP', :SSO_APP_USER)",
    "                OR (btr.security_decision_mngr = SPSS2160.USER_ROLE('SEC_MGR', :SSO_APP_USER)",
    '                    AND btr.security_decision_emp <> 1)',
    "                OR (btr.financial_decision_emp = SPSS2160.USER_ROLE('FIN_EMP', :SSO_APP_USER)",
    '                    AND btr.security_decision_mngr <> 1 AND btr.security_decision_emp <> 1)',
    "                OR (btr.financial_decision_mngr = SPSS2160.USER_ROLE('FIN_MGR', :SSO_APP_USER)",
    '                    AND btr.financial_decision_emp <> 1 AND btr.security_decision_mngr <> 1',
    '                    AND btr.security_decision_emp <> 1))) x',
    " WHERE (:P216001_SEARCH IS NULL OR INSTR(UPPER(x.bill_trnsfrm_req_isn || '|' || x.trnsfrm_req_date || '|' ||",
    "                   x.security_decision_emp_desc || '|' || x.security_decision_mngr_desc || '|' ||",
    "                   x.financial_decision_emp_desc || '|' || x.financial_decision_mngr_desc),",
    "                   UPPER(TRIM(:P216001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('BILL_TRNSFRM_REQ_ISN', 'رقم طلب التجيير', 'NUMBER', 'link'),
    ('TRNSFRM_REQ_DATE', 'تاريخ الطلب', 'VARCHAR2', 'text'),
    ('SECURITY_DECISION_EMP_DESC', 'موظف الأمن', 'VARCHAR2', 'text'),
    ('SECURITY_DECISION_MNGR_DESC', 'رئيس قسم الأمن', 'VARCHAR2', 'text'),
    ('FINANCIAL_DECISION_EMP_DESC', 'موظف العمليات المركزيه', 'VARCHAR2', 'text'),
    ('FINANCIAL_DECISION_MNGR_DESC', 'مدير العمليات المركزيه', 'VARCHAR2', 'text'),
    ('TRNSFORM_REQ_STATUS_DESC', 'حالة طلب التجيير', 'VARCHAR2', 'text')]

FUNCTIONS = []   # PU EXEC_FUNS / ADJ_FUNS are NULL: no side-menu function

def reject_da(n, item, target, s):
    return (n, '%s WHEN-LIST-CHANGED' % item, 'change', ('ITEM', 'P2160_' + item), ('EQUALS', '3'), True,
            [dict(action='UNLOCK', items='P2160_' + target),
             dict(action='LOCK', items='P2160_' + target, result='FALSE')],
            'BILL_TRANSFORM_RQSTS.%s.WHEN-LIST-CHANGED (%s)' % (item, s))

DAS = [  # (n, name, event, selection, condition, init, actions, source) - n is dropped by main_page
    reject_da(1, 'SECURITY_DECISION_EMP', 'REJECT_REASON_SECURITY', 'value 3: reject reason enterable; date by PRE-UPDATE'),
    reject_da(2, 'SECURITY_DECISION_MNGR', 'REJECT_REASON_SECURITY', 'value 3: reject reason enterable; date by PRE-UPDATE'),
    reject_da(3, 'FINANCIAL_DECISION_EMP', 'REJECT_REASON_FINANCE', 'value 3: reject reason enterable; date by PRE-UPDATE'),
    reject_da(4, 'FINANCIAL_DECISION_MNGR', 'REJECT_REASON_FINANCE', 'value 3: reject reason enterable; date by PRE-UPDATE'),
]
DAS = [d[1:] for d in DAS]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

def form_region_child(key, name, sid, seq, table, edit_ops, comment):
    """native Form region (as gen_apex_spss4200.form_region_child)"""
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)),
         ('p_query_type', q('TABLE')), ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
         ('p_is_editable', 'true'), ('p_edit_operations', q(edit_ops)),
         ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
         ('p_plug_comment', src(comment))]
    return call('create_page_plug', p)

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS2160/f345_spss2160.sql
-- Generated by: Claude Code (scripts/gen_apex_spss2160.py, step 04) from
--               analysis/SPSS2160/SPSS2160_apex_page_spec.md, %s, form SPSS2160 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: native Form region on BILL_TRANSFORM_RQSTS
--               (key ROWID, insert only, one record per page) + search page 216001, no side-menu
--               function, one-line calls into package SPSS2160 (version 001),
--               FORMS_APX.
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 2160 (main), 216001 (search).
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

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS2160.fmb (canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS2160.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-list-ul" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">البوالص</div><div class="cg-hero-t">&P2160_HERO_TITLE.</div>'
            '<div class="cg-hero-d">قرارات قسم المنافيست والعمليات المركزية على طلبات تجيير البوالص</div></div></div></div>')
    nid('2160:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('2160:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('BILL_TRANSFORM_RQSTS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS2160.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_XCS, 'طلب التجيير', 'BILL_TRANSFORM_RQSTS', 10, 'BILL_TRANSFORM_RQSTS', 'u',
                        'SPSS2160.BILL_TRANSFORM_RQSTS (single record, fetch only: saved by process PRE-UPDATE; base table '
                        'BILL_TRANSFORM_RQSTS, update only; key mode ROWID) / spec 3'))
    nid('2160:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('2160:branch:STAY')), ('p_branch_name', q('SPSS2160 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:2160:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the request after COMMIT (P0_PAGE_PK kept) / spec 8'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a not in ('src', 'locked')})
        text_ = page_item(PG, region, seq, it, form_region=True)
        if x.get('locked'):   # Enabled = false: locked, still submitted (CLAUDE.md 3l)
            text_ = text_.replace("\n,p_is_persistent=>", "\n,p_tag_attributes=>%s\n,p_is_persistent=>"
                                  % q('readonly tabindex="-1" style="pointer-events:none"'), 1)
        A(text_)
    seq = 1000
    for region, name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(col == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '2160:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS2160 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS2160 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        elif False:
            A(process(key, seq, point, name, None, cond, 'SPSS2160 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit('')), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS2160 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_02160', '\n'.join(P_))

def search_page_block():
    P_ = []
    A = P_.append
    pg = PG_SEARCH
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM + '_SEARCH')), ('p_alias', q(FORM + '-SEARCH')),
        ('p_page_mode', q('MODAL')), ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('800')),
        ('p_dialog_width', q('1800')), ('p_protection_level', q('C')), ('p_first_item', q('AUTO_FIRST_ITEM')),
        ('p_page_comment', src('SPSS2160 every row of BILL_TRANSFORM_RQSTS (block without WHERE) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('طلبات تجيير البوالص في انتظار الرد')),
        ('p_region_name', q('BILL_TRANSFORM_RQSTS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('BILL_TRANSFORM_RQSTS query criteria as one search text / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='BILL_TRANSFORM_RQSTS_SEARCH', title='طلبات التجيير', seq=20, uid='216001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL, items='P216001_SEARCH', cols=SEARCH_COLUMNS,
             src='BILL_TRANSFORM_RQSTS (LOV form LOV_TRANSFORM_NBRS: requests waiting for the user\'s decision); one search text over all columns')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:2160:&SESSION.::&DEBUG.:2160:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P216001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: BILL_TRANSFORM_RQSTS LOV_TRANSFORM_NBRS query criteria as one text')))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of BILL_TRANSFORM_RQSTS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS2160 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'BILL_TRANSFORM_RQSTS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P216001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'BILL_TRANSFORM_RQSTS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P216001_SEARCH'))], refresh],
             'BILL_TRANSFORM_RQSTS new search criteria / spec 3')]:
        nid(ek, 8)
        A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(seq))] + trig + extra
               + [('p_da_event_comment', src(s))]))
        for i, a in enumerate(acts, 1):
            nid('%s:%d' % (ek, i * 10), 9)
            A(call('create_page_da_action', [('p_id', ref('%s:%d' % (ek, i * 10))), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                             ('p_action_sequence', str(i * 10)), ('p_execute_on_page_init', q('N'))] + a))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%d' % pg, '\n'.join(P_))

def gen():
    out = [header()]
    W = out.append
    out.extend(shared_components())
    W(main_page())
    W(search_page_block())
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS2160', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS2160', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
