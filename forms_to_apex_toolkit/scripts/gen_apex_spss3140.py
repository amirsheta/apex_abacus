# -*- coding: utf-8 -*-
"""
gen_apex_spss3140.py - step 04: APEX 21.2 component export of SPSS3140 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS3140 (export container entry by the gate): the control block SEARCH_BLK (container number), the query-only
container VC (VSSL_CNTNRS, MFST_TYPE IN (2, 6), CNTNR_STA_CD 0, newest manifest first), the read-only items VBI of the
container (VSSL_BL_ITEMS, 3 rows) and the non-database entry block BL_ITEM_ENT. Layout: page 3140 = static region
SEARCH_BLK + query-only Form region VC (key ROWID = P0_PAGE_PK) + read-only grid VBI (selected row = the current VBI
record) + static region BL_ITEM_ENT; search page 314001 = the open export containers (the other records of the VC
query); the functions of PU EXEC_FUNS on the f345 functions drawer: ALLOW_CNTNR_ENTRY / DELET_CONTNR_ENTRY -> page
submit EXECUTE_FUNCTION (process EXECUTE-FUNCTION = SPSS3140.EXEC_FUNS). New shared LOVs LOV_BA_OUT_REQS /
LOV_BA_OUT_ITEMS (LOV_APX 013); LOV_BL_ITEM_ENTRY_LOC (SPSS3120 export) reused.
Helpers and checks cloned from scripts/gen_apex_spss3130.py, shared LOVs from gen_apex_spss2400.py, the function
submit from gen_apex_spss3120.py.

Design: analysis/SPSS3140/SPSS3140_apex_page_spec.md. The design data is in this file (ITEMS, HIDDEN, VBI_GRID,
PROCESSES, DAS ...): change it here and re-run.

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOVs, items, ids)
  apex/*/f345_*.sql                   every component export (id clashes)
  plsql/SPSS3140/spss3140_spec.sql    members of package SPSS3140 (checks)
Writes
  apex/SPSS3140/f345_spss3140.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS3140/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss3140.py
"""
import os, re, sys, json, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import number_only      # Number Field items: CSS class number_only + one page-load handler on page 0
import functions_drawer # the FUNCS region is on page 0, never on a form page
import item_icons       # Post Text icon next to every entry item
import items_to_submit  # every page item a query / LOV / FOS call reads is in its Items to Submit
import never_process    # no disabled (condition Never) page process (user request 2026-11-30)
import tabs_container   # child regions of a Tabs Container in its slot Tabs (user request 2026-11-30)
import ig_column_action # a DA action with grid columns is the native Execute Server-side Code (user report 2026-11-30)
import ig_sort          # IG source query without ORDER BY: report column sorting (user request 2026-11-30)
import client_condition # an item in an item-type client-side condition has a default value (user rule 2026-11-26)
import search_page      # a search page <page>01 shows every row on opening (user request 2026-11-26)
import readonly_text    # database items: readonly Text Field, never Display Only (sent on submit)
import lock_items       # no Disable / Enable of items (user decision 2026-11-26)
import lov_apx          # shared LOVs: function body returning SQL, code in LOV_APX (CLAUDE.md 4d)
import cic_amsg         # Des$Form_errors.MSGGETTEXT texts of the library CIC_AMSG (user review 2026-11-29)
import forms_apx_helpers
import parameter_names

