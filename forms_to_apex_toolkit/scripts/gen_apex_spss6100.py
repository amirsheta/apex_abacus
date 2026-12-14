# -*- coding: utf-8 -*-
"""
gen_apex_spss6100.py - step 04: APEX 21.2 component export of SPSS6100 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS6100 (maintenance of open and left bills of lading of an inward manifest): the manifest VSSL_MFSTS (MFST_TYPE 1,
query only, chosen by PORT_CD / MFST_NBR), the BL domain BLS_DOMAIN, its BLs VSSL_BLS (7 rows, only INCLUDE_FLAG is
entrable: the BLs to act on), the action SEA_BL_ACTNS entered once for every ticked BL and its report SEA_BL_ACTN_RPTS,
plus the side-menu functions CD5_BL_CNTNRS, CD10_BL_ITEMS, CD15_BL_ACTNS, CD20_BL_DLVRY, CD30_BL_CHK_ALL, TRNFR_TO_LEFT
and CONFIRM_TRNFR_TO_LEFT. Layout: page 6100 = hero + fetch-only Form region VSSL_MFSTS + Region Display Selector
(user rule 2026-12-02) with the editable Interactive Grid VSSL_BLS (ticks kept in the collection SPSS6100_SELECTED_BLS),
the Static regions SEA_BL_ACTNS / SEA_BL_ACTN_RPTS (new action, saved by SPSS6100.SAVE_ACTION) and the read-only grid
of the actions taken. Search page 610001 = LOV form LOV_VSSL_MFSTS (page 0 SEARCH); MFST_NBR also keeps the Popup LOV.
Cloned from scripts/gen_apex_spss4300.py (shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS6100/SPSS6100_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS6100/f345_spss6100.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS6100/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss6100.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-08', '20261208000000'
FORM = 'SPSS6100'
PG, PG_SEARCH = 6100, 610001
PI = 'P6100_'
SHARED_BASE = 86100                # SPSS forms: 8 + form number
TITLE = 'صيانة البوالص المفتحة والمتروكة'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

import os, re, sys, json, glob

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS6100_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P6100_PORT_CD',
                                               P_MFST_TYPE_ITEM='P6100_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'), ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'VSSL_MFSTS.MFST_NBR.KEY-LISTVAL / VSSL_BLS_LOV_BUT -> PU CALL_MFSTS_LOV (LOV form LOV_VSSL_MFSTS: P_PORT_CD, '
     'P_MFST_TYPE 1, P_MFST_NBR; :GLOBAL.MFST_NBR / MFST_DT; bound to P6100_PORT_CD / P6100_MFST_TYPE)'),
    ('SPSS6100_ACTION_TYPES', lov_apx.call('LOV_SEA_ACTION_TYPES', P_BL_DOMAIN_ITEM='P6100_BLS_DOMAIN'),
     [('D', 'وصف الاجراء', 'VARCHAR2'), ('ACTN_CD', 'رمز', 'NUMBER')],
     'SEA_BL_ACTNS.ACTN_CD.KEY-LISTVAL / ACTN_CD2 -> PU CALL_ACTN_TYPES_LOV (LOV form LOV_SEA_ACTN_TYPES: P_STATUS 1, '
     'P_BL_DOMAIN; :GLOBAL.ACTN_CD / ACTN_DESC; bound to P6100_BLS_DOMAIN)'),
    ('SPSS6100_REPORT_TYPES', lov_apx.call('LOV_SEA_REPORT_TYPES', P_BL_DOMAIN_ITEM='P6100_BLS_DOMAIN'),
     [('D', 'نوع التقرير / المحضر', 'VARCHAR2'), ('RPT_TYPE_CD', 'رمز', 'NUMBER')],
     'SEA_BL_ACTN_RPTS.RPT_TYPE_CD.KEY-LISTVAL / RPT_TYPE_CD2 -> PU CALL_RPT_TYPES_LOV (LOV form LOV_SEA_RPT_TYPES: '
     'P_STATUS 1, P_BL_DOMAIN; :GLOBAL.RPT_TYPE_CD / RPT_TYPE_DESC; bound to P6100_BLS_DOMAIN)'),
    ('LOV_LEFT_MAINT_DOMAIN', lov_apx.call('REFERENCE_CODES', P_DOMAIN='LEFT_MAINT_DOMAIN'), None,
     'VSSL_MFSTS.BLS_DOMAIN (CGDV$POPULATE_DYNAMIC_LISTS: CG_REF_CODES LEFT_MAINT_DOMAIN)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_MFST_TYPES', 'LOV_MFST_STATUS', 'LOV_YES_NO', 'LOV_RESPONSIBLE_COMMET']

MESSAGES = [  # ON-ERROR texts of the constraints of the tables written here; name, text, source (ORA code)
    ('SBA_VB_FK', cic_amsg.msg_get_text(13, C13, 'نوع المانفيست,تاريخ المانفيست,مسلسل البوليصة,رقم '),
     'SEA_BL_ACTNS.ON-ERROR (ORA-02291)'),
    ('SBA_SBAR_FK', 'لا يوجد محضر بهذا الرقم', 'SEA_BL_ACTNS.ON-ERROR (ORA-02291)'),
    ('SBA_SBACT_FK', 'لا يوجد اجراء بهذا الرمز', 'SEA_BL_ACTNS.ON-ERROR (ORA-02291)'),
    ('SBAR_SRT_FK', 'لا يوجد تقرير أو محضر بهذا الرمز', 'SEA_BL_ACTN_RPTS.ON-ERROR (ORA-02291)'),
    ('SBAR_SDP_FK', 'رمز الجمرك غير صحيح', 'SEA_BL_ACTN_RPTS.ON-ERROR (ORA-02291)'),
    ('SBAR_BR_FK', 'لم يصدر ايصال بهذا الرقم من هذا البنك', 'SEA_BL_ACTN_RPTS.ON-ERROR (ORA-02291)'),
]

# ----------------------------------------------------------------------------- page 6100
R_MFST, R_RDS = '6100:plug:VSSL_MFSTS', '6100:plug:DETAILS'
R_BLS, R_ACT, R_RPT, R_HIST = ('6100:plug:VSSL_BLS', '6100:plug:SEA_BL_ACTNS', '6100:plug:SEA_BL_ACTN_RPTS',
                               '6100:plug:SEA_BL_ACTNS_HISTORY')

HIJRI = '&P6100_HIJRI_DATE_FORMAT.'
RO_PORT = ':P0_PAGE_PK IS NOT NULL OR NVL(:P_CURR_PORT_CD, 99) <> 99'
ACTIONS = 'SPSS6100.ACTIONS_ALLOWED(P_BLS_DOMAIN => :P6100_BLS_DOMAIN)'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
MANIFEST_ITEMS = [
    (R_MFST, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمــــز الجمرك', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P6100_PORT_NAME', read_only=RO_PORT,
          src='VSSL_MFSTS.PORT_CD (WHEN-NEW-RECORD-INSTANCE: P_CURR_PORT_CD, entrable only for NULL / 99; WHEN-VALIDATE-ITEM 18-200)')),
    (R_MFST, 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 3,
     dict(src='VSSL_MFSTS.PORT_NAME (non-database; CGFK VM_SDP_FK = Additional Output of PORT_CD)')),
    (R_MFST, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_DISPLAY_ONLY', 'النوع', 'NUMBER', False, 3,
     dict(lov='LOV_MFST_TYPES', default='1', send=True,
          src='VSSL_MFSTS.MFST_TYPE (not on a canvas; 1 by WHEN-NEW-FORM-INSTANCE / PRE-QUERY: inward manifests only)')),
    (R_MFST, 'BLS_DOMAIN', None, 'NATIVE_SELECT_LIST', 'عــرض  بوالص', None, False, 4,
     dict(lov='LOV_LEFT_MAINT_DOMAIN', lov_null='NO', default='9',  # :GLOBAL.BLS_DOMAIN 9, not the Forms InitializeValue 1 (user 2026-12-14)
          persistent=True,
          src='VSSL_MFSTS.BLS_DOMAIN (non-database list item, :GLOBAL.BLS_DOMAIN 9 at start; WHEN-VALIDATE-ITEM '
              'SET_REQ_BLS_QRY + re-query of the BLs; Per Session: kept across the redirects)')),
    (R_MFST, 'MFST_NBR', 'MFST_NBR', 'NATIVE_POPUP_LOV', 'رقـم المانفيست', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=7, lov='SPSS6100_MANIFEST_NUMBERS', cascade='P6100_PORT_CD', outputs='MFST_DT:P6100_MFST_DT',
          read_only=RECORD,
          src='VSSL_MFSTS.MFST_NBR (Required; KEY-LISTVAL / VSSL_BLS_LOV_BUT LOV form LOV_VSSL_MFSTS = Popup LOV, the number '
              'repeats every year: no manual entry; KEY-NEXT-ITEM 18-570 + EXECUTE_QUERY)')),
    (R_MFST, 'MFST_DT', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تـــــــــــــاريخه', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='VSSL_MFSTS.MFST_DT (Hijri; :GLOBAL.MFST_DT of the LOV form = Additional Output)')),
    (R_MFST, 'MFST_STG_CD', 'MFST_STG_CD', 'NATIVE_DISPLAY_ONLY', 'حالـة المانفيست', 'NUMBER', False, 4,
     dict(lov='LOV_MFST_STATUS', src='VSSL_MFSTS.MFST_STG_CD (list item MFST_STATUS, query only)')),
    (R_MFST, 'SHIP_CD2', 'SHIP_CD', 'NATIVE_DISPLAY_ONLY', 'الباخــــــــــــرة', 'NUMBER', True, 2,
     dict(src='VSSL_MFSTS.SHIP_CD2 (column SHIP_CD, query only)')),
    (R_MFST, 'VSSL_ARBC_NAME2', None, 'NATIVE_DISPLAY_ONLY', 'اسم الباخرة', None, False, 4,
     dict(src='VSSL_MFSTS.VSSL_ARBC_NAME2 (non-database, CGFK VM_SHP_FK: POST-QUERY)')),
    (R_MFST, 'SHPG_AGNT_NBR2', 'SHPG_AGNT_NBR', 'NATIVE_DISPLAY_ONLY', 'الوكيـل الملاحي', 'NUMBER', False, 2,
     dict(src='VSSL_MFSTS.SHPG_AGNT_NBR2 (column SHPG_AGNT_NBR, query only)')),
    (R_MFST, 'AGNT_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الوكيل', None, False, 4,
     dict(src='VSSL_MFSTS.AGNT_ARBC_NAME (non-database, CGFK VM_SHAG_FK: POST-QUERY)')),
    (R_MFST, 'VYG_NBR', 'VYG_NBR', 'NATIVE_DISPLAY_ONLY', 'رقــــــم الرحلة', 'VARCHAR2', True, 4,
     dict(src='VSSL_MFSTS.VYG_NBR (query only)')),
    (R_MFST, 'ARRVL_DT', 'ARRVL_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الوصول', 'DATE', False, 4,
     dict(mask=HIJRI, src='VSSL_MFSTS.ARRVL_DT (Hijri, query only)')),
    (R_MFST, 'UNLD_DT', 'UNLD_DT', 'NATIVE_DISPLAY_ONLY', 'تــــاريخ التفريغ', 'DATE', False, 4,
     dict(mask=HIJRI, src='VSSL_MFSTS.UNLD_DT (Hijri, query only)')),
]

ACTION_ITEMS = [
    (R_ACT, 'ACTN_CD', None, 'NATIVE_POPUP_LOV', 'نــــوع الأجراء', None, True, 2,
     dict(req_label=True, maxlen=3, lov='SPSS6100_ACTION_TYPES', manual=True, cascade='P6100_BLS_DOMAIN',
          outputs='D:P6100_ACTN_DESC',
          src='SEA_BL_ACTNS.ACTN_CD (Required; KEY-LISTVAL / ACTN_CD2 LOV form LOV_SEA_ACTN_TYPES = Popup LOV, a unique '
              'code: manual entry - 13 / 14 of domain 1 are not in the LOV form; WHEN-VALIDATE-ITEM 18-600)')),
    (R_ACT, 'ACTN_DESC', None, 'NATIVE_TEXT_FIELD', 'وصف الاجراء', None, False, 4,
     dict(src='SEA_BL_ACTNS.ACTN_DESC (non-database, :GLOBAL.ACTN_DESC = Additional Output of ACTN_CD)')),
    (R_ACT, 'ACTN_RSN', None, 'NATIVE_TEXT_FIELD', 'سبـــب الأجراء', None, False, 6,
     dict(maxlen=100, src='SEA_BL_ACTNS.ACTN_RSN')),
    (R_ACT, 'ACTN_NOTE', None, 'NATIVE_TEXTAREA', 'ملاحظــــــــــات', None, True, 12,
     dict(maxlen=300, src='SEA_BL_ACTNS.ACTN_NOTE')),
]

REPORT_ITEMS = [
    (R_RPT, 'RPT_TYPE_CD', None, 'NATIVE_POPUP_LOV', 'نـــوع المحضر', None, True, 2,
     dict(maxlen=4, lov='SPSS6100_REPORT_TYPES', manual=True, cascade='P6100_BLS_DOMAIN', outputs='D:P6100_RPT_TYPE_DESC',
          src='SEA_BL_ACTN_RPTS.RPT_TYPE_CD (Required when the action needs a report - PU VALIDATE_RPT 18-595; KEY-LISTVAL '
              '/ RPT_TYPE_CD2 LOV form LOV_SEA_RPT_TYPES = Popup LOV; WHEN-VALIDATE-ITEM 18-11 / 18-605)')),
    (R_RPT, 'RPT_TYPE_DESC', None, 'NATIVE_TEXT_FIELD', 'وصف المحضر', None, False, 4,
     dict(src='SEA_BL_ACTN_RPTS.RPT_TYPE_DESC (non-database, :GLOBAL.RPT_TYPE_DESC = Additional Output of RPT_TYPE_CD)')),
    (R_RPT, 'RPT_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخه', None, False, 2,
     dict(mask=HIJRI, hijri=True, maxlen=10,
          src='SEA_BL_ACTN_RPTS.RPT_DT (Hijri; WHEN-NEW-ITEM-INSTANCE / PRE-INSERT: today)')),
    (R_RPT, 'RESPONS_COMMTE_CD', None, 'NATIVE_SELECT_LIST', 'جهـــة الاصدار', None, False, 4,
     dict(lov='LOV_RESPONSIBLE_COMMET', lov_null='NO', default='1',
          src='SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD (list item RESPONSIBLE_COMMET, Required, InitializeValue 1; set by the '
              'action / report type)')),
    (R_RPT, 'REF_NBR', None, 'NATIVE_TEXT_FIELD', 'رقـــــــم البيان', None, True, 3,
     dict(maxlen=15, src='SEA_BL_ACTN_RPTS.REF_NBR (prompt and Required set by ACTN_CD - one label here, spec D6)')),
    (R_RPT, 'REF_DT', None, 'NATIVE_TEXT_FIELD', 'تــــــــــــــاريخه', None, False, 3,
     dict(mask=HIJRI, hijri=True, maxlen=10, src='SEA_BL_ACTN_RPTS.REF_DT (Hijri; Required with REF_NBR)')),
    (R_RPT, 'RPT_NOTE', None, 'NATIVE_TEXTAREA', 'ملاحظـــــــــــات', None, True, 12,
     dict(maxlen=1000, src='SEA_BL_ACTN_RPTS.RPT_NOTE')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_MFST, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_MFSTS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_MFST, 'BL_ROW_ID', None, None, 'N', None,
     'the current VSSL_BLS record (ROWID of the row selected in the grid; functions CD5 / CD10 / CD15 / CD20)'),
    (R_MFST, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_MFST, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of the function (none in PU EXEC_FUNS)'),
    (R_MFST, 'CALL_URL', None, None, 'N', None, 'URL of the list dialog of a function (FOS SPSS6100.CALL_FUNCTION)'),
    (R_MFST, 'CALL_TARGET', None, None, 'N', None, 'how to open P6100_CALL_URL (SUBMIT / DIALOG / NONE)'),
    (R_MFST, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS / SAVE_ACTION (Forms 18-159)'),
    (R_MFST, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS6100.ADJ_FUNS)'),
    (R_MFST, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_MFST, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_MFST, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]

PERSISTENT_HIDDEN = set()

# editable grid VSSL_BLS of the open manifest and the BL domain (PU SET_REQ_BLS_QRY); INCLUDE_FLAG = member of the
# collection SPSS6100_SELECTED_BLS (Forms: a non-database item of the block records)
BLS_SQL = '\n'.join([
    '-- block VSSL_BLS of the open manifest (relation VB_VM_FK), DEFAULT_WHERE of PU SET_REQ_BLS_QRY by the BL domain',
    '-- P6100_BLS_DOMAIN; INCLUDE_FLAG 1 = the BL is ticked (collection SPSS6100_SELECTED_BLS), 2 = not. POST-QUERY:',
    '-- the owner name (CGFK VB_BO_FK) and the status meaning. Block ORDER BY BL_SEQ (report column sorting).',
    'SELECT ROWIDTOCHAR(vb.ROWID) AS row_id,',
    "       CASE WHEN EXISTS (SELECT 1 FROM apex_collections ac WHERE ac.collection_name = 'SPSS6100_SELECTED_BLS'",
    '                            AND ac.c001 = ROWIDTOCHAR(vb.ROWID)) THEN 1 ELSE 2 END AS include_flag,',
    '       vb.bl_seq, vb.bl_nbr, vb.owner_nbr AS owner_nbr2, bo.owner_name, vb.bl_shpmt_gnrl_desc, vb.bl_tot_items,',
    '       vb.bl_cntnrs_qty, sta.rv_meaning AS bl_sta_cd, vb.ctry_cd',
    '  FROM vssl_bls vb, vssl_mfsts vm, bl_owners bo, cg_ref_codes sta',
    ' WHERE vm.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND vb.port_cd = vm.port_cd AND vb.mfst_type = vm.mfst_type AND vb.mfst_nbr = vm.mfst_nbr AND vb.mfst_dt = vm.mfst_dt',
    '   AND (:P6100_BLS_DOMAIN = 9 OR (NVL(vb.edi_sta_cd, 1) <> 4 AND (',
    '        (:P6100_BLS_DOMAIN = 1 AND vb.bl_sta_cd IN (0, 1, 4)) OR (:P6100_BLS_DOMAIN = 2 AND vb.bl_sta_cd = 4)',
    '        OR (:P6100_BLS_DOMAIN = 3 AND vb.bl_sta_cd = 2) OR (:P6100_BLS_DOMAIN = 4 AND vb.bl_sta_cd = 3)',
    '        OR (:P6100_BLS_DOMAIN = 5 AND vb.bl_sta_cd = 9) OR (:P6100_BLS_DOMAIN = 6 AND vb.bl_sta_cd = 5)',
    '        OR (:P6100_BLS_DOMAIN = 10 AND vb.bl_sta_cd = 36) OR (:P6100_BLS_DOMAIN = 11 AND vb.bl_sta_cd = 37))))',
    '   AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr',
    '   AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr',
    "   AND sta.rv_domain (+) = 'BL_STATUS' AND sta.rv_low_value (+) = TO_CHAR(vb.bl_sta_cd)",
    ' ORDER BY vb.bl_seq'])

S_ = 'Source: SPSS6100.VSSL_BLS.'
RO_FLAG = ':P6100_BLS_DOMAIN IN (6, 9, 10, 11)'

BLS_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (grid key)'),
    dict(name='INCLUDE_FLAG', kind='SELECT', data_type='NUMBER', heading='اختيار', lov='LOV_YES_NO', read_only=RO_FLAG,
         comment=S_ + 'INCLUDE_FLAG (non-database, the BLs PU GET_SELECTED_BLS acts on; Update Allowed = false for the '
                      'domains 6, 9, 10, 11 - BLS_DOMAIN.WHEN-VALIDATE-ITEM; values of LOV_YES_NO: 1 yes, 2 no - spec D3)'),
    dict(name='BL_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل', comment=S_ + 'BL_SEQ (query only)'),
    dict(name='BL_NBR', kind='DISPLAY', data_type='VARCHAR2', heading='الرقم الأصلي', comment=S_ + 'BL_NBR (query only)'),
    dict(name='OWNER_NBR2', kind='DISPLAY', data_type='NUMBER', heading='المالك', comment=S_ + 'OWNER_NBR2 (column OWNER_NBR)'),
    dict(name='OWNER_NAME', kind='DISPLAY', data_type='VARCHAR2', heading='اسم مالك البوليصة',
         comment=S_ + 'OWNER_NAME (non-database, CGFK VB_BO_FK: POST-QUERY)'),
    dict(name='BL_SHPMT_GNRL_DESC', kind='DISPLAY', data_type='VARCHAR2', heading='وصف بضاعة', comment=S_ + 'BL_SHPMT_GNRL_DESC'),
    dict(name='BL_TOT_ITEMS', kind='DISPLAY', data_type='NUMBER', heading='أصناف', comment=S_ + 'BL_TOT_ITEMS'),
    dict(name='BL_CNTNRS_QTY', kind='DISPLAY', data_type='NUMBER', heading='حاويات', comment=S_ + 'BL_CNTNRS_QTY'),
    dict(name='BL_STA_CD', kind='DISPLAY', data_type='VARCHAR2', heading='حالة البوليصة',
         comment=S_ + 'BL_STA_CD (list item BL_STATUS: the meaning is shown; set by the actions on the server)'),
    dict(name='CTRY_CD', kind='DISPLAY', data_type='VARCHAR2', heading='رمز الدولة', comment=S_ + 'CTRY_CD'),
]

BLS_SAVE = 'SPSS6100.VSSL_BLS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, INCLUDE_FLAG => :INCLUDE_FLAG);'

GRID = dict(key=R_BLS, block='VSSL_BLS', title='بوالص المانفيست', sql=BLS_SQL, cols=BLS_COLUMNS,
            ops='u', uid='610000000210', empty='لا توجد بوالص في هذا العرض', save=BLS_SAVE, seq=20,
            src='SPSS6100.VSSL_BLS (base table VSSL_BLS, 7 rows, detail of VSSL_MFSTS, update only: INCLUDE_FLAG is the one '
                'entrable item; the statuses are written by SAVE_ACTION / EXEC_FUNS)')

HIST_SQL = '\n'.join([
    '-- block SEA_BL_ACTNS (WHERE: action types not 10 / 11) of every BL of the open manifest - Forms shows those of',
    '-- the current BL (relation SBA_VB_FK, spec D9). POST-QUERY: the action / report type names. No ORDER BY',
    '-- (read-only list; block ORDER BY ACTN_DT DESC not kept).',
    'SELECT ROWIDTOCHAR(sba.ROWID) AS row_id, sba.bl_seq, sba.actn_cd, sbact.actn_desc,',
    "       TO_CHAR(sba.actn_dt, :GREGORIAN_DATETIME_FORMAT) AS actn_dt, sba.actn_rsn, sba.actn_note, srt.rpt_type_desc,",
    '       sba.rpt_nbr, FORMS_APX.HIJRI_TEXT(sba.rpt_dt) AS rpt_dt, sba.actn_sta_cd',
    '  FROM sea_bl_actns sba, vssl_mfsts vm, sea_bl_actn_types sbact, sea_rpt_types srt',
    ' WHERE vm.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND sba.port_cd = vm.port_cd AND sba.mfst_type = vm.mfst_type AND sba.mfst_nbr = vm.mfst_nbr',
    '   AND sba.mfst_dt = vm.mfst_dt AND sbact.actn_cd = sba.actn_cd AND sba.actn_cd NOT IN (10, 11)',
    '   AND srt.rpt_type_cd (+) = sba.rpt_type_cd'])

HIST_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('BL_SEQ', 'مسلسل البوليصة', 'NUMBER', 'text'), ('ACTN_CD', 'رمز', 'NUMBER', 'text'),
    ('ACTN_DESC', 'نــــوع الأجراء', 'VARCHAR2', 'text'), ('ACTN_DT', 'تــــــــــــــاريخه', 'VARCHAR2', 'text'),
    ('ACTN_RSN', 'سبـــب الأجراء', 'VARCHAR2', 'text'), ('ACTN_NOTE', 'ملاحظــــــــــات', 'VARCHAR2', 'text'),
    ('RPT_TYPE_DESC', 'نـــوع المحضر', 'VARCHAR2', 'text'), ('RPT_NBR', 'رقم المحضر', 'NUMBER', 'text'),
    ('RPT_DT', 'تاريخ المحضر', 'VARCHAR2', 'text'), ('ACTN_STA_CD', 'حالة الإجراء', 'NUMBER', 'text')]

HIST_GRID = dict(key=R_HIST, block='SEA_BL_ACTNS_HISTORY', title='الإجراءات على بوالص المانفيست', seq=50,
                 uid='610000000510', empty='لا توجد إجراءات', sql=HIST_SQL, items='P0_PAGE_PK', cols=HIST_COLUMNS,
                 display=RECORD,
                 src='SPSS6100.SEA_BL_ACTNS (base table SEA_BL_ACTNS, the saved actions: query in Forms; delete of an '
                     'action / update of a report not converted - spec D5)')

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

SAVE_, EXECUTE_QUERY = ":REQUEST = 'SAVE'", ":REQUEST = 'EXECUTE_QUERY'"
SAVE_ACTION = SAVE_ + ' AND :P6100_ACTN_CD IS NOT NULL'

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS6100.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of VSSL_MFSTS)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P6100_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P6100_MODULE_ID, FORM_NAME => 'SPSS6100');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 25, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS6100.WHEN_NEW_FORM_INSTANCE(P_MFST_PORT_CD => :P_MFST_PORT_CD, P_MFST_NBR => :P_MFST_NBR, '
     'P_MFST_DT => :P_MFST_DT, P_PAGE_PK => :P0_PAGE_PK);',
     ':P0_PAGE_PK IS NULL AND :P_MFST_NBR IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT of the caller = the application '
     'items -> EXECUTE_QUERY; spec D2)', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P6100_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form VSSL_MFSTS', FORM_INIT, None, 'block VSSL_MFSTS fetch', None, R_MFST),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS6100.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_PORT_NAME => :P6100_PORT_NAME, '
     'P_VSSL_ARBC_NAME2 => :P6100_VSSL_ARBC_NAME2, P_AGNT_ARBC_NAME => :P6100_AGNT_ARBC_NAME);',
     ':P6100_ROW_ID IS NOT NULL', 'VSSL_MFSTS.POST-QUERY (port, ship and agent names)', None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     ":P6100_MFST_TYPE := 1;\nSPSS6100.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P6100_PORT_CD, "
     'P_PORT_NAME => :P6100_PORT_NAME);',
     ':P6100_ROW_ID IS NULL', 'VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE (port of the user) + MFST_TYPE 1', None, None),
    ('BEFORE_HEADER', 70, 'SELECTED BLS RESET',
     'SPSS6100.SELECTED_BLS_RESET(P_PAGE_PK => :P0_PAGE_PK, P_BLS_DOMAIN => :P6100_BLS_DOMAIN);', None,
     'EXECUTE_QUERY of VSSL_BLS (another manifest / domain: no BL is ticked)', None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS',
     ':P6100_ADJ_FUNS := SPSS6100.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, P_BL_ROW_ID => NULL, P_BLS_DOMAIN => :P6100_BLS_DOMAIN, '
     'P_JOB_ID => :P_JOB_ID, P_CLASS_CD => :P_CLASS_CD);',
     None, 'PU ADJ_FUNS (allow-list of the side menu; the current BL is tested by CHECK_FUNCTION)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P6100_MODULE_ID, P_HERO_TITLE => :P6100_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 2, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS6100.PRE_QUERY(P_PORT_CD => :P6100_PORT_CD, P_MFST_NBR => :P6100_MFST_NBR, P_MFST_DT => :P6100_MFST_DT);',
     EXECUTE_QUERY, 'VSSL_MFSTS.PRE-QUERY / MFST_NBR.KEY-NEXT-ITEM (EXECUTE_QUERY of the chosen manifest)', None, None),
    ('AFTER_SUBMIT', 10, 'VSSL_BLS - Save Interactive Grid Data', 'IG:' + R_BLS, RECORD,
     'block VSSL_BLS: the ticked BLs (INCLUDE_FLAG) kept for SAVE ACTION / EXEC_FUNS', None, None),
    ('AFTER_SUBMIT', 20, 'EXECUTE-FUNCTION',
     'SPSS6100.EXEC_FUNS(FUNCTION_CODE => :P6100_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, P_BLS_DOMAIN => :P6100_BLS_DOMAIN, '
     'P_JOB_ID => :P_JOB_ID, P_CLASS_CD => :P_CLASS_CD, P_ACTN_CD => :P6100_ACTN_CD, P_ACTN_RSN => :P6100_ACTN_RSN, '
     'P_ACTN_NOTE => :P6100_ACTN_NOTE, %s, P_MESSAGE => :P6100_FUNCTION_MESSAGE);' % USERS,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (CD30_BL_CHK_ALL, TRNFR_TO_LEFT, CONFIRM_TRNFR_TO_LEFT)',
     '&P6100_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 30, 'SAVE ACTION',
     'SPSS6100.SAVE_ACTION(P_PAGE_PK => :P0_PAGE_PK, P_BLS_DOMAIN => :P6100_BLS_DOMAIN, P_ACTN_CD => :P6100_ACTN_CD, '
     'P_ACTN_RSN => :P6100_ACTN_RSN, P_ACTN_NOTE => :P6100_ACTN_NOTE, P_RPT_TYPE_CD => :P6100_RPT_TYPE_CD, '
     'P_RPT_DT => :P6100_RPT_DT, P_REF_NBR => :P6100_REF_NBR, P_REF_DT => :P6100_REF_DT, '
     'P_RESPONS_COMMTE_CD => :P6100_RESPONS_COMMTE_CD, P_RPT_NOTE => :P6100_RPT_NOTE, %s, '
     'P_MESSAGE => :P6100_FUNCTION_MESSAGE);' % USERS,
     SAVE_ACTION, 'SEA_BL_ACTNS.ON-INSERT + SAVE_TIMER -> PU SAVE_ALL_SELECTED_BLS, SEA_BL_ACTN_RPTS.PRE-INSERT / DML '
     '(TOOLBAR.SAVE COMMIT)', '&P6100_FUNCTION_MESSAGE.', None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P6100_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

VALIDATIONS = [   # name, item, code, condition, source
    required('PORT_CD', 'رمــــز الجمرك', EXECUTE_QUERY, 'VSSL_MFSTS.PORT_CD (query key)'),
    ('PORT_CD VALIDATION', 'PORT_CD', 'RETURN SPSS6100.PORT_CD_VALIDATION(P_PORT_CD => :P6100_PORT_CD);', EXECUTE_QUERY,
     'VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (18-200)'),
    required('MFST_NBR', 'رقـم المانفيست', EXECUTE_QUERY, 'VSSL_MFSTS.MFST_NBR (Required)'),
    ('MFST_NBR VALIDATION', 'MFST_NBR',
     'RETURN SPSS6100.MFST_NBR_VALIDATION(P_PORT_CD => :P6100_PORT_CD, P_MFST_NBR => :P6100_MFST_NBR, P_MFST_DT => :P6100_MFST_DT);',
     EXECUTE_QUERY, 'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (18-570)'),
    ('ACTN_CD VALIDATION', 'ACTN_CD',
     'RETURN SPSS6100.ACTN_CD_VALIDATION(P_BLS_DOMAIN => :P6100_BLS_DOMAIN, P_ACTN_CD => :P6100_ACTN_CD);',
     SAVE_ACTION, 'SEA_BL_ACTNS.ACTN_CD.WHEN-VALIDATE-ITEM (18-600)'),
    ('RPT_TYPE_CD VALIDATION', 'RPT_TYPE_CD',
     'RETURN SPSS6100.RPT_TYPE_CD_VALIDATION(P_BLS_DOMAIN => :P6100_BLS_DOMAIN, P_ACTN_CD => :P6100_ACTN_CD, '
     'P_RPT_TYPE_CD => :P6100_RPT_TYPE_CD);',
     SAVE_ACTION, 'SEA_BL_ACTN_RPTS.RPT_TYPE_CD.WHEN-VALIDATE-ITEM (18-11 / 18-605)'),
    ('VALIDATE_RPT', 'RPT_TYPE_CD',
     'RETURN SPSS6100.VALIDATE_RPT(P_ACTN_CD => :P6100_ACTN_CD, P_RPT_TYPE_CD => :P6100_RPT_TYPE_CD, '
     'P_REF_NBR => :P6100_REF_NBR, P_REF_DT => :P6100_REF_DT);',
     SAVE_ACTION, 'SEA_BL_ACTNS.PRE-INSERT / PRE-UPDATE -> PU VALIDATE_RPT (18-595, vehicle card) + REF_NBR.WHEN-VALIDATE-ITEM'),
]

GRID_VALIDATIONS = []

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]


SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every manifest while the search text is empty (search page rule).',
    '-- LOV form LOV_VSSL_MFSTS of MFST_NBR.KEY-LISTVAL / VSSL_BLS_LOV_BUT: P_PORT_CD, P_MFST_TYPE 1, P_MFST_NBR of',
    '-- PU CALL_MFSTS_LOV. No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vm.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               vm.mfst_nbr, vm.mfst_year, FORMS_APX.HIJRI_TEXT(vm.mfst_dt) AS mfst_dt, shp.vssl_arbc_name, vm.vyg_nbr,',
    '               FORMS_APX.HIJRI_TEXT(vm.arrvl_dt) AS arrvl_dt, sta.rv_meaning AS mfst_stg',
    '          FROM vssl_mfsts vm, ships shp, cg_ref_codes sta',
    '         WHERE vm.port_cd = NVL(:P610001_P_PORT_CD, vm.port_cd) AND vm.mfst_type = 1',
    '           AND (:P610001_P_MFST_NBR IS NULL OR vm.mfst_nbr = :P610001_P_MFST_NBR)',
    '           AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd',
    "           AND sta.rv_domain (+) = 'MFST_STATUS' AND sta.rv_low_value (+) = TO_CHAR(vm.mfst_stg_cd)) x",
    " WHERE (:P610001_SEARCH IS NULL OR INSTR(UPPER(x.mfst_nbr || '|' || x.mfst_year || '|' || x.mfst_dt || '|' ||",
    "                   x.vssl_arbc_name || '|' || x.vyg_nbr || '|' || x.arrvl_dt || '|' || x.mfst_stg),",
    "                   UPPER(TRIM(:P610001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [   # LOV_VSSL_MFSTS items in canvas order
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'link'),
    ('MFST_YEAR', 'لسنة', 'NUMBER', 'text'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'),
    ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2', 'text'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2', 'text'),
    ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2', 'text'), ('MFST_STG', 'حالة المانفيست', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_MFST_NBR']

SEARCH_PARAMETERS = ('-- MFST_NBR.KEY-LISTVAL / CALL_MFSTS_LOV: Add_Parameter P_PORT_CD / P_MFST_NBR of the manifest\n'
                     ':P610001_P_PORT_CD := :P6100_PORT_CD;\n'
                     ':P610001_P_MFST_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P6100_MFST_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

# codes of the side menu (PU ADJ_FUNS / EXEC_FUNS; TMPLT functions of SPSS6100 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['CD5_BL_CNTNRS', 'CD10_BL_ITEMS', 'CD15_BL_ACTNS', 'CD20_BL_DLVRY', 'CD30_BL_CHK_ALL', 'TRNFR_TO_LEFT',
             'CONFIRM_TRNFR_TO_LEFT']

FUN_ARGS = ('P_PAGE_PK => :P0_PAGE_PK, P_BL_ROW_ID => :P6100_BL_ROW_ID, P_BLS_DOMAIN => :P6100_BLS_DOMAIN, '
            'P_JOB_ID => :P_JOB_ID, P_CLASS_CD => :P_CLASS_CD')

CONFIRM_JS = ("if ($v('P6100_CONFIRM_TEXT')) { apex.message.confirm($v('P6100_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("var t = $v('P6100_CALL_TARGET'), u = $v('P6100_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (u) { apex.navigation.redirect(u); }")

SELECTED_ROW_ID = "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'ROW_ID') : ''"

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6100_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6100.PORT_CD_VALIDATION(P_PORT_CD => :P6100_PORT_CD)', I('PORT_CD'))],
     'VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (18-200; the name is the Additional Output of the Popup LOV)'),
    ('MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6100_MFST_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS6100.MFST_NBR_VALIDATION(P_PORT_CD => :P6100_PORT_CD, P_MFST_NBR => :P6100_MFST_NBR, '
          'P_MFST_DT => :P6100_MFST_DT)', I('PORT_CD', 'MFST_NBR', 'MFST_DT')),
      dict(action='SUBMIT', request='EXECUTE_QUERY')],
     'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (18-570, EXECUTE_QUERY of the manifest)'),
    ('BLS_DOMAIN WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6100_BLS_DOMAIN'), None, False,
     [dict(action='SUBMIT', request='BLS_DOMAIN')],
     'VSSL_MFSTS.BLS_DOMAIN.WHEN-VALIDATE-ITEM (SET_REQ_BLS_QRY + QUERY_BLS_TIMER: the BLs of the domain again)'),
    ('VSSL_BLS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_BLS), None, False,
     [dict(action='SET_VALUE', item='P6100_BL_ROW_ID', js=SELECTED_ROW_ID)],
     'VSSL_BLS current record (:VSSL_BLS.BL_SEQ of the BL list forms of PU EXEC_FUNS)'),
    ('ACTN_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6100_ACTN_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6100.ACTN_CD_VALIDATION(P_BLS_DOMAIN => :P6100_BLS_DOMAIN, P_ACTN_CD => :P6100_ACTN_CD)',
          I('BLS_DOMAIN', 'ACTN_CD')),
      fos('SPSS6100.ACTN_CD_VALIDATE_ITEM(P_ACTN_CD => :P6100_ACTN_CD, P_RPT_TYPE_CD => :P6100_RPT_TYPE_CD, '
          'P_RPT_TYPE_DESC => :P6100_RPT_TYPE_DESC, P_RESPONS_COMMTE_CD => :P6100_RESPONS_COMMTE_CD, P_RPT_DT => :P6100_RPT_DT);',
          I('ACTN_CD', 'RPT_TYPE_CD', 'RESPONS_COMMTE_CD', 'RPT_DT'),
          I('RPT_TYPE_CD', 'RPT_TYPE_DESC', 'RESPONS_COMMTE_CD', 'RPT_DT'))],
     'SEA_BL_ACTNS.ACTN_CD.WHEN-VALIDATE-ITEM (18-600; report type / committee / date of the action)'),
    ('RPT_TYPE_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6100_RPT_TYPE_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6100.RPT_TYPE_CD_VALIDATION(P_BLS_DOMAIN => :P6100_BLS_DOMAIN, P_ACTN_CD => :P6100_ACTN_CD, '
          'P_RPT_TYPE_CD => :P6100_RPT_TYPE_CD)', I('BLS_DOMAIN', 'ACTN_CD', 'RPT_TYPE_CD')),
      fos('SPSS6100.RPT_TYPE_CD_VALIDATE_ITEM(P_ACTN_CD => :P6100_ACTN_CD, P_RPT_TYPE_CD => :P6100_RPT_TYPE_CD, '
          'P_RESPONS_COMMTE_CD => :P6100_RESPONS_COMMTE_CD, P_RPT_DT => :P6100_RPT_DT);',
          I('ACTN_CD', 'RPT_TYPE_CD', 'RESPONS_COMMTE_CD', 'RPT_DT'), I('RESPONS_COMMTE_CD', 'RPT_DT'))],
     'SEA_BL_ACTN_RPTS.RPT_TYPE_CD.WHEN-VALIDATE-ITEM (18-11 / 18-605; committee, date today)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P6100_FUNCTION_CODE := '%s';\nSPSS6100.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, "
          "P_CONFIRM_TEXT => :P6100_CONFIRM_TEXT);" % (code, code, FUN_ARGS),
          I('BL_ROW_ID', 'BLS_DOMAIN'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS6100.CALL_FUNCTION(FUNCTION_CODE => :P6100_FUNCTION_CODE, %s, APP_ID => :APP_ID, '
          'P_CALL_URL => :P6100_CALL_URL, P_CALL_TARGET => :P6100_CALL_TARGET);' % FUN_ARGS,
          I('FUNCTION_CODE', 'BL_ROW_ID', 'BLS_DOMAIN'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit) or the list dialog of the current BL'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

def form_region_child(key, name, sid, seq, table, edit_ops, comment):
    """native Form region (as gen_apex_spss4300.form_region_child)"""
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)),
         ('p_query_type', q('TABLE')), ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
         ('p_is_editable', 'true' if edit_ops else 'false'), ('p_edit_operations', q(edit_ops)),
         ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
         ('p_plug_comment', src(comment))]
    return call('create_page_plug', p)

def rds_child(text):
    """the first create_page_plug of text gets p_include_in_reg_disp_sel_yn Y (detail of the Region Display Selector)"""
    t = re.sub(r"(,p_plug_display_sequence=>\d+\n)", r"\1,p_include_in_reg_disp_sel_yn=>'Y'\n", text, count=1)
    assert "p_include_in_reg_disp_sel_yn=>'Y'" in t, 'RDS flag'
    return t

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS6100/f345_spss6100.sql
-- Generated by: Claude Code (scripts/gen_apex_spss6100.py, step 04) from
--               analysis/SPSS6100/SPSS6100_apex_page_spec.md, %s, form SPSS6100 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: fetch-only native Form region on
--               VSSL_MFSTS (key ROWID) + Region Display Selector with the editable Interactive Grid VSSL_BLS (PL/SQL
--               row save), the Static regions SEA_BL_ACTNS / SEA_BL_ACTN_RPTS and the read-only grid of the actions,
--               side-menu functions (custom events, EXECUTE_FUNCTION), one-line calls into package SPSS6100 (version
--               001), FORMS_APX and LOV_APX (029).
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 6100 (main), 610001 (search = LOV_VSSL_MFSTS).
--               Reuses the page group SPSS (SPSS1100), the LOVs %s and the list dialogs 9007 / 9009 / 9010.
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
        ('p_page_comment', src('SPSS6100.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS6100.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-file-text-o" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">المانفيست</div><div class="cg-hero-t">&P6100_HERO_TITLE.</div>'
            '<div class="cg-hero-d">إجراءات البوالص المفتحة والمتروكة ومحاضرها</div></div></div></div>')
    nid('6100:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('6100:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VSSL_MFSTS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS6100.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_MFST, 'مانفيست الباخرة', 'VSSL_MFSTS', 10, 'VSSL_MFSTS', None,
                        'SPSS6100.VSSL_MFSTS (master, single record, base table VSSL_MFSTS, MFST_TYPE 1, query only here; '
                        'key mode ROWID) / spec 3'))
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('التفاصيل')), ('p_region_name', q('VSSL_MFSTS_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '15'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS6100 detail blocks VSSL_BLS / SEA_BL_ACTNS / SEA_BL_ACTN_RPTS of canvas CG$PAGE_1 '
                               '(no tab canvas) -> Region Display Selector with Show All (template Tabs Container) / spec 2'))]))
    g = GRID
    nid(g['key'], 1)
    A(call('create_page_plug', [
        ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])),
        ('p_include_in_reg_disp_sel_yn', q('Y')), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_plug_comment', src(g['src'] + ' / spec 3'))]))
    P_.extend(grid_row_columns(g['key']))
    for i, c in enumerate(g['cols']):
        A(grid_column(g['key'], c, (i + 3) * 10))
    P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                            [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], 7))
    cond = RECORD + ' AND ' + ACTIONS
    A(rds_child(static_region(R_ACT, 'إجراء على البوالص المختارة', 'SEA_BL_ACTNS', 30, None,
                              'SPSS6100.SEA_BL_ACTNS (base table SEA_BL_ACTNS, 1 row; ON-INSERT keeps the values and '
                              'PU SAVE_ALL_SELECTED_BLS inserts one action per ticked BL: a non-table region saved by '
                              'SPSS6100.SAVE_ACTION; shown for the domains 1 - 5) / spec 3', condition=cond)))
    A(rds_child(static_region(R_RPT, 'المحضر', 'SEA_BL_ACTN_RPTS', 40, None,
                              'SPSS6100.SEA_BL_ACTN_RPTS (base table SEA_BL_ACTN_RPTS, 1 row, the report of the new '
                              'action; inserted by SPSS6100.SAVE_ACTION - PRE-INSERT number / ACTIVITY) / spec 3',
                              condition=cond)))
    hg = list_grid(PG, HIST_GRID, None, None)
    hg[0] = rds_child(hg[0])
    P_.extend(hg)
    UNCERTAIN.add('Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD / 02 Y / 03 N, template Tabs '
                  'Container (as SPSS4300); p_include_in_reg_disp_sel_yn on the Static regions and the grids')
    UNCERTAIN.add('editable IG VSSL_BLS with the non-database column INCLUDE_FLAG (Query Only by query_only.py): the '
                  'PL/SQL code of NATIVE_IG_DML still binds :INCLUDE_FLAG - check at import')
    nid('6100:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('6100:branch:STAY')), ('p_branch_name', q('SPSS6100 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:6100:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the manifest after EXECUTE_QUERY / COMMIT (P0_PAGE_PK kept) / spec 12'))]))
    seq = items(P_, MANIFEST_ITEMS, 0, True)
    seq = items(P_, ACTION_ITEMS + REPORT_ITEMS, seq, False)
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
        key = '6100:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS6100 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code.startswith('IG:'):
            A(process(key, seq_, point, name, None, cond_, 'SPSS6100 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS6100 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('CALL_FUNCTION: APEX_PAGE.GET_URL of the list dialogs 9007 / 9009 / 9010 (as SPSS2220)')
    return block('application/pages/page_06100', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS6100 MFST_NBR.KEY-LISTVAL / VSSL_BLS_LOV_BUT / PU CALL_MFSTS_LOV -> LOV form '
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
    g = dict(key='%d:plug:IG' % pg, block='VSSL_MFSTS_SEARCH', title='المنافيستات', seq=20, uid='610001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P610001_SEARCH'] + ['P610001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_VSSL_MFSTS.VSSL_MFSTS (inward manifests of NVL(P_PORT_CD, PORT_CD), optional manifest number); one '
                 'search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:6100:&SESSION.::&DEBUG.:6100:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P610001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_VSSL_MFSTS query criteria (QBE of MFST_NBR, MFST_DT, ship, voyage ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P610001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_VSSL_MFSTS :PARAMETER.%s (Add_Parameter of SPSS6100 '
                                                    'CALL_MFSTS_LOV; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS6100 MFST_NBR.KEY-LISTVAL / CALL_MFSTS_LOV (Add_Parameter of the request; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_VSSL_MFSTS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS6100 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_VSSL_MFSTS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P610001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_VSSL_MFSTS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P610001_SEARCH'))], refresh],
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS6100', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS6100', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
