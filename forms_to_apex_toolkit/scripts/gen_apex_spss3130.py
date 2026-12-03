# -*- coding: utf-8 -*-
"""
gen_apex_spss3130.py - step 04: APEX 21.2 component export of SPSS3130 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS3130 (function SPSS6100 "MAINTAIN OPEN AND LEFT BILLS OF LADING", export manifests: block WHERE MFST_TYPE = 2):
the query-only manifest header VSSL_MFSTS, the multi-record block VSSL_BLS (4 rows, update only: BL_STA_CD, BL_CNTNRS_QTY),
the read-only items BL_ITEMS of the current BL and the read-only entry totals ENTRS_SUM (view BL_ITEM_ENTRS_SUM_VW) of the
current item. Layout: page 3130 = header Form region + editable Interactive Grid VSSL_BLS (row save in
SPSS3130.VSSL_BLS_SAVE_ROW) + read-only grids BL_ITEMS (selected BL) and ENTRS_SUM (selected item); search page 313001 =
LOV form LOV_VSSL_MFSTS; the same LOV form on MFST_NBR (KEY-LISTVAL) = Popup LOV P3130_MFST_NBR_PK with Additional Outputs
MFST_NBR / MFST_DT (R = number-Hijri date, UI-LOV-003; user 2026-12-02); the functions of PU EXEC_FUNS on the f345 functions drawer: CD5_BL_CNTNRS -> 9007 LOV_BL_CNTNRS
(SPSS2120 export), CD10_BL_ITEMS -> 9009 LOV_VSSL_BL_ITEMS, CD20_BL_DLVRY -> 9010 LOV_BL_DLVRY (SPSS2130 export),
TRNFR_TO_LEFT -> page submit SAVE. The caller parameters P_QUERY_ONLY / P_BL_SEQ (FORM.PRE-FORM) are the page items
P3130_P_QUERY_ONLY / P3130_P_BL_SEQ.
Cloned from scripts/gen_apex_spss2130.py (same Designer function SPSS6100; SPSS3130 drops OPERATION_YARD_IN and adds
ENTRS_SUM and the query-only mode).

Design: analysis/SPSS3130/SPSS3130_apex_page_spec.md. The design data is in this file (HEADER_ITEMS, GRID_COLUMNS,
ITEMS_GRID, PROCESSES, DAS, LIST_DIALOGS ...): change it here and re-run.

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOVs, items, ids)
  apex/*/f345_*.sql                   every component export (id clashes)
  plsql/SPSS3130/spss3130_spec.sql    members of package SPSS3130 (checks)
Writes
  apex/SPSS3130/f345_spss3130.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS3130/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss3130.py
"""
import os, re, sys, json, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import number_only      # Number Field items: CSS class number_only + one page-load handler on page 0
import functions_drawer # the FUNCS region is on page 0, never on a form page
import item_icons       # Post Text icon next to every entry item
import items_to_submit  # every page item a query / LOV / FOS call reads is in its Items to Submit
import never_process    # no disabled (condition Never) page process (user request 2026-11-30)
import region_display_selector  # 2+ detail blocks -> Region Display Selector (user rule 2026-12-02)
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
PKG = os.path.join(ROOT, 'plsql', 'SPSS3130', 'spss3130_spec.sql')
OUT = os.path.join(ROOT, 'apex', 'SPSS3130', 'f345_spss3130.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + 'SPSS3130' + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
DATE, STAMP = '2026-12-01', '20261201000000'
FORM = 'SPSS3130'
PG, PG_SEARCH = 3130, 313001
PI = 'P3130_'
SHARED_BASE = 83130                # SPSS forms: 8 + form number
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
TITLE = 'البوالص المفتوحة والمتروكة - الصادر'

F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322')
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI
SAVED = 'تم الحفظ بنجاح'

# ============================================================================= design data (spec sections 4-12)
APP_ITEMS = []      # P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT (SPSS2120 export) exist; P_MFST_TYPE not used (type 2, D1)
LOVS = [   # name, LOV_APX call, list columns (Popup LOV; 4th value = hidden column, only an Additional Output), source
    ('SPSS3130_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P3130_PORT_CD',
                                               P_MFST_TYPE_ITEM='P3130_MFST_TYPE', P_KEY_WITH_DATE='Y'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'), ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2'),
      ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'hidden')],
     'MFST_NBR.KEY-LISTVAL / VSSL_BLS_LOV_BUT -> PU CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS (:GLOBAL.MFST_NBR / MFST_DT; '
     'the function of SPSS3120 bound to the items of page 3130)'),
]
REUSED_LOVS = ['LOV_MFST_TYPES', 'LOV_MFST_STATUS', 'LOV_BL_STATUS']
MESSAGES = []       # VSSL_BLS.ON-ERROR constraints VB_*: Text Messages of the SPSS2120 export (same constraints)
DECIMAL_ITEMS = ()
USERS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'