REF = os.path.join(ROOT, 'apex', 'Reference', 'f345.sql')
PKG = os.path.join(ROOT, 'plsql', 'SPSS3140', 'spss3140_spec.sql')
OUT = os.path.join(ROOT, 'apex', 'SPSS3140', 'f345_spss3140.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + 'SPSS3140' + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
DATE, STAMP = '2026-12-02', '20261202000000'
FORM = 'SPSS3140'
PG, PG_SEARCH = 3140, 314001
PI = 'P3140_'
SHARED_BASE = 83140                # SPSS forms: 8 + form number
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
TITLE = 'دخول الحاويات - الصادر'

F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322')
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI
SAVED = 'تم الحفظ بنجاح'

# ============================================================================= design data (spec sections 4-12)
APP_ITEMS = []      # P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID are f345 items
LOVS = [   # name, LOV_APX call, list columns (Popup LOV; 4th value = hidden column, only an Additional Output), source
    ('LOV_BA_OUT_REQS', lov_apx.call('LOV_BA_OUT_REQS', P_PORT_ITEM='P3140_PORT_CD3', P_IMPORTER_ITEM='P3140_DCLTN_AGENT_NBR'),
     [('D', 'رقم طلب الأخراج', 'NUMBER'), ('OUT_REQ_DT', 'تاريخ طلب الإخراج', 'VARCHAR2'),
      ('OUT_OWNR_NM', 'مالك البضاعة المخرجة', 'VARCHAR2'), ('IMPR_NBR', 'المستورد', 'NUMBER')],
     'PU CALL_OUT_REQ_NBR_LOV -> LOV form LOV_BA_OUT_REQS (P_PORT_CD = VC.PORT_CD3, P_IMPR_NBR = VBI.DCLTN_AGENT_NBR, '
     'P_REQ_STA_CD 4; window title قائمة طلبات إخراج بضائع من منطقة الإيداع; R = the number, no _PK item)'),
    ('LOV_BA_OUT_ITEMS', lov_apx.call('LOV_BA_OUT_ITEMS', P_PORT_ITEM='P3140_PORT_CD3', P_REQ_NBR_ITEM='P3140_EXIT_REQ_NBR',
                                      P_REQ_DT_ITEM='P3140_EXIT_REQ_DT'),
     [('D', 'مسلسل الصنف بطلب الأخراج', 'NUMBER'), ('STRG_REQ_NBR', 'رقم طلب التخزين', 'NUMBER'),
      ('STRG_REQ_DT', 'تاريخ طلب التخزين', 'VARCHAR2'), ('STRD_ITEM_SEQ', 'م بطلب التخزين', 'NUMBER'),
      ('GDS_DESC', 'وصف صنف التخزين', 'VARCHAR2')],
     'PU CALL_OUT_ITEMS_LOV -> LOV form LOV_BA_OUT_ITEMS (TODO: MISSING SOURCE, built from LOV_BA_OUT_ITEMS_LOA; P_PORT_CD, '
     'P_REQ_NBR / P_REQ_DT = EXIT_REQ_NBR / EXIT_REQ_DT; window title قائمة أصناف طلبات إخراج بضائع من منطقة الإيداع)'),
]
REUSED_LOVS = ['LOV_BL_ITEM_ENTRY_LOC']
MESSAGES = []       # VC / VBI are query only: no constraint message
DECIMAL_ITEMS = ()
USERS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'

# ----------------------------------------------------------------------------- page 3140
R_SEARCH, R_VC, R_VBI, R_ENT = '3140:plug:SEARCH_BLK', '3140:plug:VC', '3140:plug:VBI', '3140:plug:BL_ITEM_ENT'
RECORD = ':P0_PAGE_PK IS NOT NULL'
HIJRI = '&P3140_HIJRI_DATE_FORMAT.'
EXIT_ITEMS = 'P3140_EXIT_REQ_NBR,P3140_EXIT_REQ_DT,P3140_OUT_ITEM_SEQ'
EXIT_VALUES = EXIT_ITEMS
# items in canvas order: region, name, column, type, label, data type, newline, span, extra
ITEMS = [
    (R_SEARCH, 'SEARCH_CNTNR', None, 'NATIVE_TEXT_FIELD', 'رقم الحاوية', None, True, 4,
     dict(maxlen=30, src='SEARCH_BLK.SEARCH_CNTNR (Required; hint أدخل رقم الحاوية المطلوب استعراض بضائعها; KEY-NEXT-ITEM '
                         '= EXECUTE_QUERY of VC: CNTNR_MRK LIKE :SEARCH_CNTNR)')),
    (R_VC, 'CNTNR_MRK', 'CNTNR_MRK', 'NATIVE_DISPLAY_ONLY', 'رقم الحاوية', 'VARCHAR2', True, 3,
     dict(send=True, src='VC.CNTNR_MRK (العلامة المميزة, query only)')),
    (R_VC, 'MFST_NBR3', 'MFST_NBR', 'NATIVE_DISPLAY_ONLY', 'مانفيست', 'NUMBER', False, 2,
     dict(send=True, src='VC.MFST_NBR3 (column MFST_NBR, query only; LOV CGFK$VC_MFST_NBR3 of a query-only item - none)')),
    (R_VC, 'MFST_DT3', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ مانفيست', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='VC.MFST_DT3 (column MFST_DT, Hijri, Insert / Update Allowed = false)')),
    (R_VC, 'MEAN_MFST_TYPE3', None, 'NATIVE_DISPLAY_ONLY', 'نوعه', None, False, 2,
     dict(src='VC.MEAN_MFST_TYPE3 (non-database; POST-QUERY texts / MFST_TYPE3.POST-CHANGE CG_REF_CODES MFST_TYPES)')),
    (R_VC, 'CNTNR_SEQ2', 'CNTNR_SEQ', 'NATIVE_DISPLAY_ONLY', 'تاريخ حاوية', 'NUMBER', False, 1,
     dict(send=True, src='VC.CNTNR_SEQ2 (column CNTNR_SEQ, hint مسلسل الحاوية; prompt of the form kept)')),
    (R_VC, 'L_CNTT_CNTNR_TYPE', None, 'NATIVE_DISPLAY_ONLY', 'نوع الحاوية', None, False, 2,
     dict(src='VC.L_CNTT_CNTNR_TYPE (non-database; POST-QUERY CGFK$QRY_VC_VC_CT_FK)')),
    (R_ENT, 'ENTRY_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ الادخـــــال', None, True, 2,
     dict(hijri=True, maxlen=10, src='BL_ITEM_ENT.ENTRY_DT (Required, Hijri; WHEN-NEW-FORM-INSTANCE := HIJDATE.CUR_HIJ_DATE; '
                                     'WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE)')),
    (R_ENT, 'ENTRY_LOC_CD', None, 'NATIVE_SELECT_LIST', 'جهة الادخال', None, False, 2,
     dict(lov='LOV_BL_ITEM_ENTRY_LOC', lov_null='NO', default='1',
          src='BL_ITEM_ENT.ENTRY_LOC_CD (List Item, Required, Initial Value 1; CGDV CG_REF_CODES BL_ITEM_ENTRY_LOC; '
              'WHEN-LIST-CHANGED shows the exit request items for 4)')),
    (R_ENT, 'ENTRY_RMRKS', None, 'NATIVE_TEXT_FIELD', 'ملاحظــــــــــــات', None, False, 8,
     dict(maxlen=200, src='BL_ITEM_ENT.ENTRY_RMRKS (BL_ITEM_ENTRIES.ENTRY_RMRKS)')),
    (R_ENT, 'EXIT_REQ_NBR', None, 'NATIVE_POPUP_LOV', 'طلب الاخراج', None, True, 3,
     dict(lov='LOV_BA_OUT_REQS', outputs='OUT_REQ_DT:P3140_EXIT_REQ_DT', cascade='P3140_DCLTN_AGENT_NBR',
          src='BL_ITEM_ENT.EXIT_REQ_NBR (shown for ENTRY_LOC_CD 4; KEY-LISTVAL / BTN_LOV -> CALL_OUT_REQ_NBR_LOV = Popup '
              'LOV LOV_BA_OUT_REQS on the item, no _PK item (user 2026-12-02); the number repeats: no manual entry, '
              ':GLOBAL.OUT_REQ_DT = Additional Output; cascading parent DCLTN_AGENT_NBR of the selected VBI row)')),
    (R_ENT, 'EXIT_REQ_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ الاخراج', None, False, 2,
     dict(tag='readonly tabindex="-1"', src='BL_ITEM_ENT.EXIT_REQ_DT (Hijri; MAKE_FIELD_ENTRABLE FALSE; :GLOBAL.'
                                             'OUT_REQ_DT = Additional Output of the P3140_EXIT_REQ_NBR Popup LOV)')),
    (R_ENT, 'OUT_ITEM_SEQ', None, 'NATIVE_POPUP_LOV', 'مسلسل الصنف', None, False, 3,
     dict(lov='LOV_BA_OUT_ITEMS', cascade='P3140_EXIT_REQ_NBR,P3140_EXIT_REQ_DT', src='BL_ITEM_ENT.OUT_ITEM_SEQ (MAKE_FIELD_ENTRABLE FALSE, set by CALL_OUT_ITEMS_LOV = '
                                      'Popup LOV LOV_BA_OUT_ITEMS, spec D4)')),
]
HIDDEN = [   # name, column, data type, value protected, default, source
    ('ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_CNTNRS ROWID (Form region primary key, = P0_PAGE_PK)'),
    ('MFST_TYPE3', 'MFST_TYPE', 'NUMBER', 'Y', None, 'VC.MFST_TYPE3 (column MFST_TYPE, Visible = false)'),
    ('PORT_CD3', 'PORT_CD', 'NUMBER', 'Y', None, 'VC.PORT_CD3 (column PORT_CD, Visible = false; LOV_BA_OUT_REQS / _ITEMS port)'),
    ('CNTNR_TYPE_CD', 'CNTNR_TYPE_CD', 'NUMBER', 'Y', None, 'VC.CNTNR_TYPE_CD (Visible = false)'),
    ('BL_SEQ2', None, None, 'N', None, ':VBI.BL_SEQ2 of the current VBI record = row selected in the grid VBI'),
    ('ITEM_SEQ2', None, None, 'N', None, ':VBI.ITEM_SEQ2 of the current VBI record = row selected in the grid VBI'),
    ('DCLTN_AGENT_NBR', None, None, 'N', None,
     ':VBI.DCLTN_AGENT_NBR of the current VBI record (P_IMPR_NBR of LOV_BA_OUT_REQS)'),
    ('JOIN_DCLTN_NBR', None, None, 'Y', None, 'SEARCH_CNTNR.KEY-NEXT-ITEM JOIN_EXP_DEC_DATA: statistical declaration number'),
    ('JOIN_DCLTN_DT', None, None, 'Y', None, 'SEARCH_CNTNR.KEY-NEXT-ITEM JOIN_EXP_DEC_DATA: statistical declaration date'),
    ('JOIN_IMPR_NAME', None, None, 'Y', None, 'SEARCH_CNTNR.KEY-NEXT-ITEM JOIN_EXP_DEC_DATA: exporter name'),
    ('POST_QUERY_MESSAGE', None, None, 'Y', None, 'VC.POST-QUERY alerts (already left the gate, yard time, container type)'),
    ('OPERATION_YARD_IN', None, None, 'Y', None,
     'BL_ITEM_ENT.OPERATION_YARD_IN (not on a canvas; VC.POST-QUERY CNTNR_TIME, DD-MM-RRRR HH24:MI:SS)'),
    ('OPERATION_YARD_OUT', None, None, 'Y', None,
     'BL_ITEM_ENT.OPERATION_YARD_OUT (not on a canvas; VC.POST-QUERY CNTNR_TIME, DD-MM-RRRR HH24:MI:SS)'),
    ('ENTRY_TYPE_CD', None, None, 'Y', '1',
     'BL_ITEM_ENT.ENTRY_TYPE_CD (not on a canvas; WHEN-NEW-FORM-INSTANCE := 1, CG_REF_CODES ENTRY_TYPES 1 حاوية كاملة)'),
    ('EXIT_REQ_MESSAGE', None, None, 'N', None, 'alert of CALL_OUT_REQ_NBR_LOV (FOS EXIT_REQ_NBR_VALIDATE_ITEM)'),
    ('FUNCTION_CODE', None, None, 'N', None, 'function being executed (drawer DA; process EXECUTE-FUNCTION)'),
    ('FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS (STR.DISPALERT INFORMATION)'),
    ('ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions filter (PU ADJ_FUNS: SPSS3140.ADJ_FUNS)'),
    ('MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID'),
    ('HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    ('HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]

# read-only grid VBI (Designer join VBI.PORT_CD2 / MFST_TYPE2 / MFST_NBR2 / MFST_DT2 / CNTNR_SEQ = VC.*)
JOIN = ':P3140_JOIN_DCLTN_NBR'
VBI_GRID = dict(
    key=R_VBI, block='VBI', title='أصناف بوليصة شحن', seq=30, uid='314000000310', display=RECORD,
    src='SPSS3140.VBI (base table VSSL_BL_ITEMS, 3 rows, query only; items of the container VC - Designer join on '
        'PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT / CNTNR_SEQ; POST-QUERY CGFK$QRY_VBI_VBI_VB_FK)',
    sql='\n'.join([
        '-- block VBI: the items of the container VC (no ORDER BY in Forms); POST-QUERY CGFK$QRY_VBI_VBI_VB_FK -> outer joins',
        '-- on VSSL_BLS (L_VB_*), DECLARATIONS (DCLTN_*) and IMPORTERS (IMP2_*). SEARCH_CNTNR.KEY-NEXT-ITEM',
        '-- (JOIN_EXP_DEC_DATA = 1): the statistical declaration of P3140_JOIN_* replaces the declaration columns (spec D2).',
        'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.item_seq AS item_seq2, x.bl_seq AS bl_seq2, l_vb.bl_nbr AS l_vb_bl_nbr,',
        '       x.item_gds_desc,',
        '       CASE WHEN %s IS NOT NULL THEN %s ELSE TO_CHAR(dcltn.dcltn_nbr) END AS dcltn_dcltn_nbr,' % (JOIN, JOIN),
        '       CASE WHEN :P3140_JOIN_DCLTN_DT IS NOT NULL THEN :P3140_JOIN_DCLTN_DT',
        '            ELSE FORMS_APX.HIJRI_TEXT(dcltn.dcltn_dt) END AS dcltn_dcltn_dt,',
        '       CASE WHEN :P3140_JOIN_IMPR_NAME IS NOT NULL THEN :P3140_JOIN_IMPR_NAME',
        '            ELSE imp2.arbc_impr_name END AS imp2_arbc_impr_name,',
        '       dcltn.agent_nbr AS dcltn_agent_nbr',
        '  FROM vssl_cntnrs vc, vssl_bl_items x, vssl_bls l_vb, declarations dcltn, importers imp2',
        ' WHERE vc.ROWID = CHARTOROWID(:P0_PAGE_PK)',
        '   AND x.port_cd = vc.port_cd AND x.mfst_type = vc.mfst_type AND x.mfst_nbr = vc.mfst_nbr',
        '   AND x.mfst_dt = vc.mfst_dt AND x.cntnr_seq = vc.cntnr_seq',
        '   AND l_vb.port_cd (+) = x.port_cd AND l_vb.mfst_type (+) = x.mfst_type AND l_vb.mfst_nbr (+) = x.mfst_nbr',
        '   AND l_vb.mfst_dt (+) = x.mfst_dt AND l_vb.bl_seq (+) = x.bl_seq',
        '   AND dcltn.port_cd (+) = l_vb.port_cd AND dcltn.dcltn_isn (+) = l_vb.dcltn_isn',
        '   AND imp2.port_cd (+) = dcltn.port_cd AND imp2.impr_nbr (+) = dcltn.agent_nbr']),
    items='P3140_JOIN_DCLTN_NBR,P3140_JOIN_DCLTN_DT,P3140_JOIN_IMPR_NAME', empty='لا توجد أصناف بوالص على هذه الحاوية',
    cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('ITEM_SEQ2', 'صنف', 'NUMBER', 'text'),
          ('BL_SEQ2', 'ت. البوليصة', 'NUMBER', 'text'), ('L_VB_BL_NBR', 'رقم البوليصة', 'VARCHAR2', 'text'),
          ('ITEM_GDS_DESC', 'وصف البضاعة حسب الشحن', 'VARCHAR2', 'text'),
          ('DCLTN_DCLTN_NBR', 'رقم البيان', 'VARCHAR2', 'text'), ('DCLTN_DCLTN_DT', 'تاريخ البيان', 'VARCHAR2', 'text'),
          ('IMP2_ARBC_IMPR_NAME', 'اسم المستورد', 'VARCHAR2', 'text'), ('DCLTN_AGENT_NBR', None, 'NUMBER', 'hidden')])

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every open export container while the search text is empty',
    '-- (user request 2026-11-26). The other records of the VC query (block WHERE: MFST_TYPE IN (2, 6), CNTNR_STA_CD 0;',
    '-- CNTNR_MRK LIKE the container number typed on page 3140 when there is one). No port filter, as the block (spec D9).',
    '-- No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vc.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               vc.cntnr_mrk, vc.mfst_nbr, FORMS_APX.HIJRI_TEXT(vc.mfst_dt) AS mfst_dt, vc.mfst_type, vc.cntnr_seq,',
    '               ct.cntnr_type AS l_cntt_cntnr_type, vc.port_cd',
    '          FROM vssl_cntnrs vc, cntnr_types ct',
    '         WHERE vc.mfst_type IN (2, 6) AND NVL(vc.cntnr_sta_cd, 0) = 0',
    '           AND (:P314001_P_SEARCH_CNTNR IS NULL OR vc.cntnr_mrk LIKE :P314001_P_SEARCH_CNTNR)',
    '           AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd) x',
    " WHERE (:P314001_SEARCH IS NULL OR INSTR(UPPER(x.cntnr_mrk || '|' || x.mfst_nbr || '|' || x.mfst_dt || '|' ||",
    "                   x.mfst_type || '|' || x.cntnr_seq || '|' || x.l_cntt_cntnr_type || '|' || x.port_cd),",
    "                   UPPER(TRIM(:P314001_SEARCH))) > 0)"])
SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2', 'link'),
    ('MFST_NBR', 'مانفيست', 'NUMBER', 'text'), ('MFST_DT', 'تاريخ مانفيست', 'VARCHAR2', 'text'),
    ('MFST_TYPE', 'نوعه', 'NUMBER', 'text'), ('CNTNR_SEQ', 'مسلسل الحاوية', 'NUMBER', 'text'),
    ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2', 'text'), ('PORT_CD', 'رمز الجمرك', 'NUMBER', 'text')]
