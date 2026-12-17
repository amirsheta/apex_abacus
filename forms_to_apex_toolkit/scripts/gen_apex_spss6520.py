# -*- coding: utf-8 -*-
"""
gen_apex_spss6520.py - step 04: APEX 21.2 component export of SPSS6520 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS6520 (registered containers, module 8722 'شاشة ادخال الحاويات المرسمة'): the registration CNTNR_REGS (single
record, insert / update / delete, number from PRE-INSERT in the fiscal year; owner = shipping agent or importer, proof of
ownership = collection order) and its containers CNTNR_REG_DETAILS (7 rows, insert / update / delete). No side-menu
function (PU EXEC_FUNS / ADJ_FUNS are NULL). Layout: page 6520 = hero + Form region CNTNR_REGS (i:u:d) + editable
Interactive Grid CNTNR_REG_DETAILS (one detail block: plain region; row saves in SPSS6520.CNTNR_REG_DETAILS_SAVE_ROW);
search page 652001 = the query on entry of the form (page 0 SEARCH).
Cloned from scripts/gen_apex_spss6510.py (master Form, editable grid, search page) on scripts/gen_common/.

Design: analysis/SPSS6520/SPSS6520_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS6520/f345_spss6520.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS6520/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss6520.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-08', '20261208000000'
FORM = 'SPSS6520'
PG, PG_SEARCH = 6520, 652001
PI = 'P6520_'
SHARED_BASE = 86520                # SPSS forms: 8 + form number
TITLE = 'شاشة ادخال الحاويات المرسمة'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('LOV_HQ_IMP', lov_apx.call('SINGLE_IMPORTERS'),
     [('D', 'رقم المستورد الموحد', 'NUMBER'), ('ARBC_IMPR_NAME', 'اسم المستورد', 'VARCHAR2'),
      ('BUS_ID', 'الرقم الاستدلالى', 'VARCHAR2'),
      ('BUS_ID_BRNCH', 'الفرع', 'VARCHAR2', False), ('BUS_ID_TYPE_CD', 'نوع الرقم الاستدلالى', 'VARCHAR2', False),
      ('BUS_ID_TYPE_NAME', 'اسم نوع الرقم الاستدلالى', 'VARCHAR2', False)],
     'CNTNR_REGS.HQ_IMPR_NBR.KEY-LISTVAL / IMP_BUT -> PU CALL_HQ_IMP (LOV form LOV_HQ_IMP on SINGLE_IMPORTERS, no '
     'parameter = every importer; :GLOBAL.ARBC_IMPR_NAME = Additional Output)'),
    ('LOV_CNTNR_OWNER_TYPE', lov_apx.call('REFERENCE_CODES', P_DOMAIN='CNTNR_OWNER_TYPE'), None,
     'CNTNR_REGS.OWNER_TYPE (CGDV$POPULATE_DYNAMIC_LISTS: CG_REF_CODES domain CNTNR_OWNER_TYPE)'),
    ('LOV_CNTNR_OWN_PROVE', lov_apx.call('REFERENCE_CODES', P_DOMAIN='CNTNR_OWN_PROVE'), None,
     'CNTNR_REGS.OWN_PROVE (CGDV$POPULATE_DYNAMIC_LISTS: CG_REF_CODES domain CNTNR_OWN_PROVE)'),
    ('LOV_COLL_ORDR_CTGRY', lov_apx.call('REFERENCE_CODES', P_DOMAIN='COLL_ORDR_CTGRY'), None,
     'CNTNR_REGS.COLL_ORDR_CTGRY (CGDV$POPULATE_DYNAMIC_LISTS: CG_REF_CODES domain COLL_ORDR_CTGRY)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_SHPG_AGNTS', 'LOV_CNTNR_TYPES']

MESSAGES = [  # ON-ERROR texts of the constraints of the tables written here; name, text, source (ORA code)
    ('CRG_PK', cic_amsg.msg_get_text(6, 'Row exists already with same <p1>', 'تاريخ التسجيل,رمز الجمرك,رقم التسجيل'),
     'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
    ('CRD_PK', cic_amsg.msg_get_text(6, 'Row exists already with same <p1>', 'Cr Port Cd,Cr Reg Nbr,Cr Reg Dt,مسلسل'),
     'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
    ('CR_SHAG_FK', cic_amsg.msg_get_text(13, C13, 'وكيل الشحن'), 'CNTNR_REGS.ON-ERROR (ORA-02291)'),
    ('CRD_CR_FK', cic_amsg.msg_get_text(13, C13, 'Cr Reg Dt,Cr Port Cd,Cr Reg Nbr'), 'CNTNR_REG_DETAILS.ON-ERROR (ORA-02291)'),
    ('CRD_CNTT_FK', cic_amsg.msg_get_text(13, C13, 'نوع الحاوية'), 'CNTNR_REG_DETAILS.ON-ERROR (ORA-02291)'),
]

# ----------------------------------------------------------------------------- page 6520
R_CR, R_CRD = '6520:plug:CNTNR_REGS', '6520:plug:CNTNR_REG_DETAILS'

HIJRI = '&P6520_HIJRI_DATE_FORMAT.'

RECORD = ':P0_PAGE_PK IS NOT NULL'   # REG_DT: insert allowed, update not

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
ITEMS = [
    (R_CR, 'PORT_CD', 'PORT_CD', 'NATIVE_DISPLAY_ONLY', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(send=True, src='CNTNR_REGS.PORT_CD (query only; WHEN-CREATE-RECORD / WHEN-NEW-FORM-INSTANCE: '
                         ':PARAMETER.P_CURR_PORT_CD - spec D3)')),
    (R_CR, 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 4,
     dict(src='CNTNR_REGS.PORT_NAME (non-database; POST-QUERY / WHEN-CREATE-RECORD)')),
    (R_CR, 'REG_NBR', 'REG_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم التسجيل', 'NUMBER', False, 2,
     dict(send=True, src='CNTNR_REGS.REG_NBR (set by PRE-INSERT: MAX + 1 in the fiscal year)')),
    (R_CR, 'REG_DT', 'REG_DT', 'NATIVE_TEXT_FIELD', 'تاريخ التسجيل', 'DATE', False, 2,
     dict(req=True, mask=HIJRI, hijri=True, maxlen=10, read_only=RECORD,
          src='CNTNR_REGS.REG_DT (Hijri, Required, insert only; WHEN-CREATE-RECORD: today; WHEN-VALIDATE-ITEM '
              'HIJDATE.VALID_HIJ_DATE)')),
    (R_CR, 'OWNER_TYPE', 'OWNER_TYPE', 'NATIVE_SELECT_LIST', 'نوع المالك', 'NUMBER', True, 2,
     dict(lov='LOV_CNTNR_OWNER_TYPE', lov_null='NO', default='1', req_label=True,
          src='CNTNR_REGS.OWNER_TYPE (list item, Required, InitializeValue 1, CG_REF_CODES CNTNR_OWNER_TYPE)')),
    (R_CR, 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_POPUP_LOV', 'وكيل الشحن', 'NUMBER', False, 2,
     dict(maxlen=5, lov='LOV_SHPG_AGNTS', manual=True, outputs='AGNT_ARBC_NAME:P6520_SHPG_AGNT_NAME',
          src='CNTNR_REGS.SHPG_AGNT_NBR (KEY-LISTVAL / SHPG_AGNT_NBR2 -> PU CALL_AGNTS_LOV, LOV form LOV_SHPG_AGNTS '
              'P_AGENT_TYPE 9 / P_AGENT_STATUS 2; WHEN-VALIDATE-ITEM CGFK check; entrable when OWNER_TYPE = 1)')),
    (R_CR, 'SHPG_AGNT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم وكيل الشحن', None, False, 3,
     dict(src='CNTNR_REGS.SHPG_AGNT_NAME (non-database, SHPG_AGNTS.AGNT_ARBC_NAME)')),
    (R_CR, 'HQ_IMPR_NBR', 'HQ_IMPR_NBR', 'NATIVE_POPUP_LOV', 'رقم المستورد الموحد', 'NUMBER', False, 2,
     dict(maxlen=11, lov='LOV_HQ_IMP', outputs='ARBC_IMPR_NAME:P6520_ARBC_IMPR_NAME',
          src='CNTNR_REGS.HQ_IMPR_NBR (KEY-LISTVAL / IMP_BUT -> PU CALL_HQ_IMP, LOV form LOV_HQ_IMP; no Forms check: '
              'chosen from the list only - spec D5; entrable when OWNER_TYPE = 2)')),
    (R_CR, 'ARBC_IMPR_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم المستورد', None, False, 3,
     dict(src='CNTNR_REGS.ARBC_IMPR_NAME (non-database, SINGLE_IMPORTERS.ARBC_IMPR_NAME)')),
    (R_CR, 'OWN_PROVE', 'OWN_PROVE', 'NATIVE_SELECT_LIST', 'نوع إثبات الملكية', 'NUMBER', True, 2,
     dict(lov='LOV_CNTNR_OWN_PROVE', lov_null='NO', default='1', req_label=True,
          src='CNTNR_REGS.OWN_PROVE (list item, Required, InitializeValue 1, CG_REF_CODES CNTNR_OWN_PROVE)')),
    (R_CR, 'COLL_PORT_CD', 'COLL_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك الفاتورة', 'NUMBER', False, 2,
     dict(maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P6520_COLL_PORT_NAME',
          src='CNTNR_REGS.COLL_PORT_CD (COLL_PORT_BUT -> LOV form LOV_SD_PORTS, :GLOBAL.PORT_NAME = Additional Output)')),
    (R_CR, 'COLL_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم جمرك الفاتورة', None, False, 3,
     dict(src='CNTNR_REGS.COLL_PORT_NAME (non-database, SD_PORTS.PORT_NAME)')),
    (R_CR, 'COLL_ORDR_CTGRY', 'COLL_ORDR_CTGRY', 'NATIVE_SELECT_LIST', 'نوع الفاتورة', 'NUMBER', True, 2,
     dict(lov='LOV_COLL_ORDR_CTGRY', src='CNTNR_REGS.COLL_ORDR_CTGRY (list item, CG_REF_CODES COLL_ORDR_CTGRY)')),
    (R_CR, 'COLL_ORDR_NBR', 'COLL_ORDR_NBR', 'NATIVE_NUMBER_FIELD', 'رقم الفاتورة', 'NUMBER', False, 2,
     dict(maxlen=7, src='CNTNR_REGS.COLL_ORDR_NBR (checked in COLL_ORDERS by PRE-INSERT / PRE-UPDATE)')),
    (R_CR, 'COLL_ORDR_DT', 'COLL_ORDR_DT', 'NATIVE_TEXT_FIELD', 'تاريخه', 'DATE', False, 2,
     dict(mask=HIJRI, hijri=True, maxlen=10,
          src='CNTNR_REGS.COLL_ORDR_DT (Hijri; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE)')),
    (R_CR, 'REMARK', 'REMARKS', 'NATIVE_TEXT_FIELD', 'الملاحظات', 'VARCHAR2', True, 12,
     dict(maxlen=60, src='CNTNR_REGS.REMARKS (Forms item REMARK, ColumnName REMARKS)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_CR, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'CNTNR_REGS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_CR, 'OWNER_NAME', 'OWNER_NAME', 'VARCHAR2', 'N', None,
     'CNTNR_REGS.OWNER_NAME (not on the canvas; PRE-INSERT / PRE-UPDATE: NVL(SHPG_AGNT_NAME, ARBC_IMPR_NAME))'),
    (R_CR, 'DEFAULT_TARE_WT', None, None, 'Y', '0', 'CNTNR_REG_DETAILS.ACTL_TARE_WT InitializeValue 0 (grid column default)'),
    (R_CR, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_CR, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_CR, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]

PERSISTENT_HIDDEN = set()

# editable grid CNTNR_REG_DETAILS of the registration P0_PAGE_PK (Designer joins REG_DT / PORT_CD / REG_NBR)
CRD_SQL = '\n'.join([
    '-- block CNTNR_REG_DETAILS of the current registration (POST-QUERY: container type name). Column aliases = the',
    '-- Forms item names. No block ORDER BY.',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.cntnr_seq, x.cntnr_mrk, x.cntnr_type_cd, ct.cntnr_type, x.actl_tare_wt',
    '  FROM cntnr_reg_details x, cntnr_regs cr, cntnr_types ct',
    ' WHERE cr.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND x.port_cd = cr.port_cd AND x.reg_nbr = cr.reg_nbr AND x.reg_dt = cr.reg_dt',
    '   AND ct.cntnr_type_cd (+) = x.cntnr_type_cd'])

S_ = 'Source: SPSS6520.CNTNR_REG_DETAILS.'

CRD_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (grid key)'),
    dict(name='CNTNR_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل',
         comment=S_ + 'CNTNR_SEQ (query only; PRE-INSERT: MAX + 1 of the registration)'),
    dict(name='CNTNR_MRK', kind='TEXT', data_type='VARCHAR2', heading='رقم الحاوية', req=True, maxlen=25,
         comment=S_ + 'CNTNR_MRK (Required; WHEN-VALIDATE-ITEM: 4 letters, a blank, at least 4 digits)'),
    dict(name='CNTNR_TYPE_CD', kind='POPUP', data_type='NUMBER', heading='نوع الحاوية', req=True, maxlen=3,
         lov='LOV_CNTNR_TYPES', outputs='CNTNR_TYPE:CNTNR_TYPE',
         comment=S_ + 'CNTNR_TYPE_CD (Required; KEY-LISTVAL / CNTNR_TYPE_CD2 LOV form LOV_CNTNR_TYPES = Popup LOV, '
                      ':GLOBAL.CNTNR_TYPE = Additional Output; WHEN-VALIDATE-ITEM CGFK check)'),
    dict(name='CNTNR_TYPE', kind='OUTPUT', data_type='VARCHAR2', heading='اسم نوع الحاوية', query_only=True,
         comment=S_ + 'CNTNR_TYPE (non-database, CNTNR_TYPES.CNTNR_TYPE; Additional Output of CNTNR_TYPE_CD)'),
    dict(name='ACTL_TARE_WT', kind='TEXT', data_type='NUMBER', heading='وزن الحاوية', req=True, maxlen=18, decimal=True,
         default_item='P6520_DEFAULT_TARE_WT', comment=S_ + 'ACTL_TARE_WT (Required, InitializeValue 0)'),
]

CRD_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')"

GRID_VALIDATIONS = (
    _required(R_CRD, 'CNTNR_REG_DETAILS', [('CNTNR_MRK', 'رقم الحاوية'), ('CNTNR_TYPE_CD', 'نوع الحاوية'),
                                           ('ACTL_TARE_WT', 'وزن الحاوية')], CRD_ROW)
    + [(R_CRD, 'CNTNR_REG_DETAILS CNTNR_MRK VALIDATION', 'CNTNR_MRK',
        'RETURN SPSS6520.CNTNR_MRK_VALIDATION(CNTNR_MRK => :CNTNR_MRK);', CRD_ROW,
        'CNTNR_REG_DETAILS.CNTNR_MRK.WHEN-VALIDATE-ITEM'),
       (R_CRD, 'CNTNR_REG_DETAILS CNTNR_TYPE_CD VALIDATION', 'CNTNR_TYPE_CD',
        'RETURN SPSS6520.CNTNR_TYPE_CD_VALIDATION(CNTNR_TYPE_CD => :CNTNR_TYPE_CD);', CRD_ROW,
        'CNTNR_REG_DETAILS.CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_CNTNR_REG_DETAILS_CRD)')])

CRD_SAVE = ('SPSS6520.CNTNR_REG_DETAILS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
            'P_PAGE_PK => :P0_PAGE_PK, CNTNR_MRK => :CNTNR_MRK, CNTNR_TYPE_CD => :CNTNR_TYPE_CD, '
            'ACTL_TARE_WT => :ACTL_TARE_WT);')

GRID = dict(key=R_CRD, block='CNTNR_REG_DETAILS', title='الحاويات', sql=CRD_SQL, cols=CRD_COLUMNS,
            ops='i:u:d', uid='652000000210', empty='لا توجد حاويات لهذا التسجيل', save=CRD_SAVE, seq=30,
            src='SPSS6520.CNTNR_REG_DETAILS (base table CNTNR_REG_DETAILS, 7 rows, detail of CNTNR_REGS, '
                'insert / update / delete)')

FORM_DML = "'DML'"   # marker: Process form (NATIVE_FORM_DML)

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS6520.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of CNTNR_REGS, URL-safe from page 652001)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P6520_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P6520_MODULE_ID, FORM_NAME => 'SPSS6520');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P6520_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form CNTNR_REGS', FORM_INIT, None, 'block CNTNR_REGS fetch', None, R_CR),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS6520.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_PORT_NAME => :P6520_PORT_NAME, '
     'P_COLL_PORT_NAME => :P6520_COLL_PORT_NAME, P_SHPG_AGNT_NAME => :P6520_SHPG_AGNT_NAME, '
     'P_ARBC_IMPR_NAME => :P6520_ARBC_IMPR_NAME);',
     ':P6520_ROW_ID IS NOT NULL', 'CNTNR_REGS.POST-QUERY (port, collection port, agent and importer names)', None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS6520.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P6520_PORT_CD, '
     'P_PORT_NAME => :P6520_PORT_NAME, P_REG_DT => :P6520_REG_DT);',
     ':P6520_ROW_ID IS NULL AND :P6520_REG_DT IS NULL',
     'CNTNR_REGS.WHEN-CREATE-RECORD (REG_DT today, port of the user)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P6520_MODULE_ID, P_HERO_TITLE => :P6520_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 10, 'CNTNR_REGS PRE-INSERT',
     'SPSS6520.PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_SHPG_AGNT_NBR => :P6520_SHPG_AGNT_NBR, '
     'P_HQ_IMPR_NBR => :P6520_HQ_IMPR_NBR, P_REG_NBR => :P6520_REG_NBR, P_OWNER_NAME => :P6520_OWNER_NAME);',
     CREATE, 'CNTNR_REGS.PRE-INSERT (number in the fiscal year, OWNER_NAME)', None, None),
    ('AFTER_SUBMIT', 20, 'CNTNR_REGS PRE-UPDATE',
     'SPSS6520.PRE_UPDATE(P_SHPG_AGNT_NBR => :P6520_SHPG_AGNT_NBR, P_HQ_IMPR_NBR => :P6520_HQ_IMPR_NBR, '
     'P_OWNER_NAME => :P6520_OWNER_NAME);',
     SAVE_ + ' AND :P0_PAGE_PK IS NOT NULL', 'CNTNR_REGS.PRE-UPDATE (OWNER_NAME)', None, None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML, '%s OR %s OR %s' % (CREATE, SAVE_, DELETE_),
     'block CNTNR_REGS DML (TOOLBAR.SAVE / KEY-F5 COMMIT, KEY-DELREC)', SAVED, R_CR),
    ('AFTER_SUBMIT', 50, 'P0_PAGE_PK',
     ':P0_PAGE_PK := SPSS6520.REGISTRATION_PAGE_PK(P_PORT_CD => :P6520_PORT_CD, P_REG_NBR => :P6520_REG_NBR, '
     'P_REG_DT => :P6520_REG_DT);',
     CREATE, 'f345 key of the inserted registration (the record stays current after COMMIT_FORM)', None, None),
    ('AFTER_SUBMIT', 110, 'CNTNR_REG_DETAILS - Save Interactive Grid Data', 'IG:' + R_CRD,
     ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'",
     'block CNTNR_REG_DETAILS DML (PRE-INSERT sequence; TOOLBAR.SAVE COMMIT)', SAVED, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P6520_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

WRITE = ":REQUEST IN ('CREATE', 'SAVE')"

VALIDATIONS = [   # name, item, code, condition, source
    required('REG_DT', 'تاريخ التسجيل', WRITE, 'CNTNR_REGS.REG_DT (Required = true)'),
    ('REG_DT VALIDATION', 'REG_DT', 'RETURN FORMS_APX.HIJRI_DATE_ERROR(:P6520_REG_DT);', WRITE,
     'CNTNR_REGS.REG_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    required('OWNER_TYPE', 'نوع المالك', WRITE, 'CNTNR_REGS.OWNER_TYPE (Required = true)'),
    ('SHPG_AGNT_NBR VALIDATION', 'SHPG_AGNT_NBR',
     'RETURN SPSS6520.SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P6520_SHPG_AGNT_NBR);', WRITE,
     'CNTNR_REGS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (CGFK$CHK_CNTNR_REGS_CR_SHAG_FK)'),
    required('OWN_PROVE', 'نوع إثبات الملكية', WRITE, 'CNTNR_REGS.OWN_PROVE (Required = true)'),
    ('COLL_ORDR_DT VALIDATION', 'COLL_ORDR_DT', 'RETURN FORMS_APX.HIJRI_DATE_ERROR(:P6520_COLL_ORDR_DT);', WRITE,
     'CNTNR_REGS.COLL_ORDR_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('COLL_ORDR_NBR VALIDATION', 'COLL_ORDR_NBR',
     'RETURN SPSS6520.COLL_ORDER_VALIDATION(P_COLL_PORT_CD => :P6520_COLL_PORT_CD, '
     'P_COLL_ORDR_CTGRY => :P6520_COLL_ORDR_CTGRY, P_COLL_ORDR_NBR => :P6520_COLL_ORDR_NBR, '
     'P_COLL_ORDR_DT => :P6520_COLL_ORDR_DT);', WRITE,
     'CNTNR_REGS.PRE-INSERT / PRE-UPDATE (collection order must exist in COLL_ORDERS)'),
]

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every registration while the search text is empty (user request 2026-11-26).',
    '-- The form queries every registration on entry (CGBS2$.SET_QRY_ON_ENTRY Y, no WHERE, no ORDER BY): this page',
    '-- lists them. No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(cr.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               cr.reg_nbr, FORMS_APX.HIJRI_TEXT(cr.reg_dt) AS reg_dt, cr.port_cd, ot.rv_meaning AS owner_type,',
    '               cr.owner_name, op.rv_meaning AS own_prove, cr.coll_ordr_nbr, cr.remarks',
    '          FROM cntnr_regs cr, cg_ref_codes ot, cg_ref_codes op',
    "         WHERE ot.rv_domain (+) = 'CNTNR_OWNER_TYPE' AND ot.rv_low_value (+) = TO_CHAR(cr.owner_type)",
    "           AND op.rv_domain (+) = 'CNTNR_OWN_PROVE' AND op.rv_low_value (+) = TO_CHAR(cr.own_prove)) x",
    " WHERE (:P652001_SEARCH IS NULL OR INSTR(UPPER(x.reg_nbr || '|' || x.reg_dt || '|' || x.port_cd || '|' ||",
    "                   x.owner_type || '|' || x.owner_name || '|' || x.own_prove || '|' || x.coll_ordr_nbr || '|' ||",
    "                   x.remarks), UPPER(TRIM(:P652001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('REG_NBR', 'رقم التسجيل', 'NUMBER', 'link'),
    ('REG_DT', 'تاريخ التسجيل', 'VARCHAR2', 'text'), ('PORT_CD', 'رمز الجمرك', 'NUMBER', 'text'),
    ('OWNER_TYPE', 'نوع المالك', 'VARCHAR2', 'text'), ('OWNER_NAME', 'المالك', 'VARCHAR2', 'text'),
    ('OWN_PROVE', 'نوع إثبات الملكية', 'VARCHAR2', 'text'), ('COLL_ORDR_NBR', 'رقم الفاتورة', 'NUMBER', 'text'),
    ('REMARKS', 'الملاحظات', 'VARCHAR2', 'text')]

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = []   # PU EXEC_FUNS / ADJ_FUNS are NULL: no side-menu function

AGENT, IMPORTER = 'P6520_SHPG_AGNT_NBR', 'P6520_HQ_IMPR_NBR'
COLL = 'P6520_COLL_PORT_CD,P6520_COLL_ORDR_CTGRY,P6520_COLL_ORDR_NBR,P6520_COLL_ORDR_DT'
IS_AGENT, NOT_AGENT = ('EQUALS', 'P6520_OWNER_TYPE', '1'), ('NOT_EQUALS', 'P6520_OWNER_TYPE', '1')
IS_OTHER, NOT_OTHER = ('EQUALS', 'P6520_OWN_PROVE', '4'), ('NOT_EQUALS', 'P6520_OWN_PROVE', '4')

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('OWNER_TYPE WHEN-LIST-CHANGED', 'change', ('ITEM', 'P6520_OWNER_TYPE'), None, False,
     [dict(action='SET_VALUE', item='P6520_HQ_IMPR_NBR,P6520_ARBC_IMPR_NAME', js="''", when=IS_AGENT),
      dict(action='SET_VALUE', item='P6520_SHPG_AGNT_NBR,P6520_SHPG_AGNT_NAME', js="''", when=NOT_AGENT)],
     'CNTNR_REGS.OWNER_TYPE.WHEN-LIST-CHANGED (1: HQ_IMPR_NBR / ARBC_IMPR_NAME := NULL, else SHPG_AGNT_NBR / '
     'SHPG_AGNT_NAME := NULL)'),
    ('OWNER_TYPE LOCK', 'change', ('ITEM', 'P6520_OWNER_TYPE'), None, True,
     [dict(action='UNLOCK', items=AGENT, when=IS_AGENT), dict(action='LOCK', items=IMPORTER, when=IS_AGENT),
      dict(action='UNLOCK', items=IMPORTER, when=NOT_AGENT), dict(action='LOCK', items=AGENT, when=NOT_AGENT)],
     'CNTNR_REGS.OWNER_TYPE.WHEN-LIST-CHANGED (SET_ITEM_PROPERTY ENABLED) + WHEN-NEW-FORM-INSTANCE (HQ_IMPR_NBR '
     'disabled); also on page load - spec D4'),
    ('OWN_PROVE WHEN-LIST-CHANGED', 'change', ('ITEM', 'P6520_OWN_PROVE'), None, False,
     [dict(action='SET_VALUE', item='P6520_COLL_PORT_CD,P6520_COLL_PORT_NAME,P6520_COLL_ORDR_NBR,P6520_COLL_ORDR_DT',
           js="''", when=IS_OTHER)],
     'CNTNR_REGS.OWN_PROVE.WHEN-LIST-CHANGED (4: COLL_PORT_CD / NAME / ORDR_NBR / ORDR_DT := NULL; COLL_ORDR_CTGRY kept)'),
    ('OWN_PROVE LOCK', 'change', ('ITEM', 'P6520_OWN_PROVE'), None, True,
     [dict(action='LOCK', items=COLL, when=IS_OTHER), dict(action='UNLOCK', items=COLL, when=NOT_OTHER)],
     'CNTNR_REGS.OWN_PROVE.WHEN-LIST-CHANGED (SET_ITEM_PROPERTY COLL_* ENABLED); also on page load - spec D4'),
]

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
-- File        : apex/SPSS6520/f345_spss6520.sql
-- Generated by: Claude Code (scripts/gen_apex_spss6520.py, step 04) from
--               analysis/SPSS6520/SPSS6520_apex_page_spec.md, %s, form SPSS6520 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: native Form region on CNTNR_REGS
--               (key ROWID, i:u:d) + editable Interactive Grid CNTNR_REG_DETAILS (PL/SQL row save), no side-menu
--               function, one-line calls into package SPSS6520 (version 001),
--               FORMS_APX and LOV_APX (031).
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 6520 (main), 652001 (search).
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
        ('p_page_comment', src('SPSS6520.fmb (canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS6520.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-cube" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الشحن البحري</div><div class="cg-hero-t">&P6520_HERO_TITLE.</div>'
            '<div class="cg-hero-d">تسجيل الحاويات المملوكة لوكلاء الشحن والمستوردين وإثبات ملكيتها</div></div></div></div>')
    nid('6520:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('6520:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('CNTNR_REGS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS6520.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_CR, 'تسجيل الحاويات', 'CNTNR_REGS', 10, 'CNTNR_REGS', 'i:u:d',
                        'SPSS6520.CNTNR_REGS (master, single record, base table CNTNR_REGS, insert / update / '
                        'delete; key mode ROWID) / spec 3'))
    g = GRID
    nid(g['key'], 1)
    A(call('create_page_plug', [
        ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])),
        ('p_query_type', q('SQL')), ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        # only with a saved registration (Forms: no detail rows without the master record, ON-ERROR 41106)
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_plug_comment', src(g['src'] + ' / spec 3; shown only with a saved registration (P0_PAGE_PK)'))]))
    P_.extend(grid_row_columns(g['key']))
    for i, c in enumerate(g['cols']):
        A(grid_column(g['key'], c, (i + 3) * 10))
    P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                            [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], 9))
    nid('6520:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('6520:branch:STAY')), ('p_branch_name', q('SPSS6520 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:6520:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the registration after COMMIT (P0_PAGE_PK kept) / spec 8'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        A(page_item(PG, region, seq, it, form_region=True))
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
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    for n, (rk, name, col, code, cond, s) in enumerate(GRID_VALIDATIONS, 1):
        key = '6520:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_tabular_form_region_id', ref(rk)), ('p_validation_name', q(name)),
            ('p_validation_sequence', str(100 + n * 10)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
            ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS6520.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)')
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '6520:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS6520 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS6520 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        elif code.startswith('IG:'):
            A(process(key, seq, point, name, None, cond, 'SPSS6520 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS6520 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_06520', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS6520 query on entry (CGBS2$.SET_QRY_ON_ENTRY) of CNTNR_REGS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('الحاويات المرسمة')),
        ('p_region_name', q('CNTNR_REGS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('CNTNR_REGS query criteria (Forms query on entry) as one search text / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='CNTNR_REGS_SEARCH', title='التسجيلات', seq=20, uid='652001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL, items='P652001_SEARCH', cols=SEARCH_COLUMNS,
             src='CNTNR_REGS (every registration, as the query on entry of the form); one search text over all columns')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:6520:&SESSION.::&DEBUG.:6520:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P652001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: CNTNR_REGS query criteria (REG_NBR, REG_DT, OWNER_NAME ...) as one text')))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of CNTNR_REGS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS6520 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'CNTNR_REGS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P652001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'CNTNR_REGS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P652001_SEARCH'))], refresh],
             'CNTNR_REGS new search criteria / spec 3')]:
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS6520', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS6520', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
