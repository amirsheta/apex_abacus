# -*- coding: utf-8 -*-
"""
gen_apex_spss6400.py - step 04: APEX 21.2 component export of SPSS6400 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS6400 (BL statuses of a transfer voyage): the voyage letter SHPMTS_TRNFR_LETRS (query only here, SRCE_PORT_CD / VYG_NBR / VYG_DT), the control block MFST_BLS (count of the BLs of the voyage per status, PU DISP_STATUS);
no side-menu function (EXEC_FUNS is NULL). Layout: page 6400 = hero + fetch-only Form region SHPMTS_TRNFR_LETRS + read-only Interactive Grid
MFST_BLS (one detail block: a plain region). Search page 640001 = LOV form LOV_SEA_TRNFR_VYGS (page 0 SEARCH); VYG_NBR also
keeps the Popup LOV. Cloned from scripts/gen_apex_spss6300.py (shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS6400/SPSS6400_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS6400/f345_spss6400.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS6400/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss6400.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-08', '20261208000000'
FORM = 'SPSS6400'
PG, PG_SEARCH = 6400, 640001
PI = 'P6400_'
SHARED_BASE = 86400                # SPSS forms: 8 + form number
TITLE = 'مراجعة حالة بوالص رحلات النقل'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS6400_TRANSFER_VOYAGES', lov_apx.call('LOV_SEA_TRANSFER_VOYAGES', P_SOURCE_PORT_ITEM='P6400_SRCE_PORT_CD',
                                               P_DEST_PORT_ITEM='P6400_DEST_PORT_CD'),
     [('D', 'رقم الرحلة', 'NUMBER'), ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2'), ('TRNF_LETR_NBR', 'رقم خطاب التحويل', 'VARCHAR2'),
      ('TRNF_LETR_DT', 'تاريخ الخطاب', 'VARCHAR2'), ('VYG_ARVL_DT', 'تاريخ الوصول', 'VARCHAR2'),
      ('VYG_UNLD_DT', 'تاريخ انتهاء التفريغ', 'VARCHAR2'), ('PORT_NAME', 'جمرك الوصول', 'VARCHAR2')],
     'SHPMTS_TRNFR_LETRS.VYG_NBR.KEY-LISTVAL / LOV_BUT -> PU CALL_TRNFR_VYGS_LOV (LOV form LOV_SEA_TRNFR_VYGS: P_VYG_NBR, '
     'P_SRC_PORT, P_DEST_PORT; :GLOBAL.VYG_NBR / VYG_DT; bound to P6400_SRCE_PORT_CD / P6400_DEST_PORT_CD)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_TRNFR_VYG_STATUS']

MESSAGES = []  # query only: no DML, no constraint of the ON-ERROR can fail

# ----------------------------------------------------------------------------- page 6400
R_LTR, R_BLS = '6400:plug:SHPMTS_TRNFR_LETRS', '6400:plug:MFST_BLS'

HIJRI = '&P6400_HIJRI_DATE_FORMAT.'
RO_DEST = ':P0_PAGE_PK IS NOT NULL OR NVL(:P_CURR_PORT_CD, 99) <> 99'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
MANIFEST_ITEMS = [
    (R_LTR, 'SRCE_PORT_CD', 'SRCE_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك الاصدار', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P6400_L_SDP_PORT_NAME',
          read_only=RECORD,
          src='SHPMTS_TRNFR_LETRS.SRCE_PORT_CD (KEY-LISTVAL / SRCE_PORT_LOV PORTS_LOV = Popup LOV; WHEN-VALIDATE-ITEM '
              'PORT_STATUS 1 + CGFK TV_SDP_FK)')),
    (R_LTR, 'L_SDP_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم جمرك الاصدار', None, False, 3,
     dict(src='SHPMTS_TRNFR_LETRS.L_SDP_PORT_NAME (non-database; CGFK TV_SDP_FK = Additional Output of SRCE_PORT_CD)')),
    (R_LTR, 'DEST_PORT_CD', 'DEST_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك وصول', 'NUMBER', False, 2,
     dict(maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P6400_L_SDP_PORT_NAME2', read_only=RO_DEST,
          src='SHPMTS_TRNFR_LETRS.DEST_PORT_CD (WHEN-NEW-RECORD-INSTANCE: P_CURR_PORT_CD, entrable only for NULL / 99; '
              'filter of VYG_NBR and of the voyage list)')),
    (R_LTR, 'L_SDP_PORT_NAME2', None, 'NATIVE_DISPLAY_ONLY', 'اسم جمرك الوصول', None, False, 3,
     dict(src='SHPMTS_TRNFR_LETRS.L_SDP_PORT_NAME2 (non-database; CGFK TV_SDP_GO_TO_FK = Additional Output of DEST_PORT_CD)')),
    (R_LTR, 'VYG_STA_CD', 'VYG_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة الرحلة', 'NUMBER', False, 2,
     dict(default='1', lov='LOV_TRNFR_VYG_STATUS', src='SHPMTS_TRNFR_LETRS.VYG_STA_CD (list item CG_REF_CODES TRNFR_VYG_STATUS; query only here)')),
    (R_LTR, 'VYG_NBR', 'VYG_NBR', 'NATIVE_POPUP_LOV', 'رقم الرحلة', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=11, lov='SPSS6400_TRANSFER_VOYAGES', cascade='P6400_SRCE_PORT_CD,P6400_DEST_PORT_CD',
          outputs='VYG_DT:P6400_VYG_DT', read_only=RECORD,
          src='SHPMTS_TRNFR_LETRS.VYG_NBR (KEY-LISTVAL / LOV_BUT LOV form LOV_SEA_TRNFR_VYGS = Popup LOV, the number repeats '
              'by date: no manual entry; WHEN-VALIDATE-ITEM 18-158 + EXECUTE_QUERY)')),
    (R_LTR, 'VYG_DT', 'VYG_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الرحلة', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='SHPMTS_TRNFR_LETRS.VYG_DT (Hijri; :GLOBAL.VYG_DT of the LOV form = Additional Output)')),
    (R_LTR, 'TRNF_LETR_NBR', 'TRNF_LETR_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم خطاب', 'NUMBER', False, 2,
     dict(src='SHPMTS_TRNFR_LETRS.TRNF_LETR_NBR (query only here)')),
    (R_LTR, 'LETR_SUB_NBR', 'LETR_SUB_NBR', 'NATIVE_DISPLAY_ONLY', '/', 'NUMBER', False, 1,
     dict(src='SHPMTS_TRNFR_LETRS.LETR_SUB_NBR (query only here)')),
    (R_LTR, 'TRNF_LETR_DT', 'TRNF_LETR_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ خطاب', 'DATE', False, 3,
     dict(mask=HIJRI, src='SHPMTS_TRNFR_LETRS.TRNF_LETR_DT (Hijri, query only)')),
    (R_LTR, 'VYG_ARVL_DT', 'VYG_ARVL_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الوصول', 'DATE', True, 3,
     dict(mask=HIJRI, src='SHPMTS_TRNFR_LETRS.VYG_ARVL_DT (Hijri, query only)')),
    (R_LTR, 'VYG_UNLD_DT', 'VYG_UNLD_DT', 'NATIVE_DISPLAY_ONLY', 'انتهاء التفريغ', 'DATE', False, 3,
     dict(mask=HIJRI, src='SHPMTS_TRNFR_LETRS.VYG_UNLD_DT (Hijri, query only)')),
    (R_LTR, 'VYG_RMRKS', 'VYG_RMRKS', 'NATIVE_DISPLAY_ONLY', 'ملاحظات', 'VARCHAR2', False, 6,
     dict(src='SHPMTS_TRNFR_LETRS.VYG_RMRKS (query only here)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_LTR, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'SHPMTS_TRNFR_LETRS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_LTR, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_LTR, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_LTR, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]

PERSISTENT_HIDDEN = set()

# control block MFST_BLS = PU DISP_STATUS (8 records of STATUS / BLS_COUNT); the '====' separator row is not kept
_STATUSES = [
    (1, 'بوالص مفتحـــــات', 'IN (0, 21)'), (2, 'بوالص مرتبطه باذن تسليم', '= 24'),
    (3, 'بوالص مرتبطه ببيان ومفسوحة', '= 25'), (4, 'بوالص محوله الى محجوزات', '= 9'),
    (5, 'بوالص محوله الى متروكات', '= 22'), (6, 'بوالص محولة الى متروكات و تم تسديدها', '= 23'),
    (7, 'إجمالي عدد بوالص الرحلة ', None)]
BLS_SQL = '\n'.join(
    ['-- control block MFST_BLS filled by PU DISP_STATUS (SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE of a queried',
     '-- voyage): the distinct BLs of the voyage (SHPMTS_TRNFR_MFSTS -> SHPMTS_TRNFR_ITEMS -> VSSL_BLS) per BL_STA_CD',
     '-- group, the last row = all BLs. STATUS_SEQ keeps the record order of the Forms block (column sorting).',
     'WITH voyage_bls AS (',
     '  SELECT DISTINCT vb.port_cd, vb.mfst_type, vb.mfst_nbr, vb.mfst_dt, vb.bl_seq, vb.bl_sta_cd',
     '    FROM shpmts_trnfr_letrs stl, shpmts_trnfr_mfsts stm, shpmts_trnfr_items sti, vssl_bls vb',
     '   WHERE stl.ROWID = CHARTOROWID(:P0_PAGE_PK)',
     '     AND stm.srce_port_cd = stl.srce_port_cd AND stm.vyg_nbr = stl.vyg_nbr AND stm.vyg_dt = stl.vyg_dt',
     '     AND sti.srce_port_cd = stm.srce_port_cd AND sti.vyg_mfst_nbr = stm.vyg_mfst_nbr',
     '     AND sti.vyg_mfst_dt = stm.vyg_mfst_dt',
     '     AND vb.port_cd = sti.srce_port_cd AND vb.mfst_type = sti.mfst_type AND vb.mfst_nbr = sti.vssl_mfst_nbr',
     '     AND vb.mfst_dt = sti.vssl_mfst_dt AND vb.bl_seq = sti.bl_seq)',
     'SELECT s.status_seq, s.status,',
     '       (SELECT COUNT(*) FROM voyage_bls b',
     '         WHERE s.status_seq = 7',
     ] + ['            OR (s.status_seq = %d AND b.bl_sta_cd %s)' % (n, c) for n, _, c in _STATUSES if c] + [
     '       ) AS bls_count',
     '  FROM (' + '\n        UNION ALL '.join("SELECT %d status_seq, '%s' status FROM dual" % (n, t) for n, t, _ in _STATUSES)
     + ') s',
     ' WHERE :P0_PAGE_PK IS NOT NULL',
     ' ORDER BY s.status_seq'])

BLS_COLUMNS = [('STATUS_SEQ', 'م', 'NUMBER', 'text'), ('STATUS', 'الحالة', 'VARCHAR2', 'text'),
               ('BLS_COUNT', 'عدد البوالص', 'NUMBER', 'text')]

BLS_GRID = dict(key=R_BLS, block='MFST_BLS', title='حالة بوالص الرحلة', seq=20, uid='640000000210',
                empty='لا توجد بوالص', sql=BLS_SQL, items='P0_PAGE_PK', cols=BLS_COLUMNS, display=RECORD,
                src='SPSS6400.MFST_BLS (control block, 8 rows, PU DISP_STATUS: STATUS / BLS_COUNT; read-only grid)')

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

EXECUTE_QUERY = ":REQUEST = 'EXECUTE_QUERY'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS6400.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of SHPMTS_TRNFR_LETRS)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P6400_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P6400_MODULE_ID, FORM_NAME => 'SPSS6400');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P6400_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form SHPMTS_TRNFR_LETRS', FORM_INIT, None, 'block SHPMTS_TRNFR_LETRS fetch', None, R_LTR),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS6400.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_L_SDP_PORT_NAME => :P6400_L_SDP_PORT_NAME, '
     'P_L_SDP_PORT_NAME2 => :P6400_L_SDP_PORT_NAME2);',
     ':P6400_ROW_ID IS NOT NULL', 'SHPMTS_TRNFR_LETRS.POST-QUERY (source and destination port names)', None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS6400.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_DEST_PORT_CD => :P6400_DEST_PORT_CD, '
     'P_L_SDP_PORT_NAME2 => :P6400_L_SDP_PORT_NAME2);',
     ':P6400_ROW_ID IS NULL', 'SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE (destination port of the user)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P6400_MODULE_ID, P_HERO_TITLE => :P6400_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 2, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS6400.PRE_QUERY(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD, P_VYG_NBR => :P6400_VYG_NBR, '
     'P_VYG_DT => :P6400_VYG_DT, P_DEST_PORT_CD => :P6400_DEST_PORT_CD);',
     EXECUTE_QUERY, 'VYG_NBR.WHEN-VALIDATE-ITEM / VYG_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY of the chosen voyage)', None, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P6400_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

VALIDATIONS = [   # name, item, code, condition, source
    required('SRCE_PORT_CD', 'جمرك الاصدار', EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD (query key)'),
    ('SRCE_PORT_CD VALIDATION', 'SRCE_PORT_CD', 'RETURN SPSS6400.SRCE_PORT_CD_VALIDATION(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD);',
     EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM'),
    ('DEST_PORT_CD VALIDATION', 'DEST_PORT_CD', 'RETURN SPSS6400.DEST_PORT_CD_VALIDATION(P_DEST_PORT_CD => :P6400_DEST_PORT_CD);',
     EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.ON-ERROR TV_SDP_GO_TO_FK'),
    required('VYG_NBR', 'رقم الرحلة', EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.VYG_NBR (query key)'),
    ('VYG_NBR VALIDATION', 'VYG_NBR',
     'RETURN SPSS6400.VYG_NBR_VALIDATION(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD, P_VYG_NBR => :P6400_VYG_NBR, '
     'P_DEST_PORT_CD => :P6400_DEST_PORT_CD);',
     EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM (18-158)'),
]

GRID_VALIDATIONS = []

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every letter while the search text is empty (search page rule).',
    '-- LOV form LOV_SEA_TRNFR_VYGS of VYG_NBR.KEY-LISTVAL / LOV_BUT: P_VYG_NBR, P_SRC_PORT, P_DEST_PORT of',
    '-- PU CALL_TRNFR_VYGS_LOV. No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(stl.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               stl.vyg_nbr, FORMS_APX.HIJRI_TEXT(stl.vyg_dt) AS vyg_dt, stl.trnf_letr_nbr, stl.letr_sub_nbr,',
    '               FORMS_APX.HIJRI_TEXT(stl.trnf_letr_dt) AS trnf_letr_dt, FORMS_APX.HIJRI_TEXT(stl.vyg_arvl_dt) AS vyg_arvl_dt,',
    '               FORMS_APX.HIJRI_TEXT(stl.vyg_unld_dt) AS vyg_unld_dt, sdp.port_name AS l_sdp_port_name',
    '          FROM shpmts_trnfr_letrs stl, sd_ports sdp',
    '         WHERE stl.srce_port_cd = NVL(:P640001_P_SRC_PORT, stl.srce_port_cd)',
    '           AND stl.dest_port_cd = NVL(:P640001_P_DEST_PORT, stl.dest_port_cd)',
    '           AND (:P640001_P_VYG_NBR IS NULL OR stl.vyg_nbr = :P640001_P_VYG_NBR)',
    '           AND sdp.port_cd (+) = stl.dest_port_cd) x',
    " WHERE (:P640001_SEARCH IS NULL OR INSTR(UPPER(x.vyg_nbr || '|' || x.vyg_dt || '|' || x.trnf_letr_nbr || '|' ||",
    "                   x.letr_sub_nbr || '|' || x.trnf_letr_dt || '|' || x.vyg_arvl_dt || '|' || x.vyg_unld_dt || '|' ||",
    "                   x.l_sdp_port_name), UPPER(TRIM(:P640001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [   # LOV_SEA_TRNFR_VYGS items in canvas order
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_NBR', 'رقم الرحلة', 'NUMBER', 'link'),
    ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2', 'text'), ('TRNF_LETR_NBR', 'رقم خطاب التحويل', 'NUMBER', 'text'),
    ('LETR_SUB_NBR', '/', 'NUMBER', 'text'), ('TRNF_LETR_DT', 'تاريخ الخطاب', 'VARCHAR2', 'text'),
    ('VYG_ARVL_DT', 'تاريخ الوصول', 'VARCHAR2', 'text'), ('VYG_UNLD_DT', 'تاريخ انتهاء التفريغ', 'VARCHAR2', 'text'),
    ('L_SDP_PORT_NAME', 'جمرك الوصول', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_SRC_PORT', 'P_DEST_PORT', 'P_VYG_NBR']

SEARCH_PARAMETERS = ('-- CALL_TRNFR_VYGS_LOV: Add_Parameter P_VYG_NBR / P_SRC_PORT / P_DEST_PORT of the letter\n'
                     ':P640001_P_SRC_PORT := :P6400_SRCE_PORT_CD;\n'
                     ':P640001_P_DEST_PORT := :P6400_DEST_PORT_CD;\n'
                     ':P640001_P_VYG_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P6400_VYG_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = []   # PU EXEC_FUNS / ADJ_FUNS are NULL: no side-menu function (spec D3)

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('SRCE_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6400_SRCE_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6400.SRCE_PORT_CD_VALIDATION(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD)', I('SRCE_PORT_CD'))],
     'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM (the name is the Additional Output of the Popup LOV)'),
    ('DEST_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6400_DEST_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6400.DEST_PORT_CD_VALIDATION(P_DEST_PORT_CD => :P6400_DEST_PORT_CD)', I('DEST_PORT_CD'))],
     'SHPMTS_TRNFR_LETRS.ON-ERROR TV_SDP_GO_TO_FK (the name is the Additional Output of the Popup LOV)'),
    ('VYG_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6400_VYG_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS6400.VYG_NBR_VALIDATION(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD, P_VYG_NBR => :P6400_VYG_NBR, '
          'P_DEST_PORT_CD => :P6400_DEST_PORT_CD)', I('SRCE_PORT_CD', 'VYG_NBR', 'DEST_PORT_CD')),
      dict(action='SUBMIT', request='EXECUTE_QUERY')],
     'SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM (18-158) / KEY-LISTVAL + VYG_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY)'),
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
-- File        : apex/SPSS6400/f345_spss6400.sql
-- Generated by: Claude Code (scripts/gen_apex_spss6400.py, step 04) from
--               analysis/SPSS6400/SPSS6400_apex_page_spec.md, %s, form SPSS6400 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: fetch-only native Form region on
--               SHPMTS_TRNFR_LETRS (key ROWID) + read-only Interactive Grid MFST_BLS (BL counts per status),
--               one-line calls into package SPSS6400 (version 001),
--               FORMS_APX and LOV_APX (030, unchanged).
-- Contents    : component export INTO application 203530: LOVs %s,
--               pages 6400 (main), 640001 (search = LOV_SEA_TRNFR_VYGS).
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
        ('p_page_comment', src('SPSS6400.fmb (canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS6400.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-file-text-o" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">رحلات النقل</div><div class="cg-hero-t">&P6400_HERO_TITLE.</div>'
            '<div class="cg-hero-d">عدد بوالص رحلة النقل لكل حالة</div></div></div></div>')
    nid('6400:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('6400:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('SHPMTS_TRNFR_LETRS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS6400.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_LTR, 'رحلة النقل', 'SHPMTS_TRNFR_LETRS', 10, 'SHPMTS_TRNFR_LETRS', None,
                        'SPSS6400.SHPMTS_TRNFR_LETRS (master, single record, base table SHPMTS_TRNFR_LETRS, query only here - spec D1; '
                        'key mode ROWID) / spec 3'))
    P_.extend(list_grid(PG, BLS_GRID, None, None))
    nid('6400:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('6400:branch:STAY')), ('p_branch_name', q('SPSS6400 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:6400:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the voyage after EXECUTE_QUERY (P0_PAGE_PK kept) / spec 12'))]))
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
        key = '6400:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS6400 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS6400 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_06400', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS6400 VYG_NBR.KEY-LISTVAL / LOV_BUT / PU CALL_TRNFR_VYGS_LOV -> LOV form '
                               'LOV_SEA_TRNFR_VYGS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة رحلات نقل البضائع بين الجمارك البحرية و الميناء الجاف')),
        ('p_region_name', q('SHPMTS_TRNFR_LETRS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_SEA_TRNFR_VYGS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='SHPMTS_TRNFR_LETRS_SEARCH', title='رحلات النقل', seq=20, uid='640001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P640001_SEARCH'] + ['P640001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_SEA_TRNFR_VYGS.SHPMTS_TRNFR_LETRS (letters of NVL(P_SRC_PORT, SRCE_PORT_CD) / NVL(P_DEST_PORT, DEST_PORT_CD), optional '
                 'voyage number); one search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:6400:&SESSION.::&DEBUG.:6400:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P640001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_SEA_TRNFR_VYGS query criteria (QBE of VYG_NBR, VYG_DT, letter, dates ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P640001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_SEA_TRNFR_VYGS :PARAMETER.%s (Add_Parameter of SPSS6400 '
                                                    'CALL_TRNFR_VYGS_LOV; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS6400 VYG_NBR.KEY-LISTVAL / CALL_TRNFR_VYGS_LOV (Add_Parameter of the request; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_SEA_TRNFR_VYGS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS6400 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_SEA_TRNFR_VYGS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P640001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_SEA_TRNFR_VYGS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P640001_SEARCH'))], refresh],
             'LOV_SEA_TRNFR_VYGS new search criteria / spec 3')]:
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS6400', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS6400', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
