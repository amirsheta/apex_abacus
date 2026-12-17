# -*- coding: utf-8 -*-
"""
gen_apex_spss7610.py - step 04: APEX 21.2 component export of SPSS7610 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS7610 (link with the port community, شاشة الربط مع مجتمع الموانىء, module 10049): vessel pre-arrival record
PC_VSL_PRE_ARVLS (query only; Forms tab canvas CG$TAB_1 with 2 pages) and its port community details in the tab canvas
CG$M_TAB_1 (11 pages, one block each). Layout: page 7610 = hero + query-only Form region PC_VSL_PRE_ARVLS (key ROWID)
+ Tabs Container CG_TAB_1 (master items) + Tabs Container CG_M_TAB_1 with 10 read-only grids and the editable grid
PC_VSL_APRVLS (insert / update only after the side-menu function APPROV_PC_VSL_OPRTN); search page 761001.
Cloned from scripts/gen_apex_spss7505.py (search page of gen_apex_spss7503.py, editable grid of gen_apex_spss7507.py;
shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS7610/SPSS7610_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS7610/f345_spss7610.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS7610/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss7610.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS7610'
PG, PG_SEARCH = 7610, 761001
PI = 'P7610_'
SHARED_BASE = 87610                # SPSS forms: 8 + form number
TITLE = 'شاشة الربط مع مجتمع الموانىء'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('LOV_PC_VSL_STRT_ACTN_RQST_CD', lov_apx.call('REFERENCE_CODES', P_DOMAIN='PC_VSL_STRT_ACTN_RQST_CD'), None,
     'PU CGDV$POPULATE_DYNAMIC_LISTS (list item PC_VSL_APRVLS.START_ACT_RQST from CG_REF_CODES PC_VSL_STRT_ACTN_RQST_CD)'),
]

REUSED_LOVS = []

MESSAGES = [  # ON-ERROR texts of the constraints of the table written here; name, text, source (ORA code)
    ('PCA_PK', cic_amsg.msg_get_text(6, 'Row exists already with same <p1>', 'Port Cd,Doc Ref No'),
     'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
]

# ----------------------------------------------------------------------------- page 7610
R_M, R_T1, R_T1P1, R_T1P2 = '7610:plug:PC_VSL_PRE_ARVLS', '7610:plug:CG_TAB_1', '7610:plug:CG_TAB_PAGE_1', '7610:plug:CG_TAB_PAGE_2'
R_TABS = '7610:plug:CG_M_TAB_1'
R_MSG = '7610:plug:PAGE_MESSAGE'
R_APRVLS = '7610:plug:PC_VSL_APRVLS'
DATE_MASK = '&GREGORIAN_DATETIME_FORMAT.'   # common Gregorian date + time format (FORMS_APX 008, user 2026-12-10)
EDITABLE = "NVL(:P7610_APPROVAL_MODE, 'N') = 'Y'"

S_ = 'PC_VSL_PRE_ARVLS.'
# items in canvas order: region, name, column, type, label, data type, newline, span, extra
MASTER_ITEMS = [
    (R_M, 'PORT_CD', 'PORT_CD', 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', 'NUMBER', True, 2, dict(src=S_ + 'PORT_CD')),
    (R_M, 'SDP_PORT_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم الجمرك', None, False, 4,
     dict(src=S_ + 'SDP_PORT_NAME (non-database, SD_PORTS - POST-QUERY CGFK$QRY_PC_VSL_PRE_ARVLS_PVPR)')),
    (R_M, 'DOC_REF_NO', 'DOC_REF_NO', 'NATIVE_DISPLAY_ONLY', 'رقم الوثيقة', 'VARCHAR2', False, 3, dict(src=S_ + 'DOC_REF_NO')),
    (R_T1P1, 'CALL_SIGN', 'CALL_SIGN', 'NATIVE_DISPLAY_ONLY', 'نداء الإشارة', 'VARCHAR2', True, 3, dict(src=S_ + 'CALL_SIGN')),
    (R_T1P1, 'VSSL_IMO_NO', 'VSSL_IMO_NO', 'NATIVE_DISPLAY_ONLY', 'رقم السفينة الدولي', 'VARCHAR2', False, 3,
     dict(src=S_ + 'VSSL_IMO_NO')),
] + [
    (R_T1P1, n, None, 'NATIVE_TEXT_FIELD', l, None, nl, sp,
     dict(src=S_ + n + ' (non-database, PC_VSL_INFO - LOV CGFK$PC_VSL_PRE_ARVLS_PVI_VSSL; POST QUERY - spec D2)'))
    for n, l, nl, sp in [
        ('PVI_VSSL_NATIONALITY', 'جنسية السفينة', False, 3), ('PVI_VSSL_ENG_NAME', 'اسم السفينة E', True, 6),
        ('PVI_VSSL_ARB_NAME', 'اسم السفينة عربي', False, 6), ('PVI_VSSL_TYPE', 'نوع السفينة', True, 3),
        ('PVI_OWNER_TENANT', 'المالك/المستأجر', False, 6), ('PVI_LENGTH_OVERALL', 'طول السفينة الكلي', False, 3),
        ('PVI_MAX_DRAFT', 'عمق غاطس السفينة', True, 3), ('PVI_GROSS_REG_TNAGE', 'الطنية القائمة', False, 3),
        ('PVI_NET_REG_TNAGE', 'الطنية الصافية', False, 3), ('PVI_DEAD_WT_TNAGE', 'الطنية الساكنة', False, 3),
        ('PVI_SECURITY_LVL', 'مستوى الامن', True, 3), ('PVI_NO_OF_HATCHES', 'عدد العنابر', False, 3),
        ('PVI_HATCH_DISTRIBUTION', 'توزيع العنابر', False, 6)]
] + [
    (R_T1P2, 'ETA_DT', 'ETA_DT', 'NATIVE_DISPLAY_ONLY', 'وقت الوصول المتوقع', 'DATE', True, 3,
     dict(mask=DATE_MASK, src=S_ + 'ETA_DT')),
    (R_T1P2, 'ETD_DT', 'ETD_DT', 'NATIVE_DISPLAY_ONLY', 'وقت المغادرة المتوقع', 'DATE', False, 3,
     dict(mask=DATE_MASK, src=S_ + 'ETD_DT')),
    (R_T1P2, 'ARRIVAL_DRAFT', 'ARRIVAL_DRAFT', 'NATIVE_DISPLAY_ONLY', 'عمق الغاطس عند الوصول', 'VARCHAR2', False, 3,
     dict(src=S_ + 'ARRIVAL_DRAFT')),
    (R_T1P2, 'MARINE_AGENT_NAME', 'MARINE_AGENT_NAME', 'NATIVE_DISPLAY_ONLY', 'الوكيل الملاحي', 'VARCHAR2', True, 6,
     dict(src=S_ + 'MARINE_AGENT_NAME')),
]

POST_QUERY_ITEMS = ['SDP_PORT_NAME'] + [r[1] for r in MASTER_ITEMS if r[1].startswith('PVI_')]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_M, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'PC_VSL_PRE_ARVLS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_M, 'APPROVAL_MODE', None, None, 'Y', 'N', 'PU EXEC_FUNS (PC_VSL_APRVLS insert / update allowed; Y only in the URL '
                                                'of the function APPROV_PC_VSL_OPRTN, Per Request - spec D4)'),
    (R_M, 'PAGE_MESSAGE', None, None, 'Y', None, 'information texts of the page load (shown in PAGE_MESSAGE)'),
    (R_M, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION)'),
    (R_M, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of a function'),
    (R_M, 'CALL_URL', None, None, 'N', None, 'URL of a function (FOS SPSS7610.CALL_FUNCTION)'),
    (R_M, 'CALL_TARGET', None, None, 'N', None, 'how to run the function'),
    (R_M, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS7610.ADJ_FUNS)'),
    (R_M, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_M, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]

PERSISTENT_HIDDEN = {'PAGE_MESSAGE'}

def detail(table, alias, cols):
    return '\n'.join([
        '-- block %s of the record (relation CGFK$..._PVPR_FK: PORT_CD + DOC_REF_NO). No ORDER BY.' % table.upper(),
        'SELECT ROWIDTOCHAR(%s.ROWID) AS row_id, %s' % (alias, cols),
        '  FROM pc_vsl_pre_arvls pvpr, %s %s' % (table, alias),
        ' WHERE pvpr.ROWID = CHARTOROWID(:P0_PAGE_PK)',
        '   AND %s.port_cd = pvpr.port_cd AND %s.doc_ref_no = pvpr.doc_ref_no' % (alias, alias)])

def dt(alias, c):
    return "TO_CHAR(%s.%s, :GREGORIAN_DATETIME_FORMAT) AS %s" % (alias, c, c)

DOCS_SQL = detail('pc_vsl_docs', 'pvd',
                  'pvd.item_seq,\n       (SELECT rc.rv_meaning FROM cg_ref_codes rc WHERE rc.rv_domain = \'PC_VSL_DOC_TYPES\''
                  '\n           AND rc.rv_low_value = TO_CHAR(pvd.doc_type)) AS doc_type, pvd.file_name, pvd.file_path')
CARGO_SQL = detail('pc_vsl_cargo_dtls', 'pvcd', 'pvcd.item_seq, pvcd.qnty, pvcd.cargo_spec_type, pvcd.cargo_desc')
CREWS_SQL = detail('pc_vsl_crews', 'pvc', 'pvc.item_seq, pvc.crew_count, pvc.nationality')
PIER_SQL = detail('pc_vsl_pier_assigns', 'pvpa', 'pvpa.item_seq, pvpa.port_contractor, %s,\n       pvpa.pier1, pvpa.pier2, '
                  'pvpa.pier3, pvpa.pier4' % dt('pvpa', 'estmt_dock_dt'))
ARVL_SQL = detail('pc_vsl_actl_arvls', 'pvaa', ',\n       '.join(dt('pvaa', c) for c in (
    'first_call_dt', 'actl_arvl_dt', 'anchor_inr_dt', 'anchor_out_dt')) + ', pvaa.pilot_name,\n       ' + ', '.join(
    dt('pvaa', c) for c in ('pilot_dprt_dt', 'pilot_on_board_dt', 'vsl_on_pier_dt', 'pilot_left_dt')))
ARVL_RMRKS_SQL = detail('pc_vsl_arvl_rmrks', 'pvar', 'pvar.item_seq, pvar.remark')
CMPLT_SQL = detail('pc_vsl_cmplt_crtfcts', 'pvcc', '%s, %s,\n       pvcc.file_path, pvcc.complt_crtfct_file' % (
    dt('pvcc', 'start_actn_dt'), dt('pvcc', 'end_actn_dt')))
CLRNC_SQL = detail('pc_vsl_clrnc_crtfcts', 'pvcr', 'pvcr.complt_crtfct_file, pvcr.file_path')
DPRL_SQL = detail('pc_vsl_actl_dprls', 'pcad', 'pcad.pilot_name, pcad.no_of_tugs,\n       ' + ',\n       '.join(
    dt('pcad', c) for c in ('actl_dprl_dt', 'last_call_dt', 'vsl_on_pier_dt', 'anchor_out_dt', 'anchor_inr_dt')))
DPRL_RMRKS_SQL = detail('pc_vsl_dprl_rmrks', 'pcdr', 'pcdr.item_seq, pcdr.remark')
APRVLS_SQL = detail('pc_vsl_aprvls', 'pca', 'pca.govr_agency_name, pca.start_act_rqst, pca.remark')

T, PK, V = 'text', 'pk', 'VARCHAR2'
N = 'NUMBER'
def grid(block, title, n, sql, cols, empty, s):
    return dict(key='7610:plug:' + block, block=block, title=title, seq=n * 10, parent=R_TABS,
                uid='76100000%02d10' % n, sql=sql, items='', empty=empty, cols=[('ROW_ID', None, V, PK)] + cols,
                src='SPSS7610.%s (query only, tab page CG$M_TAB_1_PAGE_%d%s)' % (block, n, s))
GRIDS = [
    grid('PC_VSL_DOCS', 'الوثائق والشهادات', 1, DOCS_SQL,
         [('ITEM_SEQ', 'المسلسل', N, T), ('DOC_TYPE', 'نوع الوثيقة', V, T), ('FILE_NAME', 'اسم الملف', V, T),
          ('FILE_PATH', 'مسار الملف', V, T)], 'لا توجد وثائق',
         '; DOC_TYPE list item = CG_REF_CODES PC_VSL_DOC_TYPES meaning; B1 HOST explorer.exe = path + file shown - spec D3'),
    grid('PC_VSL_CARGO_DTLS', 'المعدات والبضائع', 2, CARGO_SQL,
         [('ITEM_SEQ', 'التسلسل', N, T), ('QNTY', 'كمية البضاعة', N, T), ('CARGO_SPEC_TYPE', 'نوع البضاعة', V, T),
          ('CARGO_DESC', 'وصف البضاعة', V, T)], 'لا توجد بضائع', ''),
    grid('PC_VSL_CREWS', 'معلومات الطاقم', 3, CREWS_SQL,
         [('ITEM_SEQ', 'التسلسل', N, T), ('CREW_COUNT', 'عدد الطاقم', N, T), ('NATIONALITY', 'جنسية الطاقم', V, T)],
         'لا توجد بيانات طاقم', ''),
    grid('PC_VSL_PIER_ASSIGNS', 'الترصيف', 4, PIER_SQL,
         [('ITEM_SEQ', 'التسلسل', N, T), ('PORT_CONTRACTOR', 'مشغل الميناء', V, T),
          ('ESTMT_DOCK_DT', 'الوقت المتوقع للترصيف', V, T), ('PIER1', 'الرصيف الأول', V, T), ('PIER2', 'الرصيف الثاني', V, T),
          ('PIER3', 'الرصيف الثالث', V, T), ('PIER4', 'الرصيف الرابع', V, T)], 'لا توجد بيانات ترصيف', ''),
    grid('PC_VSL_ACTL_ARVLS', 'الوصول الفعلي', 5, ARVL_SQL,
         [('FIRST_CALL_DT', 'تاريخ النداء الاول', V, T), ('ACTL_ARVL_DT', 'تاريخ الوصول', V, T),
          ('ANCHOR_INR_DT', 'وقت الدخول للمخطاف د', V, T), ('ANCHOR_OUT_DT', 'وقت الخروج خ', V, T),
          ('PILOT_NAME', 'اسم المرشد', V, T), ('PILOT_DPRT_DT', 'مغادرة المرشد', V, T),
          ('PILOT_ON_BOARD_DT', 'تاريخ صعود المرشد', V, T), ('VSL_ON_PIER_DT', 'تاريخ الوقوف', V, T),
          ('PILOT_LEFT_DT', 'تاريخ مغادرة المرشد', V, T)], 'لا توجد بيانات وصول فعلي', '; one-record block'),
    grid('PC_VSL_ARVL_RMRKS', 'ملاحظات الوصول', 6, ARVL_RMRKS_SQL,
         [('ITEM_SEQ', 'تسلسل', N, T), ('REMARK', 'ملاحظات', V, T)], 'لا توجد ملاحظات وصول',
         '; detail of PC_VSL_ACTL_ARVLS by the same key PORT_CD + DOC_REF_NO'),
    grid('PC_VSL_CMPLT_CRTFCTS', 'شهادة إنتهاء الشحن والتفريغ', 7, CMPLT_SQL,
         [('START_ACTN_DT', 'تاريخ بدء العمليات على السفينة', V, T), ('END_ACTN_DT', 'تاريخ إنتهاء العمليات على السفينة', V, T),
          ('FILE_PATH', 'شهادة إنتهاء الشحن والتفريغ', V, T), ('COMPLT_CRTFCT_FILE', 'اسم الملف', V, T)],
         'لا توجد شهادة إنتهاء', '; one-record block'),
    grid('PC_VSL_CLRNC_CRTFCTS', 'تصريح المغادرة', 8, CLRNC_SQL,
         [('COMPLT_CRTFCT_FILE', 'اسم الملف', V, T), ('FILE_PATH', 'مسار الملف', V, T)], 'لا يوجد تصريح مغادرة',
         '; one-record block; B1 HOST explorer.exe = path + file shown - spec D3'),
    grid('PC_VSL_ACTL_DPRLS', 'المغادرة الفعلية', 9, DPRL_SQL,
         [('PILOT_NAME', 'اسم المرشد', V, T), ('NO_OF_TUGS', 'عدد القاطرات', N, T),
          ('ACTL_DPRL_DT', 'وقت المغادرة الفعلي', V, T), ('LAST_CALL_DT', 'تاريخ النداء الأخير', V, T),
          ('VSL_ON_PIER_DT', 'تاريخ مغادرة الرصيف', V, T), ('ANCHOR_OUT_DT', 'تاريخ الدخول للمخطاف خ', V, T),
          ('ANCHOR_INR_DT', 'تاريخ الدخول المخطاف د', V, T)], 'لا توجد بيانات مغادرة فعلية', '; one-record block'),
    grid('PC_VSL_DPRL_RMRKS', 'ملاحظات المغادرة', 10, DPRL_RMRKS_SQL,
         [('ITEM_SEQ', 'مسلسل', N, T), ('REMARK', 'ملاحظات', V, T)], 'لا توجد ملاحظات مغادرة',
         '; detail of PC_VSL_ACTL_DPRLS by the same key PORT_CD + DOC_REF_NO'),
]

SA = 'Source: SPSS7610.PC_VSL_APRVLS.'
APRVLS_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=SA + 'ROWID (grid key)'),
    dict(name='GOVR_AGENCY_NAME', kind='TEXT', data_type='VARCHAR2', heading='اسم الجهة', maxlen=100,
         read_only="NVL(:P7610_APPROVAL_MODE, 'N') <> 'Y'", comment=SA + 'GOVR_AGENCY_NAME'),
    dict(name='START_ACT_RQST', kind='SELECT', data_type='VARCHAR2', heading='الموافقة على بدء العمليات على السفينة',
         lov='LOV_PC_VSL_STRT_ACTN_RQST_CD', default='APR', read_only="NVL(:P7610_APPROVAL_MODE, 'N') <> 'Y'",
         comment=SA + 'START_ACT_RQST (list item, CG_REF_CODES PC_VSL_STRT_ACTN_RQST_CD; Initial Value APR = package NVL)'),
    dict(name='REMARK', kind='TEXT', data_type='VARCHAR2', heading='ملاحظات', maxlen=100,
         read_only="NVL(:P7610_APPROVAL_MODE, 'N') <> 'Y'", comment=SA + 'REMARK'),
]

APRVLS_SAVE = ('SPSS7610.PC_VSL_APRVLS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
               'P_PAGE_PK => :P0_PAGE_PK, P_APPROVAL_MODE => :P7610_APPROVAL_MODE, '
               'GOVR_AGENCY_NAME => :GOVR_AGENCY_NAME, START_ACT_RQST => :START_ACT_RQST, REMARK => :REMARK);')

FORM_INIT = "'INIT'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 5, 'PAGE MESSAGE', ':P7610_PAGE_MESSAGE := NULL;', None,
     'messages of this page load only', None, None),
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS7610.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of PC_VSL_PRE_ARVLS, URL-safe from page 761001)', None, None),
    ('BEFORE_HEADER', 15, 'PARAMETERS',
     ":P7610_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P7610_MODULE_ID, FORM_NAME => 'SPSS7610');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 40, 'P0_PAGE_PK', ':P7610_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 45, 'Initialize form PC_VSL_PRE_ARVLS', FORM_INIT, None, 'block PC_VSL_PRE_ARVLS fetch (query only)',
     None, R_M),
    ('BEFORE_HEADER', 50, 'PC_VSL_PRE_ARVLS POST-QUERY',
     'SPSS7610.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, ' + ', '.join(
         'P_%s => :P7610_%s' % (n, n) for n in POST_QUERY_ITEMS) + ', P_MESSAGE => :P7610_PAGE_MESSAGE);',
     ':P7610_ROW_ID IS NOT NULL', 'PC_VSL_PRE_ARVLS.POST-QUERY (port name; vessel info PC_VSL_INFO - spec D2)', None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS',
     ':P7610_ADJ_FUNS := SPSS7610.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, P_MODULE_ID => :P7610_MODULE_ID);',
     None, 'PU ADJ_FUNS (allow-list of the side menu)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P7610_MODULE_ID, P_HERO_TITLE => :P7610_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
]

VALIDATIONS = []
COMPUTATIONS = []

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

I = lambda *names: [PI + n for n in names]

FUNCTIONS = ['APPROV_PC_VSL_OPRTN']

FUN_ARGS = 'P_PAGE_PK => :P0_PAGE_PK, P_MODULE_ID => :P7610_MODULE_ID'

CONFIRM_JS = ("if ($v('P7610_CONFIRM_TEXT')) { apex.message.confirm($v('P7610_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = "var u = $v('P7610_CALL_URL'); if (u) { apex.navigation.redirect(u); }"

DAS = [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P7610_FUNCTION_CODE := '%s';\nSPSS7610.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, "
          "P_CONFIRM_TEXT => :P7610_CONFIRM_TEXT);" % (code, code, FUN_ARGS),
          I('MODULE_ID'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS + PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS7610.CALL_FUNCTION(FUNCTION_CODE => :P7610_FUNCTION_CODE, %s, '
          'P_CALL_URL => :P7610_CALL_URL, P_CALL_TARGET => :P7610_CALL_TARGET);' % FUN_ARGS,
          I('FUNCTION_CODE', 'MODULE_ID'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: PU EXEC_FUNS (PC_VSL_APRVLS insert / update allowed -> page with P7610_APPROVAL_MODE Y)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every record while the search text is empty (search page rule).',
    '-- Forms queries the block on entry without WHERE / ORDER BY. No ORDER BY and no grid sorting.',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(pvpr.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               pvpr.doc_ref_no, pvpr.port_cd, sdp.port_name AS sdp_port_name, pvpr.call_sign, pvpr.vssl_imo_no,',
    "               TO_CHAR(pvpr.eta_dt, :GREGORIAN_DATETIME_FORMAT) AS eta_dt, TO_CHAR(pvpr.etd_dt, :GREGORIAN_DATETIME_FORMAT) AS etd_dt,",
    '               pvpr.marine_agent_name',
    '          FROM pc_vsl_pre_arvls pvpr, sd_ports sdp',
    '         WHERE sdp.port_cd (+) = pvpr.port_cd) x',
    " WHERE (:P761001_SEARCH IS NULL OR INSTR(UPPER(x.doc_ref_no || '|' || x.port_cd || '|' || x.sdp_port_name || '|' ||",
    "                   x.call_sign || '|' || x.vssl_imo_no || '|' || x.marine_agent_name), UPPER(TRIM(:P761001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('DOC_REF_NO', 'رقم الوثيقة', 'VARCHAR2', 'link'),
    ('PORT_CD', 'رمز الجمرك', 'NUMBER', 'text'), ('SDP_PORT_NAME', 'اسم الجمرك', 'VARCHAR2', 'text'),
    ('CALL_SIGN', 'نداء الإشارة', 'VARCHAR2', 'text'), ('VSSL_IMO_NO', 'رقم السفينة الدولي', 'VARCHAR2', 'text'),
    ('ETA_DT', 'وقت الوصول المتوقع', 'VARCHAR2', 'text'), ('ETD_DT', 'وقت المغادرة المتوقع', 'VARCHAR2', 'text'),
    ('MARINE_AGENT_NAME', 'الوكيل الملاحي', 'VARCHAR2', 'text')]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS7610/f345_spss7610.sql
-- Generated by: Claude Code (scripts/gen_apex_spss7610.py, step 04) from
--               analysis/SPSS7610/SPSS7610_apex_page_spec.md, %s, form SPSS7610 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: query-only native Form region
--               PC_VSL_PRE_ARVLS (key ROWID) + Tabs Containers CG_TAB_1 / CG_M_TAB_1 (Forms tab canvases) with
--               10 read-only grids and the editable grid PC_VSL_APRVLS (side-menu function APPROV_PC_VSL_OPRTN);
--               one-line calls into package SPSS7610 (version 001), FORMS_APX and LOV_APX (034, unchanged).
-- Contents    : component export INTO application 203530: shared LOVs %s, Text Message PCA_PK,
--               page 7610 (main), page 761001 (search). Reuses the page group SPSS (SPSS1100).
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
''' % (DATE, TITLE, ', '.join(l[0] for l in LOVS))

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS7610.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1 + tab canvases CG$TAB_1 / CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS7610.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-ship" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">مجتمع الموانىء</div><div class="cg-hero-t">&P7610_HERO_TITLE.</div>'
            '<div class="cg-hero-d">بيانات السفينة قبل الوصول ووصولها ومغادرتها والموافقات</div></div></div></div>')
    nid('7610:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7610:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('PC_VSL_PRE_ARVLS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS7610.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_MSG, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_MSG)), ('p_plug_name', q('رسالة')), ('p_region_name', q('PAGE_MESSAGE')),
        ('p_region_css_classes', q('cg-card')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '6'), ('p_plug_source', q('<div class="cg-hero-d">&P7610_PAGE_MESSAGE.</div>')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P7610_PAGE_MESSAGE')),
        ('p_plug_comment', src('SPSS7610 POST-QUERY message (MSGGETTEXT 13 of the port name)'))]))
    A(form_region(R_M, 'معلومات السفينة قبل الوصول', 'PC_VSL_PRE_ARVLS', 10, 'PC_VSL_PRE_ARVLS', '',
                  'SPSS7610.PC_VSL_PRE_ARVLS (master, single record, base table PC_VSL_PRE_ARVLS, query only; key mode ROWID) / spec 3'))
    A(tabs_region(PG, R_T1, 'بيانات السفينة', 'CG_TAB_1', 15, None,
                  'SPSS7610 tab canvas CG$TAB_1 (2 tab pages, items of PC_VSL_PRE_ARVLS) -> Tabs Container / spec 2', RECORD))
    A(static_region(R_T1P1, 'نداء الإشارة', 'CG_TAB_PAGE_1', 10, R_T1, 'SPSS7610 tab page CG$TAB_PAGE_1 / spec 3'))
    A(static_region(R_T1P2, 'وقت الوصول المتوقع', 'CG_TAB_PAGE_2', 20, R_T1, 'SPSS7610 tab page CG$TAB_PAGE_2 / spec 3'))
    A(tabs_region(PG, R_TABS, 'بيانات مجتمع الموانىء', 'CG_M_TAB_1', 20, None,
                  'SPSS7610 tab canvas CG$M_TAB_1 (11 tab pages, one block each) -> Tabs Container (Static ID without $) / spec 2',
                  RECORD))
    for g in GRIDS:
        P_.extend(list_grid(PG, g, g['parent'], None))
    UNCERTAIN.add('Tabs Container CG_M_TAB_1 (REGION_TABS) with grids as direct tab children in the slot SUB_REGIONS')
    nid(R_APRVLS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_APRVLS)), ('p_plug_name', q('موافقة على بدء العمليات على السفينة')), ('p_region_name', q('PC_VSL_APRVLS')),
        ('p_parent_plug_id', ref(R_TABS)),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', '110'),
        ('p_query_type', q('SQL')), ('p_plug_source', lit(APRVLS_SQL)), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_comment', src('SPSS7610.PC_VSL_APRVLS (base table PC_VSL_APRVLS, 1 row, tab page CG$M_TAB_1_PAGE_11; insert / '
                               'update only after PU EXEC_FUNS = P7610_APPROVAL_MODE Y, else query only) / spec 3'))]))
    P_.extend(grid_row_columns(R_APRVLS))
    for i, c in enumerate(APRVLS_COLUMNS):
        A(grid_column(R_APRVLS, c, (i + 3) * 10))
    P_.extend(editable_grid(R_APRVLS, '761000001110', 'i:u', [c['name'] for c in APRVLS_COLUMNS],
                            [c['name'] for c in APRVLS_COLUMNS if c['kind'] == 'HIDDEN'], 'لا توجد موافقات', 1))
    nid('7610:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('7610:branch:STAY')), ('p_branch_name', q('SPSS7610 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:7610:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the record after COMMIT (P0_PAGE_PK kept; approval query only again) / spec 8'))]))
    seq = 0
    for region, name, col, kind, label, dt_, newline, span, x in MASTER_ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt_,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        A(page_item(PG, R_M, seq, it, form_region=True))
    seq = 1000
    for region, name, col, dt_, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt_, value_protected=vp,
                  pk=(col == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '7610:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS7610 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS7610 ' + s + ' / spec 8', success=success))
    A(process('7610:proc:AFTER_SUBMIT:PC_VSL_APRVLS SAVE', 10, 'AFTER_SUBMIT', 'PC_VSL_APRVLS - Save Interactive Grid Data',
              None, ":REQUEST = 'SAVE' AND " + EDITABLE,
              'SPSS7610 block PC_VSL_APRVLS DML (insert / update after PU EXEC_FUNS) / spec 8', ptype='NATIVE_IG_DML',
              region=R_APRVLS, extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(APRVLS_SAVE)),
                                      ('p_attribute_05', q('Y')), ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))],
              success=SAVED))
    UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 (as SPSS1600 / IMPR1140)')
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_07610', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS7610 every row of PC_VSL_PRE_ARVLS (block without WHERE) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('البحث عن السفينة')),
        ('p_region_name', q('PC_VSL_PRE_ARVLS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('PC_VSL_PRE_ARVLS query criteria as one search text / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='PC_VSL_PRE_ARVLS_SEARCH', title='السفن قبل الوصول', seq=20, uid='761001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL, items='P761001_SEARCH', cols=SEARCH_COLUMNS,
             src='PC_VSL_PRE_ARVLS (every pre-arrival record; Forms query on entry without WHERE); one search text over all columns')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:7610:&SESSION.::&DEBUG.:7610:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P761001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: PC_VSL_PRE_ARVLS query criteria (PORT_CD, DOC_REF_NO, CALL_SIGN ...) as one text')))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of PC_VSL_PRE_ARVLS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS7610 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'PC_VSL_PRE_ARVLS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P761001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'PC_VSL_PRE_ARVLS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P761001_SEARCH'))], refresh],
             'PC_VSL_PRE_ARVLS new search criteria / spec 3')]:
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS7610', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS7610', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
