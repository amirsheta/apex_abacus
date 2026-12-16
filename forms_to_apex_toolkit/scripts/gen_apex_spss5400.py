# -*- coding: utf-8 -*-
"""
gen_apex_spss5400.py - step 04: APEX 21.2 component export of SPSS5400 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS5400 (correction of a sea delivery order number / date, window "Sea Dlvy Orders"): the delivery order
SEA_DLVY_ORDERS (1 row, query only - orders of inward manifests, type 1) with the tab canvas CG$TAB_1 (transfer voyage,
manifest / owner, status / declaration) and the control block CRRCT_DATA (correct number / date). The side-menu
function CRRCT_DATA (PU EXEC_FUNS) asks for the technical-support letter (SUPPORT_ENTRY, dialog 9001), confirms it and
copies the order with its items under the correct number / date (old order status 5).
Layout: page 5400 = hero + Form region SEA_DLVY_ORDERS (fetch only, no DML) + static region CRRCT_DATA + Tabs Container
CG_TAB_1. Search page 540001 = LOV form LOV_SEA_DLVY_ORDERS (same list as 510001 of SPSS5100, block WHERE type 1).
Cloned from scripts/gen_apex_spss5100.py on scripts/gen_common/.

Design: analysis/SPSS5400/SPSS5400_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS5400/f345_spss5400.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS5400/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss5400.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS5400'
PG, PG_SEARCH = 5400, 540001
PI = 'P5400_'
SHARED_BASE = 85400                # SPSS forms: 8 + form number
TITLE = 'تصحيح بيانات أذونات التسليم'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = []   # every LOV is reused (none of them is bound to another page's item - checked 2026-12-16)
REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_SHPG_AGNTS', 'LOV_DO_ISS_LOC', 'LOV_DLVY_ORDER_STATUS']
MESSAGES = []   # ON-ERROR constraint texts: the block is query only, EXEC_FUNS shows 18-162 for any error (spec D6)

# ----------------------------------------------------------------------------- page 5400
R_SDO, R_CRRCT, R_TABS = '5400:plug:SEA_DLVY_ORDERS', '5400:plug:CRRCT_DATA', '5400:plug:CG_TAB_1'
TAB = {n: '5400:plug:CG_TAB_PAGE_%d' % n for n in range(1, 4)}

HIJRI = '&HIJRI_DATE_FORMAT.'
KEY_RO = ':P0_PAGE_PK IS NOT NULL'                       # keys: Insert Allowed only (iq)
RO_PORT = KEY_RO + ' OR NVL(:P_CURR_PORT_CD, 99) <> 99'
RO_AGENT = KEY_RO + ' OR :V_USR_TYPE = 3'

def ro(region, name, label, span, newline=False, col=None, dt='VARCHAR2', s=None, **x):
    """Forms Enabled = false / display item: locked readonly Text Field (sent on submit; CLAUDE.md 3b / 3l)"""
    return (region, name, col, 'NATIVE_TEXT_FIELD', label, dt, newline, span,
            dict(locked=True, src=s or 'SEA_DLVY_ORDERS.%s (%s)' % (name, 'database item, Enabled = false' if col
                                                                     else 'POST-QUERY, not a database item'), **x))

def shown(region, name, label, span, lov, newline=False, col=None, dt='NUMBER', s=None, **x):
    """list item that is not enterable: Display Only of the LOV meaning, sent on submit"""
    return (region, name, col, 'NATIVE_DISPLAY_ONLY', label, dt, newline, span,
            dict(lov=lov, send=True, src=s or 'SEA_DLVY_ORDERS.%s (list item, Enabled = false)' % name, **x))

ORDER_ITEMS = [
    (R_SDO, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمـــز الجمـــرك', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P5400_PORT_NAME', read_only=RO_PORT,
          src='SEA_DLVY_ORDERS.PORT_CD (query key, Required; port of the user - FILL_PORT_FLDS, not enterable when '
              'P_CURR_PORT_CD <> 99; PORT_CD2 / CGFK LOV = Popup LOV; WHEN-VALIDATE-ITEM CGFK SD3)')),
    ro(R_SDO, 'PORT_NAME', 'اسم الجمرك', 3),
    shown(R_SDO, 'DO_ISS_LOC_CD', 'مكان اصدار الاذن', 4, 'LOV_DO_ISS_LOC', col='DO_ISS_LOC_CD', default='1',
          s='SEA_DLVY_ORDERS.DO_ISS_LOC_CD (list item CG_REF_CODES DO_ISS_LOC, := :PARAMETER.P_DO_ISS_LOC, not enterable)'),
    (R_SDO, 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_POPUP_LOV', 'وكيل الشحن', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=5, lov='LOV_SHPG_AGNTS', manual=True, outputs='AGNT_ARBC_NAME:P5400_AGNT_ARBC_NAME',
          read_only=RO_AGENT,
          src='SEA_DLVY_ORDERS.SHPG_AGNT_NBR (query key, Required; the agent user gets his number; KEY-LISTVAL '
              'CALL_AGNTS_LOV LOV_SHPG_AGNTS = Popup LOV; WHEN-VALIDATE-ITEM CGFK SDO_S + KEY-NEXT-ITEM CHK_AGNT_IS_ACTV)')),
    ro(R_SDO, 'AGNT_ARBC_NAME', 'اسم الوكيل', 4),
    (R_SDO, 'DO_NBR', 'DO_NBR', 'NATIVE_NUMBER_FIELD', 'رقم اذن التسليم', 'NUMBER', False, 3,
     dict(req_label=True, maxlen=11, read_only=KEY_RO,
          src='SEA_DLVY_ORDERS.DO_NBR (query key, Required; KEY-NEXT-ITEM 18-560 / 18-171, one order = EXECUTE_QUERY, '
              'several = CALL_DO_LOV; DO_LOV_BUT LOV_SEA_DLVY_ORDERS = page 0 SEARCH / page 540001)')),
    ro(R_SDO, 'DO_ISS_DT', 'تاريخه', 2, True, col='DO_ISS_DT', dt='DATE', mask=HIJRI, req_label=True,
       s='SEA_DLVY_ORDERS.DO_ISS_DT (Hijri, Required, Enabled = false: filled by DO_NBR.KEY-NEXT-ITEM / the query)'),
]

CRRCT_ITEMS = [
    (R_CRRCT, 'CRRCT_DO_NBR', None, 'NATIVE_NUMBER_FIELD', 'الرقم الصحيح للاذن', None, True, 3,
     dict(maxlen=11, src='CRRCT_DATA.CRRCT_DO_NBR (control block, entered; read by PU EXEC_FUNS)')),
    (R_CRRCT, 'CRRCT_DO_DT', None, 'NATIVE_TEXT_FIELD', 'التاريخ الصحيح', None, False, 3,
     dict(hijri=True, maxlen=10, src='CRRCT_DATA.CRRCT_DO_DT (control block, Hijri; WHEN-VALIDATE-ITEM VALID_HIJ_DATE)')),
]

TAB_ITEMS = [
    ro(TAB[1], 'MFST_PORT_CD', 'جمرك الاصدار', 2, True, col='MFST_PORT_CD', dt='NUMBER', default='23'),
    ro(TAB[1], 'VSSL_PORT_NAME', 'اسم الجمرك', 3),
    ro(TAB[1], 'UB_VYG_NBR', 'رقم الرحلة', 2),
    ro(TAB[1], 'UB_VYG_DT', 'تاريخ الرحلة', 2),
    ro(TAB[1], 'VYG_ARVL_DT', 'تاريخ الوصول', 2, True),
    ro(TAB[1], 'VYG_UNLD_DT', 'تاريخ التفريغ', 2),
    ro(TAB[1], 'VYG_MFST_NBR', 'مانفيست النقل', 2, col='VYG_MFST_NBR', dt='NUMBER'),
    ro(TAB[1], 'VYG_MFST_DT', 'تاريخه', 2, col='VYG_MFST_DT', dt='DATE', mask=HIJRI),
    ro(TAB[2], 'MFST_NBR', 'رقم المانفيست', 2, True, col='MFST_NBR', dt='NUMBER'),
    ro(TAB[2], 'MFST_DT', 'تاريخ المانفيست', 2, col='MFST_DT', dt='DATE', mask=HIJRI),
    ro(TAB[2], 'VM_SHIP_CD', 'الباخـــــرة', 2),
    ro(TAB[2], 'VSSL_ARBC_NAME', 'اسم الباخرة', 3),
    ro(TAB[2], 'VM_VYG_NBR', 'الرحــــــلة', 2, True),
    ro(TAB[2], 'VM_ARRVL_DT', 'تاريخ الوصول', 2),
    ro(TAB[2], 'VM_UNLD_DT', 'تاريخ التفريغ', 2),
    ro(TAB[2], 'OWNER_NBR', 'مالك البضاعة', 2, True, col='OWNER_NBR', dt='NUMBER'),
    ro(TAB[2], 'OWNER_NAME', 'اسم المالك', 4),
    ro(TAB[2], 'IMPR_NBR', 'مستورد رقم', 3, col='IMPR_NBR', dt='NUMBER'),
    shown(TAB[3], 'DO_STA_CD', 'حالة الاذن', 4, 'LOV_DLVY_ORDER_STATUS', True, col='DO_STA_CD', default='1',
          s='SEA_DLVY_ORDERS.DO_STA_CD (list item CG_REF_CODES DLVY_ORDER_STATUS, Enabled = false)'),
    ro(TAB[3], 'CLRNC_DT', 'تاريخ الفسح', 3, col='CLRNC_DT', dt='DATE', mask=HIJRI),
    ro(TAB[3], 'DCLTN_NBR', 'رقم البيان', 2, True),
    ro(TAB[3], 'DCLTN_DT', 'تاريخه', 2),
    ro(TAB[3], 'DCLTN_ISN', 'رقم مبدئي', 2, col='DCLTN_ISN', dt='NUMBER'),
    ro(TAB[3], 'DCLTN_STA_CD', 'حالة البيان', 1),
    ro(TAB[3], 'DCLTN_STA_DESC', 'وصف الحالة', 3),
    ro(TAB[3], 'LIC_NBR', 'المخلص', 2, True),
    ro(TAB[3], 'BRKR_NAME', 'اسم المخلص', 4),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_SDO, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'SEA_DLVY_ORDERS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_SDO, 'P_DO_ISS_LOC', None, None, 'Y', '1', ':PARAMETER.P_DO_ISS_LOC (module parameter, process MODULE PARAMETERS; '
                                                 'Initial Value 1)'),
    (R_SDO, 'DO_EXISTS', None, None, 'N', 'N', 'DO_NBR typed key: Y = one order (EXECUTE_QUERY), M = several (CALL_DO_LOV)'),
    (R_SDO, 'FOUND_ROW_ID', None, None, 'N', None, 'ROWID of the order found by the typed key'),
    (R_SDO, 'FUNCTION_PENDING', None, None, 'N', 'N', 'function waiting for the SUPPORT_ENTRY dialog 9001 (CRRCT_DATA / N)'),
    (R_SDO, 'SUPPORT_URL', None, None, 'N', None, 'URL of dialog page 9001 SUPPORT_ENTRY (SUPPORT_ENTRY.OPEN_DIALOG)'),
    (R_SDO, 'CONFIRM_TEXT', None, None, 'N', None, 'USR_CONFIRM text of the support letter (PU EXEC_FUNS ALERT_MESSAGE)'),
    (R_SDO, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS'),
    (R_SDO, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_SDO, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]

PERSISTENT_HIDDEN = {'P_DO_ISS_LOC'}

FORM_INIT = "'INIT'"
LETTER = ('G_PORT_CD => :G_PORT_CD, G_SUPP_TITLE_CD => :G_SUPP_TITLE_CD, G_LETTER_NBR => :G_LETTER_NBR, '
          'G_LETTER_DT => :G_LETTER_DT')

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS5400.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of SEA_DLVY_ORDERS, URL-safe from page 540001; block WHERE manifest type 1)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P5400_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P5400_MODULE_ID, FORM_NAME => 'SPSS5400');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P5400_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form SEA_DLVY_ORDERS', FORM_INIT, None, 'block SEA_DLVY_ORDERS fetch', None, R_SDO),
    ('BEFORE_HEADER', 50, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS5400.WHEN_NEW_FORM_INSTANCE(P_DO_ISS_LOC => :P5400_P_DO_ISS_LOC, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
     'V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, APP_P_BRKR_NBR => :P_BRKR_NBR, '
     'P_PORT_CD => :P5400_PORT_CD, P_PORT_NAME => :P5400_PORT_NAME, P_DO_ISS_LOC_CD => :P5400_DO_ISS_LOC_CD, '
     'P_SHPG_AGNT_NBR => :P5400_SHPG_AGNT_NBR, P_AGNT_ARBC_NAME => :P5400_AGNT_ARBC_NAME);',
     ':P5400_ROW_ID IS NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE + SEA_DLVY_ORDERS.WHEN-NEW-RECORD-INSTANCE (FILL_PORT_FLDS, agent of the agent user, '
     '18-70)', None, None),
    ('BEFORE_HEADER', 60, 'POST-QUERY',
     'SPSS5400.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_DO_ISS_LOC => :P5400_P_DO_ISS_LOC, P_PORT_NAME => :P5400_PORT_NAME, '
     'P_AGNT_ARBC_NAME => :P5400_AGNT_ARBC_NAME, P_VSSL_PORT_NAME => :P5400_VSSL_PORT_NAME, '
     'P_UB_VYG_NBR => :P5400_UB_VYG_NBR, P_UB_VYG_DT => :P5400_UB_VYG_DT, P_VYG_ARVL_DT => :P5400_VYG_ARVL_DT, '
     'P_VYG_UNLD_DT => :P5400_VYG_UNLD_DT, P_VM_SHIP_CD => :P5400_VM_SHIP_CD, P_VSSL_ARBC_NAME => :P5400_VSSL_ARBC_NAME, '
     'P_VM_VYG_NBR => :P5400_VM_VYG_NBR, P_VM_ARRVL_DT => :P5400_VM_ARRVL_DT, P_VM_UNLD_DT => :P5400_VM_UNLD_DT, '
     'P_OWNER_NAME => :P5400_OWNER_NAME, P_DCLTN_NBR => :P5400_DCLTN_NBR, P_DCLTN_DT => :P5400_DCLTN_DT, '
     'P_DCLTN_STA_CD => :P5400_DCLTN_STA_CD, P_DCLTN_STA_DESC => :P5400_DCLTN_STA_DESC, P_LIC_NBR => :P5400_LIC_NBR, '
     'P_BRKR_NAME => :P5400_BRKR_NAME);',
     ':P5400_ROW_ID IS NOT NULL', 'SEA_DLVY_ORDERS.POST-QUERY (names of the CGFK lookups, transfer voyage, declaration)',
     None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P5400_MODULE_ID, P_HERO_TITLE => :P5400_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 2, 'EXECUTE-QUERY', ':P0_PAGE_PK := :P5400_FOUND_ROW_ID;', ":REQUEST = 'EXECUTE_QUERY'",
     'DO_NBR.KEY-NEXT-ITEM (one order of the typed key: EXECUTE_QUERY)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS5400.EXEC_FUNS(FUNCTION_CODE => :P5400_FUNCTION_PENDING, P_PAGE_PK => :P0_PAGE_PK, '
     'P_CRRCT_DO_NBR => :P5400_CRRCT_DO_NBR, P_CRRCT_DO_DT => :P5400_CRRCT_DO_DT, %s, %s, '
     'P_MESSAGE => :P5400_FUNCTION_MESSAGE);' % (LETTER, USERS),
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (CRRCT_DATA after the SUPPORT_ENTRY letter and its USR_CONFIRM)',
     '&P5400_FUNCTION_MESSAGE.', None),
]

VALIDATIONS = []
COMPUTATIONS = []

SEARCH_SQL = '\n'.join([
    '-- LOV form LOV_SEA_DLVY_ORDERS (P_PORT_CD / P_SHPG_AGNT / P_DO_NBR of CALL_DO_LOV), the list of page 510001 limited',
    '-- to the block WHERE of SPSS5400 (inward manifest, type 1). One optional search text; no ORDER BY, no sorting.',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(sdo.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               sdo.do_nbr, FORMS_APX.HIJRI_TEXT(sdo.do_iss_dt) AS do_iss_dt, sdo.shpg_agnt_nbr, shag.agnt_arbc_name,',
    '               bo.owner_name, sdo.mfst_nbr, FORMS_APX.HIJRI_TEXT(sdo.mfst_dt) AS mfst_dt, st.rv_meaning AS do_sta',
    '          FROM sea_dlvy_orders sdo, shpg_agnts shag, bl_owners bo, cg_ref_codes st',
    '         WHERE sdo.port_cd = NVL(:P540001_P_PORT_CD, sdo.port_cd)',
    '           AND (:P540001_P_SHPG_AGNT_NBR IS NULL OR sdo.shpg_agnt_nbr = :P540001_P_SHPG_AGNT_NBR)',
    '           AND (:P540001_P_DO_NBR IS NULL OR sdo.do_nbr = :P540001_P_DO_NBR)',
    '           AND EXISTS (SELECT 1 FROM vssl_mfsts vm WHERE vm.mfst_type = sdo.mfst_type AND vm.port_cd = sdo.mfst_port_cd',
    '                          AND vm.mfst_nbr = sdo.mfst_nbr AND vm.mfst_dt = sdo.mfst_dt AND vm.mfst_type = 1)',
    '           AND shag.shpg_agnt_nbr (+) = sdo.shpg_agnt_nbr',
    '           AND bo.port_cd (+) = sdo.mfst_port_cd AND bo.mfst_type (+) = sdo.mfst_type AND bo.mfst_nbr (+) = sdo.mfst_nbr',
    '           AND bo.mfst_dt (+) = sdo.mfst_dt AND bo.owner_nbr (+) = sdo.owner_nbr',
    "           AND st.rv_domain (+) = 'DLVY_ORDER_STATUS' AND st.rv_low_value (+) = TO_CHAR(sdo.do_sta_cd)) x",
    " WHERE (:P540001_SEARCH IS NULL OR INSTR(UPPER(x.do_nbr || '|' || x.do_iss_dt || '|' || x.shpg_agnt_nbr || '|' ||",
    "                   x.agnt_arbc_name || '|' || x.owner_name || '|' || x.mfst_nbr || '|' || x.mfst_dt || '|' || x.do_sta),",
    "                   UPPER(TRIM(:P540001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('DO_NBR', 'رقم اذن التسليم', 'NUMBER', 'link'),
    ('DO_ISS_DT', 'تاريخه', 'VARCHAR2', 'text'), ('SHPG_AGNT_NBR', 'وكيل الشحن', 'NUMBER', 'text'),
    ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2', 'text'), ('OWNER_NAME', 'المالك', 'VARCHAR2', 'text'),
    ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'text'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'),
    ('DO_STA', 'حالة الاذن', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_SHPG_AGNT_NBR', 'P_DO_NBR']

SEARCH_PARAMETERS = ('-- CALL_DO_LOV: P_PORT_CD / P_SHPG_AGNT / P_DO_NBR = the typed keys of the form (no order open yet);\n'
                     '-- the port of the user (99 = every port), the agent user sees his orders\n'
                     ':P540001_P_PORT_CD := CASE WHEN NVL(:P_CURR_PORT_CD, 99) <> 99 THEN TO_CHAR(:P_CURR_PORT_CD)\n'
                     '                          WHEN :P0_PAGE_PK IS NULL THEN :P5400_PORT_CD END;\n'
                     ':P540001_P_SHPG_AGNT_NBR := CASE WHEN :V_USR_TYPE = 3 THEN :P_SHPG_AGNT_NBR\n'
                     '                                WHEN :P0_PAGE_PK IS NULL THEN :P5400_SHPG_AGNT_NBR END;\n'
                     ':P540001_P_DO_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P5400_DO_NBR END;')

def fos(code, submit, ret=(), when=None):
    d = dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
    if when:
        d['when'] = when
    return d

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

SEARCH_DIALOG_JS = ("apex.navigation.dialog($v('P0_SEARCH_URL'), {title: 'بحث', height: '800', width: '1800', "
                    "maxWidth: '100%', modal: true}, 't-Dialog-page--standard', apex.jQuery(document));")

DO_KEY = fos('SPSS5400.DO_KEY_WHEN_VALIDATE_ITEM(P_PORT_CD => :P5400_PORT_CD, P_SHPG_AGNT_NBR => :P5400_SHPG_AGNT_NBR, '
             'P_DO_NBR => :P5400_DO_NBR, P_DO_ISS_DT => :P5400_DO_ISS_DT, P_DO_EXISTS => :P5400_DO_EXISTS, '
             'P_FOUND_ROW_ID => :P5400_FOUND_ROW_ID);',
             I('PORT_CD', 'SHPG_AGNT_NBR', 'DO_NBR'), I('DO_ISS_DT', 'DO_EXISTS', 'FOUND_ROW_ID'))

PENDING = ('EQUALS', 'P5400_FUNCTION_PENDING', 'CRRCT_DATA')

CONFIRM_JS = ("if ($v('P5400_CONFIRM_TEXT')) { apex.message.confirm($v('P5400_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.page.submit({request: 'EXECUTE_FUNCTION', showWait: true}); } }); }")

def wvi(item, code, submit, s, extra=(), block='SEA_DLVY_ORDERS'):
    return ('%s WHEN-VALIDATE-ITEM' % item, 'change', ('ITEM', PI + item), ('NOT_NULL', None), False,
            [chk(code, I(*submit))] + list(extra), '%s.%s.WHEN-VALIDATE-ITEM (%s)' % (block, item, s))

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    wvi('PORT_CD', 'SPSS5400.PORT_CD_VALIDATION(P_PORT_CD => :P5400_PORT_CD)', ['PORT_CD'], 'CGFK SD3'),
    wvi('SHPG_AGNT_NBR', 'SPSS5400.SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P5400_SHPG_AGNT_NBR)', ['SHPG_AGNT_NBR'],
        'CGFK SDO_S; KEY-NEXT-ITEM CHK_AGNT_IS_ACTV'),
    wvi('DO_NBR', 'SPSS5400.DO_NBR_VALIDATION(P_PORT_CD => :P5400_PORT_CD, P_SHPG_AGNT_NBR => :P5400_SHPG_AGNT_NBR, '
        'P_DO_NBR => :P5400_DO_NBR)', ['PORT_CD', 'SHPG_AGNT_NBR', 'DO_NBR'],
        'KEY-NEXT-ITEM: 18-171; one order = EXECUTE_QUERY, several = CALL_DO_LOV (page 540001)',
        [DO_KEY, dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P5400_DO_EXISTS', 'Y')),
         dict(action='JS', code=SEARCH_DIALOG_JS, when=('EQUALS', 'P5400_DO_EXISTS', 'M'))]),
    wvi('CRRCT_DO_DT', 'SPSS5400.CRRCT_DO_DT_VALIDATION(P_CRRCT_DO_DT => :P5400_CRRCT_DO_DT)', ['CRRCT_DO_DT'],
        'HIJDATE.VALID_HIJ_DATE', block='CRRCT_DATA'),
    ('CRRCT_DATA EXECUTE-FUNCTION', 'custom:CRRCT_DATA', ('DOCUMENT',), None, False,
     [fos("SPSS5400.CHECK_FUNCTION(FUNCTION_CODE => 'CRRCT_DATA', P_PAGE_PK => :P0_PAGE_PK, "
          "P_CRRCT_DO_NBR => :P5400_CRRCT_DO_NBR, P_CRRCT_DO_DT => :P5400_CRRCT_DO_DT, "
          "P_FUNCTION_PENDING => :P5400_FUNCTION_PENDING);",
          I('CRRCT_DO_NBR', 'CRRCT_DO_DT'), I('FUNCTION_PENDING')),
      fos('SUPPORT_ENTRY.OPEN_DIALOG(P_MODE => 0, P_CURR_PORT_CD => :P5400_PORT_CD, P_SUPPORT_URL => :P5400_SUPPORT_URL);',
          I('PORT_CD'), I('SUPPORT_URL'), when=PENDING),
      dict(action='JS', code="apex.navigation.redirect($v('P5400_SUPPORT_URL'));", when=PENDING)],
     'TMPLT EXECUTE_FUNCTION (CRRCT_DATA): PU EXEC_FUNS checks 18-408 / 409 / 411, then CALL_FORM(SUPPORT_ENTRY, P_MODE 0)'),
    ('SUPPORT_ENTRY DIALOG CLOSED', 'apexafterclosedialog', ('DOCUMENT',),
     ('JAVASCRIPT_EXPRESSION', 'this.data && this.data.dialogPageId == 9001'), False,
     [fos('SPSS5400.LETTER_CONFIRM_TEXT(FUNCTION_CODE => :P5400_FUNCTION_PENDING, %s, '
          'P_CONFIRM_TEXT => :P5400_CONFIRM_TEXT);' % LETTER, I('FUNCTION_PENDING'), I('CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'PU EXEC_FUNS after CALL_FORM(SUPPORT_ENTRY): :GLOBAL.LETTER_NBR set -> USR_CONFIRM of the letter -> the correction'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS5400/f345_spss5400.sql
-- Generated by: Claude Code (scripts/gen_apex_spss5400.py, step 04) from
--               analysis/SPSS5400/SPSS5400_apex_page_spec.md, %s, form SPSS5400 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: query-only native Form region on
--               SEA_DLVY_ORDERS (key ROWID, no DML process) + control block region CRRCT_DATA + Tabs Container CG_TAB_1
--               (Forms tab canvas); side-menu function CRRCT_DATA (custom event, SUPPORT_ENTRY dialog 9001,
--               EXECUTE_FUNCTION); one-line calls into package SPSS5400 (version 001), FORMS_APX and SUPPORT_ENTRY.
-- Contents    : component export INTO application 203530: pages 5400 (main), 540001 (search = LOV_SEA_DLVY_ORDERS).
--               Reuses the page group SPSS (SPSS1100), the LOVs %s and the application items
--               G_PORT_CD / G_SUPP_TITLE_CD / G_LETTER_NBR / G_LETTER_DT (SPSS2110).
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
''' % (DATE, TITLE, ', '.join(REUSED_LOVS))

LOCK_ATTR = 'readonly tabindex="-1" style="pointer-events:none"'

def items(P_, rows, seq):
    for region, name, col_, kind, label, dt, newline, span, x in rows:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col_, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']),
                  **{a: v for a, v in x.items() if a not in ('src', 'locked')})
        text_ = page_item(PG, R_SDO, seq, it, form_region=region != R_CRRCT)
        if x.get('locked'):   # Enabled = false: locked, still submitted (CLAUDE.md 3l)
            text_ = text_.replace("\n,p_is_persistent=>", "\n,p_tag_attributes=>%s\n,p_is_persistent=>" % q(LOCK_ATTR), 1)
        P_.append(text_)
    return seq

TAB_PAGES = [   # n, title, condition (SET_TAB_PAGE_PROPERTY VISIBLE)
    (1, 'جمرك الاصدار', "NVL(:P5400_P_DO_ISS_LOC, '1') = '3'"), (2, 'رقم المانفيست', None), (3, 'حالة الاذن', None)]

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS5400.fmb (window "Sea Dlvy Orders", canvas CG$PAGE_1 + tab canvas CG$TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS5400.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-pencil-square-o" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">التسليم</div><div class="cg-hero-t">&P5400_HERO_TITLE.</div>'
            '<div class="cg-hero-d">تصحيح رقم وتاريخ إذن التسليم بخطاب مساندة فنية</div></div></div></div>')
    nid('5400:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('5400:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('SEA_DLVY_ORDERS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS5400.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region(R_SDO, 'اذن التسليم', 'SEA_DLVY_ORDERS', 10, 'SEA_DLVY_ORDERS', 'u',
                  'SPSS5400.SEA_DLVY_ORDERS (master, single record, base table SEA_DLVY_ORDERS, query only: no DML process '
                  '(Forms Insert Allowed with every column but the keys disabled - spec D1); Editable only so that the '
                  'typed keys stay enterable; WHERE manifest type 1; key mode ROWID) / spec 3'))
    UNCERTAIN.add('NATIVE_FORM region Editable (u) without a NATIVE_FORM_DML process: fetch only, the typed keys enterable')
    A(static_region(R_CRRCT, 'تصحيح البيانات', 'CRRCT_DATA', 15, None,
                    'SPSS5400 control block CRRCT_DATA (canvas CG$PAGE_1: correct number / date read by PU EXEC_FUNS) / spec 3',
                    condition=RECORD))
    A(tabs_region(PG, R_TABS, 'بيانات الإذن', 'CG_TAB_1', 20, None,
                  'SPSS5400 tab canvas CG$TAB_1 (3 tab pages of block SEA_DLVY_ORDERS) -> Tabs Container (Static ID '
                  'without $) / spec 2'))
    for n, title, cond in TAB_PAGES:
        A(static_region(TAB[n], title, 'CG_TAB_PAGE_%d' % n, n * 10, R_TABS,
                        'SPSS5400 tab page CG$TAB_PAGE_%d (items of block SEA_DLVY_ORDERS; SET_TAB_PAGE_PROPERTY VISIBLE '
                        '= this condition) / spec 3' % n, condition=cond))
    UNCERTAIN.add('Tabs Container CG_TAB_1 (REGION_TABS) with Form region items placed in its static tab regions '
                  '(p_item_plug_id = tab, p_item_source_plug_id = the Form region)')
    nid('5400:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('5400:branch:STAY')), ('p_branch_name', q('SPSS5400 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:5400:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the order after EXECUTE_QUERY / the correction (P0_PAGE_PK kept) / spec 12'))]))
    seq = items(P_, ORDER_ITEMS, 0)
    seq = items(P_, CRRCT_ITEMS, seq)
    seq = items(P_, TAB_ITEMS, seq)
    seq = 1000
    for region, name, col_, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col_, data_type=dt, value_protected=vp,
                  pk=(col_ == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (name, item, code, cond_, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond_, s))
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '5400:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS5400 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS5400 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_05400', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS5400 DO_LOV_BUT / DO_NBR.KEY-NEXT-ITEM (PU CALL_DO_LOV) -> LOV form LOV_SEA_DLVY_ORDERS '
                               '(as page 510001 of SPSS5100) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة اذونات التسليم')),
        ('p_region_name', q('SEA_DLVY_ORDERS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_SEA_DLVY_ORDERS query criteria as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='SEA_DLVY_ORDERS_SEARCH', title='اذونات التسليم', seq=20, uid='540001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P540001_SEARCH'] + ['P540001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_SEA_DLVY_ORDERS.SEA_DLVY_ORDERS (orders of the typed keys / of the port of the user / of the agent '
                 'user, inward manifests); one search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:5400:&SESSION.::&DEBUG.:5400:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P540001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_SEA_DLVY_ORDERS query criteria (order, agent, owner, manifest ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P540001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_SEA_DLVY_ORDERS :PARAMETER.%s (process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS5400 PU CALL_DO_LOV (typed keys / port / agent of the user; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_SEA_DLVY_ORDERS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS5400 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_SEA_DLVY_ORDERS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P540001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_SEA_DLVY_ORDERS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P540001_SEARCH'))], refresh],
             'LOV_SEA_DLVY_ORDERS new search criteria / spec 3')]:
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
