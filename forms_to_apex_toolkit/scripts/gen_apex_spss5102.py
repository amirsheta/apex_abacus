# -*- coding: utf-8 -*-
"""
gen_apex_spss5102.py - step 04: APEX 21.2 component export of SPSS5102 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS5102 (Forms version 3; ربط البيان بأذونات التسليم): the user picks a declaration (number + Hijri date,
LOV form LOV_DCLTN), then queries a delivery order by its number (SEA_DLVY_ORDERS not yet attached or attached to this
declaration, issued from 01-01-1447); ticking U_DO + TOOLBAR.SAVE ('ربط') sets SEA_DLVY_ORDERS.DCLTN_ISN; after the
commit the declaration is sent to Mawani (POST-DATABASE-COMMIT). The items of the current order are shown (query only).
Layout: page 5102 = hero + query-only Form region DECLARATIONS (Popup LOV DCLTN_NBR, DCLTN_DT) + static region ORDER_SEARCH
(DO_NBR / DO_ISS_DT = enter-query of SEA_DLVY_ORDERS) + Region Display Selector with the read-only grids SEA_DLVY_ORDERS
(link column = current order, U_DO shown) / SEA_DLVY_ITEMS + region CURRENT_ORDER with the button ATTACH (U_DO + SAVE).
Cloned from scripts/gen_apex_spss5101.py (shared code in scripts/gen_common/).

Design: analysis/SPSS5102/SPSS5102_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS5102/f345_spss5102.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS5102/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss5102.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS5102'
PG = 5102
PI = 'P5102_'
SHARED_BASE = 85102                # SPSS forms: 8 + form number
TITLE = 'ربط البيان بأذونات التسليم'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS5102_DECLARATIONS', lov_apx.call('LOV_DIRECTION_DECLARATIONS', P_PORT_ITEM='P_CURR_PORT_CD',
                                           P_DIRECTION_ITEM='P5102_DCLTN_DIRECTION'),
     [('D', 'رقم البيان', 'VARCHAR2'), ('DCLTN_DT', 'تاريخ البيان', 'VARCHAR2'), ('TYPE_NAME', 'نوع البيان', 'VARCHAR2'),
      ('DCLTN_STA_DESC', 'حالة البيان', 'VARCHAR2'), ('IMPR_NAME', 'المستورد/المصدر', 'VARCHAR2'),
      ('DCLTN_ISN', 'الرقم المبدئي', 'VARCHAR2', False)],
     'DECLARATIONS.DCLTN_NBR.KEY-LISTVAL / DCLTN_BUT -> PU LOV_DCLTN -> LOV form LOV_DCLTN (DCLTN_NBR parameter; import '
     'types by P5102_DCLTN_DIRECTION = 1; port = P_CURR_PORT_CD - spec D2); DCLTN_DT = Additional Output. Own LOV: '
     'SPSS5101_DECLARATIONS is bound to the page item P5101_DCLTN_DIRECTION'),
]

REUSED_LOVS = []

MESSAGES = []      # no DML through the page regions; SEA_DLVY_ORDERS changed only by package SPSS5102

# ----------------------------------------------------------------------------- page 5102
R_DCLTN, R_RDS = '5102:plug:DECLARATIONS', '5102:plug:DETAILS'
R_SEARCH = '5102:plug:ORDER_SEARCH'
R_ORDER = '5102:plug:CURRENT_ORDER'

HIJRI = '&HIJRI_DATE_FORMAT.'
ORDER = ':P0_PAGE_PK IS NOT NULL AND :P5102_ORDER_PK IS NOT NULL'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
DCLTN_ITEMS = [
    (R_DCLTN, 'DCLTN_NBR', None, 'NATIVE_POPUP_LOV', 'رقم البيـــان', None, True, 3,
     dict(req=True, maxlen=11, lov='SPSS5102_DECLARATIONS', manual=True, outputs='DCLTN_DT:P5102_DCLTN_DT',
          src='DECLARATIONS.DCLTN_NBR (non-database, Required; KEY-LISTVAL / DCLTN_BUT -> PU LOV_DCLTN = Popup LOV, '
              'DCLTN_DT = Additional Output; WHEN-VALIDATE-ITEM = DCLTN_NBR_VALIDATION)')),
    (R_DCLTN, 'DCLTN_DT', None, 'NATIVE_TEXT_FIELD', 'تــاريخ البيـــان', None, False, 3,
     dict(req=True, mask=HIJRI, hijri=True, maxlen=10, locked=True,
          src='DECLARATIONS.DCLTN_DT (non-database Hijri, Required, Enabled No = filled by the LOV only; WHEN-VALIDATE-ITEM '
              'HIJDATE.VALID_HIJ_DATE; POST-CHANGE / POST-BLOCK :GLOBAL.DCLTN_ISN)')),
]

SEARCH_ITEMS = [
    (R_SEARCH, 'DO_NBR', None, 'NATIVE_NUMBER_FIELD', 'رقم اذن التسليم', None, True, 3,
     dict(maxlen=11, persistent=True,
          src='SEA_DLVY_ORDERS.DO_NBR (query item; PRE-QUERY: the query needs a delivery order number)')),
    (R_SEARCH, 'DO_ISS_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ اصدار الأذن', None, False, 3,
     dict(mask=HIJRI, hijri=True, maxlen=10, persistent=True,
          src='SEA_DLVY_ORDERS.DO_ISS_DT (query item, Hijri; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE; KEY-LISTVAL / '
              'KEY-F4 Hijri calendar = the Hijri date item of the theme)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_DCLTN, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'DECLARATIONS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_DCLTN, 'ORDER_PK', None, None, 'Y', None,
     'the current SEA_DLVY_ORDERS record (URL-safe ROWID; link column of the grid SEA_DLVY_ORDERS)'),
    (R_DCLTN, 'DCLTN_DIRECTION', None, None, 'Y', '1', 'import declarations in the LOV (LOV_DIRECTION_DECLARATIONS 1)'),
    (R_DCLTN, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of ATTACH (+ Mawani alert)'),
    (R_DCLTN, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_DCLTN, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]

PERSISTENT_HIDDEN = {'ORDER_PK', 'DCLTN_DIRECTION'}

URL_ROWID = "TRANSLATE(ROWIDTOCHAR(sdo.ROWID), '+/', '-_')"   # URL-safe: a '+' in f?p arrives as a space

SDO_SQL = '\n'.join([
    '-- block SEA_DLVY_ORDERS: PRE-QUERY DEFAULT_WHERE = not attached or attached to this declaration, the queried',
    "-- DO_NBR, DO_ISS_DT >= 01-01-1447 (Forms Hijri literal, mask MI-MM-YYYY); no DO_NBR = no row (spec D4).",
    'SELECT ROWIDTOCHAR(sdo.ROWID) AS row_id, %s AS order_pk,' % URL_ROWID,
    "       'اختيار' AS choose_order, sdo.do_nbr, FORMS_APX.HIJRI_TEXT(sdo.do_iss_dt) AS do_iss_dt,",
    "       CASE WHEN sdo.dcltn_isn = d.dcltn_isn THEN 'مرتبط' ELSE 'غير مرتبط' END AS u_do, sdo.port_cd,",
    '       sdo.shpg_agnt_nbr',
    '  FROM declarations d, sea_dlvy_orders sdo',
    ' WHERE d.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND (sdo.dcltn_isn IS NULL OR sdo.dcltn_isn = d.dcltn_isn)',
    '   AND TO_CHAR(sdo.do_nbr) = TRIM(:P5102_DO_NBR)',
    "   AND sdo.do_iss_dt >= TO_DATE('01-01-1447', 'MI-MM-YYYY')",
    '   AND (:P5102_DO_ISS_DT IS NULL OR sdo.do_iss_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P5102_DO_ISS_DT))'])

SDI_SQL = '\n'.join([
    '-- block SEA_DLVY_ITEMS: items of the current order (relation DO_NBR / DO_ISS_DT / PORT_CD / SHPG_AGNT_NBR);',
    '-- block ORDER BY PRCSD_ITEM_SEQ = grid sorting by the user (no ORDER BY in an IG).',
    'SELECT ROWIDTOCHAR(sdi.ROWID) AS row_id, sdi.mfst_type, sdi.mfst_nbr, FORMS_APX.HIJRI_TEXT(sdi.mfst_dt) AS mfst_dt,',
    '       sdi.bl_seq, sdi.item_seq, sdi.prcsd_item_seq, FORMS_APX.HIJRI_TEXT(sdi.do_iss_dt) AS do_iss_dt, sdi.port_cd,',
    '       sdi.shpg_agnt_nbr, sdi.do_nbr',
    '  FROM sea_dlvy_orders sdo, sea_dlvy_items sdi',
    ' WHERE sdo.ROWID = CHARTOROWID(:P5102_ORDER_PK)',
    '   AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr AND sdi.do_nbr = sdo.do_nbr',
    '   AND sdi.do_iss_dt = sdo.do_iss_dt'])

CHOOSE_URL = 'f?p=&APP_ID.:5102:&SESSION.::&DEBUG.::P5102_ORDER_PK:&ORDER_PK.'

T, PK, H, L = 'text', 'pk', 'hidden', 'link'
GRIDS = [
    dict(key='5102:plug:SEA_DLVY_ORDERS', block='SEA_DLVY_ORDERS', title='أذونات التسليم', seq=20, uid='510200000210',
         sql=SDO_SQL, items='P5102_DO_NBR,P5102_DO_ISS_DT', empty='يجب أن يتم البحث برقم أذن تسليم محدد', link=CHOOSE_URL,
         display=RECORD,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('ORDER_PK', None, 'VARCHAR2', H), ('CHOOSE_ORDER', 'الإذن', 'VARCHAR2', L),
               ('DO_NBR', 'رقم اذن التسليم', 'NUMBER', T), ('DO_ISS_DT', 'تاريخ اصدار الأذن', 'VARCHAR2', T),
               ('U_DO', 'الربط', 'VARCHAR2', T),
               ('PORT_CD', None, 'NUMBER', H), ('SHPG_AGNT_NBR', None, 'NUMBER', H)],
         src='SPSS5102.SEA_DLVY_ORDERS (4 rows, update of DCLTN_ISN only through the check box U_DO = button ATTACH of '
             'the current order region; U_DO shown as text; link column = the current record, master of SEA_DLVY_ITEMS)'),
    dict(key='5102:plug:SEA_DLVY_ITEMS', block='SEA_DLVY_ITEMS', title='أصناف اذن التسليم', seq=30, uid='510200000310',
         sql=SDI_SQL, items='P5102_ORDER_PK', empty='اختر إذن التسليم لعرض أصنافه', display=ORDER,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('MFST_TYPE', 'نوع المانفيست', 'NUMBER', T),
               ('MFST_NBR', 'رقم المانفيست', 'NUMBER', T), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', T),
               ('BL_SEQ', 'مسلسل البوليصة', 'NUMBER', T), ('ITEM_SEQ', 'المسلسل بالبوليصة', 'NUMBER', T),
               ('PRCSD_ITEM_SEQ', None, 'NUMBER', H), ('DO_ISS_DT', None, 'VARCHAR2', H), ('PORT_CD', None, 'NUMBER', H),
               ('SHPG_AGNT_NBR', None, 'NUMBER', H), ('DO_NBR', None, 'NUMBER', H)],
         src='SPSS5102.SEA_DLVY_ITEMS (6 rows, query only, detail of the current SEA_DLVY_ORDERS record; MFST_TYPE LOV '
             'CGDV$SEA_DLVY_ITEMS_MFST_TYPE not used in a query-only block)'),
]

FORM_INIT = "'INIT'"
SEARCH_REQ = ":REQUEST = 'EXECUTE_QUERY'"
ORDERS_REQ = ":REQUEST = 'ORDERS_QUERY'"
ATTACH_REQ = ":REQUEST = 'ATTACH'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS5102.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of DECLARATIONS)', None, None),
    ('BEFORE_HEADER', 15, 'PARAMETERS',
     ":P5102_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P5102_MODULE_ID, FORM_NAME => 'SPSS5102');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 20, 'ORDER_PK CHECK',
     'SPSS5102.ORDER_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK, P_ORDER_PK => :P5102_ORDER_PK);', None,
     'the current order is free or attached to the declaration shown', None, None),
    ('BEFORE_HEADER', 40, 'P0_PAGE_PK', ':P5102_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 45, 'Initialize form DECLARATIONS', FORM_INIT, None, 'block DECLARATIONS fetch (query only)',
     None, R_DCLTN),
    ('BEFORE_HEADER', 50, 'DECLARATIONS POST-QUERY',
     'SPSS5102.DECLARATIONS_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_DCLTN_NBR => :P5102_DCLTN_NBR, '
     'P_DCLTN_DT => :P5102_DCLTN_DT);',
     RECORD, 'DECLARATIONS: the non-database DCLTN_NBR / DCLTN_DT of the declaration shown', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P5102_MODULE_ID, P_HERO_TITLE => :P5102_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 10, 'DECLARATIONS EXECUTE-QUERY',
     'SPSS5102.DCLTN_EXECUTE_QUERY(P_DCLTN_NBR => :P5102_DCLTN_NBR, P_DCLTN_DT => :P5102_DCLTN_DT, '
     'P_PAGE_PK => :P0_PAGE_PK, P_ORDER_PK => :P5102_ORDER_PK, P_DO_NBR => :P5102_DO_NBR, P_DO_ISS_DT => :P5102_DO_ISS_DT);',
     SEARCH_REQ, 'DCLTN_NBR.KEY-NEXT-ITEM / POST-BLOCK (:GLOBAL.DCLTN_ISN of the declaration)', None, None),
    ('AFTER_SUBMIT', 20, 'SEA_DLVY_ORDERS EXECUTE-QUERY',
     'SPSS5102.ORDERS_EXECUTE_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_DO_NBR => :P5102_DO_NBR, '
     'P_DO_ISS_DT => :P5102_DO_ISS_DT, P_ORDER_PK => :P5102_ORDER_PK);',
     ORDERS_REQ, 'SEA_DLVY_ORDERS enter-query / execute-query (PRE-QUERY on DO_NBR)', None, None),
    ('AFTER_SUBMIT', 30, 'ATTACH',
     'SPSS5102.ATTACH_DECLARATION(P_PAGE_PK => :P0_PAGE_PK, P_ORDER_PK => :P5102_ORDER_PK, '
     'P_CURR_PORT_CD => :P_CURR_PORT_CD, P_MESSAGE => :P5102_FUNCTION_MESSAGE);',
     ATTACH_REQ + ' AND ' + ORDER,
     'U_DO.WHEN-CHECKBOX-CHANGED + TOOLBAR.SAVE (label ربط) + FORM.POST-DATABASE-COMMIT (Mawani)',
     '&P5102_FUNCTION_MESSAGE.', None),
]

VALIDATIONS = [   # name, item, code, condition, source
    ('DCLTN_DT VALIDATION', 'DCLTN_DT', 'RETURN SPSS5102.DCLTN_DT_VALIDATION(P_DCLTN_DT => :P5102_DCLTN_DT);', SEARCH_REQ,
     'DECLARATIONS.DCLTN_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('DCLTN_NBR VALIDATION', 'DCLTN_NBR',
     'RETURN SPSS5102.DCLTN_NBR_VALIDATION(P_DCLTN_NBR => :P5102_DCLTN_NBR, P_DCLTN_DT => :P5102_DCLTN_DT);', SEARCH_REQ,
     'DECLARATIONS.DCLTN_NBR.WHEN-VALIDATE-ITEM / POST-BLOCK (the declaration exists)'),
    ('DO_ISS_DT VALIDATION', 'DO_ISS_DT', 'RETURN SPSS5102.DCLTN_DT_VALIDATION(P_DCLTN_DT => :P5102_DO_ISS_DT);', ORDERS_REQ,
     'SEA_DLVY_ORDERS.DO_ISS_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('DO_NBR VALIDATION', 'DO_NBR', 'RETURN SPSS5102.DO_NBR_VALIDATION(P_DO_NBR => :P5102_DO_NBR);', ORDERS_REQ,
     'SEA_DLVY_ORDERS.PRE-QUERY (يجب أن يتم البحث برقم أذن تسليم محدد)'),
]

COMPUTATIONS = []

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = []     # PU EXEC_FUNS / ADJ_FUNS are NULL in the form

ATTACH_CONFIRM = 'سيتم ربط إذن التسليم بالبيان'     # APEX-only confirm (Forms: tick + SAVE, spec D5)

def confirm_js(text, request):
    return ("apex.message.confirm('%s', function (ok) { if (ok) { apex.page.submit({request: '%s', "
            "showWait: true}); } });" % (text, request))

ENTER_JS = "apex.page.submit({request: 'EXECUTE_QUERY', showWait: true});"
ORDERS_JS = "apex.page.submit({request: 'ORDERS_QUERY', showWait: true});"

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('DCLTN KEY-NEXT-ITEM', 'keyup', ('ITEM', 'P5102_DCLTN_NBR,P5102_DCLTN_DT'),
     ('JAVASCRIPT_EXPRESSION', 'this.browserEvent.which === 13'), False, [dict(action='JS', code=ENTER_JS)],
     'DECLARATIONS.DCLTN_NBR.KEY-NEXT-ITEM (timer EXIST -> next block)'),
    ('DCLTN_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P5102_DCLTN_DT'), ('NOT_NULL', None), False,
     [chk('SPSS5102.DCLTN_DT_VALIDATION(P_DCLTN_DT => :P5102_DCLTN_DT)', I('DCLTN_DT')),
      chk('SPSS5102.DCLTN_NBR_VALIDATION(P_DCLTN_NBR => :P5102_DCLTN_NBR, P_DCLTN_DT => :P5102_DCLTN_DT)',
          I('DCLTN_NBR', 'DCLTN_DT'))],
     'DECLARATIONS.DCLTN_DT.WHEN-VALIDATE-ITEM + DCLTN_NBR.WHEN-VALIDATE-ITEM (the date completes the key)'),
    ('DO_NBR KEY-EXEQRY', 'keyup', ('ITEM', 'P5102_DO_NBR,P5102_DO_ISS_DT'),
     ('JAVASCRIPT_EXPRESSION', 'this.browserEvent.which === 13'), False, [dict(action='JS', code=ORDERS_JS)],
     'FORM.KEY-EXEQRY on SEA_DLVY_ORDERS (execute the query of the delivery order)'),
    ('DO_ISS_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P5102_DO_ISS_DT'), ('NOT_NULL', None), False,
     [chk('SPSS5102.DCLTN_DT_VALIDATION(P_DCLTN_DT => :P5102_DO_ISS_DT)', I('DO_ISS_DT'))],
     'SEA_DLVY_ORDERS.DO_ISS_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('ATTACH WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '5102:btn:ATTACH'), None, False,
     [dict(action='JS', code=confirm_js(ATTACH_CONFIRM, 'ATTACH'))],
     'SEA_DLVY_ORDERS.U_DO.WHEN-CHECKBOX-CHANGED (tick) + TOOLBAR.SAVE (label ربط) - spec D5'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck
gen_common.load(globals(), 'search')   # search page <page>01 (user request 2026-12-17)

def rds_child(text):
    """the first create_page_plug of text gets p_include_in_reg_disp_sel_yn Y (detail of the Region Display Selector)"""
    t = re.sub(r"(,p_plug_display_sequence=>\d+\n)", r"\1,p_include_in_reg_disp_sel_yn=>'Y'\n", text, count=1)
    assert "p_include_in_reg_disp_sel_yn=>'Y'" in t, 'RDS flag'
    return t

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS5102/f345_spss5102.sql
-- Generated by: Claude Code (scripts/gen_apex_spss5102.py, step 04) from
--               analysis/SPSS5102/SPSS5102_apex_page_spec.md, %s, form SPSS5102 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: query-only native Form region
--               DECLARATIONS (key ROWID, DCLTN_NBR / DCLTN_DT are the search) + Region Display Selector with the
--               read-only grids SEA_DLVY_ORDERS / SEA_DLVY_ITEMS + static regions ORDER_SEARCH / CURRENT_ORDER
--               (ATTACH); one-line calls into package SPSS5102 (version 001) and FORMS_APX; LOV_APX unchanged (060).
-- Contents    : component export INTO application 203530: shared LOV %s, page 5102 (main; no search page).
--               Reuses the page group SPSS (SPSS1100) and the LOV_APX function LOV_DIRECTION_DECLARATIONS (054).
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

LOCK_ATTR = 'readonly tabindex="-1" style="pointer-events:none"'

def items(P_, rows, seq, form_region):
    for region, name, col, kind, label, dt, newline, span, x in rows:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']),
                  **{a: v for a, v in x.items() if a not in ('src', 'locked')})
        text_ = page_item(PG, R_DCLTN if form_region else region, seq, it, form_region=form_region)
        if x.get('locked'):   # Enabled = false: locked, still submitted (CLAUDE.md 3l, as SPSS5100)
            # a locked Hijri item is not typed: its placeholder attribute is replaced by the lock
            text_ = re.sub(r"\n,p_tag_attributes=>[^\n]*", '', text_, count=1)
            text_ = text_.replace("\n,p_is_persistent=>", "\n,p_tag_attributes=>%s\n,p_is_persistent=>" % q(LOCK_ATTR), 1)
        P_.append(text_)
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
        ('p_page_comment', src('SPSS5102.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS5102.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-link" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">التسليم</div><div class="cg-hero-t">&P5102_HERO_TITLE.</div>'
            '<div class="cg-hero-d">ربط البيان الجمركي بأذونات التسليم غير المرتبطة</div></div></div></div>')
    nid('5102:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('5102:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('DECLARATIONS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS5102.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region(R_DCLTN, 'البيان الجمركي', 'DECLARATIONS', 10, 'DECLARATIONS', '',
                  'SPSS5102.DECLARATIONS (master, single record, base table DECLARATIONS; nothing saved: query only; key '
                  'mode ROWID; the non-database DCLTN_NBR / DCLTN_DT are the search) / spec 3'))
    A(button(PG, '5102:btn:EXECUTE_QUERY', R_DCLTN, 40, 'EXECUTE_QUERY', 'بحث', 'fa-search', 'cg-b-search', 'SUBMIT',
             'SPSS5102 DCLTN_NBR.KEY-NEXT-ITEM / WHEN-TIMER-EXPIRED (the declaration key) / spec 3'))
    A(static_region(R_SEARCH, 'البحث عن إذن التسليم', 'ORDER_SEARCH', 12, None,
                    'SPSS5102 SEA_DLVY_ORDERS enter-query items DO_NBR / DO_ISS_DT (PRE-QUERY: a delivery order number '
                    'is needed) / spec 3', condition=RECORD))
    A(button(PG, '5102:btn:ORDERS_QUERY', R_SEARCH, 30, 'ORDERS_QUERY', 'بحث', 'fa-search', 'cg-b-search', 'SUBMIT',
             'SPSS5102 FORM.KEY-EXEQRY on SEA_DLVY_ORDERS / spec 3'))
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('التفاصيل')), ('p_region_name', q('DECLARATIONS_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '15'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS5102 detail blocks SEA_DLVY_ORDERS / SEA_DLVY_ITEMS of canvas CG$PAGE_1 (no tab '
                               'canvas) -> Region Display Selector with Show All (template Tabs Container) / spec 2'))]))
    UNCERTAIN.add('Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD / 02 Y / 03 N, template Tabs '
                  'Container (as SPSS6100); p_include_in_reg_disp_sel_yn on the grids')
    for g in GRIDS:
        gl = list_grid(PG, g, None, g.get('link'))
        gl[0] = rds_child(gl[0])
        P_.extend(gl)
    A(static_region(R_ORDER, 'إذن التسليم المختار', 'CURRENT_ORDER', 40, None,
                    'SPSS5102 current SEA_DLVY_ORDERS record: check box U_DO + TOOLBAR.SAVE (label ربط) / spec 3',
                    condition=ORDER))
    A(button(PG, '5102:btn:ATTACH', R_ORDER, 10, 'ATTACH', 'ربط', 'fa-link', 'cg-b-save',
             'DEFINED_BY_DA', 'SPSS5102 SEA_DLVY_ORDERS.U_DO + TOOLBAR.SAVE (DCLTN_DT.POST-CHANGE: label ربط) / spec 3'))
    nid('5102:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('5102:branch:STAY')), ('p_branch_name', q('SPSS5102 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:5102:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the declaration after EXECUTE_QUERY / ORDERS_QUERY / ATTACH (P0_PAGE_PK kept) / spec 3'))]))
    seq = items(P_, DCLTN_ITEMS, 0, True)
    seq = items(P_, SEARCH_ITEMS, 500, False)
    seq = 1000
    for region, name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(col == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS, 1):
        A(computation(PG, n, PI + item, expr, s))
    for n, (name, item, code, cond_, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond_, s))
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '5102:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS5102 ' + s + ' / spec 4', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS5102 ' + s + ' / spec 4', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_05102', '\n'.join(P_))

def gen():
    out = [header()]
    W = out.append
    out.extend(shared_components())
    W(main_page())
    W(search_page_for(declaration_search('d.dcltn_type_cd IN (1, 2)', note='import types 1 / 2, as LOV_DIRECTION_DECLARATIONS direction 1')))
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
    os.makedirs(os.path.join(ROOT, 'work', FORM, 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', FORM, 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
