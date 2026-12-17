# -*- coding: utf-8 -*-
"""
gen_apex_spss6510.py - step 04: APEX 21.2 component export of SPSS6510 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS6510 (exit permits of empty containers, module 8676 'تصريح خروج حاويات فارغة'): the permit EXIT_CNTNR_PERMITS
(single record, insert / update / delete, number from PRE-INSERT) on a manifest / BL, and its containers
EXIT_CNTNR_DETAILS (9 rows, insert / update / delete), plus the side-menu functions CD_TRNFR2REVIEW, CD_REJECT, CD_ACCEPT,
CD_CANCEL ACCEPTANCE and CD_PRINT. Layout: page 6510 = hero + Form region EXIT_CNTNR_PERMITS (i:u:d) + editable
Interactive Grid EXIT_CNTNR_DETAILS (one detail block: plain region; row saves in SPSS6510.EXIT_CNTNR_DETAILS_SAVE_ROW);
search page 651001 = the query on entry of the form (page 0 SEARCH).
Cloned from scripts/gen_apex_spss4200.py (master Form, editable grid, function DAs, search page) on scripts/gen_common/.

Design: analysis/SPSS6510/SPSS6510_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS6510/f345_spss6510.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS6510/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss6510.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-08', '20261208000000'
FORM = 'SPSS6510'
PG, PG_SEARCH = 6510, 651001
PI = 'P6510_'
SHARED_BASE = 86510                # SPSS forms: 8 + form number
TITLE = 'تصريح خروج حاويات فارغة'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS6510_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P6510_PORT_CD',
                                               P_MFST_TYPE_ITEM='P6510_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'),
      ('DPTR_DT', 'تاريخ المغادرة', 'VARCHAR2')],
     'EXIT_CNTNR_PERMITS.MFST_NBR.KEY-LISTVAL / LOV_MFST_BUT / KEY-NEXT-ITEM -> PU CALL_MFSTS_LOV (LOV form LOV_VSSL_MFSTS: '
     'P_PORT_CD, P_MFST_TYPE; :GLOBAL.MFST_NBR / MFST_DT + DPTR_DT / VSSL_ARBC_NAME = Additional Outputs; bound to '
     'P6510_PORT_CD / P6510_MFST_TYPE)'),
    ('SPSS6510_MANIFEST_BLS', lov_apx.call('LOV_MANIFEST_BLS', P_PORT_ITEM='P6510_PORT_CD', P_MFST_TYPE_ITEM='P6510_MFST_TYPE',
                                           P_MFST_NBR_ITEM='P6510_MFST_NBR', P_MFST_DT_ITEM='P6510_MFST_DT',
                                           P_AGENT_ITEM='P6510_SHPG_AGNT_NBR'),
     [('D', 'مسلسل البوليصة', 'NUMBER'), ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2'), ('OWNER_NAME', 'مالك البوليصة', 'VARCHAR2'),
      ('BL_CNTNRS_QTY', 'عدد الحاويات', 'NUMBER'), ('AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2'),
      ('BL_SHPMT_GNRL_DESC', 'وصف بوليصة', 'VARCHAR2')],
     'EXIT_CNTNR_PERMITS.BL_SEQ.KEY-LISTVAL / LOV_BL_SEQ_BUT -> PU CALL_LOV_BL_SEQ (LOV form LOV_VSSL_BLS: P_PORT_CD, '
     'P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_SHPG_AGNT_NBR; :GLOBAL.BL_SEQ; BL_SHPMT_GNRL_DESC = Additional Output; bound '
     'to the P6510_ manifest items)'),
    ('LOV_EXIT_CNTNR_PERMIT_STATUS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='EXIT_CNTNR_PERMIT_STATUS'), None,
     'EXIT_CNTNR_PERMITS.STA_CD (CGDV$POPULATE_DYNAMIC_LISTS: CG_REF_CODES domain EXIT_CNTNR_PERMIT_STATUS)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_SHPG_AGNTS', 'LOV_MFST_TYPES', 'LOV_CNTNR_TYPES']

MESSAGES = [  # ON-ERROR texts of the constraints of the tables written here; name, text, source (ORA code)
    ('EC_PK', cic_amsg.msg_get_text(6, 'Row exists already with same <p1>', 'رمز الجمرك,رقم التصريح,تاريخ التصريح'),
     'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
    ('ECD_PK', cic_amsg.msg_get_text(6, 'Row exists already with same <p1>', 'PORT_CD,PERMIT_NBR,PERMIT_DT,PRCSD_ITEM_'),
     'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
    ('EC_VMFSTS_FK', cic_amsg.msg_get_text(13, C13, 'رقم المانفيست'), 'EXIT_CNTNR_PERMITS.ON-ERROR (ORA-02291)'),
    ('EC_PC_FK', cic_amsg.msg_get_text(13, C13, 'PORT_CNTRCTR_CD'), 'EXIT_CNTNR_PERMITS.ON-ERROR (ORA-02291)'),
    ('EC_FP_FK', cic_amsg.msg_get_text(13, C13, 'FRGN_PORT_TYPE_CD,FRGN_PORT_CD,CTRY_CD'), 'EXIT_CNTNR_PERMITS.ON-ERROR (ORA-02291)'),
    ('CD_EC_FK', cic_amsg.msg_get_text(5, C5, 'Exit Cntnr Permit', 'Exit Cntnr Details'), 'EXIT_CNTNR_PERMITS.ON-ERROR (ORA-02292)'),
    ('CD_EC_FK', cic_amsg.msg_get_text(13, C13, 'Ec Permit Dt,Ec Port Cd,Ec Permit Nbr'), 'EXIT_CNTNR_DETAILS.ON-ERROR (ORA-02291)'),
    ('CD_CNTT_FK', cic_amsg.msg_get_text(13, C13, 'نوع الحاوية'), 'EXIT_CNTNR_DETAILS.ON-ERROR (ORA-02291)'),
]

# ----------------------------------------------------------------------------- page 6510
R_EC, R_CD = '6510:plug:EXIT_CNTNR_PERMITS', '6510:plug:EXIT_CNTNR_DETAILS'

HIJRI = '&P6510_HIJRI_DATE_FORMAT.'

RO_PORT = ':P0_PAGE_PK IS NOT NULL OR NVL(:P_CURR_PORT_CD, 99) <> 99'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
PERMIT_ITEMS = [
    (R_EC, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P6510_PORT_NAME', read_only=RO_PORT,
          src='EXIT_CNTNR_PERMITS.PORT_CD (WHEN-CREATE-RECORD: :PARAMETER.P_CURR_PORT_CD; CGFK LOV on VSSL_MFSTS / PORT_CD2 '
              '-> LOV_SD_PORTS, the manifest keys come from the manifest Popup LOV - spec D2; entrable only for port 99)')),
    (R_EC, 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 4,
     dict(src='EXIT_CNTNR_PERMITS.PORT_NAME (non-database; POST-QUERY / Additional Output of PORT_CD)')),
    (R_EC, 'PERMIT_NBR', 'PERMIT_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم التصريح', 'NUMBER', False, 2,
     dict(send=True, src='EXIT_CNTNR_PERMITS.PERMIT_NBR (set by PRE-INSERT: MAX + 1 in the fiscal year; KEY-EXEQRY NULL - the '
                         'permit is found on the search page)')),
    (R_EC, 'PERMIT_DT', 'PERMIT_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ التصريح', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='EXIT_CNTNR_PERMITS.PERMIT_DT (Hijri, query only; WHEN-CREATE-RECORD: today)')),
    (R_EC, 'STA_CD', 'STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة التصريح', 'NUMBER', False, 2,
     dict(lov='LOV_EXIT_CNTNR_PERMIT_STATUS', default='1', send=True,
          src='EXIT_CNTNR_PERMITS.STA_CD (list item, Required, InitializeValue 1, CG_REF_CODES EXIT_CNTNR_PERMIT_STATUS; '
              'set by EXEC_FUNS - spec D4)')),
    (R_EC, 'CNTNR_COUNTS', 'CNTNR_COUNTS', 'NATIVE_NUMBER_FIELD', 'عدد الحاويات', 'NUMBER', True, 2,
     dict(maxlen=5, req=True, src='EXIT_CNTNR_PERMITS.CNTNR_COUNTS (checked by CD_ACCEPT)')),
    (R_EC, 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_POPUP_LOV', 'وكيل الشحن', 'NUMBER', False, 2,
     dict(maxlen=5, lov='LOV_SHPG_AGNTS', manual=True, req_label=True, outputs='AGNT_ARBC_NAME:P6510_SHPG_AGNT_NAME',
          src='EXIT_CNTNR_PERMITS.SHPG_AGNT_NBR (KEY-LISTVAL / LOV_BUT_SHP -> PU CALL_AGNTS_LOV, LOV form LOV_SHPG_AGNTS '
              'P_AGENT_TYPE 9 / P_AGENT_STATUS 2; WHEN-VALIDATE-ITEM name = Additional Output)')),
    (R_EC, 'SHPG_AGNT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم وكيل الشحن', None, False, 6,
     dict(src='EXIT_CNTNR_PERMITS.SHPG_AGNT_NAME (non-database, SHPG_AGNTS.AGNT_ARBC_NAME)')),
    (R_EC, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_SELECT_LIST', 'نوع المانفيست', 'NUMBER', True, 3,
     dict(lov='LOV_MFST_TYPES', lov_null='NO', default='2', req_label=True,
          src='EXIT_CNTNR_PERMITS.MFST_TYPE (list item, Required, InitializeValue 2, CG_REF_CODES MFST_TYPES)')),
    (R_EC, 'MFST_NBR', 'MFST_NBR', 'NATIVE_POPUP_LOV', 'رقم المانفيست', 'NUMBER', False, 2,
     dict(maxlen=7, lov='SPSS6510_MANIFEST_NUMBERS', req_label=True, cascade='P6510_PORT_CD,P6510_MFST_TYPE',
          outputs='MFST_DT:P6510_MFST_DT,VSSL_ARBC_NAME:P6510_SHIP_NAME,DPTR_DT:P6510_DPTR_DT',
          src='EXIT_CNTNR_PERMITS.MFST_NBR (KEY-LISTVAL / LOV_MFST_BUT / KEY-NEXT-ITEM -> PU CALL_MFSTS_LOV = Popup LOV; the '
              'number repeats every year: no manual entry; WHEN-VALIDATE-ITEM CGFK check, KEY-NEXT-ITEM 18-570)')),
    (R_EC, 'MFST_DT', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ المانفيست', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='EXIT_CNTNR_PERMITS.MFST_DT (Hijri, query only; :GLOBAL.MFST_DT of the LOV form)')),
    (R_EC, 'SHIP_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الباخرة', None, False, 3,
     dict(src='EXIT_CNTNR_PERMITS.SHIP_NAME (non-database, VSSL_MFSTS.VSSL_ARBC_NAME)')),
    (R_EC, 'DPTR_DT', None, 'NATIVE_DISPLAY_ONLY', 'تاريخ المغادرة', None, False, 2,
     dict(src='EXIT_CNTNR_PERMITS.DPTR_DT (non-database, VSSL_MFSTS.DPTR_DT as Hijri text)')),
    (R_EC, 'BL_SEQ', 'BL_SEQ', 'NATIVE_POPUP_LOV', 'رقم البوليصة', 'NUMBER', True, 2,
     dict(maxlen=10, lov='SPSS6510_MANIFEST_BLS', manual=True,
          cascade='P6510_PORT_CD,P6510_MFST_TYPE,P6510_MFST_NBR,P6510_MFST_DT,P6510_SHPG_AGNT_NBR',
          outputs='BL_SHPMT_GNRL_DESC:P6510_BL_SHPMT_GNRL_DESC',
          src='EXIT_CNTNR_PERMITS.BL_SEQ (KEY-LISTVAL / LOV_BL_SEQ_BUT -> PU CALL_LOV_BL_SEQ, LOV form LOV_VSSL_BLS; the '
              'containers of the BL = process BL_SEQ CONTAINERS after the save - spec D3)')),
    (R_EC, 'BL_SHPMT_GNRL_DESC', None, 'NATIVE_DISPLAY_ONLY', 'وصف بوليصة', None, False, 10,
     dict(src='EXIT_CNTNR_PERMITS.BL_SHPMT_GNRL_DESC (non-database, VSSL_BLS.BL_SHPMT_GNRL_DESC)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_EC, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'EXIT_CNTNR_PERMITS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_EC, 'BL_SEQ_QUERIED', None, None, 'N', None,
     'BL_SEQ of the saved permit (set by POST-QUERY): the containers of a BL are added only when BL_SEQ was chosen anew'),
    (R_EC, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_EC, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of the function (none in PU EXEC_FUNS)'),
    (R_EC, 'CALL_URL', None, None, 'N', None, 'URL of the report of CD_PRINT (FOS SPSS6510.CALL_FUNCTION)'),
    (R_EC, 'CALL_TARGET', None, None, 'N', None, 'how to open P6510_CALL_URL (SUBMIT / _blank / NONE)'),
    (R_EC, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS (Forms COMMIT message)'),
    (R_EC, 'BL_MESSAGE', None, None, 'N', None, "Str.DispAlert('عدد الحاويات بالبوليصة ' || :GLOBAL.BL_CNTNRS_QTY) of PU CALL_LOV_BL_SEQ"),
    (R_EC, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS6510.ADJ_FUNS)'),
    (R_EC, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_EC, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_EC, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]

PERSISTENT_HIDDEN = set()

# editable grid EXIT_CNTNR_DETAILS of the permit P0_PAGE_PK (Designer joins PORT_CD / PERMIT_NBR / PERMIT_DT)
CD_SQL = '\n'.join([
    '-- block EXIT_CNTNR_DETAILS of the current permit (POST-QUERY: entry port name, container type). Column aliases =',
    '-- the Forms item names. No block ORDER BY.',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.prcsd_item_seq, x.cntnr_mrk, x.cntnr_type_cd, ct.cntnr_type, x.out_cntnr_seq,',
    '       x.entry_port_cd, sdp.port_name AS entry_port_name, FORMS_APX.HIJRI_TEXT(x.entry_dt) AS entry_dt',
    '  FROM exit_cntnr_details x, exit_cntnr_permits ec, cntnr_types ct, sd_ports sdp',
    ' WHERE ec.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND x.port_cd = ec.port_cd AND x.permit_nbr = ec.permit_nbr AND x.permit_dt = ec.permit_dt',
    '   AND ct.cntnr_type_cd (+) = x.cntnr_type_cd',
    '   AND sdp.port_cd (+) = x.entry_port_cd'])

S_ = 'Source: SPSS6510.EXIT_CNTNR_DETAILS.'

CD_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (grid key)'),
    dict(name='PRCSD_ITEM_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل',
         comment=S_ + 'PRCSD_ITEM_SEQ (query only; PRE-INSERT: MAX + 1 of the permit)'),
    dict(name='CNTNR_MRK', kind='TEXT', data_type='VARCHAR2', heading='رقم الحاوية', req=True, maxlen=25,
         comment=S_ + 'CNTNR_MRK (Required; WHEN-VALIDATE-ITEM: 4 letters, a blank, digits)'),
    dict(name='CNTNR_TYPE_CD', kind='POPUP', data_type='NUMBER', heading='رمز نوع الحاوية', req=True, maxlen=3,
         lov='LOV_CNTNR_TYPES', outputs='CNTNR_TYPE:CNTNR_TYPE',
         comment=S_ + 'CNTNR_TYPE_CD (not on the canvas; CNTNR_TYPE Required, KEY-LISTVAL / CNTNR_TYPE_BUT LOV form '
                      'LOV_CNTNR_TYPES = Popup LOV on the code - spec D6)'),
    dict(name='CNTNR_TYPE', kind='OUTPUT', data_type='VARCHAR2', heading='نوع الحاوية', query_only=True,
         comment=S_ + 'CNTNR_TYPE (non-database, CNTNR_TYPES.CNTNR_TYPE; Additional Output of CNTNR_TYPE_CD)'),
    dict(name='OUT_CNTNR_SEQ', kind='HIDDEN', data_type='NUMBER',
         comment=S_ + 'OUT_CNTNR_SEQ (not on the canvas; VSSL_CNTNRS.CNTNR_SEQ of the BL containers)'),
    dict(name='ENTRY_PORT_CD', kind='POPUP', data_type='NUMBER', heading='جمرك اخر دخول', maxlen=4, lov='LOV_SD_PORTS',
         outputs='PORT_NAME:ENTRY_PORT_NAME',
         comment=S_ + 'ENTRY_PORT_CD (not on the canvas; ENTRY_PORT_NAME / LOV_PORT_BUT LOV form LOV_SD_PORTS = Popup LOV)'),
    dict(name='ENTRY_PORT_NAME', kind='OUTPUT', data_type='VARCHAR2', heading='جمرك اخر دخول', query_only=True,
         comment=S_ + 'ENTRY_PORT_NAME (non-database, SD_PORTS.PORT_NAME; Additional Output of ENTRY_PORT_CD)'),
    dict(name='ENTRY_DT', kind='TEXT', data_type='VARCHAR2', heading='تاريخ اخر دخول', maxlen=10,
         comment=S_ + 'ENTRY_DT (Hijri date as text; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE)'),
]

CD_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')"

GRID_VALIDATIONS = (
    _required(R_CD, 'EXIT_CNTNR_DETAILS', [('CNTNR_MRK', 'رقم الحاوية'), ('CNTNR_TYPE_CD', 'نوع الحاوية')], CD_ROW)
    + [(R_CD, 'EXIT_CNTNR_DETAILS CNTNR_MRK VALIDATION', 'CNTNR_MRK',
        'RETURN SPSS6510.CNTNR_MRK_VALIDATION(CNTNR_MRK => :CNTNR_MRK);', CD_ROW,
        'EXIT_CNTNR_DETAILS.CNTNR_MRK.WHEN-VALIDATE-ITEM'),
       (R_CD, 'EXIT_CNTNR_DETAILS CNTNR_TYPE_CD VALIDATION', 'CNTNR_TYPE_CD',
        'RETURN SPSS6510.CNTNR_TYPE_CD_VALIDATION(CNTNR_TYPE_CD => :CNTNR_TYPE_CD);', CD_ROW,
        'EXIT_CNTNR_DETAILS.ON-ERROR CD_CNTT_FK / CNTNR_TYPE.KEY-NEXT-ITEM'),
       (R_CD, 'EXIT_CNTNR_DETAILS ENTRY_DT VALIDATION', 'ENTRY_DT',
        'RETURN SPSS6510.ENTRY_DT_VALIDATION(ENTRY_DT => :ENTRY_DT);', CD_ROW,
        'EXIT_CNTNR_DETAILS.ENTRY_DT.WHEN-VALIDATE-ITEM (Hijri date)')])

CD_SAVE = ('SPSS6510.EXIT_CNTNR_DETAILS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
           'P_PAGE_PK => :P0_PAGE_PK, CNTNR_MRK => :CNTNR_MRK, CNTNR_TYPE_CD => :CNTNR_TYPE_CD, '
           'OUT_CNTNR_SEQ => :OUT_CNTNR_SEQ, ENTRY_PORT_CD => :ENTRY_PORT_CD, ENTRY_DT => :ENTRY_DT);')

GRID = dict(key=R_CD, block='EXIT_CNTNR_DETAILS', title='الحاويات', sql=CD_SQL, cols=CD_COLUMNS,
            ops='i:u:d', uid='651000000210', empty='لا توجد حاويات لهذا التصريح', save=CD_SAVE, seq=30,
            src='SPSS6510.EXIT_CNTNR_DETAILS (base table EXIT_CNTNR_DETAILS, 9 rows, detail of EXIT_CNTNR_PERMITS, '
                'insert / update / delete)')

FORM_DML = "'DML'"   # marker: Process form (NATIVE_FORM_DML)

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"

BL_CHANGED = (":REQUEST IN ('CREATE', 'SAVE') AND :P6510_BL_SEQ IS NOT NULL "
              "AND (:P6510_BL_SEQ_QUERIED IS NULL OR :P6510_BL_SEQ <> :P6510_BL_SEQ_QUERIED)")

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS6510.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of EXIT_CNTNR_PERMITS, URL-safe from page 651001)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P6510_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P6510_MODULE_ID, FORM_NAME => 'SPSS6510');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P6510_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form EXIT_CNTNR_PERMITS', FORM_INIT, None, 'block EXIT_CNTNR_PERMITS fetch', None, R_EC),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS6510.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_PORT_NAME => :P6510_PORT_NAME, '
     'P_SHPG_AGNT_NAME => :P6510_SHPG_AGNT_NAME, P_SHIP_NAME => :P6510_SHIP_NAME, P_DPTR_DT => :P6510_DPTR_DT, '
     'P_BL_SHPMT_GNRL_DESC => :P6510_BL_SHPMT_GNRL_DESC);\n:P6510_BL_SEQ_QUERIED := :P6510_BL_SEQ;',
     ':P6510_ROW_ID IS NOT NULL', 'EXIT_CNTNR_PERMITS.POST-QUERY (BL description, port, agent, vessel, departure date)',
     None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS6510.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P6510_PORT_CD, '
     'P_PORT_NAME => :P6510_PORT_NAME, P_PERMIT_DT => :P6510_PERMIT_DT);',
     ':P6510_ROW_ID IS NULL AND :P6510_PERMIT_DT IS NULL',
     'EXIT_CNTNR_PERMITS.WHEN-CREATE-RECORD (PERMIT_DT today, port of the user)', None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS', ':P6510_ADJ_FUNS := SPSS6510.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK);',
     None, 'PU ADJ_FUNS (allow-list of the side menu)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P6510_MODULE_ID, P_HERO_TITLE => :P6510_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS6510.EXEC_FUNS(FUNCTION_CODE => :P6510_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, '
     'P_MESSAGE => :P6510_FUNCTION_MESSAGE);',
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (data functions; TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P6510_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 10, 'EXIT_CNTNR_PERMITS PRE-INSERT',
     'SPSS6510.PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_PERMIT_NBR => :P6510_PERMIT_NBR);',
     CREATE, 'EXIT_CNTNR_PERMITS.PRE-INSERT (number in the fiscal year)', None, None),
    ('AFTER_SUBMIT', 30, 'EXIT_CNTNR_PERMITS PRE-DELETE', 'SPSS6510.PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK);',
     DELETE_, 'EXIT_CNTNR_PERMITS.KEY-DELREC + CGRI$CHK_EXIT_CNTNR_PERMITS', None, None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML, '%s OR %s OR %s' % (CREATE, SAVE_, DELETE_),
     'block EXIT_CNTNR_PERMITS DML (TOOLBAR.SAVE / KEY-F5 COMMIT, KEY-DELREC)', SAVED, R_EC),
    ('AFTER_SUBMIT', 50, 'P0_PAGE_PK',
     ':P0_PAGE_PK := SPSS6510.PERMIT_PAGE_PK(P_PORT_CD => :P6510_PORT_CD, P_PERMIT_NBR => :P6510_PERMIT_NBR, '
     'P_PERMIT_DT => :P6510_PERMIT_DT);',
     CREATE, 'f345 key of the inserted permit (the record stays current after COMMIT_FORM)', None, None),
    ('AFTER_SUBMIT', 110, 'EXIT_CNTNR_DETAILS - Save Interactive Grid Data', 'IG:' + R_CD,
     ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'",
     'block EXIT_CNTNR_DETAILS DML (PRE-INSERT sequence; TOOLBAR.SAVE COMMIT)', SAVED, None),
    ('AFTER_SUBMIT', 120, 'BL_SEQ CONTAINERS',
     'SPSS6510.BL_SEQ_CONTAINERS(P_PAGE_PK => :P0_PAGE_PK, P_MESSAGE => :P6510_BL_MESSAGE);',
     BL_CHANGED, 'PU CALL_LOV_BL_SEQ (containers of the chosen BL into EXIT_CNTNR_DETAILS + the BL container count) - spec D3',
     '&P6510_BL_MESSAGE.', None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P6510_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

WRITE = ":REQUEST IN ('CREATE', 'SAVE')"

VALIDATIONS = [   # name, item, code, condition, source
    required('MFST_TYPE', 'نوع المانفيست', WRITE, 'EXIT_CNTNR_PERMITS.MFST_TYPE (Required = true)'),
    required('SHPG_AGNT_NBR', 'وكيل الشحن', WRITE, 'EXIT_CNTNR_PERMITS.SHPG_AGNT_NBR (Required inherited from CIC_OLB CGSO$NUMBER_MD)'),
    required('MFST_NBR', 'رقم المانفيست', WRITE, 'EXIT_CNTNR_PERMITS.MFST_NBR (Required inherited from CIC_OLB CGSO$NUMBER_MD)'),
    ('PORT_CD VALIDATION', 'PORT_CD', 'RETURN SPSS6510.PORT_CD_VALIDATION(P_PORT_CD => :P6510_PORT_CD);', WRITE,
     'EXIT_CNTNR_PERMITS.POST-QUERY port lookup'),
    ('SHPG_AGNT_NBR VALIDATION', 'SHPG_AGNT_NBR',
     'RETURN SPSS6510.SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P6510_SHPG_AGNT_NBR);', WRITE,
     'EXIT_CNTNR_PERMITS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM'),
    ('MFST_NBR VALIDATION', 'MFST_NBR',
     'RETURN SPSS6510.MFST_NBR_VALIDATION(P_PORT_CD => :P6510_PORT_CD, P_MFST_TYPE => :P6510_MFST_TYPE, '
     'P_MFST_NBR => :P6510_MFST_NBR, P_MFST_DT => :P6510_MFST_DT);', WRITE,
     'EXIT_CNTNR_PERMITS.MFST_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM (18-570)'),
]

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every permit while the search text is empty (user request 2026-11-26).',
    '-- The form queries every permit on entry (CGBS2$.SET_QRY_ON_ENTRY Y, no WHERE, no ORDER BY; KEY-EXEQRY / KEY-ENTQRY',
    '-- NULL): this page lists them. No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(ec.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               ec.permit_nbr, FORMS_APX.HIJRI_TEXT(ec.permit_dt) AS permit_dt, ec.port_cd, ec.mfst_nbr, ec.bl_seq,',
    '               shag.agnt_arbc_name AS shpg_agnt_name, ec.cntnr_counts, sta.rv_meaning AS sta',
    '          FROM exit_cntnr_permits ec, shpg_agnts shag, cg_ref_codes sta',
    '         WHERE shag.shpg_agnt_nbr (+) = ec.shpg_agnt_nbr',
    "           AND sta.rv_domain (+) = 'EXIT_CNTNR_PERMIT_STATUS' AND sta.rv_low_value (+) = TO_CHAR(ec.sta_cd)) x",
    " WHERE (:P651001_SEARCH IS NULL OR INSTR(UPPER(x.permit_nbr || '|' || x.permit_dt || '|' || x.port_cd || '|' ||",
    "                   x.mfst_nbr || '|' || x.bl_seq || '|' || x.shpg_agnt_name || '|' || x.sta), UPPER(TRIM(:P651001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('PERMIT_NBR', 'رقم التصريح', 'NUMBER', 'link'),
    ('PERMIT_DT', 'تاريخ التصريح', 'VARCHAR2', 'text'), ('PORT_CD', 'رمز الجمرك', 'NUMBER', 'text'),
    ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'text'), ('BL_SEQ', 'رقم البوليصة', 'NUMBER', 'text'),
    ('SHPG_AGNT_NAME', 'وكيل الشحن', 'VARCHAR2', 'text'), ('CNTNR_COUNTS', 'عدد الحاويات', 'NUMBER', 'text'),
    ('STA', 'حالة التصريح', 'VARCHAR2', 'text')]

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

# codes of the side menu (PU ADJ_FUNS / EXEC_FUNS; functions 8677-8681 of module 8676 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['CD_TRNFR2REVIEW', 'CD_REJECT', 'CD_ACCEPT', 'CD_CANCEL ACCEPTANCE', 'CD_PRINT']

CONFIRM_JS = ("if ($v('P6510_CONFIRM_TEXT')) { apex.message.confirm($v('P6510_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("var t = $v('P6510_CALL_TARGET'), u = $v('P6510_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (t === '_blank') { window.open(u, '_blank'); } else if (u) "
               "{ apex.navigation.redirect(u); }")

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('MFST_TYPE LOCK', 'change', ('ITEM', 'P6510_MFST_TYPE'), None, True,
     [dict(action='LOCK', items='P6510_MFST_TYPE')],
     'EXIT_CNTNR_PERMITS.MFST_TYPE Enabled = false inherited from CIC_OLB CGSO$CHAR_ARB_DO (no trigger enables it): '
     'the value stays the InitializeValue 2 / the saved value'),
    ('MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6510_MFST_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS6510.MFST_NBR_VALIDATION(P_PORT_CD => :P6510_PORT_CD, P_MFST_TYPE => :P6510_MFST_TYPE, '
          'P_MFST_NBR => :P6510_MFST_NBR, P_MFST_DT => :P6510_MFST_DT)',
          I('PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT'))],
     'EXIT_CNTNR_PERMITS.MFST_NBR.WHEN-VALIDATE-ITEM (CGFK check) + KEY-NEXT-ITEM (18-570); the manifest values are the '
     'Additional Outputs of the Popup LOV'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P6510_FUNCTION_CODE := '%s';\nSPSS6510.CHECK_FUNCTION(FUNCTION_CODE => '%s', P_PAGE_PK => :P0_PAGE_PK, "
          "P_CONFIRM_TEXT => :P6510_CONFIRM_TEXT);" % (code, code), [], I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules (PU EXEC_FUNS asks no confirm)' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS6510.CALL_FUNCTION(FUNCTION_CODE => :P6510_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, '
          'P_MODULE_ID => :P6510_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
          'P_CALL_URL => :P6510_CALL_URL, P_CALL_TARGET => :P6510_CALL_TARGET);',
          I('FUNCTION_CODE', 'MODULE_ID'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit), PU CALL_REP of CD_PRINT (report SPSS6610)'),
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
-- File        : apex/SPSS6510/f345_spss6510.sql
-- Generated by: Claude Code (scripts/gen_apex_spss6510.py, step 04) from
--               analysis/SPSS6510/SPSS6510_apex_page_spec.md, %s, form SPSS6510 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: native Form region on EXIT_CNTNR_PERMITS
--               (key ROWID, i:u:d) + editable Interactive Grid EXIT_CNTNR_DETAILS (PL/SQL row save), side-menu
--               functions (custom events, EXECUTE_FUNCTION), one-line calls into package SPSS6510 (version 001),
--               FORMS_APX and LOV_APX (031).
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 6510 (main), 651001 (search).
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
        ('p_page_comment', src('SPSS6510.fmb (canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS6510.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-truck" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الشحن البحري</div><div class="cg-hero-t">&P6510_HERO_TITLE.</div>'
            '<div class="cg-hero-d">تصاريح خروج الحاويات الفارغة على مانفيست الصادر وحاوياتها</div></div></div></div>')
    nid('6510:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('6510:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('EXIT_CNTNR_PERMITS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS6510.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_EC, 'تصريح خروج حاويات فارغة', 'EXIT_CNTNR_PERMITS', 10, 'EXIT_CNTNR_PERMITS', 'i:u:d',
                        'SPSS6510.EXIT_CNTNR_PERMITS (master, single record, base table EXIT_CNTNR_PERMITS, insert / update / '
                        'delete; key mode ROWID) / spec 3'))
    g = GRID
    nid(g['key'], 1)
    A(call('create_page_plug', [
        ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])),
        ('p_query_type', q('SQL')), ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        # only with a saved permit (Forms: no detail rows without the master record, ON-ERROR 41106)
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_plug_comment', src(g['src'] + ' / spec 3; shown only with a saved permit (P0_PAGE_PK)'))]))
    P_.extend(grid_row_columns(g['key']))
    for i, c in enumerate(g['cols']):
        A(grid_column(g['key'], c, (i + 3) * 10))
    P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                            [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], 9))
    nid('6510:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('6510:branch:STAY')), ('p_branch_name', q('SPSS6510 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:6510:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the permit after COMMIT (P0_PAGE_PK kept) / spec 8'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in PERMIT_ITEMS:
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
        key = '6510:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_tabular_form_region_id', ref(rk)), ('p_validation_name', q(name)),
            ('p_validation_sequence', str(100 + n * 10)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
            ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS6510.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)')
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '6510:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS6510 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS6510 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        elif code.startswith('IG:'):
            A(process(key, seq, point, name, None, cond, 'SPSS6510 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS6510 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('CALL_FUNCTION: the report link of CD_PRINT opens in a new tab (as SPSS4200 PRINT_REQ)')
    return block('application/pages/page_06510', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS6510 query on entry (CGBS2$.SET_QRY_ON_ENTRY) of EXIT_CNTNR_PERMITS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('تصاريح خروج الحاويات الفارغة')),
        ('p_region_name', q('EXIT_CNTNR_PERMITS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('EXIT_CNTNR_PERMITS query criteria (Forms query on entry) as one search text / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='EXIT_CNTNR_PERMITS_SEARCH', title='التصاريح', seq=20, uid='651001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL, items='P651001_SEARCH', cols=SEARCH_COLUMNS,
             src='EXIT_CNTNR_PERMITS (every permit, as the query on entry of the form); one search text over all columns')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:6510:&SESSION.::&DEBUG.:6510:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P651001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: EXIT_CNTNR_PERMITS query criteria (PERMIT_NBR, PERMIT_DT, MFST_NBR ...) as one text')))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of EXIT_CNTNR_PERMITS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS6510 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'EXIT_CNTNR_PERMITS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P651001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'EXIT_CNTNR_PERMITS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P651001_SEARCH'))], refresh],
             'EXIT_CNTNR_PERMITS new search criteria / spec 3')]:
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS6510', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS6510', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