# ----------------------------------------------------------------------------- page 3130
R_FORM, R_BLS, R_ITEMS, R_ENTRS = '3130:plug:VSSL_MFSTS', '3130:plug:VSSL_BLS', '3130:plug:BL_ITEMS', '3130:plug:ENTRS_SUM'
R_RDS = '3130:plug:DETAILS'   # Region Display Selector of the three detail blocks
RECORD = ':P0_PAGE_PK IS NOT NULL'
HIJRI = '&P3130_HIJRI_DATE_FORMAT.'
# items in canvas order: region, name, column, type, label, data type, newline, span, extra
HEADER_ITEMS = [
    (R_FORM, 'PORT_CD', 'PORT_CD', 'NATIVE_NUMBER_FIELD', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(maxlen=4, read_only=RECORD,
          src='VSSL_MFSTS.PORT_CD (CGSO$NUMBER_MD, Update Allowed = false; WHEN-NEW-RECORD-INSTANCE := P_CURR_PORT_CD)')),
    (R_FORM, 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 3,
     dict(src='VSSL_MFSTS.PORT_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_MFSTS_VM_SDP_FK / WHEN-NEW-RECORD-INSTANCE)')),
    (R_FORM, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_DISPLAY_ONLY', 'نوع المانفيست', 'NUMBER', False, 3,
     dict(lov='LOV_MFST_TYPES', send=True,
          src='VSSL_MFSTS.MFST_TYPE (CGSO$POP_DO, CG_REF_CODES MFST_TYPES, not navigable; WNFI := NVL(P_MFST_TYPE, 1), '
              'parameter default 2, PRE-QUERY := 2, block WHERE MFST_TYPE = 2 -> always 2)')),
    (R_FORM, 'MFST_STG_CD', 'MFST_STG_CD', 'NATIVE_DISPLAY_ONLY', 'حالة المانفيست', 'NUMBER', False, 4,
     dict(lov='LOV_MFST_STATUS', send=True, src='VSSL_MFSTS.MFST_STG_CD (List Item, CG_REF_CODES MFST_STATUS, display only)')),
    (R_FORM, 'MFST_NBR_PK', None, 'NATIVE_POPUP_LOV', 'رقم المانفيست', None, True, 2,
     dict(maxlen=30, read_only=RECORD, req=False, lov='SPSS3130_MANIFEST_NUMBERS', manual=True,
          outputs='MFST_NBR:P3130_MFST_NBR,MFST_DT:P3130_MFST_DT',
          src='VSSL_MFSTS.MFST_NBR (CGSO$CHAR_ARB Required, Update Allowed = false; KEY-NEXT-ITEM queries the manifest; '
              'KEY-LISTVAL / VSSL_BLS_LOV_BUT -> CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS = Popup LOV, typing allowed; '
              'the number repeats every year -> R = number-Hijri date, UI-LOV-003; :GLOBAL.MFST_NBR / MFST_DT = '
              'Additional Outputs)')),
    (R_FORM, 'MFST_DT', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ المانفيست', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='VSSL_MFSTS.MFST_DT (CGSO$HDATE_ARB Required, Hijri; :GLOBAL.MFST_DT of the LOV form '
                                     '= Additional Output of P3130_MFST_NBR_PK; KEY-NEXT-ITEM of a typed number)')),
    (R_FORM, 'VYG_NBR', 'VYG_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم الرحلة', 'VARCHAR2', False, 2,
     dict(send=True, src='VSSL_MFSTS.VYG_NBR (Insert / Update Allowed = false)')),
    (R_FORM, 'SHIP_CD2', 'SHIP_CD', 'NATIVE_DISPLAY_ONLY', 'الباخرة', 'NUMBER', True, 2,
     dict(send=True, src='VSSL_MFSTS.SHIP_CD2 (column SHIP_CD, Insert / Update Allowed = false)')),
    (R_FORM, 'VSSL_ARBC_NAME2', None, 'NATIVE_DISPLAY_ONLY', 'اسم الباخرة', None, False, 4,
     dict(src='VSSL_MFSTS.VSSL_ARBC_NAME2 (non-database; POST-QUERY CGFK$QRY_VSSL_MFSTS_VM_SHP_FK)')),
    (R_FORM, 'SHPG_AGNT_NBR2', 'SHPG_AGNT_NBR', 'NATIVE_DISPLAY_ONLY', 'الوكيل الملاحي', 'NUMBER', False, 2,
     dict(send=True, src='VSSL_MFSTS.SHPG_AGNT_NBR2 (column SHPG_AGNT_NBR, Required, Insert / Update Allowed = false)')),
    (R_FORM, 'AGNT_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الوكيل', None, False, 4,
     dict(src='VSSL_MFSTS.AGNT_ARBC_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK)')),
    (R_FORM, 'ARRVL_DT', 'ARRVL_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الوصول', 'DATE', True, 2,
     dict(mask=HIJRI, send=True, src='VSSL_MFSTS.ARRVL_DT (CGSO$HDATE_ARB, Hijri, Insert / Update Allowed = false)')),
    (R_FORM, 'UNLD_DT', 'UNLD_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ التفريغ', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='VSSL_MFSTS.UNLD_DT (CGSO$HDATE_ARB, Hijri, Insert / Update Allowed = false)')),
]
HEADER_HIDDEN = [   # name, column, data type, value protected, default, source
    ('ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_MFSTS ROWID (Form region primary key, = P0_PAGE_PK)'),
    ('MFST_NBR', 'MFST_NBR', 'NUMBER', 'N', None,
     'VSSL_MFSTS.MFST_NBR (the number itself: Additional Output of P3130_MFST_NBR_PK / typed number, UI-LOV-003)'),
    ('MFST_EXISTS', None, None, 'N', 'N',
     'MFST_NBR.KEY-NEXT-ITEM: Y = one manifest with the typed number, M = several (the Popup LOV P3130_MFST_NBR_PK opens); default N '
     '(user rule 2026-11-26: tested by the client conditions of DA MFST_NBR WHEN-VALIDATE-ITEM)'),
    ('BL_SEQ', None, None, 'N', None,
     ':VSSL_BLS.BL_SEQ of the current BL = row selected in the grid VSSL_BLS (BL_ITEMS of the BL, the functions)'),
    ('ITEM_SEQ', None, None, 'N', None,
     ':BL_ITEMS.ITEM_SEQ of the current item = row selected in the grid BL_ITEMS (ENTRS_SUM of the item)'),
    ('P_QUERY_ONLY', None, None, 'N', '0',
     ':PARAMETER.P_QUERY_ONLY (default 0; caller sets 1 by URL -> FORM.PRE-FORM every block QUERY_ONLY, no functions)'),
    ('P_BL_SEQ', None, None, 'N', None,
     ':PARAMETER.P_BL_SEQ (caller, by URL; FORM.PRE-FORM: with P_QUERY_ONLY = 1 the BLs are limited to this BL_SEQ)'),
    ('CALL_URL', None, None, 'N', None, 'URL of the list dialog of a function (FOS SPSS3130.CALL_FUNCTION)'),
    ('CALL_TARGET', None, None, 'N', None, 'how to open P3130_CALL_URL (DIALOG / SUBMIT / NONE; FOS SPSS3130.CALL_FUNCTION)'),
    ('ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions filter (PU ADJ_FUNS: SPSS3130.ADJ_FUNS)'),
    ('MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID'),
    ('HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    ('HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]
MASTER = ("x.port_cd = :P3130_PORT_CD AND x.mfst_type = :P3130_MFST_TYPE AND x.mfst_nbr = :P3130_MFST_NBR\n"
          "   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P3130_MFST_DT)")
KEYS_SUBMIT = 'P3130_PORT_CD,P3130_MFST_TYPE,P3130_MFST_NBR,P3130_MFST_DT'

# editable grid VSSL_BLS (Designer block sync: VSSL_BLS.PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT = VSSL_MFSTS.*)
BLS_SQL = '\n'.join([
    '-- block VSSL_BLS of the manifest (CGBS$ join VSSL_BLS.* = VSSL_MFSTS.*), ORDER BY BL_SEQ;',
    '-- POST-QUERY CGFK$QRY_VSSL_BLS_VB_BO_FK -> outer join on BL_OWNERS (owner of the manifest).',
    '-- FORM.PRE-FORM: P_QUERY_ONLY = 1 and P_BL_SEQ set -> SET_BLOCK_PROPERTY(VSSL_BLS, DEFAULT_WHERE, BL_SEQ = P_BL_SEQ).',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.bl_seq, x.bl_nbr, x.owner_nbr AS owner_nbr2, bo.owner_name,',
    '       x.bl_shpmt_gnrl_desc, x.bl_tot_items, x.bl_cntnrs_qty, x.bl_sta_cd',
    '  FROM vssl_bls x, bl_owners bo',
    ' WHERE ' + MASTER,
    '   AND bo.port_cd (+) = x.port_cd AND bo.mfst_nbr (+) = x.mfst_nbr AND bo.mfst_dt (+) = x.mfst_dt',
    '   AND bo.mfst_type (+) = x.mfst_type AND bo.owner_nbr (+) = x.owner_nbr',
    "   AND (SPSS3130.IS_QUERY_ONLY(P_QUERY_ONLY => :P3130_P_QUERY_ONLY) = 'N' OR :P3130_P_BL_SEQ IS NULL",
    '        OR x.bl_seq = :P3130_P_BL_SEQ)',
    ' ORDER BY x.bl_seq'])
QUERY_ONLY = "SPSS3130.IS_QUERY_ONLY(P_QUERY_ONLY => :P3130_P_QUERY_ONLY) = 'Y'"
RO = 'Source: SPSS3130.VSSL_BLS.%s (Insert / Update Allowed = false - display only in the grid)'
GRID_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment='Source: SPSS3130.VSSL_BLS ROWID (grid key)'),
    dict(name='BL_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل', query_only=True, comment=RO % 'BL_SEQ'),
    dict(name='BL_NBR', kind='DISPLAY', data_type='VARCHAR2', heading='الرقم الأصلي', query_only=True, comment=RO % 'BL_NBR'),
    dict(name='OWNER_NBR2', kind='DISPLAY', data_type='NUMBER', heading='المالك', query_only=True,
         comment=RO % 'OWNER_NBR2 (column OWNER_NBR)'),
    dict(name='OWNER_NAME', kind='DISPLAY', data_type='VARCHAR2', heading='اسم مالك البوليصة', query_only=True,
         comment='Source: SPSS3130.VSSL_BLS.OWNER_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_BLS_VB_BO_FK)'),
    dict(name='BL_SHPMT_GNRL_DESC', kind='DISPLAY', data_type='VARCHAR2', heading='وصف بضاعة', query_only=True,
         comment=RO % 'BL_SHPMT_GNRL_DESC'),
    dict(name='BL_TOT_ITEMS', kind='DISPLAY', data_type='NUMBER', heading='أصناف', query_only=True, comment=RO % 'BL_TOT_ITEMS'),
    dict(name='BL_CNTNRS_QTY', kind='TEXT', data_type='NUMBER', heading='حاويات', maxlen=5, read_only=QUERY_ONLY, each_row=False,
         comment='Source: SPSS3130.VSSL_BLS.BL_CNTNRS_QTY (CGSO$NUMBER_MR, updatable, range -9999 .. 9999; query only when '
                 'P_QUERY_ONLY = 1)'),
    dict(name='BL_STA_CD', kind='SELECT', data_type='NUMBER', heading='حالة البوليصة', req=True, lov='LOV_BL_STATUS',
         read_only=QUERY_ONLY, each_row=False,
         comment='Source: SPSS3130.VSSL_BLS.BL_STA_CD (List Item, Required, Update Allowed = true; CG_REF_CODES BL_STATUS; '
                 'query only when P_QUERY_ONLY = 1)'),
]
GRID_HIDDEN = ['ROW_ID']
GRID_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'U'"
GRID_VALIDATIONS = [   # name, column, code, condition (per row), source
    ('VSSL_BLS BL_STA_CD REQUIRED', 'BL_STA_CD',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :BL_STA_CD, ITEM_LABEL => 'حالة البوليصة');", GRID_ROW,
     'VSSL_BLS.BL_STA_CD (Required = true)'),
    ('VSSL_BLS BL_CNTNRS_QTY VALIDATION', 'BL_CNTNRS_QTY',
     'RETURN SPSS3130.BL_CNTNRS_QTY_VALIDATION(BL_CNTNRS_QTY => :BL_CNTNRS_QTY);', GRID_ROW,
     'VSSL_BLS.BL_CNTNRS_QTY (LowestAllowedValue -9999 / HighestAllowedValue 9999)'),
]
GRID_SAVE = ('SPSS3130.VSSL_BLS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, P_PAGE_PK => :P0_PAGE_PK, '
             'P_QUERY_ONLY => :P3130_P_QUERY_ONLY, BL_STA_CD => :BL_STA_CD, BL_CNTNRS_QTY => :BL_CNTNRS_QTY);')