SEARCH_PARAMETERS = ('-- the container number typed on page 3140 (block VC WHERE CNTNR_MRK LIKE :SEARCH_CNTNR)\n'
                     ':P314001_P_SEARCH_CNTNR := :P3140_SEARCH_CNTNR;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

EXEC = ('SPSS3140.EXEC_FUNS(FUNCTION_CODE => :P3140_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ2 => :P3140_BL_SEQ2, '
        'P_ITEM_SEQ2 => :P3140_ITEM_SEQ2, P_JOIN_DCLTN_NBR => :P3140_JOIN_DCLTN_NBR, P_ENTRY_DT => :P3140_ENTRY_DT, '
        'P_ENTRY_TYPE_CD => :P3140_ENTRY_TYPE_CD, P_ENTRY_LOC_CD => :P3140_ENTRY_LOC_CD, P_ENTRY_RMRKS => :P3140_ENTRY_RMRKS, '
        'P_EXIT_REQ_NBR => :P3140_EXIT_REQ_NBR, P_EXIT_REQ_DT => :P3140_EXIT_REQ_DT, P_OUT_ITEM_SEQ => :P3140_OUT_ITEM_SEQ, '
        '%s, P_MESSAGE => :P3140_FUNCTION_MESSAGE);' % USERS)
PROCESSES = [   # point, seq, name, code, condition, source[, success]
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK',
     'SPSS3140.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of VSSL_CNTNRS, URL-safe from page 314001; block WHERE MFST_TYPE IN (2, 6))'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P3140_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P3140_MODULE_ID, FORM_NAME => 'SPSS3140');", None,
     'f345 module id of the Page Functions list'),
    ('BEFORE_HEADER', 50, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS3140.WHEN_NEW_FORM_INSTANCE(P_ENTRY_DT => :P3140_ENTRY_DT, P_ENTRY_TYPE_CD => :P3140_ENTRY_TYPE_CD);', None,
     'FORM.WHEN-NEW-FORM-INSTANCE (ENTRY_DT := HIJDATE.CUR_HIJ_DATE, ENTRY_TYPE_CD := 1)'),
    ('BEFORE_HEADER', 70, 'P0_PAGE_PK', ':P3140_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)'),
    ('BEFORE_HEADER', 80, 'Initialize form', None, None, 'block VC fetch (query only)'),
    ('BEFORE_HEADER', 82, 'POST-QUERY',
     'SPSS3140.POST_QUERY(P_SEARCH_CNTNR => :P3140_SEARCH_CNTNR, P_PAGE_PK => :P0_PAGE_PK, '
     'P_MEAN_MFST_TYPE3 => :P3140_MEAN_MFST_TYPE3, P_L_CNTT_CNTNR_TYPE => :P3140_L_CNTT_CNTNR_TYPE, '
     'P_OPERATION_YARD_IN => :P3140_OPERATION_YARD_IN, P_OPERATION_YARD_OUT => :P3140_OPERATION_YARD_OUT, '
     'P_POST_QUERY_MESSAGE => :P3140_POST_QUERY_MESSAGE);',
     ':P3140_ROW_ID IS NOT NULL', 'VC.POST-QUERY (type meaning, already left the gate, yard times, container type)'),
    ('BEFORE_HEADER', 84, 'SEARCH_CNTNR KEY-NEXT-ITEM',
     'SPSS3140.SEARCH_CNTNR_KEY_NEXT_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_JOIN_DCLTN_NBR => :P3140_JOIN_DCLTN_NBR, '
     'P_JOIN_DCLTN_DT => :P3140_JOIN_DCLTN_DT, P_JOIN_IMPR_NAME => :P3140_JOIN_IMPR_NAME);', None,
     'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM after EXECUTE_QUERY (JOIN_EXP_DEC_DATA: statistical declaration of the '
     'container for the VBI record; empty without a container)'),
    ('BEFORE_HEADER', 88, 'ADJ_FUNS', ':P3140_ADJ_FUNS := SPSS3140.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK);', None,
     'PU ADJ_FUNS (NULL: nothing disabled)'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P3140_MODULE_ID, P_HERO_TITLE => :P3140_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)'),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION', EXEC, ":REQUEST = 'EXECUTE_FUNCTION'",
     'PU EXEC_FUNS ALLOW_CNTNR_ENTRY / DELET_CONTNR_ENTRY (TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P3140_FUNCTION_MESSAGE.'),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS3140.PRE_QUERY(P_SEARCH_CNTNR => :P3140_SEARCH_CNTNR);\n'
     ':P3140_BL_SEQ2 := NULL;\n:P3140_ITEM_SEQ2 := NULL;\n:P3140_DCLTN_AGENT_NBR := NULL;',
     ":REQUEST = 'EXECUTE_QUERY'", 'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM (GO_BLOCK VC; CLEAR_BLOCK; EXECUTE_QUERY)'),
    ('AFTER_SUBMIT', 30, 'PRE-DELETE', 'SPSS3140.PRE_DELETE;', ":REQUEST = 'DELETE'",
     'blocks VC / VBI Delete Allowed = false (page 0 DELETE)'),
]
VALIDATIONS = [   # name, item, code, condition, source
    ('SEARCH_CNTNR REQUIRED', 'SEARCH_CNTNR',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P3140_SEARCH_CNTNR, ITEM_LABEL => 'رقم الحاوية');",
     ":REQUEST = 'EXECUTE_QUERY'", 'SEARCH_BLK.SEARCH_CNTNR (Required = true)'),
    ('ENTRY_DT VALIDATION', 'ENTRY_DT', 'RETURN SPSS3140.ENTRY_DT_VALIDATION(P_ENTRY_DT => :P3140_ENTRY_DT);',
     ":REQUEST = 'EXECUTE_FUNCTION'", 'BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
]
COMPUTATIONS_3140 = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]
FUNCTIONS = [   # code, source
    ('ALLOW_CNTNR_ENTRY', 'PU EXEC_FUNS ALLOW_CNTNR_ENTRY -> DO_INSERT_IN_BL_IT_ENTRY + SADR_INI + X-ray notice'),
    ('DELET_CONTNR_ENTRY', 'PU EXEC_FUNS DELET_CONTNR_ENTRY -> DEL_BL_IT_ENTRY'),
]
SELECTED = "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], '%s') : ''"
ALERT_JS = "apex.message.alert($v('P3140_EXIT_REQ_MESSAGE'));"
DAS_3140 = [   # name, event, selection, client condition, fire on init, actions, source
    ('SEARCH_CNTNR KEY-NEXT-ITEM', 'change', ('ITEM', 'P3140_SEARCH_CNTNR'), ('NOT_NULL', None), False,
     [dict(action='SUBMIT', request='EXECUTE_QUERY')],
     'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM (GO_BLOCK VC; CLEAR_BLOCK; EXECUTE_QUERY)'),
    ('POST-QUERY MESSAGE', 'ready', None, ('JAVASCRIPT_EXPRESSION', "$v('P3140_POST_QUERY_MESSAGE') !== ''"), False,
     [dict(action='NATIVE_ALERT', text='&P3140_POST_QUERY_MESSAGE.')],
     'VC.POST-QUERY (STR.DISPALERT ERROR without failure: already left the gate / yard time; Des$Form_errors.PUSH)'),
    ('VBI SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_VBI), None, False,
     [dict(action='SET_VALUE', item='P3140_BL_SEQ2', js=SELECTED % 'BL_SEQ2'),
      dict(action='SET_VALUE', item='P3140_ITEM_SEQ2', js=SELECTED % 'ITEM_SEQ2'),
      dict(action='SET_VALUE', item='P3140_DCLTN_AGENT_NBR', js=SELECTED % 'DCLTN_AGENT_NBR')],
     'current record of VBI (:VBI.BL_SEQ2 / ITEM_SEQ2 / DCLTN_AGENT_NBR of EXEC_FUNS and CALL_OUT_REQ_NBR_LOV)'),
    ('ENTRY_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P3140_ENTRY_DT'), ('NOT_NULL', None), False,
     [fos('FORMS_APX.CHECK_ERROR(SPSS3140.ENTRY_DT_VALIDATION(P_ENTRY_DT => :P3140_ENTRY_DT));', ['P3140_ENTRY_DT'])],
     'BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('ENTRY_LOC_CD WHEN-LIST-CHANGED', 'change', ('ITEM', 'P3140_ENTRY_LOC_CD'), ('EQUALS', '4'), True,
     [dict(action='NATIVE_SHOW', items=EXIT_ITEMS),
      dict(action='NATIVE_HIDE', items=EXIT_ITEMS, result='FALSE'),
      dict(action='NATIVE_CLEAR', items=EXIT_VALUES, result='FALSE')],
     'BL_ITEM_ENT.ENTRY_LOC_CD.WHEN-LIST-CHANGED (4: exit request items visible; else hidden and cleared) + '
     'FORM.WHEN-NEW-FORM-INSTANCE (hidden)'),
    ('EXIT_REQ_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P3140_EXIT_REQ_DT'), ('NOT_NULL', None), False,
     [fos('SPSS3140.EXIT_REQ_NBR_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_EXIT_REQ_NBR => :P3140_EXIT_REQ_NBR, '
          'P_EXIT_REQ_DT => :P3140_EXIT_REQ_DT, P_OUT_ITEM_SEQ => :P3140_OUT_ITEM_SEQ, '
          'P_EXIT_REQ_MESSAGE => :P3140_EXIT_REQ_MESSAGE);',
          ['P3140_EXIT_REQ_NBR', 'P3140_EXIT_REQ_DT'],
          ['P3140_EXIT_REQ_NBR', 'P3140_EXIT_REQ_DT', 'P3140_OUT_ITEM_SEQ', 'P3140_EXIT_REQ_MESSAGE']),
      dict(action='JS', code=ALERT_JS, when=('NOT_NULL', 'P3140_EXIT_REQ_MESSAGE', None)),
      dict(action='NATIVE_CLEAR', items='P3140_EXIT_REQ_NBR', when=('NOT_NULL', 'P3140_EXIT_REQ_MESSAGE', None)),
      dict(action='JS', code="$('#P3140_OUT_ITEM_SEQ_lov_btn').trigger('click');",
           when=('NULL', 'P3140_EXIT_REQ_MESSAGE', None))],
     'BL_ITEM_ENT.EXIT_REQ_NBR.KEY-LISTVAL -> CALL_OUT_REQ_NBR_LOV (:GLOBAL.OUT_REQ_DT = Additional Output, set after the '
     'number: its change fires this DA; '
     'delivery-order check; then CALL_OUT_ITEMS_LOV = the Popup LOV P3140_OUT_ITEM_SEQ opens)'),
] + [('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
      [dict(action='SET_VALUE', item='P3140_FUNCTION_CODE', static=code),
       dict(action='SUBMIT', request='EXECUTE_FUNCTION')],
      'TMPLT EXECUTE_FUNCTION (%s): %s = page submit EXECUTE_FUNCTION' % (code, s)) for code, s in FUNCTIONS]

LIST_DIALOGS = []

