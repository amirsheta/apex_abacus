# -*- coding: utf-8 -*-
"""
gen_apex_spss7200.py - step 04: APEX 21.2 component export of SPSS7200 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS7200 (load permits of transhipment, تصاريح تحميل المسافنة): the permit LOAD_PERMITS (1 row, insert / update /
delete) on the export transhipment manifest (MFST_TYPE 2 / 5) and the tab canvas CG$M_TAB_1 with
  tab 1  TRANSHP_ITEMS     the inward items attached to the permit (ON-INSERT adds every free item of a BL)
  tab 2  BL_STRG_FEES      storage fees per BL (update of the exemption by the function STRG_EXMT)
  tab 3  TRNSHP_STRG_WVRS  collection order / receipt / waiver of the permit (display)
and 20 side-menu functions (PU EXEC_FUNS). Layout: page 7200 = hero + editable Form region LOAD_PERMITS + a real Tabs
Container CG_M_TAB_1 (Forms tab canvas, CLAUDE.md 3g / 3e) with the add-BL items + editable IG TRANSHP_ITEMS, the
editable IG BL_STRG_FEES and the Static region TRNSHP_STRG_WVRS. Search page 720001 = LOV form LOV_SEA_LOAD_PERMITS.
Cloned from scripts/gen_apex_spss6100.py / gen_apex_spss6510.py (shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS7200/SPSS7200_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS7200/f345_spss7200.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS7200/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss7200.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-08', '20261208000000'
FORM = 'SPSS7200'
PG, PG_SEARCH = 7200, 720001
PI = 'P7200_'
SHARED_BASE = 87200                # SPSS forms: 8 + form number
TITLE = 'بيانات تصاريح تحميل المسافنة'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS7200_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P7200_PORT_CD',
                                               P_MFST_TYPE_ITEM='P7200_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'),
      ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2'), ('DPTR_DT', 'تاريخ التحميل', 'VARCHAR2')],
     'LOAD_PERMITS.MFST_NBR.KEY-LISTVAL (LOV form LOV_VSSL_MFSTS of the export manifests 2 / 5; bound to P7200_PORT_CD / '
     'P7200_MFST_TYPE)'),
    ('SPSS7200_IMPORT_MANIFESTS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P7200_PORT_CD',
                                               P_MFST_TYPE_ITEM='P7200_IN_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'TRANSHP_ITEMS.MFST_NBR.KEY-LISTVAL / IN_MFST_LOV (LOV form LOV_VSSL_MFSTS of the inward manifests 1 / 4; bound to '
     'P7200_PORT_CD / P7200_IN_MFST_TYPE)'),
    ('SPSS7200_MANIFEST_BLS', lov_apx.call('LOV_MANIFEST_BLS', P_PORT_ITEM='P7200_PORT_CD',
                                           P_MFST_TYPE_ITEM='P7200_IN_MFST_TYPE', P_MFST_NBR_ITEM='P7200_IN_MFST_NBR',
                                           P_MFST_DT_ITEM='P7200_IN_MFST_DT'),
     [('D', 'مسلسل البوليصة', 'NUMBER'), ('BL_NBR', 'رقمها الأصلي', 'VARCHAR2'), ('OWNER_NAME', 'المالك', 'VARCHAR2')],
     'TRANSHP_ITEMS.BL_SEQ.KEY-LISTVAL (LOV form LOV_VSSL_BLS of the inward manifest; bound to the add-BL items)'),
    ('SPSS7200_CONTAINERS', lov_apx.call('LOV_VSSL_CNTNRS', P_MANIFEST_ITEM='P7200_MANIFEST_ROW_ID'),
     [('D', 'مسلسل الحاوية', 'NUMBER'), ('CNTNR_MRK', 'العلامة المميزة', 'VARCHAR2'), ('CNTNR_TYPE', 'نوعها', 'VARCHAR2')],
     'TRANSHP_ITEMS.OUT_CNTNR_SEQ.KEY-LISTVAL (CGFK$TRANSHP_ITEMS_OUT_CNTNR_S: containers of the export manifest of the '
     'permit, P7200_MANIFEST_ROW_ID = its VSSL_MFSTS ROWID)'),
    ('SPSS7200_FOREIGN_PORTS', lov_apx.call('SEA_FOREIGN_PORTS', P_COUNTRY_ITEM='P7200_CTRY_CD'),
     [('D', 'رمز الميناء', 'VARCHAR2'), ('PORT_ENG_NAME', 'اسم الميناء', 'VARCHAR2')],
     'LOAD_PERMITS.FRGN_PORT_CD.KEY-LISTVAL (LOV form LOV_SEA_FRGN_PORTS, P_CTRY_CD; the shared LOV_SEA_FRGN_PORTS is '
     'bound to CTRY_CD - not reused)'),
]

# static LOVs (Forms list items; values from the XML): name, [(display, return)], source
STATIC_LOVS = [
    ('LOV_EXPORT_TRANSHIP_TYPES', [('مانفيست صادر بضائع', '2'), ('مسافنة صادر-مباشر', '5')],
     'LOAD_PERMITS.MFST_TYPE (list item, only 2 / 5 accepted by WHEN-VALIDATE-ITEM, Initial Value 5)'),
    ('LOV_INWARD_TRANSHIP_TYPES', [('مانفيست وارد', '1'), ('مسافنة وارد -مباشر', '4')],
     'TRANSHP_ITEMS.MFST_TYPE (list item, only 1 / 4 accepted by WHEN-VALIDATE-ITEM, Initial Value 1)'),
    ('LOV_LOAD_PERMIT_STATUS', [('مبدئي', '0'), ('معروض على الجمرك', '1'), ('تمت مراجعته و اعتماده', '2'),
                                ('معتمد و مسدد بتعهد', '3'), ('معتمد و مسدد', '4'), ('غير مسدد', '5')],
     'LOAD_PERMITS.PYMT_STA_CD / BL_STRG_FEES.PYMT_STAT (list items)'),
    ('LOV_LOAD_PERMIT_EDI_STATUS', [('مستلم الكترونيا من وكيل الشحن', '1'), ('مستلم الكترونيا وتم اعتماد البيانات', '2'),
                                    ('مستلم الكترونيا ومعتمد و مسدد', '3'),
                                    ('مستلم الكترونيا وبانتظار اجراء يدوي من الموظف', '4')],
     'LOAD_PERMITS.EDI_STA_CD (list item)'),
    ('LOV_WAIVER_STATUS', [('لا يوجد تعهد', '0'), ('تعهد مفتوح', '1'), ('تعهد مسدد و منتهي', '2')],
     'TRNSHP_STRG_WVRS.WVR_STA_CD (list item)'),
    ('LOV_LOAD_STATUS', [('مربوطة على التصريح', '1'), ('مفصولة من التصريح', '2')], 'BL_STRG_FEES.LOAD_STAT (list values)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_SHPG_AGNTS', 'LOV_COUNTRIES']

MESSAGES = [  # ON-ERROR texts of the constraints of the tables written here; name, text, source (ORA code)
    ('LP_VM_FK', 'لا يوجد مانفيست بهذا الرقم', 'LOAD_PERMITS.ON-ERROR (ORA-02291)'),
    ('LP_SHAG_FK', 'لا يوجد وكيل شحن بهذا الرقم', 'LOAD_PERMITS.ON-ERROR (ORA-02291)'),
    ('LP_SDP_FK', 'جمرك غير موجود', 'LOAD_PERMITS.ON-ERROR (ORA-02291)'),
    ('LP_FP_FK', 'لا يوجد ميناء بهذا الرمز', 'LOAD_PERMITS.ON-ERROR (ORA-02291)'),
    ('TRI_VC_FK', 'رمز الحاوية غير صحيح', 'TRANSHP_ITEMS.ON-ERROR (ORA-02291)'),
    ('TRI_VBI_FK', cic_amsg.msg_get_text(13, C13, 'MFST_NBR,ITEM_SEQ,BL_SEQ,MFST_TYPE'), 'TRANSHP_ITEMS.ON-ERROR (ORA-02291)'),
    ('TRI_LP_FK', 'لا يوجد تصريح تحميل بهذا الرقم', 'TRANSHP_ITEMS.ON-ERROR (ORA-02291)'),
    ('TSW_SHAG_FK', cic_amsg.msg_get_text(13, C13, 'رقم وكيل الشحن'), 'TRNSHP_STRG_WVRS.ON-ERROR (ORA-02291)'),
    ('TSW_SDP_FK', 'رمز الجمرك غير صحيح', 'TRNSHP_STRG_WVRS.ON-ERROR (ORA-02291)'),
    ('TSW_LP_FK', cic_amsg.msg_get_text(13, C13, 'الجمرك,رقم تصريح التحميل,تاريخ التصريح'),
     'TRNSHP_STRG_WVRS.ON-ERROR (ORA-02291)'),
    ('BFC_LP_FK', cic_amsg.msg_get_text(5, C5, 'LOAD_PERMITS,BL_FEES_CALC'), 'LOAD_PERMITS.ON-ERROR (ORA-02292)'),
    ('TRI_LP_FK', cic_amsg.msg_get_text(5, C5, 'LOAD_PERMITS,TRANSHP_ITEMS'), 'LOAD_PERMITS.ON-ERROR (ORA-02292)'),
    ('OBS_LP_FK', cic_amsg.msg_get_text(5, C5, 'LOAD_PERMITS,OUT_BL_STRG'), 'LOAD_PERMITS.ON-ERROR (ORA-02292)'),
]

# ----------------------------------------------------------------------------- page 7200
R_LP, R_TABS = '7200:plug:LOAD_PERMITS', '7200:plug:CG_M_TAB_1'
R_TAB1, R_ITEMS, R_FEES, R_WVR = ('7200:plug:CG_M_TAB_1_PAGE_1', '7200:plug:TRANSHP_ITEMS', '7200:plug:BL_STRG_FEES',
                                  '7200:plug:TRNSHP_STRG_WVRS')

HIJRI = '&P7200_HIJRI_DATE_FORMAT.'
Q_ONLY = ":P7200_QUERY_ONLY = 'Y'"
LOCKED = ":P7200_QUERY_ONLY = 'Y' OR :P7200_HEADER_LOCKED = 'Y'"
RO_PORT = ':P0_PAGE_PK IS NOT NULL OR NVL(:P_CURR_PORT_CD, 99) <> 99'
RO_AGENT = LOCKED + ' OR :V_USR_TYPE = 3'
TABS_SHOWN = 'SPSS7200.STORAGE_TABS_VISIBLE(P_PAGE_PK => :P0_PAGE_PK)'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
PERMIT_ITEMS = [
    (R_LP, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمز الجمـــرك', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P7200_SDP_PORT_NAME', read_only=RO_PORT,
          src='LOAD_PERMITS.PORT_CD (Required; port of the user, entrable for 99 only; KEY-LISTVAL PORTS_LOV = Popup LOV; '
              'WHEN-VALIDATE-ITEM 18-200)')),
    (R_LP, 'SDP_PORT_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم الجمرك', None, False, 3,
     dict(src='LOAD_PERMITS.SDP_PORT_NAME (non-database, CGFK LP_SDP_FK = Additional Output of PORT_CD)')),
    (R_LP, 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_POPUP_LOV', 'وكيل الشــحن', 'NUMBER', False, 2,
     dict(req_label=True, maxlen=5, lov='LOV_SHPG_AGNTS', manual=True, outputs='AGNT_ARBC_NAME:P7200_AGNT_ARBC_NAME',
          read_only=RO_AGENT,
          src='LOAD_PERMITS.SHPG_AGNT_NBR (Required; the agent user gets his number - WHEN-CREATE-RECORD; KEY-LISTVAL '
              'LOV_SHPG_AGNTS = Popup LOV; WHEN-VALIDATE-ITEM CHK_AGNT_IS_ACTV)')),
    (R_LP, 'AGNT_ARBC_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم الوكيل', None, False, 5,
     dict(src='LOAD_PERMITS.AGNT_ARBC_NAME (non-database, CGFK LP_SHAG_FK = Additional Output of SHPG_AGNT_NBR)')),
    (R_LP, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_SELECT_LIST', 'نوع المانفيست', 'NUMBER', True, 3,
     dict(req_label=True, lov='LOV_EXPORT_TRANSHIP_TYPES', lov_null='NO', default='5', read_only=LOCKED,
          src='LOAD_PERMITS.MFST_TYPE (list item, Initial Value 5; WHEN-VALIDATE-ITEM only 2 / 5)')),
    (R_LP, 'MFST_NBR', 'MFST_NBR', 'NATIVE_POPUP_LOV', 'مانفيست صادر', 'NUMBER', False, 2,
     dict(req_label=True, maxlen=7, lov='SPSS7200_MANIFEST_NUMBERS', cascade='P7200_PORT_CD,P7200_MFST_TYPE',
          outputs='MFST_DT:P7200_MFST_DT,VSSL_ARBC_NAME:P7200_L_SHP_VSSL_ARBC_NAME,ARRVL_DT:P7200_VM_ARRVL_DT,'
                  'DPTR_DT:P7200_VM_DPTR_DT', read_only=LOCKED,
          src='LOAD_PERMITS.MFST_NBR (Required; KEY-LISTVAL LOV_VSSL_MFSTS = Popup LOV, the number repeats every year: '
              'no manual entry; WHEN-VALIDATE-ITEM 18-570 + SHIP_CD)')),
    (R_LP, 'MFST_DT', 'MFST_DT', 'NATIVE_TEXT_FIELD', 'تاريخه', 'DATE', False, 2,
     dict(req_label=True, mask=HIJRI, src='LOAD_PERMITS.MFST_DT (Hijri; Required; Additional Output of MFST_NBR)')),
    (R_LP, 'SHIP_CD', None, 'NATIVE_TEXT_FIELD', 'الباخـــــــــرة', None, False, 1,
     dict(src='LOAD_PERMITS.SHIP_CD (non-database, POST-QUERY / MFST_NBR.WHEN-VALIDATE-ITEM)')),
    (R_LP, 'L_SHP_VSSL_ARBC_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم الباخرة', None, False, 2,
     dict(src='LOAD_PERMITS.L_SHP_VSSL_ARBC_NAME (non-database, Additional Output of MFST_NBR)')),
    (R_LP, 'VM_ARRVL_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ الوصول', None, True, 2,
     dict(src='LOAD_PERMITS.VM_ARRVL_DT (non-database, Hijri text, Additional Output of MFST_NBR)')),
    (R_LP, 'VM_DPTR_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ التحميل', None, False, 2,
     dict(src='LOAD_PERMITS.VM_DPTR_DT (non-database, Hijri text, Additional Output of MFST_NBR)')),
    (R_LP, 'PERMIT_NBR', 'PERMIT_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم التصريح', 'NUMBER', False, 2,
     dict(src='LOAD_PERMITS.PERMIT_NBR (set by PRE-INSERT: next number of the fiscal year; KEY-LISTVAL '
              'LOV_SEA_LOAD_PERMITS = search page 720001)')),
    (R_LP, 'PERMIT_DT', 'PERMIT_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ التصريح', 'DATE', False, 2,
     dict(mask=HIJRI, src='LOAD_PERMITS.PERMIT_DT (Hijri, today - WHEN-CREATE-RECORD / PRE-INSERT)')),
    (R_LP, 'PYMT_STA_CD', 'PYMT_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالته', 'NUMBER', False, 4,
     dict(lov='LOV_LOAD_PERMIT_STATUS', default='0', send=True,
          src='LOAD_PERMITS.PYMT_STA_CD (list item, Initial Value 0; set by the functions only)')),
    (R_LP, 'CTRY_CD', 'CTRY_CD', 'NATIVE_POPUP_LOV', 'بلـد التفريـــغ', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_COUNTRIES', manual=True, outputs='CRTY_ARBC_NAME:P7200_CRTY_ARBC_NAME',
          read_only=LOCKED,
          src='LOAD_PERMITS.CTRY_CD (Required; KEY-LISTVAL LOV_COUNTRIES = Popup LOV; WHEN-VALIDATE-ITEM 18-720)')),
    (R_LP, 'CRTY_ARBC_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم البلد', None, False, 3,
     dict(src='LOAD_PERMITS.CRTY_ARBC_NAME (non-database, Additional Output of CTRY_CD)')),
    (R_LP, 'FRGN_PORT_CD', 'FRGN_PORT_CD', 'NATIVE_POPUP_LOV', 'ميناء التفريــغ', 'VARCHAR2', False, 2,
     dict(req_label=True, maxlen=3, lov='SPSS7200_FOREIGN_PORTS', manual=True, cascade='P7200_CTRY_CD',
          outputs='PORT_ENG_NAME:P7200_PORT_ENG_NAME', read_only=LOCKED,
          src='LOAD_PERMITS.FRGN_PORT_CD (Required; KEY-LISTVAL LOV_SEA_FRGN_PORTS = Popup LOV of the country; '
              'WHEN-VALIDATE-ITEM 18-725)')),
    (R_LP, 'PORT_ENG_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم الميناء', None, False, 5,
     dict(src='LOAD_PERMITS.PORT_ENG_NAME (non-database, Additional Output of FRGN_PORT_CD)')),
    (R_LP, 'LP_TOT_BLS', None, 'NATIVE_TEXT_FIELD', 'عدد البوالص', None, True, 2,
     dict(default='0', display_when=RECORD, src='LOAD_PERMITS.LP_TOT_BLS (non-database, PU DSP_TOT_CNTNRS_VHCLS)')),
    (R_LP, 'LP_TOT_CNTNRS', None, 'NATIVE_TEXT_FIELD', 'عدد الحاويات', None, False, 2,
     dict(default='0', display_when=RECORD, src='LOAD_PERMITS.LP_TOT_CNTNRS (non-database, PU DSP_TOT_CNTNRS_VHCLS)')),
    (R_LP, 'LP_TOT_CARS', None, 'NATIVE_TEXT_FIELD', 'عدد المركبات', None, False, 2,
     dict(default='0', display_when=RECORD, src='LOAD_PERMITS.LP_TOT_CARS (non-database, PU DSP_TOT_CNTNRS_VHCLS)')),
    (R_LP, 'LP_STRG_FEES', None, 'NATIVE_TEXT_FIELD', 'اجمالى أرضيات', None, False, 2,
     dict(default='0', display_when=RECORD, src='LOAD_PERMITS.LP_STRG_FEES (non-database, sum of BL_STRG_FEES.STRG_FEES)')),
    (R_LP, 'DOC_INS_NBR', None, 'NATIVE_TEXT_FIELD', 'تامين سندي', None, False, 2,
     dict(display_when=':P7200_DOC_INS_NBR IS NOT NULL',
          src='LOAD_PERMITS.DOC_INS_NBR (non-database, DOC_INSES of the permit; VISIBLE when present)')),
    (R_LP, 'DOC_INS_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخه', None, False, 2,
     dict(display_when=':P7200_DOC_INS_NBR IS NOT NULL', src='LOAD_PERMITS.DOC_INS_DT (non-database, Hijri text)')),
    (R_LP, 'EDI_ACCOUNT_ID', 'EDI_ACCOUNT_ID', 'NATIVE_DISPLAY_ONLY', 'مستخدمEDI', 'VARCHAR2', True, 2,
     dict(display_when=':P7200_EDI_ACCOUNT_ID IS NOT NULL',
          src='LOAD_PERMITS.EDI_ACCOUNT_ID (electronic permits of the agent; VISIBLE when present)')),
    (R_LP, 'EDI_DOC_REF_NBR', 'EDI_DOC_REF_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم مرجعي', 'VARCHAR2', False, 3,
     dict(display_when=':P7200_EDI_ACCOUNT_ID IS NOT NULL', src='LOAD_PERMITS.EDI_DOC_REF_NBR')),
    (R_LP, 'EDI_STA_CD', 'EDI_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالةEDI', 'NUMBER', False, 5,
     dict(lov='LOV_LOAD_PERMIT_EDI_STATUS', send=True, display_when=':P7200_EDI_ACCOUNT_ID IS NOT NULL',
          src='LOAD_PERMITS.EDI_STA_CD (list item)')),
]

ADD_BL_ITEMS = [
    (R_TAB1, 'IN_MFST_TYPE', None, 'NATIVE_SELECT_LIST', 'نوع المانفيست', None, True, 3,
     dict(lov='LOV_INWARD_TRANSHIP_TYPES', lov_null='NO', default='1', persistent=True,
          src='TRANSHP_ITEMS.MFST_TYPE (list item, Initial Value 1, only 1 / 4: the inward manifest of the BL to add; '
              'Per Session for LOAD_ALL_BLS / DISCNCT_ALL_BLS)')),
    (R_TAB1, 'IN_MFST_NBR', None, 'NATIVE_POPUP_LOV', 'مانفيست وارد', None, False, 2,
     dict(maxlen=7, lov='SPSS7200_IMPORT_MANIFESTS', cascade='P7200_IN_MFST_TYPE', outputs='MFST_DT:P7200_IN_MFST_DT,'
          'VSSL_ARBC_NAME:P7200_IN_VSSL_ARBC_NAME', persistent=True,
          src='TRANSHP_ITEMS.MFST_NBR (KEY-LISTVAL / IN_MFST_LOV LOV_VSSL_MFSTS = Popup LOV; WHEN-VALIDATE-ITEM 18-570)')),
    (R_TAB1, 'IN_MFST_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ المانفيست', None, False, 2,
     dict(persistent=True, src='TRANSHP_ITEMS.MFST_DT (Hijri text, Additional Output of the inward manifest)')),
    (R_TAB1, 'IN_VSSL_ARBC_NAME', None, 'NATIVE_TEXT_FIELD', 'باخرة وارد', None, False, 3,
     dict(persistent=True, src='TRANSHP_ITEMS.VSSL_ARBC_NAME (non-database, Additional Output)')),
    (R_TAB1, 'IN_BL_SEQ', None, 'NATIVE_POPUP_LOV', 'مسلسل بوليصة', None, True, 2,
     dict(maxlen=10, lov='SPSS7200_MANIFEST_BLS', manual=True, cascade='P7200_IN_MFST_NBR',
          outputs='BL_NBR:P7200_IN_BL_NBR',
          src='TRANSHP_ITEMS.BL_SEQ (KEY-LISTVAL LOV_VSSL_BLS = Popup LOV, unique key in the manifest: manual entry; '
              'WHEN-VALIDATE-ITEM 18-143 / 151 / 152 / 153 / 154 / 413 / 735)')),
    (R_TAB1, 'IN_BL_NBR', None, 'NATIVE_TEXT_FIELD', 'رقمها الأصلي', None, False, 3,
     dict(src='TRANSHP_ITEMS.BL_NBR (non-database, Additional Output of BL_SEQ)')),
]

WAIVER_ITEMS = [
    (R_WVR, 'LP_COLL_ORD', None, 'NATIVE_TEXT_FIELD', 'مسدد بأمر قبض', None, True, 3,
     dict(src='TRNSHP_STRG_WVRS.LP_COLL_ORD (non-database, COLL_ORDERS of the permit - POST-QUERY)')),
    (R_WVR, 'LP_CO_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ الفاتورة', None, False, 3,
     dict(src='TRNSHP_STRG_WVRS.LP_CO_DT (non-database, Hijri text)')),
    (R_WVR, 'LP_RCPT_NBR', None, 'NATIVE_TEXT_FIELD', 'رقم الايصال', None, False, 3,
     dict(src='TRNSHP_STRG_WVRS.LP_RCPT_NBR (non-database)')),
    (R_WVR, 'LP_RCPT_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ الايصال', None, False, 3,
     dict(src='TRNSHP_STRG_WVRS.LP_RCPT_DT (non-database, Hijri text)')),
    (R_WVR, 'LP_BNK_BRNCH', None, 'NATIVE_TEXT_FIELD', 'مسدد في بنك', None, True, 3,
     dict(src='TRNSHP_STRG_WVRS.LP_BNK_BRNCH (non-database)')),
    (R_WVR, 'LP_BNK_BRNCH_NM', None, 'NATIVE_TEXT_FIELD', 'اسم الفرع', None, False, 9,
     dict(src='TRNSHP_STRG_WVRS.LP_BNK_BRNCH_NM (non-database)')),
    (R_WVR, 'WVR_NBR', None, 'NATIVE_TEXT_FIELD', 'رقم التعهـــد', None, True, 3,
     dict(src='TRNSHP_STRG_WVRS.WVR_NBR (inserted by PU ISSUE_WAIVER of WVR_PYMT; display here)')),
    (R_WVR, 'WVR_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخ التعهد', None, False, 3,
     dict(src='TRNSHP_STRG_WVRS.WVR_DT (Hijri text)')),
    (R_WVR, 'WVR_STA_CD', None, 'NATIVE_DISPLAY_ONLY', 'حالة التعهـد', None, False, 6,
     dict(lov='LOV_WAIVER_STATUS', default='0', src='TRNSHP_STRG_WVRS.WVR_STA_CD (list item, Initial Value 0)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_LP, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'LOAD_PERMITS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_LP, 'PORT_TYPE_CD', 'PORT_TYPE_CD', 'NUMBER', 'N', '1', 'LOAD_PERMITS.PORT_TYPE_CD (not on a canvas, Initial Value 1)'),
    (R_LP, 'MANIFEST_ROW_ID', None, None, 'N', None, 'ROWID of the export manifest (LOV SPSS7200_CONTAINERS)'),
    (R_LP, 'ITEM_ROW_ID', None, None, 'N', None, 'current TRANSHP_ITEMS record (ROWID selected in the grid)'),
    (R_LP, 'FEE_ROW_ID', None, None, 'N', None, 'current BL_STRG_FEES record (ROWID selected in the grid)'),
    (R_LP, 'QUERY_ONLY', None, None, 'Y', 'N', 'MAKE_BLOCK_QUERY_ONLY of WHEN-NEW-RECORD-INSTANCE (SPSS7200.RECORD_STATE)'),
    (R_LP, 'HEADER_LOCKED', None, None, 'Y', 'N',
     'header items locked once the permit has items (WHEN-NEW-RECORD-INSTANCE; UPDT_PERMIT_HDR unlocks)'),
    (R_LP, 'UPDATE_HEADER', None, None, 'Y', 'N', ':GLOBAL.CHOSEN_FUN = UPDT_PERMIT_HDR (Per Session)'),
    (R_LP, 'STORAGE_EXEMPTION', None, None, 'Y', 'N', 'function STRG_EXMT chosen: exemption columns editable (Per Session)'),
    (R_LP, 'STATE_PAGE_PK', None, None, 'Y', None, 'permit of UPDATE_HEADER / STORAGE_EXEMPTION (reset for another permit)'),
    (R_LP, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_LP, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of the function (PU EXEC_FUNS alerts 18-625 ...)'),
    (R_LP, 'CALL_URL', None, None, 'N', None, 'URL of a function (FOS SPSS7200.CALL_FUNCTION; none here)'),
    (R_LP, 'CALL_TARGET', None, None, 'N', None, 'how to run the function (SUBMIT)'),
    (R_LP, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS / ADD BL'),
    (R_LP, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS7200.ADJ_FUNS)'),
    (R_LP, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_LP, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_LP, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT'),
]

PERSISTENT_HIDDEN = {'UPDATE_HEADER', 'STORAGE_EXEMPTION', 'STATE_PAGE_PK'}

S_I = 'Source: SPSS7200.TRANSHP_ITEMS.'
ITEMS_SQL = '\n'.join([
    '-- block TRANSHP_ITEMS of the open permit (relation TRI_LP_FK); POST-QUERY CGFK$QRY_TRANSHP_ITEMS_TRI_VBI: the item,',
    '-- BL, container and ship of the inward manifest; OUT_CNTNR_* = CGFK TRI_VC_FK. Block ORDER BY BL_SEQ (report sorting).',
    'SELECT ROWIDTOCHAR(tri.ROWID) AS row_id, tri.prcsd_item_seq, tri.mfst_type, tri.mfst_nbr,',
    '       FORMS_APX.HIJRI_TEXT(tri.mfst_dt) AS mfst_dt, shp.vssl_arbc_name, tri.bl_seq, vb.bl_nbr, bo.owner_name,',
    '       tri.item_seq, vbi.item_gds_desc, vbi.cntnr_seq AS vbi_cntnr_seq, vc.cntnr_mrk, cntt.cntnr_type,',
    '       tri.out_cntnr_seq, ovc.cntnr_mrk AS out_cntnr_mrk, octt.cntnr_type AS out_cntnr_type',
    '  FROM transhp_items tri, load_permits lp, vssl_bl_items vbi, vssl_bls vb, vssl_mfsts vm, ships shp, bl_owners bo,',
    '       vssl_cntnrs vc, cntnr_types cntt, vssl_cntnrs ovc, cntnr_types octt',
    ' WHERE lp.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND tri.port_cd = lp.port_cd AND tri.permit_nbr = lp.permit_nbr AND tri.permit_dt = lp.permit_dt',
    '   AND vbi.port_cd (+) = tri.port_cd AND vbi.mfst_type (+) = tri.mfst_type AND vbi.mfst_nbr (+) = tri.mfst_nbr',
    '   AND vbi.mfst_dt (+) = tri.mfst_dt AND vbi.bl_seq (+) = tri.bl_seq AND vbi.item_seq (+) = tri.item_seq',
    '   AND vb.port_cd (+) = tri.port_cd AND vb.mfst_type (+) = tri.mfst_type AND vb.mfst_nbr (+) = tri.mfst_nbr',
    '   AND vb.mfst_dt (+) = tri.mfst_dt AND vb.bl_seq (+) = tri.bl_seq',
    '   AND vm.port_cd (+) = tri.port_cd AND vm.mfst_type (+) = tri.mfst_type AND vm.mfst_nbr (+) = tri.mfst_nbr',
    '   AND vm.mfst_dt (+) = tri.mfst_dt AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd',
    '   AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr',
    '   AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr',
    '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq AND cntt.cntnr_type_cd (+) = vc.cntnr_type_cd',
    '   AND ovc.port_cd (+) = tri.port_cd AND ovc.mfst_type (+) = tri.out_mfst_type AND ovc.mfst_nbr (+) = tri.out_mfst_nbr',
    '   AND ovc.mfst_dt (+) = tri.out_mfst_dt AND ovc.cntnr_seq (+) = tri.out_cntnr_seq',
    '   AND octt.cntnr_type_cd (+) = ovc.cntnr_type_cd',
    ' ORDER BY tri.bl_seq'])

ITEM_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_I + 'ROWID (grid key)'),
    dict(name='PRCSD_ITEM_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل بالتصريح', comment=S_I + 'PRCSD_ITEM_SEQ'),
    dict(name='MFST_TYPE', kind='DISPLAY', data_type='NUMBER', heading='نوع المانفيست', default='1', comment=S_I + 'MFST_TYPE (1 / 4)'),
    dict(name='MFST_NBR', kind='DISPLAY', data_type='NUMBER', heading='مانفيست وارد', comment=S_I + 'MFST_NBR'),
    dict(name='MFST_DT', kind='DISPLAY', data_type='VARCHAR2', heading='تاريخ المانفيست', comment=S_I + 'MFST_DT (Hijri text)'),
    dict(name='VSSL_ARBC_NAME', kind='DISPLAY', data_type='VARCHAR2', heading='باخرة وارد', comment=S_I + 'VSSL_ARBC_NAME'),
    dict(name='BL_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل بوليصة', comment=S_I + 'BL_SEQ'),
    dict(name='BL_NBR', kind='DISPLAY', data_type='VARCHAR2', heading='رقمها الأصلي', comment=S_I + 'BL_NBR (non-database)'),
    dict(name='OWNER_NAME', kind='DISPLAY', data_type='VARCHAR2', heading='المــــــالك', comment=S_I + 'OWNER_NAME'),
    dict(name='ITEM_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل الصنف', comment=S_I + 'ITEM_SEQ'),
    dict(name='ITEM_GDS_DESC', kind='DISPLAY', data_type='VARCHAR2', heading='وصف بضاعة', comment=S_I + 'ITEM_GDS_DESC'),
    dict(name='VBI_CNTNR_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل الحاوية', comment=S_I + 'VBI_CNTNR_SEQ'),
    dict(name='CNTNR_MRK', kind='DISPLAY', data_type='VARCHAR2', heading='العلامة المميزة', comment=S_I + 'CNTNR_MRK'),
    dict(name='CNTNR_TYPE', kind='DISPLAY', data_type='VARCHAR2', heading='نوعها', comment=S_I + 'CNTNR_TYPE'),
    dict(name='OUT_CNTNR_SEQ', kind='POPUP', data_type='NUMBER', heading='الحاوية البديلة', lov='SPSS7200_CONTAINERS',
         outputs='CNTNR_MRK:OUT_CNTNR_MRK,CNTNR_TYPE:OUT_CNTNR_TYPE', read_only=Q_ONLY,
         comment=S_I + 'OUT_CNTNR_SEQ (KEY-LISTVAL CGFK$TRANSHP_ITEMS_OUT_CNTNR_S = Popup LOV; WHEN-VALIDATE-ITEM 740 / 745 '
                       '/ 750; functions CHNG_CNTNR / CNCL_CNTNR_CHNG of one item - spec D4)'),
    dict(name='OUT_CNTNR_MRK', kind='OUTPUT', data_type='VARCHAR2', heading='العلامة المميزة',
         comment=S_I + 'OUT_CNTNR_MRK (non-database, Additional Output of OUT_CNTNR_SEQ)'),
    dict(name='OUT_CNTNR_TYPE', kind='OUTPUT', data_type='VARCHAR2', heading='نوعها',
         comment=S_I + 'OUT_CNTNR_TYPE (non-database, Additional Output of OUT_CNTNR_SEQ)'),
]

ITEMS_SAVE = ('SPSS7200.TRANSHP_ITEMS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
              'OUT_CNTNR_SEQ => :OUT_CNTNR_SEQ, P_PAGE_PK => :P0_PAGE_PK, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, '
              'V_USR_TYPE => :V_USR_TYPE, %s);' % USERS)

S_F = 'Source: SPSS7200.BL_STRG_FEES.'
FEES_SQL = '\n'.join([
    '-- block BL_STRG_FEES of the open permit (relation BFC_LP_FK); no ORDER BY in Forms.',
    'SELECT ROWIDTOCHAR(bsf.ROWID) AS row_id, bsf.mfst_nbr, bsf.bl_seq, FORMS_APX.HIJRI_TEXT(bsf.strg_strt_dt) AS strg_strt_dt,',
    '       FORMS_APX.HIJRI_TEXT(bsf.strg_end_dt) AS strg_end_dt, bsf.exmtn_days, bsf.exmtn_reason, bsf.strg_fees,',
    '       bsf.pymt_stat, bsf.load_stat',
    '  FROM bl_strg_fees bsf, load_permits lp',
    ' WHERE lp.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND bsf.port_cd = lp.port_cd AND bsf.permit_nbr = lp.permit_nbr AND bsf.permit_dt = lp.permit_dt'])

NO_EXEMPTION = ":P7200_STORAGE_EXEMPTION <> 'Y'"

FEE_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_F + 'ROWID (grid key)'),
    dict(name='MFST_NBR', kind='DISPLAY', data_type='NUMBER', heading='المانفيست', comment=S_F + 'MFST_NBR'),
    dict(name='BL_SEQ', kind='DISPLAY', data_type='NUMBER', heading='البوليصة', comment=S_F + 'BL_SEQ'),
    dict(name='STRG_STRT_DT', kind='DISPLAY', data_type='VARCHAR2', heading='تاريخ البداية', comment=S_F + 'STRG_STRT_DT (Hijri)'),
    dict(name='STRG_END_DT', kind='DISPLAY', data_type='VARCHAR2', heading='تاريخ النهاية', comment=S_F + 'STRG_END_DT (Hijri)'),
    dict(name='EXMTN_DAYS', kind='TEXT', data_type='NUMBER', heading='أيام اعفاء', maxlen=6, read_only=NO_EXEMPTION,
         comment=S_F + 'EXMTN_DAYS (update by STRG_EXMT only; WHEN-VALIDATE-ITEM 18-139)'),
    dict(name='EXMTN_REASON', kind='TEXT', data_type='VARCHAR2', heading='سبب الأعفاء', maxlen=100, read_only=NO_EXEMPTION,
         comment=S_F + 'EXMTN_REASON (update by STRG_EXMT only)'),
    dict(name='STRG_FEES', kind='DISPLAY', data_type='NUMBER', heading='رسوم الأرضية', comment=S_F + 'STRG_FEES (CALC_ITEMS_STRG)'),
    dict(name='PYMT_STAT', kind='SELECT', data_type='NUMBER', heading='حالة التسديد', lov='LOV_LOAD_PERMIT_STATUS',
         read_only='1 = 1', comment=S_F + 'PYMT_STAT (list item, not on a canvas; shown read only)'),
    dict(name='LOAD_STAT', kind='SELECT', data_type='NUMBER', heading='حالة التحميل', lov='LOV_LOAD_STATUS',
         read_only='1 = 1', comment=S_F + 'LOAD_STAT (list 1 / 2; set by DISCNCT_BL)'),
]

FEES_SAVE = ('SPSS7200.BL_STRG_FEES_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
             'EXMTN_DAYS => :EXMTN_DAYS, EXMTN_REASON => :EXMTN_REASON, P_PAGE_PK => :P0_PAGE_PK, '
             'P_STORAGE_EXEMPTION => :P7200_STORAGE_EXEMPTION);')

GRIDS = [
    dict(key=R_ITEMS, block='TRANSHP_ITEMS', title='أصناف المسافنة', sql=ITEMS_SQL, cols=ITEM_COLUMNS, parent=R_TAB1,
         ops='u:d', uid='720000000210', empty='لا توجد أصناف على هذا التصريح', save=ITEMS_SAVE, seq=50, rows=10,
         items='P0_PAGE_PK', src='SPSS7200.TRANSHP_ITEMS (base table TRANSHP_ITEMS, detail of LOAD_PERMITS; insert = ADD BL '
         '(ON-INSERT of every item of the BL), update OUT_CNTNR_SEQ, delete = KEY-DELREC)'),
    dict(key=R_FEES, block='BL_STRG_FEES', title='أرضيات البوالص', sql=FEES_SQL, cols=FEE_COLUMNS, parent=R_TABS,
         ops='u', uid='720000000310', empty='لا توجد أرضيات', save=FEES_SAVE, seq=20, rows=6, items='P0_PAGE_PK',
         src='SPSS7200.BL_STRG_FEES (base table BL_STRG_FEES, 6 rows, tab page 2, update of the exemption only)'),
]

FORM_INIT, FORM_DML = "'INIT'", "'DML'"
CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"
SAVE_OPEN = ":REQUEST = 'SAVE' AND :P0_PAGE_PK IS NOT NULL AND :P7200_QUERY_ONLY = 'N'"
ADD_BL = ":REQUEST = 'ADD_BL'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS7200.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of LOAD_PERMITS, URL-safe from page 720001)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P7200_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P7200_MODULE_ID, FORM_NAME => 'SPSS7200');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 25, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS7200.WHEN_NEW_FORM_INSTANCE(P_MFST_PORT_CD => :P_MFST_PORT_CD, P_MFST_TYPE => :P_MFST_TYPE, '
     'P_MFST_NBR => :P_MFST_NBR, P_MFST_DT => :P_MFST_DT, P_PAGE_PK => :P0_PAGE_PK);',
     ':P0_PAGE_PK IS NULL AND :P_MFST_NBR IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE (EXECUTE_QUERY with :PARAMETER.P_MFST_* of the caller: latest permit of the manifest)',
     None, None),
    ('BEFORE_HEADER', 28, 'FUNCTION STATE RESET',
     "IF NVL(:P7200_STATE_PAGE_PK, '-') <> NVL(:P0_PAGE_PK, '-') THEN\n"
     "    :P7200_UPDATE_HEADER := 'N'; :P7200_STORAGE_EXEMPTION := 'N'; :P7200_STATE_PAGE_PK := :P0_PAGE_PK;\nEND IF;",
     None, ':GLOBAL.CHOSEN_FUN / STRG_EXMT belong to the open permit (another permit: NONE)', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P7200_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 35, 'CHK_DSP_BANK_RCPT', 'SPSS7200.CHECK_BANK_RECEIPT(P_PAGE_PK => :P0_PAGE_PK);', RECORD,
     'LOAD_PERMITS.POST-QUERY -> PU CHK_DSP_BANK_RCPT (a paid collection order makes the permit paid - spec D9)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form LOAD_PERMITS', FORM_INIT, None, 'block LOAD_PERMITS fetch', None, R_LP),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS7200.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_SDP_PORT_NAME => :P7200_SDP_PORT_NAME, '
     'P_AGNT_ARBC_NAME => :P7200_AGNT_ARBC_NAME, P_SHIP_CD => :P7200_SHIP_CD, '
     'P_L_SHP_VSSL_ARBC_NAME => :P7200_L_SHP_VSSL_ARBC_NAME, P_VM_ARRVL_DT => :P7200_VM_ARRVL_DT, '
     'P_VM_DPTR_DT => :P7200_VM_DPTR_DT, P_CRTY_ARBC_NAME => :P7200_CRTY_ARBC_NAME, P_PORT_ENG_NAME => :P7200_PORT_ENG_NAME, '
     'P_LP_TOT_BLS => :P7200_LP_TOT_BLS, P_LP_TOT_CNTNRS => :P7200_LP_TOT_CNTNRS, P_LP_TOT_CARS => :P7200_LP_TOT_CARS, '
     'P_LP_STRG_FEES => :P7200_LP_STRG_FEES, P_DOC_INS_NBR => :P7200_DOC_INS_NBR, P_DOC_INS_DT => :P7200_DOC_INS_DT, '
     'P_MANIFEST_ROW_ID => :P7200_MANIFEST_ROW_ID);',
     ':P7200_ROW_ID IS NOT NULL', 'LOAD_PERMITS.POST-QUERY (names, totals DSP_TOT_CNTNRS_VHCLS, documentary bond)', None, None),
    ('BEFORE_HEADER', 55, 'TRNSHP_STRG_WVRS POST-QUERY',
     'SPSS7200.WAIVERS_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_LP_COLL_ORD => :P7200_LP_COLL_ORD, '
     'P_LP_CO_DT => :P7200_LP_CO_DT, P_LP_RCPT_NBR => :P7200_LP_RCPT_NBR, P_LP_RCPT_DT => :P7200_LP_RCPT_DT, '
     'P_LP_BNK_BRNCH => :P7200_LP_BNK_BRNCH, P_LP_BNK_BRNCH_NM => :P7200_LP_BNK_BRNCH_NM, P_WVR_NBR => :P7200_WVR_NBR, '
     'P_WVR_DT => :P7200_WVR_DT, P_WVR_STA_CD => :P7200_WVR_STA_CD);',
     ':P7200_ROW_ID IS NOT NULL', 'TRNSHP_STRG_WVRS.POST-QUERY (collection order, receipt, bank branch, waiver)', None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS7200.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, '
     'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_MFST_PORT_CD => :P_MFST_PORT_CD, APP_P_MFST_TYPE => :P_MFST_TYPE, '
     'APP_P_MFST_NBR => :P_MFST_NBR, APP_P_MFST_DT => :P_MFST_DT, P_PORT_CD => :P7200_PORT_CD, '
     'P_SDP_PORT_NAME => :P7200_SDP_PORT_NAME, P_SHPG_AGNT_NBR => :P7200_SHPG_AGNT_NBR, '
     'P_AGNT_ARBC_NAME => :P7200_AGNT_ARBC_NAME, P_MFST_TYPE => :P7200_MFST_TYPE, P_MFST_NBR => :P7200_MFST_NBR, '
     'P_MFST_DT => :P7200_MFST_DT, P_SHIP_CD => :P7200_SHIP_CD, P_L_SHP_VSSL_ARBC_NAME => :P7200_L_SHP_VSSL_ARBC_NAME, '
     'P_VM_ARRVL_DT => :P7200_VM_ARRVL_DT, P_VM_DPTR_DT => :P7200_VM_DPTR_DT, P_PERMIT_DT => :P7200_PERMIT_DT);',
     ':P7200_ROW_ID IS NULL',
     'LOAD_PERMITS.WHEN-CREATE-RECORD (port / agent of the user, the manifest of the caller, PERMIT_DT today)', None, None),
    ('BEFORE_HEADER', 70, 'RECORD STATE',
     'SPSS7200.RECORD_STATE(P_PAGE_PK => :P0_PAGE_PK, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, V_USR_TYPE => :V_USR_TYPE, '
     'P_UPDATE_HEADER => :P7200_UPDATE_HEADER, P_QUERY_ONLY => :P7200_QUERY_ONLY, P_HEADER_LOCKED => :P7200_HEADER_LOCKED);',
     None, 'LOAD_PERMITS.WHEN-NEW-RECORD-INSTANCE (MAKE_BLOCK_QUERY_ONLY rules, header locked when items exist)', None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS',
     ':P7200_ADJ_FUNS := SPSS7200.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => NULL, P_FEE_ROW_ID => NULL, '
     'P_IN_MFST_NBR => :P7200_IN_MFST_NBR, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR);',
     None, 'PU ADJ_FUNS (allow-list of the side menu; the current item / fee row is tested by CHECK_FUNCTION)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P7200_MODULE_ID, P_HERO_TITLE => :P7200_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS7200.EXEC_FUNS(FUNCTION_CODE => :P7200_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P7200_ITEM_ROW_ID, '
     'P_FEE_ROW_ID => :P7200_FEE_ROW_ID, P_IN_MFST_TYPE => :P7200_IN_MFST_TYPE, P_IN_MFST_NBR => :P7200_IN_MFST_NBR, '
     'P_IN_MFST_DT => :P7200_IN_MFST_DT, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, '
     'P_STORAGE_EXEMPTION => :P7200_STORAGE_EXEMPTION, P_UPDATE_HEADER => :P7200_UPDATE_HEADER, %s, '
     'P_MESSAGE => :P7200_FUNCTION_MESSAGE);' % USERS,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P7200_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 6, 'TRANSHP_ITEMS ON-INSERT',
     'SPSS7200.TRANSHP_ITEMS_ON_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_IN_MFST_TYPE => :P7200_IN_MFST_TYPE, '
     'P_IN_MFST_NBR => :P7200_IN_MFST_NBR, P_IN_MFST_DT => :P7200_IN_MFST_DT, P_IN_BL_SEQ => :P7200_IN_BL_SEQ, '
     'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, V_USR_TYPE => :V_USR_TYPE, %s, P_MESSAGE => :P7200_FUNCTION_MESSAGE);' % USERS,
     ADD_BL, 'TRANSHP_ITEMS.ON-INSERT (every free item of the BL; 18-149 item choice not converted - spec D3)',
     '&P7200_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 10, 'PRE-INSERT',
     'SPSS7200.PRE_INSERT(P_PORT_CD => :P7200_PORT_CD, P_SHPG_AGNT_NBR => :P7200_SHPG_AGNT_NBR, '
     'P_PERMIT_DT => :P7200_PERMIT_DT, P_PERMIT_NBR => :P7200_PERMIT_NBR, P_PORT_TYPE_CD => :P7200_PORT_TYPE_CD, '
     'P_PYMT_STA_CD => :P7200_PYMT_STA_CD, %s);' % USERS,
     CREATE, 'LOAD_PERMITS.PRE-INSERT (open / unpaid permits of the agent, number in the fiscal year, ACTIVITY 14-1)',
     None, None),
    ('AFTER_SUBMIT', 20, 'PRE-UPDATE',
     'SPSS7200.PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, V_USR_TYPE => :V_USR_TYPE, '
     'P_UPDATE_HEADER => :P7200_UPDATE_HEADER, %s);' % USERS,
     SAVE_OPEN, 'LOAD_PERMITS.PRE-UPDATE (EDI, ACTIVITY 14-2 / 14-14 of UPDT_PERMIT_HDR)', None, None),
    ('AFTER_SUBMIT', 30, 'PRE-DELETE',
     'SPSS7200.PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, V_USR_TYPE => :V_USR_TYPE, '
     '%s);' % USERS, DELETE_, 'LOAD_PERMITS.PRE-DELETE (EDI, ACTIVITY 14-3)', None, None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML, '%s OR (%s) OR %s' % (CREATE, SAVE_OPEN, DELETE_),
     'block LOAD_PERMITS DML (TOOLBAR.SAVE COMMIT, KEY-DELREC)', SAVED, R_LP),
    ('AFTER_SUBMIT', 45, 'POST-DML', 'SPSS7200.POST_DML;', '%s OR (%s) OR %s' % (CREATE, SAVE_OPEN, DELETE_),
     'LOAD_PERMITS.POST-INSERT / POST-UPDATE / POST-DELETE (SEA_SHPMT.DISABLE_MAFAME)', None, None),
    ('AFTER_SUBMIT', 50, 'P0_PAGE_PK',
     ':P0_PAGE_PK := SPSS7200.PERMIT_ROW_ID(P_PORT_CD => :P7200_PORT_CD, P_PERMIT_NBR => :P7200_PERMIT_NBR, '
     'P_PERMIT_DT => :P7200_PERMIT_DT);',
     CREATE, 'f345 key of the inserted permit (the record stays current after COMMIT_FORM)', None, None),
    ('AFTER_SUBMIT', 55, 'P0_PAGE_PK CLEAR', ':P0_PAGE_PK := NULL;', DELETE_, 'KEY-DELREC: no record after the delete',
     None, None),
    ('AFTER_SUBMIT', 60, 'TRANSHP_ITEMS - Save Interactive Grid Data', 'IG:' + R_ITEMS, RECORD + ' AND ' + SAVE_,
     'block TRANSHP_ITEMS DML (KEY-DELREC of an item, OUT_CNTNR_SEQ)', SAVED, None),
    ('AFTER_SUBMIT', 70, 'BL_STRG_FEES - Save Interactive Grid Data', 'IG:' + R_FEES, RECORD + ' AND ' + SAVE_,
     'block BL_STRG_FEES DML (EXMTN_DAYS / EXMTN_REASON after STRG_EXMT; POST-UPDATE CALC_ITEMS_STRG)', SAVED, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P7200_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

WRITE = "%s OR (%s)" % (CREATE, SAVE_OPEN)

VALIDATIONS = [   # name, item, code, condition, source
    required('PORT_CD', 'رمز الجمـــرك', WRITE, 'LOAD_PERMITS.PORT_CD (Required)'),
    required('SHPG_AGNT_NBR', 'وكيل الشــحن', WRITE, 'LOAD_PERMITS.SHPG_AGNT_NBR (Required)'),
    required('MFST_NBR', 'مانفيست صادر', WRITE, 'LOAD_PERMITS.MFST_NBR (Required)'),
    required('MFST_DT', 'تاريخه', WRITE, 'LOAD_PERMITS.MFST_DT (Required)'),
    required('CTRY_CD', 'بلـد التفريـــغ', WRITE, 'LOAD_PERMITS.CTRY_CD (Required)'),
    required('FRGN_PORT_CD', 'ميناء التفريــغ', WRITE, 'LOAD_PERMITS.FRGN_PORT_CD (Required)'),
    ('PORT_CD VALIDATION', 'PORT_CD', 'RETURN SPSS7200.PORT_CD_VALIDATION(P_PORT_CD => :P7200_PORT_CD);', WRITE,
     'LOAD_PERMITS.PORT_CD.WHEN-VALIDATE-ITEM (18-200)'),
    ('SHPG_AGNT_NBR VALIDATION', 'SHPG_AGNT_NBR',
     'RETURN SPSS7200.SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P7200_SHPG_AGNT_NBR);', WRITE,
     'LOAD_PERMITS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (CHK_AGNT_IS_ACTV)'),
    ('MFST_NBR VALIDATION', 'MFST_NBR',
     'RETURN SPSS7200.MFST_NBR_VALIDATION(P_PORT_CD => :P7200_PORT_CD, P_MFST_TYPE => :P7200_MFST_TYPE, '
     'P_MFST_NBR => :P7200_MFST_NBR, P_MFST_DT => :P7200_MFST_DT);', WRITE,
     'LOAD_PERMITS.MFST_TYPE / MFST_NBR.WHEN-VALIDATE-ITEM (2 / 5, 18-570)'),
    ('CTRY_CD VALIDATION', 'CTRY_CD', 'RETURN SPSS7200.CTRY_CD_VALIDATION(P_CTRY_CD => :P7200_CTRY_CD);', WRITE,
     'LOAD_PERMITS.CTRY_CD.WHEN-VALIDATE-ITEM (18-720)'),
    ('FRGN_PORT_CD VALIDATION', 'FRGN_PORT_CD',
     'RETURN SPSS7200.FRGN_PORT_CD_VALIDATION(P_CTRY_CD => :P7200_CTRY_CD, P_FRGN_PORT_CD => :P7200_FRGN_PORT_CD);', WRITE,
     'LOAD_PERMITS.FRGN_PORT_CD.WHEN-VALIDATE-ITEM (18-725)'),
    required('IN_MFST_NBR', 'مانفيست وارد', ADD_BL, 'TRANSHP_ITEMS.MFST_NBR (the BL to add)'),
    required('IN_BL_SEQ', 'مسلسل بوليصة', ADD_BL, 'TRANSHP_ITEMS.BL_SEQ (the BL to add)'),
    ('IN_MFST_NBR VALIDATION', 'IN_MFST_NBR',
     'RETURN SPSS7200.IN_MFST_NBR_VALIDATION(P_PORT_CD => :P7200_PORT_CD, P_IN_MFST_TYPE => :P7200_IN_MFST_TYPE, '
     'P_IN_MFST_NBR => :P7200_IN_MFST_NBR, P_IN_MFST_DT => :P7200_IN_MFST_DT);', ADD_BL,
     'TRANSHP_ITEMS.MFST_TYPE / MFST_NBR.WHEN-VALIDATE-ITEM (1 / 4, 18-570)'),
    ('IN_BL_SEQ VALIDATION', 'IN_BL_SEQ',
     'RETURN SPSS7200.IN_BL_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_IN_MFST_TYPE => :P7200_IN_MFST_TYPE, '
     'P_IN_MFST_NBR => :P7200_IN_MFST_NBR, P_IN_MFST_DT => :P7200_IN_MFST_DT, P_IN_BL_SEQ => :P7200_IN_BL_SEQ);', ADD_BL,
     'TRANSHP_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM'),
]

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every permit while the search text is empty (search page rule).',
    '-- LOV form LOV_SEA_LOAD_PERMITS of PERMIT_NBR.KEY-LISTVAL. No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(lp.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               lp.permit_nbr, FORMS_APX.HIJRI_TEXT(lp.permit_dt) AS permit_dt, lp.mfst_nbr,',
    '               FORMS_APX.HIJRI_TEXT(lp.mfst_dt) AS mfst_dt, lp.shpg_agnt_nbr, shag.agnt_arbc_name,',
    "               CASE lp.pymt_sta_cd WHEN 0 THEN 'مبدئي' WHEN 1 THEN 'معروض على الجمرك' WHEN 2 THEN 'تمت مراجعته و اعتماده'",
    "                    WHEN 3 THEN 'معتمد و مسدد بتعهد' WHEN 4 THEN 'معتمد و مسدد' WHEN 5 THEN 'غير مسدد' END AS pymt_sta",
    '          FROM load_permits lp, shpg_agnts shag',
    '         WHERE lp.port_cd = NVL(:P720001_P_PORT_CD, lp.port_cd)',
    '           AND (:P720001_P_SHPG_AGNT_NBR IS NULL OR lp.shpg_agnt_nbr = :P720001_P_SHPG_AGNT_NBR)',
    '           AND shag.shpg_agnt_nbr (+) = lp.shpg_agnt_nbr) x',
    " WHERE (:P720001_SEARCH IS NULL OR INSTR(UPPER(x.permit_nbr || '|' || x.permit_dt || '|' || x.mfst_nbr || '|' ||",
    "                   x.mfst_dt || '|' || x.shpg_agnt_nbr || '|' || x.agnt_arbc_name || '|' || x.pymt_sta),",
    "                   UPPER(TRIM(:P720001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('PERMIT_NBR', 'رقم التصريح', 'NUMBER', 'link'),
    ('PERMIT_DT', 'تاريخ التصريح', 'VARCHAR2', 'text'), ('MFST_NBR', 'مانفيست صادر', 'NUMBER', 'text'),
    ('MFST_DT', 'تاريخه', 'VARCHAR2', 'text'), ('SHPG_AGNT_NBR', 'وكيل الشحن', 'NUMBER', 'text'),
    ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2', 'text'), ('PYMT_STA', 'حالته', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_SHPG_AGNT_NBR']

SEARCH_PARAMETERS = ('-- PERMIT_NBR.KEY-LISTVAL: the port of the user (99 = every port), the agent user sees his permits\n'
                     ':P720001_P_PORT_CD := CASE WHEN NVL(:P_CURR_PORT_CD, 99) <> 99 THEN :P_CURR_PORT_CD END;\n'
                     ':P720001_P_SHPG_AGNT_NBR := CASE WHEN :V_USR_TYPE = 3 THEN :P_SHPG_AGNT_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = ['DISAPRV_LP', 'TRNFR_TO_RVIW', 'WVR_PYMT', 'CHNG_CNTNR', 'CNCL_CNTNR_CHNG', 'RCPT_PYMT', 'DISP_LP_BLS',
             'DSP_LP_BLS', 'DSP_LP_BLS_INSTS', 'STRG_EXMT', 'PRINT_LP', 'PRINT_LP_DETAILS', 'APPRV_LP', 'DISCNCT_BL',
             'PRINT_STRG', 'BACK_FOR_CRRCT', 'LOAD_ALL_BLS', 'DISCNCT_ALL_BLS', 'ACPTD_LP_DEL_BL', 'UPDT_PERMIT_HDR']

FUN_ARGS = ('P_PAGE_PK => :P0_PAGE_PK, P_ITEM_ROW_ID => :P7200_ITEM_ROW_ID, P_FEE_ROW_ID => :P7200_FEE_ROW_ID, '
            'P_IN_MFST_NBR => :P7200_IN_MFST_NBR, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR')

CONFIRM_JS = ("if ($v('P7200_CONFIRM_TEXT')) { apex.message.confirm($v('P7200_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("var t = $v('P7200_CALL_TARGET'), u = $v('P7200_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (u) { apex.navigation.redirect(u); }")

SELECTED_ROW_ID = "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'ROW_ID') : ''"

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7200_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS7200.PORT_CD_VALIDATION(P_PORT_CD => :P7200_PORT_CD)', I('PORT_CD'))],
     'LOAD_PERMITS.PORT_CD.WHEN-VALIDATE-ITEM (18-200; the name is the Additional Output)'),
    ('SHPG_AGNT_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7200_SHPG_AGNT_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS7200.SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P7200_SHPG_AGNT_NBR)', I('SHPG_AGNT_NBR'))],
     'LOAD_PERMITS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (CHK_AGNT_IS_ACTV)'),
    ('MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7200_MFST_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS7200.MFST_NBR_VALIDATION(P_PORT_CD => :P7200_PORT_CD, P_MFST_TYPE => :P7200_MFST_TYPE, '
          'P_MFST_NBR => :P7200_MFST_NBR, P_MFST_DT => :P7200_MFST_DT)', I('PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT')),
      fos('SPSS7200.MFST_NBR_WHEN_VALIDATE_ITEM(P_PORT_CD => :P7200_PORT_CD, P_MFST_TYPE => :P7200_MFST_TYPE, '
          'P_MFST_NBR => :P7200_MFST_NBR, P_MFST_DT => :P7200_MFST_DT, P_SHIP_CD => :P7200_SHIP_CD);',
          I('PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT'), I('SHIP_CD'))],
     'LOAD_PERMITS.MFST_NBR.WHEN-VALIDATE-ITEM (18-570; ship number; names = Additional Outputs)'),
    ('CTRY_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7200_CTRY_CD'), ('NOT_NULL', None), False,
     [chk('SPSS7200.CTRY_CD_VALIDATION(P_CTRY_CD => :P7200_CTRY_CD)', I('CTRY_CD'))],
     'LOAD_PERMITS.CTRY_CD.WHEN-VALIDATE-ITEM (18-720)'),
    ('FRGN_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7200_FRGN_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS7200.FRGN_PORT_CD_VALIDATION(P_CTRY_CD => :P7200_CTRY_CD, P_FRGN_PORT_CD => :P7200_FRGN_PORT_CD)',
          I('CTRY_CD', 'FRGN_PORT_CD'))],
     'LOAD_PERMITS.FRGN_PORT_CD.WHEN-VALIDATE-ITEM (18-725)'),
    ('IN_MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7200_IN_MFST_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS7200.IN_MFST_NBR_VALIDATION(P_PORT_CD => :P7200_PORT_CD, P_IN_MFST_TYPE => :P7200_IN_MFST_TYPE, '
          'P_IN_MFST_NBR => :P7200_IN_MFST_NBR, P_IN_MFST_DT => :P7200_IN_MFST_DT)',
          I('PORT_CD', 'IN_MFST_TYPE', 'IN_MFST_NBR', 'IN_MFST_DT'))],
     'TRANSHP_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM (18-570)'),
    ('IN_BL_SEQ WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7200_IN_BL_SEQ'), ('NOT_NULL', None), False,
     [chk('SPSS7200.IN_BL_SEQ_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_IN_MFST_TYPE => :P7200_IN_MFST_TYPE, '
          'P_IN_MFST_NBR => :P7200_IN_MFST_NBR, P_IN_MFST_DT => :P7200_IN_MFST_DT, P_IN_BL_SEQ => :P7200_IN_BL_SEQ)',
          I('IN_MFST_TYPE', 'IN_MFST_NBR', 'IN_MFST_DT', 'IN_BL_SEQ'))],
     'TRANSHP_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM (18-143 / 151 / 152 / 153 / 154 / 413 / 735)'),
    ('TRANSHP_ITEMS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_ITEMS), None,
     False, [dict(action='SET_VALUE', item='P7200_ITEM_ROW_ID', js=SELECTED_ROW_ID)],
     'TRANSHP_ITEMS current record (CHNG_CNTNR / CNCL_CNTNR_CHNG / ACPTD_LP_DEL_BL)'),
    ('BL_STRG_FEES SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_FEES), None,
     False, [dict(action='SET_VALUE', item='P7200_FEE_ROW_ID', js=SELECTED_ROW_ID)],
     'BL_STRG_FEES current record (DISCNCT_BL: CURR_BLOCK = BL_STRG_FEES)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P7200_FUNCTION_CODE := '%s';\nSPSS7200.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, "
          "P_CONFIRM_TEXT => :P7200_CONFIRM_TEXT);" % (code, code, FUN_ARGS),
          I('ITEM_ROW_ID', 'FEE_ROW_ID', 'IN_MFST_NBR'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules + the Forms alert of PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS7200.CALL_FUNCTION(FUNCTION_CODE => :P7200_FUNCTION_CODE, %s, '
          'P_CALL_URL => :P7200_CALL_URL, P_CALL_TARGET => :P7200_CALL_TARGET);' % FUN_ARGS,
          I('FUNCTION_CODE', 'ITEM_ROW_ID', 'FEE_ROW_ID', 'IN_MFST_NBR'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of the chosen function (submit)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

def static_lovs():
    """static shared LOVs (Forms list items), as gen_apex_spss3120.py"""
    out = []
    for name, values, s in STATIC_LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name)),
                                            ('p_lov_query', "'.'||%s||'.'" % ref(key)), ('p_location', q('STATIC'))],
                  'Source: %s %s / spec 6' % (FORM, s))]
        for i, (d, r) in enumerate(values, 1):
            dk = '%d:lovd:%s:%s' % (SHARED_BASE, name, r)
            nid(dk, 6)
            b.append(call('create_static_lov_data', [('p_id', ref(dk)), ('p_lov_disp_sequence', str(i)),
                                                     ('p_lov_disp_value', q(d)), ('p_lov_return_value', q(r))]))
        out.append(block('application/shared_components/user_interface/lovs/' + name.lower(), '\n'.join(b)))
    return out

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS7200/f345_spss7200.sql
-- Generated by: Claude Code (scripts/gen_apex_spss7200.py, step 04) from
--               analysis/SPSS7200/SPSS7200_apex_page_spec.md, %s, form SPSS7200 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: editable native Form region on
--               LOAD_PERMITS (key ROWID) + Tabs Container CG_M_TAB_1 (Forms tab canvas) with the add-BL items and the
--               editable Interactive Grid TRANSHP_ITEMS, the editable grid BL_STRG_FEES and the Static region
--               TRNSHP_STRG_WVRS; side-menu functions (custom events, EXECUTE_FUNCTION); one-line calls into package
--               SPSS7200 (version 001), FORMS_APX and LOV_APX (031, unchanged).
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 7200 (main), 720001 (search = LOV_SEA_LOAD_PERMITS).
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
''' % (DATE, TITLE, ', '.join([l[0] for l in LOVS] + [l[0] for l in STATIC_LOVS]), ', '.join(REUSED_LOVS))

def items(P_, rows, seq, form_region):
    for region, name, col, kind, label, dt, newline, span, x in rows:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        P_.append(page_item(PG, R_LP if form_region else region, seq, it, form_region=form_region))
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

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS7200.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1 + tab canvas CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS7200.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-truck" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">المسافنة</div><div class="cg-hero-t">&P7200_HERO_TITLE.</div>'
            '<div class="cg-hero-d">تصاريح تحميل أصناف المسافنة على مانفيست الصادر وأرضياتها</div></div></div></div>')
    nid('7200:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7200:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('LOAD_PERMITS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS7200.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region(R_LP, 'تصريح التحميل', 'LOAD_PERMITS', 10, 'LOAD_PERMITS', 'i:u:d',
                  'SPSS7200.LOAD_PERMITS (master, single record, base table LOAD_PERMITS, insert / update / delete; key '
                  'mode ROWID) / spec 3'))
    A(tabs_region(PG, R_TABS, 'التفاصيل', 'CG_M_TAB_1', 20, None,
                  'SPSS7200 tab canvas CG$M_TAB_1 (3 tab pages) -> Tabs Container (Static ID without $) / spec 2', RECORD))
    A(static_region(R_TAB1, 'أصناف المسافنة', 'CG_M_TAB_1_PAGE_1', 10, R_TABS,
                    'SPSS7200 tab page CG$M_TAB_1_PAGE_1 (block TRANSHP_ITEMS: the BL to add + the items) / spec 3'))
    A(button(PG, '7200:btn:ADD_BL', R_TAB1, 40, 'ADD_BL', 'إضافة البوليصة', 'fa-plus', 'cg-b-create', 'SUBMIT',
             'SPSS7200 TRANSHP_ITEMS.ON-INSERT (a new record with MFST_NBR / BL_SEQ adds the items of the BL) / spec 3',
             condition="%s AND :P7200_QUERY_ONLY = 'N'" % RECORD))
    grid_region(P_, GRIDS[0])
    grid_region(P_, GRIDS[1])
    A(static_region(R_WVR, 'الحالة والتعهد', 'TRNSHP_STRG_WVRS', 30, R_TABS,
                    'SPSS7200 tab page CG$M_TAB_1_PAGE_3 (block TRNSHP_STRG_WVRS, display; the waiver is inserted by '
                    'WVR_PYMT) / spec 3', condition=TABS_SHOWN))
    UNCERTAIN.add('Tabs Container CG_M_TAB_1 (REGION_TABS, t-TabsRegion-mod--simple) with the tab children in the slot '
                  'SUB_REGIONS (tabs_container.fix), a grid as a direct tab (BL_STRG_FEES) and a grid inside a static tab')
    nid('7200:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('7200:branch:STAY')), ('p_branch_name', q('SPSS7200 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:7200:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the permit after COMMIT / a function (P0_PAGE_PK kept) / spec 12'))]))
    seq = items(P_, PERMIT_ITEMS, 0, True)
    seq = items(P_, ADD_BL_ITEMS, seq, False)
    seq = items(P_, WAIVER_ITEMS, seq, False)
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
    saves = {g['key']: g['save'] for g in GRIDS}
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '7200:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS7200 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq_, point, name, None, cond_, 'SPSS7200 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        elif code.startswith('IG:'):
            A(process(key, seq_, point, name, None, cond_, 'SPSS7200 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(saves[code[3:]])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS7200 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_07200', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS7200 PERMIT_NBR.KEY-LISTVAL -> LOV form LOV_SEA_LOAD_PERMITS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة تصاريح التحميل')),
        ('p_region_name', q('LOAD_PERMITS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_SEA_LOAD_PERMITS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='LOAD_PERMITS_SEARCH', title='تصاريح التحميل', seq=20, uid='720001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P720001_SEARCH'] + ['P720001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_SEA_LOAD_PERMITS.LOAD_PERMITS (permits of the port of the user / of the agent user); one search text '
                 'over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:7200:&SESSION.::&DEBUG.:7200:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P720001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_SEA_LOAD_PERMITS query criteria (permit, manifest, agent ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P720001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_SEA_LOAD_PERMITS :PARAMETER.%s (process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS7200 PERMIT_NBR.KEY-LISTVAL (port / agent of the user; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_SEA_LOAD_PERMITS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS7200 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_SEA_LOAD_PERMITS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P720001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_SEA_LOAD_PERMITS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P720001_SEARCH'))], refresh],
             'LOV_SEA_LOAD_PERMITS new search criteria / spec 3')]:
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
    out.extend(static_lovs())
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
    os.makedirs(os.path.join(ROOT, 'work', FORM, 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', FORM, 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