# read-only grid BL_ITEMS (block sync: BL_ITEMS.* = VSSL_BLS.* of the current BL)
ITEMS_GRID = dict(
    key=R_ITEMS, block='BL_ITEMS', title='أصناف البوليصة', seq=30, uid='313000000310', display=RECORD, rds=True,
    src='SPSS3130.BL_ITEMS (base table VSSL_BL_ITEMS, 3 rows, query only; items of the current BL - CGBS$ join on '
        'PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT / BL_SEQ of VSSL_BLS)',
    sql='\n'.join([
        '-- block BL_ITEMS: items of the BL selected in the grid VSSL_BLS (none while no BL is selected), ORDER BY ITEM_SEQ;',
        '-- POST-QUERY CGFK$QRY_BL_ITEMS_VBI_VC_FK -> outer join on VSSL_CNTNRS / CNTNR_TYPES;',
        '-- CGFK$QRY_BL_ITEMS_VBI_PT_FK -> outer join on PKG_TYPES (unit). Not found: STR.DISPARBMSG 18-740 / 18-208 in',
        '-- Forms, an empty column here.',
        'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.item_seq, x.item_mark, x.actl_qty,',
        '       l_pt.pkg_type_desc AS l_pt_pkg_type_desc, x.actl_wgt, x.cntnr_seq,',
        '       vc.cntnr_mrk AS l_vc_cntnr_mrk, ct.cntnr_type AS l_cntt_cntnr_type',
        '  FROM vssl_bl_items x, vssl_cntnrs vc, cntnr_types ct, pkg_types l_pt',
        ' WHERE ' + MASTER,
        '   AND x.bl_seq = :P3130_BL_SEQ',
        '   AND vc.port_cd (+) = x.port_cd AND vc.mfst_nbr (+) = x.mfst_nbr AND vc.mfst_type (+) = x.mfst_type',
        '   AND vc.mfst_dt (+) = x.mfst_dt AND vc.cntnr_seq (+) = x.cntnr_seq',
        '   AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd',
        '   AND l_pt.pkg_type_cd (+) = x.pkg_type_cd',
        ' ORDER BY x.item_seq']),
    items=KEYS_SUBMIT + ',P3130_BL_SEQ', empty='لا توجد أصناف للبوليصة المختارة',
    cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('ITEM_SEQ', 'مسلسل', 'NUMBER', 'text'),
          ('ITEM_MARK', 'علامة/شاسيه', 'VARCHAR2', 'text'), ('ACTL_QTY', 'كمية', 'NUMBER', 'text'),
          ('L_PT_PKG_TYPE_DESC', 'وحدة', 'VARCHAR2', 'text'), ('ACTL_WGT', 'وزن', 'NUMBER', 'text'),
          ('CNTNR_SEQ', 'م حاوية', 'NUMBER', 'text'), ('L_VC_CNTNR_MRK', 'علامة حاوية', 'VARCHAR2', 'text'),
          ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2', 'text')])

# read-only grid ENTRS_SUM (block sync: ENTRS_SUM.* = BL_ITEMS.* of the current item)
ENTRS_GRID = dict(
    key=R_ENTRS, block='ENTRS_SUM', title='إجمالي الإدخالات', seq=40, uid='313000000410', display=RECORD, rds=True,
    src='SPSS3130.ENTRS_SUM (view BL_ITEM_ENTRS_SUM_VW, 4 rows, query only; entry totals of the current item - CGBS$ join on '
        'PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT / BL_SEQ / ITEM_SEQ of BL_ITEMS)',
    sql='\n'.join([
        '-- block ENTRS_SUM: entry totals (per entry date) of the item selected in the grid BL_ITEMS (none while no item is',
        '-- selected); no ORDER BY in Forms. The view has no ROWID: the grid key is the entry date.',
        "SELECT TO_CHAR(x.entry_dt, 'YYYYMMDDHH24MISS') AS row_id, FORMS_APX.HIJRI_TEXT(x.entry_dt) AS entry_dt,",
        '       x.qty_sum, x.wt_sum',
        '  FROM bl_item_entrs_sum_vw x',
        ' WHERE ' + MASTER,
        '   AND x.bl_seq = :P3130_BL_SEQ AND x.item_seq = :P3130_ITEM_SEQ']),
    items=KEYS_SUBMIT + ',P3130_BL_SEQ,P3130_ITEM_SEQ', empty='لا توجد إدخالات للصنف المختار',
    cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('ENTRY_DT', 'تاريخ الدخول', 'VARCHAR2', 'text'),
          ('QTY_SUM', 'الكمية المدخلة', 'NUMBER', 'text'), ('WT_SUM', 'الوزن المدخل', 'NUMBER', 'text')])

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every row of the port / type while the search text is empty',
    '-- (user request 2026-11-26). LOV form LOV_VSSL_MFSTS of CALL_MFSTS_LOV (P_PORT_CD, P_MFST_TYPE, P_MFST_NBR): the',
    '-- manifests of the port and type, of the typed number when there is one (its first query also limits to the last',
    '-- 30 Hijri days; a re-query drops that limit - not converted). No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vm.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               vm.mfst_nbr, vm.mfst_year, FORMS_APX.HIJRI_TEXT(vm.mfst_dt) AS mfst_dt, vm.ship_cd,',
    '               shp.vssl_arbc_name AS l_shp_vssl_arbc_name, vm.vyg_nbr, FORMS_APX.HIJRI_TEXT(vm.arrvl_dt) AS arrvl_dt',
    '          FROM vssl_mfsts vm, ships shp',
    '         WHERE vm.port_cd = :P313001_P_PORT_CD',
    '           AND vm.mfst_type = :P313001_P_MFST_TYPE',
    '           AND (:P313001_P_MFST_NBR IS NULL OR vm.mfst_nbr = :P313001_P_MFST_NBR)',
    '           AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd) x',
    " WHERE (:P313001_SEARCH IS NULL OR INSTR(UPPER(x.mfst_nbr || '|' || x.mfst_year || '|' || x.mfst_dt || '|' ||",
    "                   x.ship_cd || '|' || x.l_shp_vssl_arbc_name || '|' || x.vyg_nbr || '|' || x.arrvl_dt),",
    "                   UPPER(TRIM(:P313001_SEARCH))) > 0)"])
SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'link'),
    ('MFST_YEAR', 'لسنة', 'NUMBER', 'text'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'),
    ('SHIP_CD', 'رمز الباخرة', 'NUMBER', 'text'), ('L_SHP_VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2', 'text'),
    ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2', 'text'), ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2', 'text')]
SEARCH_PARAMETERS = ('-- CALL_MFSTS_LOV: Add_Parameter P_PORT_CD / P_MFST_TYPE / P_MFST_NBR of the header (session state of page 3130)\n'
                     ':P313001_P_PORT_CD := NVL(:P3130_PORT_CD, :P_CURR_PORT_CD);\n'
                     ':P313001_P_MFST_TYPE := NVL(:P3130_MFST_TYPE, 2);\n'
                     ':P313001_P_MFST_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P3130_MFST_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

PROCESSES = [   # point, seq, name, code, condition, source[, success]
    ('BEFORE_HEADER', 15, 'PARAMETERS ENTRY',
     'SPSS3130.PARAMETERS_ENTRY(P_MFST_PORT_CD => :P_MFST_PORT_CD, P_MFST_NBR => :P_MFST_NBR, P_MFST_DT => :P_MFST_DT, '
     'P_PAGE_PK => :P0_PAGE_PK);', ':P_MFST_NBR IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE: manifest of the caller (P_MFST_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT -> EXECUTE_QUERY)'),
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK',
     'SPSS3130.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of VSSL_MFSTS, URL-safe from page 313001; block WHERE MFST_TYPE = 2)'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P3130_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P3130_MODULE_ID, FORM_NAME => 'SPSS3130');", None,
     'f345 module id of the Page Functions list'),
    ('BEFORE_HEADER', 70, 'P0_PAGE_PK', ':P3130_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)'),
    ('BEFORE_HEADER', 80, 'Initialize form', None, None, 'block VSSL_MFSTS fetch (query only)'),
    ('BEFORE_HEADER', 82, 'POST-QUERY',
     'SPSS3130.POST_QUERY(P_PORT_CD => :P3130_PORT_CD, P_SHIP_CD2 => :P3130_SHIP_CD2, P_SHPG_AGNT_NBR2 => :P3130_SHPG_AGNT_NBR2, '
     'P_PORT_NAME => :P3130_PORT_NAME, P_VSSL_ARBC_NAME2 => :P3130_VSSL_ARBC_NAME2, P_AGNT_ARBC_NAME => :P3130_AGNT_ARBC_NAME);',
     ':P3130_ROW_ID IS NOT NULL', 'VSSL_MFSTS.POST-QUERY'),
    ('BEFORE_HEADER', 83, 'MFST_NBR_PK',
     ":P3130_MFST_NBR_PK := CASE WHEN :P3130_MFST_NBR IS NOT NULL THEN :P3130_MFST_NBR || '-' || :P3130_MFST_DT END;",
     ':P3130_ROW_ID IS NOT NULL', 'return value of the P3130_MFST_NBR_PK Popup LOV (SPSS3130_MANIFEST_NUMBERS R = '
     'number-Hijri date, UI-LOV-003)'),
    ('BEFORE_HEADER', 84, 'WHEN-CREATE-RECORD',
     'SPSS3130.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, '
     'P_PORT_CD => :P3130_PORT_CD, P_PORT_NAME => :P3130_PORT_NAME, P_MFST_TYPE => :P3130_MFST_TYPE);',
     ':P3130_ROW_ID IS NULL', 'FORM.WHEN-NEW-FORM-INSTANCE (MFST_TYPE) + VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE (PORT_CD, PORT_NAME)'),
    ('BEFORE_HEADER', 88, 'ADJ_FUNS', ':P3130_ADJ_FUNS := SPSS3130.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, P_QUERY_ONLY => :P3130_P_QUERY_ONLY);', None,
     'PU ADJ_FUNS (the list functions need a BL; the selected BL is checked by CALL_FUNCTION) + EXEC_FUNS P_QUERY_ONLY = 1 '
     '-> DISABLE_ALL_FUNS'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P3130_MODULE_ID, P_HERO_TITLE => :P3130_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)'),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS3130.PRE_QUERY(P_PORT_CD => :P3130_PORT_CD, P_MFST_NBR => :P3130_MFST_NBR, '
     'P_MFST_DT => :P3130_MFST_DT);\n'
     ':P3130_BL_SEQ := NULL;\n:P3130_ITEM_SEQ := NULL;',
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL + PRE-QUERY (EXECUTE_QUERY of the manifest; MFST_TYPE 2; the date '
     'of the chosen row - no look-up)'),
    ('AFTER_SUBMIT', 30, 'PRE-DELETE', 'SPSS3130.PRE_DELETE;', ":REQUEST = 'DELETE'",
     'block VSSL_MFSTS Delete Allowed = false (page 0 DELETE)'),
    ('AFTER_SUBMIT', 110, 'VSSL_BLS - Save Interactive Grid Data', "'IG'", ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'",
     'block VSSL_BLS DML (update only; TOOLBAR.SAVE / KEY-F5 COMMIT, EXEC_FUNS TRNFR_TO_LEFT COMMIT_FORM)', SAVED),
]
VALIDATIONS = [   # name, item, code, condition, source
    ('PORT_CD VALIDATION', 'PORT_CD', 'RETURN SPSS3130.PORT_CD_VALIDATION(P_PORT_CD => :P3130_PORT_CD);',
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS 1 -> 18-200)'),
    ('MFST_NBR REQUIRED', 'MFST_NBR',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P3130_MFST_NBR, ITEM_LABEL => 'رقم المانفيست');",
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_MFSTS.MFST_NBR (Required = true; KEY-NEXT-ITEM: NULL -> FORM_TRIGGER_FAILURE)'),
]
COMPUTATIONS_3130 = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]
FUNCTIONS = [   # code, source
    ('CD5_BL_CNTNRS', 'PU EXEC_FUNS CD5_BL_CNTNRS -> CALL_BL_CNTNRS_LOV (LOV form LOV_BL_CNTNRS, dialog 9007)'),
    ('CD10_BL_ITEMS', 'PU EXEC_FUNS CD10_BL_ITEMS -> CALL_BL_ITEMS_LOV (LOV form LOV_VSSL_BL_ITEMS, dialog 9009)'),
    ('CD20_BL_DLVRY', 'PU EXEC_FUNS CD20_BL_DLVRY -> CALL_BL_DLVRY_LOV (LOV form LOV_BL_DLVRY, dialog 9010)'),
]
OPEN_JS = "if ($v('P3130_CALL_TARGET') === 'DIALOG') { apex.navigation.redirect($v('P3130_CALL_URL')); }"
DAS_3130 = [   # name, event, selection, client condition, fire on init, actions, source
    ('PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P3130_PORT_CD'), ('NOT_NULL', None), False,
     [fos('SPSS3130.PORT_CD_WHEN_VALIDATE_ITEM(P_PORT_CD => :P3130_PORT_CD, P_PORT_NAME => :P3130_PORT_NAME);',
          ['P3130_PORT_CD'], ['P3130_PORT_NAME'])],
     'VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS 1 -> 18-200; PORT_NAME)'),
    ('MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P3130_MFST_NBR_PK'),
     ('JAVASCRIPT_EXPRESSION', "$v('P3130_MFST_NBR_PK') !== '' && $v('P3130_MFST_NBR_PK').indexOf('-') === -1"), False,
     [fos(':P3130_MFST_NBR := :P3130_MFST_NBR_PK;\n:P3130_MFST_DT := NULL;\n'
          'SPSS3130.MFST_NBR_WHEN_VALIDATE_ITEM(P_PORT_CD => :P3130_PORT_CD, P_MFST_TYPE => :P3130_MFST_TYPE, '
          'P_MFST_NBR => :P3130_MFST_NBR, P_MFST_EXISTS => :P3130_MFST_EXISTS);',
          ['P3130_PORT_CD', 'P3130_MFST_TYPE', 'P3130_MFST_NBR_PK'], ['P3130_MFST_NBR', 'P3130_MFST_DT', 'P3130_MFST_EXISTS']),
      dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P3130_MFST_EXISTS', 'Y')),
      dict(action='JS', code="$('#P3130_MFST_NBR_PK_lov_btn').trigger('click');", when=('EQUALS', 'P3130_MFST_EXISTS', 'M'))],
     'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM for a typed number (COUNT = 1 -> EXECUTE_QUERY; 0 -> 18-570; > 1 -> '
     'CALL_MFSTS_LOV = the Popup LOV opens)'),
    ('MFST_NBR LOV RETURN', 'change', ('ITEM', 'P3130_MFST_NBR_PK'),
     ('JAVASCRIPT_EXPRESSION', "$v('P3130_MFST_NBR_PK').indexOf('-') > 0"), False,
     [dict(action='SUBMIT', request='EXECUTE_QUERY')],
     'VSSL_MFSTS.MFST_NBR.KEY-LISTVAL (CALL_MFSTS_LOV; :GLOBAL.MFST_NBR / MFST_DT = Additional Outputs -> EXECUTE_QUERY, '
     'no second lookup)'),
    ('VSSL_BLS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_BLS), None, False,
     [dict(action='SET_VALUE', item='P3130_BL_SEQ',
           js="this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'BL_SEQ') : ''"),
      dict(action='SET_VALUE', item='P3130_ITEM_SEQ', js="''"),
      dict(action='NATIVE_REFRESH', region=R_ITEMS), dict(action='NATIVE_REFRESH', region=R_ENTRS)],
     'current record of VSSL_BLS (:VSSL_BLS.BL_SEQ): BL_ITEMS of the BL, ENTRS_SUM cleared (CGBS$ ON-POPULATE-DETAILS / '
     'ON-CLEAR-DETAILS)'),
    ('BL_ITEMS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_ITEMS), None, False,
     [dict(action='SET_VALUE', item='P3130_ITEM_SEQ',
           js="this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'ITEM_SEQ') : ''"),
      dict(action='NATIVE_REFRESH', region=R_ENTRS)],
     'current record of BL_ITEMS (:BL_ITEMS.ITEM_SEQ): ENTRS_SUM of the item (CGBS$ ON-POPULATE-DETAILS / QUERY_DETAILS)'),
] + [('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
      [fos("SPSS3130.CALL_FUNCTION(FUNCTION_CODE => '%s', P_PAGE_PK => :P0_PAGE_PK, P_QUERY_ONLY => :P3130_P_QUERY_ONLY, "
           "P_BL_SEQ => :P3130_BL_SEQ, APP_ID => :APP_ID, P_CALL_URL => :P3130_CALL_URL, P_CALL_TARGET => :P3130_CALL_TARGET);" % code,
           ['P3130_P_QUERY_ONLY', 'P3130_BL_SEQ'], ['P3130_CALL_URL', 'P3130_CALL_TARGET']),
       dict(action='JS', code=OPEN_JS)],
      'TMPLT EXECUTE_FUNCTION (%s): ADJ_FUNS (needs :VSSL_BLS.BL_SEQ), %s' % (code, s)) for code, s in FUNCTIONS] + [
    ('TRNFR_TO_LEFT EXECUTE-FUNCTION', 'custom:TRNFR_TO_LEFT', ('DOCUMENT',), None, False,
     [dict(action='SUBMIT', request='SAVE')],
     'TMPLT EXECUTE_FUNCTION (TRNFR_TO_LEFT): PU EXEC_FUNS COMMIT_FORM; COMMIT; GO_BLOCK(VSSL_BLS); EXECUTE_QUERY '
     '= page submit SAVE (grid VSSL_BLS saved, page shown again)'),
]