# ============================================================================= helpers (cloned from gen_apex_spss2110.py)
def q(s):
    """SQL literal; non-ASCII text -> unistr() as in a real APEX export."""
    if s is None:
        return 'null'
    s = str(s)
    if all(ord(ch) < 128 for ch in s):
        return "'" + s.replace("'", "''") + "'"
    out = []
    for ch in s:
        o = ord(ch)
        out.append('\\005C' if ch == '\\' else "''" if ch == "'" else ch if o < 128 else '\\%04X' % o)
    return "unistr('" + ''.join(out) + "')"

def lit(s):
    """long literal: lines joined with wwv_flow_string.join, pieces < 3000 chars"""
    if s is None:
        return 'null'
    if len(s) <= 3000 and '\n' not in s:
        return q(s)
    lines = []
    for line in s.split('\n'):
        parts = [line[i:i + 3000] for i in range(0, len(line), 3000)] or ['']
        lines.append('\n||'.join(q(p) for p in parts))
    return 'wwv_flow_string.join(wwv_flow_t_varchar2(\n' + ',\n'.join(lines) + '))'

_ids = {}
def nid(key, kind):
    """deterministic id <page or shared base><kind 2><seq 6>"""
    if key in _ids:
        return _ids[key]
    page = key.split(':')[0]
    # page-based ids get the SPSS prefix 8 and a trailing 0 (pages 2110 / 211001 exist in 202530 as IMPR2110):
    # 2110 -> 821100..., 211001 -> 82110010...; shared components 82110... (13 digits, never the same length)
    base = int('8' + page + '0') if page.isdigit() and page != str(SHARED_BASE) else SHARED_BASE
    n = sum(1 for k in _ids if k.split(':')[0] == page and _ids[k][len(str(base)):len(str(base)) + 2] == '%02d' % kind) + 1
    _ids[key] = '%d%02d%06d' % (base, kind, n * 10)
    return _ids[key]
def ref(key):
    if key not in _ids:
        raise KeyError('undefined id ' + key)
    return 'wwv_flow_api.id(%s)' % _ids[key]
def fid(name):
    return 'wwv_flow_api.id(%s)' % F345[name]
def call(proc, params, comment=None):
    lines = ['-- ' + comment] if comment else []
    lines.append('wwv_flow_api.%s(' % proc)
    first = True
    for k, v in params:
        if v is None or v == 'null':
            continue
        lines.append('%s%s=>%s' % (' ' if first else ',', k, v))
        first = False
    lines.append(');')
    return '\n'.join(lines)
def block(title, body):
    return 'prompt --%s\nbegin\n%s\nend;\n/\n' % (title, body)
src = lambda s: q('Source: ' + s)
UNCERTAIN = set()

def page_item(page, plug_key, seq, it, form_region=False):
    """create_page_item: attributes as gen_apex_impr1140.page_item (+ Hijri text field and textarea of gen_apex_impr1110)
       it: name, kind, label, column, data_type, pk, req, lov, lov_null, default, mask, maxlen, read_only, hijri, send,
           value_protected, protect, span, newline, hidden_column, comment"""
    name, k = it['name'], it['kind']
    p = [('p_id', 'wwv_flow_api.id(%s)' % nid('%s:item:%s' % (page, name), 4)), ('p_name', q(name))]
    if form_region and it.get('column'):
        p.append(('p_source_data_type', q(it['data_type'])))
        if it.get('pk'):
            p.append(('p_is_primary_key', 'true'))
    if it.get('req'):
        p.append(('p_is_required', 'true'))
    p += [('p_item_sequence', str(seq)), ('p_item_plug_id', ref(it.get('region') or plug_key))]
    if form_region and it.get('column'):
        p.append(('p_item_source_plug_id', ref(plug_key)))
    p += [('p_item_default', q(it.get('default'))), ('p_prompt', q(it.get('label'))), ('p_format_mask', q(it.get('mask')))]
    if form_region and it.get('column'):
        p += [('p_source', q(it['column'])), ('p_source_type', q('REGION_SOURCE_COLUMN'))]
    p.append(('p_display_as', q(k)))
    if it.get('lov'):
        p += [('p_named_lov', q(it['lov'])), ('p_lov_display_null', q(it.get('lov_null', 'YES')))]
        if it.get('cascade'):   # LOV filtered by other items: refreshed / cleared when they change (as f202604 page 2210)
            p += [('p_lov_cascade_parent_items', q(it['cascade'])), ('p_ajax_optimize_refresh', q('Y'))]
            UNCERTAIN.add('Popup LOV p_lov_cascade_parent_items + p_ajax_optimize_refresh Y (as the real 21.2 export '
                          'f202604, page 2210 DCLTN_STA_CD)')
        if it.get('lov_null', 'YES') == 'YES' and k == 'NATIVE_SELECT_LIST':
            p.append(('p_lov_null_text', q('-')))
    if it.get('static'):
        # Forms radio group: static values from the XML (RadioButton labels / values)
        p += [('p_lov', q(it['static'])), ('p_lov_display_null', q('NO'))]
        UNCERTAIN.add('NATIVE_RADIOGROUP with an inline STATIC2 LOV, p_attribute_01 (columns) / 02 (page action NONE) - '
                      'no radio group in f345 / f202604')
    if k in ('NATIVE_TEXT_FIELD', 'NATIVE_NUMBER_FIELD', 'NATIVE_POPUP_LOV', 'NATIVE_TEXTAREA', 'NATIVE_DATE_PICKER_JET'):
        p.append(('p_cSize', '30'))
    if it.get('maxlen') and k in ('NATIVE_TEXT_FIELD', 'NATIVE_NUMBER_FIELD', 'NATIVE_POPUP_LOV', 'NATIVE_TEXTAREA'):
        p.append(('p_cMaxlength', str(it['maxlen'])))
    if k == 'NATIVE_TEXTAREA':
        p.append(('p_cHeight', '3'))
    # a decimal Number Field (none in SPSS1900; MIN_TARE_WGT of SPSS1300) has no number_only class: the page 0 handler keeps digits only
    css = number_only.add_class(None) if k == 'NATIVE_NUMBER_FIELD' and not it.get('decimal') else ('hijri-date-default' if it.get('hijri') else None)
    if css:
        p.append(('p_tag_css_classes', q(css)))
    if item_icons.post_text(name, k):
        p.append(('p_post_element_text', q(item_icons.post_text(name, k))))
    if k != 'NATIVE_HIDDEN':
        p.append(('p_begin_on_new_line', q('YES' if it.get('newline', True) else 'NO')))
        if it.get('span'):
            p.append(('p_colspan', str(it['span'])))
        if it.get('hidden_column'):
            p.append(('p_grid_column_css_classes', q('u-hidden')))
    if it.get('display_when'):
        p += [('p_display_when', q(it['display_when'])), ('p_display_when2', q('PLSQL')), ('p_display_when_type', q('EXPRESSION'))]
    ro = it.get('read_only')
    if ro:
        p += [('p_read_only_when', q(ro)), ('p_read_only_when2', q('PLSQL')), ('p_read_only_when_type', q('EXPRESSION'))]
        UNCERTAIN.add('p_read_only_when2 => PLSQL with p_read_only_when_type => EXPRESSION (f345 shows the pattern only for p_display_when)')
    if k != 'NATIVE_HIDDEN':
        p += [('p_field_template', fid('LABEL_REQ' if it.get('req') else 'LABEL_OPT')), ('p_item_template_options', q(ITEM_OPTS))]
    if it.get('hijri'):
        p.append(('p_tag_attributes', q(HIJRI_PLACEHOLDER)))
    elif it.get('tag'):     # readonly Text Field of an item a FOS action fills (memory display-only-send-on-submit)
        p.append(('p_tag_attributes', q(it['tag'])))
    p.append(('p_is_persistent', q('N')))
    if it.get('protect'):
        p.append(('p_protection_level', q(it['protect'])))
    if k == 'NATIVE_TEXT_FIELD':
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH'))]
    elif k == 'NATIVE_NUMBER_FIELD':
        if it.get('min') or it.get('max'):   # Forms LowestAllowedValue / HighestAllowedValue -> Minimum / Maximum Value
            p += [('p_attribute_01', q(it.get('min'))), ('p_attribute_02', q(it.get('max')))]
            UNCERTAIN.add('Number Field p_attribute_01 / p_attribute_02 = Minimum / Maximum Value (decimal item; '
                          'the real 21.2 export f202604 sets only p_attribute_03)')
        p += [('p_attribute_03', q('right'))]
    elif k == 'NATIVE_SELECT_LIST':
        p += [('p_attribute_01', q('NONE')), ('p_attribute_02', q('N'))]
    elif k == 'NATIVE_POPUP_LOV':
        p += [('p_attribute_01', q('DIALOG')), ('p_attribute_02', q('FIRST_ROWSET')), ('p_attribute_03', q('N')),
              ('p_attribute_04', q('N')), ('p_attribute_05', q('Y'))]   # no manual entry, search as you type (f202604)
        if it.get('outputs'):   # the :GLOBAL values of the LOV form: no second lookup (UI-LOV-003)
            p.append(('p_attribute_10', q(it['outputs'])))
            UNCERTAIN.add('Popup LOV p_attribute_10 Additional Outputs COLUMN:ITEM,... (21.2 plugin attribute 10 '
                          'confirmed in apex_21.2 f4411.sql; not used in f345 / f202604)')
    elif k == 'NATIVE_RADIOGROUP':
        p += [('p_attribute_01', q('2')), ('p_attribute_02', q('NONE'))]
    elif k == 'NATIVE_CHECKBOX':     # Checkbox Group of a multi-select LOV form (values separated by ':')
        p += [('p_attribute_01', q('1'))]
        UNCERTAIN.add('NATIVE_CHECKBOX (Checkbox Group) page item on a shared LOV, p_attribute_01 = 1 column (not in f345)')
    elif k == 'NATIVE_DATE_PICKER_JET':
        # 04 Show = button, 05 Show Other Months = N, 07 Navigation List for Year = NONE (APEX 21.2 JET date picker);
        # the format mask is the Forms mask dd-mm-yyyy
        p += [('p_attribute_04', q('button')), ('p_attribute_05', q('N')), ('p_attribute_07', q('NONE'))]
        UNCERTAIN.add('NATIVE_DATE_PICKER_JET page item p_attribute_04 button / 05 N / 07 NONE, p_format_mask DD-MM-YYYY '
                      '(no date item in f345 / f202604 / the converted pages; f345 has only the plug-in setting)')
    elif k == 'NATIVE_SINGLE_CHECKBOX':
        # 01 Use Defaults = N, 02 Checked Value = 1, 03 Unchecked Value = 0 (the Forms check box values)
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('1')), ('p_attribute_03', q('0'))]
        UNCERTAIN.add('NATIVE_SINGLE_CHECKBOX page item p_attribute_01 N / 02 1 / 03 0 (as the grid column REC_STATUS of '
                      'f202604; no checkbox page item in f345 / f202604)')
    elif k == 'NATIVE_TEXTAREA':
        p += [('p_attribute_01', q('Y')), ('p_attribute_02', q('N')), ('p_attribute_03', q('N')), ('p_attribute_04', q('BOTH'))]
    elif k == 'NATIVE_DISPLAY_ONLY':
        # p_attribute_01 = Send On Page Submit (N: server value set by processes / FOS; Y: PORT_CD read by FOS)
        p += [('p_attribute_01', q('Y' if it.get('send') else 'N')), ('p_attribute_02', q('LOV' if it.get('lov') else 'VALUE')),
              ('p_attribute_04', q('N')),
              ('p_attribute_05', q('PLAIN'))]
    elif k == 'NATIVE_HIDDEN':
        p += [('p_attribute_01', q(it.get('value_protected') or 'Y'))]
    p.append(('p_item_comment', q(it.get('comment'))))
    return call('create_page_item', p)

