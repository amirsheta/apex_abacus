# -*- coding: utf-8 -*-
"""
gen_apex_spss4300.py - step 04: APEX 21.2 component export of SPSS4300 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS4300 (out requests of goods from the bonded area): the request BA_OUT_REQS (single record, insert / update /
delete, number from PRE-INSERT), the storage item it takes goods from BA_STRG_REQ_ITEMS (single record of an accepted
storage request, chosen by STRG_REQ_NBR / STRD_ITEM_SEQ), the results of an accepted repackaging of that item
BA_RPKG_RSLTD_ITEMS (query only here) and the out items BA_OUT_ITEMS (2 rows, insert / update / delete; the balances of
the storage item or of the result move with them), plus the side-menu functions OUT_ALL, OUT_SELECTED_ITEMS, DEL_ALL,
TRNFR2REVIEW, REJECT_REQ, ACCEPT_REQ, CRRCT_REQ, PRINT_REQ, OPEN_IN_ITEMS and OPEN_OUT_ITEMS. Layout: page 4300 = hero +
Form region BA_OUT_REQS (i:u:d) + Region Display Selector (three detail blocks on one canvas, user rule 2026-12-02) with
the fetch-only Form region BA_STRG_REQ_ITEMS, the read-only Interactive Grid BA_RPKG_RSLTD_ITEMS and the editable
Interactive Grid BA_OUT_ITEMS (row saves in SPSS4300.BA_OUT_ITEMS_SAVE_ROW); search page 430001 = LOV form
LOV_BA_OUT_REQS (page 0 SEARCH).
Cloned from scripts/gen_apex_spss4200.py (shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS4300/SPSS4300_apex_page_spec.md. The design data is in this file (REQUEST_ITEMS, GRID ...):
change it here and re-run.

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOVs, items, ids)
  apex/*/f345_*.sql                   every component export (id clashes, Text Message names)
  plsql/SPSS4300/spss4300_spec.sql    members of package SPSS4300 (checks)
Writes
  apex/SPSS4300/f345_spss4300.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS4300/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss4300.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-05', '20261205000000'
FORM = 'SPSS4300'
PG, PG_SEARCH = 4300, 430001
PI = 'P4300_'
SHARED_BASE = 84300                # SPSS forms: 8 + form number
TITLE = 'طلبات إخراج بضائع من منطقة الإيداع'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

import os, re, sys, json, glob

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS4300_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P4300_PORT_CD',
                                               P_MFST_TYPE_ITEM='P4300_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'), ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'BA_OUT_REQS.MNFST_LOV_BUT -> PU SHOW_VSSL_MNFST_LOV / MNFST_LOV (LOV form LOV_VSSL_MFSTS: P_PORT_CD, P_MFST_TYPE 2; '
     ':GLOBAL.MFST_NBR / MFST_DT; bound to P4300_PORT_CD / P4300_MFST_TYPE - another page needs its own LOV)'),
    ('SPSS4300_MANIFEST_BLS', lov_apx.call('LOV_MANIFEST_BLS', P_PORT_ITEM='P4300_PORT_CD', P_MFST_TYPE_ITEM='P4300_MFST_TYPE',
                                           P_MFST_NBR_ITEM='P4300_MFST_NBR', P_MFST_DT_ITEM='P4300_MFST_DT'),
     [('D', 'مسلسل البوليصة', 'NUMBER'), ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2'), ('OWNER_NAME', 'مالك البوليصة', 'VARCHAR2'),
      ('OWNER_ENG_NAME', 'مالك انجليزى', 'VARCHAR2'), ('BL_CNTNRS_QTY', 'عدد الحاويات', 'NUMBER'),
      ('BL_TOT_ITEMS', 'عدد الأصناف', 'NUMBER'), ('AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2')],
     'BA_OUT_REQS.BL_SEQ_BUT (LOV form LOV_VSSL_BLS: P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT; :GLOBAL.BL_SEQ)'),
    ('SPSS4300_STORAGE_REQUESTS', lov_apx.call('LOV_BA_STRG_REQS', P_PORT_ITEM='P4300_PORT_CD', P_REQ_STA_CD='4'),
     [('D', 'رقم طلب التخزين', 'NUMBER'), ('STRG_REQ_DT', 'تاريخه', 'VARCHAR2'), ('OWNER_NAME', 'المالك', 'VARCHAR2'),
      ('GOODS_ORIGIN', 'جهة ورود البضاعة', 'VARCHAR2'), ('STRG_DIRECTION', 'الغرض من الايداع', 'VARCHAR2')],
     'BA_STRG_REQ_ITEMS.STRG_REQ_NBR.KEY-LISTVAL / STRG_REQ_LOV -> PU CALL_STRG_REQ_NBR_LOV (LOV form LOV_BA_STRG_REQS: '
     'P_PORT_CD, P_REQ_STA_CD 4; :GLOBAL.STRG_REQ_DT = Additional Output; bound to P4300_PORT_CD)'),
    ('SPSS4300_STORAGE_ITEMS', lov_apx.call('LOV_BA_STRG_ITEMS', P_PORT_ITEM='P4300_PORT_CD', P_REQ_NBR_ITEM='P4300_STRG_REQ_NBR',
                                            P_REQ_DT_ITEM='P4300_STRG_REQ_DT'),
     [('D', 'مسلسل', 'NUMBER'), ('GDS_DESC', 'وصف الصنف', 'VARCHAR2'), ('CNTNR_MRK', 'علامة الحاوية', 'VARCHAR2'),
      ('CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2'), ('ITEM_MARK', 'العلامة المميزة', 'VARCHAR2'),
      ('PKGS_WGT_BALC', 'رصيد الوزن', 'NUMBER'), ('PKGS_QTY_BALC', 'رصيد كمية', 'NUMBER')],
     'BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL / STRG_ITEM_LOV -> PU CALL_STRD_ITEM_SEQ_LOV (LOV form LOV_BA_STRG_ITEMS: '
     'P_PORT_CD, P_REQ_NBR, P_REQ_DT; :GLOBAL.STRD_ITEM_SEQ; bound to P4300_PORT_CD / STRG_REQ_NBR / STRG_REQ_DT)'),
    ('SPSS4300_REPACKAGED_RESULTS', lov_apx.call('LOV_REPACKAGED_RESULTS', P_PORT_ITEM='P4300_PORT_CD',
                                                 P_REQ_NBR_ITEM='P4300_STRG_REQ_NBR', P_REQ_DT_ITEM='P4300_STRG_REQ_DT',
                                                 P_ITEM_SEQ_ITEM='P4300_STRD_ITEM_SEQ'),
     [('D', 'مسلسل', 'NUMBER'), ('RSLTD_ITEM_DESC', 'الوصف بعد اعادة التغليف', 'VARCHAR2'),
      ('PKG_TYPE_DESC', 'الوحدة', 'VARCHAR2'), ('RSLTD_QTY_BALC', 'رصيد الكمية', 'NUMBER'),
      ('RSLTD_WGT_BALC', 'رصيد الوزن', 'NUMBER')],
     'relation CGFK$OTI_RRI_FK (BA_OUT_ITEMS detail of BA_RPKG_RSLTD_ITEMS: the out item of a repackaged item takes the '
     'current result - spec D3); bound to P4300_PORT_CD / STRG_REQ_NBR / STRG_REQ_DT / STRD_ITEM_SEQ'),
    ('SPSS4300_BL_ITEMS', lov_apx.call('LOV_MANIFEST_BL_ITEMS', P_PORT_ITEM='P4300_PORT_CD', P_MFST_TYPE_ITEM='P4300_MFST_TYPE',
                                       P_MFST_NBR_ITEM='P4300_MFST_NBR', P_MFST_DT_ITEM='P4300_MFST_DT',
                                       P_BL_SEQ_ITEM='P4300_BL_SEQ'),
     [('D', 'مسلسل الصنف', 'NUMBER'), ('ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2'), ('ITEM_MARK', 'علامة الصنف/الشاسيه', 'VARCHAR2'),
      ('CNTNR_SEQ', 'مسلسل الحاوية', 'NUMBER'), ('CNTNR_MRK', 'علامة الحاوية', 'VARCHAR2')],
     'BA_OUT_ITEMS.VSSL_ITEM_SEQ.KEY-LISTVAL / VBI_BUT -> PU VSSL_BL_ITEMS_LOV (LOV form LOV_VSSL_BL_ITEMS: the BL of the '
     'request; :GLOBAL.ITEM_SEQ; bound to the P4300 manifest items)'),
]

REUSED_LOVS = ['LOV_REQUEST_STATUS', 'LOV_SD_PORTS', 'LOV_BA_DIRECTION_TYPES', 'LOV_IMPR']

MESSAGES = [  # ON-ERROR texts of the constraints of the tables written here; name, text, source (ORA code)
    ('OTRQ_VMFSTS_FK', cic_amsg.msg_get_text(13, C13, 'رمـــــز الجمرك,نوع المنافست,رقم المنافست,تاريخه'),
     'BA_OUT_REQS.ON-ERROR (ORA-02291)'),
    ('OTRQ_VBLS_FK', cic_amsg.msg_get_text(13, C13, 'BL_SEQ,PORT_CD,MFST_NBR,MFST_DT,MFST_TYPE'), 'BA_OUT_REQS.ON-ERROR (ORA-02291)'),
    ('OTRQ_SHAG_FK', cic_amsg.msg_get_text(13, C13, 'رقم المشغل'), 'BA_OUT_REQS.ON-ERROR (ORA-02291)'),
    ('OTRQ_SDP_FK', 'رمز الجمرك غير صحيح', 'BA_OUT_REQS.ON-ERROR (ORA-02291)'),
    ('OTRQ_IMP_FK', cic_amsg.msg_get_text(13, C13, 'رقــم مستورد,رمـــــز الجمرك'), 'BA_OUT_REQS.ON-ERROR (ORA-02291)'),
    ('OTRQ_BASR_FK', 'رقم الطلب غير صحيح', 'BA_OUT_REQS.ON-ERROR (ORA-02291)'),
    ('OTI_OTRQ_FK', cic_amsg.msg_get_text(5, C5, 'BA_OUT_REQS', 'BA_OUT_ITEMS'), 'BA_OUT_REQS.ON-ERROR (ORA-02292)'),
    ('OTI_SRI_FK', 'مسلسل صنف التخزين غير صحيح', 'BA_OUT_ITEMS.ON-ERROR (ORA-02291)'),
    ('OTI_RRI_FK', 'مسلسل صنف اعادة التغليف غير صحيح', 'BA_OUT_ITEMS.ON-ERROR (ORA-02291)'),
    ('OTI_OTRQ_FK', cic_amsg.msg_get_text(13, C13, 'جمرك التسجيل,رقم طلب الأخراج,تاريخ الطلب'), 'BA_OUT_ITEMS.ON-ERROR (ORA-02291)'),
    ('BINTRIES_OTI_FK', cic_amsg.msg_get_text(5, C5, 'BA_OUT_ITEMS', 'BL_ITEM_ENTRIES'), 'BA_OUT_ITEMS.ON-ERROR (ORA-02292)'),
    ('SDI_OTI_FK', cic_amsg.msg_get_text(5, C5, 'BA_OUT_ITEMS', 'SEA_DLVY_ITEMS'), 'BA_OUT_ITEMS.ON-ERROR (ORA-02292)'),
]

# ----------------------------------------------------------------------------- page 4300
R_REQ, R_RDS = '4300:plug:BA_OUT_REQS', '4300:plug:DETAILS'

R_ITEM, R_RSLT, R_OUT = '4300:plug:BA_STRG_REQ_ITEMS', '4300:plug:BA_RPKG_RSLTD_ITEMS', '4300:plug:BA_OUT_ITEMS'

HIJRI = '&P4300_HIJRI_DATE_FORMAT.'

RO_REQ = 'SPSS4300.BA_OUT_REQS_IS_READ_ONLY(P_PAGE_PK => :P0_PAGE_PK, P_JOB_ID => :P_JOB_ID, P_USER_TYPE => :V_USR_TYPE)'

RO_OWN = 'SPSS4300.OWNER_IS_READ_ONLY(P_PAGE_PK => :P0_PAGE_PK, P_JOB_ID => :P_JOB_ID, P_USER_TYPE => :V_USR_TYPE)'

RO_MFST = 'SPSS4300.MANIFEST_IS_READ_ONLY(P_PAGE_PK => :P0_PAGE_PK, P_JOB_ID => :P_JOB_ID, P_USER_TYPE => :V_USR_TYPE)'

RO_PORT = ':P0_PAGE_PK IS NOT NULL OR NVL(:P_CURR_PORT_CD, 99) <> 99'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
REQUEST_ITEMS = [
    (R_REQ, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P4300_L_SDP_PORT_NAME', read_only=RO_PORT,
          src='BA_OUT_REQS.PORT_CD (Required, Update Allowed = false, LOV CGFK$BA_OUT_REQS_PORT_CD; WHEN-NEW-RECORD-INSTANCE: '
              'P_CURR_PORT_CD, entrable only when it is NULL / 99 - spec D11; WHEN-VALIDATE-ITEM 18-200)')),
    (R_REQ, 'L_SDP_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 4,
     dict(src='BA_OUT_REQS.L_SDP_PORT_NAME (non-database; CGFK lookup = Additional Output of PORT_CD)')),
    (R_REQ, 'REQ_STA_CD', 'REQ_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة الطلب', 'NUMBER', False, 4,
     dict(lov='LOV_REQUEST_STATUS', default='1', send=True,
          src='BA_OUT_REQS.REQ_STA_CD (list item 1-6, InitializeValue 1; never entrable; set by EXEC_FUNS)')),
    (R_REQ, 'OUT_REQ_NBR', 'OUT_REQ_NBR', 'NATIVE_NUMBER_FIELD', 'طلب الأخراج', 'NUMBER', True, 2,
     dict(maxlen=7, read_only=RECORD,
          src='BA_OUT_REQS.OUT_REQ_NBR (Insert / Update Allowed = false: set by PRE-INSERT; typed on a new record to find a '
              'request: WHEN-VALIDATE-ITEM; KEY-LISTVAL / OUT_LOV_BUT -> LOV form LOV_BA_OUT_REQS = page 0 SEARCH)')),
    (R_REQ, 'OUT_REQ_DT', 'OUT_REQ_DT', 'NATIVE_TEXT_FIELD', 'تاريخه', 'DATE', False, 2,
     dict(req_label=True, mask=HIJRI, hijri=True, maxlen=10, read_only=RECORD,
          src='BA_OUT_REQS.OUT_REQ_DT (Hijri, Required, Update Allowed = false; WHEN-VALIDATE-ITEM 18-290 / 18-380; today '
              'on a new record)')),
    (R_REQ, 'OUT_DIRECTION_CD', 'OUT_DIRECTION_CD', 'NATIVE_SELECT_LIST', 'سبب الأخراج', 'NUMBER', False, 4,
     dict(req_label=True, lov='LOV_BA_DIRECTION_TYPES', lov_null='NO', default='1', read_only=RO_OWN,
          src='BA_OUT_REQS.OUT_DIRECTION_CD (list item 1-6, InitializeValue 1, Required; WHEN-VALIDATE-ITEM: transhipment '
              'storage requests, export clears owner / importer, other directions clear the manifest; not entrable with a '
              'delivery order or by SET_OUT_ORDER_STATUS)')),
    (R_REQ, 'OUT_OWNR_NM', 'OUT_OWNR_NM', 'NATIVE_TEXT_FIELD', 'المستفيد', 'VARCHAR2', True, 6,
     dict(maxlen=100, read_only=RO_OWN,
          src='BA_OUT_REQS.OUT_OWNR_NM (PRE-INSERT: the importer name, \'-\' for export; 18-192 without importer and owner; '
              'Additional Output of IMPR_NBR = :GLOBAL.IMPR_NAME of LOV_IMPR)')),
    (R_REQ, 'IMPR_NBR', 'IMPR_NBR', 'NATIVE_POPUP_LOV', 'رقم مستورد', 'NUMBER', False, 2,
     dict(maxlen=11, lov='LOV_IMPR', manual=True, outputs='ARBC_IMPR_NAME:P4300_OUT_OWNR_NM', read_only=RO_OWN,
          src='BA_OUT_REQS.IMPR_NBR (KEY-LISTVAL / IMPR_NBR_LOV_BUT LOV form LOV_IMPR = Popup LOV LOV_IMPR of the user\'s '
              'port - spec D14; KEY-NEXT-ITEM 18-220 / 18-191)')),
    (R_REQ, 'MFST_NBR', 'MFST_NBR', 'NATIVE_POPUP_LOV', 'رقم المنافست', 'NUMBER', True, 2,
     dict(maxlen=7, lov='SPSS4300_MANIFEST_NUMBERS', cascade='P4300_PORT_CD,P4300_MFST_TYPE', outputs='MFST_DT:P4300_MFST_DT',
          read_only=RO_MFST,
          src='BA_OUT_REQS.MFST_NBR (MNFST_LOV_BUT LOV form LOV_VSSL_MFSTS of type 2 = Popup LOV, the number repeats every '
              'year: no manual entry; entrable for export only - spec D6)')),
    (R_REQ, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_DISPLAY_ONLY', 'نوع المنافست', 'NUMBER', False, 2,
     dict(default='1', send=True, src='BA_OUT_REQS.MFST_TYPE (list item of MFST_TYPES, never entrable; 2 for export by '
                         'OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM - the code is shown, spec D6)')),
    (R_REQ, 'MFST_DT', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخه', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='BA_OUT_REQS.MFST_DT (Hijri; :GLOBAL.MFST_DT of the LOV form = Additional Output)')),
    (R_REQ, 'BL_SEQ', 'BL_SEQ', 'NATIVE_POPUP_LOV', 'م.البوليصه', 'NUMBER', False, 2,
     dict(maxlen=10, lov='SPSS4300_MANIFEST_BLS', manual=True,
          cascade='P4300_PORT_CD,P4300_MFST_TYPE,P4300_MFST_NBR,P4300_MFST_DT', read_only=RO_MFST,
          src='BA_OUT_REQS.BL_SEQ (BL_SEQ_BUT LOV form LOV_VSSL_BLS = Popup LOV; WHEN-VALIDATE-ITEM: a BL of the manifest '
              'for export)')),
    (R_REQ, 'REQ_RMRKS', 'REQ_RMRKS', 'NATIVE_TEXTAREA', 'ملاحظات', 'VARCHAR2', True, 12,
     dict(read_only=RO_REQ, src='BA_OUT_REQS.REQ_RMRKS (query only by PU SET_OUT_ORDER_STATUS)')),
]

ITEM_ITEMS = [
    (R_ITEM, 'STRG_REQ_NBR', 'STRG_REQ_NBR', 'NATIVE_POPUP_LOV', 'طلب التخزين', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=7, lov='SPSS4300_STORAGE_REQUESTS', cascade='P4300_PORT_CD',
          outputs='STRG_REQ_DT:P4300_STRG_REQ_DT', persistent=True, read_only=RO_REQ,
          src='BA_STRG_REQ_ITEMS.STRG_REQ_NBR (Required, Update Allowed = false; KEY-LISTVAL / STRG_REQ_LOV LOV form '
              'LOV_BA_STRG_REQS of status 4 = Popup LOV, the number repeats every year: no manual entry; WHEN-VALIDATE-ITEM '
              '18-305 / 18-380 / purpose / origin; Per Session: the choice survives the ITEM_QUERY redirect - spec D1)')),
    (R_ITEM, 'STRG_REQ_DT', 'STRG_REQ_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الطلب', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, persistent=True,
          src='BA_STRG_REQ_ITEMS.STRG_REQ_DT (Hijri; :GLOBAL.STRG_REQ_DT of the LOV form = Additional Output)')),
    (R_ITEM, 'STRD_ITEM_SEQ', 'STRD_ITEM_SEQ', 'NATIVE_POPUP_LOV', 'مسلسل', 'NUMBER', False, 2,
     dict(req_label=True, maxlen=5, lov='SPSS4300_STORAGE_ITEMS', manual=True,
          cascade='P4300_PORT_CD,P4300_STRG_REQ_NBR,P4300_STRG_REQ_DT', persistent=True, read_only=RO_REQ,
          src='BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ (Required, Update Allowed = false: the item is chosen; KEY-LISTVAL / '
              'STRG_ITEM_LOV LOV form LOV_BA_STRG_ITEMS; WHEN-VALIDATE-ITEM 18-193 / taken by another out request + '
              'EXECUTE_QUERY of the item - spec D1)')),
    (R_ITEM, 'GDS_DESC', 'GDS_DESC', 'NATIVE_DISPLAY_ONLY', 'الوصف', 'VARCHAR2', False, 6,
     dict(src='BA_STRG_REQ_ITEMS.GDS_DESC (display)')),
    (R_ITEM, 'L_BSC_CNTNR_MRK', None, 'NATIVE_DISPLAY_ONLY', 'الحاوية', None, True, 3,
     dict(src='BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK (non-database, BA_STRG_CNTNRS.CNTNR_MRK: POST-QUERY)')),
    (R_ITEM, 'ITEM_MARK', 'ITEM_MARK', 'NATIVE_DISPLAY_ONLY', 'علامه/شاسيه', 'VARCHAR2', False, 3,
     dict(src='BA_STRG_REQ_ITEMS.ITEM_MARK (display)')),
    (R_ITEM, 'STRD_PT_PKG_TYPE_DESC', None, 'NATIVE_DISPLAY_ONLY', 'الوحدة', None, False, 3,
     dict(src='BA_STRG_REQ_ITEMS.STRD_PT_PKG_TYPE_DESC (non-database, PKG_TYPES.PKG_TYPE_DESC: POST-QUERY)')),
    (R_ITEM, 'ACTL_QTY', 'ACTL_QTY', 'NATIVE_DISPLAY_ONLY', 'كمية أصلية', 'NUMBER', True, 3,
     dict(src='BA_STRG_REQ_ITEMS.ACTL_QTY')),
    (R_ITEM, 'PKGS_QTY_BALC', 'PKGS_QTY_BALC', 'NATIVE_DISPLAY_ONLY', 'رصيد الكمية', 'NUMBER', False, 3,
     dict(src='BA_STRG_REQ_ITEMS.PKGS_QTY_BALC (Required, Update Allowed in Forms: moved by the out items - here by the '
              'row save and ADJUST_ITEM_QTY_WGT on the server, spec D2)')),
    (R_ITEM, 'ACTL_WGT', 'ACTL_WGT', 'NATIVE_DISPLAY_ONLY', 'وزن أصلي', 'NUMBER', False, 3,
     dict(src='BA_STRG_REQ_ITEMS.ACTL_WGT')),
    (R_ITEM, 'PKGS_WGT_BALC', 'PKGS_WGT_BALC', 'NATIVE_DISPLAY_ONLY', 'رصيد وزن', 'NUMBER', False, 3,
     dict(src='BA_STRG_REQ_ITEMS.PKGS_WGT_BALC (as PKGS_QTY_BALC, spec D2)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_REQ, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'BA_OUT_REQS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_REQ, 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NUMBER', 'Y', None,
     'BA_OUT_REQS.SHPG_AGNT_NBR (not on a canvas; PRE-INSERT PU CHK_AGNT_INV)'),
    (R_REQ, 'COLL_ORDR_STA', 'COLL_ORDR_STA', 'NUMBER', 'Y', None,
     'BA_OUT_REQS.COLL_ORDR_STA (not on a canvas; PRE-INSERT PU CHK_AGNT_INV)'),
    (R_REQ, 'OUT_REQ_EXISTS', None, None, 'N', 'N',
     ':GLOBAL.OUT_REQ_COUNT of OUT_REQ_NBR.WHEN-VALIDATE-ITEM (Y = one request, M = more: search page; DA conditions)'),
    (R_REQ, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_REQ, 'CONFIRM_TEXT', None, None, 'N', None, 'STR.DISPARBMSG(18, n, CONFIRM) text of the function (FOS CHECK_FUNCTION)'),
    (R_REQ, 'CALL_URL', None, None, 'N', None, 'URL of the module / report of a function (FOS SPSS4300.CALL_FUNCTION)'),
    (R_REQ, 'CALL_TARGET', None, None, 'N', None, 'how to open P4300_CALL_URL (SUBMIT / REDIRECT / _blank / NONE)'),
    (R_REQ, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS (Forms commit message)'),
    (R_REQ, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS4300.ADJ_FUNS)'),
    (R_REQ, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_REQ, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_REQ, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
    (R_ITEM, 'ITEM_ROW_ID', 'ROWID', 'ROWID', 'Y', None,
     'BA_STRG_REQ_ITEMS ROWID (Form region BA_STRG_REQ_ITEMS primary key; SPSS4300.BA_STRG_REQ_ITEMS_PRE_QUERY)'),
    (R_ITEM, 'ITEM_PAGE_PK', None, None, 'Y', None,
     'P0_PAGE_PK of the request P4300_STRG_REQ_NBR / STRD_ITEM_SEQ were chosen on (Per Session; another request = the '
     'chosen item is forgotten, as EXECUTE_QUERY resets :GLOBAL.STRD_ITEM_SEQ)'),
    (R_ITEM, 'OUT_QTY_DEFAULT', None, None, 'Y', None,
     'BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-NEW-ITEM-INSTANCE default (PKGS_QTY_BALC of the item; SPSS4300.OUT_ITEM_DEFAULTS)'),
    (R_ITEM, 'OUT_WGT_DEFAULT', None, None, 'Y', None,
     'BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-NEW-ITEM-INSTANCE default (PKGS_WGT_BALC of the item; SPSS4300.OUT_ITEM_DEFAULTS)'),
]

PERSISTENT_HIDDEN = {'ITEM_PAGE_PK'}   # Per Session hidden items

# read-only grid BA_RPKG_RSLTD_ITEMS of the storage item P4300_ITEM_ROW_ID (block WHERE: the item is attached to a
# repackaging request of REQ_STA_CD NULL or 4; POST-QUERY: the package type name)
RSLT_SQL = '\n'.join([
    '-- block BA_RPKG_RSLTD_ITEMS of the current storage item, query only in SPSS4300 (block WHERE: the item is attached to',
    '-- a repackaging request of REQ_STA_CD NULL or 4; POST-QUERY the package type name). Column aliases = the Forms item',
    '-- names. No ORDER BY (read-only list).',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.rsltd_item_seq, x.rsltd_item_desc, x.pkg_type_cd,',
    '       pt.pkg_type_desc AS rpkg_pt_pkg_type_desc, x.rsltd_qty, x.rsltd_qty_balc, x.rsltd_wgt, x.rsltd_wgt_balc',
    '  FROM ba_rpkg_rsltd_items x, ba_strg_req_items sri, ba_repkg_reqs reprq, pkg_types pt',
    ' WHERE sri.ROWID = CHARTOROWID(:P4300_ITEM_ROW_ID)',
    '   AND x.port_cd = sri.port_cd AND x.strg_req_nbr = sri.strg_req_nbr AND x.strg_req_dt = sri.strg_req_dt',
    '   AND x.strd_item_seq = sri.strd_item_seq',
    '   AND reprq.port_cd = sri.port_cd AND reprq.repkg_req_nbr = sri.repkg_req_nbr AND reprq.repkg_req_dt = sri.repkg_req_dt',
    '   AND (reprq.req_sta_cd IS NULL OR reprq.req_sta_cd = 4)',
    '   AND pt.pkg_type_cd (+) = x.pkg_type_cd'])

RSLT_COLUMNS = [   # list_grid columns: name, heading, data type, kind
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('RSLTD_ITEM_SEQ', 'مسلسل', 'NUMBER', 'text'),
    ('RSLTD_ITEM_DESC', 'الوصف بعد اعادة التغليف', 'VARCHAR2', 'text'), ('PKG_TYPE_CD', 'وحدة', 'NUMBER', 'text'),
    ('RPKG_PT_PKG_TYPE_DESC', 'وصف الوحدة', 'VARCHAR2', 'text'), ('RSLTD_QTY', 'الكمية بعد اعادة التغليف', 'NUMBER', 'text'),
    ('RSLTD_QTY_BALC', 'رصيد الكمية', 'NUMBER', 'text'), ('RSLTD_WGT', 'الوزن بعد اعادة التغليف', 'NUMBER', 'text'),
    ('RSLTD_WGT_BALC', 'رصيد الوزن', 'NUMBER', 'text')]

RSLT_GRID = dict(key=R_RSLT, block='BA_RPKG_RSLTD_ITEMS', title='الأصناف الناتجة عن اعادة التغليف', seq=30, uid='430000000310',
                 empty='الصنف غير معاد تغليفه', sql=RSLT_SQL, items='P4300_ITEM_ROW_ID', cols=RSLT_COLUMNS,
                 display=':P4300_ITEM_ROW_ID IS NOT NULL',
                 src='SPSS4300.BA_RPKG_RSLTD_ITEMS (base table BA_RPKG_RSLTD_ITEMS, 3 rows, detail of BA_STRG_REQ_ITEMS, '
                     'update / query in Forms but no item is entrable: read-only Interactive Grid; shown only with a '
                     'storage item)')

# editable grid BA_OUT_ITEMS of the request P0_PAGE_PK and the storage item P4300_ITEM_ROW_ID (Designer relations
# CGFK$OTI_OTRQ_FK / CGFK$OTI_RRI_FK; Forms re-queries it for the storage item shown)
OUT_SQL = '\n'.join([
    '-- block BA_OUT_ITEMS of the request and the current storage item (relations OTI_OTRQ_FK + the storage item of',
    '-- BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE). Column aliases = the Forms item names. Block ORDER BY OUT_ITEM_SEQ',
    '-- (report column sorting).',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.out_item_seq, x.rsltd_item_seq, x.vssl_item_seq, x.out_pkgs_qty,',
    '       x.out_pkgs_wgt, x.out_item_rmrks',
    '  FROM ba_out_items x, ba_out_reqs otrq, ba_strg_req_items sri',
    ' WHERE otrq.ROWID = CHARTOROWID(:P0_PAGE_PK) AND sri.ROWID = CHARTOROWID(:P4300_ITEM_ROW_ID)',
    '   AND x.port_cd = otrq.port_cd AND x.out_req_nbr = otrq.out_req_nbr AND x.out_req_dt = otrq.out_req_dt',
    '   AND x.strg_req_nbr = sri.strg_req_nbr AND x.strg_req_dt = sri.strg_req_dt AND x.strd_item_seq = sri.strd_item_seq',
    ' ORDER BY x.out_item_seq'])

RO_OUT = ('SPSS4300.BA_OUT_ITEMS_READ_ONLY(P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, '
          'P_JOB_ID => :P_JOB_ID, P_USER_TYPE => :V_USR_TYPE, ROW_ID => :ROW_ID)')

RO_OUT_BL = RO_OUT + ' OR ' + RO_MFST

S_ = 'Source: SPSS4300.BA_OUT_ITEMS.'

OUT_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (grid key)'),
    dict(name='OUT_ITEM_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل',
         comment=S_ + 'OUT_ITEM_SEQ (PRE-INSERT: MAX + 1 of the request)'),
    dict(name='RSLTD_ITEM_SEQ', kind='POPUP', data_type='NUMBER', heading='الصنف المعاد تغليفه', maxlen=5,
         lov='SPSS4300_REPACKAGED_RESULTS', read_only=RO_OUT, each_row=True,
         comment=S_ + 'RSLTD_ITEM_SEQ (not on a canvas: copied from the current BA_RPKG_RSLTD_ITEMS row by CGFK$OTI_RRI_FK; '
                      'a column chosen from the results of a repackaged item - spec D3)'),
    dict(name='VSSL_ITEM_SEQ', kind='POPUP', data_type='NUMBER', heading='م.صنف البوليصه', maxlen=5, lov='SPSS4300_BL_ITEMS',
         read_only=RO_OUT_BL, each_row=True,
         comment=S_ + 'VSSL_ITEM_SEQ (KEY-LISTVAL / VBI_BUT LOV form LOV_VSSL_BL_ITEMS; entrable for export only; '
                      'WHEN-VALIDATE-ITEM - spec D7)'),
    dict(name='OUT_PKGS_QTY', kind='TEXT', data_type='NUMBER', heading='الكمية المخرجة', req=True, maxlen=18,
         default_item='P4300_OUT_QTY_DEFAULT', read_only=RO_OUT, each_row=True,
         comment=S_ + 'OUT_PKGS_QTY (Required; WHEN-NEW-ITEM-INSTANCE default = the item balance; WHEN-VALIDATE-ITEM '
                      '18-360 / 18-365, transhipment / transit / export equalities, the whole balance sets the weight)'),
    dict(name='OUT_PKGS_WGT', kind='TEXT', data_type='NUMBER', heading='الوزن المخرج', req=True, maxlen=18, decimal=True,
         default_item='P4300_OUT_WGT_DEFAULT', read_only=RO_OUT, each_row=True,
         comment=S_ + 'OUT_PKGS_WGT (Required; WHEN-VALIDATE-ITEM 18-370 / 18-375 / 18-8, transhipment / transit / export '
                      'equalities)'),
    dict(name='OUT_ITEM_RMRKS', kind='TEXT', data_type='VARCHAR2', heading='ملاحظات', maxlen=240, read_only=RO_OUT,
         each_row=True, comment=S_ + 'OUT_ITEM_RMRKS'),
]

OUT_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')"

OUT_ARGS = ('P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, ROW_ID => :ROW_ID, '
            'RSLTD_ITEM_SEQ => :RSLTD_ITEM_SEQ, VSSL_ITEM_SEQ => :VSSL_ITEM_SEQ, OUT_PKGS_QTY => :OUT_PKGS_QTY')

GRID_VALIDATIONS = (
    _required(R_OUT, 'BA_OUT_ITEMS', [('OUT_PKGS_QTY', 'الكمية المخرجة'), ('OUT_PKGS_WGT', 'الوزن المخرج')], OUT_ROW)
    + [(R_OUT, 'BA_OUT_ITEMS RSLTD_ITEM_SEQ VALIDATION', 'RSLTD_ITEM_SEQ',
        'RETURN SPSS4300.RSLTD_ITEM_SEQ_VALIDATION(P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, RSLTD_ITEM_SEQ => :RSLTD_ITEM_SEQ);',
        OUT_ROW, 'BA_OUT_ITEMS relation CGFK$OTI_RRI_FK + WHEN-VALIDATE-RECORD (18-355)'),
       (R_OUT, 'BA_OUT_ITEMS VSSL_ITEM_SEQ VALIDATION', 'VSSL_ITEM_SEQ',
        'RETURN SPSS4300.VSSL_ITEM_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, VSSL_ITEM_SEQ => :VSSL_ITEM_SEQ);',
        OUT_ROW, 'BA_OUT_ITEMS.VSSL_ITEM_SEQ.WHEN-VALIDATE-ITEM (export: required)'),
       (R_OUT, 'BA_OUT_ITEMS OUT_PKGS_QTY VALIDATION', 'OUT_PKGS_QTY',
        'RETURN SPSS4300.OUT_PKGS_QTY_VALIDATION(%s);' % OUT_ARGS,
        OUT_ROW, 'BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-VALIDATE-ITEM (18-360 / 18-365 / equalities)'),
       (R_OUT, 'BA_OUT_ITEMS OUT_PKGS_WGT VALIDATION', 'OUT_PKGS_WGT',
        'RETURN SPSS4300.OUT_PKGS_WGT_VALIDATION(%s, OUT_PKGS_WGT => :OUT_PKGS_WGT);' % OUT_ARGS,
        OUT_ROW, 'BA_OUT_ITEMS.OUT_PKGS_WGT.WHEN-VALIDATE-ITEM (18-370 / 18-375 / 18-8 / equalities)')])

OUT_SAVE = ('SPSS4300.BA_OUT_ITEMS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
            'P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, P_JOB_ID => :P_JOB_ID, P_USER_TYPE => :V_USR_TYPE, '
            'RSLTD_ITEM_SEQ => :RSLTD_ITEM_SEQ, VSSL_ITEM_SEQ => :VSSL_ITEM_SEQ, OUT_PKGS_QTY => :OUT_PKGS_QTY, '
            'OUT_PKGS_WGT => :OUT_PKGS_WGT, OUT_ITEM_RMRKS => :OUT_ITEM_RMRKS);')

GRID = dict(key=R_OUT, block='BA_OUT_ITEMS', title='أصناف طلب الإخراج', sql=OUT_SQL, cols=OUT_COLUMNS,
            ops='i:u:d', uid='430000000410', empty='لا توجد أصناف مخرجة لهذا الصنف', save=OUT_SAVE, seq=40,
            src='SPSS4300.BA_OUT_ITEMS (base table BA_OUT_ITEMS, 2 rows, detail of BA_OUT_REQS and of the storage item / '
                'its result, insert / update / delete; query only by SET_OUT_ORDER_STATUS or a BL of EDI_STA_CD 4; a '
                'delivered / transhipped / transit row is not updated or deleted)')

FORM_DML = "'DML'"   # marker: Process form (NATIVE_FORM_DML)

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"

REQUEST_UPDATE = SAVE_ + ' AND NOT ' + RO_REQ

REQUEST_DELETE = DELETE_ + ' AND NOT ' + RO_REQ

CREATE_OR_UPDATE = '%s OR (%s)' % (CREATE, REQUEST_UPDATE)

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS4300.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of BA_OUT_REQS, URL-safe from page 430001)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P4300_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P4300_MODULE_ID, FORM_NAME => 'SPSS4300');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P4300_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form BA_OUT_REQS', FORM_INIT, None, 'block BA_OUT_REQS fetch', None, R_REQ),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS4300.POST_QUERY(P_PORT_CD => :P4300_PORT_CD, P_L_SDP_PORT_NAME => :P4300_L_SDP_PORT_NAME);',
     ':P4300_ROW_ID IS NOT NULL', 'BA_OUT_REQS.POST-QUERY (port name)', None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS4300.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P4300_PORT_CD, '
     'P_OUT_REQ_DT => :P4300_OUT_REQ_DT, P_L_SDP_PORT_NAME => :P4300_L_SDP_PORT_NAME);',
     ':P4300_ROW_ID IS NULL AND :P4300_OUT_REQ_DT IS NULL',
     'BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE (port of the user) + OUT_REQ_DT today', None, None),
    ('BEFORE_HEADER', 70, 'BA_STRG_REQ_ITEMS PRE-QUERY',
     ':P4300_ITEM_ROW_ID := SPSS4300.BA_STRG_REQ_ITEMS_PRE_QUERY(P_PAGE_PK => :P0_PAGE_PK, '
     'P_STRG_REQ_NBR => CASE WHEN :P4300_ITEM_PAGE_PK = :P0_PAGE_PK THEN :P4300_STRG_REQ_NBR END, '
     'P_STRG_REQ_DT => CASE WHEN :P4300_ITEM_PAGE_PK = :P0_PAGE_PK THEN :P4300_STRG_REQ_DT END, '
     'P_STRD_ITEM_SEQ => CASE WHEN :P4300_ITEM_PAGE_PK = :P0_PAGE_PK THEN :P4300_STRD_ITEM_SEQ END);\n'
     ':P4300_ITEM_PAGE_PK := :P0_PAGE_PK;',
     None, 'BA_STRG_REQ_ITEMS.PRE-QUERY (:GLOBAL.EXEC_QUERY_NOW: the chosen STRG_REQ_NBR / STRD_ITEM_SEQ, Per Session, only '
     'while the request is the one they were chosen on; else DEFAULT_WHERE: an item with out items of the request)',
     None, None),
    ('BEFORE_HEADER', 80, 'Initialize form BA_STRG_REQ_ITEMS', FORM_INIT, None, 'block BA_STRG_REQ_ITEMS fetch', None, R_ITEM),
    ('BEFORE_HEADER', 90, 'BA_STRG_REQ_ITEMS POST-QUERY',
     'SPSS4300.BA_STRG_REQ_ITEMS_POST_QUERY(P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, '
     'P_STRD_PT_PKG_TYPE_DESC => :P4300_STRD_PT_PKG_TYPE_DESC, P_L_BSC_CNTNR_MRK => :P4300_L_BSC_CNTNR_MRK);',
     ':P4300_ITEM_ROW_ID IS NOT NULL', 'BA_STRG_REQ_ITEMS.POST-QUERY (package type name, container mark)', None, None),
    ('BEFORE_HEADER', 95, 'OUT ITEM DEFAULTS',
     'SPSS4300.OUT_ITEM_DEFAULTS(P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, '
     'P_OUT_QTY_DEFAULT => :P4300_OUT_QTY_DEFAULT, P_OUT_WGT_DEFAULT => :P4300_OUT_WGT_DEFAULT);',
     ':P4300_ITEM_ROW_ID IS NOT NULL', 'BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-NEW-ITEM-INSTANCE (defaults of a new out item)',
     None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS',
     ':P4300_ADJ_FUNS := SPSS4300.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID);',
     None, 'PU ADJ_FUNS (allow-list of the side menu)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P4300_MODULE_ID, P_HERO_TITLE => :P4300_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS4300.EXEC_FUNS(FUNCTION_CODE => :P4300_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, '
     'P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, %s, P_MESSAGE => :P4300_FUNCTION_MESSAGE);' % USERS,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (data functions; TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P4300_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS4300.PRE_QUERY(P_PORT_CD => :P4300_PORT_CD, P_OUT_REQ_NBR => :P4300_OUT_REQ_NBR);',
     ":REQUEST = 'EXECUTE_QUERY'", 'OUT_REQ_NBR.WHEN-VALIDATE-ITEM (EXECUTE_QUERY, block ORDER BY OUT_REQ_DT DESC)',
     None, None),
    ('AFTER_SUBMIT', 10, 'BA_OUT_REQS PRE-INSERT',
     'SPSS4300.PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_PORT_CD => :P4300_PORT_CD, P_OUT_REQ_DT => :P4300_OUT_REQ_DT, '
     'P_OUT_DIRECTION_CD => :P4300_OUT_DIRECTION_CD, P_IMPR_NBR => :P4300_IMPR_NBR, %s, P_OUT_OWNR_NM => :P4300_OUT_OWNR_NM, '
     'P_SHPG_AGNT_NBR => :P4300_SHPG_AGNT_NBR, P_COLL_ORDR_STA => :P4300_COLL_ORDR_STA, '
     'P_OUT_REQ_NBR => :P4300_OUT_REQ_NBR);' % USERS,
     CREATE, 'BA_OUT_REQS.PRE-INSERT (CHK_AGNT_INV, 18-191 / 18-192, owner, number in the fiscal year, ACTIVITY 18-11-1)',
     None, None),
    ('AFTER_SUBMIT', 20, 'BA_OUT_REQS PRE-UPDATE',
     'SPSS4300.PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, P_OUT_DIRECTION_CD => :P4300_OUT_DIRECTION_CD, '
     'P_IMPR_NBR => :P4300_IMPR_NBR, P_OUT_OWNR_NM => :P4300_OUT_OWNR_NM, %s);' % USERS,
     REQUEST_UPDATE, 'BA_OUT_REQS.PRE-UPDATE (18-191 / 18-192, ACTIVITY 18-11-2)', None, None),
    ('AFTER_SUBMIT', 30, 'BA_OUT_REQS PRE-DELETE', 'SPSS4300.PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, %s);' % USERS,
     REQUEST_DELETE, 'BA_OUT_REQS.KEY-DELREC + CGRI$CHK_BA_OUT_REQS + PRE-DELETE (ACTIVITY 18-11-3)', None, None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML, '%s OR (%s) OR (%s)' % (CREATE, REQUEST_UPDATE, REQUEST_DELETE),
     'block BA_OUT_REQS DML (TOOLBAR.SAVE / KEY-F5 COMMIT, KEY-DELREC)', SAVED, R_REQ),
    ('AFTER_SUBMIT', 50, 'P0_PAGE_PK',
     ':P0_PAGE_PK := SPSS4300.REQUEST_PAGE_PK(P_PORT_CD => :P4300_PORT_CD, P_OUT_REQ_NBR => :P4300_OUT_REQ_NBR, '
     'P_OUT_REQ_DT => :P4300_OUT_REQ_DT);',
     CREATE, 'f345 key of the inserted request (the record stays current after COMMIT_FORM)', None, None),
    ('AFTER_SUBMIT', 110, 'BA_OUT_ITEMS - Save Interactive Grid Data', 'IG:' + R_OUT,
     ":P0_PAGE_PK IS NOT NULL AND :P4300_ITEM_ROW_ID IS NOT NULL AND :REQUEST = 'SAVE'",
     'block BA_OUT_ITEMS DML (PRE-INSERT sequence, WHEN-VALIDATE-RECORD / WHEN-REMOVE-RECORD balance arithmetic, '
     'CGRI$CHK_BA_OUT_ITEMS; TOOLBAR.SAVE COMMIT)', SAVED, None),
    ('AFTER_SUBMIT', 120, 'ADJUST_ITEM_QTY_WGT',
     'SPSS4300.ADJUST_ITEM_QTY_WGT(P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID);',
     ":P0_PAGE_PK IS NOT NULL AND :P4300_ITEM_ROW_ID IS NOT NULL AND :REQUEST = 'SAVE'",
     'FORM.POST-DATABASE-COMMIT -> PU ADJUST_ITEM_QTY_WGT (balances recomputed from the out items - spec D2)', None, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P4300_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

EXECUTE_QUERY = ":REQUEST = 'EXECUTE_QUERY'"

VALIDATIONS = [   # name, item, code, condition, source
    required('OUT_REQ_NBR', 'طلب الأخراج', EXECUTE_QUERY, 'BA_OUT_REQS.OUT_REQ_NBR (query key)'),
    ('OUT_REQ_NBR VALIDATION', 'OUT_REQ_NBR',
     'RETURN SPSS4300.OUT_REQ_NBR_VALIDATION(P_PORT_CD => :P4300_PORT_CD, P_OUT_REQ_NBR => :P4300_OUT_REQ_NBR);',
     EXECUTE_QUERY, 'BA_OUT_REQS.OUT_REQ_NBR.WHEN-VALIDATE-ITEM (18-405)'),
    required('PORT_CD', 'رمز الجمرك', CREATE, 'BA_OUT_REQS.PORT_CD (Required = true)'),
    ('PORT_CD VALIDATION', 'PORT_CD', 'RETURN SPSS4300.PORT_CD_VALIDATION(P_PORT_CD => :P4300_PORT_CD);', CREATE,
     'BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM (18-200)'),
    required('OUT_REQ_DT', 'تاريخه', CREATE, 'BA_OUT_REQS.OUT_REQ_DT (Required = true)'),
    ('OUT_REQ_DT VALIDATION', 'OUT_REQ_DT',
     'RETURN SPSS4300.OUT_REQ_DT_VALIDATION(P_OUT_REQ_DT => :P4300_OUT_REQ_DT, P_STRG_REQ_DT => NULL);',
     CREATE, 'BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM (Hijri date, 18-290; 18-380 needs a storage item: none yet)'),
    required('OUT_DIRECTION_CD', 'سبب الأخراج', CREATE_OR_UPDATE, 'BA_OUT_REQS.OUT_DIRECTION_CD (Required = true)'),
    ('OUT_DIRECTION_CD VALIDATION', 'OUT_DIRECTION_CD',
     'RETURN SPSS4300.OUT_DIRECTION_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_OUT_DIRECTION_CD => :P4300_OUT_DIRECTION_CD);',
     REQUEST_UPDATE, 'BA_OUT_REQS.OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM (transhipment storage requests)'),
    ('IMPR_NBR VALIDATION', 'IMPR_NBR',
     'RETURN SPSS4300.IMPR_NBR_VALIDATION(P_PORT_CD => :P4300_PORT_CD, P_IMPR_NBR => :P4300_IMPR_NBR, '
     'P_OUT_DIRECTION_CD => :P4300_OUT_DIRECTION_CD);',
     CREATE_OR_UPDATE, 'BA_OUT_REQS.IMPR_NBR.KEY-NEXT-ITEM (18-220 / 18-191)'),
    ('BL_SEQ VALIDATION', 'BL_SEQ',
     'RETURN SPSS4300.BL_SEQ_VALIDATION(P_PORT_CD => :P4300_PORT_CD, P_MFST_TYPE => :P4300_MFST_TYPE, '
     'P_MFST_NBR => :P4300_MFST_NBR, P_MFST_DT => :P4300_MFST_DT, P_BL_SEQ => :P4300_BL_SEQ, '
     'P_OUT_DIRECTION_CD => :P4300_OUT_DIRECTION_CD);',
     CREATE_OR_UPDATE, 'BA_OUT_REQS.BL_SEQ.WHEN-VALIDATE-ITEM (export: a BL of the manifest)'),
]

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every request of the port while the search text is empty (user request',
    '-- 2026-11-26). LOV form LOV_BA_OUT_REQS of OUT_REQ_NBR.KEY-LISTVAL / OUT_LOV_BUT: P_PORT_CD / P_REQ_NBR of the',
    '-- request (PORT_CD = NVL(:PARAMETER.P_PORT_CD, PORT_CD), OUT_REQ_NBR = NVL(:PARAMETER.P_REQ_NBR, OUT_REQ_NBR)); the',
    '-- direction and the status by their meaning. ORDER BY OUT_REQ_DT DESC not kept: no ORDER BY and no grid sorting',
    '-- (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(r.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               r.out_req_nbr, FORMS_APX.HIJRI_TEXT(r.out_req_dt) AS out_req_dt, dir.rv_meaning AS out_direction,',
    '               r.out_ownr_nm, r.impr_nbr, sta.rv_meaning AS req_sta',
    '          FROM ba_out_reqs r, cg_ref_codes dir, cg_ref_codes sta',
    '         WHERE r.port_cd = NVL(:P430001_P_PORT_CD, r.port_cd)',
    '           AND (:P430001_P_REQ_NBR IS NULL OR r.out_req_nbr = :P430001_P_REQ_NBR)',
    "           AND dir.rv_domain (+) = 'BA_DIRECTION_TYPES' AND dir.rv_low_value (+) = TO_CHAR(r.out_direction_cd)",
    "           AND sta.rv_domain (+) = 'REQUEST_STATUS' AND sta.rv_low_value (+) = TO_CHAR(r.req_sta_cd)) x",
    " WHERE (:P430001_SEARCH IS NULL OR INSTR(UPPER(x.out_req_nbr || '|' || x.out_req_dt || '|' || x.out_direction || '|' ||",
    "                   x.out_ownr_nm || '|' || x.impr_nbr || '|' || x.req_sta), UPPER(TRIM(:P430001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [   # LOV_BA_OUT_REQS items in canvas order
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('OUT_REQ_NBR', 'رقم طلب الإخراج', 'NUMBER', 'link'),
    ('OUT_REQ_DT', 'تاريخه', 'VARCHAR2', 'text'), ('OUT_DIRECTION', 'سبب الإخراج', 'VARCHAR2', 'text'),
    ('OUT_OWNR_NM', 'المستفيد', 'VARCHAR2', 'text'), ('IMPR_NBR', 'رقم المستورد', 'NUMBER', 'text'),
    ('REQ_STA', 'حالة الطلب', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_REQ_NBR']

SEARCH_PARAMETERS = ('-- OUT_REQ_NBR.KEY-LISTVAL / CALL_OUT_REQ_NBR_LOV: Add_Parameter P_PORT_CD / P_REQ_NBR of the request\n'
                     ':P430001_P_PORT_CD := :P4300_PORT_CD;\n'
                     ':P430001_P_REQ_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P4300_OUT_REQ_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

SEARCH_DIALOG_JS = ("apex.navigation.dialog($v('P0_SEARCH_URL'), {title: 'بحث', height: '800', width: '1800', "
                    "maxWidth: '100%', modal: true}, 't-Dialog-page--standard', apex.jQuery(document));")

# codes of the side menu (PU ADJ_FUNS / EXEC_FUNS; TMPLT functions of SPSS4300 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['OUT_ALL', 'OUT_SELECTED_ITEMS', 'DEL_ALL', 'TRNFR2REVIEW', 'REJECT_REQ', 'ACCEPT_REQ', 'CRRCT_REQ',
             'OPEN_IN_ITEMS', 'OPEN_OUT_ITEMS', 'PRINT_REQ']

CONFIRM_JS = ("if ($v('P4300_CONFIRM_TEXT')) { apex.message.confirm($v('P4300_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("var t = $v('P4300_CALL_TARGET'), u = $v('P4300_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (t === '_blank') { window.open(u, '_blank'); } else if (u) "
               "{ apex.navigation.redirect(u); }")

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('OUT_REQ_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4300_OUT_REQ_NBR'), ('NOT_NULL', None), False,
     [fos('SPSS4300.OUT_REQ_NBR_VALIDATE_ITEM(P_PORT_CD => :P4300_PORT_CD, P_OUT_REQ_NBR => :P4300_OUT_REQ_NBR, '
          'P_OUT_REQ_EXISTS => :P4300_OUT_REQ_EXISTS);', I('PORT_CD', 'OUT_REQ_NBR'), I('OUT_REQ_EXISTS')),
      dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P4300_OUT_REQ_EXISTS', 'Y')),
      dict(action='JS', code=SEARCH_DIALOG_JS, when=('EQUALS', 'P4300_OUT_REQ_EXISTS', 'M'))],
     'BA_OUT_REQS.OUT_REQ_NBR.WHEN-VALIDATE-ITEM (0 -> 18-405; 1 -> EXECUTE_QUERY; > 1 -> CALL_OUT_REQ_NBR_LOV = '
     'search page 430001)'),
    ('PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4300_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS4300.PORT_CD_VALIDATION(P_PORT_CD => :P4300_PORT_CD)', I('PORT_CD'))],
     'BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM (18-200; the name is the Additional Output of the Popup LOV)'),
    ('OUT_REQ_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4300_OUT_REQ_DT'), ('NOT_NULL', None), False,
     [chk('SPSS4300.OUT_REQ_DT_VALIDATION(P_OUT_REQ_DT => :P4300_OUT_REQ_DT, P_STRG_REQ_DT => :P4300_STRG_REQ_DT)',
          I('OUT_REQ_DT', 'STRG_REQ_DT'))],
     'BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE, 18-290, 18-380)'),
    ('OUT_DIRECTION_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4300_OUT_DIRECTION_CD'), None, False,
     [fos('SPSS4300.OUT_DIRECTION_CD_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_OUT_DIRECTION_CD => :P4300_OUT_DIRECTION_CD, '
          'P_OUT_OWNR_NM => :P4300_OUT_OWNR_NM, P_IMPR_NBR => :P4300_IMPR_NBR, P_MFST_TYPE => :P4300_MFST_TYPE, '
          'P_MFST_NBR => :P4300_MFST_NBR, P_MFST_DT => :P4300_MFST_DT, P_BL_SEQ => :P4300_BL_SEQ);',
          I('OUT_DIRECTION_CD', 'OUT_OWNR_NM', 'IMPR_NBR', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'BL_SEQ'),
          I('OUT_OWNR_NM', 'IMPR_NBR', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'BL_SEQ'))],
     'BA_OUT_REQS.OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM (transhipment storage requests; export clears owner / importer and '
     'sets MFST_TYPE 2, other directions clear the manifest - the entrable part is the Read Only conditions, spec D6)'),
    ('IMPR_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4300_IMPR_NBR'), None, False,
     [chk('SPSS4300.IMPR_NBR_VALIDATION(P_PORT_CD => :P4300_PORT_CD, P_IMPR_NBR => :P4300_IMPR_NBR, '
          'P_OUT_DIRECTION_CD => :P4300_OUT_DIRECTION_CD)', I('PORT_CD', 'IMPR_NBR', 'OUT_DIRECTION_CD'))],
     'BA_OUT_REQS.IMPR_NBR.KEY-NEXT-ITEM (18-220 / 18-191; the name is the Additional Output of the Popup LOV)'),
    ('BL_SEQ WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4300_BL_SEQ'), ('NOT_NULL', None), False,
     [chk('SPSS4300.BL_SEQ_VALIDATION(P_PORT_CD => :P4300_PORT_CD, P_MFST_TYPE => :P4300_MFST_TYPE, '
          'P_MFST_NBR => :P4300_MFST_NBR, P_MFST_DT => :P4300_MFST_DT, P_BL_SEQ => :P4300_BL_SEQ, '
          'P_OUT_DIRECTION_CD => :P4300_OUT_DIRECTION_CD)',
          I('PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'BL_SEQ', 'OUT_DIRECTION_CD'))],
     'BA_OUT_REQS.BL_SEQ.WHEN-VALIDATE-ITEM (export: a BL of the manifest)'),
    ('STRG_REQ_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4300_STRG_REQ_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS4300.STRG_REQ_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_STRG_REQ_NBR => :P4300_STRG_REQ_NBR, '
          'P_STRG_REQ_DT => :P4300_STRG_REQ_DT)', I('STRG_REQ_NBR', 'STRG_REQ_DT'))],
     'BA_STRG_REQ_ITEMS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM / PU CALL_STRG_REQ_NBR_LOV (18-305 / 18-380 / transhipment purpose '
     '/ goods origin against the direction; the date is the Additional Output of the Popup LOV)'),
    ('STRD_ITEM_SEQ WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4300_STRD_ITEM_SEQ'), ('NOT_NULL', None), False,
     [chk('SPSS4300.STRD_ITEM_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_STRG_REQ_NBR => :P4300_STRG_REQ_NBR, '
          'P_STRG_REQ_DT => :P4300_STRG_REQ_DT, P_STRD_ITEM_SEQ => :P4300_STRD_ITEM_SEQ)',
          I('STRG_REQ_NBR', 'STRG_REQ_DT', 'STRD_ITEM_SEQ')),
      dict(action='SUBMIT', request='ITEM_QUERY')],
     'BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM (18-193 / taken by another out request) + :GLOBAL.EXEC_QUERY_NOW '
     '(EXECUTE_QUERY of the chosen item) - spec D1'),
    ('BA_OUT_ITEMS OUT_PKGS_QTY WHEN-VALIDATE-ITEM', 'change', ('COLUMN', R_OUT, 'OUT_PKGS_QTY'), None, False,
     [native('SPSS4300.OUT_PKGS_QTY_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, '
             'ROW_ID => :ROW_ID, RSLTD_ITEM_SEQ => :RSLTD_ITEM_SEQ, VSSL_ITEM_SEQ => :VSSL_ITEM_SEQ, '
             'OUT_PKGS_QTY => :OUT_PKGS_QTY, OUT_PKGS_WGT => :OUT_PKGS_WGT);',
             ['P4300_ITEM_ROW_ID', 'ROW_ID', 'RSLTD_ITEM_SEQ', 'VSSL_ITEM_SEQ', 'OUT_PKGS_QTY', 'OUT_PKGS_WGT'],
             ['OUT_PKGS_WGT'])],
     'BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-VALIDATE-ITEM (18-360 / 18-365 / equalities; the whole balance sets OUT_PKGS_WGT)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P4300_FUNCTION_CODE := '%s';\nSPSS4300.CHECK_FUNCTION(FUNCTION_CODE => '%s', P_PAGE_PK => :P0_PAGE_PK, "
          "P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, P_CONFIRM_TEXT => :P4300_CONFIRM_TEXT);" % (code, code),
          I('ITEM_ROW_ID'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules, then the CONFIRM of PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS4300.CALL_FUNCTION(FUNCTION_CODE => :P4300_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, '
          'P_ITEM_ROW_ID => :P4300_ITEM_ROW_ID, P_MODULE_ID => :P4300_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
          'APP_ID => :APP_ID, P_CALL_URL => :P4300_CALL_URL, P_CALL_TARGET => :P4300_CALL_TARGET);',
          I('FUNCTION_CODE', 'MODULE_ID', 'ITEM_ROW_ID'), I('CALL_URL', 'CALL_TARGET')),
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
-- File        : apex/SPSS4300/f345_spss4300.sql
-- Generated by: Claude Code (scripts/gen_apex_spss4300.py, step 04) from
--               analysis/SPSS4300/SPSS4300_apex_page_spec.md, %s, form SPSS4300 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: native Form region on BA_OUT_REQS
--               (key ROWID, i:u:d) + Region Display Selector with the fetch-only native Form region BA_STRG_REQ_ITEMS
--               (key ROWID), the read-only Interactive Grid BA_RPKG_RSLTD_ITEMS and the editable Interactive Grid
--               BA_OUT_ITEMS (PL/SQL row save), side-menu functions (custom events, EXECUTE_FUNCTION), one-line
--               calls into package SPSS4300 (version 001), FORMS_APX and LOV_APX (027).
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 4300 (main), 430001 (search = LOV_BA_OUT_REQS).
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
        ('p_page_comment', src('SPSS4300.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS4300.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-sign-out" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">منطقة الإيداع</div><div class="cg-hero-t">&P4300_HERO_TITLE.</div>'
            '<div class="cg-hero-d">إخراج أصناف طلبات التخزين المقبولة وأرصدتها</div></div></div></div>')
    nid('4300:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('4300:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('BA_OUT_REQS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS4300.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_REQ, 'طلب إخراج بضائع من منطقة الإيداع', 'BA_OUT_REQS', 10, 'BA_OUT_REQS', 'i:u:d',
                        'SPSS4300.BA_OUT_REQS (master, single record, base table BA_OUT_REQS, insert / update / delete; '
                        'query only by PU SET_OUT_ORDER_STATUS; key mode ROWID) / spec 3'))
    # Region Display Selector of the three detail blocks of canvas CG$PAGE_1 (user rule 2026-12-02: more than one detail
    # block -> Region Display Selector with Show All, template Tabs Container; no tab canvas in SPSS4300), as SPSS4200
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('التفاصيل')), ('p_region_name', q('BA_OUT_REQS_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '15'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS4300 detail blocks BA_STRG_REQ_ITEMS / BA_RPKG_RSLTD_ITEMS / BA_OUT_ITEMS of canvas '
                               'CG$PAGE_1 (3 details, no tab canvas) -> Region Display Selector with Show All (template Tabs Container) / spec 2'))]))
    A(form_region_child(R_ITEM, 'صنف التخزين', 'BA_STRG_REQ_ITEMS', 20, 'BA_STRG_REQ_ITEMS', None,
                        'SPSS4300.BA_STRG_REQ_ITEMS (single record of BA_STRG_REQ_ITEMS chosen by STRG_REQ_NBR / '
                        'STRD_ITEM_SEQ or the first item with out items of the request; fetch only - its balances move '
                        'with the out items on the server; key mode ROWID; shown after the request is saved, spec D1) / '
                        'spec 3', rds=True, condition=RECORD))
    # read-only results grid (no item of BA_RPKG_RSLTD_ITEMS is entrable in SPSS4300) in the Region Display Selector
    rg = list_grid(PG, RSLT_GRID, None, None)
    rg[0] = rg[0].replace(",p_plug_display_sequence=>%d\n" % RSLT_GRID['seq'],
                          ",p_plug_display_sequence=>%d\n,p_include_in_reg_disp_sel_yn=>'Y'\n" % RSLT_GRID['seq'], 1)
    assert "p_include_in_reg_disp_sel_yn=>'Y'" in rg[0], 'RDS flag of the results grid'
    P_.extend(rg)
    g = GRID
    nid(g['key'], 1)
    A(call('create_page_plug', [
        ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])),
        ('p_include_in_reg_disp_sel_yn', q('Y')), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        # only with a storage item (Forms: no detail rows without the master record) - rows typed without one would be
        # dropped by the save process under the success message (SPSS4200 review fix 2)
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P4300_ITEM_ROW_ID')),
        ('p_plug_comment', src(g['src'] + ' / spec 3; shown only with a storage item (P4300_ITEM_ROW_ID)'))]))
    P_.extend(grid_row_columns(g['key']))
    for i, c in enumerate(g['cols']):
        A(grid_column(g['key'], c, (i + 3) * 10))
    P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                            [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], 3))
    UNCERTAIN.add('Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD (Mode) / 02 Y (Include Show All) / '
                  '03 N (Remember Last Selection) - f202604 DCLN2150 shows only 02 = N; region template Tabs Container on a '
                  'selector region (no example); p_include_in_reg_disp_sel_yn on the detail regions; cg-rds has no rule in f345')
    UNCERTAIN.add('two native Form regions on one page: BA_OUT_REQS i:u:d with its Process form (p_region_id), '
                  'BA_STRG_REQ_ITEMS not editable (p_is_editable false) with NATIVE_FORM_INIT only - the balances are '
                  'saved by package calls, as SPSS4200')
    UNCERTAIN.add('decimal grid column OUT_PKGS_WGT: Text Field on NUMBER data without the number_only class '
                  '(the page 0 handler keeps digits only), as SPSS4121')
    UNCERTAIN.add('read-only results grid in a Region Display Selector: list_grid region + p_include_in_reg_disp_sel_yn Y '
                  'and display condition EXPRESSION :P4300_ITEM_ROW_ID IS NOT NULL')
    nid('4300:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('4300:branch:STAY')), ('p_branch_name', q('SPSS4300 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:4300:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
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
        key = '4300:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_tabular_form_region_id', ref(rk)), ('p_validation_name', q(name)),
            ('p_validation_sequence', str(100 + n * 10)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
            ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS4300.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)')
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '4300:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS4300 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS4300 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        elif code.startswith('IG:'):
            rk = code[3:]
            A(process(key, seq, point, name, None, cond, 'SPSS4300 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=rk,
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS4300 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('CALL_FUNCTION: APEX_PAGE.GET_URL of a module page; the report link opens in a new tab (as SPSS2400)')
    UNCERTAIN.add('grid column DA (Change of OUT_PKGS_QTY) with NATIVE_EXECUTE_PLSQL_CODE returning the column OUT_PKGS_WGT')
    return block('application/pages/page_04300', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS4300 OUT_REQ_NBR.KEY-LISTVAL / OUT_LOV_BUT / PU CALL_OUT_REQ_NBR_LOV -> LOV form '
                               'LOV_BA_OUT_REQS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة طلبات إخراج بضائع من منطقة الإيداع')),
        ('p_region_name', q('BA_OUT_REQS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_BA_OUT_REQS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='BA_OUT_REQS_SEARCH', title='طلبات الإخراج', seq=20, uid='430001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P430001_SEARCH'] + ['P430001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_BA_OUT_REQS.BA_OUT_REQS (requests of NVL(P_PORT_CD, PORT_CD), optional request number); one '
                 'search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:4300:&SESSION.::&DEBUG.:4300:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P430001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_BA_OUT_REQS query criteria (QBE of OUT_REQ_NBR, OUT_REQ_DT, OUT_DIRECTION_CD ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P430001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_BA_OUT_REQS :PARAMETER.%s (Add_Parameter of SPSS4300 '
                                                    'CALL_OUT_REQ_NBR_LOV; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS4300 OUT_REQ_NBR.KEY-LISTVAL / CALL_OUT_REQ_NBR_LOV (Add_Parameter of the request; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_BA_OUT_REQS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS4300 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_BA_OUT_REQS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P430001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_BA_OUT_REQS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P430001_SEARCH'))], refresh],
             'LOV_BA_OUT_REQS new search criteria / spec 3')]:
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS4300', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS4300', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
