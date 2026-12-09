# -*- coding: utf-8 -*-
"""
gen_apex_spss8200.py - step 04: APEX 21.2 component export of SPSS8200 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS8200 (transfer voyage manifests, module 2264): the voyage letter SHPMTS_TRNFR_LETRS (query only, SRCE_PORT_CD /
VYG_NBR / VYG_DT) and its transfer manifests SHPMTS_TRNFR_MFSTS (insert / update / delete, each on an import vessel manifest);
no side-menu function (EXEC_FUNS is NULL). Layout: page 8200 = hero + fetch-only Form region SHPMTS_TRNFR_LETRS + editable
Interactive Grid SHPMTS_TRNFR_MFSTS (one detail block: a plain region; rows saved by SPSS8200.MFSTS_SAVE_ROW). Search page
820001 = LOV form LOV_SEA_TRNFR_VYGS (page 0 SEARCH); VYG_NBR also keeps the Popup LOV.
Cloned from scripts/gen_apex_spss6400.py (header) + the editable grid of scripts/gen_apex_spss6510.py (gen_common).

Design: analysis/SPSS8200/SPSS8200_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS8200/f345_spss8200.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS8200/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss8200.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS8200'
PG, PG_SEARCH = 8200, 820001
PI = 'P8200_'
SHARED_BASE = 88200                # SPSS forms: 8 + form number
TITLE = 'مانفيستات رحلة نقل البضائع'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

MFST_LIST = [('D', 'مانفيست الباخرة', 'NUMBER'), ('MFST_DT', 'تاريخه', 'VARCHAR2'), ('SHIP_CD', 'الباخرة', 'NUMBER'),
             ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رحلة الباخرة', 'VARCHAR2'),
             ('SHPG_AGNT_NBR', 'الوكيل الملاحي', 'NUMBER'), ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2'),
             ('ARRVL_DT', 'تاريخ وصولها', 'VARCHAR2'), ('UNLD_DT', 'تاريخ انتهاء تفريغها', 'VARCHAR2')]

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS8200_TRANSFER_VOYAGES', lov_apx.call('LOV_SEA_TRANSFER_VOYAGES', P_SOURCE_PORT_ITEM='P8200_SRCE_PORT_CD',
                                               P_DEST_PORT_ITEM='P8200_P_DEST_PORT'),
     [('D', 'رقم الرحلة', 'NUMBER'), ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2'), ('TRNF_LETR_NBR', 'رقم خطاب التحويل', 'VARCHAR2'),
      ('TRNF_LETR_DT', 'تاريخ الخطاب', 'VARCHAR2'), ('VYG_ARVL_DT', 'تاريخ الوصول', 'VARCHAR2'),
      ('VYG_UNLD_DT', 'تاريخ انتهاء التفريغ', 'VARCHAR2'), ('PORT_NAME', 'جمرك الوصول', 'VARCHAR2')],
     'SHPMTS_TRNFR_LETRS.VYG_NBR.KEY-LISTVAL / VYGS_LOV_BUT -> PU CALL_TRNFR_VYGS_LOV (LOV form LOV_SEA_TRNFR_VYGS: P_VYG_NBR, '
     'P_SRC_PORT, no P_DEST_PORT = every destination; :GLOBAL.VYG_NBR / VYG_DT; bound to P8200_SRCE_PORT_CD)'),
    ('LOV_TRANSFER_VSSL_MFSTS', lov_apx.call('LOV_TRANSFER_VSSL_MFSTS', P_PORT_ITEM='P8200_SRCE_PORT_CD'), MFST_LIST,
     'SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.KEY-LISTVAL / VSSL_MFST_LOV_BUT -> PU CALL_VSSL_MFSTS_LOV (LOV form LOV_VSSL_MFSTS: '
     'P_PORT_CD = voyage source port, P_MFST_TYPE 1; :GLOBAL.MFST_NBR / MFST_DT + DISP_MFST_DATA = Additional Outputs)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_TRNFR_VYG_STATUS']

# ON-ERROR texts of SHPMTS_TRNFR_MFSTS: TVM_VM_FK / TVM_STL_FK / TVM_SDP_FK / SDO_TM_FK / STI_TVM_FK_02292 are the Text
# Messages of SPSS2210 (same table, same texts); only IVM_PK (CGTE$CHECK_CONSTRAINT_VIO, MSGGETTEXT 6) is new.
MESSAGES = [
    ('IVM_PK', cic_amsg.msg_get_text(6, 'Row exists already with same <p1>', 'تاريخه,جمرك الباخرة,مانفيست النقل'),
     'SPSS8200 CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6)'),
]

# ----------------------------------------------------------------------------- page 8200
R_LTR, R_MF = '8200:plug:SHPMTS_TRNFR_LETRS', '8200:plug:SHPMTS_TRNFR_MFSTS'

HIJRI = '&P8200_HIJRI_DATE_FORMAT.'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
LETTER_ITEMS = [
    (R_LTR, 'SRCE_PORT_CD', 'SRCE_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك الاصدار', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P8200_VYG_PORT_NAME',
          read_only=RECORD,
          src='SHPMTS_TRNFR_LETRS.SRCE_PORT_CD (KEY-LISTVAL DISP_SD_PORTS_LOV PORTS_LOV = Popup LOV; WHEN-VALIDATE-ITEM name)')),
    (R_LTR, 'VYG_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم جمرك الاصدار', None, False, 3,
     dict(src='SHPMTS_TRNFR_LETRS.VYG_PORT_NAME (non-database; WHEN-VALIDATE-ITEM / POST-QUERY = Additional Output)')),
    (R_LTR, 'VYG_NBR', 'VYG_NBR', 'NATIVE_POPUP_LOV', 'رقم الرحلة', 'NUMBER', False, 2,
     dict(req_label=True, maxlen=11, lov='SPSS8200_TRANSFER_VOYAGES', cascade='P8200_SRCE_PORT_CD',
          outputs='VYG_DT:P8200_VYG_DT', read_only=RECORD,
          src='SHPMTS_TRNFR_LETRS.VYG_NBR (KEY-LISTVAL / VYGS_LOV_BUT LOV form LOV_SEA_TRNFR_VYGS = Popup LOV, the number '
              'repeats by date: no manual entry; WHEN-VALIDATE-ITEM 18-44 + EXECUTE_QUERY)')),
    (R_LTR, 'VYG_DT', 'VYG_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الرحلة', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='SHPMTS_TRNFR_LETRS.VYG_DT (Hijri; :GLOBAL.VYG_DT of the LOV form = Additional Output)')),
    (R_LTR, 'VYG_STA_CD', 'VYG_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة الرحلة', 'NUMBER', False, 3,
     dict(lov='LOV_TRNFR_VYG_STATUS', src='SHPMTS_TRNFR_LETRS.VYG_STA_CD (list item CG_REF_CODES TRNFR_VYG_STATUS; query only)')),
    (R_LTR, 'DEST_PORT_CD', 'DEST_PORT_CD', 'NATIVE_DISPLAY_ONLY', 'متجهة الى', 'NUMBER', True, 2,
     dict(src='SHPMTS_TRNFR_LETRS.DEST_PORT_CD (query only; KEY-LISTVAL PORTS_LOV not needed)')),
    (R_LTR, 'DEST_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم جمرك الوصول', None, False, 3,
     dict(src='SHPMTS_TRNFR_LETRS.DEST_PORT_NAME (non-database; POST-QUERY DISP_DEST_PORT_NM)')),
    (R_LTR, 'TRNF_LETR_NBR', 'TRNF_LETR_NBR', 'NATIVE_DISPLAY_ONLY', 'الخطاب', 'NUMBER', False, 2,
     dict(src='SHPMTS_TRNFR_LETRS.TRNF_LETR_NBR (query only)')),
    (R_LTR, 'LETR_SUB_NBR', 'LETR_SUB_NBR', 'NATIVE_DISPLAY_ONLY', '/', 'NUMBER', False, 1,
     dict(src='SHPMTS_TRNFR_LETRS.LETR_SUB_NBR (query only)')),
    (R_LTR, 'TRNF_LETR_DT', 'TRNF_LETR_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخه', 'DATE', False, 2,
     dict(mask=HIJRI, src='SHPMTS_TRNFR_LETRS.TRNF_LETR_DT (Hijri, query only)')),
    (R_LTR, 'VYG_ARVL_DT', 'VYG_ARVL_DT', 'NATIVE_DISPLAY_ONLY', 'الوصول', 'DATE', True, 3,
     dict(mask=HIJRI, src='SHPMTS_TRNFR_LETRS.VYG_ARVL_DT (Hijri, query only)')),
    (R_LTR, 'VYG_UNLD_DT', 'VYG_UNLD_DT', 'NATIVE_DISPLAY_ONLY', 'انتهاء التفريغ', 'DATE', False, 3,
     dict(mask=HIJRI, src='SHPMTS_TRNFR_LETRS.VYG_UNLD_DT (Hijri, query only)')),
    (R_LTR, 'VYG_RMRKS', 'VYG_RMRKS', 'NATIVE_DISPLAY_ONLY', 'ملاحظات', 'VARCHAR2', False, 6,
     dict(src='SHPMTS_TRNFR_LETRS.VYG_RMRKS (query only)')),
]
MANIFEST_ITEMS = LETTER_ITEMS

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_LTR, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'SHPMTS_TRNFR_LETRS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_LTR, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_LTR, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_LTR, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
    (R_LTR, 'P_DEST_PORT', None, None, 'Y', None, 'LOV_SEA_TRNFR_VYGS :PARAMETER.P_DEST_PORT (not passed by CALL_TRNFR_VYGS_LOV: '
                                                 'always empty = every destination)'),
]

PERSISTENT_HIDDEN = set()

S_ = 'Source: SPSS8200.SHPMTS_TRNFR_MFSTS.'

MF_SQL = '\n'.join([
    '-- block SHPMTS_TRNFR_MFSTS of the queried voyage (Designer join SRCE_PORT_CD / VYG_NBR / VYG_DT) with the POST-QUERY',
    '-- data of the vessel manifest (CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV). Block ORDER BY VYG_MFST_NBR = grid column sorting.',
    'SELECT ROWIDTOCHAR(stm.ROWID) AS row_id, stm.vyg_mfst_nbr, FORMS_APX.HIJRI_TEXT(stm.vyg_mfst_dt) AS vyg_mfst_dt,',
    '       stm.vssl_mfst_nbr, FORMS_APX.HIJRI_TEXT(stm.vssl_mfst_dt) AS vssl_mfst_dt, vm.ship_cd AS vm_ship_cd,',
    '       shp.vssl_arbc_name, vm.shpg_agnt_nbr AS vm_shpg_agnt_nbr, shag.agnt_arbc_name, vm.vyg_nbr AS vm_vyg_nbr,',
    '       FORMS_APX.HIJRI_TEXT(vm.arrvl_dt) AS vm_arrvl_dt, FORMS_APX.HIJRI_TEXT(vm.unld_dt) AS vm_unld_dt',
    '  FROM shpmts_trnfr_mfsts stm, shpmts_trnfr_letrs stl, vssl_mfsts vm, ships shp, shpg_agnts shag',
    ' WHERE stl.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND stm.srce_port_cd = stl.srce_port_cd AND stm.vyg_nbr = stl.vyg_nbr AND stm.vyg_dt = stl.vyg_dt',
    '   AND vm.port_cd (+) = stm.srce_port_cd AND vm.mfst_type (+) = stm.vssl_mfst_type',
    '   AND vm.mfst_nbr (+) = stm.vssl_mfst_nbr AND vm.mfst_dt (+) = stm.vssl_mfst_dt',
    '   AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd',
    '   AND shag.shpg_agnt_nbr (+) = vm.shpg_agnt_nbr'])

SAVED_ROW = ':ROW_ID IS NOT NULL'     # Update Allowed = false on VYG_MFST_NBR / VYG_MFST_DT

def out(name, heading, s, dt='VARCHAR2', db=False):
    return dict(name=name, kind='OUTPUT', data_type=dt, heading=heading, query_only=not db, comment=S_ + s)

MF_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (grid key)'),
    dict(name='VYG_MFST_NBR', kind='TEXT', data_type='NUMBER', heading='مانفيست النقل', req=True, maxlen=11,
         read_only=SAVED_ROW, each_row=True,
         comment=S_ + 'VYG_MFST_NBR (Insert / Query Allowed, Update Allowed = false; WHEN-VALIDATE-ITEM empty -> 18-555; '
                      'KEY-LISTVAL query by LOV_SEA_TRNFR_MFSTS = grid search - spec D4)'),
    dict(name='VYG_MFST_DT', kind='TEXT', data_type='VARCHAR2', heading='تاريخه', req=True, maxlen=10,
         read_only=SAVED_ROW, each_row=True,
         comment=S_ + 'VYG_MFST_DT (Required, Hijri text, Update Allowed = false; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE)'),
    dict(name='VSSL_MFST_NBR', kind='POPUP', data_type='NUMBER', heading='مانفيست الباخرة', req=True, maxlen=7,
         lov='LOV_TRANSFER_VSSL_MFSTS',
         outputs='MFST_DT:VSSL_MFST_DT,SHIP_CD:VM_SHIP_CD,VSSL_ARBC_NAME:VSSL_ARBC_NAME,VYG_NBR:VM_VYG_NBR,'
                 'SHPG_AGNT_NBR:VM_SHPG_AGNT_NBR,AGNT_ARBC_NAME:AGNT_ARBC_NAME,ARRVL_DT:VM_ARRVL_DT,UNLD_DT:VM_UNLD_DT',
         comment=S_ + 'VSSL_MFST_NBR (KEY-LISTVAL / VSSL_MFST_LOV_BUT LOV form LOV_VSSL_MFSTS = Popup LOV, the number '
                      'repeats by date: no manual entry; KEY-NEXT-ITEM 18-51; DISP_MFST_DATA = Additional Outputs)'),
    out('VSSL_MFST_DT', 'تاريخه', 'VSSL_MFST_DT (database item, Hijri text; :GLOBAL.MFST_DT = Additional Output)', db=True),
    out('VM_SHIP_CD', 'الباخرة', 'VM_SHIP_CD (non-database; DISP_MFST_DATA / POST-QUERY)', 'NUMBER'),
    out('VSSL_ARBC_NAME', 'اسم الباخرة', 'VSSL_ARBC_NAME (non-database; SHIPS)'),
    out('VM_SHPG_AGNT_NBR', 'الوكيل الملاحي', 'VM_SHPG_AGNT_NBR (non-database; DISP_MFST_DATA / POST-QUERY)', 'NUMBER'),
    out('AGNT_ARBC_NAME', 'اسم الوكيل', 'AGNT_ARBC_NAME (non-database; SHPG_AGNTS)'),
    out('VM_VYG_NBR', 'رحلة الباخرة', 'VM_VYG_NBR (non-database; DISP_MFST_DATA / POST-QUERY)'),
    out('VM_ARRVL_DT', 'تاريخ وصولها', 'VM_ARRVL_DT (non-database Hijri; DISP_MFST_DATA / POST-QUERY)'),
    out('VM_UNLD_DT', 'تاريخ انتهاء تفريغها', 'VM_UNLD_DT (non-database Hijri; DISP_MFST_DATA / POST-QUERY)'),
]

MF_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')"

GRID_VALIDATIONS = (
    _required(R_MF, 'SHPMTS_TRNFR_MFSTS', [('VYG_MFST_DT', 'تاريخ مانفيست النقل'), ('VSSL_MFST_NBR', 'مانفيست الباخرة')], MF_ROW)
    + [(R_MF, 'SHPMTS_TRNFR_MFSTS VYG_MFST_NBR VALIDATION', 'VYG_MFST_NBR',
        'RETURN SPSS8200.VYG_MFST_NBR_VALIDATION(VYG_MFST_NBR => :VYG_MFST_NBR);', MF_ROW,
        'SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM (18-555)'),
       (R_MF, 'SHPMTS_TRNFR_MFSTS VYG_MFST_DT VALIDATION', 'VYG_MFST_DT',
        'RETURN SPSS8200.VYG_MFST_DT_VALIDATION(VYG_MFST_DT => :VYG_MFST_DT);', MF_ROW,
        'SHPMTS_TRNFR_MFSTS.VYG_MFST_DT.WHEN-VALIDATE-ITEM (Hijri date)'),
       (R_MF, 'SHPMTS_TRNFR_MFSTS VSSL_MFST_NBR VALIDATION', 'VSSL_MFST_NBR',
        'RETURN SPSS8200.VSSL_MFST_NBR_VALIDATION(P_SRCE_PORT_CD => :P8200_SRCE_PORT_CD, VSSL_MFST_NBR => :VSSL_MFST_NBR, '
        'VSSL_MFST_DT => :VSSL_MFST_DT);', MF_ROW,
        'SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.KEY-NEXT-ITEM / WHEN-VALIDATE-ITEM (18-51)')])

MF_SAVE = ('SPSS8200.MFSTS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, P_PAGE_PK => :P0_PAGE_PK, '
           'VYG_MFST_NBR => :VYG_MFST_NBR, VYG_MFST_DT => :VYG_MFST_DT, VSSL_MFST_NBR => :VSSL_MFST_NBR, '
           'VSSL_MFST_DT => :VSSL_MFST_DT);')

GRID = dict(key=R_MF, block='SHPMTS_TRNFR_MFSTS', title='مانفيستات رحلة النقل', sql=MF_SQL, cols=MF_COLUMNS,
            ops='i:u:d', uid='820000000210', empty='لا توجد مانفيستات لهذه الرحلة', save=MF_SAVE, seq=20,
            src='SPSS8200.SHPMTS_TRNFR_MFSTS (base table SHPMTS_TRNFR_MFSTS, 1 record shown - grid, detail of '
                'SHPMTS_TRNFR_LETRS, insert / update / delete, ORDER BY VYG_MFST_NBR)')

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

EXECUTE_QUERY = ":REQUEST = 'EXECUTE_QUERY'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS8200.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of SHPMTS_TRNFR_LETRS)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P8200_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8200_MODULE_ID, FORM_NAME => 'SPSS8200');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P8200_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form SHPMTS_TRNFR_LETRS', FORM_INIT, None, 'block SHPMTS_TRNFR_LETRS fetch', None, R_LTR),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS8200.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_VYG_PORT_NAME => :P8200_VYG_PORT_NAME, '
     'P_DEST_PORT_NAME => :P8200_DEST_PORT_NAME);',
     ':P8200_ROW_ID IS NOT NULL', 'SHPMTS_TRNFR_LETRS.POST-QUERY (source and destination port names)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8200_MODULE_ID, P_HERO_TITLE => :P8200_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 2, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS8200.PRE_QUERY(P_SRCE_PORT_CD => :P8200_SRCE_PORT_CD, P_VYG_NBR => :P8200_VYG_NBR, '
     'P_VYG_DT => :P8200_VYG_DT);',
     EXECUTE_QUERY, 'VYG_NBR.WHEN-VALIDATE-ITEM / KEY-LISTVAL + VYG_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY of the voyage)',
     None, None),
    ('AFTER_SUBMIT', 110, 'SHPMTS_TRNFR_MFSTS - Save Interactive Grid Data', 'IG:' + R_MF,
     ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'",
     'block SHPMTS_TRNFR_MFSTS DML (TOOLBAR.SAVE / KEY-F5 COMMIT, KEY-DELREC)', SAVED, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P8200_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

VALIDATIONS = [   # name, item, code, condition, source
    required('SRCE_PORT_CD', 'جمرك الاصدار', EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD (Required, query key)'),
    required('VYG_NBR', 'رقم الرحلة', EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.VYG_NBR (query key)'),
    ('VYG_NBR VALIDATION', 'VYG_NBR',
     'RETURN SPSS8200.VYG_NBR_VALIDATION(P_SRCE_PORT_CD => :P8200_SRCE_PORT_CD, P_VYG_NBR => :P8200_VYG_NBR);',
     EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM (18-44)'),
]

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every letter while the search text is empty (search page rule).',
    '-- LOV form LOV_SEA_TRNFR_VYGS of VYG_NBR.KEY-LISTVAL / VYGS_LOV_BUT: P_VYG_NBR, P_SRC_PORT of',
    '-- PU CALL_TRNFR_VYGS_LOV (no P_DEST_PORT). No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(stl.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               stl.vyg_nbr, FORMS_APX.HIJRI_TEXT(stl.vyg_dt) AS vyg_dt, stl.trnf_letr_nbr, stl.letr_sub_nbr,',
    '               FORMS_APX.HIJRI_TEXT(stl.trnf_letr_dt) AS trnf_letr_dt, FORMS_APX.HIJRI_TEXT(stl.vyg_arvl_dt) AS vyg_arvl_dt,',
    '               FORMS_APX.HIJRI_TEXT(stl.vyg_unld_dt) AS vyg_unld_dt, sdp.port_name AS dest_port_name',
    '          FROM shpmts_trnfr_letrs stl, sd_ports sdp',
    '         WHERE stl.srce_port_cd = NVL(:P820001_P_SRC_PORT, stl.srce_port_cd)',
    '           AND (:P820001_P_VYG_NBR IS NULL OR stl.vyg_nbr = :P820001_P_VYG_NBR)',
    '           AND sdp.port_cd (+) = stl.dest_port_cd) x',
    " WHERE (:P820001_SEARCH IS NULL OR INSTR(UPPER(x.vyg_nbr || '|' || x.vyg_dt || '|' || x.trnf_letr_nbr || '|' ||",
    "                   x.letr_sub_nbr || '|' || x.trnf_letr_dt || '|' || x.vyg_arvl_dt || '|' || x.vyg_unld_dt || '|' ||",
    "                   x.dest_port_name), UPPER(TRIM(:P820001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [   # LOV_SEA_TRNFR_VYGS items in canvas order
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_NBR', 'رقم الرحلة', 'NUMBER', 'link'),
    ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2', 'text'), ('TRNF_LETR_NBR', 'رقم خطاب التحويل', 'NUMBER', 'text'),
    ('LETR_SUB_NBR', '/', 'NUMBER', 'text'), ('TRNF_LETR_DT', 'تاريخ الخطاب', 'VARCHAR2', 'text'),
    ('VYG_ARVL_DT', 'تاريخ الوصول', 'VARCHAR2', 'text'), ('VYG_UNLD_DT', 'تاريخ انتهاء التفريغ', 'VARCHAR2', 'text'),
    ('DEST_PORT_NAME', 'جمرك الوصول', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_SRC_PORT', 'P_VYG_NBR']

SEARCH_PARAMETERS = ('-- CALL_TRNFR_VYGS_LOV: Add_Parameter P_VYG_NBR / P_SRC_PORT of the letter\n'
                     ':P820001_P_SRC_PORT := :P8200_SRCE_PORT_CD;\n'
                     ':P820001_P_VYG_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P8200_VYG_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = []   # PU EXEC_FUNS / ADJ_FUNS are NULL: no side-menu function (spec D3)

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('VYG_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8200_VYG_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS8200.VYG_NBR_VALIDATION(P_SRCE_PORT_CD => :P8200_SRCE_PORT_CD, P_VYG_NBR => :P8200_VYG_NBR)',
          I('SRCE_PORT_CD', 'VYG_NBR')),
      dict(action='SUBMIT', request='EXECUTE_QUERY')],
     'SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM (18-44) / KEY-LISTVAL + VYG_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY)'),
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
-- File        : apex/SPSS8200/f345_spss8200.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8200.py, step 04) from
--               analysis/SPSS8200/SPSS8200_apex_page_spec.md, %s, form SPSS8200 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: fetch-only native Form region on
--               SHPMTS_TRNFR_LETRS (key ROWID) + editable Interactive Grid SHPMTS_TRNFR_MFSTS (PL/SQL save),
--               one-line calls into package SPSS8200 (version 001),
--               FORMS_APX and LOV_APX (040: new LOV_TRANSFER_VSSL_MFSTS).
-- Contents    : component export INTO application 203530: LOVs %s,
--               pages 8200 (main), 820001 (search = LOV_SEA_TRNFR_VYGS).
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
        ('p_page_comment', src('SPSS8200.fmb (canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8200.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-ship" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">رحلات النقل</div><div class="cg-hero-t">&P8200_HERO_TITLE.</div>'
            '<div class="cg-hero-d">مانفيستات رحلة نقل البضائع بين الجمارك البحرية والميناء الجاف</div></div></div></div>')
    nid('8200:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('8200:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('SHPMTS_TRNFR_LETRS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS8200.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_LTR, 'رحلة النقل', 'SHPMTS_TRNFR_LETRS', 10, 'SHPMTS_TRNFR_LETRS', None,
                        'SPSS8200.SHPMTS_TRNFR_LETRS (master, single record, base table SHPMTS_TRNFR_LETRS, query only here - spec D1; '
                        'key mode ROWID) / spec 3'))
    g = GRID
    nid(g['key'], 1)
    A(call('create_page_plug', [
        ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])),
        ('p_query_type', q('SQL')), ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        # only with a queried voyage (Forms: ON-ERROR 41105 / 41106, no detail rows without the master record)
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_plug_comment', src(g['src'] + ' / spec 3; shown only with a queried voyage (P0_PAGE_PK)'))]))
    P_.extend(grid_row_columns(g['key']))
    for i, c in enumerate(g['cols']):
        A(grid_column(g['key'], c, (i + 3) * 10))
    P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                            [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], 10))
    nid('8200:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('8200:branch:STAY')), ('p_branch_name', q('SPSS8200 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:8200:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the voyage after EXECUTE_QUERY / COMMIT (P0_PAGE_PK kept) / spec 12'))]))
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
    for n, (rk, name, col, code, cond_, s) in enumerate(GRID_VALIDATIONS, 1):
        key = '8200:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_tabular_form_region_id', ref(rk)), ('p_validation_name', q(name)),
            ('p_validation_sequence', str(100 + n * 10)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
            ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond_)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS8200.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)')
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '8200:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS8200 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code.startswith('IG:'):
            A(process(key, seq_, point, name, None, cond_, 'SPSS8200 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS8200 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_08200', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS8200 VYG_NBR.KEY-LISTVAL / LOV_BUT / PU CALL_TRNFR_VYGS_LOV -> LOV form '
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
    g = dict(key='%d:plug:IG' % pg, block='SHPMTS_TRNFR_LETRS_SEARCH', title='رحلات النقل', seq=20, uid='820001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P820001_SEARCH'] + ['P820001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_SEA_TRNFR_VYGS.SHPMTS_TRNFR_LETRS (letters of NVL(P_SRC_PORT, SRCE_PORT_CD), optional '
                 'voyage number); one search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:8200:&SESSION.::&DEBUG.:8200:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P820001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_SEA_TRNFR_VYGS query criteria (QBE of VYG_NBR, VYG_DT, letter, dates ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P820001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_SEA_TRNFR_VYGS :PARAMETER.%s (Add_Parameter of SPSS8200 '
                                                    'CALL_TRNFR_VYGS_LOV; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS8200 VYG_NBR.KEY-LISTVAL / CALL_TRNFR_VYGS_LOV (Add_Parameter of the request; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_SEA_TRNFR_VYGS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS8200 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_SEA_TRNFR_VYGS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P820001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_SEA_TRNFR_VYGS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P820001_SEARCH'))], refresh],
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS8200', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS8200', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