def da(page, n, name, event, selection, condition, init, actions, source):
    ek = '%s:da:%s' % (page, name)
    nid(ek, 8)
    prm = [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(n * 10))]
    if selection and selection[0] == 'ITEM':
        prm += [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q(selection[1]))]
    elif selection and selection[0] == 'COLUMN':
        prm += [('p_triggering_element_type', q('COLUMN')), ('p_triggering_region_id', ref(selection[1])),
                ('p_triggering_element', q(selection[2]))]
    elif selection and selection[0] == 'DOCUMENT':
        prm += [('p_triggering_element_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_element', q('document'))]
    elif selection and selection[0] == 'BUTTON':
        prm += [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref(selection[1]))]
        UNCERTAIN.add('button DA: p_triggering_button_id (as page 113001 SEARCH; IMPR1110 uses it)')
    elif selection and selection[0] == 'REGION':
        prm += [('p_triggering_element_type', q('REGION')), ('p_triggering_region_id', ref(selection[1]))]
        UNCERTAIN.add('IG Selection Change DA: p_triggering_element_type REGION + p_bind_event_type '
                      "'NATIVE_IG|REGION TYPE|interactivegridselectionchange' (21.2 export form; not in f345)")
    if condition:
        prm.append(('p_triggering_condition_type', q(condition[0])))
        if condition[1]:
            prm.append(('p_triggering_expression', q(condition[1])))
        UNCERTAIN.add('DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)')
    if event.startswith('custom:'):
        prm += [('p_bind_type', q('bind')), ('p_bind_event_type', q('custom')), ('p_bind_event_type_custom', q(event[7:]))]
    else:
        prm += [('p_bind_type', q('bind')), ('p_bind_event_type', q(event))]
    prm.append(('p_da_event_comment', src('%s.%s / spec 10' % (FORM, source))))
    out = [call('create_page_da_event', prm)]
    seq = {'TRUE': 0, 'FALSE': 0}
    for a in actions:
        res = a.get('result', 'TRUE')
        seq[res] += 10
        ak = '%s:daa:%s:%s:%d' % (page, name, res, seq[res])
        nid(ak, 9)
        base = [('p_id', ref(ak)), ('p_event_id', ref(ek)), ('p_event_result', q(res)),
                ('p_action_sequence', str(seq[res])), ('p_execute_on_page_init', q('Y' if init else 'N'))]
        act = a['action']
        if act == 'FOS':
            base += [('p_action', q('PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE')), ('p_attribute_01', lit(a['code'])),
                     ('p_attribute_02', q(','.join(a['submit']) or None)), ('p_attribute_03', q(','.join(a['ret']) or None)),
                     ('p_attribute_05', q('#SQLERRM#')), ('p_attribute_15', q('suppressChangeEvent:escape-message')),
                     ('p_wait_for_result', q('Y'))]
        elif act == 'SUBMIT':
            base += [('p_action', q('NATIVE_SUBMIT_PAGE')), ('p_attribute_01', q(a['request'])), ('p_attribute_02', q('Y'))]
            UNCERTAIN.add('NATIVE_SUBMIT_PAGE attributes 01 / 02 (f202604 shows the same pair for DELETE)')
        elif act == 'NATIVE_CLEAR':
            base += [('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['items']))]
        elif act in ('NATIVE_HIDE', 'NATIVE_SHOW', 'NATIVE_SET_FOCUS'):
            base += [('p_action', q(act)), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['items']))]
            if act == 'NATIVE_HIDE':
                base.append(('p_attribute_01', q('N')))
            UNCERTAIN.add('NATIVE_SHOW / NATIVE_HIDE / NATIVE_SET_FOCUS with p_affected_elements items (f345 hides a region only)')
        elif act == 'NATIVE_CONFIRM':
            base += [('p_action', q('NATIVE_CONFIRM')), ('p_attribute_01', q(a['text']))]
            UNCERTAIN.add('NATIVE_CONFIRM with the text in p_attribute_01 (as page 1125); &P2110_CONFIRM_372. substitution in it')
        elif act == 'NATIVE_REFRESH':
            base += [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')),
                     ('p_affected_region_id', ref(a['region']))]
        elif act == 'SET_VALUE':     # as gen_apex_impr1110.py (Static / JavaScript Expression)
            if 'static' in a:
                base += [('p_action', q('NATIVE_SET_VALUE')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['item'])),
                         ('p_attribute_01', q('STATIC_ASSIGNMENT')), ('p_attribute_02', q(a['static'])),
                         ('p_attribute_09', q('N')), ('p_wait_for_result', q('Y'))]
            else:
                base += [('p_action', q('NATIVE_SET_VALUE')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['item'])),
                         ('p_attribute_01', q('JAVASCRIPT_EXPRESSION')), ('p_attribute_05', q(a['js'])),
                         ('p_attribute_09', q('N')), ('p_wait_for_result', q('Y'))]
            UNCERTAIN.add('NATIVE_SET_VALUE attributes 01 / 02 / 05 / 09 (not in f345; as IMPR1110)')
        elif act == 'JS':            # one line: open the SUPPORT_ENTRY dialog (IMPR1110 functions F1 ...)
            base += [('p_action', q('NATIVE_JAVASCRIPT_CODE')), ('p_attribute_01', lit(a['code']))]
        elif act in ('NATIVE_DIALOG_CANCEL', 'NATIVE_DIALOG_CLOSE'):
            base += [('p_action', q(act))]
        elif act == 'NATIVE_ALERT':
            base += [('p_action', q('NATIVE_ALERT')), ('p_attribute_01', q(a['text']))]
            UNCERTAIN.add('NATIVE_ALERT with the text in p_attribute_01 (as page 1140; not in f345)')
        else:
            raise ValueError(act)
        if a.get('when'):     # action client-side condition: (type, item, value)
            base += [('p_client_condition_type', q(a['when'][0])), ('p_client_condition_element', q(a['when'][1])),
                     ('p_client_condition_expression', q(a['when'][2]))]
            UNCERTAIN.add('DA action client-side condition p_client_condition_type EQUALS / p_client_condition_element / '
                          'p_client_condition_expression (Submit EXECUTE_QUERY only when P2110_MFST_EXISTS = Y; not in f345 / f202604)')
        out.append(call('create_page_da_action', base))
    return '\n'.join(out)

def process(key, seq, point, name, code, cond, s, ptype='NATIVE_PLSQL', extra=None, region=None, success=None):
    nid(key, 7)
    prm = [('p_id', ref(key)), ('p_process_sequence', str(seq)), ('p_process_point', q(point))]
    if region:
        prm.append(('p_region_id', ref(region)))
    prm += [('p_process_type', q(ptype)), ('p_process_name', q(name)),
            ('p_process_sql_clob', lit(code) if code else None), ('p_process_clob_language', q('PLSQL') if code else None)]
    prm += (extra or [])
    prm.append(('p_error_display_location', q('INLINE_IN_NOTIFICATION')))
    if cond == 'NEVER':
        prm.append(('p_process_when_type', q('NEVER')))
    elif cond:
        prm += [('p_process_when', q(cond)), ('p_process_when_type', q('EXPRESSION')), ('p_process_when2', q('PLSQL'))]
    if success:
        prm.append(('p_process_success_message', q(success)))
    prm.append(('p_process_comment', src(s)))
    return call('create_page_process', prm)

def ig_region(page, rk, sql, items_submit, cols, uid, empty_msg, search, comment, name, static_id, seq, link=None):
    """read-only Interactive Grid (search grid 115001 / documents grid IMPORTER_DOCS)"""
    out = []
    nid(rk, 1)
    out.append(call('create_page_plug', [
        ('p_id', ref(rk)), ('p_plug_name', q(name)), ('p_region_name', q(static_id)),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(sql)), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_ajax_items_to_submit', q(items_submit)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_comment', src(comment))]))
    filt = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
            ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
            ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true'),
            ('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    for i, (c, h, dt, kind) in enumerate(cols):
        key = '%s:col:%s' % (rk, c)
        nid(key, 2)
        prm = [('p_id', ref(key)), ('p_name', q(c)), ('p_source_type', q('DB_COLUMN')), ('p_source_expression', q(c)),
               ('p_data_type', q(dt)), ('p_is_query_only', 'false')]
        if kind == 'pk':
            prm += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str((i + 1) * 10)), ('p_attribute_01', q('N')),
                    ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'), ('p_is_primary_key', 'true'),
                    ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
        elif kind == 'hidden':
            prm += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str((i + 1) * 10)), ('p_attribute_01', q('N')),
                    ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'), ('p_is_primary_key', 'false'),
                    ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
        elif kind == 'link':
            prm += [('p_item_type', q('NATIVE_LINK')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_link_target', q(link)), ('p_link_text', q('&%s.' % c)), ('p_link_attributes', q('target="_top"'))] + filt
        else:
            prm += [('p_item_type', q('NATIVE_DISPLAY_ONLY')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))] + filt
        out.append(call('create_region_column', prm))
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out.append(call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', uid), ('p_is_editable', 'false'), ('p_lazy_loading', 'true' if search else 'false'),
        ('p_requires_filter', 'false'), ('p_select_first_row', 'true'), ('p_fixed_row_height', 'true'), ('p_pagination_type', q('SET')),
        ('p_show_total_row_count', 'false' if search else 'true'), ('p_no_data_found_message', q(empty_msg)),
        ('p_show_toolbar', 'true'),
        ('p_toolbar_buttons', q('ACTIONS_MENU:RESET' if search else 'SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')),
        ('p_enable_save_public_report', 'false'), ('p_enable_subscriptions', 'true'), ('p_enable_flashback', 'true'),
        ('p_define_chart_view', 'true'), ('p_enable_download', 'true'), ('p_download_formats', q('CSV:HTML:XLSX:PDF')),
        ('p_enable_mail_download', 'true'), ('p_fixed_header', q('PAGE')), ('p_show_icon_view', 'false'), ('p_show_detail_view', 'false')]))
    out.append(call('create_ig_report', [('p_id', ref(rpk)), ('p_interactive_grid_id', ref(gk)), ('p_static_id', q(uid[:-1] + '2')),
                                         ('p_type', q('PRIMARY')), ('p_default_view', q('GRID')),
                                         ('p_show_row_number', 'false'), ('p_settings_area_expanded', 'true')]))
    out.append(call('create_ig_report_view', [('p_id', ref(vk)), ('p_report_id', ref(rpk)), ('p_view_type', q('GRID')),
                                              ('p_stretch_columns', 'true'), ('p_srv_exclude_null_values', 'false'),
                                              ('p_srv_only_display_columns', 'true'), ('p_edit_mode', 'false')]))
    for i, (c, h, dt, kind) in enumerate(cols):
        key = '%s:igc:%s' % (rk, c)
        nid(key, 3)
        out.append(call('create_ig_report_column', [('p_id', ref(key)), ('p_view_id', ref(vk)), ('p_display_seq', str((i + 1) * 10)),
                                                    ('p_column_id', ref('%s:col:%s' % (rk, c))),
                                                    ('p_is_visible', 'false' if kind in ('pk', 'hidden') else 'true'),
                                                    ('p_is_frozen', 'false')]))
    return out