LIST_DIALOGS = []   # 9007 LOV_BL_CNTNRS (SPSS2120), 9009 LOV_VSSL_BL_ITEMS / 9010 LOV_BL_DLVRY (SPSS2130) are reused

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
        p += [('p_attribute_01', q('DIALOG')), ('p_attribute_02', q('FIRST_ROWSET')), ('p_attribute_03', q('N'))]
        if it.get('manual'):   # the Forms key item is typed too: Manual Entry Y, Search As You Type Y
            p += [('p_attribute_04', q('Y')), ('p_attribute_05', q('Y'))]
            UNCERTAIN.add('Popup LOV p_attribute_04 Manual Entry Y / p_attribute_05 Search As You Type Y (f202604 shows '
                          '04 N / 05 Y; the Forms key item MFST_NBR is also typed)')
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
          ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq']))]
    if g.get('rds'):      # a tab of the Region Display Selector of the page
        p.append(('p_include_in_reg_disp_sel_yn', q('Y')))
    p += [('p_query_type', q('SQL')),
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
        item = {'MFST_NBR': 'MFST_NBR_PK'}.get(item, item)   # the number is hidden: the error goes on the Popup LOV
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
-- File        : apex/SPSS3130/f345_spss3130.sql
-- Generated by: Claude Code (scripts/gen_apex_spss3130.py, step 04) from
--               analysis/SPSS3130/SPSS3130_apex_page_spec.md, %s, form SPSS3130 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: query-only native Form region on
--               VSSL_MFSTS (key ROWID), editable Interactive Grid VSSL_BLS (update only, PL/SQL row save), read-only
--               grids BL_ITEMS of the selected BL and ENTRS_SUM of the selected item, FOS + native dynamic actions,
--               one-line calls into package SPSS3130 (version 002) and FORMS_APX.
-- Contents    : component export INTO application 203530: pages 3130 (main), 313001 (search = LOV_VSSL_MFSTS),
--               LOV SPSS3130_MANIFEST_NUMBERS (Popup LOV of MFST_NBR, LOV_APX.LOV_MANIFEST_NUMBERS). Reuses the page group SPSS (SPSS1100), the application items
--               P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT (SPSS2120), the list dialogs 9007 LOV_BL_CNTNRS (SPSS2120),
--               9009 LOV_VSSL_BL_ITEMS / 9010 LOV_BL_DLVRY (SPSS2130) and the LOVs %s.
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


def shared_components():
    """shared LOVs of this export (as gen_apex_spss2410.py; a 4-value list column = hidden Additional Output)"""
    out = []
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, cols, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: SPSS3130 ' + s + ' / spec 6')]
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
        ('p_page_comment', src('SPSS3130.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS3130.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-file-text-o" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">المنافيست البحرية</div><div class="cg-hero-t">&P3130_HERO_TITLE.</div>'
            '<div class="cg-hero-d">صيانة البوالص المفتوحة والمتروكة لمانفيست الصادر وإجمالي إدخالات الأصناف</div></div></div></div>')
    nid('3130:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('3130:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VSSL_MFSTS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS3130.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region(R_FORM, 'المانفيست', 'VSSL_MFSTS', 10, 'VSSL_MFSTS', None,
                  'SPSS3130.VSSL_MFSTS (master, single record, query only: Update / Delete Allowed = false, Insert impossible '
                  '(required SHPG_AGNT_NBR2 not insertable); WHERE NVL(:PARAMETER.P_MFST_*), MFST_TYPE = 2; key mode ROWID) / spec 3'))
    UNCERTAIN.add('query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT')
    # Region Display Selector of the detail blocks (user rule 2026-12-02: more than one detail block -> Region Display
    # Selector; a Forms tab canvas -> Tabs Container). As the real 21.2 export f202604 page DCLN2150, but (user request
    # 2026-12-02) with "Show All" (p_attribute_02 Y) and the region template Tabs Container.
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('التفاصيل')), ('p_region_name', q('VSSL_MFSTS_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '15'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS3130 detail blocks VSSL_BLS / BL_ITEMS / ENTRS_SUM of canvas CG$PAGE_1 (3 details, no tab '
                               'canvas) -> Region Display Selector with Show All (template Tabs Container) / spec 2'))]))
    # editable grid VSSL_BLS
    nid(R_BLS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_BLS)), ('p_plug_name', q('البوالص')), ('p_region_name', q('VSSL_BLS')),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', '20'), ('p_include_in_reg_disp_sel_yn', q('Y')),
        ('p_query_type', q('SQL')), ('p_plug_source', lit(BLS_SQL)), ('p_plug_source_type', q('NATIVE_IG')), ('p_ajax_items_to_submit', q(KEYS_SUBMIT)),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_plug_comment', src('SPSS3130.VSSL_BLS (base table VSSL_BLS, 4 rows displayed, Insert / Delete Allowed = false, '
                               'updatable BL_STA_CD / BL_CNTNRS_QTY (read only when P_QUERY_ONLY = 1); detail of VSSL_MFSTS by '
                               'CGBS$) / spec 3'))]))
    P_.extend(grid_row_columns(R_BLS))
    for i, c in enumerate(GRID_COLUMNS):
        A(grid_column(R_BLS, c, (i + 3) * 10))
    P_.extend(editable_grid(R_BLS, '313000000210', 'u', [c['name'] for c in GRID_COLUMNS], GRID_HIDDEN,
                            'لا توجد بوالص لهذا المانفيست', 4))
    UNCERTAIN.add('editable IG with p_edit_operations u only (no add / delete row) and a Select List column on a shared LOV')
    UNCERTAIN.add('IG Selection Change DA on an editable grid (P3130_BL_SEQ from the selected record)')
    P_.extend(list_grid(PG, ITEMS_GRID, None, None))
    P_.extend(list_grid(PG, ENTRS_GRID, None, None))
    UNCERTAIN.add('Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD (Mode) / 02 Y (Include Show All) / '
                  '03 N (Remember Last Selection) - f202604 DCLN2150 shows only 02 = N; region template Tabs Container on a '
                  'selector region (no example); p_include_in_reg_disp_sel_yn on the detail regions; cg-rds has no rule in f345')
    UNCERTAIN.add('IG Selection Change DA on the read-only grid BL_ITEMS (P3130_ITEM_SEQ, refresh ENTRS_SUM)')
    nid('3130:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('3130:branch:STAY')), ('p_branch_name', q('SPSS3130 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:3130:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the manifest after COMMIT and EXECUTE_QUERY (P0_PAGE_PK kept) / spec 12'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in HEADER_ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        A(page_item(PG, R_FORM, seq, it, form_region=True))
    seq = 1000
    for name, col, dt, vp, default, s in HEADER_HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp, pk=(name == 'ROW_ID'),
                  default=default, protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, R_FORM, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS_3130, 1):
        A(computation(PG, n, PI + item, expr, s))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    for n, (name, col, code, cond, s) in enumerate(GRID_VALIDATIONS, 1):
        key = '3130:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_tabular_form_region_id', ref(R_BLS)), ('p_validation_name', q(name)),
            ('p_validation_sequence', str(100 + n * 10)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
            ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS3130.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)')
    for row in PROCESSES:
        point, seq, name, code, cond, s = row[:6]
        key = '3130:proc:%s:%s' % (point, name)
        if name == 'Initialize form':
            A(process(key, seq, point, name, None, None, 'SPSS3130 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=R_FORM))
        elif code == "'IG'":
            A(process(key, seq, point, name, None, cond, 'SPSS3130 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=R_BLS,
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID_SAVE)), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=row[6]))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS3130 ' + s + ' / spec 8', success=row[6] if len(row) > 6 else None))
    for n, d in enumerate(DAS_3130, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('CALL_FUNCTION: APEX_PAGE.GET_URL of a modal page returns javascript:apex.navigation.dialog(...); '
                  'apex.navigation.redirect runs a javascript: URL (as SPSS2120)')
    return block('application/pages/page_03130', '\n'.join(P_))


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
        ('p_page_comment', src('SPSS3130 CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS (MFST_NBR.KEY-LISTVAL, VSSL_BLS_LOV_BUT, '
                               'KEY-NEXT-ITEM with several manifests) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة المنافيستات')), ('p_region_name', q('VSSL_MFSTS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_VSSL_MFSTS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='VSSL_MFSTS_SEARCH', title='المنافيست', seq=20, uid='313001000201', empty='لا توجد نتائج',
             sql=SEARCH_SQL, items='P313001_SEARCH,P313001_P_PORT_CD,P313001_P_MFST_TYPE,P313001_P_MFST_NBR', cols=SEARCH_COLUMNS,
             src='LOV_VSSL_MFSTS.VSSL_MFSTS (manifests of P_PORT_CD / P_MFST_TYPE [/ P_MFST_NBR]; POST-QUERY ship name); one '
                 'search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:3130:&SESSION.::&DEBUG.:3130:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P313001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_VSSL_MFSTS.VSSL_MFSTS query criteria (QBE of MFST_NBR, MFST_DT, SHIP_CD ...) as one text')))
    for i, x in enumerate(['P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR'], 2):
        A(page_item(pg, crit, i * 10, dict(name='P313001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_VSSL_MFSTS :PARAMETER.%s (Add_Parameter of SPSS3130 '
                                                    'CALL_MFSTS_LOV; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS3130 PU CALL_MFSTS_LOV (Add_Parameter P_PORT_CD, P_MFST_TYPE, P_MFST_NBR of the header; after CLEAR SEARCH) '
              '/ spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_VSSL_MFSTS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS3130 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_VSSL_MFSTS PB_EXECUTE / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P313001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_VSSL_MFSTS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P313001_SEARCH'))], refresh],
             'LOV_VSSL_MFSTS PB_ENTER (new search criteria) / spec 3')]:
        nid(ek, 8)
        A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(seq))] + trig + extra
               + [('p_da_event_comment', src(s))]))
        for i, a in enumerate(acts, 1):
            nid('%s:%d' % (ek, i * 10), 9)
            A(call('create_page_da_action', [('p_id', ref('%s:%d' % (ek, i * 10))), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                             ('p_action_sequence', str(i * 10)), ('p_execute_on_page_init', q('N'))] + a))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%d' % pg, '\n'.join(P_))


