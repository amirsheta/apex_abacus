# -*- coding: utf-8 -*-
"""
gen_apex_spss5100.py - step 04: APEX 21.2 component export of SPSS5100 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS5100 (sea delivery orders, أذونات التسليم, window "Sea Dlvy Orders"): the delivery order SEA_DLVY_ORDERS
(1 row, insert / update / delete) with the tab canvas CG$TAB_1 (transfer voyage, manifest / owner, status, declaration,
statistical declaration, new order, EDI, discharge contractor) and the detail block SEA_DLVY_ITEMS (insert = all items
of a BL, or of an out request in the storage area; delete = the whole BL / request), plus side-menu functions
(PU EXEC_FUNS). Module parameter P_DO_ISS_LOC (1 sea port, 2 storage area, 3 transfer voyage, 0 = of the order).
Layout: page 5100 = hero + editable Form region SEA_DLVY_ORDERS + Tabs Container CG_TAB_1 (Forms tab canvas) + the
add-items region with the read-only / delete grid SEA_DLVY_ITEMS. Search page 510001 = LOV form LOV_SEA_DLVY_ORDERS.
Cloned from scripts/gen_apex_spss7200.py (style of gen_apex_spss2160.py) on scripts/gen_common/.

Design: analysis/SPSS5100/SPSS5100_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS5100/f345_spss5100.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS5100/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss5100.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS5100'
PG, PG_SEARCH = 5100, 510001
PI = 'P5100_'
SHARED_BASE = 85100                # SPSS forms: 8 + form number
TITLE = 'أذونات التسليم'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

MFST = dict(P_PORT_ITEM='P5100_MFST_PORT_CD', P_MFST_TYPE_ITEM='P5100_MFST_TYPE')
MFST_KEY = dict(MFST, P_MFST_NBR_ITEM='P5100_MFST_NBR', P_MFST_DT_ITEM='P5100_MFST_DT')

LOVS = [   # name, LOV_APX call, list columns (Popup LOV; None = Select List), source
    ('SPSS5100_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', **MFST),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'),
      ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'SEA_DLVY_ORDERS.MFST_NBR (VSSL_MFSL_LOV_BUT: LOV form LOV_VSSL_MFSTS of the inward manifests, type 1; bound to '
     'P5100_MFST_PORT_CD / P5100_MFST_TYPE)'),
    ('SPSS5100_MANIFEST_OWNERS', lov_apx.call('LOV_MANIFEST_OWNERS', **MFST_KEY),
     [('D', 'رقم المالك', 'NUMBER'), ('OWNER_NAME', 'اسم المالك', 'VARCHAR2'), ('IMPR_NBR', 'رقم المستورد', 'NUMBER')],
     'SEA_DLVY_ORDERS.OWNER_NBR (BO_LOV_BUT: PU CALL_BL_OWNERS_LOV, LOV form LOV_BL_OWNERS of the manifest)'),
    ('SPSS5100_MANIFEST_BLS', lov_apx.call('LOV_MANIFEST_BLS', P_AGENT_ITEM='P5100_SHPG_AGNT_NBR', **MFST_KEY),
     [('D', 'مسلسل البوليصة', 'NUMBER'), ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2'), ('OWNER_NAME', 'المالك', 'VARCHAR2'),
      ('BL_CNTNRS_QTY', 'عدد الحاويات', 'NUMBER'), ('BL_TOT_ITEMS', 'عدد الأصناف', 'NUMBER')],
     'SEA_DLVY_ITEMS.BL_SEQ2 (KEY-LISTVAL CGFK$SEA_DLVY_ITEMS_BL_SEQ2 / LOV form LOV_VSSL_BLS of the manifest of the order)'),
    ('SPSS5100_TRANSFER_VOYAGES', lov_apx.call('LOV_SEA_TRANSFER_VOYAGES', P_SOURCE_PORT_ITEM='P5100_MFST_PORT_CD',
                                               P_DEST_PORT_ITEM='P5100_PORT_CD'),
     [('D', 'رقم الرحلة', 'NUMBER'), ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2'), ('TRNF_LETR_NBR', 'خطاب النقل', 'VARCHAR2'),
      ('VYG_ARVL_DT', 'تاريخ الوصول', 'VARCHAR2'), ('VYG_UNLD_DT', 'تاريخ التفريغ', 'VARCHAR2')],
     'SEA_DLVY_ORDERS.UB_VYG_NBR (VYG_LOV_BUT: LOV form LOV_SEA_TRNFR_VYGS from MFST_PORT_CD to PORT_CD)'),
    ('SPSS5100_TRANSFER_MANIFESTS', lov_apx.call('LOV_SEA_TRANSFER_MANIFESTS', P_SOURCE_PORT_ITEM='P5100_MFST_PORT_CD',
                                                 P_VYG_NBR_ITEM='P5100_UB_VYG_NBR', P_VYG_DT_ITEM='P5100_UB_VYG_DT'),
     [('D', 'مانفيست النقل', 'NUMBER'), ('VYG_MFST_DT', 'تاريخه', 'VARCHAR2'), ('VSSL_MFST_NBR', 'مانفيست الباخرة', 'NUMBER'),
      ('VSSL_MFST_DT', 'تاريخه', 'VARCHAR2'), ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2')],
     'SEA_DLVY_ORDERS.VYG_MFST_NBR (VYG_MFST_LOV_BUT: LOV form LOV_SEA_TRNFR_MFSTS; fills MFST_NBR / MFST_DT)'),
    ('SPSS5100_OUT_REQUESTS', lov_apx.call('LOV_BA_OUT_REQS', P_PORT_ITEM='P5100_PORT_CD', P_IMPORTER_ITEM='P5100_IMPR_NBR'),
     [('D', 'طلب الاخراج', 'NUMBER'), ('OUT_REQ_DT', 'تاريخ الاخراج', 'VARCHAR2'), ('OUT_OWNR_NM', 'المالك', 'VARCHAR2')],
     'SEA_DLVY_ITEMS.EXIT_REQ_NBR (KEY-LISTVAL LOV form LOV_BA_OUT_REQS of the importer; the shared LOV_BA_OUT_REQS '
     'is bound to P3140 items - not reused)'),
    ('SPSS5100_IMPORTERS', lov_apx.call('IMPORTERS', P_PORT_ITEM='P5100_PORT_CD'),
     [('D', 'رقم المستورد', 'NUMBER'), ('ARBC_IMPR_NAME', 'اسم المستورد', 'VARCHAR2')],
     'SEA_DLVY_ORDERS.IMPR_NBR (IMPR_LOV: LOV form LOV_IMPR of the port)'),
    ('LOV_CONTRACTOR_DISCHARGE_AREAS', lov_apx.call('LOV_CONTRACTOR_DISCHARGE_AREAS', P_PORT_ITEM='P5100_PORT_CD',
                                                    P_CONTRACTOR_ITEM='P5100_PORT_CNTRCTR_CD'),
     [('D', 'منطقة التفريغ', 'VARCHAR2'), ('DSCHRG_AREA_ANAME', 'اسم المنطقة', 'VARCHAR2')],
     'SEA_DLVY_ORDERS.DSCHRG_AREA_CD (DSCHRG_AREA_LOV_BUT: LOV form LOV_PRT_CNT_DSC_AREA, LOV_APX 060)'),
    ('LOV_DO_ISS_LOC', lov_apx.call('REFERENCE_CODES', P_DOMAIN='DO_ISS_LOC'), None,
     'SEA_DLVY_ORDERS.DO_ISS_LOC_CD (list item, CG_REF_CODES DO_ISS_LOC)'),
    ('LOV_DLVY_ORDER_STATUS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='DLVY_ORDER_STATUS'), None,
     'SEA_DLVY_ORDERS.DO_STA_CD (list item, CG_REF_CODES DLVY_ORDER_STATUS)'),
    ('LOV_STATS_STATUS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='STATS_STATUS'), None,
     'SEA_DLVY_ORDERS.L_SD_STATS_STATUS (list item, CG_REF_CODES STATS_STATUS)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_SHPG_AGNTS', 'LOV_PORT_CONTRACTORS', 'LOV_EDI_STAUS_CODES', 'LOV_SHPMT_TYPE']

MESSAGES = [  # ON-ERROR texts of the constraints; name, text, source (ORA code)
    ('SDO_VM_FK', 'لا يوجد مانفيست بهذا الرقم', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDO_TM_FK', 'مانفيست النقل غير موجود', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDO_SHAG_FK', 'لا يوجد وكيل شحن بهذا الرقم', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDO_SD_FK', 'لا يوجد بيان إحصائي بهذا الرقم', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDO_SDP_FK', 'رمز جمرك غير موجود', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDO_SDO_FK', 'يوجد تعديل لرقم اذن التسليم', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDO_PCDA_FK', 'خطأ في بيانات منطقة أو مقاول التفريغ', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDO_IMP_FK', 'رقم المستورد غير صحيح', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDO_DCLTN_FK', 'بيان الأستيراد غير موجود', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDO_BO_FK', 'رمز المالك غير صحيح', 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02291)'),
    ('SDI_VBI_FK', 'هذا الصنف غير موجود', 'SEA_DLVY_ITEMS.ON-ERROR (ORA-02291)'),
    ('SDI_SDO_FK', 'لا يوجد اذن تسليم بهذا الرقم', 'SEA_DLVY_ITEMS.ON-ERROR (ORA-02291)'),
    ('SDI_OTI_FK', cic_amsg.msg_get_text(13, C13, 'طلب الاخراج,مسلسل الصنف'), 'SEA_DLVY_ITEMS.ON-ERROR (ORA-02291)'),
    ('SGT_SEA_DLVY_FK', cic_amsg.msg_get_text(5, C5, 'اذن التسليم,الفسح من البوابة'), 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02292)'),
    ('DGT_SEA_DLVY_FK', cic_amsg.msg_get_text(5, C5, 'اذن التسليم,الفسح من البوابة'), 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02292)'),
    ('DSI_SDO_FK', cic_amsg.msg_get_text(5, C5, 'اذن التسليم,أصناف اذن التسليم'), 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02292)'),
    ('SDI_SDO_FK', cic_amsg.msg_get_text(5, C5, 'اذن التسليم,أصناف اذن التسليم'), 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02292)'),
    ('DS1_SDO_FK', cic_amsg.msg_get_text(5, C5, 'اذن التسليم,أرضيات أذونات البيان'), 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02292)'),
    ('MHDR_SDO_FK', cic_amsg.msg_get_text(5, C5, 'اذن التسليم,Msg Hdrs'), 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02292)'),
    ('SDO_SDO_FK', cic_amsg.msg_get_text(5, C5, 'اذن التسليم,اذن التسليم'), 'SEA_DLVY_ORDERS.ON-ERROR (ORA-02292)'),
    ('SGT_SEA_DLVY_ITM_FK', cic_amsg.msg_get_text(5, C5, 'أصناف اذن التسليم,الفسح من البوابة'),
     'SEA_DLVY_ITEMS.ON-ERROR (ORA-02292)'),
    ('DGT_SEA_ITEM_FK', cic_amsg.msg_get_text(5, C5, 'أصناف اذن التسليم,الفسح من البوابة'),
     'SEA_DLVY_ITEMS.ON-ERROR (ORA-02292)'),
]

# ----------------------------------------------------------------------------- page 5100
R_SDO, R_TABS = '5100:plug:SEA_DLVY_ORDERS', '5100:plug:CG_TAB_1'
TAB = {n: '5100:plug:CG_TAB_PAGE_%d' % n for n in range(1, 9)}
R_ADD, R_ITEMS = '5100:plug:SEA_DLVY_ITEMS_ADD', '5100:plug:SEA_DLVY_ITEMS'

HIJRI = '&HIJRI_DATE_FORMAT.'
QO = ":P5100_QUERY_ONLY = 'Y'"
KEY_RO = ':P0_PAGE_PK IS NOT NULL'                       # keys: Insert Allowed only (iq)
RO_PORT = KEY_RO + ' OR NVL(:P_CURR_PORT_CD, 99) <> 99'
RO_AGENT = KEY_RO + ' OR :V_USR_TYPE = 3'
RO_TRANSFER = QO + ' OR NVL(:P5100_ISSUE_LOCATION, 0) <> 3'
STORAGE = 'NVL(:P5100_ISSUE_LOCATION, 0) = 2'
NOT_STORAGE = 'NVL(:P5100_ISSUE_LOCATION, 0) <> 2'

def ro(region, name, label, span, newline=False, col=None, dt='VARCHAR2', s=None, **x):
    """Forms Enabled = false / display item: locked readonly Text Field (sent on submit; CLAUDE.md 3b / 3l)"""
    return (region, name, col, 'NATIVE_TEXT_FIELD', label, dt, newline, span,
            dict(locked=True, src=s or 'SEA_DLVY_ORDERS.%s (%s)' % (name, 'database item, Enabled = false' if col
                                                                     else 'POST-QUERY, not a database item'), **x))

def shown(region, name, label, span, lov, newline=False, col=None, dt='NUMBER', s=None, **x):
    """list item that is not enterable: Display Only of the LOV meaning, sent on submit"""
    return (region, name, col, 'NATIVE_DISPLAY_ONLY', label, dt, newline, span,
            dict(lov=lov, send=True, src=s or 'SEA_DLVY_ORDERS.%s (list item, Enabled = false)' % name, **x))

ORDER_ITEMS = [
    (R_SDO, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمـــز الجمـــرك', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P5100_PORT_NAME', read_only=RO_PORT,
          src='SEA_DLVY_ORDERS.PORT_CD (Required, insert only; port of the user - FILL_PORT_FLDS; PORT_CD2 / CGFK LOV = '
              'Popup LOV; WHEN-VALIDATE-ITEM CGFK SDO_SDP_FK)')),
    ro(R_SDO, 'PORT_NAME', 'اسم الجمرك', 3),
    shown(R_SDO, 'DO_ISS_LOC_CD', 'مكان اصدار الاذن', 4, 'LOV_DO_ISS_LOC', col='DO_ISS_LOC_CD', default='1',
          s='SEA_DLVY_ORDERS.DO_ISS_LOC_CD (list item, Required, Initial Value 1, := :PARAMETER.P_DO_ISS_LOC, not enterable)'),
    (R_SDO, 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_POPUP_LOV', 'وكيل الشحن', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=5, lov='LOV_SHPG_AGNTS', manual=True, outputs='AGNT_ARBC_NAME:P5100_AGNT_ARBC_NAME',
          read_only=RO_AGENT,
          src='SEA_DLVY_ORDERS.SHPG_AGNT_NBR (Required, insert only; the agent user gets his number; SHPG_AGNT_NBR2 / '
              'CGFK LOV = Popup LOV; WHEN-VALIDATE-ITEM CHK_AGNT_IS_ACTV 18-510)')),
    ro(R_SDO, 'AGNT_ARBC_NAME', 'اسم الوكيل', 4),
    (R_SDO, 'DO_NBR', 'DO_NBR', 'NATIVE_NUMBER_FIELD', 'رقم اذن التسليم', 'NUMBER', False, 3,
     dict(req_label=True, maxlen=11, read_only=KEY_RO,
          src='SEA_DLVY_ORDERS.DO_NBR (Required, insert only; WHEN-VALIDATE-ITEM 18-560; KEY-NEXT-ITEM date of the only '
              'order; DO_LOV_BUT LOV_SEA_DLVY_ORDERS = search page 510001)')),
    (R_SDO, 'DO_ISS_DT', 'DO_ISS_DT', 'NATIVE_TEXT_FIELD', 'تاريخه', 'DATE', True, 2,
     dict(req_label=True, mask=HIJRI, hijri=True, read_only=KEY_RO,
          src='SEA_DLVY_ORDERS.DO_ISS_DT (Hijri, Required, insert only; WHEN-VALIDATE-ITEM 18-565 / the order exists = '
              'EXECUTE_QUERY)')),
]

TAB_ITEMS = [
    (TAB[1], 'MFST_PORT_CD', 'MFST_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك الاصدار', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P5100_VSSL_PORT_NAME', default='30',
          read_only=RO_TRANSFER,
          src='SEA_DLVY_ORDERS.MFST_PORT_CD (Required; = PORT_CD unless P_DO_ISS_LOC 3 (WHEN-CREATE-RECORD); '
              'MFST_PORT_CD2 = Popup LOV; WHEN-VALIDATE-ITEM active port)')),
    ro(TAB[1], 'VSSL_PORT_NAME', 'اسم الجمرك', 3),
    (TAB[1], 'UB_VYG_NBR', None, 'NATIVE_POPUP_LOV', 'رقم الرحلة', None, True, 2,
     dict(maxlen=200, lov='SPSS5100_TRANSFER_VOYAGES', cascade='P5100_MFST_PORT_CD',
          outputs='VYG_DT:P5100_UB_VYG_DT,VYG_ARVL_DT:P5100_VYG_ARVL_DT,VYG_UNLD_DT:P5100_VYG_UNLD_DT', read_only=RO_TRANSFER,
          src='SEA_DLVY_ORDERS.UB_VYG_NBR (non-database; VYG_LOV_BUT LOV_SEA_TRNFR_VYGS = Popup LOV; WHEN-VALIDATE-ITEM 18-550)')),
    ro(TAB[1], 'UB_VYG_DT', 'تاريخ الرحلة', 2),
    ro(TAB[1], 'VYG_ARVL_DT', 'تاريخ الوصول', 2),
    ro(TAB[1], 'VYG_UNLD_DT', 'تاريخ التفريغ', 2),
    (TAB[1], 'VYG_MFST_NBR', 'VYG_MFST_NBR', 'NATIVE_POPUP_LOV', 'مانفيست النقل', 'NUMBER', True, 2,
     dict(maxlen=11, lov='SPSS5100_TRANSFER_MANIFESTS', cascade='P5100_UB_VYG_NBR',
          outputs='VYG_MFST_DT:P5100_VYG_MFST_DT,VSSL_MFST_NBR:P5100_MFST_NBR,VSSL_MFST_DT:P5100_MFST_DT',
          read_only=RO_TRANSFER,
          src='SEA_DLVY_ORDERS.VYG_MFST_NBR (VYG_MFST_LOV_BUT LOV_SEA_TRNFR_MFSTS = Popup LOV, fills the vessel manifest; '
              'WHEN-VALIDATE-ITEM 18-555)')),
    ro(TAB[1], 'VYG_MFST_DT', 'تاريخه', 2, col='VYG_MFST_DT', dt='DATE', mask=HIJRI),
    (TAB[2], 'MFST_NBR', 'MFST_NBR', 'NATIVE_POPUP_LOV', 'رقم المانفيست', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=7, lov='SPSS5100_MANIFEST_NUMBERS', cascade='P5100_MFST_PORT_CD',
          outputs='MFST_DT:P5100_MFST_DT,VSSL_ARBC_NAME:P5100_VSSL_ARBC_NAME,VYG_NBR:P5100_VM_VYG_NBR,'
                  'ARRVL_DT:P5100_VM_ARRVL_DT', read_only=QO,
          src='SEA_DLVY_ORDERS.MFST_NBR (Required; VSSL_MFSL_LOV_BUT LOV_VSSL_MFSTS = Popup LOV; WHEN-VALIDATE-ITEM 18-570 '
              '/ stage 18-999)')),
    ro(TAB[2], 'MFST_DT', 'تاريخ المانفيست', 2, col='MFST_DT', dt='DATE', mask=HIJRI, req_label=True,
       s='SEA_DLVY_ORDERS.MFST_DT (Hijri, Required, Enabled = false: Additional Output of MFST_NBR)'),
    ro(TAB[2], 'VM_SHIP_CD', 'الباخـــــرة', 2),
    ro(TAB[2], 'VSSL_ARBC_NAME', 'اسم الباخرة', 3),
    ro(TAB[2], 'VM_VYG_NBR', 'الرحــــــلة', 2),
    ro(TAB[2], 'VM_ARRVL_DT', 'تاريخ الوصول', 2, True),
    ro(TAB[2], 'VM_UNLD_DT', 'تاريخ التفريغ', 2),
    (TAB[2], 'OWNER_NBR', 'OWNER_NBR', 'NATIVE_POPUP_LOV', 'مالك البضاعة', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=5, lov='SPSS5100_MANIFEST_OWNERS', manual=True, cascade='P5100_MFST_NBR',
          outputs='OWNER_NAME:P5100_OWNER_NAME,IMPR_NBR:P5100_IMPR_NBR', read_only=QO,
          src='SEA_DLVY_ORDERS.OWNER_NBR (Required; BO_LOV_BUT LOV_BL_OWNERS = Popup LOV, fills IMPR_NBR; '
              'WHEN-VALIDATE-ITEM CGFK SDO_BO_FK)')),
    ro(TAB[2], 'OWNER_NAME', 'اسم المالك', 4),
    (TAB[2], 'IMPR_NBR', 'IMPR_NBR', 'NATIVE_POPUP_LOV', 'مستورد رقم', 'NUMBER', False, 3,
     dict(maxlen=11, lov='SPSS5100_IMPORTERS', manual=True, read_only=QO,
          src='SEA_DLVY_ORDERS.IMPR_NBR (IMPR_LOV LOV_IMPR = Popup LOV; WHEN-VALIDATE-ITEM 18-220)')),
    shown(TAB[3], 'DO_STA_CD', 'حالة الاذن', 4, 'LOV_DLVY_ORDER_STATUS', True, col='DO_STA_CD', default='1',
          s='SEA_DLVY_ORDERS.DO_STA_CD (list item, Required, Initial Value 1; set by the functions)'),
    ro(TAB[3], 'CLRNC_DT', 'تاريخ الفسح', 3, col='CLRNC_DT', dt='DATE', mask=HIJRI),
    ro(TAB[4], 'DCLTN_NBR', 'رقم البيان', 2, True),
    ro(TAB[4], 'DCLTN_DT', 'تاريخه', 2),
    ro(TAB[4], 'DCLTN_ISN', 'رقم مبدئي', 2, col='DCLTN_ISN', dt='NUMBER'),
    ro(TAB[4], 'DCLTN_STA_CD', 'حالة البيان', 1),
    ro(TAB[4], 'DCLTN_STA_DESC', 'وصف الحالة', 3),
    ro(TAB[4], 'LIC_NBR', 'المخلص', 2, True),
    ro(TAB[4], 'BRKR_NAME', 'اسم المخلص', 4),
    ro(TAB[5], 'L_SD_STATS_NBR', 'رقم البيان', 2, True),
    ro(TAB[5], 'L_SD_STATS_DT', 'تاريخه', 2),
    ro(TAB[5], 'STATS_DCLTN_ISN', 'رقم مبدئي', 2, col='STATS_DCLTN_ISN', dt='NUMBER'),
    shown(TAB[5], 'L_SD_STATS_STATUS', 'حالة البيان', 4, 'LOV_STATS_STATUS', default='1',
          s='SEA_DLVY_ORDERS.L_SD_STATS_STATUS (list item, non-database, POST-QUERY)'),
    ro(TAB[5], 'L_SD_LIC_NBR', 'المخلص', 2, True),
    ro(TAB[5], 'L_BKM_SD_BRKR_NAME', 'اسم المخلص', 4),
    ro(TAB[6], 'NEW_DO_NBR', 'الرقم الجديد لإذن التسليم', 3, True, col='NEW_DO_NBR', dt='NUMBER'),
    ro(TAB[6], 'NEW_DO_ISS_DT', 'التاريخ الجديد لإذن التسليم', 3, col='NEW_DO_ISS_DT', dt='DATE', mask=HIJRI),
    ro(TAB[7], 'EDI_ACCOUNT_ID', 'رمــــز مستخدم التبـــــــــــادل الإلكترونـــــــــي', 3, True, col='EDI_ACCOUNT_ID'),
    ro(TAB[7], 'EDI_DOC_REF_NBR', 'الرقم المرجعي للتبادل الإلكتروني لإذن التسليم', 3, col='EDI_DOC_REF_NBR'),
    shown(TAB[7], 'EDI_STA_CD', 'حالـــة التبــــــادل الإلكترونـــــــي لإذن التسليم', 4, 'LOV_EDI_STAUS_CODES', col='EDI_STA_CD',
          s='SEA_DLVY_ORDERS.EDI_STA_CD (list item, non-database read by POST-DATABASE-COMMIT; query only)'),
    (TAB[8], 'PORT_CNTRCTR_CD', 'PORT_CNTRCTR_CD', 'NATIVE_POPUP_LOV', 'متعهد التفريغ', 'VARCHAR2', True, 2,
     dict(maxlen=3, lov='LOV_PORT_CONTRACTORS', manual=True, outputs='PORT_CNTRCTR_ANAME:P5100_L_PC_PORT_CNTRCTR_ANAME',
          read_only=QO,
          src='SEA_DLVY_ORDERS.PORT_CNTRCTR_CD (PORT_CNTRCTR_LOV_BUT LOV_PORT_CONTRACTORS = Popup LOV; required from '
              'EDI_START_DATE - PRE-INSERT 18-406; WHEN-VALIDATE-ITEM 18-403 / 404)')),
    ro(TAB[8], 'L_PC_PORT_CNTRCTR_ANAME', 'اسم المتعهد', 4),
    (TAB[8], 'DSCHRG_AREA_CD', 'DSCHRG_AREA_CD', 'NATIVE_POPUP_LOV', 'منطقة التفريغ', 'NUMBER', True, 2,
     dict(maxlen=4, lov='LOV_CONTRACTOR_DISCHARGE_AREAS', manual=True, cascade='P5100_PORT_CNTRCTR_CD',
          outputs='DSCHRG_AREA_ANAME:P5100_L_DA_DSCHRG_AREA_ANAME', read_only=QO,
          src='SEA_DLVY_ORDERS.DSCHRG_AREA_CD (DSCHRG_AREA_LOV_BUT LOV_PRT_CNT_DSC_AREA = Popup LOV; 18-407 / 406 / 404)')),
    ro(TAB[8], 'L_DA_DSCHRG_AREA_ANAME', 'اسم المنطقة', 4),
]

ADD_ITEMS = [
    (R_ADD, 'ADD_BL_SEQ', None, 'NATIVE_POPUP_LOV', 'مسلسل البوليصة', None, True, 2,
     dict(maxlen=10, lov='SPSS5100_MANIFEST_BLS', manual=True, cascade='P5100_MFST_NBR',
          outputs='BL_NBR:P5100_ADD_BL_NBR', display_when=NOT_STORAGE,
          src='SEA_DLVY_ITEMS.BL_SEQ2 (insert: every item of the BL - ON-INSERT ATTCH_BL_ITEMS; BL_SEQ22 / CGFK LOV = '
              'Popup LOV; WHEN-VALIDATE-ITEM 18-515 ... 545 / 178)')),
    (R_ADD, 'ADD_BL_NBR', None, 'NATIVE_TEXT_FIELD', 'الرقم الأصلي', None, False, 3,
     dict(locked=True, display_when=NOT_STORAGE, src='SEA_DLVY_ITEMS.BL_NBR (non-database, Additional Output of BL_SEQ2)')),
    (R_ADD, 'ADD_EXIT_REQ_NBR', None, 'NATIVE_POPUP_LOV', 'طلب الاخراج', None, True, 2,
     dict(maxlen=7, lov='SPSS5100_OUT_REQUESTS', outputs='OUT_REQ_DT:P5100_ADD_EXIT_REQ_DT', display_when=STORAGE,
          src='SEA_DLVY_ITEMS.EXIT_REQ_NBR (P_DO_ISS_LOC 2: insert = every item of the out request - ON-INSERT '
              'ATTACH_BA_OUT_ITEMS; KEY-LISTVAL LOV_BA_OUT_REQS = Popup LOV; WHEN-VALIDATE-ITEM 18-179)')),
    (R_ADD, 'ADD_EXIT_REQ_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ الاخراج', None, False, 2,
     dict(locked=True, display_when=STORAGE, src='SEA_DLVY_ITEMS.EXIT_REQ_DT (Hijri text, Additional Output)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_SDO, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'SEA_DLVY_ORDERS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_SDO, 'MFST_TYPE', 'MFST_TYPE', 'NUMBER', 'N', '1', 'SEA_DLVY_ORDERS.MFST_TYPE (not on a canvas, Initial Value 1)'),
    (R_SDO, 'LAST_DCLTN_ISN', 'LAST_DCLTN_ISN', 'NUMBER', 'N', None, 'SEA_DLVY_ORDERS.LAST_DCLTN_ISN (not on a canvas)'),
    (R_SDO, 'VM_SHPG_AGNT_NBR', None, None, 'N', None, 'SEA_DLVY_ORDERS.VM_SHPG_AGNT_NBR (non-database, POST-QUERY)'),
    (R_SDO, 'P_DO_ISS_LOC', None, None, 'Y', None, ':PARAMETER.P_DO_ISS_LOC (module parameter, process MODULE PARAMETERS)'),
    (R_SDO, 'P_DO_PORT_CD', None, None, 'N', None, ':PARAMETER.P_DO_PORT_CD (order of the caller; URL)'),
    (R_SDO, 'P_DO_SHPG_AGNT', None, None, 'N', None, ':PARAMETER.P_DO_SHPG_AGNT (order of the caller; URL)'),
    (R_SDO, 'P_DO_NBR', None, None, 'N', None, ':PARAMETER.P_DO_NBR (order of the caller; URL)'),
    (R_SDO, 'P_DO_DT', None, None, 'N', None, ':PARAMETER.P_DO_DT (order of the caller, Hijri text; URL)'),
    (R_SDO, 'ISSUE_LOCATION', None, None, 'Y', '1',
     'issue location of the form: P_DO_ISS_LOC, 0 = DO_ISS_LOC_CD of the order (SPSS5100.ISSUE_LOCATION)'),
    (R_SDO, 'DO_EXISTS', None, None, 'N', 'N', 'DO_NBR / DO_ISS_DT typed key of an existing order (Y = EXECUTE_QUERY)'),
    (R_SDO, 'FOUND_ROW_ID', None, None, 'N', None, 'ROWID of the order found by the typed key'),
    (R_SDO, 'QUERY_ONLY', None, None, 'Y', 'N', 'SET_ALWD_DLVY_OPRTNS: header query only (SPSS5100.RECORD_STATE)'),
    (R_SDO, 'ITEMS_LOCKED', None, None, 'Y', 'N', 'SET_ALWD_DLVY_OPRTNS: SEA_DLVY_ITEMS query only'),
    (R_SDO, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_SDO, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of the function (18-173 / 174 / 991, other BLs)'),
    (R_SDO, 'CALL_URL', None, None, 'N', None, 'URL of a function (none here)'),
    (R_SDO, 'CALL_TARGET', None, None, 'N', None, 'how to run the function (SUBMIT)'),
    (R_SDO, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS / ADD ITEMS'),
    (R_SDO, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS5100.ADJ_FUNS)'),
    (R_SDO, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_SDO, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]

PERSISTENT_HIDDEN = {'P_DO_ISS_LOC', 'ISSUE_LOCATION'}

S_I = 'Source: SPSS5100.SEA_DLVY_ITEMS.'
H = 'FORMS_APX.HIJRI_TEXT'
ITEMS_SQL = '\n'.join([
    '-- block SEA_DLVY_ITEMS of the open order (relation SDI_SDO_FK); POST-QUERY CGFK$QRY_SEA_DLVY_ITEMS_SDI_VB (item,',
    '-- BL, container, package type) + CGFK of EXIT_REQ_NBR (out item, stored item, storage container); BRKR_DO_* of',
    '-- DELAY_SEA_DLVY_ITEMS for EDI_ACCOUNT_ID BRKR. Block ORDER BY PRCSD_ITEM_SEQ (report sorting).',
    'SELECT ROWIDTOCHAR(sdi.ROWID) AS row_id, sdi.prcsd_item_seq, sdi.bl_seq AS bl_seq2, vb.bl_nbr, vb.shpmt_type_cd,',
    '       vb.bl_tot_kg_wgt, vb.bl_cntnrs_qty AS vb_bl_cntnrs_qty, vb.bl_tot_items,',
    "       (SELECT MIN(d.do_nbr) FROM delay_sea_dlvy_items d WHERE sdo.edi_account_id = 'BRKR' AND d.port_cd = sdi.port_cd",
    '           AND d.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND d.brkr_do_nbr = sdi.do_nbr AND d.brkr_do_iss_dt = sdi.do_iss_dt',
    '           AND d.mfst_port_cd = sdi.mfst_port_cd AND d.mfst_type = sdi.mfst_type AND d.mfst_nbr = sdi.mfst_nbr',
    '           AND d.mfst_dt = sdi.mfst_dt AND d.bl_seq = sdi.bl_seq) AS brkr_do_nbr,',
    "       %s((SELECT MIN(d.do_iss_dt) FROM delay_sea_dlvy_items d WHERE sdo.edi_account_id = 'BRKR' AND d.port_cd = sdi.port_cd" % H,
    '           AND d.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND d.brkr_do_nbr = sdi.do_nbr AND d.brkr_do_iss_dt = sdi.do_iss_dt',
    '           AND d.mfst_port_cd = sdi.mfst_port_cd AND d.mfst_type = sdi.mfst_type AND d.mfst_nbr = sdi.mfst_nbr',
    '           AND d.mfst_dt = sdi.mfst_dt AND d.bl_seq = sdi.bl_seq)) AS brkr_do_iss_dt,',
    '       sdi.item_seq AS item_seq2, vbi.item_gds_desc, vbi.cntnr_seq AS vbi_cntnr_seq2, vc.cntnr_mrk,',
    '       vc.cntnr_type_cd AS vc_cntnr_type_cd2, cntt.cntnr_type AS l_cntt_cntnr_type, vbi.actl_wgt AS vbi_actl_wgt,',
    '       vbi.actl_qty AS vbi_actl_qty, vbi.item_mark, vbi.pkg_type_cd AS vbi_pkg_type_cd, pt.pkg_type_desc AS l_pt_pkg_type_desc,',
    '       sdi.exit_req_nbr, %s(sdi.exit_req_dt) AS exit_req_dt, oti.strg_req_nbr AS l_oti_strg_req_nbr,' % H,
    '       %s(oti.strg_req_dt) AS l_oti_strg_req_dt, sri.repkg_req_nbr AS l_sri_repkg_req_nbr,' % H,
    '       %s(sri.repkg_req_dt) AS l_sri_repkg_req_dt, sdi.out_item_seq, oti.out_pkgs_qty AS l_oti_out_pkgs_qty,' % H,
    '       oti.out_pkgs_wgt AS l_oti_out_pkgs_wgt, sri.bl_seq AS l_sri_bl_seq, vb.bl_nbr AS vb_bl_nbr,',
    '       bsc.origl_vssl_cntnr_seq AS ba_origl_vssl_cntnr_seq, vc.cntnr_mrk AS vc_cntnr_mrk,',
    '       bsc.cntnr_type_cd AS ba_cntnr_type_cd, bcntt.cntnr_type AS ba_cntt_cntnr_type',
    '  FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, vssl_bl_items vbi, vssl_bls vb, vssl_cntnrs vc, cntnr_types cntt,',
    '       pkg_types pt, ba_out_items oti, ba_strg_req_items sri, ba_strg_cntnrs bsc, cntnr_types bcntt',
    ' WHERE sdo.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr AND sdi.do_nbr = sdo.do_nbr',
    '   AND sdi.do_iss_dt = sdo.do_iss_dt',
    '   AND vbi.port_cd (+) = sdi.mfst_port_cd AND vbi.mfst_type (+) = sdi.mfst_type AND vbi.mfst_nbr (+) = sdi.mfst_nbr',
    '   AND vbi.mfst_dt (+) = sdi.mfst_dt AND vbi.bl_seq (+) = sdi.bl_seq AND vbi.item_seq (+) = sdi.item_seq',
    '   AND vb.port_cd (+) = sdi.mfst_port_cd AND vb.mfst_type (+) = sdi.mfst_type AND vb.mfst_nbr (+) = sdi.mfst_nbr',
    '   AND vb.mfst_dt (+) = sdi.mfst_dt AND vb.bl_seq (+) = sdi.bl_seq',
    '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq AND cntt.cntnr_type_cd (+) = vc.cntnr_type_cd',
    '   AND pt.pkg_type_cd (+) = vbi.pkg_type_cd',
    '   AND oti.port_cd (+) = sdi.port_cd AND oti.out_req_nbr (+) = sdi.exit_req_nbr AND oti.out_req_dt (+) = sdi.exit_req_dt',
    '   AND oti.out_item_seq (+) = sdi.out_item_seq',
    '   AND sri.port_cd (+) = oti.port_cd AND sri.strg_req_nbr (+) = oti.strg_req_nbr AND sri.strg_req_dt (+) = oti.strg_req_dt',
    '   AND sri.strd_item_seq (+) = oti.strd_item_seq',
    '   AND bsc.port_cd (+) = sri.port_cd AND bsc.strg_req_nbr (+) = sri.strg_req_nbr AND bsc.strg_req_dt (+) = sri.strg_req_dt',
    '   AND bsc.strd_cntnr_seq (+) = sri.strd_cntnr_seq AND bcntt.cntnr_type_cd (+) = bsc.cntnr_type_cd',
    ' ORDER BY sdi.prcsd_item_seq'])

def col(name, heading, dt='NUMBER', s=None):
    return dict(name=name, kind='DISPLAY', data_type=dt, heading=heading, comment=S_I + (s or name))

ITEM_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_I + 'ROWID (grid key)'),
    col('PRCSD_ITEM_SEQ', 'صنف الاذن', s='PRCSD_ITEM_SEQ (GET_NEXT_DI_SEQ; DI_LOV_BUT LOV_BL_DLVY_ITEMS = the grid)'),
    col('BL_SEQ2', 'مسلسل البوليصة'), col('BL_NBR', 'الرقم الأصلي', 'VARCHAR2'),
    dict(name='SHPMT_TYPE_CD', kind='SELECT', data_type='NUMBER', heading='نوع الارسالية', lov='LOV_SHPMT_TYPE', default='1',
         read_only='1 = 1', comment=S_I + 'SHPMT_TYPE_CD (list item, display)'),
    col('BL_TOT_KG_WGT', 'الوزن الأجمالي'), col('VB_BL_CNTNRS_QTY', 'عدد الحاويات'), col('BL_TOT_ITEMS', 'عدد الأصناف'),
    col('BRKR_DO_NBR', 'إذن تسليم الوكيل'), col('BRKR_DO_ISS_DT', 'تاريـــــخه', 'VARCHAR2', 'BRKR_DO_ISS_DT (Hijri text)'),
    col('ITEM_SEQ2', 'مسلسل الصنف'), col('ITEM_GDS_DESC', 'الوصف', 'VARCHAR2'), col('VBI_CNTNR_SEQ2', 'مسلسل الحاوية'),
    col('CNTNR_MRK', 'علاماتها', 'VARCHAR2'), col('VC_CNTNR_TYPE_CD2', 'نوعها'), col('L_CNTT_CNTNR_TYPE', 'وصف النوع', 'VARCHAR2'),
    col('VBI_ACTL_WGT', 'الوزن'), col('VBI_ACTL_QTY', 'الكمية'), col('ITEM_MARK', 'علامة / شاسيه', 'VARCHAR2'),
    col('VBI_PKG_TYPE_CD', 'نوع الطرد'), col('L_PT_PKG_TYPE_DESC', 'وصف الطرد', 'VARCHAR2'),
    col('EXIT_REQ_NBR', 'طلب الاخراج'), col('EXIT_REQ_DT', 'تاريخ الاخراج', 'VARCHAR2', 'EXIT_REQ_DT (Hijri text)'),
    col('L_OTI_STRG_REQ_NBR', 'طلب التخزين'), col('L_OTI_STRG_REQ_DT', 'تاريخ التخزين', 'VARCHAR2'),
    col('L_SRI_REPKG_REQ_NBR', 'طلب التغليف'), col('L_SRI_REPKG_REQ_DT', 'تاريخ التغليف', 'VARCHAR2'),
    col('OUT_ITEM_SEQ', 'مسلسل الصنف'), col('L_OTI_OUT_PKGS_QTY', 'الكمية المسلمة'),
    col('L_OTI_OUT_PKGS_WGT', 'الوزن المسلم'), col('L_SRI_BL_SEQ', 'مسلسل البوليصة'),
    col('VB_BL_NBR', 'رقمها الأصلي', 'VARCHAR2'), col('BA_ORIGL_VSSL_CNTNR_SEQ', 'الحاوية بالمانفيست'),
    col('VC_CNTNR_MRK', 'العلامة المميزة', 'VARCHAR2'), col('BA_CNTNR_TYPE_CD', 'نوع الحاوية'),
    col('BA_CNTT_CNTNR_TYPE', 'وصف نوع الحاوية', 'VARCHAR2'),
]

ITEMS_SAVE = ('SPSS5100.ITEMS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, P_PAGE_PK => :P0_PAGE_PK, '
              'P_ISSUE_LOCATION => :P5100_ISSUE_LOCATION, V_USR_TYPE => :V_USR_TYPE, %s);' % USERS)

GRID = dict(key=R_ITEMS, block='SEA_DLVY_ITEMS', title='أصناف اذن التسليم', sql=ITEMS_SQL, cols=ITEM_COLUMNS, parent=R_ADD,
            ops='d', uid='510000000210', empty='لا توجد أصناف على هذا الإذن', save=ITEMS_SAVE, seq=50, rows=10,
            items='P0_PAGE_PK',
            src='SPSS5100.SEA_DLVY_ITEMS (base table SEA_DLVY_ITEMS, detail of SEA_DLVY_ORDERS; insert = ADD ITEMS '
                '(ON-INSERT), delete = KEY-DELREC / ON-DELETE of the whole BL or out request, no update)')

FORM_INIT, FORM_DML = "'INIT'", "'DML'"
CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"
SAVE_OPEN = ":REQUEST = 'SAVE' AND :P0_PAGE_PK IS NOT NULL AND :P5100_QUERY_ONLY = 'N'"
ADD = ":REQUEST = 'ADD_ITEMS'"
LOC = 'P_ISSUE_LOCATION => :P5100_ISSUE_LOCATION'

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS5100.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of SEA_DLVY_ORDERS, URL-safe from page 510001)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P5100_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P5100_MODULE_ID, FORM_NAME => 'SPSS5100');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 25, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS5100.WHEN_NEW_FORM_INSTANCE(P_DO_PORT_CD => :P5100_P_DO_PORT_CD, P_DO_SHPG_AGNT => :P5100_P_DO_SHPG_AGNT, '
     'P_DO_NBR => :P5100_P_DO_NBR, P_DO_DT => :P5100_P_DO_DT, P_PAGE_PK => :P0_PAGE_PK);',
     ':P0_PAGE_PK IS NULL AND :P5100_P_DO_NBR IS NOT NULL AND :P5100_P_DO_PORT_CD IS NOT NULL '
     'AND :P5100_P_DO_SHPG_AGNT IS NOT NULL AND :P5100_P_DO_DT IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_DO_* of the caller: EXECUTE_QUERY of that order)', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P5100_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 35, 'ISSUE LOCATION',
     ':P5100_ISSUE_LOCATION := SPSS5100.ISSUE_LOCATION(P_PAGE_PK => :P0_PAGE_PK, P_DO_ISS_LOC => :P5100_P_DO_ISS_LOC);',
     None, 'WHEN-NEW-FORM-INSTANCE: :PARAMETER.P_DO_ISS_LOC, 0 = DO_ISS_LOC_CD of the caller\'s order', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form SEA_DLVY_ORDERS', FORM_INIT, None, 'block SEA_DLVY_ORDERS fetch', None, R_SDO),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS5100.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_PORT_NAME => :P5100_PORT_NAME, '
     'P_AGNT_ARBC_NAME => :P5100_AGNT_ARBC_NAME, P_VSSL_PORT_NAME => :P5100_VSSL_PORT_NAME, '
     'P_UB_VYG_NBR => :P5100_UB_VYG_NBR, P_UB_VYG_DT => :P5100_UB_VYG_DT, P_VYG_ARVL_DT => :P5100_VYG_ARVL_DT, '
     'P_VYG_UNLD_DT => :P5100_VYG_UNLD_DT, P_VM_SHIP_CD => :P5100_VM_SHIP_CD, P_VSSL_ARBC_NAME => :P5100_VSSL_ARBC_NAME, '
     'P_VM_VYG_NBR => :P5100_VM_VYG_NBR, P_VM_ARRVL_DT => :P5100_VM_ARRVL_DT, P_VM_UNLD_DT => :P5100_VM_UNLD_DT, '
     'P_VM_SHPG_AGNT_NBR => :P5100_VM_SHPG_AGNT_NBR, P_OWNER_NAME => :P5100_OWNER_NAME, P_DCLTN_NBR => :P5100_DCLTN_NBR, '
     'P_DCLTN_DT => :P5100_DCLTN_DT, P_DCLTN_STA_CD => :P5100_DCLTN_STA_CD, P_DCLTN_STA_DESC => :P5100_DCLTN_STA_DESC, '
     'P_LIC_NBR => :P5100_LIC_NBR, P_BRKR_NAME => :P5100_BRKR_NAME, P_L_SD_STATS_NBR => :P5100_L_SD_STATS_NBR, '
     'P_L_SD_STATS_DT => :P5100_L_SD_STATS_DT, P_L_SD_STATS_STATUS => :P5100_L_SD_STATS_STATUS, '
     'P_L_SD_LIC_NBR => :P5100_L_SD_LIC_NBR, P_L_BKM_SD_BRKR_NAME => :P5100_L_BKM_SD_BRKR_NAME, '
     'P_L_PC_PORT_CNTRCTR_ANAME => :P5100_L_PC_PORT_CNTRCTR_ANAME, P_L_DA_DSCHRG_AREA_ANAME => :P5100_L_DA_DSCHRG_AREA_ANAME);',
     ':P5100_ROW_ID IS NOT NULL', 'SEA_DLVY_ORDERS.POST-QUERY (names of the CGFK lookups, voyage, declaration, '
     'statistical declaration, contractor / area)', None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS5100.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, '
     'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, %s, P_PORT_CD => :P5100_PORT_CD, '
     'P_PORT_NAME => :P5100_PORT_NAME, P_DO_ISS_LOC_CD => :P5100_DO_ISS_LOC_CD, P_MFST_PORT_CD => :P5100_MFST_PORT_CD, '
     'P_VSSL_PORT_NAME => :P5100_VSSL_PORT_NAME, P_SHPG_AGNT_NBR => :P5100_SHPG_AGNT_NBR, '
     'P_AGNT_ARBC_NAME => :P5100_AGNT_ARBC_NAME, P_DO_STA_CD => :P5100_DO_STA_CD);' % LOC,
     ':P5100_ROW_ID IS NULL',
     'SEA_DLVY_ORDERS.WHEN-CREATE-RECORD (port / agent of the user, DO_ISS_LOC_CD, MFST_PORT_CD, status - spec D5)',
     None, None),
    ('BEFORE_HEADER', 70, 'RECORD STATE',
     'SPSS5100.RECORD_STATE(P_PAGE_PK => :P0_PAGE_PK, V_USR_TYPE => :V_USR_TYPE, P_QUERY_ONLY => :P5100_QUERY_ONLY, '
     'P_ITEMS_LOCKED => :P5100_ITEMS_LOCKED);',
     None, 'PU SET_ALWD_DLVY_OPRTNS (MAKE_BLOCK_QUERY_ONLY of the header / the items)', None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS',
     ':P5100_ADJ_FUNS := SPSS5100.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, V_USR_TYPE => :V_USR_TYPE);',
     None, 'PU ADJ_FUNS (allow-list of the side menu)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P5100_MODULE_ID, P_HERO_TITLE => :P5100_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 2, 'EXECUTE-QUERY', ':P0_PAGE_PK := :P5100_FOUND_ROW_ID;', ":REQUEST = 'EXECUTE_QUERY'",
     'DO_ISS_DT.WHEN-VALIDATE-ITEM (typed key of an existing order: EXECUTE_QUERY)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS5100.EXEC_FUNS(FUNCTION_CODE => :P5100_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, %s, V_USR_TYPE => :V_USR_TYPE, '
     '%s, P_MESSAGE => :P5100_FUNCTION_MESSAGE);' % (LOC, USERS),
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P5100_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 6, 'SEA_DLVY_ITEMS ON-INSERT',
     'SPSS5100.ITEMS_ON_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_ADD_BL_SEQ => :P5100_ADD_BL_SEQ, '
     'P_ADD_EXIT_REQ_NBR => :P5100_ADD_EXIT_REQ_NBR, P_ADD_EXIT_REQ_DT => :P5100_ADD_EXIT_REQ_DT, %s, '
     'V_USR_TYPE => :V_USR_TYPE, %s, P_MESSAGE => :P5100_FUNCTION_MESSAGE);' % (LOC, USERS),
     ADD, 'SEA_DLVY_ITEMS.PRE-INSERT / ON-INSERT (ATTCH_BL_ITEMS + UPDT_BL_STATUS, or ATTACH_BA_OUT_ITEMS)',
     '&P5100_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 10, 'PRE-INSERT',
     'SPSS5100.PRE_INSERT(P_PORT_CD => :P5100_PORT_CD, P_SHPG_AGNT_NBR => :P5100_SHPG_AGNT_NBR, P_DO_NBR => :P5100_DO_NBR, '
     'P_DO_ISS_DT => :P5100_DO_ISS_DT, P_MFST_PORT_CD => :P5100_MFST_PORT_CD, P_MFST_NBR => :P5100_MFST_NBR, '
     'P_MFST_DT => :P5100_MFST_DT, P_PORT_CNTRCTR_CD => :P5100_PORT_CNTRCTR_CD, P_DSCHRG_AREA_CD => :P5100_DSCHRG_AREA_CD, '
     '%s, V_USR_TYPE => :V_USR_TYPE, %s);' % (LOC, USERS),
     CREATE, 'SEA_DLVY_ORDERS.PRE-INSERT (EDI manifest 18-399, contractor / area from EDI_START_DATE, ACTIVITY 7-1)',
     None, None),
    ('AFTER_SUBMIT', 20, 'PRE-UPDATE',
     'SPSS5100.PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, P_PORT_CNTRCTR_CD => :P5100_PORT_CNTRCTR_CD, '
     'P_DSCHRG_AREA_CD => :P5100_DSCHRG_AREA_CD, V_USR_TYPE => :V_USR_TYPE, %s);' % USERS,
     SAVE_OPEN, 'SEA_DLVY_ORDERS.PRE-UPDATE (contractor / area, ENABLE_DEOAME, ACTIVITY 7-2)', None, None),
    ('AFTER_SUBMIT', 30, 'PRE-DELETE',
     'SPSS5100.PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, V_USR_TYPE => :V_USR_TYPE, %s);' % USERS,
     DELETE_, 'SEA_DLVY_ORDERS.KEY-DELREC / PRE-DELETE (EDI of the agent, 18-184, ACTIVITY 7-3)', None, None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML, '%s OR (%s) OR %s' % (CREATE, SAVE_OPEN, DELETE_),
     'block SEA_DLVY_ORDERS DML (TOOLBAR.SAVE COMMIT, KEY-DELREC)', SAVED, R_SDO),
    ('AFTER_SUBMIT', 50, 'P0_PAGE_PK',
     ':P0_PAGE_PK := SPSS5100.ORDER_ROW_ID(P_PORT_CD => :P5100_PORT_CD, P_SHPG_AGNT_NBR => :P5100_SHPG_AGNT_NBR, '
     'P_DO_NBR => :P5100_DO_NBR, P_DO_ISS_DT => :P5100_DO_ISS_DT);',
     CREATE, 'f345 key of the inserted order (the record stays current after COMMIT_FORM)', None, None),
    ('AFTER_SUBMIT', 55, 'P0_PAGE_PK CLEAR', ':P0_PAGE_PK := NULL;', DELETE_, 'KEY-DELREC: no record after the delete',
     None, None),
    ('AFTER_SUBMIT', 60, 'SEA_DLVY_ITEMS - Save Interactive Grid Data', 'IG:' + R_ITEMS, RECORD + ' AND ' + SAVE_,
     'block SEA_DLVY_ITEMS DML (KEY-DELREC / ON-DELETE: DETACH_BL_ITEMS + UPDT_BL_STATUS, DETACH_BA_OUT_ITEMS)', SAVED, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P5100_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

WRITE = "%s OR (%s)" % (CREATE, SAVE_OPEN)

VALIDATIONS = [   # name, item, code, condition, source
    required('PORT_CD', 'رمـــز الجمـــرك', WRITE, 'SEA_DLVY_ORDERS.PORT_CD (Required)'),
    required('SHPG_AGNT_NBR', 'وكيل الشحن', WRITE, 'SEA_DLVY_ORDERS.SHPG_AGNT_NBR (Required)'),
    required('DO_NBR', 'رقم اذن التسليم', WRITE, 'SEA_DLVY_ORDERS.DO_NBR (Required)'),
    required('DO_ISS_DT', 'تاريخه', WRITE, 'SEA_DLVY_ORDERS.DO_ISS_DT (Required)'),
    required('MFST_PORT_CD', 'جمرك الاصدار', WRITE, 'SEA_DLVY_ORDERS.MFST_PORT_CD (Required)'),
    required('MFST_NBR', 'رقم المانفيست', WRITE, 'SEA_DLVY_ORDERS.MFST_NBR (Required)'),
    required('MFST_DT', 'تاريخ المانفيست', WRITE, 'SEA_DLVY_ORDERS.MFST_DT (Required)'),
    required('OWNER_NBR', 'مالك البضاعة', WRITE, 'SEA_DLVY_ORDERS.OWNER_NBR (Required)'),
    ('PORT_CD VALIDATION', 'PORT_CD', 'RETURN SPSS5100.PORT_CD_VALIDATION(P_PORT_CD => :P5100_PORT_CD);', CREATE,
     'SEA_DLVY_ORDERS.PORT_CD.WHEN-VALIDATE-ITEM'),
    ('SHPG_AGNT_NBR VALIDATION', 'SHPG_AGNT_NBR',
     'RETURN SPSS5100.SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P5100_SHPG_AGNT_NBR);', CREATE,
     'SEA_DLVY_ORDERS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (CHK_AGNT_IS_ACTV 18-510)'),
    ('DO_NBR VALIDATION', 'DO_NBR', 'RETURN SPSS5100.DO_NBR_VALIDATION(P_DO_NBR => :P5100_DO_NBR);', CREATE,
     'SEA_DLVY_ORDERS.DO_NBR.WHEN-VALIDATE-ITEM (18-560)'),
    ('DO_ISS_DT VALIDATION', 'DO_ISS_DT', 'RETURN SPSS5100.DO_ISS_DT_VALIDATION(P_DO_ISS_DT => :P5100_DO_ISS_DT);', CREATE,
     'SEA_DLVY_ORDERS.DO_ISS_DT.WHEN-VALIDATE-ITEM (18-565)'),
    ('MFST_PORT_CD VALIDATION', 'MFST_PORT_CD',
     'RETURN SPSS5100.MFST_PORT_CD_VALIDATION(P_MFST_PORT_CD => :P5100_MFST_PORT_CD);', WRITE,
     'SEA_DLVY_ORDERS.MFST_PORT_CD.WHEN-VALIDATE-ITEM'),
    ('VYG_MFST_NBR VALIDATION', 'VYG_MFST_NBR',
     'RETURN SPSS5100.VYG_MFST_NBR_VALIDATION(P_MFST_PORT_CD => :P5100_MFST_PORT_CD, P_UB_VYG_NBR => :P5100_UB_VYG_NBR, '
     'P_UB_VYG_DT => :P5100_UB_VYG_DT, P_VYG_MFST_NBR => :P5100_VYG_MFST_NBR, %s);' % LOC, WRITE,
     'SEA_DLVY_ORDERS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM (P_DO_ISS_LOC 3: 18-555)'),
    ('MFST_NBR VALIDATION', 'MFST_NBR',
     'RETURN SPSS5100.MFST_NBR_VALIDATION(P_MFST_PORT_CD => :P5100_MFST_PORT_CD, P_MFST_NBR => :P5100_MFST_NBR, '
     'P_MFST_DT => :P5100_MFST_DT);', WRITE, 'SEA_DLVY_ORDERS.MFST_NBR.WHEN-VALIDATE-ITEM (18-570 / 18-999)'),
    ('OWNER_NBR VALIDATION', 'OWNER_NBR',
     'RETURN SPSS5100.OWNER_NBR_VALIDATION(P_MFST_PORT_CD => :P5100_MFST_PORT_CD, P_MFST_TYPE => :P5100_MFST_TYPE, '
     'P_MFST_NBR => :P5100_MFST_NBR, P_MFST_DT => :P5100_MFST_DT, P_OWNER_NBR => :P5100_OWNER_NBR);', WRITE,
     'SEA_DLVY_ORDERS.OWNER_NBR.WHEN-VALIDATE-ITEM (CGFK SDO_BO_FK)'),
    ('IMPR_NBR VALIDATION', 'IMPR_NBR',
     'RETURN SPSS5100.IMPR_NBR_VALIDATION(P_PORT_CD => :P5100_PORT_CD, P_IMPR_NBR => :P5100_IMPR_NBR, '
     'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR);', WRITE, 'SEA_DLVY_ORDERS.IMPR_NBR.WHEN-VALIDATE-ITEM (18-220)'),
    ('PORT_CNTRCTR_CD VALIDATION', 'PORT_CNTRCTR_CD',
     'RETURN SPSS5100.PORT_CNTRCTR_CD_VALIDATION(P_PORT_CD => :P5100_PORT_CD, P_PORT_CNTRCTR_CD => :P5100_PORT_CNTRCTR_CD, '
     'P_DSCHRG_AREA_CD => :P5100_DSCHRG_AREA_CD);', WRITE, 'SEA_DLVY_ORDERS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (18-403 / 404)'),
    ('DSCHRG_AREA_CD VALIDATION', 'DSCHRG_AREA_CD',
     'RETURN SPSS5100.DSCHRG_AREA_CD_VALIDATION(P_PORT_CD => :P5100_PORT_CD, P_PORT_CNTRCTR_CD => :P5100_PORT_CNTRCTR_CD, '
     'P_DSCHRG_AREA_CD => :P5100_DSCHRG_AREA_CD);', WRITE, 'SEA_DLVY_ORDERS.DSCHRG_AREA_CD.WHEN-VALIDATE-ITEM (18-406 / 404)'),
]

COMPUTATIONS = []

SEARCH_SQL = '\n'.join([
    '-- LOV form LOV_SEA_DLVY_ORDERS (P_PORT_CD / P_SHPG_AGNT of CALL_DO_LOV): orders of the port of the user (99 = every',
    '-- port), the agent user sees his orders. One optional search text; no ORDER BY and no sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(sdo.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               sdo.do_nbr, FORMS_APX.HIJRI_TEXT(sdo.do_iss_dt) AS do_iss_dt, sdo.shpg_agnt_nbr, shag.agnt_arbc_name,',
    '               bo.owner_name, sdo.mfst_nbr, FORMS_APX.HIJRI_TEXT(sdo.mfst_dt) AS mfst_dt, st.rv_meaning AS do_sta',
    '          FROM sea_dlvy_orders sdo, shpg_agnts shag, bl_owners bo, cg_ref_codes st',
    '         WHERE sdo.port_cd = NVL(:P510001_P_PORT_CD, sdo.port_cd)',
    '           AND (:P510001_P_SHPG_AGNT_NBR IS NULL OR sdo.shpg_agnt_nbr = :P510001_P_SHPG_AGNT_NBR)',
    '           AND shag.shpg_agnt_nbr (+) = sdo.shpg_agnt_nbr',
    '           AND bo.port_cd (+) = sdo.mfst_port_cd AND bo.mfst_type (+) = sdo.mfst_type AND bo.mfst_nbr (+) = sdo.mfst_nbr',
    '           AND bo.mfst_dt (+) = sdo.mfst_dt AND bo.owner_nbr (+) = sdo.owner_nbr',
    "           AND st.rv_domain (+) = 'DLVY_ORDER_STATUS' AND st.rv_low_value (+) = TO_CHAR(sdo.do_sta_cd)) x",
    " WHERE (:P510001_SEARCH IS NULL OR INSTR(UPPER(x.do_nbr || '|' || x.do_iss_dt || '|' || x.shpg_agnt_nbr || '|' ||",
    "                   x.agnt_arbc_name || '|' || x.owner_name || '|' || x.mfst_nbr || '|' || x.mfst_dt || '|' || x.do_sta),",
    "                   UPPER(TRIM(:P510001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('DO_NBR', 'رقم اذن التسليم', 'NUMBER', 'link'),
    ('DO_ISS_DT', 'تاريخه', 'VARCHAR2', 'text'), ('SHPG_AGNT_NBR', 'وكيل الشحن', 'NUMBER', 'text'),
    ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2', 'text'), ('OWNER_NAME', 'المالك', 'VARCHAR2', 'text'),
    ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'text'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'),
    ('DO_STA', 'حالة الاذن', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_SHPG_AGNT_NBR']

SEARCH_PARAMETERS = ('-- CALL_DO_LOV: the port of the user (99 = every port), the agent user sees his orders\n'
                     ':P510001_P_PORT_CD := CASE WHEN NVL(:P_CURR_PORT_CD, 99) <> 99 THEN :P_CURR_PORT_CD END;\n'
                     ':P510001_P_SHPG_AGNT_NBR := CASE WHEN :V_USR_TYPE = 3 THEN :P_SHPG_AGNT_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = ['CD5_TRNFR2REVIEW', 'CD10_REJECT_DO', 'CD15_ACCEPT_DO', 'CD20_CANCEL_ACCEPT', 'PRINT_DO', 'DISCNCT_DO_DCLTN',
             'RECNCT_DO_DCLTN', 'DISCNCT_LAST_DCLTN']

FUN_ARGS = 'P_PAGE_PK => :P0_PAGE_PK, %s, V_USR_TYPE => :V_USR_TYPE' % LOC

CONFIRM_JS = ("if ($v('P5100_CONFIRM_TEXT')) { apex.message.confirm($v('P5100_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("var t = $v('P5100_CALL_TARGET'), u = $v('P5100_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (u) { apex.navigation.redirect(u); }")

DO_KEY = fos('SPSS5100.DO_KEY_WHEN_VALIDATE_ITEM(P_PORT_CD => :P5100_PORT_CD, P_SHPG_AGNT_NBR => :P5100_SHPG_AGNT_NBR, '
             'P_DO_NBR => :P5100_DO_NBR, P_DO_ISS_DT => :P5100_DO_ISS_DT, P_DO_EXISTS => :P5100_DO_EXISTS, '
             'P_FOUND_ROW_ID => :P5100_FOUND_ROW_ID);',
             I('PORT_CD', 'SHPG_AGNT_NBR', 'DO_NBR', 'DO_ISS_DT'), I('DO_ISS_DT', 'DO_EXISTS', 'FOUND_ROW_ID'))
QUERY = dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P5100_DO_EXISTS', 'Y'))

def wvi(item, code, submit, s, extra=()):
    return ('%s WHEN-VALIDATE-ITEM' % item, 'change', ('ITEM', PI + item), ('NOT_NULL', None), False,
            [chk(code, I(*submit))] + list(extra), 'SEA_DLVY_ORDERS.%s.WHEN-VALIDATE-ITEM (%s)' % (item, s))

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    wvi('PORT_CD', 'SPSS5100.PORT_CD_VALIDATION(P_PORT_CD => :P5100_PORT_CD)', ['PORT_CD'], 'CGFK SDO_SDP_FK'),
    wvi('SHPG_AGNT_NBR', 'SPSS5100.SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P5100_SHPG_AGNT_NBR)', ['SHPG_AGNT_NBR'],
        'CHK_AGNT_IS_ACTV 18-510'),
    wvi('DO_NBR', 'SPSS5100.DO_NBR_VALIDATION(P_DO_NBR => :P5100_DO_NBR)', ['DO_NBR'],
        '18-560; KEY-NEXT-ITEM: date of the only order, the order exists = EXECUTE_QUERY', [DO_KEY, QUERY]),
    wvi('DO_ISS_DT', 'SPSS5100.DO_ISS_DT_VALIDATION(P_DO_ISS_DT => :P5100_DO_ISS_DT)', ['DO_ISS_DT'],
        '18-565; the order exists = EXECUTE_QUERY', [DO_KEY, QUERY]),
    wvi('MFST_PORT_CD', 'SPSS5100.MFST_PORT_CD_VALIDATION(P_MFST_PORT_CD => :P5100_MFST_PORT_CD)', ['MFST_PORT_CD'],
        'active port'),
    wvi('UB_VYG_NBR', 'SPSS5100.UB_VYG_NBR_VALIDATION(P_MFST_PORT_CD => :P5100_MFST_PORT_CD, P_UB_VYG_NBR => :P5100_UB_VYG_NBR, '
        '%s)' % LOC, ['MFST_PORT_CD', 'UB_VYG_NBR', 'ISSUE_LOCATION'], '18-550'),
    wvi('VYG_MFST_NBR', 'SPSS5100.VYG_MFST_NBR_VALIDATION(P_MFST_PORT_CD => :P5100_MFST_PORT_CD, P_UB_VYG_NBR => '
        ':P5100_UB_VYG_NBR, P_UB_VYG_DT => :P5100_UB_VYG_DT, P_VYG_MFST_NBR => :P5100_VYG_MFST_NBR, %s)' % LOC,
        ['MFST_PORT_CD', 'UB_VYG_NBR', 'UB_VYG_DT', 'VYG_MFST_NBR', 'ISSUE_LOCATION'], '18-555'),
    wvi('MFST_NBR', 'SPSS5100.MFST_NBR_VALIDATION(P_MFST_PORT_CD => :P5100_MFST_PORT_CD, P_MFST_NBR => :P5100_MFST_NBR, '
        'P_MFST_DT => :P5100_MFST_DT)', ['MFST_PORT_CD', 'MFST_NBR', 'MFST_DT'], '18-570 / 18-999'),
    wvi('OWNER_NBR', 'SPSS5100.OWNER_NBR_VALIDATION(P_MFST_PORT_CD => :P5100_MFST_PORT_CD, P_MFST_TYPE => :P5100_MFST_TYPE, '
        'P_MFST_NBR => :P5100_MFST_NBR, P_MFST_DT => :P5100_MFST_DT, P_OWNER_NBR => :P5100_OWNER_NBR)',
        ['MFST_PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'OWNER_NBR'], 'CGFK SDO_BO_FK'),
    wvi('IMPR_NBR', 'SPSS5100.IMPR_NBR_VALIDATION(P_PORT_CD => :P5100_PORT_CD, P_IMPR_NBR => :P5100_IMPR_NBR, '
        'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR)', ['PORT_CD', 'IMPR_NBR'], '18-220'),
    wvi('PORT_CNTRCTR_CD', 'SPSS5100.PORT_CNTRCTR_CD_VALIDATION(P_PORT_CD => :P5100_PORT_CD, P_PORT_CNTRCTR_CD => '
        ':P5100_PORT_CNTRCTR_CD, P_DSCHRG_AREA_CD => :P5100_DSCHRG_AREA_CD)', ['PORT_CD', 'PORT_CNTRCTR_CD', 'DSCHRG_AREA_CD'],
        '18-403 / 404'),
    wvi('DSCHRG_AREA_CD', 'SPSS5100.DSCHRG_AREA_CD_VALIDATION(P_PORT_CD => :P5100_PORT_CD, P_PORT_CNTRCTR_CD => '
        ':P5100_PORT_CNTRCTR_CD, P_DSCHRG_AREA_CD => :P5100_DSCHRG_AREA_CD)', ['PORT_CD', 'PORT_CNTRCTR_CD', 'DSCHRG_AREA_CD'],
        '18-406 / 404'),
    ('ADD_BL_SEQ WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P5100_ADD_BL_SEQ'), ('NOT_NULL', None), False,
     [chk('SPSS5100.BL_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ADD_BL_SEQ => :P5100_ADD_BL_SEQ, %s, '
          'P_CURR_PORT_CD => :P_CURR_PORT_CD)' % LOC, I('ADD_BL_SEQ', 'ISSUE_LOCATION'))],
     'SEA_DLVY_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM (18-515 / 520 / 525 / 321 / 530 / 535 / 540 / 401 / 545 / 178)'),
    ('ADD_EXIT_REQ_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P5100_ADD_EXIT_REQ_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS5100.EXIT_REQ_NBR_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_ADD_EXIT_REQ_NBR => :P5100_ADD_EXIT_REQ_NBR, '
          'P_ADD_EXIT_REQ_DT => :P5100_ADD_EXIT_REQ_DT)', I('ADD_EXIT_REQ_NBR', 'ADD_EXIT_REQ_DT'))],
     'SEA_DLVY_ITEMS.EXIT_REQ_NBR.WHEN-VALIDATE-ITEM (18-179, request already on another order)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P5100_FUNCTION_CODE := '%s';\nSPSS5100.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, "
          "P_CONFIRM_TEXT => :P5100_CONFIRM_TEXT);" % (code, code, FUN_ARGS),
          I('ISSUE_LOCATION'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules + the Forms confirm of PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS5100.CALL_FUNCTION(FUNCTION_CODE => :P5100_FUNCTION_CODE, %s, '
          'P_CALL_URL => :P5100_CALL_URL, P_CALL_TARGET => :P5100_CALL_TARGET);' % FUN_ARGS,
          I('FUNCTION_CODE', 'ISSUE_LOCATION'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of the chosen function (submit)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS5100/f345_spss5100.sql
-- Generated by: Claude Code (scripts/gen_apex_spss5100.py, step 04) from
--               analysis/SPSS5100/SPSS5100_apex_page_spec.md, %s, form SPSS5100 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: editable native Form region on
--               SEA_DLVY_ORDERS (key ROWID) + Tabs Container CG_TAB_1 (Forms tab canvas) + add-items region with the
--               Interactive Grid SEA_DLVY_ITEMS (delete only); side-menu functions (custom events, EXECUTE_FUNCTION);
--               one-line calls into package SPSS5100 (version 001), FORMS_APX and LOV_APX (060).
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 5100 (main), 510001 (search = LOV_SEA_DLVY_ORDERS).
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

LOCK_ATTR = 'readonly tabindex="-1" style="pointer-events:none"'

def items(P_, rows, seq):
    for region, name, col_, kind, label, dt, newline, span, x in rows:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col_, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']),
                  **{a: v for a, v in x.items() if a not in ('src', 'locked')})
        text_ = page_item(PG, R_SDO, seq, it, form_region=region != R_ADD)
        if x.get('locked'):   # Enabled = false: locked, still submitted (CLAUDE.md 3l)
            text_ = text_.replace("\n,p_is_persistent=>", "\n,p_tag_attributes=>%s\n,p_is_persistent=>" % q(LOCK_ATTR), 1)
        P_.append(text_)
    return seq

def grid_region(P_, g):
    nid(g['key'], 1)
    P_.append(call('create_page_plug', [
        ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
        ('p_parent_plug_id', ref(g['parent'])),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_ajax_items_to_submit', q(g['items'])),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_plug_comment', src(g['src'] + ' / spec 3'))]))
    P_.extend(grid_row_columns(g['key']))
    for i, c in enumerate(g['cols']):
        P_.append(grid_column(g['key'], c, (i + 3) * 10))
    P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                            [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], g['rows']))

TAB_PAGES = [   # n, title, condition (no condition on a tab whose items other components depend on, CLAUDE.md 3k)
    (1, 'جمرك الاصدار', None), (2, 'رقم المانفيست', None), (3, 'حالة الاذن', RECORD),
    (4, 'البيان الجمركي', "SPSS5100.TAB_VISIBLE(P_TAB => 'CG$TAB_PAGE_4', P_PAGE_PK => :P0_PAGE_PK, %s)" % LOC),
    (5, 'البيان الإحصائي', "SPSS5100.TAB_VISIBLE(P_TAB => 'CG$TAB_PAGE_5', P_PAGE_PK => :P0_PAGE_PK, %s)" % LOC),
    (6, 'الإذن الجديد', "SPSS5100.TAB_VISIBLE(P_TAB => 'CG$TAB_PAGE_6', P_PAGE_PK => :P0_PAGE_PK, %s)" % LOC),
    (7, 'التبادل الإلكتروني', "SPSS5100.TAB_VISIBLE(P_TAB => 'CG$TAB_PAGE_7', P_PAGE_PK => :P0_PAGE_PK, %s)" % LOC),
    (8, 'متعهد التفريغ', None)]

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS5100.fmb (window "Sea Dlvy Orders", canvas CG$PAGE_1 + tab canvases CG$TAB_1 / '
                               'CG$TAB_9) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS5100.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-truck" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">التسليم</div><div class="cg-hero-t">&P5100_HERO_TITLE.</div>'
            '<div class="cg-hero-d">أذونات تسليم بضائع البوالص أو طلبات الإخراج لمالكها</div></div></div></div>')
    nid('5100:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('5100:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('SEA_DLVY_ORDERS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS5100.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region(R_SDO, 'اذن التسليم', 'SEA_DLVY_ORDERS', 10, 'SEA_DLVY_ORDERS', 'i:u:d',
                  'SPSS5100.SEA_DLVY_ORDERS (master, single record, base table SEA_DLVY_ORDERS, insert / update / delete; '
                  'key mode ROWID) / spec 3'))
    A(tabs_region(PG, R_TABS, 'بيانات الإذن', 'CG_TAB_1', 20, None,
                  'SPSS5100 tab canvas CG$TAB_1 (8 tab pages of block SEA_DLVY_ORDERS) -> Tabs Container (Static ID '
                  'without $) / spec 2'))
    for n, title, cond in TAB_PAGES:
        A(static_region(TAB[n], title, 'CG_TAB_PAGE_%d' % n, n * 10, R_TABS,
                        'SPSS5100 tab page CG$TAB_PAGE_%d (items of block SEA_DLVY_ORDERS; SET_TAB_PAGE_PROPERTY VISIBLE '
                        '= this condition) / spec 3' % n, condition=None if cond == RECORD else cond))
    A(static_region(R_ADD, 'أصناف الإذن', 'SEA_DLVY_ITEMS_ADD', 30, None,
                    'SPSS5100 block SEA_DLVY_ITEMS (tab canvas CG$TAB_9: BL / item / out request / out item pages) - '
                    'the BL or out request to add + the items grid / spec 3', condition=RECORD))
    A(button(PG, '5100:btn:ADD_ITEMS', R_ADD, 40, 'ADD_ITEMS', 'إضافة للإذن', 'fa-plus', 'cg-b-create', 'SUBMIT',
             'SPSS5100 SEA_DLVY_ITEMS.ON-INSERT (a new record with BL_SEQ2 / EXIT_REQ_NBR adds its items) / spec 3',
             condition="%s AND :P5100_ITEMS_LOCKED = 'N'" % RECORD))
    grid_region(P_, GRID)
    UNCERTAIN.add('Tabs Container CG_TAB_1 (REGION_TABS, t-TabsRegion-mod--simple) with Form region items placed in '
                  'its static tab regions (p_item_plug_id = tab, p_item_source_plug_id = the Form region)')
    nid('5100:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('5100:branch:STAY')), ('p_branch_name', q('SPSS5100 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:5100:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the order after COMMIT / a function (P0_PAGE_PK kept) / spec 12'))]))
    seq = items(P_, ORDER_ITEMS, 0)
    seq = items(P_, TAB_ITEMS, seq)
    seq = items(P_, ADD_ITEMS, seq)
    seq = 1000
    for region, name, col_, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col_, data_type=dt, value_protected=vp,
                  pk=(col_ == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (name, item, code, cond_, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond_, s))
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '5100:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS5100 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq_, point, name, None, cond_, 'SPSS5100 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        elif code.startswith('IG:'):
            A(process(key, seq_, point, name, None, cond_, 'SPSS5100 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS5100 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_05100', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS5100 DO_LOV_BUT (PU CALL_DO_LOV) -> LOV form LOV_SEA_DLVY_ORDERS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة اذونات التسليم')),
        ('p_region_name', q('SEA_DLVY_ORDERS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_SEA_DLVY_ORDERS query criteria as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='SEA_DLVY_ORDERS_SEARCH', title='اذونات التسليم', seq=20, uid='510001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P510001_SEARCH'] + ['P510001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_SEA_DLVY_ORDERS.SEA_DLVY_ORDERS (orders of the port of the user / of the agent user); one search text '
                 'over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:5100:&SESSION.::&DEBUG.:5100:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P510001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_SEA_DLVY_ORDERS query criteria (order, agent, owner, manifest ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P510001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_SEA_DLVY_ORDERS :PARAMETER.%s (process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS5100 PU CALL_DO_LOV (port / agent of the user; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_SEA_DLVY_ORDERS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS5100 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_SEA_DLVY_ORDERS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P510001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_SEA_DLVY_ORDERS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P510001_SEARCH'))], refresh],
             'LOV_SEA_DLVY_ORDERS new search criteria / spec 3')]:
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
    os.makedirs(os.path.join(ROOT, 'work', FORM, 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', FORM, 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
