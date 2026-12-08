# -*- coding: utf-8 -*-
"""
gen_apex_spss6300.py - step 04: APEX 21.2 component export of SPSS6300 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS6300 (review of the BL statuses of a manifest): the manifest VSSL_MFSTS (query only here, any manifest type,
chosen by PORT_CD / MFST_TYPE / MFST_NBR), the control block MFST_BLS (count of the BLs per status, PU DISP_STATUS) and
the side-menu functions RVIW_CRNT_MFST, RVIW_ALL_BLS (recompute BL_STA_CD, PU SPECIFIC_MFST / ALL_MFSTS) and
OPEN_UNCLM_FRM (SPSS6100). Layout: page 6300 = hero + fetch-only Form region VSSL_MFSTS + read-only Interactive Grid
MFST_BLS (one detail block: a plain region). Search page 630001 = LOV form LOV_VSSL_MFSTS (page 0 SEARCH); MFST_NBR also
keeps the Popup LOV. Cloned from scripts/gen_apex_spss6100.py (shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS6300/SPSS6300_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS6300/f345_spss6300.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS6300/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss6300.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-08', '20261208000000'
FORM = 'SPSS6300'
PG, PG_SEARCH = 6300, 630001
PI = 'P6300_'
SHARED_BASE = 86300                # SPSS forms: 8 + form number
TITLE = 'مراجعة حالة بوالص المانفيست'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

import os, re, sys, json, glob

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS6300_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P6300_PORT_CD',
                                               P_MFST_TYPE_ITEM='P6300_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'), ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'VSSL_MFSTS.MFST_NBR.KEY-LISTVAL / MFST_LOV_BUT -> PU SHOW_VSSL_MNFST_LOV (LOV form LOV_VSSL_MFSTS: P_PORT_CD, '
     'P_MFST_TYPE, P_MFST_NBR; :GLOBAL.MFST_NBR / MFST_DT; bound to P6300_PORT_CD / P6300_MFST_TYPE)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_MFST_TYPES', 'LOV_MFST_STATUS']

MESSAGES = []  # the page writes only VSSL_BLS.BL_STA_CD (no constraint of the ON-ERROR can fail)

# ----------------------------------------------------------------------------- page 6300
R_MFST, R_BLS = '6300:plug:VSSL_MFSTS', '6300:plug:MFST_BLS'

HIJRI = '&P6300_HIJRI_DATE_FORMAT.'
RO_PORT = ':P0_PAGE_PK IS NOT NULL OR NVL(:P_CURR_PORT_CD, 99) <> 99'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
MANIFEST_ITEMS = [
    (R_MFST, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P6300_L_SDP_PORT_NAME',
          read_only=RO_PORT,
          src='VSSL_MFSTS.PORT_CD (WHEN-NEW-RECORD-INSTANCE: P_CURR_PORT_CD, entrable only for NULL / 99; WHEN-VALIDATE-ITEM 18-200)')),
    (R_MFST, 'L_SDP_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 3,
     dict(src='VSSL_MFSTS.L_SDP_PORT_NAME (non-database; CGFK VM_SDP_FK = Additional Output of PORT_CD)')),
    (R_MFST, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_SELECT_LIST', 'نوع المانفيست', 'NUMBER', False, 3,
     dict(lov='LOV_MFST_TYPES', lov_null='NO', default='1', read_only=RECORD,
          src='VSSL_MFSTS.MFST_TYPE (list item MFST_TYPES, Initial Value 1; query criterion)')),
    (R_MFST, 'MFST_STG_CD', 'MFST_STG_CD', 'NATIVE_DISPLAY_ONLY', 'مرحلة المانفست', 'NUMBER', False, 4,
     dict(lov='LOV_MFST_STATUS', src='VSSL_MFSTS.MFST_STG_CD (list item MFST_STATUS, query only)')),
    (R_MFST, 'MFST_NBR', 'MFST_NBR', 'NATIVE_POPUP_LOV', 'رقم المانفيست', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=7, lov='SPSS6300_MANIFEST_NUMBERS', cascade='P6300_PORT_CD,P6300_MFST_TYPE',
          outputs='MFST_DT:P6300_MFST_DT', read_only=RECORD,
          src='VSSL_MFSTS.MFST_NBR (KEY-LISTVAL / MFST_LOV_BUT LOV form LOV_VSSL_MFSTS = Popup LOV, the number repeats '
              'every year: no manual entry; KEY-NEXT-ITEM 18-570 + EXECUTE_QUERY)')),
    (R_MFST, 'MFST_YEAR', 'MFST_YEAR', 'NATIVE_DISPLAY_ONLY', 'لسنة', 'NUMBER', False, 2,
     dict(src='VSSL_MFSTS.MFST_YEAR (query only)')),
    (R_MFST, 'MFST_DT', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ المانفيست', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='VSSL_MFSTS.MFST_DT (Hijri; :GLOBAL.MFST_DT of the LOV form = Additional Output)')),
    (R_MFST, 'SHIP_CD', 'SHIP_CD', 'NATIVE_DISPLAY_ONLY', 'الباخرة', 'NUMBER', True, 2,
     dict(src='VSSL_MFSTS.SHIP_CD (query only)')),
    (R_MFST, 'L_SHP_VSSL_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الباخرة', None, False, 4,
     dict(src='VSSL_MFSTS.L_SHP_VSSL_ARBC_NAME (non-database, CGFK VM_SHP_FK: POST-QUERY)')),
    (R_MFST, 'L_SHP_NTLY_CTRY_CD', None, 'NATIVE_DISPLAY_ONLY', 'جنسيتها', None, False, 2,
     dict(src='VSSL_MFSTS.L_SHP_NTLY_CTRY_CD (non-database, CGFK VM_SHP_FK: POST-QUERY)')),
    (R_MFST, 'L_CTRY_CRTY_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الدولة', None, False, 4,
     dict(src='VSSL_MFSTS.L_CTRY_CRTY_ARBC_NAME (non-database, CGFK VM_SHP_FK: POST-QUERY)')),
    (R_MFST, 'VYG_NBR', 'VYG_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم الرحلة', 'VARCHAR2', True, 4,
     dict(src='VSSL_MFSTS.VYG_NBR (query only)')),
    (R_MFST, 'ARRVL_DT', 'ARRVL_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الوصول', 'DATE', False, 4,
     dict(mask=HIJRI, src='VSSL_MFSTS.ARRVL_DT (Hijri, query only)')),
    (R_MFST, 'UNLD_DT', 'UNLD_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ التفريغ', 'DATE', False, 4,
     dict(mask=HIJRI, src='VSSL_MFSTS.UNLD_DT (Hijri, query only)')),
    (R_MFST, 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_DISPLAY_ONLY', 'الوكيل الملاحي', 'NUMBER', True, 2,
     dict(src='VSSL_MFSTS.SHPG_AGNT_NBR (Required switched off by WHEN-NEW-FORM-INSTANCE; query only)')),
    (R_MFST, 'L_SHAG_AGNT_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الوكيل', None, False, 6,
     dict(src='VSSL_MFSTS.L_SHAG_AGNT_ARBC_NAME (non-database, CGFK VM_SHAG_FK: POST-QUERY)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_MFST, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_MFSTS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_MFST, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_MFST, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of the function (none in PU EXEC_FUNS)'),
    (R_MFST, 'CALL_URL', None, None, 'N', None, 'URL of SPSS6100 for OPEN_UNCLM_FRM (FOS SPSS6300.CALL_FUNCTION)'),
    (R_MFST, 'CALL_TARGET', None, None, 'N', None, 'how to open P6300_CALL_URL (SUBMIT / REDIRECT)'),
    (R_MFST, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS (PU SHOW_GLOBALS)'),
    (R_MFST, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS6300.ADJ_FUNS)'),
    (R_MFST, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_MFST, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_MFST, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]

PERSISTENT_HIDDEN = set()

# control block MFST_BLS = PU DISP_STATUS (11 records of STATUS / BLS_COUNT); the '====' separator row is not kept
_STATUSES = [
    (1, 'بوالص مفتحـــــات', 'IN (0, 1, 21)'), (2, 'بوالص مرتبطه باذن تسليم', 'IN (4, 24)'),
    (3, 'بوالص مرتبطه ببيان ومفسوحة', 'IN (5, 25)'), (4, 'بوالص مرتبطه بتصريح مسافنة', '= 6'),
    (5, 'بوالص مخزنه في منطقة الايداع', '= 7'), (6, 'بوالص منقوله لجمرك آخر', '= 8'),
    (7, 'بوالص محوله الى محجوزات', '= 9'), (8, 'بوالص محوله الى متروكات', 'IN (2, 22)'),
    (9, 'بوالص محولة الى متروكات و تم تسديدها', 'IN (3, 23)'), (10, 'إجمالي عدد بوالص المانفيست ', None)]
BLS_SQL = '\n'.join(
    ['-- control block MFST_BLS filled by PU DISP_STATUS (VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE of a queried manifest):',
     '-- the number of BLs of the open manifest per BL_STA_CD group, the last row = all BLs. STATUS_SEQ keeps the',
     '-- record order of the Forms block (column sorting of the report, no ORDER BY in an IG).',
     'SELECT s.status_seq, s.status,',
     '       (SELECT COUNT(*) FROM vssl_bls vb',
     '         WHERE vb.port_cd = vm.port_cd AND vb.mfst_type = vm.mfst_type AND vb.mfst_nbr = vm.mfst_nbr',
     '           AND vb.mfst_dt = vm.mfst_dt',
     '           AND (s.status_seq = 10',
     ] + ['                OR (s.status_seq = %d AND vb.bl_sta_cd %s)%s' % (n, c, ')' if n == 9 else '')
          for n, _, c in _STATUSES if c] + [
     '       ) AS bls_count',
     '  FROM vssl_mfsts vm,',
     '       (' + '\n        UNION ALL '.join("SELECT %d status_seq, '%s' status FROM dual" % (n, t) for n, t, _ in _STATUSES)
     + ') s',
     ' WHERE vm.ROWID = CHARTOROWID(:P0_PAGE_PK)',
     ' ORDER BY s.status_seq'])

BLS_COLUMNS = [('STATUS_SEQ', 'م', 'NUMBER', 'text'), ('STATUS', 'الحالة', 'VARCHAR2', 'text'),
               ('BLS_COUNT', 'عدد البوالص', 'NUMBER', 'text')]

BLS_GRID = dict(key=R_BLS, block='MFST_BLS', title='حالة بوالص المانفيست', seq=20, uid='630000000210',
                empty='لا توجد بوالص', sql=BLS_SQL, items='P0_PAGE_PK', cols=BLS_COLUMNS, display=RECORD,
                src='SPSS6300.MFST_BLS (control block, 11 rows, PU DISP_STATUS: STATUS / BLS_COUNT; read-only grid)')

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

EXECUTE_QUERY = ":REQUEST = 'EXECUTE_QUERY'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS6300.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of VSSL_MFSTS)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P6300_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P6300_MODULE_ID, FORM_NAME => 'SPSS6300');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 25, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS6300.WHEN_NEW_FORM_INSTANCE(P_MFST_PORT_CD => :P_MFST_PORT_CD, P_MFST_TYPE => :P_MFST_TYPE, '
     'P_MFST_NBR => :P_MFST_NBR, P_MFST_DT => :P_MFST_DT, P_PAGE_PK => :P0_PAGE_PK);',
     ':P0_PAGE_PK IS NULL AND :P_MFST_NBR IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_MFST_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT of the caller = '
     'the application items, used once -> EXECUTE_QUERY; spec D6)', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P6300_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form VSSL_MFSTS', FORM_INIT, None, 'block VSSL_MFSTS fetch', None, R_MFST),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS6300.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_L_SDP_PORT_NAME => :P6300_L_SDP_PORT_NAME, '
     'P_L_SHP_VSSL_ARBC_NAME => :P6300_L_SHP_VSSL_ARBC_NAME, P_L_SHP_NTLY_CTRY_CD => :P6300_L_SHP_NTLY_CTRY_CD, '
     'P_L_CTRY_CRTY_ARBC_NAME => :P6300_L_CTRY_CRTY_ARBC_NAME, P_L_SHAG_AGNT_ARBC_NAME => :P6300_L_SHAG_AGNT_ARBC_NAME);',
     ':P6300_ROW_ID IS NOT NULL', 'VSSL_MFSTS.POST-QUERY (port, ship, nationality and agent names)', None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS6300.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P6300_PORT_CD, '
     'P_L_SDP_PORT_NAME => :P6300_L_SDP_PORT_NAME);',
     ':P6300_ROW_ID IS NULL', 'VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE (port of the user)', None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS',
     ':P6300_ADJ_FUNS := SPSS6300.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, P_CLASS_CD => :P_CLASS_CD);',
     None, 'PU ADJ_FUNS (allow-list of the side menu)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P6300_MODULE_ID, P_HERO_TITLE => :P6300_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 2, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS6300.PRE_QUERY(P_PORT_CD => :P6300_PORT_CD, P_MFST_TYPE => :P6300_MFST_TYPE, '
     'P_MFST_NBR => :P6300_MFST_NBR, P_MFST_DT => :P6300_MFST_DT);',
     EXECUTE_QUERY, 'VSSL_MFSTS.PRE-QUERY / MFST_NBR.KEY-NEXT-ITEM (EXECUTE_QUERY of the chosen manifest)', None, None),
    ('AFTER_SUBMIT', 20, 'EXECUTE-FUNCTION',
     'SPSS6300.EXEC_FUNS(FUNCTION_CODE => :P6300_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, P_CLASS_CD => :P_CLASS_CD, '
     'P_MESSAGE => :P6300_FUNCTION_MESSAGE);',
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (RVIW_CRNT_MFST, RVIW_ALL_BLS) / ADJUST_*_MFST.WHEN-BUTTON-PRESSED',
     '&P6300_FUNCTION_MESSAGE.', None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P6300_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

VALIDATIONS = [   # name, item, code, condition, source
    required('PORT_CD', 'رمز الجمرك', EXECUTE_QUERY, 'VSSL_MFSTS.PORT_CD (Required)'),
    ('PORT_CD VALIDATION', 'PORT_CD', 'RETURN SPSS6300.PORT_CD_VALIDATION(P_PORT_CD => :P6300_PORT_CD);', EXECUTE_QUERY,
     'VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (18-200)'),
    required('MFST_NBR', 'رقم المانفيست', EXECUTE_QUERY, 'VSSL_MFSTS.MFST_NBR (query key)'),
    ('MFST_NBR VALIDATION', 'MFST_NBR',
     'RETURN SPSS6300.MFST_NBR_VALIDATION(P_PORT_CD => :P6300_PORT_CD, P_MFST_TYPE => :P6300_MFST_TYPE, '
     'P_MFST_NBR => :P6300_MFST_NBR, P_MFST_DT => :P6300_MFST_DT);',
     EXECUTE_QUERY, 'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (18-570)'),
]

GRID_VALIDATIONS = []

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every manifest while the search text is empty (search page rule).',
    '-- LOV form LOV_VSSL_MFSTS of MFST_NBR.KEY-LISTVAL / MFST_LOV_BUT: P_PORT_CD, P_MFST_TYPE, P_MFST_NBR of',
    '-- PU SHOW_VSSL_MNFST_LOV. No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vm.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               vm.mfst_nbr, vm.mfst_year, FORMS_APX.HIJRI_TEXT(vm.mfst_dt) AS mfst_dt, typ.rv_meaning AS mfst_type,',
    '               shp.vssl_arbc_name, vm.vyg_nbr, FORMS_APX.HIJRI_TEXT(vm.arrvl_dt) AS arrvl_dt, sta.rv_meaning AS mfst_stg',
    '          FROM vssl_mfsts vm, ships shp, cg_ref_codes sta, cg_ref_codes typ',
    '         WHERE vm.port_cd = NVL(:P630001_P_PORT_CD, vm.port_cd)',
    '           AND vm.mfst_type = NVL(:P630001_P_MFST_TYPE, vm.mfst_type)',
    '           AND (:P630001_P_MFST_NBR IS NULL OR vm.mfst_nbr = :P630001_P_MFST_NBR)',
    '           AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd',
    "           AND typ.rv_domain (+) = 'MFST_TYPES' AND typ.rv_low_value (+) = TO_CHAR(vm.mfst_type)",
    "           AND sta.rv_domain (+) = 'MFST_STATUS' AND sta.rv_low_value (+) = TO_CHAR(vm.mfst_stg_cd)) x",
    " WHERE (:P630001_SEARCH IS NULL OR INSTR(UPPER(x.mfst_nbr || '|' || x.mfst_year || '|' || x.mfst_dt || '|' ||",
    "                   x.mfst_type || '|' || x.vssl_arbc_name || '|' || x.vyg_nbr || '|' || x.arrvl_dt || '|' ||",
    "                   x.mfst_stg), UPPER(TRIM(:P630001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [   # LOV_VSSL_MFSTS items in canvas order
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'link'),
    ('MFST_YEAR', 'لسنة', 'NUMBER', 'text'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'),
    ('MFST_TYPE', 'نوع المانفيست', 'VARCHAR2', 'text'),
    ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2', 'text'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2', 'text'),
    ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2', 'text'), ('MFST_STG', 'حالة المانفيست', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR']

SEARCH_PARAMETERS = ('-- SHOW_VSSL_MNFST_LOV: Add_Parameter P_PORT_CD / P_MFST_TYPE / P_MFST_NBR of the manifest\n'
                     ':P630001_P_PORT_CD := :P6300_PORT_CD;\n'
                     ':P630001_P_MFST_TYPE := :P6300_MFST_TYPE;\n'
                     ':P630001_P_MFST_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P6300_MFST_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

# codes of the side menu (PU ADJ_FUNS / EXEC_FUNS; TMPLT functions of SPSS6300 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['RVIW_CRNT_MFST', 'RVIW_ALL_BLS', 'OPEN_UNCLM_FRM']

FUN_ARGS = 'P_PAGE_PK => :P0_PAGE_PK, P_CLASS_CD => :P_CLASS_CD'

CONFIRM_JS = ("if ($v('P6300_CONFIRM_TEXT')) { apex.message.confirm($v('P6300_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("var t = $v('P6300_CALL_TARGET'), u = $v('P6300_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (u) { apex.navigation.redirect(u); }")

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6300_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6300.PORT_CD_VALIDATION(P_PORT_CD => :P6300_PORT_CD)', I('PORT_CD'))],
     'VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (18-200; the name is the Additional Output of the Popup LOV)'),
    ('MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6300_MFST_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS6300.MFST_NBR_VALIDATION(P_PORT_CD => :P6300_PORT_CD, P_MFST_TYPE => :P6300_MFST_TYPE, '
          'P_MFST_NBR => :P6300_MFST_NBR, P_MFST_DT => :P6300_MFST_DT)', I('PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT')),
      dict(action='SUBMIT', request='EXECUTE_QUERY')],
     'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (18-570, EXECUTE_QUERY of the manifest)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P6300_FUNCTION_CODE := '%s';\nSPSS6300.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, "
          "P_CONFIRM_TEXT => :P6300_CONFIRM_TEXT);" % (code, code, FUN_ARGS),
          [], I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS6300.CALL_FUNCTION(FUNCTION_CODE => :P6300_FUNCTION_CODE, %s, APP_ID => :APP_ID, '
          'P_CALL_URL => :P6300_CALL_URL, P_CALL_TARGET => :P6300_CALL_TARGET);' % FUN_ARGS,
          I('FUNCTION_CODE'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a review function (submit) or SPSS6100 (OPEN_UNCLM_FRM)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

def form_region_child(key, name, sid, seq, table, edit_ops, comment):
    """native Form region (as gen_apex_spss6100.form_region_child)"""
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)),
         ('p_query_type', q('TABLE')), ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
         ('p_is_editable', 'true' if edit_ops else 'false'), ('p_edit_operations', q(edit_ops)),
         ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
         ('p_plug_comment', src(comment))]
    return call('create_page_plug', p)

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS6300/f345_spss6300.sql
-- Generated by: Claude Code (scripts/gen_apex_spss6300.py, step 04) from
--               analysis/SPSS6300/SPSS6300_apex_page_spec.md, %s, form SPSS6300 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: fetch-only native Form region on
--               VSSL_MFSTS (key ROWID) + read-only Interactive Grid MFST_BLS (BL counts per status), side-menu
--               functions (custom events, EXECUTE_FUNCTION), one-line calls into package SPSS6300 (version 001),
--               FORMS_APX and LOV_APX (030, unchanged).
-- Contents    : component export INTO application 203530: LOVs %s,
--               pages 6300 (main), 630001 (search = LOV_VSSL_MFSTS).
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

def items(P_, rows, seq, form_region):
    for region, name, col, kind, label, dt, newline, span, x in rows:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        P_.append(page_item(PG, region, seq, it, form_region=form_region))
    return seq

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS6300.fmb (canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS6300.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-file-text-o" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">المانفيست</div><div class="cg-hero-t">&P6300_HERO_TITLE.</div>'
            '<div class="cg-hero-d">عدد بوالص المانفيست لكل حالة ومراجعة حالة البوالص</div></div></div></div>')
    nid('6300:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('6300:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VSSL_MFSTS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS6300.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_MFST, 'المانفيست', 'VSSL_MFSTS', 10, 'VSSL_MFSTS', None,
                        'SPSS6300.VSSL_MFSTS (master, single record, base table VSSL_MFSTS, query only here - spec D1; '
                        'key mode ROWID) / spec 3'))
    P_.extend(list_grid(PG, BLS_GRID, None, None))
    nid('6300:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('6300:branch:STAY')), ('p_branch_name', q('SPSS6300 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:6300:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the manifest after EXECUTE_QUERY / a function (P0_PAGE_PK kept) / spec 12'))]))
    items(P_, MANIFEST_ITEMS, 0, True)
    seq = 1000
    for region, name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(col == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS, 1):
        A(computation(PG, n, PI + item, expr, s))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for n, (name, item, code, cond_, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond_, s))
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '6300:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS6300 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS6300 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('CALL_FUNCTION: APEX_PAGE.GET_URL of page 6100 + application items P_MFST_* (as SPSS2110 -> SPSS2120)')
    return block('application/pages/page_06300', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS6300 MFST_NBR.KEY-LISTVAL / MFST_LOV_BUT / PU SHOW_VSSL_MNFST_LOV -> LOV form '
                               'LOV_VSSL_MFSTS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة المنافيستات')),
        ('p_region_name', q('VSSL_MFSTS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_VSSL_MFSTS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='VSSL_MFSTS_SEARCH', title='المنافيستات', seq=20, uid='630001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P630001_SEARCH'] + ['P630001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_VSSL_MFSTS.VSSL_MFSTS (manifests of NVL(P_PORT_CD, PORT_CD) / NVL(P_MFST_TYPE, MFST_TYPE), optional '
                 'manifest number); one search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:6300:&SESSION.::&DEBUG.:6300:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P630001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_VSSL_MFSTS query criteria (QBE of MFST_NBR, MFST_DT, ship, voyage ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P630001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_VSSL_MFSTS :PARAMETER.%s (Add_Parameter of SPSS6300 '
                                                    'SHOW_VSSL_MNFST_LOV; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS6300 MFST_NBR.KEY-LISTVAL / SHOW_VSSL_MNFST_LOV (Add_Parameter of the request; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_VSSL_MFSTS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS6300 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_VSSL_MFSTS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P630001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_VSSL_MFSTS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P630001_SEARCH'))], refresh],
             'LOV_VSSL_MFSTS new search criteria / spec 3')]:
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
    print('uncertain parameters (import_notes.md):')
    for u in sorted(UNCERTAIN):
        print('  -', u)
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS6300', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS6300', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