# ============================================================================= generation
def other_lov_ids():
    """ids of the shared LOVs created by the other exports of 203530 (REUSED_LOVS)"""
    out = {}
    for f in OTHER_EXPORTS:
        t = open(f, encoding='utf-8', errors='replace').read()
        for m in re.finditer(r"create_list_of_values\(\n p_id=>wwv_flow_api\.id\((\d+)\)\n,p_lov_name=>'(\w+)'", t):
            out[m.group(2)] = m.group(1)
    return out
OTHER_LOV_IDS = other_lov_ids()

def lov_ref(key):
    if key.startswith('OTHER:'):
        return 'wwv_flow_api.id(%s)' % OTHER_LOV_IDS[key[6:]]
    return ref(key)

def static_region(key, name, sid, seq, parent, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
          ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)),
          ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML'))]
    if condition:
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(condition)),
              ('p_plug_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('region display condition EXPRESSION + p_plug_display_when_cond2 PLSQL (tab pages of SPSS2110)')
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)

# ============================================================================= builders (as SPSS2120)
def lov_id(name):
    """id of a shared LOV of this export or of another 203530 export"""
    key = '%d:lov:%s' % (SHARED_BASE, name)
    return ref(key) if key in _ids else 'wwv_flow_api.id(%s)' % OTHER_LOV_IDS[name]

def tabs_region(pg, key, name, sid, seq, parent, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_TABS')),
          ('p_plug_display_sequence', str(seq)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
          ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML'))]
    if condition == RECORD:
        p += [('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK'))]
    elif condition:
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(condition)),
              ('p_plug_display_when_cond2', q('PLSQL'))]
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)

def hero_region(key, name, sid, seq, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', str(seq)), ('p_attribute_01', q('N')),
         ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y'))]
    if condition == RECORD:
        p += [('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK'))]
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)

def form_region(key, name, sid, seq, table, edit_ops, comment):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)), ('p_query_type', q('TABLE')),
         ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
         ('p_is_editable', 'true' if edit_ops else 'false'), ('p_edit_operations', q(edit_ops)),
         ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
         ('p_plug_comment', src(comment))]
    return call('create_page_plug', p)

def button(pg, key, plug, seq, name, label, icon, css, action, comment, condition=None):
    nid(key, 2)
    p = [('p_id', ref(key)), ('p_button_sequence', str(seq)), ('p_button_plug_id', ref(plug)), ('p_button_name', q(name)),
         ('p_button_action', q(action)), ('p_button_template_options', q('#DEFAULT#:t-Button--iconLeft')),
         ('p_button_template_id', fid('BUTTON')), ('p_button_image_alt', q(label)), ('p_button_position', q('BODY')),
         ('p_icon_css_classes', q(icon)), ('p_button_css_classes', q(css))]
    if condition:
        p += [('p_button_condition', q(condition)), ('p_button_condition2', q('PLSQL')),
              ('p_button_condition_type', q('EXPRESSION'))]
    p.append(('p_button_comment', src(comment)))
    return call('create_page_button', p)

def list_grid(pg, g, parent, link_page, search=False):
    """read-only Interactive Grid of a detail block (a link column opens the Form dialog) or of the search page"""
    out = []
    rk = g['key']
    nid(rk, 1)
    p = [('p_id', ref(rk)), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block']))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
          ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])), ('p_query_type', q('SQL')),
          ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
          ('p_ajax_items_to_submit', q(g['items'])), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS'))]
    if g.get('display'):
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(g['display'])),
              ('p_plug_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('IG region display condition EXPRESSION in a Tabs Container (as SPSS2110 VSSL_PSNGR_STATS)')
    p.append(('p_plug_comment', src(g['src'] + ' / spec 3')))
    out.append(call('create_page_plug', p))
    filt = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
            ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
            ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true'),
            ('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    target = link(link_page) if isinstance(link_page, int) else link_page
    for i, (c, h, dt, kind) in enumerate(g['cols']):
        key = '%s:col:%s' % (rk, c)
        nid(key, 2)
        prm = [('p_id', ref(key)), ('p_name', q(c)), ('p_source_type', q('DB_COLUMN')), ('p_source_expression', q(c)),
               ('p_data_type', q(dt)), ('p_is_query_only', 'false')]
        if kind in ('pk', 'hidden'):
            prm += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str((i + 1) * 10)), ('p_attribute_01', q('N')),
                    ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'),
                    ('p_is_primary_key', 'true' if kind == 'pk' else 'false'), ('p_duplicate_value', 'true'),
                    ('p_include_in_export', 'false')]
        elif kind == 'link':
            prm += [('p_item_type', q('NATIVE_LINK')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_link_target', q(target)), ('p_link_text', q('&%s.' % c))]
            if search:
                prm.append(('p_link_attributes', q('target="_top"')))
            prm += filt
        else:
            prm += [('p_item_type', q('NATIVE_DISPLAY_ONLY')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))] + filt
        out.append(call('create_region_column', prm))
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out.append(call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', g['uid']), ('p_is_editable', 'false'), ('p_lazy_loading', 'true' if search else 'false'),
        ('p_requires_filter', 'false'), ('p_select_first_row', 'true'), ('p_fixed_row_height', 'true'), ('p_pagination_type', q('SET')),
        ('p_show_total_row_count', 'false' if search else 'true'), ('p_no_data_found_message', q(g.get('empty', 'لا توجد بيانات'))),
        ('p_show_toolbar', 'true'),
        ('p_toolbar_buttons', q('ACTIONS_MENU:RESET' if search else 'SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')),
        ('p_enable_save_public_report', 'false'), ('p_enable_subscriptions', 'true'), ('p_enable_flashback', 'true'),
        ('p_define_chart_view', 'true'), ('p_enable_download', 'true'), ('p_download_formats', q('CSV:HTML:XLSX:PDF')),
        ('p_enable_mail_download', 'true'), ('p_fixed_header', q('PAGE')), ('p_show_icon_view', 'false'), ('p_show_detail_view', 'false')]))
    out.append(call('create_ig_report', [('p_id', ref(rpk)), ('p_interactive_grid_id', ref(gk)), ('p_static_id', q(g['uid'][:-1] + '2')),
                                         ('p_type', q('PRIMARY')), ('p_default_view', q('GRID')),
                                         ('p_show_row_number', 'false'), ('p_settings_area_expanded', 'true')]))
    out.append(call('create_ig_report_view', [('p_id', ref(vk)), ('p_report_id', ref(rpk)), ('p_view_type', q('GRID')),
                                              ('p_stretch_columns', 'true'), ('p_srv_exclude_null_values', 'false'),
                                              ('p_srv_only_display_columns', 'true'), ('p_edit_mode', 'false')]))
    for i, (c, h, dt, kind) in enumerate(g['cols']):
        key = '%s:igc:%s' % (rk, c)
        nid(key, 3)
        out.append(call('create_ig_report_column', [('p_id', ref(key)), ('p_view_id', ref(vk)), ('p_display_seq', str((i + 1) * 10)),
                                                    ('p_column_id', ref('%s:col:%s' % (rk, c))),
                                                    ('p_is_visible', 'false' if kind in ('pk', 'hidden') else 'true'),
                                                    ('p_is_frozen', 'false')]))
    UNCERTAIN.add('IG link column to a modal page (p_link_target f?p=...): APEX opens it as a dialog')
    return out

