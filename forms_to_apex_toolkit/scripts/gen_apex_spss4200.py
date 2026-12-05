# -*- coding: utf-8 -*-
"""
gen_apex_spss4200.py - step 04: APEX 21.2 component export of SPSS4200 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS4200 (repackaging requests of the bonded area): the request BA_REPKG_REQS (single record, insert / update /
delete, number from PRE-INSERT) on an accepted storage request (BA_STRG_REQS, REQ_STA_CD 4), the storage item being
repackaged BA_STRG_REQ_ITEM2 (single record of BA_STRG_REQ_ITEMS, chosen by STRD_ITEM_SEQ) and its resulting items
BA_RPKG_RSLTD_ITEMS (3 rows, insert / update / delete), plus the side-menu functions TRNFR2REVIEW, REJECT_REQ,
ACCEPT_REQ, CRRCT_REQ, DEL_ALL, PRINT_REQ, OPEN_IN_ITEMS and OPEN_OUT_ITEMS. Layout: page 4200 = hero + Form region
BA_REPKG_REQS (i:u:d) + Region Display Selector (two detail blocks on one canvas, user rule 2026-12-02) with the
fetch-only Form region BA_STRG_REQ_ITEM2 (saved by SPSS4200.BA_STRG_REQ_ITEM2_SAVE_ROW) and the editable Interactive
Grid BA_RPKG_RSLTD_ITEMS (row saves in SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW); search page 420001 = LOV form
LOV_BA_REPKG_REQS (page 0 SEARCH).
Cloned from scripts/gen_apex_spss4140.py (helpers, editable grid, checks) + the master Form / search page / function
DAs of gen_apex_spss4120.py, the Popup LOV page items (manual entry, Additional Outputs, cascade) of
gen_apex_spss3120.py and the Region Display Selector of gen_apex_spss3130.py.

Shared code (2026-12-05): the writers, checks and constants common to the SPSS generators are in scripts/gen_common/
(head.py / body.py, run in this namespace by gen_common.load); this file keeps only the SPSS4200 data and page
builders. The split was byte-compared (same export). Clone this file for the next form.

Design: analysis/SPSS4200/SPSS4200_apex_page_spec.md. The design data is in this file (REQUEST_ITEMS, GRID ...):
change it here and re-run.

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOVs, items, ids)
  apex/*/f345_*.sql                   every component export (id clashes, Text Message names)
  plsql/SPSS4200/spss4200_spec.sql    members of package SPSS4200 (checks)
Writes
  apex/SPSS4200/f345_spss4200.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS4200/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss4200.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-05', '20261205000000'
FORM = 'SPSS4200'
PG, PG_SEARCH = 4200, 420001
PI = 'P4200_'
SHARED_BASE = 84200                # SPSS forms: 8 + form number
TITLE = 'طلبات إعادة التغليف في منطقة الإيداع'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

import os, re, sys, json, glob

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS4200_STORAGE_REQUESTS', lov_apx.call('LOV_BA_STRG_REQS', P_PORT_ITEM='P4200_PORT_CD', P_REQ_STA_CD='4'),
     [('D', 'رقم طلب التخزين', 'NUMBER'), ('STRG_REQ_DT', 'تاريخه', 'VARCHAR2'), ('OWNER_NAME', 'المالك', 'VARCHAR2'),
      ('GOODS_ORIGIN', 'جهة ورود البضاعة', 'VARCHAR2'), ('STRG_DIRECTION', 'الغرض من الايداع', 'VARCHAR2')],
     'BA_REPKG_REQS.STRG_REQ_NBR.KEY-LISTVAL / STRG_LOV_BUT -> PU CALL_STRG_REQ_NBR_LOV (LOV form LOV_BA_STRG_REQS: P_PORT_CD, '
     'P_REQ_STA_CD 4; :GLOBAL.STRG_REQ_DT / OWNER_NAME / GOODS_ORIGIN_CD / STRG_DIRECTION_CD = Additional Outputs; bound '
     'to P4200_PORT_CD - another page needs its own LOV)'),
    ('SPSS4200_STORAGE_ITEMS', lov_apx.call('LOV_BA_STRG_ITEMS', P_PORT_ITEM='P4200_PORT_CD', P_REQ_NBR_ITEM='P4200_STRG_REQ_NBR',
                                            P_REQ_DT_ITEM='P4200_STRG_REQ_DT'),
     [('D', 'مسلسل', 'NUMBER'), ('GDS_DESC', 'وصف الصنف', 'VARCHAR2'), ('CNTNR_MRK', 'علامة الحاوية', 'VARCHAR2'),
      ('CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2'), ('ITEM_MARK', 'العلامة المميزة', 'VARCHAR2'),
      ('PKGS_WGT_BALC', 'رصيد الوزن', 'NUMBER'), ('PKGS_QTY_BALC', 'رصيد كمية', 'NUMBER')],
     'BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.KEY-LISTVAL / STRD_ITEM_LOV (LOV form LOV_BA_STRG_ITEMS: P_PORT_CD, P_REQ_NBR, P_REQ_DT '
     'of the storage request; :GLOBAL.STRD_ITEM_SEQ; bound to P4200_PORT_CD / STRG_REQ_NBR / STRG_REQ_DT)'),
]

REUSED_LOVS = ['LOV_REQUEST_STATUS', 'LOV_SD_PORTS', 'LOV_PKG_TYPES']

MESSAGES = [  # ON-ERROR texts of the constraints of the tables written here; name, text, source (ORA code)
    ('REPRQ_SDP_FK', 'رمز الجمرك غير صحيح', 'BA_REPKG_REQS.ON-ERROR (ORA-02291)'),
    ('REPRQ_BASR_FK', 'رقم الطلب غير صحيح', 'BA_REPKG_REQS.ON-ERROR (ORA-02291)'),
    ('SRI_REPRQ_FK', cic_amsg.msg_get_text(5, C5, 'BA_REPKG_REQS', 'BA_STRG_REQ_ITEMS'), 'BA_REPKG_REQS.ON-ERROR (ORA-02292)'),
    ('SRI_REPRQ_FK', 'رقم الطلب غير صحيح', 'BA_STRG_REQ_ITEM2.ON-ERROR (ORA-02291)'),
    ('RRI_SRI_FK', cic_amsg.msg_get_text(13, C13, 'STRG_REQ_NBR,STRG_REQ_DT,PORT_CD,STRD_ITEM_SEQ'),
     'BA_RPKG_RSLTD_ITEMS.ON-ERROR (ORA-02291)'),
    ('RRI_PT_FK', 'رمز غير صحيح', 'BA_RPKG_RSLTD_ITEMS.ON-ERROR (ORA-02291)'),
    ('OTI_RRI_FK', cic_amsg.msg_get_text(5, C5, 'BA_RPKG_RSLTD_ITEMS', 'BA_OUT_ITEMS'), 'BA_RPKG_RSLTD_ITEMS.ON-ERROR (ORA-02292)'),
]

# ----------------------------------------------------------------------------- page 4200
R_REQ, R_RDS = '4200:plug:BA_REPKG_REQS', '4200:plug:DETAILS'

R_ITEM, R_RSLT = '4200:plug:BA_STRG_REQ_ITEM2', '4200:plug:BA_RPKG_RSLTD_ITEMS'

HIJRI = '&P4200_HIJRI_DATE_FORMAT.'

RO_REQ = 'SPSS4200.BA_REPKG_REQS_IS_READ_ONLY(P_PAGE_PK => :P0_PAGE_PK, P_JOB_ID => :P_JOB_ID, P_USER_TYPE => :V_USR_TYPE)'

RO_PORT = ':P0_PAGE_PK IS NOT NULL OR NVL(:P_CURR_PORT_CD, 99) <> 99'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
REQUEST_ITEMS = [
    (R_REQ, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P4200_L_SDP_PORT_NAME', read_only=RO_PORT,
          src='BA_REPKG_REQS.PORT_CD (Required, Update Allowed = false, LOV CGFK$BA_REPKG_REQS_PORT_CD; WHEN-NEW-RECORD-'
              'INSTANCE: P_CURR_PORT_CD, entrable only when it is NULL / 99 - spec D11; WHEN-VALIDATE-ITEM 18-200)')),
    (R_REQ, 'L_SDP_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 4,
     dict(src='BA_REPKG_REQS.L_SDP_PORT_NAME (non-database; CGFK lookup = Additional Output of PORT_CD)')),
    (R_REQ, 'REQ_STA_CD', 'REQ_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة الطلب', 'NUMBER', False, 4,
     dict(lov='LOV_REQUEST_STATUS', default='1', send=True,
          src='BA_REPKG_REQS.REQ_STA_CD (list item, InitializeValue 1; never entrable; set by EXEC_FUNS)')),
    (R_REQ, 'REPKG_REQ_NBR', 'REPKG_REQ_NBR', 'NATIVE_NUMBER_FIELD', 'طلب اعادة التغليف', 'NUMBER', True, 2,
     dict(maxlen=7, read_only=RECORD,
          src='BA_REPKG_REQS.REPKG_REQ_NBR (Insert / Update Allowed = false: set by PRE-INSERT; typed on a new record to '
              'find a request: WHEN-VALIDATE-ITEM; KEY-LISTVAL / REPKG_LOV_BUT -> LOV form LOV_BA_REPKG_REQS = page 0 SEARCH)')),
    (R_REQ, 'REPKG_REQ_DT', 'REPKG_REQ_DT', 'NATIVE_TEXT_FIELD', 'تاريخه', 'DATE', False, 2,
     dict(req_label=True, mask=HIJRI, hijri=True, maxlen=10, read_only=RECORD,
          src='BA_REPKG_REQS.REPKG_REQ_DT (Hijri, Required, Update Allowed = false; WHEN-VALIDATE-ITEM 18-290 / 18-300; '
              'today on a new record)')),
    (R_REQ, 'STRG_REQ_NBR', 'STRG_REQ_NBR', 'NATIVE_POPUP_LOV', 'طلب التخزين', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=7, lov='SPSS4200_STORAGE_REQUESTS', cascade='P4200_PORT_CD', read_only=RECORD,
          outputs='STRG_REQ_DT:P4200_STRG_REQ_DT,OWNER_NAME:P4200_OWNER_NAME,GOODS_ORIGIN:P4200_GOODS_ORIGIN,'
                  'STRG_DIRECTION:P4200_STRG_DIRECTION',
          src='BA_REPKG_REQS.STRG_REQ_NBR (Required; KEY-LISTVAL / STRG_LOV_BUT LOV form LOV_BA_STRG_REQS of status 4 = '
              'Popup LOV; the number repeats every year: no manual entry; WHEN-VALIDATE-ITEM 18-305 / 18-310 / 18-300 / '
              'transhipment; not entrable on a queried request)')),
    (R_REQ, 'STRG_REQ_DT', 'STRG_REQ_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخه', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='BA_REPKG_REQS.STRG_REQ_DT (Hijri, Required; :GLOBAL.STRG_REQ_DT of the LOV form)')),
    (R_REQ, 'OWNER_NAME', None, 'NATIVE_DISPLAY_ONLY', 'المالك', None, False, 8,
     dict(src='BA_REPKG_REQS.OWNER_NAME (non-database, BA_STRG_REQS.OWNER_NAME: POST-QUERY / the LOV form)')),
    (R_REQ, 'GOODS_ORIGIN', None, 'NATIVE_DISPLAY_ONLY', 'جهة ورود البضاعة', None, True, 4,
     dict(src='BA_REPKG_REQS.GOODS_ORIGIN_CD (non-database list item 1-3 of BA_STRG_REQS: shown by its meaning)')),
    (R_REQ, 'STRG_DIRECTION', None, 'NATIVE_DISPLAY_ONLY', 'الغرض من الايداع', None, False, 4,
     dict(src='BA_REPKG_REQS.STRG_DIRECTION_CD (non-database list item 1-6 of BA_STRG_REQS: shown by its meaning)')),
    (R_REQ, 'REPKG_RMRKS', 'REPKG_RMRKS', 'NATIVE_TEXTAREA', 'ملاحظات', 'VARCHAR2', True, 12,
     dict(read_only=RO_REQ, src='BA_REPKG_REQS.REPKG_RMRKS (query only by PU SET_REPKG_ORDER_STATUS)')),
]

ITEM_ITEMS = [
    (R_ITEM, 'STRD_ITEM_SEQ', 'STRD_ITEM_SEQ', 'NATIVE_POPUP_LOV', 'مسلسل الصنف', 'NUMBER', True, 2,
     dict(maxlen=5, lov='SPSS4200_STORAGE_ITEMS', manual=True, cascade='P4200_PORT_CD,P4200_STRG_REQ_NBR,P4200_STRG_REQ_DT',
          persistent=True,
          src='BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ (Insert / Update Allowed = false: the item is chosen, not entered; '
              'KEY-LISTVAL / STRD_ITEM_LOV LOV form LOV_BA_STRG_ITEMS; WHEN-VALIDATE-ITEM 18-345 + EXECUTE_QUERY of the '
              'item - spec D3; Per Session: the chosen item survives the ITEM_QUERY / SAVE redirect, review fix 1)')),
    (R_ITEM, 'GDS_DESC', 'GDS_DESC', 'NATIVE_DISPLAY_ONLY', 'وصف الصنف', 'VARCHAR2', False, 10,
     dict(src='BA_STRG_REQ_ITEM2.GDS_DESC (display; default description of a new result)')),
    (R_ITEM, 'ACTL_QTY', 'ACTL_QTY', 'NATIVE_DISPLAY_ONLY', 'كمية أصلية', 'NUMBER', True, 2,
     dict(src='BA_STRG_REQ_ITEM2.ACTL_QTY')),
    (R_ITEM, 'PKG_TYPE_CD', 'PKG_TYPE_CD', 'NATIVE_DISPLAY_ONLY', 'نوع التغليف', 'NUMBER', False, 2,
     dict(src='BA_STRG_REQ_ITEM2.PKG_TYPE_CD (display)')),
    (R_ITEM, 'PT_PKG_TYPE_DESC', None, 'NATIVE_DISPLAY_ONLY', 'وصف نوع التغليف', None, False, 4,
     dict(src='BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC (non-database, PKG_TYPES.PKG_TYPE_DESC: POST-QUERY)')),
    (R_ITEM, 'ACTL_WGT', 'ACTL_WGT', 'NATIVE_DISPLAY_ONLY', 'الوزن الأصلي', 'NUMBER', False, 4,
     dict(src='BA_STRG_REQ_ITEM2.ACTL_WGT')),
    (R_ITEM, 'PKGS_QTY_BALC', 'PKGS_QTY_BALC', 'NATIVE_DISPLAY_ONLY', 'رصيد الكمية', 'NUMBER', True, 2,
     dict(src='BA_STRG_REQ_ITEM2.PKGS_QTY_BALC (Required, Update Allowed in Forms: moved by the results - here by the '
              'row save on the server, spec D2)')),
    (R_ITEM, 'PKGS_WGT_BALC', 'PKGS_WGT_BALC', 'NATIVE_DISPLAY_ONLY', 'رصيد الوزن', 'NUMBER', False, 4,
     dict(src='BA_STRG_REQ_ITEM2.PKGS_WGT_BALC (as PKGS_QTY_BALC, spec D2)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_REQ, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'BA_REPKG_REQS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_REQ, 'REPKG_REQ_EXISTS', None, None, 'N', 'N',
     ':GLOBAL.REPKG_REQ_COUNT of REPKG_REQ_NBR.WHEN-VALIDATE-ITEM (Y = one request, M = more: search page; DA conditions)'),
    (R_REQ, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_REQ, 'CONFIRM_TEXT', None, None, 'N', None, 'STR.DISPARBMSG(18, n, CONFIRM) text of the function (FOS CHECK_FUNCTION)'),
    (R_REQ, 'CALL_URL', None, None, 'N', None, 'URL of the module / report of a function (FOS SPSS4200.CALL_FUNCTION)'),
    (R_REQ, 'CALL_TARGET', None, None, 'N', None, 'how to open P4200_CALL_URL (SUBMIT / REDIRECT / _blank / NONE)'),
    (R_REQ, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS (Forms commit message)'),
    (R_REQ, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS4200.ADJ_FUNS)'),
    (R_REQ, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_REQ, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_REQ, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
    (R_ITEM, 'ITEM_ROW_ID', 'ROWID', 'ROWID', 'Y', None,
     'BA_STRG_REQ_ITEMS ROWID (Form region BA_STRG_REQ_ITEM2 primary key; SPSS4200.BA_STRG_REQ_ITEM2_PRE_QUERY)'),
    (R_ITEM, 'ITEM_PAGE_PK', None, None, 'Y', None,
     'P0_PAGE_PK of the request P4200_STRD_ITEM_SEQ was chosen on (Per Session; another request = the chosen item is '
     'forgotten, as EXECUTE_QUERY resets :GLOBAL.STRD_ITEM_SEQ - review fix 1)'),
]

PERSISTENT_HIDDEN = {'ITEM_PAGE_PK'}   # Per Session hidden items (review fix 1)

# editable grid BA_RPKG_RSLTD_ITEMS of the storage item P4200_ITEM_ROW_ID (Designer joins PORT_CD / STRG_REQ_NBR /
# STRG_REQ_DT / STRD_ITEM_SEQ = BA_STRG_REQ_ITEM2.*)
RSLT_SQL = '\n'.join([
    '-- block BA_RPKG_RSLTD_ITEMS of the current storage item (POST-QUERY CGFK$QRY_BA_RPKG_RSLTD_ITEMS_RRI: the package',
    '-- type name). Column aliases = the Forms item names. Block ORDER BY RSLTD_ITEM_SEQ (report column sorting).',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.rsltd_item_seq, x.rsltd_item_desc, x.rpkg_qty, x.rsltd_qty, x.pkg_type_cd,',
    '       pt.pkg_type_desc AS l_pt_pkg_type_desc, x.rpkg_wgt, x.rsltd_wgt',
    '  FROM ba_rpkg_rsltd_items x, ba_strg_req_items sri, pkg_types pt',
    ' WHERE sri.ROWID = CHARTOROWID(:P4200_ITEM_ROW_ID)',
    '   AND x.port_cd = sri.port_cd AND x.strg_req_nbr = sri.strg_req_nbr AND x.strg_req_dt = sri.strg_req_dt',
    '   AND x.strd_item_seq = sri.strd_item_seq',
    '   AND pt.pkg_type_cd (+) = x.pkg_type_cd'])

RO_RSLT = ('SPSS4200.BA_RPKG_RSLTD_ITEMS_READ_ONLY(P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P4200_ITEM_ROW_ID, '
           'P_JOB_ID => :P_JOB_ID, P_USER_TYPE => :V_USR_TYPE, ROW_ID => :ROW_ID)')

S_ = 'Source: SPSS4200.BA_RPKG_RSLTD_ITEMS.'

RSLT_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (grid key)'),
    dict(name='RSLTD_ITEM_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل',
         comment=S_ + 'RSLTD_ITEM_SEQ (PRE-INSERT: MAX + 1 of the item)'),
    dict(name='RSLTD_ITEM_DESC', kind='TEXT', data_type='VARCHAR2', heading='وصف الصنف بعد اعادة التغليف', req=True,
         maxlen=200, default_item='P4200_GDS_DESC', read_only=RO_RSLT, each_row=True,
         comment=S_ + 'RSLTD_ITEM_DESC (Required; WHEN-NEW-RECORD-INSTANCE: GDS_DESC of the storage item)'),
    dict(name='RPKG_QTY', kind='TEXT', data_type='NUMBER', heading='الكمية الأصلية المعاد تغليفها', req=True, maxlen=18,
         read_only=RO_RSLT, each_row=True,
         comment=S_ + 'RPKG_QTY (Required; WHEN-VALIDATE-ITEM 18-315 / 18-320, the whole balance sets the weight)'),
    dict(name='RSLTD_QTY', kind='TEXT', data_type='NUMBER', heading='الكمية الناتجة عن اعادة التغليف', req=True, maxlen=18,
         read_only=RO_RSLT, each_row=True, comment=S_ + 'RSLTD_QTY (Required)'),
    dict(name='PKG_TYPE_CD', kind='POPUP', data_type='NUMBER', heading='وحدة', req=True, maxlen=4, lov='LOV_PKG_TYPES',
         outputs='PKG_TYPE_DESC:L_PT_PKG_TYPE_DESC', read_only=RO_RSLT, each_row=True,
         comment=S_ + 'PKG_TYPE_CD (Required; LOV CGFK$BA_RPKG_RSLTD_ITEMS_PKG_T; WHEN-VALIDATE-ITEM 18-325)'),
    dict(name='L_PT_PKG_TYPE_DESC', kind='OUTPUT', data_type='VARCHAR2', heading='وصف الوحدة', query_only=True,
         comment=S_ + 'L_PT_PKG_TYPE_DESC (non-database, PKG_TYPES.PKG_TYPE_DESC; Additional Output of PKG_TYPE_CD)'),
    dict(name='RPKG_WGT', kind='TEXT', data_type='NUMBER', heading='الوزن الأصلي المعاد تغليفه', req=True, maxlen=18,
         decimal=True, read_only=RO_RSLT, each_row=True,
         comment=S_ + 'RPKG_WGT (Required; WHEN-VALIDATE-ITEM 18-330 / 18-335 / 18-6)'),
    dict(name='RSLTD_WGT', kind='TEXT', data_type='NUMBER', heading='الوزن بعد اعادة التغليف', req=True, maxlen=18,
         decimal=True, read_only=RO_RSLT, each_row=True, comment=S_ + 'RSLTD_WGT (Required)'),
]

RSLT_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')"

GRID_VALIDATIONS = (
    _required(R_RSLT, 'BA_RPKG_RSLTD_ITEMS', [('RSLTD_ITEM_DESC', 'وصف الصنف بعد اعادة التغليف'),
                                              ('RPKG_QTY', 'الكمية الأصلية المعاد تغليفها'),
                                              ('RSLTD_QTY', 'الكمية الناتجة عن اعادة التغليف'), ('PKG_TYPE_CD', 'وحدة'),
                                              ('RPKG_WGT', 'الوزن الأصلي المعاد تغليفه'),
                                              ('RSLTD_WGT', 'الوزن بعد اعادة التغليف')], RSLT_ROW)
    + [(R_RSLT, 'BA_RPKG_RSLTD_ITEMS RPKG_QTY VALIDATION', 'RPKG_QTY',
        'RETURN SPSS4200.RPKG_QTY_VALIDATION(P_ITEM_ROW_ID => :P4200_ITEM_ROW_ID, ROW_ID => :ROW_ID, RPKG_QTY => :RPKG_QTY);',
        RSLT_ROW, 'BA_RPKG_RSLTD_ITEMS.RPKG_QTY.WHEN-VALIDATE-ITEM (18-315 / 18-320)'),
       (R_RSLT, 'BA_RPKG_RSLTD_ITEMS PKG_TYPE_CD VALIDATION', 'PKG_TYPE_CD',
        'RETURN SPSS4200.PKG_TYPE_CD_VALIDATION(PKG_TYPE_CD => :PKG_TYPE_CD);', RSLT_ROW,
        'BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM (18-325)'),
       (R_RSLT, 'BA_RPKG_RSLTD_ITEMS RPKG_WGT VALIDATION', 'RPKG_WGT',
        'RETURN SPSS4200.RPKG_WGT_VALIDATION(P_ITEM_ROW_ID => :P4200_ITEM_ROW_ID, ROW_ID => :ROW_ID, RPKG_QTY => :RPKG_QTY, '
        'RPKG_WGT => :RPKG_WGT);', RSLT_ROW, 'BA_RPKG_RSLTD_ITEMS.RPKG_WGT.WHEN-VALIDATE-ITEM (18-330 / 18-335 / 18-6)')])

RSLT_SAVE = ('SPSS4200.BA_RPKG_RSLTD_ITEMS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
             'P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P4200_ITEM_ROW_ID, P_JOB_ID => :P_JOB_ID, P_USER_TYPE => :V_USR_TYPE, '
             'RSLTD_ITEM_DESC => :RSLTD_ITEM_DESC, RPKG_QTY => :RPKG_QTY, RSLTD_QTY => :RSLTD_QTY, PKG_TYPE_CD => :PKG_TYPE_CD, '
             'RPKG_WGT => :RPKG_WGT, RSLTD_WGT => :RSLTD_WGT);')

GRID = dict(key=R_RSLT, block='BA_RPKG_RSLTD_ITEMS', title='الأصناف الناتجة عن اعادة التغليف', sql=RSLT_SQL, cols=RSLT_COLUMNS,
            ops='i:u:d', uid='420000000210', empty='لا توجد أصناف ناتجة لهذا الصنف', save=RSLT_SAVE, seq=30,
            src='SPSS4200.BA_RPKG_RSLTD_ITEMS (base table BA_RPKG_RSLTD_ITEMS, 3 rows, detail of BA_STRG_REQ_ITEM2, '
                'insert / update / delete; query only by SET_REPKG_ORDER_STATUS, a BL of EDI_STA_CD 4 or transhipment, '
                'exit items of the item / the result - spec D12)')

FORM_DML = "'DML'"   # marker: Process form (NATIVE_FORM_DML)

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"

REQUEST_UPDATE = SAVE_ + ' AND NOT ' + RO_REQ

REQUEST_DELETE = DELETE_ + ' AND NOT ' + RO_REQ

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS4200.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of BA_REPKG_REQS, URL-safe from page 420001)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P4200_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P4200_MODULE_ID, FORM_NAME => 'SPSS4200');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P4200_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form BA_REPKG_REQS', FORM_INIT, None, 'block BA_REPKG_REQS fetch', None, R_REQ),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS4200.POST_QUERY(P_PORT_CD => :P4200_PORT_CD, P_STRG_REQ_NBR => :P4200_STRG_REQ_NBR, '
     'P_STRG_REQ_DT => :P4200_STRG_REQ_DT, P_L_SDP_PORT_NAME => :P4200_L_SDP_PORT_NAME, P_OWNER_NAME => :P4200_OWNER_NAME, '
     'P_GOODS_ORIGIN => :P4200_GOODS_ORIGIN, P_STRG_DIRECTION => :P4200_STRG_DIRECTION);',
     ':P4200_ROW_ID IS NOT NULL', 'BA_REPKG_REQS.POST-QUERY (port name; owner, origin and purpose of the storage request)',
     None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS4200.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P4200_PORT_CD, '
     'P_REPKG_REQ_DT => :P4200_REPKG_REQ_DT, P_L_SDP_PORT_NAME => :P4200_L_SDP_PORT_NAME);',
     ':P4200_ROW_ID IS NULL AND :P4200_REPKG_REQ_DT IS NULL',
     'BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE (port of the user) + REPKG_REQ_DT today', None, None),
    ('BEFORE_HEADER', 70, 'BA_STRG_REQ_ITEM2 PRE-QUERY',
     ':P4200_ITEM_ROW_ID := SPSS4200.BA_STRG_REQ_ITEM2_PRE_QUERY(P_PAGE_PK => :P0_PAGE_PK, '
     'P_STRD_ITEM_SEQ => CASE WHEN :P4200_ITEM_PAGE_PK = :P0_PAGE_PK THEN :P4200_STRD_ITEM_SEQ END);\n'
     ':P4200_ITEM_PAGE_PK := :P0_PAGE_PK;',
     None, 'relation of BA_STRG_REQ_ITEM2 (REPKG_REQ_NBR / DT) + PRE-QUERY with the chosen STRD_ITEM_SEQ (Per Session, '
     'only while the request is the one it was chosen on - review fix 1)', None, None),
    ('BEFORE_HEADER', 80, 'Initialize form BA_STRG_REQ_ITEM2', FORM_INIT, None, 'block BA_STRG_REQ_ITEM2 fetch', None, R_ITEM),
    ('BEFORE_HEADER', 90, 'BA_STRG_REQ_ITEM2 POST-QUERY',
     'SPSS4200.BA_STRG_REQ_ITEM2_POST_QUERY(P_PKG_TYPE_CD => :P4200_PKG_TYPE_CD, '
     'P_PT_PKG_TYPE_DESC => :P4200_PT_PKG_TYPE_DESC);',
     ':P4200_ITEM_ROW_ID IS NOT NULL', 'BA_STRG_REQ_ITEM2.POST-QUERY (package type name)', None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS', ':P4200_ADJ_FUNS := SPSS4200.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK);',
     None, 'PU ADJ_FUNS (allow-list of the side menu)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P4200_MODULE_ID, P_HERO_TITLE => :P4200_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS4200.EXEC_FUNS(FUNCTION_CODE => :P4200_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, '
     'P_STRD_ITEM_SEQ => :P4200_STRD_ITEM_SEQ, %s, P_MESSAGE => :P4200_FUNCTION_MESSAGE);' % USERS,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (data functions; TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P4200_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS4200.PRE_QUERY(P_PORT_CD => :P4200_PORT_CD, P_REPKG_REQ_NBR => :P4200_REPKG_REQ_NBR);',
     ":REQUEST = 'EXECUTE_QUERY'", 'REPKG_REQ_NBR.WHEN-VALIDATE-ITEM + REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY)',
     None, None),
    ('AFTER_SUBMIT', 10, 'BA_REPKG_REQS PRE-INSERT',
     'SPSS4200.PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_PORT_CD => :P4200_PORT_CD, P_REPKG_REQ_DT => :P4200_REPKG_REQ_DT, '
     '%s, P_REPKG_REQ_NBR => :P4200_REPKG_REQ_NBR);' % USERS,
     CREATE, 'BA_REPKG_REQS.PRE-INSERT (number in the fiscal year, ACTIVITY 18-10-1)', None, None),
    ('AFTER_SUBMIT', 20, 'BA_REPKG_REQS PRE-UPDATE', 'SPSS4200.PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, %s);' % USERS,
     REQUEST_UPDATE, 'BA_REPKG_REQS.PRE-UPDATE (ACTIVITY 18-10-2)', None, None),
    ('AFTER_SUBMIT', 30, 'BA_REPKG_REQS PRE-DELETE', 'SPSS4200.PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, %s);' % USERS,
     REQUEST_DELETE, 'BA_REPKG_REQS.KEY-DELREC + CGRI$CHK_BA_REPKG_REQS + PRE-DELETE (ACTIVITY 18-10-3)', None, None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML, '%s OR (%s) OR (%s)' % (CREATE, REQUEST_UPDATE, REQUEST_DELETE),
     'block BA_REPKG_REQS DML (TOOLBAR.SAVE / KEY-F5 COMMIT, KEY-DELREC)', SAVED, R_REQ),
    ('AFTER_SUBMIT', 50, 'P0_PAGE_PK',
     ':P0_PAGE_PK := SPSS4200.REQUEST_PAGE_PK(P_PORT_CD => :P4200_PORT_CD, P_REPKG_REQ_NBR => :P4200_REPKG_REQ_NBR, '
     'P_REPKG_REQ_DT => :P4200_REPKG_REQ_DT);',
     CREATE, 'f345 key of the inserted request (the record stays current after COMMIT_FORM)', None, None),
    ('AFTER_SUBMIT', 110, 'BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data', 'IG:' + R_RSLT,
     ":P0_PAGE_PK IS NOT NULL AND :P4200_ITEM_ROW_ID IS NOT NULL AND :REQUEST = 'SAVE'",
     'block BA_RPKG_RSLTD_ITEMS DML (PRE-INSERT sequence / balances, WHEN-VALIDATE-RECORD / WHEN-REMOVE-RECORD balance '
     'arithmetic of the storage item; TOOLBAR.SAVE COMMIT)', SAVED, None),
    ('AFTER_SUBMIT', 120, 'BA_STRG_REQ_ITEM2 SAVE_ROW',
     'SPSS4200.BA_STRG_REQ_ITEM2_SAVE_ROW(P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P4200_ITEM_ROW_ID);',
     ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'",
     'BA_STRG_REQ_ITEM2 POST-QUERY / PRE-UPDATE / results KEY-DELREC (the item attached while it has results, detached '
     'without - spec D10)', None, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P4200_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

EXECUTE_QUERY = ":REQUEST = 'EXECUTE_QUERY'"

VALIDATIONS = [   # name, item, code, condition, source
    required('REPKG_REQ_NBR', 'طلب اعادة التغليف', EXECUTE_QUERY, 'BA_REPKG_REQS.REPKG_REQ_NBR (query key)'),
    ('REPKG_REQ_NBR VALIDATION', 'REPKG_REQ_NBR',
     'RETURN SPSS4200.REPKG_REQ_NBR_VALIDATION(P_PORT_CD => :P4200_PORT_CD, P_REPKG_REQ_NBR => :P4200_REPKG_REQ_NBR);',
     EXECUTE_QUERY, 'BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM (18-285)'),
    required('PORT_CD', 'رمز الجمرك', CREATE, 'BA_REPKG_REQS.PORT_CD (Required = true)'),
    ('PORT_CD VALIDATION', 'PORT_CD', 'RETURN SPSS4200.PORT_CD_VALIDATION(P_PORT_CD => :P4200_PORT_CD);', CREATE,
     'BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM (18-200)'),
    required('REPKG_REQ_DT', 'تاريخه', CREATE, 'BA_REPKG_REQS.REPKG_REQ_DT (Required = true)'),
    ('REPKG_REQ_DT VALIDATION', 'REPKG_REQ_DT',
     'RETURN SPSS4200.REPKG_REQ_DT_VALIDATION(P_REPKG_REQ_DT => :P4200_REPKG_REQ_DT, P_STRG_REQ_DT => :P4200_STRG_REQ_DT);',
     CREATE, 'BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM (Hijri date, 18-290, 18-300)'),
    required('STRG_REQ_NBR', 'طلب التخزين', CREATE, 'BA_REPKG_REQS.STRG_REQ_NBR (Required = true)'),
    ('STRG_REQ_NBR VALIDATION', 'STRG_REQ_NBR',
     'RETURN SPSS4200.STRG_REQ_NBR_VALIDATION(P_PORT_CD => :P4200_PORT_CD, P_STRG_REQ_NBR => :P4200_STRG_REQ_NBR, '
     'P_STRG_REQ_DT => :P4200_STRG_REQ_DT, P_REPKG_REQ_DT => :P4200_REPKG_REQ_DT);',
     CREATE, 'BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM (18-305 / 18-310 / 18-300 / transhipment)'),
]

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every request of the port while the search text is empty (user request',
    '-- 2026-11-26). LOV form LOV_BA_REPKG_REQS of REPKG_REQ_NBR.KEY-LISTVAL / REPKG_LOV_BUT: block BA_REPKG_REQS WHERE',
    '-- PORT_CD = NVL(:PARAMETER.P_PORT_CD, PORT_CD) AND REPKG_REQ_NBR = NVL(:PARAMETER.P_REQ_NBR, REPKG_REQ_NBR) (P_REQ_DT /',
    '-- P_REQ_STA_CD are not passed by SPSS4200); the owner of the storage request; the status by its meaning. ORDER BY',
    '-- REPKG_REQ_DT DESC not kept: no ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(r.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               r.repkg_req_nbr, FORMS_APX.HIJRI_TEXT(r.repkg_req_dt) AS repkg_req_dt, r.strg_req_nbr,',
    '               FORMS_APX.HIJRI_TEXT(r.strg_req_dt) AS strg_req_dt, bsr.owner_name, sta.rv_meaning AS req_sta',
    '          FROM ba_repkg_reqs r, ba_strg_reqs bsr, cg_ref_codes sta',
    '         WHERE r.port_cd = NVL(:P420001_P_PORT_CD, r.port_cd)',
    '           AND (:P420001_P_REQ_NBR IS NULL OR r.repkg_req_nbr = :P420001_P_REQ_NBR)',
    '           AND bsr.port_cd (+) = r.port_cd AND bsr.strg_req_nbr (+) = r.strg_req_nbr',
    '           AND bsr.strg_req_dt (+) = r.strg_req_dt',
    "           AND sta.rv_domain (+) = 'REQUEST_STATUS' AND sta.rv_low_value (+) = TO_CHAR(r.req_sta_cd)) x",
    " WHERE (:P420001_SEARCH IS NULL OR INSTR(UPPER(x.repkg_req_nbr || '|' || x.repkg_req_dt || '|' || x.strg_req_nbr || '|' ||",
    "                   x.strg_req_dt || '|' || x.owner_name || '|' || x.req_sta), UPPER(TRIM(:P420001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [   # LOV_BA_REPKG_REQS.BA_REPKG_REQS items in canvas order
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('REPKG_REQ_NBR', 'رقم طلب اعادة التغليف', 'NUMBER', 'link'),
    ('REPKG_REQ_DT', 'تاريخه', 'VARCHAR2', 'text'), ('STRG_REQ_NBR', 'طلب التخزين', 'NUMBER', 'text'),
    ('STRG_REQ_DT', 'تاريخه', 'VARCHAR2', 'text'), ('OWNER_NAME', 'المالك', 'VARCHAR2', 'text'),
    ('REQ_STA', 'حالة الطلب', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_REQ_NBR']

SEARCH_PARAMETERS = ('-- REPKG_REQ_NBR.KEY-LISTVAL / CALL_REPKG_REQ_NBR_LOV: Add_Parameter P_PORT_CD / P_REQ_NBR of the request\n'
                     ':P420001_P_PORT_CD := :P4200_PORT_CD;\n'
                     ':P420001_P_REQ_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P4200_REPKG_REQ_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

SEARCH_DIALOG_JS = ("apex.navigation.dialog($v('P0_SEARCH_URL'), {title: 'بحث', height: '800', width: '1800', "
                    "maxWidth: '100%', modal: true}, 't-Dialog-page--standard', apex.jQuery(document));")

# codes of the side menu (PU ADJ_FUNS / EXEC_FUNS; TMPLT functions of SPSS4200 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['TRNFR2REVIEW', 'REJECT_REQ', 'ACCEPT_REQ', 'CRRCT_REQ', 'DEL_ALL', 'OPEN_IN_ITEMS', 'OPEN_OUT_ITEMS', 'PRINT_REQ']

CONFIRM_JS = ("if ($v('P4200_CONFIRM_TEXT')) { apex.message.confirm($v('P4200_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("var t = $v('P4200_CALL_TARGET'), u = $v('P4200_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (t === '_blank') { window.open(u, '_blank'); } else if (u) "
               "{ apex.navigation.redirect(u); }")

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('REPKG_REQ_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4200_REPKG_REQ_NBR'), ('NOT_NULL', None), False,
     [fos('SPSS4200.REPKG_REQ_NBR_VALIDATE_ITEM(P_PORT_CD => :P4200_PORT_CD, P_REPKG_REQ_NBR => :P4200_REPKG_REQ_NBR, '
          'P_REPKG_REQ_EXISTS => :P4200_REPKG_REQ_EXISTS);', I('PORT_CD', 'REPKG_REQ_NBR'), I('REPKG_REQ_EXISTS')),
      dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P4200_REPKG_REQ_EXISTS', 'Y')),
      dict(action='JS', code=SEARCH_DIALOG_JS, when=('EQUALS', 'P4200_REPKG_REQ_EXISTS', 'M'))],
     'BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM (0 -> 18-285; 1 -> EXECUTE_QUERY; > 1 -> CALL_REPKG_REQ_NBR_LOV = '
     'search page 420001)'),
    ('REPKG_REQ_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4200_REPKG_REQ_DT'), ('NOT_NULL', None), False,
     [chk('SPSS4200.REPKG_REQ_DT_VALIDATION(P_REPKG_REQ_DT => :P4200_REPKG_REQ_DT, P_STRG_REQ_DT => :P4200_STRG_REQ_DT)',
          I('REPKG_REQ_DT', 'STRG_REQ_DT'))],
     'BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE, 18-290, 18-300)'),
    ('STRG_REQ_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4200_STRG_REQ_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS4200.STRG_REQ_NBR_VALIDATION(P_PORT_CD => :P4200_PORT_CD, P_STRG_REQ_NBR => :P4200_STRG_REQ_NBR, '
          'P_STRG_REQ_DT => :P4200_STRG_REQ_DT, P_REPKG_REQ_DT => :P4200_REPKG_REQ_DT)',
          I('PORT_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT', 'REPKG_REQ_DT'))],
     'BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM (18-305 / 18-310 / 18-300 / transhipment alert; the request values '
     'are the Additional Outputs of the Popup LOV)'),
    ('STRD_ITEM_SEQ WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4200_STRD_ITEM_SEQ'), ('NOT_NULL', None), False,
     [chk('SPSS4200.STRD_ITEM_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_STRD_ITEM_SEQ => :P4200_STRD_ITEM_SEQ)',
          I('STRD_ITEM_SEQ')),
      dict(action='SUBMIT', request='ITEM_QUERY')],
     'BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM (18-345) + GDS_DESC.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY of the '
     'chosen item; POST-QUERY 18-340) - spec D3'),
    ('BA_RPKG_RSLTD_ITEMS RPKG_QTY WHEN-VALIDATE-ITEM', 'change', ('COLUMN', R_RSLT, 'RPKG_QTY'), None, False,
     [native('SPSS4200.RPKG_QTY_WHEN_VALIDATE_ITEM(P_ITEM_ROW_ID => :P4200_ITEM_ROW_ID, ROW_ID => :ROW_ID, '
             'RPKG_QTY => :RPKG_QTY, RPKG_WGT => :RPKG_WGT);',
             ['P4200_ITEM_ROW_ID', 'ROW_ID', 'RPKG_QTY', 'RPKG_WGT'], ['RPKG_WGT'])],
     'BA_RPKG_RSLTD_ITEMS.RPKG_QTY.WHEN-VALIDATE-ITEM (18-315 / 18-320; the whole balance sets RPKG_WGT)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P4200_FUNCTION_CODE := '%s';\nSPSS4200.CHECK_FUNCTION(FUNCTION_CODE => '%s', P_PAGE_PK => :P0_PAGE_PK, "
          "P_STRD_ITEM_SEQ => :P4200_STRD_ITEM_SEQ, P_CONFIRM_TEXT => :P4200_CONFIRM_TEXT);" % (code, code),
          I('STRD_ITEM_SEQ'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules, then the CONFIRM of PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS4200.CALL_FUNCTION(FUNCTION_CODE => :P4200_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, '
          'P_STRD_ITEM_SEQ => :P4200_STRD_ITEM_SEQ, P_MODULE_ID => :P4200_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
          'APP_ID => :APP_ID, P_CALL_URL => :P4200_CALL_URL, P_CALL_TARGET => :P4200_CALL_TARGET);',
          I('FUNCTION_CODE', 'MODULE_ID', 'STRD_ITEM_SEQ'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit), CALL_FORM of a module, REP.Run_Product of the report'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

def form_region_child(key, name, sid, seq, table, edit_ops, comment, rds=False, condition=None):
    """native Form region (as gen_apex_spss4120.form_region_child); rds: detail of the Region Display Selector"""
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq))]
    if rds:
        p.append(('p_include_in_reg_disp_sel_yn', q('Y')))
    p += [('p_query_type', q('TABLE')), ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
          ('p_is_editable', 'true' if edit_ops else 'false'), ('p_edit_operations', q(edit_ops)),
          ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS'))]
    if condition == RECORD:
        p += [('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK'))]
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS4200/f345_spss4200.sql
-- Generated by: Claude Code (scripts/gen_apex_spss4200.py, step 04) from
--               analysis/SPSS4200/SPSS4200_apex_page_spec.md, %s, form SPSS4200 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: native Form region on BA_REPKG_REQS
--               (key ROWID, i:u:d) + Region Display Selector with the fetch-only native Form region BA_STRG_REQ_ITEM2
--               (key ROWID; saved by SPSS4200.BA_STRG_REQ_ITEM2_SAVE_ROW) and the editable Interactive Grid
--               BA_RPKG_RSLTD_ITEMS (PL/SQL row save), side-menu functions (custom events, EXECUTE_FUNCTION), one-line
--               calls into package SPSS4200 (version 001), FORMS_APX and LOV_APX (026).
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 4200 (main), 420001 (search = LOV_BA_REPKG_REQS).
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
        ('p_page_comment', src('SPSS4200.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS4200.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-cubes" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">منطقة الإيداع</div><div class="cg-hero-t">&P4200_HERO_TITLE.</div>'
            '<div class="cg-hero-d">إعادة تغليف أصناف طلبات التخزين المقبولة وأرصدتها</div></div></div></div>')
    nid('4200:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('4200:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('BA_REPKG_REQS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS4200.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_REQ, 'طلب اعادة التغليف', 'BA_REPKG_REQS', 10, 'BA_REPKG_REQS', 'i:u:d',
                        'SPSS4200.BA_REPKG_REQS (master, single record, base table BA_REPKG_REQS, insert / update / delete; '
                        'query only by PU SET_REPKG_ORDER_STATUS; key mode ROWID) / spec 3'))
    # Region Display Selector of the two detail blocks of canvas CG$PAGE_1 (user rule 2026-12-02: more than one detail
    # block -> Region Display Selector with Show All, template Tabs Container; no tab canvas in SPSS4200), as SPSS3130
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('التفاصيل')), ('p_region_name', q('BA_REPKG_REQS_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '15'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS4200 detail blocks BA_STRG_REQ_ITEM2 / BA_RPKG_RSLTD_ITEMS of canvas CG$PAGE_1 (2 '
                               'details, no tab canvas) -> Region Display Selector with Show All (template Tabs Container) / spec 2'))]))
    A(form_region_child(R_ITEM, 'صنف التخزين المعاد تغليفه', 'BA_STRG_REQ_ITEM2', 20, 'BA_STRG_REQ_ITEMS', None,
                        'SPSS4200.BA_STRG_REQ_ITEM2 (single record of BA_STRG_REQ_ITEMS, Delete Allowed = false, relation '
                        'REPKG_REQ_NBR / REPKG_REQ_DT of the request or the item chosen in STRD_ITEM_SEQ; fetch only - the '
                        'attach / detach is SPSS4200.BA_STRG_REQ_ITEM2_SAVE_ROW, the balances move with the results; key '
                        'mode ROWID; shown after the request is saved, spec D5) / spec 3', rds=True, condition=RECORD))
    g = GRID
    nid(g['key'], 1)
    A(call('create_page_plug', [
        ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])),
        ('p_include_in_reg_disp_sel_yn', q('Y')), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        # only with a storage item (Forms: no detail rows without the master record) - rows typed without one were
        # dropped by the save process under the success message (review fix 2)
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P4200_ITEM_ROW_ID')),
        ('p_plug_comment', src(g['src'] + ' / spec 3; shown only with a storage item (P4200_ITEM_ROW_ID)'))]))
    P_.extend(grid_row_columns(g['key']))
    for i, c in enumerate(g['cols']):
        A(grid_column(g['key'], c, (i + 3) * 10))
    P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                            [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], 3))
    UNCERTAIN.add('Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD (Mode) / 02 Y (Include Show All) / '
                  '03 N (Remember Last Selection) - f202604 DCLN2150 shows only 02 = N; region template Tabs Container on a '
                  'selector region (no example); p_include_in_reg_disp_sel_yn on the detail regions; cg-rds has no rule in f345')
    UNCERTAIN.add('two native Form regions on one page: BA_REPKG_REQS i:u:d with its Process form (p_region_id), '
                  'BA_STRG_REQ_ITEM2 not editable (p_is_editable false) with NATIVE_FORM_INIT only - the save is a package '
                  'call, as SPSS4120')
    UNCERTAIN.add('decimal grid columns (RPKG_WGT / RSLTD_WGT): Text Field on NUMBER data without the number_only class '
                  '(the page 0 handler keeps digits only), as SPSS4121')
    nid('4200:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('4200:branch:STAY')), ('p_branch_name', q('SPSS4200 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:4200:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the request after EXECUTE_QUERY / COMMIT (P0_PAGE_PK kept) / spec 12'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in REQUEST_ITEMS + ITEM_ITEMS:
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
        key = '4200:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_tabular_form_region_id', ref(rk)), ('p_validation_name', q(name)),
            ('p_validation_sequence', str(100 + n * 10)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
            ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS4200.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)')
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '4200:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS4200 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS4200 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        elif code.startswith('IG:'):
            rk = code[3:]
            A(process(key, seq, point, name, None, cond, 'SPSS4200 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=rk,
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS4200 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('CALL_FUNCTION: APEX_PAGE.GET_URL of a module page; the report link opens in a new tab (as SPSS2400)')
    UNCERTAIN.add('grid column DA (Change of RPKG_QTY) with NATIVE_EXECUTE_PLSQL_CODE returning the column RPKG_WGT')
    return block('application/pages/page_04200', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS4200 REPKG_REQ_NBR.KEY-LISTVAL / REPKG_LOV_BUT / PU CALL_REPKG_REQ_NBR_LOV -> LOV form '
                               'LOV_BA_REPKG_REQS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة طلبات اعادة التغليف فى منطقة الايداع')),
        ('p_region_name', q('BA_REPKG_REQS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_BA_REPKG_REQS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='BA_REPKG_REQS_SEARCH', title='طلبات اعادة التغليف', seq=20, uid='420001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P420001_SEARCH'] + ['P420001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_BA_REPKG_REQS.BA_REPKG_REQS (requests of NVL(P_PORT_CD, PORT_CD), optional request number); one '
                 'search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:4200:&SESSION.::&DEBUG.:4200:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P420001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_BA_REPKG_REQS query criteria (QBE of REPKG_REQ_NBR, REPKG_REQ_DT, STRG_REQ_NBR ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P420001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_BA_REPKG_REQS :PARAMETER.%s (Add_Parameter of SPSS4200 '
                                                    'CALL_REPKG_REQ_NBR_LOV; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS4200 REPKG_REQ_NBR.KEY-LISTVAL / CALL_REPKG_REQ_NBR_LOV (Add_Parameter of the request; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_BA_REPKG_REQS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS4200 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_BA_REPKG_REQS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P420001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_BA_REPKG_REQS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P420001_SEARCH'))], refresh],
             'LOV_BA_REPKG_REQS new search criteria / spec 3')]:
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
    # after ig_column_action: the column DAs are native server code only now, and their Items to Return are the
    # columns ig_popup_lov makes settable (CLAUDE.md 3i)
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS4200', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS4200', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