def list_dialog_page(d):
    """read-only list dialog named after the LOV form (as 9002 - 9008 of SPSS2110 / SPSS2120): CTRL_BLK + PB_CANCEL, the grid"""
    pg = d['page']
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(d['form'])), ('p_alias', q(d['form'].replace('_', '-'))),
        ('p_page_mode', q('MODAL')), ('p_step_title', q(d['title'])), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('600')),
        ('p_dialog_width', q(str(d['width']))), ('p_protection_level', q('C')),
        ('p_page_comment', src('%s.fmb (LOV form, display only) called by SPSS3130 %s / spec 2' % (d['form'], d['caller']))),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: %s (CALL_FORM from SPSS3130)' % d['form']))
    ck = k(pg, 'CTRL_BLK')
    A(hero_region(ck, d['title'], 'CTRL_BLK', 10, '%s.CTRL_BLK (window title, PB_CANCEL; the parameters of the form) / spec 3'
                  % d['form']))
    g = dict(key=k(pg, 'IG'), block=d['block'], title=d['title'], seq=20, sql=d['sql'], uid=d['uid'],
             items=','.join('P%d_%s' % (pg, x) for x in d['keys']), cols=d['cols'],
             src='%s (display only; the OK button COPY_SELECTED_VALUES is not used by SPSS3130)' % d['src'])
    P_.extend(list_grid(pg, g, None, None))
    for i, x in enumerate(d['keys'], 1):
        A(page_item(pg, ck, i * 10, dict(name='P%d_%s' % (pg, x), kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
                                          comment='Source: %s :PARAMETER.%s (Add_Parameter of SPSS3130 %s)'
                                                  % (d['form'], x, d['caller']))))
    A(button(pg, '%d:btn:CANCEL' % pg, ck, 10, 'CANCEL', 'إغلاق', 'fa-times', 'cg-b-clear', 'DEFINED_BY_DA',
             '%s.CTRL_BLK.PB_CANCEL (EXIT_FORM) / spec 5' % d['form']))
    A(da(pg, 1, 'PB_CANCEL WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:CANCEL' % pg), None, False,
         [dict(action='NATIVE_DIALOG_CANCEL')], '%s.CTRL_BLK.PB_CANCEL.WHEN-BUTTON-PRESSED (EXIT_FORM)' % d['form']))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%05d' % pg, '\n'.join(P_))


def gen():
    out = [header()]
    W = out.append
    out.extend(shared_components())
    W(main_page())
    W(search_page_block())
    for d in LIST_DIALOGS:
        W(list_dialog_page(d))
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
    problems = (region_display_selector.check(text) + tabs_container.check(text) + ig_column_action.check(text) + never_process.check(text) + ig_sort.check(text) + readonly_text.check(text) + items_to_submit.check(text) + client_condition.check(text)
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
    if re.search(r'\bpkg_\w+\.|IMPR\d{4}\.|SPSS(?!3130)\d{4}\.', code, re.I): problems.append('page calls pkg_ / another form package')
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
    for m in re.finditer(r'SPSS3130\.([A-Z_0-9]+)(\(([^()]*(?:\([^()]*\)[^()]*)*)\))?', code):
        name, args = m.group(1), m.group(3) or ''
        if name not in members:
            problems.append('SPSS3130.%s not in spss3130_spec.sql' % name)
            continue
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if given - members[name]:
            problems.append('call SPSS3130.%s: unknown parameters %s' % (name, sorted(given - members[name])))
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS3130', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS3130', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