def hide_toolbar(pg, seq):
    ek, ak = '%d:da:Hide' % pg, '%d:daa:Hide:10' % pg
    nid(ek, 8); nid(ak, 9)
    return '\n'.join([
        call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q('Hide')), ('p_event_sequence', str(seq)),
                                      ('p_bind_type', q('bind')), ('p_bind_event_type', q('ready')),
                                      ('p_da_event_comment', src('f345 AGR1100_SEARCH "Hide" (page 0 toolbar not used in a dialog)'))]),
        call('create_page_da_action', [('p_id', ref(ak)), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                       ('p_action_sequence', '10'), ('p_execute_on_page_init', q('Y')), ('p_action', q('NATIVE_HIDE')),
                                       ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', fid('P0_ACTIONS'))])])

def computation(pg, n, item, expr, s):
    key = '%d:comp:%s' % (pg, item)
    nid(key, 5)
    return call('create_page_computation', [
        ('p_id', ref(key)), ('p_computation_sequence', str(n * 10)), ('p_computation_item', q(item)),
        ('p_computation_point', q('BEFORE_HEADER')), ('p_computation_type', q('EXPRESSION')),
        ('p_computation_language', q('PLSQL')), ('p_computation', q(expr)),
        ('p_computation_comment', src('%s %s / spec 9' % (FORM, s)))])

def validation(pg, n, name, item, code, cond, s):
    key = '%d:val:%s' % (pg, name)
    nid(key, 6)
    p = [('p_id', ref(key)), ('p_validation_name', q(name)), ('p_validation_sequence', str(n * 10)),
         ('p_validation', lit(code)), ('p_validation2', q('PLSQL')), ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
         ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION'))]
    if item:
        p.append(('p_associated_item', 'wwv_flow_api.id(%s)' % _ids['%d:item:P%d_%s' % (pg, pg, item)]))
    p += [('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')), ('p_validation_comment', src('%s.%s / spec 7' % (FORM, s)))]
    return call('create_page_validation', p)

# ============================================================================= editable grid (from gen_apex_spss1600.py)
FILTER = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
          ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
          ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true')]

def grid_column(rk, c, seq):
    """c: name, kind (HIDDEN / TEXT / SELECT / DISPLAY), data_type, heading, pk, req, maxlen, lov, query_only, comment"""
    key = '%s:col:%s' % (rk, c['name'])
    nid(key, 2)
    p = [('p_id', ref(key)), ('p_name', q(c['name'])), ('p_source_type', q('DB_COLUMN')), ('p_source_expression', q(c['name'])),
         ('p_data_type', q(c['data_type'])), ('p_is_query_only', 'true' if c.get('query_only') else 'false')]
    k_ = c['kind']
    if k_ == 'HIDDEN':
        p += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str(seq)), ('p_attribute_01', q('Y')),
              ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'),
              ('p_is_primary_key', 'true' if c.get('pk') else 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
    else:
        item_type = dict(TEXT='NATIVE_TEXT_FIELD', SELECT='NATIVE_SELECT_LIST', DISPLAY='NATIVE_DISPLAY_ONLY')[k_]
        p += [('p_item_type', q(item_type)), ('p_heading', q(c['heading'])), ('p_heading_alignment', q('CENTER')),
              ('p_display_sequence', str(seq)), ('p_value_alignment', q('CENTER'))]
        if k_ == 'TEXT':
            p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH'))]
            if c['data_type'] == 'NUMBER':
                p.append(('p_item_css_classes', q(number_only.add_class(None))))
        elif k_ == 'DISPLAY':
            p += [('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))]
        if k_ == 'SELECT':      # as SPSS2110 VISA_TYPE_CD / IMPR1125 SUSPN_SIDE_CD
            p += [('p_lov_type', q('SHARED')), ('p_lov_id', lov_id(c['lov'])), ('p_lov_display_extra', 'false'),
                  ('p_lov_display_null', 'false')]
        if k_ in ('TEXT', 'SELECT'):
            p.append(('p_is_required', 'true' if c.get('req') else 'false'))
        if c.get('maxlen'):
            p.append(('p_max_length', str(c['maxlen'])))
        if c.get('read_only'):     # as gen_apex_spss3120.py (MAKE_BLOCK_QUERY_ONLY)
            p += [('p_readonly_condition_type', q('EXPRESSION')), ('p_readonly_condition', lit(c['read_only'])),
                  ('p_readonly_condition2', q('PLSQL')), ('p_readonly_for_each_row', 'true' if c.get('each_row', True) else 'false')]
            UNCERTAIN.add('IG column read-only condition EXPRESSION / PLSQL (p_readonly_for_each_row false: one test for the '
                          'grid - FORM.PRE-FORM P_QUERY_ONLY = 1)')
        p += FILTER + [('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    return call('create_region_column', p, c.get('comment'))

def grid_row_columns(rk):
    out = []
    for name, itype, seq, extra in [('APEX$ROW_ACTION', 'NATIVE_ROW_ACTION', 20, []),
                                    ('APEX$ROW_SELECTOR', 'NATIVE_ROW_SELECTOR', 10,
                                     [('p_attribute_01', q('Y')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N'))])]:
        key = '%s:col:%s' % (rk, name)
        nid(key, 2)
        out.append(call('create_region_column', [('p_id', ref(key)), ('p_name', q(name)), ('p_item_type', q(itype)),
                                                 ('p_display_sequence', str(seq))] + extra))
    return out

def editable_grid(rk, uid, edit_ops, cols, hidden, empty_msg, rows):
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out = [call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', uid), ('p_is_editable', 'true'), ('p_edit_operations', q(edit_ops)),
        ('p_lost_update_check_type', q('VALUES')), ('p_add_row_if_empty', 'false'), ('p_submit_checked_rows', 'false'),
        ('p_lazy_loading', 'false'), ('p_requires_filter', 'false'), ('p_select_first_row', 'true'),
        ('p_fixed_row_height', 'true'), ('p_pagination_type', q('SET')), ('p_show_total_row_count', 'true'),
        ('p_no_data_found_message', q(empty_msg)), ('p_show_toolbar', 'true'),
        ('p_toolbar_buttons', q('SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')),
        ('p_enable_save_public_report', 'false'), ('p_enable_subscriptions', 'true'), ('p_enable_flashback', 'true'),
        ('p_define_chart_view', 'true'), ('p_enable_download', 'true'), ('p_download_formats', q('CSV:HTML:XLSX:PDF')),
        ('p_enable_mail_download', 'true'), ('p_fixed_header', q('PAGE')), ('p_show_icon_view', 'false'), ('p_show_detail_view', 'false')])]
    out.append(call('create_ig_report', [('p_id', ref(rpk)), ('p_interactive_grid_id', ref(gk)), ('p_static_id', q(uid[:-1] + '2')),
                                         ('p_type', q('PRIMARY')), ('p_default_view', q('GRID')), ('p_rows_per_page', str(rows)),
                                         ('p_show_row_number', 'false'), ('p_settings_area_expanded', 'true')]))
    UNCERTAIN.add('create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)')
    out.append(call('create_ig_report_view', [('p_id', ref(vk)), ('p_report_id', ref(rpk)), ('p_view_type', q('GRID')),
                                              ('p_stretch_columns', 'true'), ('p_srv_exclude_null_values', 'false'),
                                              ('p_srv_only_display_columns', 'true'), ('p_edit_mode', 'false')]))
    for i, name in enumerate(cols):
        key = '%s:igc:%s' % (rk, name)
        nid(key, 3)
        out.append(call('create_ig_report_column', [('p_id', ref(key)), ('p_view_id', ref(vk)), ('p_display_seq', str(i)),
                                                    ('p_column_id', ref('%s:col:%s' % (rk, name))),
                                                    ('p_is_visible', 'false' if name in hidden else 'true'), ('p_is_frozen', 'false')]))
    return out

def k(pg, name):
    return '%d:plug:%s' % (pg, name)


# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS3140/f345_spss3140.sql
-- Generated by: Claude Code (scripts/gen_apex_spss3140.py, step 04) from
--               analysis/SPSS3140/SPSS3140_apex_page_spec.md, %s, form SPSS3140 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: static region SEARCH_BLK, query-only
--               native Form region on VSSL_CNTNRS (key ROWID), read-only Interactive Grid VBI (selected row = the
--               current record), static region BL_ITEM_ENT, FOS + native dynamic actions, one-line calls into
--               package SPSS3140 (version 002) and FORMS_APX.
-- Contents    : component export INTO application 203530: LOVs LOV_BA_OUT_REQS, LOV_BA_OUT_ITEMS (LOV_APX 013),
--               pages 3140 (main), 314001 (search = open export containers). Reuses the page group SPSS (SPSS1100)
--               and the LOVs %s. Imported through the full application apex/f203530_full.sql only.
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


def shared_components():
    """shared LOVs of this export (as gen_apex_spss2400.py)"""
    out = []
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, cols, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: SPSS3140 ' + s + ' / spec 6')]
        definitions = (lov_apx.column_definitions([c for c in cols if len(c) == 3])
                       + [(c[0], c[1], c[2], False) for c in cols if len(c) == 4])
        for i, (c, h, dt, visible) in enumerate(definitions):
            ck = '%d:lovc:%s:%s' % (SHARED_BASE, name, c)
            nid(ck, 6)
            b.append(call('create_list_of_values_cols', [
                ('p_id', ref(ck)), ('p_lov_id', ref(key)), ('p_query_column_name', q(c)),
                ('p_heading', q(h)), ('p_display_sequence', str((i + 1) * 10)), ('p_data_type', q(dt))]
                + lov_apx.column_attributes(visible)))
        out.append(block('application/shared_components/user_interface/lovs/' + name.lower(), '\n'.join(b)))
    return out


def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS3140.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS3140.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-cubes" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">المنافيست البحرية</div><div class="cg-hero-t">&P3140_HERO_TITLE.</div>'
            '<div class="cg-hero-d">تسجيل دخول وحذف دخول حاويات الصادر وأصناف بوالصها</div></div></div></div>')
    nid('3140:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('3140:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VC_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS3140.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(static_region(R_SEARCH, 'رقم الحاوية', 'SEARCH_BLK', 8, None,
                    'SPSS3140.SEARCH_BLK (control block, 1 record: SEARCH_CNTNR; KEY-NEXT-ITEM queries VC) / spec 3'))
    A(form_region(R_VC, 'حاوية شحن', 'VC', 10, 'VSSL_CNTNRS', None,
                  'SPSS3140.VC (base table VSSL_CNTNRS, single record, query only: Insert / Update / Delete Allowed = false; '
                  'WHERE CNTNR_MRK LIKE :SEARCH_CNTNR AND MFST_TYPE IN (2, 6) AND NVL(CNTNR_STA_CD, 0) = 0 ORDER BY MFST_DT '
                  'DESC; key mode ROWID) / spec 3'))
    UNCERTAIN.add('query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT')
    P_.extend(list_grid(PG, VBI_GRID, None, None))
    UNCERTAIN.add('IG Selection Change DA on the read-only grid VBI (P3140_BL_SEQ2 / ITEM_SEQ2 / DCLTN_AGENT_NBR from hidden '
                  'and shown columns)')
    A(static_region(R_ENT, 'بيانات الإدخال', 'BL_ITEM_ENT', 40, None,
                    'SPSS3140.BL_ITEM_ENT (non-database control block: entry date, place, remarks, exit request) / spec 3',
                    condition=RECORD))
    nid('3140:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('3140:branch:STAY')), ('p_branch_name', q('SPSS3140 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:3140:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the container after a function and EXECUTE_QUERY (P0_PAGE_PK kept) / spec 12'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        A(page_item(PG, R_VC, seq, it, form_region=True))
    seq = 1000
    for name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp, pk=(name == 'ROW_ID'),
                  default=default, protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, R_VC, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS_3140, 1):
        A(computation(PG, n, PI + item, expr, s))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    for row in PROCESSES:
        point, seq, name, code, cond, s = row[:6]
        key = '3140:proc:%s:%s' % (point, name)
        if name == 'Initialize form':
            A(process(key, seq, point, name, None, None, 'SPSS3140 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=R_VC))
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS3140 ' + s + ' / spec 8', success=row[6] if len(row) > 6 else None))
    for n, d in enumerate(DAS_3140, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('Popup LOV items EXIT_REQ_NBR / OUT_ITEM_SEQ on shared LOVs with column definitions (as SPSS2400 '
                  'NEW_BANK_LOV_BUT); OUT_ITEM_SEQ reads EXIT_REQ_NBR / EXIT_REQ_DT (Items to Submit)')
    return block('application/pages/page_03140', '\n'.join(P_))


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
        ('p_page_comment', src('SPSS3140 block VC query (the other records of EXECUTE_QUERY: Forms next / previous record) '
                               '/ spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('حاويات الصادر المفتوحة')), ('p_region_name', q('VC_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('VC query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='VC_SEARCH', title='الحاويات', seq=20, uid='314001000201', empty='لا توجد نتائج',
             sql=SEARCH_SQL, items='P314001_SEARCH,P314001_P_SEARCH_CNTNR', cols=SEARCH_COLUMNS,
             src='SPSS3140.VC (VSSL_CNTNRS of the block WHERE, CNTNR_MRK LIKE the typed number; POST-QUERY container type); '
                 'one search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:3140:&SESSION.::&DEBUG.:3140:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P314001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: SPSS3140.VC query criteria (QBE of CNTNR_MRK, MFST_NBR, MFST_DT ...) as one text')))
    A(page_item(pg, crit, 20, dict(name='P314001_P_SEARCH_CNTNR', kind='NATIVE_HIDDEN', value_protected='Y',
                                   comment='Source: SPSS3140.SEARCH_BLK.SEARCH_CNTNR of page 3140 (block VC WHERE CNTNR_MRK '
                                           'LIKE :SEARCH_CNTNR; process PARAMETERS)')))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS3140 block VC WHERE (the container number of page 3140; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of VC'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS3140 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'VC KEY-EXEQRY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P314001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'VC KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P314001_SEARCH'))], refresh],
             'VC KEY-ENTQRY (new search criteria) / spec 3')]:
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
    for b in shared_components():
        W(b)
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
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    return text


# ============================================================================= checks
def names_of(text, api):
    out = []
    for chunk in text.split('wwv_flow_api.%s(' % api)[1:]:
        m = re.search(r"\n[ ,]p_name=>'([^']+)'", chunk[:chunk.find('\n);')])
        if m: out.append(m.group(1))
    return out

def selfcheck(text):
    problems = (tabs_container.check(text) + ig_column_action.check(text) + never_process.check(text) + ig_sort.check(text) + readonly_text.check(text) + items_to_submit.check(text) + client_condition.check(text)
                + search_page.check(text) + item_icons.check(text) + lov_apx.check(text) + functions_drawer.check_form_page(text)
                + cic_amsg.check_export(text) + (lock_items.check(text) if hasattr(lock_items, 'check') else []))
    ref_txt = open(REF, encoding='utf-8', errors='replace').read()
    others = '\n'.join(open(f, encoding='utf-8', errors='replace').read() for f in OTHER_EXPORTS)
    pkg_txt = re.sub(r'--[^\n]*', '', open(PKG, encoding='utf-8').read())
    if 'wwv_flow_imp' in text: problems.append('wwv_flow_imp found')
    allowed = {'__WORKSPACE_ID__', '__APP_ID__', '__SCHEMA_NAME__', '__ID_OFFSET__'}
    ph = set(re.findall(r'__[A-Z_]+__', text))
    if ph - allowed: problems.append('unexpected placeholders %s' % sorted(ph - allowed))
    if re.search(r'password|pwd', text, re.I): problems.append('password text found')
    code = '\n'.join(l for l in text.splitlines() if not l.startswith('--') and not re.match(r'^[ ,]p_\w*comment=>', l))
    if re.search(r'\bAI_[A-Z]', code): problems.append('AI_ item name found')
    if re.search(r'\bpkg_\w+\.|IMPR\d{4}\.|SPSS(?!3140)\d{4}\.', code, re.I): problems.append('page calls pkg_ / another form package')
    fx = forms_apx_helpers.forms_apx_members(ROOT)
    for name in set(re.findall(r'FORMS_APX\.([A-Z0-9_$]+)', code)):
        if name not in fx: problems.append('FORMS_APX.%s not in forms_apx.sql' % name)
    for m in re.finditer(r'FORMS_APX\.([A-Z0-9_$]+)\(([^()]*(?:\([^()]*\)[^()]*)*)\)', code):
        name, args = m.groups()
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if name in fx and given and not given <= fx[name]:
            problems.append('call FORMS_APX.%s: unknown parameters %s' % (name, sorted(given - fx[name])))
    for j in re.findall(r"p_action=>'NATIVE_JAVASCRIPT_CODE'\n,p_attribute_01=>(.*?)\n(?=[,)])", text, re.S):
        if j.count("',\n") + 1 > 3: problems.append('JavaScript action > 3 lines')
    for bad in ('ON_DEMAND', 'p_javascript_file_urls', 'AJAX_FUNCTION', 'NATIVE_DISABLE', 'NATIVE_ENABLE'):
        if bad in code: problems.append('not allowed: ' + bad)
    defined = re.findall(r'[ ,]p_id=>wwv_flow_api\.id\((\d+)\)', text)
    if len(defined) != len(set(defined)): problems.append('duplicate p_id')
    ref_ids = set(re.findall(r'(?:^|[ ,])p_id=>wwv_flow_api\.id\((\d+)\)', ref_txt))
    if set(defined) & ref_ids: problems.append('ids clash with f345')
    other_ids = set(re.findall(r'(?:^|[ ,])p_id=>wwv_flow_api\.id\((\d+)\)', others))
    if set(defined) & other_ids: problems.append('ids clash with the other component exports: %s' % sorted(set(defined) & other_ids)[:5])
    all_ids = set(re.findall(r'(?:^|[ ,])p_id=>wwv_flow_api\.id\((\d+)\)', '\n'.join(
        open(f, encoding='utf-8', errors='replace').read() for f in ALL_EXPORTS)))
    if set(defined) & all_ids: problems.append('ids clash with a component export of 202530: %s' % sorted(set(defined) & all_ids)[:5])
    if PAGE_GROUP_SPSS not in other_ids: problems.append('page group SPSS %s not in the SPSS1100 export' % PAGE_GROUP_SPSS)
    missing = set(re.findall(r'wwv_flow_api\.id\((\d+)\)', text)) - set(defined) - ref_ids - other_ids
    if missing: problems.append('ids used but defined nowhere: %s' % sorted(missing))
    for k_, v in F345.items():
        if v not in ref_ids: problems.append('f345 id %s (%s) not in f345.sql' % (k_, v))
    ref_items = set(names_of(ref_txt, 'create_flow_item')) | set(names_of(others, 'create_flow_item'))
    for n in names_of(text, 'create_flow_item'):
        if n in ref_items: problems.append('application item %s already exists (f345 / other export)' % n)
    ref_items |= set(names_of(text, 'create_flow_item'))
    for n in ('SSO_APP_USER', 'P_CURR_PORT_CD', 'P_GLOBAL_V_WS_ID', 'V_USR_TYPE', 'P_PORT_TYPE', 'P_MFST_TYPE',
              'P_MFST_PORT_CD', 'P_MFST_NBR', 'P_MFST_DT'):
        if n not in ref_items: problems.append('application item %s not in f345 / the 203530 exports' % n)
    lovs_here = set(re.findall(r"p_lov_name=>'([^']+)'", text))
    other_lovs = set(re.findall(r"p_lov_name=>'([^']+)'", ref_txt + others))
    for n in lovs_here & other_lovs: problems.append('LOV %s already exists (f345 / other export)' % n)
    for n in REUSED_LOVS:
        if n not in OTHER_LOV_IDS: problems.append('reused LOV %s not in the 203530 exports' % n)
    for n in set(re.findall(r"p_named_lov=>'([^']+)'", text)):
        if n not in lovs_here | other_lovs: problems.append('named LOV %s not defined' % n)
    spec_raw = open(PKG, encoding='utf-8').read()
    body_raw = open(PKG.replace('_spec.sql', '_body.sql'), encoding='utf-8').read()
    members = {}
    for m in re.finditer(r'(?ms)^\s*(?:PROCEDURE|FUNCTION)\s+(\w+)\s*(\((.*?)\))?\s*(?:RETURN\s+\w+\s*)?;', pkg_txt):
        members[m.group(1).upper()] = set(re.findall(r'(?m)(?:^|,|\()\s*([A-Z_0-9$]+)\s+(?:IN|OUT)\b', m.group(3) or ''))
    for m in re.finditer(r'SPSS3140\.([A-Z_0-9]+)(\(([^()]*(?:\([^()]*\)[^()]*)*)\))?', code):
        name, args = m.group(1), m.group(3) or ''
        if name not in members:
            problems.append('SPSS3140.%s not in spss3140_spec.sql' % name)
            continue
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if given - members[name]:
            problems.append('call SPSS3140.%s: unknown parameters %s' % (name, sorted(given - members[name])))
    for name in re.findall(r"p_(?:name|process_name|validation_name)=>'([^']*)'", text):
        if '.' in name and ' ' not in name and not name.startswith('P'): problems.append('dot in component name ' + name)
    page_items_ = set(names_of(text, 'create_page_item'))
    for n in page_items_:
        if len(n.encode()) > 30: problems.append('page item name longer than 30 bytes: ' + n)
    app_items = ref_items | {'APP_USER', 'REQUEST', 'APP_ID'}
    for b in set(re.findall(r"(?<![\w$&])[:](P\d+_\w+|P_\w+|G_\w+|SSO_APP_USER|V_USR_TYPE|P0_PAGE_PK)\b", code)):
        if b not in page_items_ | app_items and not b.startswith('P0_'): problems.append('bind :%s has no item' % b)
    for b in set(re.findall(r"&(P\d+_\w+)\.", code)):
        if b not in page_items_ and not b.startswith('P0_'): problems.append('substitution &%s. has no item' % b)
    for b in set(re.findall(r"p_attribute_0[23]=>'([^']+)'", code)):
        for i in b.split(','):
            if re.match(r'P\d+_', i) and i not in page_items_: problems.append('FOS item %s missing' % i)
    if text.count('\nbegin\n') != text.count('\nend;\n/'): problems.append('begin/end not balanced')
    if "p_name=>'NUMBER ONLY'" in text: problems.append('NUMBER ONLY DA on a form page (it belongs to page 0)')
    for c in text.split('wwv_flow_api.create_page_item(')[1:]:
        c = c[:c.find('\n);')]
        if "p_display_as=>'NATIVE_NUMBER_FIELD'" in c and number_only.CLASS not in c and not any(
                re.search(r"p_name=>'P\d+_%s'" % d, c) for d in DECIMAL_ITEMS):
            problems.append('number field without class %s' % number_only.CLASS)
    for p in parameter_names.unqualified_in_sql(spec_raw, body_raw):
        problems.append('package body: parameter not qualified inside SQL: %s' % (p,))
    problems += ['package: BOOLEAN %s inside SQL in %s (no BOOLEAN in SQL on 12.1.0.2: ORA-00920)' % (b, m)
                 for m, b, _ in parameter_names.boolean_in_sql(spec_raw, body_raw)]
    problems += ['package: exception %s does not exist (PLS-00201): %s' % (x, l)
                 for x, l in parameter_names.unknown_exceptions(spec_raw, body_raw)]
    for p in parameter_names.private_functions_in_sql(spec_raw, body_raw):
        problems.append('package body: private function inside SQL: %s' % (p,))
    if re.search(r'\b[IO]{1,2}_[A-Z]\w*\s+(IN|OUT)\b', spec_raw): problems.append('I_ / IO_ / O_ parameter in the spec')
    for name in re.findall(r'(?m)^\s*(?:PROCEDURE|FUNCTION)\s+(\w+)', spec_raw + body_raw):
        if len(name.encode()) > 30: problems.append('identifier longer than 30 bytes: ' + name)
    for name in re.findall(r'(?m)^\s+([A-Z_0-9]+)\s+(?:IN|OUT)\b', spec_raw):
        if len(name.encode()) > 30: problems.append('parameter longer than 30 bytes: ' + name)
    problems += ['package: FORMS_APX helper copy %s' % (x,) for x in forms_apx_helpers.leftovers(body_raw)]
    problems += ['package: %s' % (x,) for x in forms_apx_helpers.unknown_calls(body_raw, ROOT)]
    counts = {k_: len(re.findall(r'wwv_flow_api\.%s\(' % k_, text)) for k_ in [
        'create_page', 'create_page_plug', 'create_page_item', 'create_page_button', 'create_page_validation',
        'create_page_process', 'create_page_da_event', 'create_page_da_action', 'create_page_computation', 'create_page_branch',
        'create_region_column', 'create_interactive_grid', 'create_ig_report_column', 'create_list_of_values', 'create_flow_item',
        'create_message']}
    counts['NATIVE_JAVASCRIPT_CODE actions'] = text.count("p_action=>'NATIVE_JAVASCRIPT_CODE'")
    counts['FOS actions'] = text.count("p_action=>'PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE'")
    return problems, counts, sorted(ph)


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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS3140', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS3140', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)

