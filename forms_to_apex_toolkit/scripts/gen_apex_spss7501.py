# -*- coding: utf-8 -*-
"""
gen_apex_spss7501.py - step 04: APEX 21.2 component export of SPSS7501 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS7501 (inspection of containers by X-ray / manual inspection, فحص الحاويات): the container is found by its mark
(SEARCH_BLK.SEARCH_CNTNR, KEY-NEXT-ITEM) or taken automatically from the X-ray work station (work mode 1, timer
CHECK_NEW_CNTNR); the page shows the container VC (query only), the tab canvas CG$M_TAB_1 (import items + delivery
orders / export items / transit), the declaration items, the inspection history VC_INSPCTS and the new inspection record
of the operation mode (modules 5533 ... 8918 by SC_PORT_SETTING P_OPRTN_MODE / P_WORK_MODE / P_DCLTN_MODE) and 14
side-menu functions (PU EXEC_FUNS). Layout: page 7501 = hero + search region + query-only Form region VC + a real Tabs
Container CG_M_TAB_1 (Forms tab canvas, CLAUDE.md 3g / 3e) + read-only grids + Static region of the new inspection. No
search page (the container mark is the search, as Forms).
Cloned from scripts/gen_apex_spss7200.py (shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS7501/SPSS7501_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS7501/f345_spss7501.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS7501/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss7501.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS7501'
PG = 7501
PI = 'P7501_'
SHARED_BASE = 87501                # SPSS forms: 8 + form number
TITLE = 'فحص الحاويات'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('LOV_CNTNR_DATA_CMPLT', lov_apx.call('LOV_CNTNR_DATA_CMPLT', P_FROM_DATE_ITEM='P7501_INSPCT_FROM_DATE',
                                          P_TO_DATE_ITEM='P7501_INSPCT_TO_DATE', P_WS_ITEM='P_GLOBAL_V_WS_ID'),
     [('D', 'رقم الحاوية', 'VARCHAR2'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('DCLTN_ISN', 'رقم البيان', 'NUMBER'), ('DCLTN_DT', 'تاريخ البيان', 'VARCHAR2'),
      ('LAST_INSPCT_DT', 'تاريخ آخر فحص', 'VARCHAR2'), ('BL_NBR', 'رقم البوليصة', 'VARCHAR2')],
     'function DSP_CNTNR_DATA_CMPLT -> PU DISP_COMPLETE_CNTNRS_SCREEN -> LOV form LOV_CNTNR_DATA_CMPLT (spec D14)'),
    ('LOV_CNTNR_TRNST_DATA', lov_apx.call('LOV_CNTNR_TRNST_DATA', P_PORT_ITEM='P7501_P_PORT_CD',
                                          P_FROM_DATE_ITEM='P7501_INSPCT_FROM_DATE', P_TO_DATE_ITEM='P7501_INSPCT_TO_DATE'),
     [('D', 'رقم الحاوية', 'VARCHAR2'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('LAST_INSPCT_DT', 'تاريخ آخر فحص', 'VARCHAR2')],
     'function DSP_CNTNR_DATA_CMPLT_TRNST -> PU DISP_CMPLT_CNTNRS_TRNST -> LOV form LOV_CNTNR_TRNST_DATA (R = '
     ':GLOBAL.CNTNR_MRK, :GLOBAL.EXCEPTION_RESULT_4 := 1)'),
    ('LOV_CNTNR_BZMS_DATA', lov_apx.call('LOV_CNTNR_BZMS_DATA', P_FROM_DATE_ITEM='P7501_INSPCT_FROM_DATE',
                                         P_TO_DATE_ITEM='P7501_INSPCT_TO_DATE'),
     [('D', 'رقم الحاوية', 'VARCHAR2'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('DCLTN_ISN', 'مذكرة الادخال', 'VARCHAR2'), ('LAST_INSPCT_DT', 'تاريخ آخر فحص', 'VARCHAR2'),
      ('BL_NBR', 'رقم البوليصة', 'VARCHAR2'), ('CSTMS_WS_ID', 'رقم الجهاز', 'VARCHAR2')],
     'function DSP_CNTNR_DATA_CMPLT_BZMS -> PU DISP_CMPLT_CNTNRS_BZMS -> LOV form LOV_CNTNR_BZMS_DATA (R = '
     ':GLOBAL.CNTNR_MRK, :GLOBAL.EXCEPTION_RESULT_4 := 1; Forms 77, pkg 013)'),
    ('LOV_PENDING_RESULTS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='INSPCT_RESULTS', P_VALUES_ITEM='P750104_RESULT_LIST'),
     None,
     'LOV form LOV_PENDING_RSLTS CTR_BLK.RESULT_CD (WHEN-NEW-FORM-INSTANCE populate_list_with_query INSPCT_RESULTS '
     'IN (...) of the operation mode; dialog 750104)'),
]

STATIC_LOVS = [    # Forms list items; values from the XML
    ('LOV_CONTAINER_STORAGE_LOCATIONS', [('الساحة الجمركية للترسيم', '0'), ('منطقة الإيداع-كلى', '1'),
                                         ('منطقة الإيداع-جزئي', '2'), ('ساحة المسافنة-كلي', '3'), ('ساحة الترانزيت', '4'),
                                         ('ساحة المسافنة-جزئي', '5')], 'VC.STRG_LOC_CD (list item)'),
    ('LOV_INSPECTION_ACTIONS', [('ادخال الحاوية', '0'), ('فحص بالأشعة', '1'), ('معاينة يدوية', '2'),
                                ('تأكيد نتيجة الفحص بالأشعة', '3'), ('تأكيد المعاينة اليدوية', '4'),
                                ('إختيار الحاوية للفحص بالأشعة', '5'), ('فحص من باب الحاوية', '6'),
                                ('معاينة وسائل حية', '7'), ('تاكيد تحرى وضبط', '8')], 'VC_INSPCTS.INSPCT_ACTN_CD (list item)'),
    ('LOV_INSPECTION_RESULTS', [('دخلت الحاوية للفحص', '0'), ('سليمة-يمكن فسحها', '1'), ('اشتباه-فحص يدوي', '2'),
                                ('سليمة-سحب عينات', '3'), ('لم يتم الفحص-تعاد للأشعة', '4'), ('حجز الحاوية ومنع فسحها', '5'),
                                ('مطابقة', '6'), ('أشعة و فحص من الباب', '7'), ('أشعة و فحص يدوي', '8'),
                                ('تحال للفحص بالأشعة', '9'), ('استثناء من الفحص بالأشعة', '10'),
                                ('ألغاء فحص-أسباب فنية', '11'), ('غير جاهزة للفحص', '12'),
                                ('لا يمكن فحصها بالوسائل الحية', '13')], 'VC_INSPCTS.INSPCT_RESULT_CD (list item)'),
    ('LOV_REINSPECTION_REASONS', [('عدم وضوح الصورة', '1'), ('بيانات غير مكتملة', '2'), ('سرعة السائق زائدة', '3'),
                                  ('تعاد للفحص باجهزة ثابتة', '4')], 'VC_INSPCTS.REINSPCT_RSNS (list item)'),
    ('LOV_OCR_USED_FLAG', [('تعديل', '1'), ('بدون تعديل', '2')],
     'ocr_SPSS01 OCR_CNTNR_IMAGES.USED_FLAG (check box: checked 1, unchecked 2; dialog 750105)'),
]

REUSED_LOVS = []

MESSAGES = []      # VSSL_CNTNR_INSPCTS is inserted by SPSS7501.VC_INSPCTS_INSERT; no ON-ERROR constraint text in the XML

# ----------------------------------------------------------------------------- page 7501
R_SEARCH, R_VC, R_TABS = '7501:plug:SEARCH_BLK', '7501:plug:VC', '7501:plug:CG_M_TAB_1'
R_TAB1, R_TAB2, R_TAB3 = '7501:plug:CG_M_TAB_1_PAGE_1', '7501:plug:CG_M_TAB_1_PAGE_2', '7501:plug:CG_M_TAB_1_PAGE_3'
R_NEW, R_MSG, R_RDS = '7501:plug:VC_INSPCTS_NEW', '7501:plug:PAGE_MESSAGE', '7501:plug:VC_DETAILS'
R_LISTS = '7501:plug:CNTNR_LISTS'

HIJRI = '&HIJRI_DATE_FORMAT.'      # one application-wide format (CLAUDE.md 3m, process DATE FORMATS)
LOCK_ATTRIBUTES = 'readonly tabindex="-1" style="pointer-events:none"'   # CLAUDE.md 3a / 3l
LOCKED_ITEMS = ['INSPCT_ACTN_SEQ', 'INSPCT_ACTN_DATE', 'INSPCT_ACTN_TIME', 'INSPCT_ACTN_CD', 'MEAN_INSPCT_STA_CD',
                'INSPCT_USER_ID',                                   # VC_INSPCTS: CGSO$*_DO / not insertable
                'CNTNR_COUNT', 'CLEARED_CNTNRS',                    # SEARCH_BLK: Insert / Update / Query Allowed = false
                'MEAN_SHPMT_TYPE_CD', 'L_CNTT_CNTNR_TYPE', 'ACTL_QTY', 'ACTL_WGT',   # VC: Enabled = false or not updatable
                'EXPORT_IMPR_NAME',                                 # CNTRL_BLK: Insert / Update Allowed = false
                'TRNST_NBR', 'TRNST_DT', 'TRNST_STATUS', 'GOODS_DES']   # CNTRL_BLK2: not insertable / updatable
UPPER_ITEMS = ['SEARCH_CNTNR']     # CIC_OLB CGSO$CHAR_EN_CAP: Case Restriction Upper (CLAUDE.md 3l)
AUTO = ':P7501_P_WORK_MODE = 1'
IMPORT_ = 'NVL(:P7501_P_DCLTN_MODE, 1) <> 2'
EXPORT_ = ':P7501_P_DCLTN_MODE = 2'
ALLOWED = ":P7501_INSPECTION_ALLOWED = 'Y'"
NO_RESULT = ":P7501_RESULT_ENTERABLE <> 'Y'"

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
SEARCH_ITEMS = [
    (R_SEARCH, 'SEARCH_CNTNR', None, 'NATIVE_TEXT_FIELD', 'رقم الحاوية', None, True, 3,
     dict(maxlen=200, persistent=True,
          src='SEARCH_BLK.SEARCH_CNTNR (Required; KEY-NEXT-ITEM finds the container; CGSO$CHAR_EN_CAP upper case; automatic '
              'work mode 1: the mark comes from the work station - CHECK_NEW_CNTNR, item locked by DA SEARCH_CNTNR LOCK)')),
    (R_SEARCH, 'CNTNR_COUNT', None, 'NATIVE_TEXT_FIELD', 'عدد الحاويات', None, False, 2,
     dict(src='SEARCH_BLK.CNTNR_COUNT (non-database, containers of the declaration - DECLARATION POST-QUERY)')),
    (R_SEARCH, 'CLEARED_CNTNRS', None, 'NATIVE_TEXT_FIELD', 'المفسوح', None, False, 2,
     dict(src='SEARCH_BLK.CLEARED_CNTNRS (non-database, inspected containers of the declaration)')),
]

VC_ITEMS = [
    (R_VC, 'MFST_NBR3', 'MFST_NBR', 'NATIVE_DISPLAY_ONLY', 'المانفيست', 'NUMBER', True, 2,
     dict(src='VC.MFST_NBR3 (VSSL_CNTNRS.MFST_NBR)')),
    (R_VC, 'MFST_DT3', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ المانفيست', 'DATE', False, 2,
     dict(mask=HIJRI, src='VC.MFST_DT3 (VSSL_CNTNRS.MFST_DT, Hijri)')),
    (R_VC, 'MEAN_SHPMT_TYPE_CD', None, 'NATIVE_TEXT_FIELD', 'نوع الأرسالية', None, False, 3,
     dict(src='VC.MEAN_SHPMT_TYPE_CD (non-database, CG_REF_CODES CNTNR_SHPMT_TYPE - VC POST-QUERY)')),
    (R_VC, 'CNTNR_SEQ2', 'CNTNR_SEQ', 'NATIVE_DISPLAY_ONLY', 'ت.الحاوية', 'NUMBER', False, 2,
     dict(src='VC.CNTNR_SEQ2 (VSSL_CNTNRS.CNTNR_SEQ)')),
    (R_VC, 'CNTNR_MRK', 'CNTNR_MRK', 'NATIVE_DISPLAY_ONLY', 'رقم الحاوية', 'VARCHAR2', False, 3,
     dict(src='VC.CNTNR_MRK (not on a canvas in Forms; shown here as the found container)')),
    (R_VC, 'L_CNTT_CNTNR_TYPE', None, 'NATIVE_TEXT_FIELD', 'نوع الحاوية', None, True, 3,
     dict(src='VC.L_CNTT_CNTNR_TYPE (non-database, CNTNR_TYPES - VC POST-QUERY)')),
    (R_VC, 'ACTL_QTY', None, 'NATIVE_TEXT_FIELD', 'كمية الطرود', None, False, 2,
     dict(src='VC.ACTL_QTY (non-database, sum of the items of the container - VC POST-QUERY)')),
    (R_VC, 'ACTL_WGT', None, 'NATIVE_TEXT_FIELD', 'الوزن', None, False, 2,
     dict(src='VC.ACTL_WGT (non-database, sum of the items of the container - VC POST-QUERY)')),
    (R_VC, 'STRG_LOC_CD', 'STRG_LOC_CD', 'NATIVE_DISPLAY_ONLY', 'موقع التخزين', 'NUMBER', False, 3,
     dict(lov='LOV_CONTAINER_STORAGE_LOCATIONS', send=True, src='VC.STRG_LOC_CD (list item, Initial Value 1)')),
]

EXPORT_ITEMS = [
    (R_TAB2, 'EXPORT_IMPR_NAME', None, 'NATIVE_TEXT_FIELD', 'المستورد', None, True, 6,
     dict(src='CNTRL_BLK.EXPORT_IMPR_NAME (non-database, importer of the export declaration - DECLARATION POST-QUERY)')),
]

TRANSIT_ITEMS = [
    (R_TAB3, 'TRNST_NBR', None, 'NATIVE_TEXT_FIELD', 'رقمه', None, True, 2,
     dict(src='CNTRL_BLK2.TRNST_NBR (transit declaration of the items - VBI POST-QUERY)')),
    (R_TAB3, 'TRNST_DT', None, 'NATIVE_TEXT_FIELD', 'تاريخه', None, False, 2,
     dict(src='CNTRL_BLK2.TRNST_DT (non-database, Hijri text)')),
    (R_TAB3, 'TRNST_STATUS', None, 'NATIVE_TEXT_FIELD', 'حالته', None, False, 3,
     dict(src='CNTRL_BLK2.TRNST_STATUS')),
    (R_TAB3, 'GOODS_DES', None, 'NATIVE_TEXT_FIELD', 'وصف البضاعة', None, True, 9,
     dict(src='CNTRL_BLK2.GOODS_DES (non-database)')),
]

LIST_ITEMS = [   # functions DSP_CNTNR_DATA_CMPLT / DSP_CNTNR_DATA_CMPLT_TRNST (region CNTNR_LISTS, shown by the function)
    (R_LISTS, 'INSPCT_FROM_DATE', None, 'NATIVE_TEXT_FIELD', 'من تاريخ فحص', None, True, 2,
     dict(hijri=True, persistent=True, src='LOV_CNTNR_DATA_CMPLT / LOV_CNTNR_TRNST_DATA CONTROL_BLK.FROM_INSPCT_DATE '
                                           '(Required; today - 30 Hijri days - computation)')),
    (R_LISTS, 'INSPCT_TO_DATE', None, 'NATIVE_TEXT_FIELD', 'إلى تاريخ فحص', None, False, 2,
     dict(hijri=True, persistent=True, src='CONTROL_BLK.TO_INSPCT_DATE (Required; today - computation)')),
    (R_LISTS, 'SEARCH_CMPLT_CNTNR', None, 'NATIVE_POPUP_LOV', 'الحاويات التي اكتملت بياناتها', None, False, 4,
     dict(lov='LOV_CNTNR_DATA_CMPLT', cascade='P7501_INSPCT_FROM_DATE,P7501_INSPCT_TO_DATE',
          src='LOV form LOV_CNTNR_DATA_CMPLT (the choice -> SEARCH_CNTNR + EXECUTE_QUERY - spec D14)')),
    (R_LISTS, 'SEARCH_TRNST_CNTNR', None, 'NATIVE_POPUP_LOV', 'الحاويات التي اكتملت بياناتها - ترانزيت', None, False, 4,
     dict(lov='LOV_CNTNR_TRNST_DATA', cascade='P7501_INSPCT_FROM_DATE,P7501_INSPCT_TO_DATE',
          src='LOV form LOV_CNTNR_TRNST_DATA (the choice -> SEARCH_CNTNR + EXECUTE_QUERY, EXCEPTION_RESULT_4 = 1)')),
    (R_LISTS, 'SEARCH_BZMS_CNTNR', None, 'NATIVE_POPUP_LOV', 'الحاويات التي اكتملت بياناتها - مناطق ايداع', None, True, 4,
     dict(lov='LOV_CNTNR_BZMS_DATA', cascade='P7501_INSPCT_FROM_DATE,P7501_INSPCT_TO_DATE',
          src='LOV form LOV_CNTNR_BZMS_DATA (the choice -> SEARCH_CNTNR + EXECUTE_QUERY, EXCEPTION_RESULT_4 = 1; Forms 77)')),
]

NEW_ITEMS = [
    (R_NEW, 'INSPCT_ACTN_SEQ', None, 'NATIVE_TEXT_FIELD', 'مسلسل', None, True, 1,
     dict(persistent=True, src='VC_INSPCTS.INSPCT_ACTN_SEQ (Required, CGSO$CHAR_ARB_DO: locked; next sequence - '
                                'WHEN-CREATE-RECORD, recomputed by VC_INSPCTS PRE-INSERT)')),
    (R_NEW, 'INSPCT_ACTN_DATE', None, 'NATIVE_TEXT_FIELD', 'التاريخ', None, False, 2,
     dict(src='VC_INSPCTS.INSPCT_ACTN_DATE (Required, CGSO$HDATE_ARB_DO: locked Hijri text; WHEN-CREATE-RECORD '
              'HIJDATE.Cur_Hij_Date - computation; saved by VC_INSPCTS INSERT as FORMS_APX.CUR_HIJ_DATE)')),
    (R_NEW, 'INSPCT_ACTN_TIME', None, 'NATIVE_TEXT_FIELD', 'الوقت', None, False, 1,
     dict(src='VC_INSPCTS.INSPCT_ACTN_TIME (Required, locked; WHEN-CREATE-RECORD SELECT SYSDATE - computation; saved by '
              'VC_INSPCTS INSERT as SYSDATE)')),
    (R_NEW, 'INSPCT_ACTN_CD', None, 'NATIVE_SELECT_LIST', 'العملية', None, False, 3,
     dict(lov='LOV_INSPECTION_ACTIONS', lov_null='NO', persistent=True,
          src='VC_INSPCTS.INSPCT_ACTN_CD (list item, not insertable: locked; set by the operation mode - WHEN-CREATE-RECORD)')),
    (R_NEW, 'INSPCT_RESULT_CD', None, 'NATIVE_SELECT_LIST', 'النتيجة', None, False, 3,
     dict(lov='LOV_INSPECTION_RESULTS', lov_null='NO', persistent=True,
          src='VC_INSPCTS.INSPCT_RESULT_CD (list item; enterable in the modes 3-7 - WHEN-NEW-RECORD-INSTANCE, else '
              'locked by DA INSPCT_RESULT_CD LOCK; WHEN-VALIDATE-ITEM / WHEN-LIST-CHANGED)')),
    (R_NEW, 'REINSPCT_RSNS', None, 'NATIVE_SELECT_LIST', 'سبب أعادة فحص', None, True, 3,
     dict(lov='LOV_REINSPECTION_REASONS', persistent=True,
          src='VC_INSPCTS.REINSPCT_RSNS (list item; result 4 only - PRE-INSERT)')),
    (R_NEW, 'MEAN_INSPCT_STA_CD', None, 'NATIVE_TEXT_FIELD', 'الحالة', None, False, 1,
     dict(persistent=True, src='VC_INSPCTS.MEAN_INSPCT_STA_CD (non-database, CGSO$CHAR_MR_DO: locked; CG_REF_CODES '
                                'INSPCT_XRAY_STATUS)')),
    (R_NEW, 'INSPCT_USER_ID', None, 'NATIVE_TEXT_FIELD', 'الموظف', None, False, 1,
     dict(persistent=True, src='VC_INSPCTS.USER_ID (Required, CGSO$CHAR_EN_DO: locked; the user - WHEN-CREATE-RECORD; '
                                'saved from SSO_APP_USER)')),
    (R_NEW, 'INSPCT_RMRKS', None, 'NATIVE_TEXTAREA', 'ملاحظات داخلية', None, True, 12,
     dict(maxlen=2000, persistent=True, src='VC_INSPCTS.INSPCT_RMRKS (column INTRNL_INSPCT_REMARKS)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_VC, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_CNTNRS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_VC, 'P_OPRTN_MODE', None, None, 'Y', None, ':PARAMETER.P_OPRTN_MODE (SC_PORT_SETTING of the module; process MODULE NAME)'),
    (R_VC, 'P_WORK_MODE', None, None, 'Y', None, ':PARAMETER.P_WORK_MODE (SC_PORT_SETTING; 1 = automatic, 2 = manual)'),
    (R_VC, 'P_DCLTN_MODE', None, None, 'Y', None, ':PARAMETER.P_DCLTN_MODE (SC_PORT_SETTING; 1 = import, 2 = export)'),
    (R_VC, 'P_DCLTN_ISN', None, None, 'Y', None, ':PARAMETER.P_DCLTN_ISN of the caller'),
    (R_VC, 'P_PORT_CD', None, None, 'Y', None, ':PARAMETER.P_PORT_CD of the caller'),
    (R_VC, 'FORM_STARTED', None, None, 'Y', None, 'WHEN-NEW-FORM-INSTANCE ran once for this entry'),
    (R_VC, 'XRAY_WS_ID2', None, None, 'Y', None, ':PARAMETER.P_WS_ID2 (station of LOV_XRAY_CNTNRS - computation)'),
    (R_VC, 'XRAY_REC_STATUS', None, None, 'Y', None, 'V_REC_STATUS_CD of PU CALL_LOV_XRAY_CNTNR (2, 4 for a confirming user in mode 7)'),
    (R_VC, 'EXCEPTION_RESULT_4', None, None, 'N', '0', ':GLOBAL.EXCEPTION_RESULT_4 (1 = chosen from LOV_CNTNR_TRNST_DATA)'),
    (R_VC, 'XRAY_TIMER', None, None, 'Y', None, 'FORM.WHEN-NEW-FORM-INSTANCE CREATE_TIMER interval (XRAY_TIMER setting, ms - spec D1)'),
    (R_VC, 'XRAY_NEW_CNTNR', None, None, 'N', None, 'timer CHECK_NEW_CNTNR: mark of the container waiting for the station (spec D1)'),
    (R_VC, 'INSP_LOV_VISIBLE', None, None, 'Y', 'N', 'SEARCH_BLK.INSP_LOV visible (more than one container - spec D4)'),
    (R_VC, 'SDO_DCLTN_ISN', None, None, 'Y', None, 'declaration of the container (SEA_DLVY_ITEMS.SDO_DCLTN_ISN / L_VB_DCLTN_ISN)'),
    (R_VC, 'DCLTN_STA_CD', None, None, 'Y', None, 'status of that declaration'),
    (R_VC, 'DCLTN_TYPE_CD', None, None, 'Y', None, 'type of that declaration'),
    (R_VC, 'INSPCT_STA_CD', None, None, 'Y', '1', 'VC_INSPCTS.INSPCT_STA_CD (Initial Value 1)'),
    (R_VC, 'XRAY_SCAN_ID', None, None, 'Y', None, 'VC_INSPCTS.XRAY_SCAN_ID (X-ray case of the work station)'),
    (R_VC, 'AUTO_SELECT_FLAG', None, None, 'Y', None, 'VC_INSPCTS.AUTO_SELECT_FLAG (PRE-INSERT)'),
    (R_VC, 'INSPCT_DCLTN_ISN', None, None, 'Y', None, 'VC_INSPCTS.DCLTN_ISN (PRE-INSERT)'),
    (R_VC, 'INSPECTION_ALLOWED', None, None, 'Y', 'N', 'a new VC_INSPCTS record is allowed (WHEN-NEW-RECORD-INSTANCE)'),
    (R_VC, 'RESULT_ENTERABLE', None, None, 'Y', 'N', 'INSPCT_RESULT_CD enterable (WHEN-NEW-RECORD-INSTANCE)'),
    (R_VC, 'CONFIRM_DIFFERENT', None, None, 'N', 'N', 'CHK_CONFRM_B4_INSRT confirmed by the user (Y)'),
    (R_VC, 'CLEAR_CONTAINER', None, None, 'N', 'N', 'EXEC_FUNS deleted the record: no container after the function'),
    (R_VC, 'PAGE_MESSAGE', None, None, 'Y', None, 'MESSAGE / FLASH_ALERT texts of the page load (shown in PAGE_MESSAGE)'),
    (R_VC, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_VC, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of a function / of the second save confirm'),
    (R_VC, 'CALL_URL', None, None, 'N', None, 'URL of a function (FOS SPSS7501.CALL_FUNCTION; none here)'),
    (R_VC, 'CALL_TARGET', None, None, 'N', None, 'how to run the function (SUBMIT / SHOW / URL / _blank = report SPSS8956)'),
    (R_VC, 'PRINT_URL', None, None, 'N', None, 'FORM.POST-DATABASE-COMMIT: ardpdf link of SPSS8956_ARD after the save (opened on page load)'),
    (R_VC, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS / the search / the save'),
    (R_VC, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_VC, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
]

PERSISTENT_HIDDEN = {'EXCEPTION_RESULT_4', 'P_OPRTN_MODE', 'P_WORK_MODE', 'P_DCLTN_MODE', 'P_DCLTN_ISN', 'P_PORT_CD', 'FORM_STARTED',
                     'INSP_LOV_VISIBLE', 'SDO_DCLTN_ISN', 'DCLTN_STA_CD', 'DCLTN_TYPE_CD', 'INSPCT_STA_CD', 'XRAY_SCAN_ID',
                     'AUTO_SELECT_FLAG', 'INSPCT_DCLTN_ISN', 'INSPECTION_ALLOWED', 'RESULT_ENTERABLE', 'PAGE_MESSAGE',
                     'PRINT_URL'}

CONTAINER = ['  FROM vssl_cntnrs vc, vssl_bl_items vbi',
             ' WHERE vc.ROWID = CHARTOROWID(:P0_PAGE_PK)',
             '   AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr',
             '   AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq']

VBI_SQL = '\n'.join([
    '-- block VBI: the items of the container (VBI_WHERE of CG$SPSS7501_PROD_GLOBALS); POST-QUERY CGFK$VBI_L_VB_BL_NBR.',
    'SELECT ROWIDTOCHAR(vbi.ROWID) AS row_id, vbi.item_seq AS item_seq2, vbi.bl_seq AS bl_seq2, vb.bl_nbr AS l_vb_bl_nbr,',
    '       ctry.crty_arbc_name AS l_ctry_crty_arbc_name, fp.port_eng_name AS l_fp_port_eng_name, vbi.item_gds_desc,',
    '       vb.dlvry_port_cd AS l_vb_dlvry_port_cd',
    '  FROM vssl_cntnrs vc, vssl_bl_items vbi, vssl_bls vb, foriegn_ports fp, countries ctry'] + CONTAINER[1:] + [
    '   AND vb.port_cd (+) = vbi.port_cd AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vb.mfst_dt (+) = vbi.mfst_dt AND vb.bl_seq (+) = vbi.bl_seq',
    '   AND fp.port_cd (+) = vb.frgn_port_cd AND fp.ctry_cd (+) = vb.ctry_cd AND fp.port_type_cd (+) = vb.frgn_port_type_cd',
    '   AND ctry.ctry_cd (+) = vb.ctry_cd'])

ROUTES_SQL = '\n'.join([
    '-- SEARCH_BLK.MFST_ROUTES (button) -> PU CALL_LOV_MFST_ROUTES -> LOV form LOV_MFST_ROUTES: MFST_ROUTES of the BL of',
    '-- the current VBI row (P_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT / P_BL_SEQ), ORDER BY ORDER_SEQ; POST-QUERY',
    '-- country name + CGFK$QRY_MFST_ROUTES_MR_FP_FK (port name). Here: the routes of every BL of the container (spec D12).',
    'SELECT ROWIDTOCHAR(mr.ROWID) AS row_id, mr.bl_seq, mr.order_seq, mr.ctry_cd, c.crty_arbc_name AS ctry_name,',
    '       mr.frgn_port_cd, fp.port_arbc_name AS l_fp_port_arbc_name',
    '  FROM mfst_routes mr, countries c, foriegn_ports fp',
    ' WHERE (mr.port_cd, mr.mfst_type, mr.mfst_nbr, mr.mfst_dt, mr.bl_seq) IN (',
    '       SELECT vbi.port_cd, vbi.mfst_type, vbi.mfst_nbr, vbi.mfst_dt, vbi.bl_seq'] + ['       ' + l.strip() for l in CONTAINER] + [
    '       )',
    '   AND c.ctry_cd (+) = mr.ctry_cd',
    '   AND fp.ctry_cd (+) = mr.ctry_cd AND fp.port_type_cd (+) = mr.port_type_cd AND fp.port_cd (+) = mr.frgn_port_cd',
    ' ORDER BY mr.bl_seq, mr.order_seq'])

SDI_SQL = '\n'.join([
    '-- block SEA_DLVY_ITEMS: delivery orders of the items of the container; POST-QUERY CGFK$SEA_DLVY_ITEMS_DCLTN_NBR.',
    '-- Block ORDER BY PRCSD_ITEM_SEQ (report column sorting).',
    'SELECT ROWIDTOCHAR(sdi.ROWID) AS row_id, sdi.prcsd_item_seq, sdi.do_nbr AS do_nbr2,',
    '       FORMS_APX.HIJRI_TEXT(sdi.do_iss_dt) AS do_iss_dt2, imp.arbc_impr_name AS l_imp_arbc_impr_name, d.dcltn_nbr,',
    '       FORMS_APX.HIJRI_TEXT(d.dcltn_dt) AS dcltn_dt, ds.dcltn_sta_desc AS l_dcltn_st_dcltn_sta_desc',
    '  FROM vssl_cntnrs vc, vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations d, importers imp,',
    '       dcltn_status ds'] + CONTAINER[1:] + [
    '   AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr',
    '   AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq',
    '   AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr',
    '   AND sdo.do_iss_dt = sdi.do_iss_dt',
    '   AND d.port_cd (+) = sdo.port_cd AND d.dcltn_isn (+) = sdo.dcltn_isn',
    '   AND imp.port_cd (+) = d.port_cd AND imp.impr_nbr (+) = d.agent_nbr',
    '   AND ds.dcltn_sta_cd (+) = d.dcltn_sta_cd AND ds.dcltn_type_cd (+) = d.dcltn_type_cd',
    ' ORDER BY sdi.prcsd_item_seq'])

EVBI_SQL = '\n'.join([
    '-- block E_VSSL_BL_ITEMS: export items of the container; POST-QUERY declaration of the BL + its status.',
    'SELECT ROWIDTOCHAR(vbi.ROWID) AS row_id, d.dcltn_nbr AS l_dcltn_dcltn_nbr,',
    '       FORMS_APX.HIJRI_TEXT(d.dcltn_dt) AS l_dcltn_dcltn_dt,',
    '       SPSS7501.DECLARATION_STATUS_DESC(P_PORT_CD => vb.port_cd, P_DCLTN_ISN => vb.dcltn_isn) AS l_dcltn_st_dcltn_sta_desc,',
    '       vbi.bl_seq, vb.bl_nbr AS l_vb_bl_nbr, vbi.item_seq, vbi.item_gds_desc,',
    '       ctry.crty_arbc_name AS l_ctry_crty_arbc_name, fp.port_arbc_name AS l_fp_port_arbc_name',
    '  FROM vssl_cntnrs vc, vssl_bl_items vbi, vssl_bls vb, declarations d, foriegn_ports fp, countries ctry'] + CONTAINER[1:] + [
    '   AND vb.port_cd (+) = vbi.port_cd AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vb.mfst_dt (+) = vbi.mfst_dt AND vb.bl_seq (+) = vbi.bl_seq',
    '   AND d.port_cd (+) = vb.port_cd AND d.dcltn_isn (+) = vb.dcltn_isn',
    '   AND fp.port_cd (+) = vb.frgn_port_cd AND fp.ctry_cd (+) = vb.ctry_cd AND fp.port_type_cd (+) = vb.frgn_port_type_cd',
    '   AND ctry.ctry_cd (+) = vb.ctry_cd'])

DI_SQL = '\n'.join([
    '-- block DCLTN_ITEMS: items of the import declaration of the container (DCLTN_ITEMS_WHERE; P7501_SDO_DCLTN_ISN of',
    '-- DECLARATION POST-QUERY in the port of the container - spec D11); CGFK country / unit / tariff rate.',
    'SELECT ROWIDTOCHAR(di.ROWID) AS row_id, di.item_seq, di.item_desc, ctry.crty_arbc_name AS l_ctry_crty_arbc_name,',
    '       di.inv_qty, mu.msr_arbc_name AS l_mu_msr_arbc_name, di.final_tariff_cd,',
    '       (SELECT MAX(td.duty_rate) FROM tariff_details td',
    '         WHERE td.hrmnzd_code = di.final_tariff_cd AND td.eff_date = di.final_tariff_dt) AS duty_rate,',
    '       di.cif_cost, di.orgnl_duty, di.duty_type',
    '  FROM vssl_cntnrs vc, dcltn_items di, countries ctry, measure_units mu',
    ' WHERE vc.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND di.port_cd = vc.port_cd AND di.dcltn_isn = :P7501_SDO_DCLTN_ISN',
    '   AND ctry.ctry_cd (+) = di.ctry_cd AND mu.msr_unit (+) = di.inv_msr_unit'])

SI_SQL = '\n'.join([
    '-- block STATS_ITEMS: items of the statistical export declaration (STATS_ISN = P7501_SDO_DCLTN_ISN - spec D11).',
    'SELECT ROWIDTOCHAR(si.ROWID) AS row_id, si.item_seq, si.item_desc, ctry.crty_arbc_name AS ctry_crty_arbc_name, si.qty,',
    '       mu.msr_arbc_name AS mu_msr_arbc_name, si.tariff_code,',
    '       (SELECT MAX(td.duty_rate) FROM tariff_details td',
    '         WHERE td.hrmnzd_code = si.tariff_code AND td.eff_date = si.tariff_date) AS trfd_duty_rate,',
    '       si.ksa_value, si.ksa_duty',
    '  FROM vssl_cntnrs vc, stats_items si, countries ctry, measure_units mu',
    ' WHERE vc.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND si.port_cd = vc.port_cd AND si.stats_isn = :P7501_SDO_DCLTN_ISN',
    '   AND ctry.ctry_cd (+) = si.item_ctry_cd AND mu.msr_unit (+) = si.msr_unit'])

# PU SET_COLOR: visual attribute of RESULT_COLOR per result (VA_YELLOW / GRAY / GREEN / RED / ORANGE / BLACK); fixed HTML
RESULT_COLOR_SQL = ("       '<span class=\"cg-result-color\" style=\"display:inline-block;width:1.2em;height:1.2em;"
                    "border-radius:50%;background:' ||\n"
                    "       CASE vci.inspct_result_cd WHEN 0 THEN CASE WHEN vci.inspct_sta_cd = 1 THEN 'yellow' ELSE 'gray' END\n"
                    "            WHEN 1 THEN 'green' WHEN 2 THEN 'red' WHEN 3 THEN 'green' WHEN 4 THEN 'orange'\n"
                    "            WHEN 5 THEN 'black' ELSE 'transparent' END || '\"></span>' AS result_color")
VCI_SQL = '\n'.join([
    '-- block VC_INSPCTS: inspection history of the container; block ORDER BY INSPCT_ACTN_SEQ DESC (report sorting).',
    'SELECT ROWIDTOCHAR(vci.ROWID) AS row_id, vci.inspct_actn_seq, FORMS_APX.HIJRI_TEXT(vci.inspct_actn_date) AS inspct_actn_date,',
    "       TO_CHAR(vci.inspct_actn_time, 'HH:MI') AS inspct_actn_time,",
    "       CASE vci.inspct_actn_cd WHEN 0 THEN 'ادخال الحاوية' WHEN 1 THEN 'فحص بالأشعة' WHEN 2 THEN 'معاينة يدوية'",
    "            WHEN 3 THEN 'تأكيد نتيجة الفحص بالأشعة' WHEN 4 THEN 'تأكيد المعاينة اليدوية'",
    "            WHEN 5 THEN 'إختيار الحاوية للفحص بالأشعة' WHEN 6 THEN 'فحص من باب الحاوية' WHEN 7 THEN 'معاينة وسائل حية'",
    "            WHEN 8 THEN 'تاكيد تحرى وضبط' END AS inspct_actn,",
    "       CASE vci.inspct_result_cd WHEN 0 THEN 'دخلت الحاوية للفحص' WHEN 1 THEN 'سليمة-يمكن فسحها'",
    "            WHEN 2 THEN 'اشتباه-فحص يدوي' WHEN 3 THEN 'سليمة-سحب عينات' WHEN 4 THEN 'لم يتم الفحص-تعاد للأشعة'",
    "            WHEN 5 THEN 'حجز الحاوية ومنع فسحها' WHEN 6 THEN 'مطابقة' WHEN 7 THEN 'أشعة و فحص من الباب'",
    "            WHEN 8 THEN 'أشعة و فحص يدوي' WHEN 9 THEN 'تحال للفحص بالأشعة' WHEN 10 THEN 'استثناء من الفحص بالأشعة'",
    "            WHEN 11 THEN 'ألغاء فحص-أسباب فنية' WHEN 12 THEN 'غير جاهزة للفحص'",
    "            WHEN 13 THEN 'لا يمكن فحصها بالوسائل الحية' END AS inspct_result,",
    "       CASE vci.reinspct_rsns WHEN 1 THEN 'عدم وضوح الصورة' WHEN 2 THEN 'بيانات غير مكتملة'",
    "            WHEN 3 THEN 'سرعة السائق زائدة' WHEN 4 THEN 'تعاد للفحص باجهزة ثابتة' END AS reinspct_rsn,",
    '       vci.intrnl_inspct_remarks AS inspct_rmrks, rc.rv_meaning AS mean_inspct_sta_cd, vci.user_id',
    '  FROM vssl_cntnrs vc, vssl_cntnr_inspcts vci, cg_ref_codes rc',
    ' WHERE vc.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND vci.port_cd = vc.port_cd AND vci.mfst_type = vc.mfst_type AND vci.mfst_nbr = vc.mfst_nbr',
    '   AND vci.mfst_dt = vc.mfst_dt AND vci.cntnr_seq = vc.cntnr_seq',
    "   AND rc.rv_domain (+) = 'INSPCT_XRAY_STATUS' AND rc.rv_low_value (+) = TO_CHAR(vci.inspct_sta_cd)",
    ' ORDER BY vci.inspct_actn_seq DESC'])
VCI_SQL = VCI_SQL.replace("vci.user_id\n", "vci.user_id,\n" + RESULT_COLOR_SQL + "\n", 1)

T, PK = 'text', 'pk'
GRIDS = [
    dict(key='7501:plug:VBI', block='VBI', title='أصناف الحاوية', seq=10, parent=R_TAB1, uid='750100000210', sql=VBI_SQL,
         items='', empty='لا توجد أصناف على الحاوية',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('ITEM_SEQ2', 'صنف', 'NUMBER', T), ('BL_SEQ2', 'ت. البوليصة', 'NUMBER', T),
               ('L_VB_BL_NBR', 'رقم البوليصة', 'VARCHAR2', T), ('L_CTRY_CRTY_ARBC_NAME', 'بلد الشحن', 'VARCHAR2', T),
               ('L_FP_PORT_ENG_NAME', 'ميناء الشحن', 'VARCHAR2', T), ('ITEM_GDS_DESC', 'وصف البضاعة حسب الشحن', 'VARCHAR2', T),
               ('L_VB_DLVRY_PORT_CD', 'مقصد', 'NUMBER', T)],
         src='SPSS7501.VBI (VSSL_BL_ITEMS of the container, query only, tab page 1)'),
    dict(key='7501:plug:MFST_ROUTES', block='MFST_ROUTES', title='المسار', seq=15, parent=R_TAB1, uid='750100000250',
         sql=ROUTES_SQL, items='', empty='لا يوجد مسار للبوليصة',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('BL_SEQ', 'ت. البوليصة', 'NUMBER', T),
               ('ORDER_SEQ', 'الترتيب', 'NUMBER', T), ('CTRY_CD', 'الدوله', 'NUMBER', T),
               ('CTRY_NAME', 'اسم الدولة', 'VARCHAR2', T), ('FRGN_PORT_CD', 'جمرك المسار', 'VARCHAR2', T),
               ('L_FP_PORT_ARBC_NAME', 'اسم الجمرك', 'VARCHAR2', T)],
         src='SPSS7501 SEARCH_BLK.MFST_ROUTES -> LOV form LOV_MFST_ROUTES (BL routes, query only, tab page 1 - spec D12)'),
    dict(key='7501:plug:SEA_DLVY_ITEMS', block='SEA_DLVY_ITEMS', title='أذونات التسليم', seq=20, parent=R_TAB1,
         uid='750100000310', sql=SDI_SQL, items='', empty='لا توجد أذونات تسليم',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('PRCSD_ITEM_SEQ', 'مسلسل الصنف', 'NUMBER', T),
               ('DO_NBR2', 'اذن التسليم', 'NUMBER', T), ('DO_ISS_DT2', 'تاريخ الأذن', 'VARCHAR2', T),
               ('L_IMP_ARBC_IMPR_NAME', 'المستورد', 'VARCHAR2', T), ('DCLTN_NBR', 'رقم البيان', 'NUMBER', T),
               ('DCLTN_DT', 'تاريخ البيان', 'VARCHAR2', T), ('L_DCLTN_ST_DCLTN_STA_DESC', 'حالة البيان', 'VARCHAR2', T)],
         src='SPSS7501.SEA_DLVY_ITEMS (delivery orders of the items, query only, tab page 1)'),
    dict(key='7501:plug:E_VSSL_BL_ITEMS', block='E_VSSL_BL_ITEMS', title='أصناف الصادر', seq=20, parent=R_TAB2,
         uid='750100000410', sql=EVBI_SQL, items='', empty='لا توجد أصناف صادر',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('L_DCLTN_DCLTN_NBR', 'رقم البيان', 'NUMBER', T),
               ('L_DCLTN_DCLTN_DT', 'تاريخه', 'VARCHAR2', T), ('L_DCLTN_ST_DCLTN_STA_DESC', 'حالة البيان', 'VARCHAR2', T),
               ('BL_SEQ', 'م.بوليصة', 'NUMBER', T), ('L_VB_BL_NBR', 'رقم البوليصة', 'VARCHAR2', T),
               ('ITEM_SEQ', 'م الصنف', 'NUMBER', T), ('ITEM_GDS_DESC', 'وصف حسب الشحن', 'VARCHAR2', T),
               ('L_CTRY_CRTY_ARBC_NAME', 'دولة التفريغ', 'VARCHAR2', T), ('L_FP_PORT_ARBC_NAME', 'جمرك التفريغ', 'VARCHAR2', T)],
         src='SPSS7501.E_VSSL_BL_ITEMS (export items of the container, query only, tab page 2)'),
    dict(key='7501:plug:DCLTN_ITEMS', block='DCLTN_ITEMS', title='أصناف البيان', seq=40, parent=None, uid='750100000510',
         sql=DI_SQL, items='P7501_SDO_DCLTN_ISN', empty='لا توجد أصناف بيان', display=RECORD + ' AND ' + IMPORT_,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('ITEM_SEQ', 'م.', 'NUMBER', T), ('ITEM_DESC', 'وصف بضاعة صنف البيان', 'VARCHAR2', T),
               ('L_CTRY_CRTY_ARBC_NAME', 'المنشأ', 'VARCHAR2', T), ('INV_QTY', 'الكمية', 'NUMBER', T),
               ('L_MU_MSR_ARBC_NAME', 'وحدة', 'VARCHAR2', T), ('FINAL_TARIFF_CD', 'بند التعرفة', 'VARCHAR2', T),
               ('DUTY_RATE', 'فئة الرسم', 'NUMBER', T), ('CIF_COST', 'القيمة سيف', 'NUMBER', T),
               ('ORGNL_DUTY', 'الرسوم', 'NUMBER', T), ('DUTY_TYPE', 'نوع الرسوم', 'NUMBER', T)],
         src='SPSS7501.DCLTN_ITEMS (items of the import declaration, query only, canvas CG$PAGE_1)'),
    dict(key='7501:plug:STATS_ITEMS', block='STATS_ITEMS', title='أصناف البيان الإحصائي', seq=45, parent=None,
         uid='750100000610', sql=SI_SQL, items='P7501_SDO_DCLTN_ISN', empty='لا توجد أصناف بيان', display=RECORD + ' AND ' + EXPORT_,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('ITEM_SEQ', 'م الصنف', 'NUMBER', T), ('ITEM_DESC', 'وصف', 'VARCHAR2', T),
               ('CTRY_CRTY_ARBC_NAME', 'المنشأ', 'VARCHAR2', T), ('QTY', 'الكمية', 'NUMBER', T),
               ('MU_MSR_ARBC_NAME', 'الوحدة', 'VARCHAR2', T), ('TARIFF_CODE', 'بند التعرفه', 'VARCHAR2', T),
               ('TRFD_DUTY_RATE', 'فئة الرسوم', 'NUMBER', T), ('KSA_VALUE', 'قيمة الصنف', 'NUMBER', T),
               ('KSA_DUTY', 'الرسوم', 'NUMBER', T)],
         src='SPSS7501.STATS_ITEMS (items of the statistical export declaration, query only, canvas CG$PAGE_1)'),
    dict(key='7501:plug:VC_INSPCTS', block='VC_INSPCTS', title='عمليات الفحص', seq=50, parent=None, uid='750100000710',
         sql=VCI_SQL, items='', empty='لا توجد عمليات فحص على الحاوية', display=RECORD,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('INSPCT_ACTN_SEQ', 'مسلسل', 'NUMBER', T),
               ('INSPCT_ACTN_DATE', 'التاريخ', 'VARCHAR2', T), ('INSPCT_ACTN_TIME', 'الوقت', 'VARCHAR2', T),
               ('INSPCT_ACTN', 'العملية', 'VARCHAR2', T), ('INSPCT_RESULT', 'النتيجة', 'VARCHAR2', T),
               ('REINSPCT_RSN', 'سبب أعادة فحص', 'VARCHAR2', T), ('INSPCT_RMRKS', 'ملاحظات داخلية', 'VARCHAR2', T),
               ('MEAN_INSPCT_STA_CD', 'الحالة', 'VARCHAR2', T), ('USER_ID', 'الموظف', 'VARCHAR2', T),
               ('RESULT_COLOR', 'لون النتيجة', 'VARCHAR2', T)],
         src='SPSS7501.VC_INSPCTS (VSSL_CNTNR_INSPCTS of the container: the saved records, query only; the new record '
             'is the region VC_INSPCTS_NEW)'),
]

FORM_INIT = "'INIT'"
SEARCH_REQ = ":REQUEST = 'EXECUTE_QUERY'"
SAVE_REQ = ":REQUEST = 'SAVE_INSPECTION'"
MODES = 'P_OPRTN_MODE => :P7501_P_OPRTN_MODE, P_DCLTN_MODE => :P7501_P_DCLTN_MODE'

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 5, 'PAGE MESSAGE', ':P7501_PAGE_MESSAGE := NULL;', None,
     'messages of this page load only', None, None),
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS7501.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of VSSL_CNTNRS)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P7501_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P7501_MODULE_ID, FORM_NAME => 'SPSS7501');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 22, 'PARAMETERS INITIAL VALUES',
     ":P7501_P_OPRTN_MODE := NVL(:P7501_P_OPRTN_MODE, 1); :P7501_P_WORK_MODE := NVL(:P7501_P_WORK_MODE, 0); "
     ":P7501_P_DCLTN_MODE := NVL(:P7501_P_DCLTN_MODE, 0);", None,
     'Forms ParameterInitializeValue (P_OPRTN_MODE=1, P_WORK_MODE=0, P_DCLTN_MODE=0): the application process MODULE '
     'NAME sets them from SC_PORT_SETTING only when it knows the module (menu link SYSOBJ_ID / P7501_MODULE_ID), '
     'else NULL (user report 2026-12-14: P_DCLTN_MODE empty)', None, None),
    ('BEFORE_HEADER', 25, 'WHEN-NEW-FORM-INSTANCE',
     "SPSS7501.WHEN_NEW_FORM_INSTANCE(P_PORT_CD => :P7501_P_PORT_CD, P_DCLTN_ISN => :P7501_P_DCLTN_ISN, "
     "P_OPRTN_MODE => :P7501_P_OPRTN_MODE, P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR, "
     "P_INSP_LOV_VISIBLE => :P7501_INSP_LOV_VISIBLE, SSO_APP_USER => :SSO_APP_USER, P_MESSAGE => :P7501_PAGE_MESSAGE);\n"
     ":P7501_FORM_STARTED := 'Y';",
     ":P7501_FORM_STARTED IS NULL",
     'FORM.PRE-FORM + WHEN-NEW-FORM-INSTANCE (once per entry: wrong X-ray entries, the declaration of the caller)', None, None),
    ('BEFORE_HEADER', 30, 'CHECK_NEW_CNTNR',
     'SPSS7501.CHECK_NEW_CNTNR(P_WORK_MODE => :P7501_P_WORK_MODE, P_OPRTN_MODE => :P7501_P_OPRTN_MODE, '
     'P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR, P_MESSAGE => :P7501_PAGE_MESSAGE);',
     ':P0_PAGE_PK IS NULL AND ' + AUTO,
     'timer CHECK_NEW_CNTNR (WHEN-TIMER-EXPIRED: the next container of the X-ray work station; on page load - spec D1)',
     None, None),
    ('BEFORE_HEADER', 35, 'SEARCH_CNTNR KEY-NEXT-ITEM',
     'SPSS7501.SEARCH_CNTNR_KEY_NEXT_ITEM(P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR, P_PORT_CD => :P7501_P_PORT_CD, '
     'P_DCLTN_ISN => :P7501_P_DCLTN_ISN, P_DCLTN_MODE => :P7501_P_DCLTN_MODE, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
     'P_PAGE_PK => :P0_PAGE_PK, P_MESSAGE => :P7501_PAGE_MESSAGE);',
     ":P0_PAGE_PK IS NULL AND :P7501_SEARCH_CNTNR IS NOT NULL AND ((" + AUTO + ") OR :REQUEST = 'SEARCH_LINK')",
     'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM after CHECK_NEW_CNTNR (the container of the work station) or a row link '
     'of the search page 750101 (request SEARCH_LINK)', None, None),
    ('BEFORE_HEADER', 40, 'P0_PAGE_PK', ':P7501_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 45, 'Initialize form VC', FORM_INIT, None, 'block VC fetch (query only)', None, R_VC),
    ('BEFORE_HEADER', 50, 'VC POST-QUERY',
     'SPSS7501.VC_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR, %s, '
     'P_CURR_PORT_CD => :P_CURR_PORT_CD, P_MEAN_SHPMT_TYPE_CD => :P7501_MEAN_SHPMT_TYPE_CD, '
     'P_L_CNTT_CNTNR_TYPE => :P7501_L_CNTT_CNTNR_TYPE, P_ACTL_QTY => :P7501_ACTL_QTY, P_ACTL_WGT => :P7501_ACTL_WGT, '
     'P_MESSAGE => :P7501_PAGE_MESSAGE);' % MODES,
     ':P7501_ROW_ID IS NOT NULL', 'VC.POST-QUERY (names, totals, the stage checks of the mode - spec D3)', None, None),
    ('BEFORE_HEADER', 55, 'VBI POST-QUERY',
     'SPSS7501.VBI_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_TRNST_NBR => :P7501_TRNST_NBR, P_TRNST_DT => :P7501_TRNST_DT, '
     'P_TRNST_STATUS => :P7501_TRNST_STATUS, P_GOODS_DES => :P7501_GOODS_DES);',
     RECORD, 'VBI.POST-QUERY (transit declaration of the items - CNTRL_BLK2)', None, None),
    ('BEFORE_HEADER', 60, 'DECLARATION POST-QUERY',
     'SPSS7501.DECLARATION_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_DCLTN_MODE => :P7501_P_DCLTN_MODE, '
     'P_CURR_PORT_CD => :P_CURR_PORT_CD, P_SDO_DCLTN_ISN => :P7501_SDO_DCLTN_ISN, P_DCLTN_STA_CD => :P7501_DCLTN_STA_CD, '
     'P_DCLTN_TYPE_CD => :P7501_DCLTN_TYPE_CD, P_EXPORT_IMPR_NAME => :P7501_EXPORT_IMPR_NAME, '
     'P_CNTNR_COUNT => :P7501_CNTNR_COUNT, P_CLEARED_CNTNRS => :P7501_CLEARED_CNTNRS, P_MESSAGE => :P7501_PAGE_MESSAGE);',
     RECORD, 'SEA_DLVY_ITEMS / E_VSSL_BL_ITEMS POST-QUERY (declaration of the container, counts, export importer)',
     None, None),
    ('BEFORE_HEADER', 70, 'VC_INSPCTS WHEN-CREATE-RECORD',
     'SPSS7501.VC_INSPCTS_WHEN_CREATE_RECORD(P_PAGE_PK => :P0_PAGE_PK, P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR, %s, '
     'P_PORT_CD => :P7501_P_PORT_CD, P_DCLTN_ISN => :P7501_P_DCLTN_ISN, P_SDO_DCLTN_ISN => :P7501_SDO_DCLTN_ISN, '
     'P_DCLTN_STA_CD => :P7501_DCLTN_STA_CD, P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, '
     'P_EXCEPTION_RESULT_4 => :P7501_EXCEPTION_RESULT_4, P_INSPCT_ACTN_SEQ => :P7501_INSPCT_ACTN_SEQ, P_INSPCT_ACTN_CD => :P7501_INSPCT_ACTN_CD, '
     'P_INSPCT_RESULT_CD => :P7501_INSPCT_RESULT_CD, P_INSPCT_STA_CD => :P7501_INSPCT_STA_CD, '
     'P_MEAN_INSPCT_STA_CD => :P7501_MEAN_INSPCT_STA_CD, P_INSPCT_USER_ID => :P7501_INSPCT_USER_ID, '
     'P_XRAY_SCAN_ID => :P7501_XRAY_SCAN_ID, P_INSPECTION_ALLOWED => :P7501_INSPECTION_ALLOWED, '
     'P_RESULT_ENTERABLE => :P7501_RESULT_ENTERABLE, P_MESSAGE => :P7501_PAGE_MESSAGE);' % MODES,
     None, 'VC_INSPCTS.WHEN-CREATE-RECORD + WHEN-NEW-RECORD-INSTANCE (the new record of the mode - spec D2)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P7501_MODULE_ID, P_HERO_TITLE => :P7501_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS7501.EXEC_FUNS(FUNCTION_CODE => :P7501_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, P_MODULE_ID => :P7501_MODULE_ID, '
     'P_RESULT_ENTERABLE => :P7501_RESULT_ENTERABLE, P_WORK_MODE => :P7501_P_WORK_MODE, '
     'P_CLEAR_CONTAINER => :P7501_CLEAR_CONTAINER, %s, P_MESSAGE => :P7501_FUNCTION_MESSAGE);\nFORMS_APX.message(:P7501_FUNCTION_MESSAGE);   -- not &P7501_FUNCTION_MESSAGE. (user 2026-12-15: encoded Arabic text)' % USERS,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     None, None),
    ('AFTER_SUBMIT', 6, 'P0_PAGE_PK CLEAR',
     ":P0_PAGE_PK := NULL; :P7501_SEARCH_CNTNR := NULL;",
     ":REQUEST = 'EXECUTE_FUNCTION' AND :P7501_CLEAR_CONTAINER = 'Y'",
     'EXEC_FUNS CANCEL_CNTNR_XRAY deleted the record: CLEAR_FORM', None, None),
    ('AFTER_SUBMIT', 10, 'SEARCH_CNTNR KEY-NEXT-ITEM',
     'SPSS7501.SEARCH_CNTNR_KEY_NEXT_ITEM(P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR, P_PORT_CD => :P7501_P_PORT_CD, '
     'P_DCLTN_ISN => :P7501_P_DCLTN_ISN, P_DCLTN_MODE => :P7501_P_DCLTN_MODE, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
     'P_PAGE_PK => :P0_PAGE_PK, P_MESSAGE => :P7501_FUNCTION_MESSAGE);\nFORMS_APX.message(:P7501_FUNCTION_MESSAGE);   -- not &P7501_FUNCTION_MESSAGE. (user 2026-12-15: encoded Arabic text)',
     SEARCH_REQ, 'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM (the container of the mark, EXECUTE_QUERY of VC)',
     None, None),
    ('AFTER_SUBMIT', 20, 'VC_INSPCTS PRE-INSERT',
     'SPSS7501.VC_INSPCTS_PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR, %s, '
     'P_WORK_MODE => :P7501_P_WORK_MODE, P_PORT_CD => :P7501_P_PORT_CD, P_DCLTN_ISN => :P7501_P_DCLTN_ISN, '
     'P_SDO_DCLTN_ISN => :P7501_SDO_DCLTN_ISN, P_INSPCT_ACTN_SEQ => :P7501_INSPCT_ACTN_SEQ, '
     'P_INSPCT_ACTN_CD => :P7501_INSPCT_ACTN_CD, P_INSPCT_RESULT_CD => :P7501_INSPCT_RESULT_CD, '
     'P_REINSPCT_RSNS => :P7501_REINSPCT_RSNS, P_INSPCT_RMRKS => :P7501_INSPCT_RMRKS, '
     'P_CONFIRM_DIFFERENT => :P7501_CONFIRM_DIFFERENT, P_XRAY_SCAN_ID => :P7501_XRAY_SCAN_ID, '
     'P_AUTO_SELECT_FLAG => :P7501_AUTO_SELECT_FLAG, P_INSPCT_DCLTN_ISN => :P7501_INSPCT_DCLTN_ISN, %s, '
     'P_MESSAGE => :P7501_FUNCTION_MESSAGE);' % (MODES, USERS),
     SAVE_REQ + ' AND ' + RECORD + ' AND ' + ALLOWED,
     'VC_INSPCTS.PRE-INSERT (checks, ACTIVITY, X-ray web services)', None, None),
    ('AFTER_SUBMIT', 30, 'VC_INSPCTS INSERT',
     'SPSS7501.VC_INSPCTS_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_INSPCT_ACTN_SEQ => :P7501_INSPCT_ACTN_SEQ, '
     'P_INSPCT_ACTN_CD => :P7501_INSPCT_ACTN_CD, P_INSPCT_RESULT_CD => :P7501_INSPCT_RESULT_CD, '
     'P_REINSPCT_RSNS => :P7501_REINSPCT_RSNS, P_INSPCT_RMRKS => :P7501_INSPCT_RMRKS, '
     'P_INSPCT_STA_CD => :P7501_INSPCT_STA_CD, P_XRAY_SCAN_ID => :P7501_XRAY_SCAN_ID, '
     'P_AUTO_SELECT_FLAG => :P7501_AUTO_SELECT_FLAG, P_INSPCT_DCLTN_ISN => :P7501_INSPCT_DCLTN_ISN, '
     'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, %s, P_SDO_DCLTN_ISN => :P7501_SDO_DCLTN_ISN, '
     'P_PRINT_URL => :P7501_PRINT_URL, P_MESSAGE => :P7501_FUNCTION_MESSAGE);\nFORMS_APX.message(:P7501_FUNCTION_MESSAGE);   -- not &P7501_FUNCTION_MESSAGE. (user 2026-12-15: encoded Arabic text)' % MODES,
     SAVE_REQ + ' AND ' + RECORD + ' AND ' + ALLOWED,
     'block VC_INSPCTS insert (COMMIT of the new record) + FORM.POST-DATABASE-COMMIT report SPSS8956 (P7501_PRINT_URL)', None, None),
    ('AFTER_SUBMIT', 40, 'INSPECTION CLEAR', ":P7501_INSPCT_RMRKS := NULL; :P7501_REINSPCT_RSNS := NULL;",
     SAVE_REQ, 'the new record is saved: the next WHEN-CREATE-RECORD starts empty', None, None),
]

VALIDATIONS = [   # name, item, code, condition, source
    ('SEARCH_CNTNR VALIDATION', 'SEARCH_CNTNR',
     'RETURN SPSS7501.SEARCH_CNTNR_VALIDATION(P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR);', SEARCH_REQ,
     'SEARCH_BLK.SEARCH_CNTNR (Required + KEY-NEXT-ITEM checks)'),
    ('INSPCT_RESULT_CD VALIDATION', 'INSPCT_RESULT_CD',
     'RETURN SPSS7501.INSPCT_RESULT_CD_VALIDATION(P_OPRTN_MODE => :P7501_P_OPRTN_MODE, '
     'P_INSPCT_RESULT_CD => :P7501_INSPCT_RESULT_CD);', SAVE_REQ,
     'VC_INSPCTS.INSPCT_RESULT_CD.WHEN-VALIDATE-ITEM (results of the mode)'),
]

COMPUTATIONS = [   # item, expression, source (no page format item: Hijri mask = application item, CLAUDE.md 3m)
    ('XRAY_WS_ID2', 'SPSS7501.XRAY_WORK_STATION(P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_OPRTN_MODE => :P7501_P_OPRTN_MODE)',
     'PU GET_XRAY_VAR :PARAMETER.P_WS_ID2 (passed to LOV_XRAY_CNTNRS as P_CSTMS_WS_ID)'),
    ('XRAY_REC_STATUS', 'SPSS7501.XRAY_REC_STATUS(P_OPRTN_MODE => :P7501_P_OPRTN_MODE)',
     'PU CALL_LOV_XRAY_CNTNR V_REC_STATUS_CD'),
    ('INSPCT_FROM_DATE', 'SPSS7501.INSPECTION_PERIOD_START',
     'LOV_CNTNR_DATA_CMPLT WHEN-NEW-FORM-INSTANCE (Add_Hij_Days(Cur_Hij_Date, -30))'),
    ('INSPCT_TO_DATE', 'FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE)',
     'LOV_CNTNR_DATA_CMPLT WHEN-NEW-FORM-INSTANCE (Cur_Hij_Date)'),
    ('XRAY_TIMER', 'SPSS7501.XRAY_TIMER_INTERVAL',
     "FORM.WHEN-NEW-FORM-INSTANCE (CREATE_TIMER('CHECK_NEW_CNTNR', GNRL.GET_CUSTOMS_SETTING('XRAY_TIMER', 180), REPEAT))"),
    ('INSPCT_ACTN_DATE', 'FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE)',
     'VC_INSPCTS.WHEN-CREATE-RECORD (:INSPCT_ACTN_DATE := HIJDATE.Cur_Hij_Date)'),
    ('INSPCT_ACTN_TIME', "TO_CHAR(SYSDATE, 'HH:MI')",
     'VC_INSPCTS.WHEN-CREATE-RECORD (SELECT SYSDATE INTO :INSPCT_ACTN_TIME; Forms mask hh:mi, 12 hours - review finding 4, user 2026-12-13)'),
]

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = ['SWITCH_AUTO', 'SWITCH_MANUAL', 'CANCEL_ENTRY', 'ADD_INTL_RSLT', 'ADD_INTL_RSLT_S', 'SHOW_OCR',
             'INBOUND_REQ', 'DSP_DEC_CNTNRS_LOV', 'DSP_CNTNR_DATA_CMPLT', 'DSP_CNTNR_DATA_CMPLT_TRNST', 'PRINT_INSPCT_RESULT',
             'DSP_CNTNR_XRAY_IMG', 'MOD_CALL_BACK', 'CD01_DEL_CNTNR_IMG',
             'ADD_INTL_RSLT_EXP', 'INBOUND_SEA', 'DSP_CNTNR_DATA_CMPLT_BZMS']   # 013: Forms version 77

FUN_ARGS = 'P_PAGE_PK => :P0_PAGE_PK, P_MODULE_ID => :P7501_MODULE_ID, P_RESULT_ENTERABLE => :P7501_RESULT_ENTERABLE'

CONFIRM_JS = ("if ($v('P7501_CONFIRM_TEXT')) { apex.message.confirm($v('P7501_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("var t = $v('P7501_CALL_TARGET'), u = $v('P7501_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (t === '_blank') { window.open(u, '_blank'); } else if (t.indexOf('SHOW:') === 0) { $('#' + t.split(':')[1])"
               ".removeClass('u-hidden'); apex.item(t.split(':')[2]).setFocus(); } else if (u) { apex.navigation.redirect(u); }")

SAVE_CONFIRM = 'هل تريد حفظ عملية الفحص؟'   # Forms alert 18-363 of VC_INSPCTS.PRE-INSERT (USR_CONFIRM_B)

SAVE_JS = ("apex.message.confirm('%s', function (ok) { if (!ok) { return; } var t = $v('P7501_CONFIRM_TEXT'); "
           "if (!t) { apex.page.submit({request: 'SAVE_INSPECTION', showWait: true}); return; } apex.message.confirm(t, "
           "function (ok2) { if (ok2) { $s('P7501_CONFIRM_DIFFERENT', 'Y'); apex.page.submit({request: 'SAVE_INSPECTION', "
           "showWait: true}); } }); });" % SAVE_CONFIRM)

ENTER_JS = "apex.page.submit({request: 'EXECUTE_QUERY', showWait: true});"

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('SPSS8956 PRINT AFTER SAVE', 'ready', None, ('SERVER', ':P7501_PRINT_URL IS NOT NULL'), True,
     [dict(action='JS', code="window.open($v('P7501_PRINT_URL'), '_blank');"),
      fos(':P7501_PRINT_URL := NULL;', I(), I('PRINT_URL'))],
     'FORM.POST-DATABASE-COMMIT REP.RUN_PRODUCT SPSS8956 (ardpdf link set by VC_INSPCTS_INSERT; opened once - spec D16)'),
    ('CHECK_NEW_CNTNR TIMER', 'ready', None, ('SERVER', AUTO), True,
     [dict(action='JS', code="setInterval(function () { apex.event.trigger(document, 'xraytimer'); }, "
                             "Math.max(Number($v('P7501_XRAY_TIMER')) || 15000, 1000));")],
     "FORM.WHEN-NEW-FORM-INSTANCE CREATE_TIMER('CHECK_NEW_CNTNR', XRAY_TIMER, REPEAT) (automatic work mode only - spec D1)"),
    ('CHECK_NEW_CNTNR WHEN-TIMER-EXPIRED', 'custom:xraytimer', ('DOCUMENT',), None, False,
     [fos(':P7501_XRAY_NEW_CNTNR := SPSS7501.NEW_XRAY_CONTAINER(P_WORK_MODE => :P7501_P_WORK_MODE, '
          'P_OPRTN_MODE => :P7501_P_OPRTN_MODE, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID);',
          I('P_WORK_MODE', 'P_OPRTN_MODE'), I('XRAY_NEW_CNTNR')),
      dict(action='JS', code="if ($v('P7501_XRAY_NEW_CNTNR') && $v('P7501_XRAY_NEW_CNTNR') !== $v('P7501_SEARCH_CNTNR')) "
                             "{ $s('P7501_SEARCH_CNTNR', $v('P7501_XRAY_NEW_CNTNR')); " + ENTER_JS + " }")],
     'FORM.WHEN-TIMER-EXPIRED CHECK_NEW_CNTNR: a new container of the station (other than SEARCH_CNTNR) clears the form '
     'and is queried - here SEARCH_CNTNR + EXECUTE_QUERY (spec D1)'),
    ('SEARCH_CMPLT_CNTNR CHANGE', 'change', ('ITEM', 'P7501_SEARCH_CMPLT_CNTNR'), ('NOT_NULL', None), False,
     [dict(action='JS', code="$s('P7501_SEARCH_CNTNR', $v('P7501_SEARCH_CMPLT_CNTNR'));\n" + ENTER_JS)],
     'PU DISP_COMPLETE_CNTNRS_SCREEN (:SEARCH_CNTNR := :GLOBAL.CNTNR_MRK - spec D14)'),
    ('SEARCH_TRNST_CNTNR CHANGE', 'change', ('ITEM', 'P7501_SEARCH_TRNST_CNTNR'), ('NOT_NULL', None), False,
     [dict(action='JS', code="$s('P7501_EXCEPTION_RESULT_4', '1'); $s('P7501_SEARCH_CNTNR', $v('P7501_SEARCH_TRNST_CNTNR'));\n"
                             + ENTER_JS)],
     'PU DISP_CMPLT_CNTNRS_TRNST (:SEARCH_CNTNR := :GLOBAL.CNTNR_MRK; LOV form sets :GLOBAL.EXCEPTION_RESULT_4 := 1)'),
    ('SEARCH_BZMS_CNTNR CHANGE', 'change', ('ITEM', 'P7501_SEARCH_BZMS_CNTNR'), ('NOT_NULL', None), False,
     [dict(action='JS', code="$s('P7501_EXCEPTION_RESULT_4', '1'); $s('P7501_SEARCH_CNTNR', $v('P7501_SEARCH_BZMS_CNTNR'));\n"
                             + ENTER_JS)],
     'PU DISP_CMPLT_CNTNRS_BZMS (:SEARCH_CNTNR := :GLOBAL.CNTNR_MRK; LOV form sets :GLOBAL.EXCEPTION_RESULT_4 := 1)'),
    ('SEARCH_CNTNR LOCK', 'ready', None, ('SERVER', AUTO), True, [dict(action='LOCK', items='P7501_SEARCH_CNTNR')],
     'SEARCH_BLK.SEARCH_CNTNR (automatic work mode 1: the mark comes from the work station; locked, still submitted)'),
    ('INSPCT_RESULT_CD LOCK', 'ready', None, ('SERVER', NO_RESULT), True,
     [dict(action='LOCK', items='P7501_INSPCT_RESULT_CD')],
     'VC_INSPCTS.INSPCT_RESULT_CD (WHEN-NEW-RECORD-INSTANCE: not enterable outside the modes 3-7; locked, still submitted)'),
    ('SEARCH_CNTNR KEY-ENTER', 'keyup', ('ITEM', 'P7501_SEARCH_CNTNR'), ('JAVASCRIPT_EXPRESSION', 'this.browserEvent.which === 13'),
     False, [dict(action='JS', code=ENTER_JS)],
     'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM (Enter in the container mark submits EXECUTE_QUERY)'),
    ('INSPCT_RESULT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7501_INSPCT_RESULT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS7501.INSPCT_RESULT_CD_VALIDATION(P_OPRTN_MODE => :P7501_P_OPRTN_MODE, '
          'P_INSPCT_RESULT_CD => :P7501_INSPCT_RESULT_CD)', I('P_OPRTN_MODE', 'INSPCT_RESULT_CD'))],
     'VC_INSPCTS.INSPCT_RESULT_CD.WHEN-VALIDATE-ITEM (results of the mode)'),
    ('INSPCT_RESULT_CD WHEN-LIST-CHANGED', 'change', ('ITEM', 'P7501_INSPCT_RESULT_CD'), ('NOT_NULL', None), False,
     [fos(':P7501_CONFIRM_TEXT := SPSS7501.PENDING_RESULT_MESSAGE(P_PAGE_PK => :P0_PAGE_PK, '
          'P_OPRTN_MODE => :P7501_P_OPRTN_MODE);', I('P_OPRTN_MODE'), I('CONFIRM_TEXT')),
      dict(action='JS', code="if ($v('P7501_CONFIRM_TEXT')) { apex.message.alert($v('P7501_CONFIRM_TEXT')); }")],
     'VC_INSPCTS.INSPCT_RESULT_CD.WHEN-LIST-CHANGED (pending results of the modes 3 / 4: information)'),
    ('SAVE_INSPECTION WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '7501:btn:SAVE_INSPECTION'), None, False,
     [fos(":P7501_CONFIRM_DIFFERENT := 'N';\n:P7501_CONFIRM_TEXT := SPSS7501.CONFIRM_DIFFERENT_TEXT(P_PAGE_PK => :P0_PAGE_PK, "
          "P_OPRTN_MODE => :P7501_P_OPRTN_MODE, P_INSPCT_RESULT_CD => :P7501_INSPCT_RESULT_CD);",
          I('P_OPRTN_MODE', 'INSPCT_RESULT_CD'), I('CONFIRM_DIFFERENT', 'CONFIRM_TEXT')),
      dict(action='JS', code=SAVE_JS)],
     'TOOLBAR.SAVE of VC_INSPCTS: confirm 18-363 (PRE-INSERT) + CHK_CONFRM_B4_INSRT (spec D9)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P7501_FUNCTION_CODE := '%s';\nSPSS7501.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, "
          "P_CONFIRM_TEXT => :P7501_CONFIRM_TEXT);" % (code, code, FUN_ARGS),
          I('MODULE_ID', 'RESULT_ENTERABLE'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules + the Forms alert of PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS7501.CALL_FUNCTION(FUNCTION_CODE => :P7501_FUNCTION_CODE, %s, '
          'P_SDO_DCLTN_ISN => :P7501_SDO_DCLTN_ISN, P_CALL_URL => :P7501_CALL_URL, P_CALL_TARGET => :P7501_CALL_TARGET, '
          '%s, P_CURR_PORT_CD => :P_CURR_PORT_CD, P_WORK_MODE => :P7501_P_WORK_MODE, '
          'P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR);' % (FUN_ARGS, MODES),
          I('FUNCTION_CODE', 'MODULE_ID', 'RESULT_ENTERABLE', 'SDO_DCLTN_ISN', 'P_OPRTN_MODE', 'P_DCLTN_MODE', 'P_WORK_MODE',
            'SEARCH_CNTNR'),
          I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of the chosen function (submit)'),
    ('LOV_PENDING_RSLTS DIALOG CLOSED', 'apexafterclosedialog', ('DOCUMENT',), None, False,
     [dict(action='JS', code="if (this.data && Number(this.data.dialogPageId) === 750104) { apex.event.trigger(document, 'xraytimer'); }")],
     'PU CALL_PENDING_RSLTS_LOV: after LOV_PENDING_RSLTS sent the result (:GLOBAL.PENDING_RSLT = 1) GET_NEXT_PEND_CNTNR '
     '= CHECK_NEW_CNTNR of the automatic work mode (the DA CHECK_NEW_CNTNR WHEN-TIMER-EXPIRED)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

def static_lovs():
    """static shared LOVs (Forms list items), as gen_apex_spss7200.py"""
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
-- File        : apex/SPSS7501/f345_spss7501.sql
-- Generated by: Claude Code (scripts/gen_apex_spss7501.py, step 04) from
--               analysis/SPSS7501/SPSS7501_apex_page_spec.md, %s, form SPSS7501 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: Static region SEARCH_BLK, query-only
--               native Form region VC on VSSL_CNTNRS (key ROWID) + Tabs Container CG_M_TAB_1 (Forms tab canvas) with
--               read-only grids, read-only grids DCLTN_ITEMS / STATS_ITEMS / VC_INSPCTS, Static region of the new
--               inspection; side-menu functions (custom events, EXECUTE_FUNCTION); one-line calls into package
--               SPSS7501 (version 006), SPSS8956_ARD and FORMS_APX; LOV_APX 046 (LOV_CNTNRS_INSP).
-- Contents    : component export INTO application 203530: static LOVs %s, page 7501 (main; no search page).
--               Reuses the page group SPSS (SPSS1100).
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
''' % (DATE, TITLE, ', '.join(l[0] for l in STATIC_LOVS))

def items(P_, rows, seq, form_region):
    for region, name, col, kind, label, dt, newline, span, x in rows:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        P_.append(page_item(PG, R_VC if form_region else region, seq, it, form_region=form_region))
    return seq

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS7501.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1 + tab canvas CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS7501.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-search" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الفحص</div><div class="cg-hero-t">&P7501_HERO_TITLE.</div>'
            '<div class="cg-hero-d">فحص الحاويات بالأشعة والمعاينة اليدوية وتأكيد النتائج</div></div></div></div>')
    nid('7501:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7501:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VC_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS7501.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_MSG, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_MSG)), ('p_plug_name', q('رسالة')), ('p_region_name', q('PAGE_MESSAGE')),
        ('p_region_css_classes', q('cg-card')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '6'), ('p_plug_source', q('<div class="cg-hero-d">&P7501_PAGE_MESSAGE.</div>')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P7501_PAGE_MESSAGE')),
        ('p_plug_comment', src('SPSS7501 MESSAGE / FLASH_ALERT of the page load (text escaped by the package) / spec D6'))]))
    A(static_region(R_SEARCH, 'البحث عن الحاوية', 'SEARCH_BLK', 8, None,
                    'SPSS7501.SEARCH_BLK (control block: container mark + declaration counts) / spec 3'))
    A(button(PG, '7501:btn:EXECUTE_QUERY', R_SEARCH, 40, 'EXECUTE_QUERY', 'بحث', 'fa-search', '', 'SUBMIT',
             'SPSS7501 SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM (EXECUTE_QUERY of VC) / spec 3').replace(
        "p_button_template_options=>'#DEFAULT#:t-Button--iconLeft'",
        "p_button_template_options=>'#DEFAULT#:t-Button--iconLeft:t-Button--stretch'\n,p_button_is_hot=>'Y'"))   # full width (user 2026-12-14), hot, no CSS class (user 2026-12-15)
    A(static_region(R_LISTS, 'قوائم الحاويات', 'CNTNR_LISTS', 9, None,
                    'LOV forms LOV_CNTNR_DATA_CMPLT / LOV_CNTNR_TRNST_DATA (CALL_FORM of the functions; hidden until a '
                    'function shows it - class u-hidden) / spec D4').replace(
        "p_region_css_classes=>'zatca-forms cg-form'", "p_region_css_classes=>'zatca-forms cg-form u-hidden'"))
    A(form_region(R_VC, 'بيانات الحاوية', 'VC', 10, 'VSSL_CNTNRS', '',
                  'SPSS7501.VC (master, single record, base table VSSL_CNTNRS, query only; key mode ROWID) / spec 3'))
    A(tabs_region(PG, R_TABS, 'التفاصيل', 'CG_M_TAB_1', 20, None,
                  'SPSS7501 tab canvas CG$M_TAB_1 (3 tab pages) -> Tabs Container (Static ID without $) / spec 2', RECORD))
    A(static_region(R_TAB1, 'الوارد', 'CG_M_TAB_1_PAGE_1', 10, R_TABS,
                    'SPSS7501 tab page CG$M_TAB_1_PAGE_1 (blocks VBI + SEA_DLVY_ITEMS; import mode) / spec 3', condition=IMPORT_))
    A(static_region(R_TAB2, 'الصادر', 'CG_M_TAB_1_PAGE_2', 20, R_TABS,
                    'SPSS7501 tab page CG$M_TAB_1_PAGE_2 (block E_VSSL_BL_ITEMS + CNTRL_BLK; export mode) / spec 3',
                    condition=EXPORT_))
    A(static_region(R_TAB3, 'الترانزيت', 'CG_M_TAB_1_PAGE_3', 30, R_TABS,
                    'SPSS7501 tab page CG$M_TAB_1_PAGE_3 (block CNTRL_BLK2: transit declaration) / spec 3',
                    condition=':P7501_TRNST_NBR IS NOT NULL'))
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('بيانات البيان والفحص')), ('p_region_name', q('VC_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '35'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS7501 blocks DCLTN_ITEMS / STATS_ITEMS / VC_INSPCTS of canvas CG$PAGE_1 (outside the tab '
                               'canvas) -> Region Display Selector with Show All (template Tabs Container) / spec 2'))]))
    UNCERTAIN.add('Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD / 02 Y / 03 N, template Tabs '
                  'Container (as SPSS6100)')
    for g in GRIDS:
        out = list_grid(PG, g, g['parent'], None)
        out = [html_column(x, 'RESULT_COLOR') for x in out]
        if not g['parent']:
            out[0] = out[0].replace(",p_plug_template=>", ",p_include_in_reg_disp_sel_yn=>'Y'\n,p_plug_template=>", 1)
        P_.extend(out)
    A(static_region(R_NEW, 'عملية فحص جديدة', 'VC_INSPCTS_NEW', 60, None,
                    'SPSS7501.VC_INSPCTS new record (block VC_INSPCTS insert only; the operation of the mode) / spec 3',
                    condition=RECORD + ' AND ' + ALLOWED))
    A(button(PG, '7501:btn:SAVE_INSPECTION', R_NEW, 90, 'SAVE_INSPECTION', 'حفظ عملية الفحص', 'fa-save', 'cg-b-save',
             'DEFINED_BY_DA', 'SPSS7501 TOOLBAR.SAVE of block VC_INSPCTS (COMMIT_FORM of the new record) / spec 3'))
    UNCERTAIN.add('Tabs Container CG_M_TAB_1 (REGION_TABS) with static tab children in the slot SUB_REGIONS and '
                  'read-only grids inside the tabs')
    nid('7501:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('7501:branch:STAY')), ('p_branch_name', q('SPSS7501 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:7501:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the container after COMMIT / a function (P0_PAGE_PK kept) / spec 12'))]))
    seq = items(P_, SEARCH_ITEMS, 0, False)
    seq = items(P_, VC_ITEMS, seq, True)
    seq = items(P_, EXPORT_ITEMS, seq, False)
    seq = items(P_, TRANSIT_ITEMS, seq, False)
    seq = items(P_, LIST_ITEMS, seq, False)
    seq = items(P_, NEW_ITEMS, seq, False)
    seq = 1000
    for region, name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(col == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS, 1):
        A(computation(PG, n, PI + item, expr, s))
    for n, (name, item, code, cond_, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond_, s))
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '7501:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS7501 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS7501 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_07501', '\n'.join(P_))

def html_column(text, name):
    """read-only grid column whose SQL builds fixed HTML (PU SET_COLOR colour dot): Display Only Format HTML, not escaped"""
    i = text.find("p_name=>'%s'" % name)
    if i < 0:
        return text
    j = text.find("p_attribute_05=>'PLAIN'", i)
    UNCERTAIN.add("IG Display Only column p_attribute_05 'HTML' (Format HTML, RESULT_COLOR; f345 / f202604 use PLAIN only)")
    return text[:j] + "p_attribute_05=>'HTML'" + text[j + len("p_attribute_05=>'PLAIN'"):]


def forms_hints():
    """Forms Hint (status-bar help, with CIC_OLB inheritance) of every visible item -> Inline Help Text of its page item
       (spec D13, user 2026-12-13). Generic hints ("Enter value for ...") and the "- list of values available" suffix are
       dropped; the page item is P7501_<ITEM> or, for a renamed item, P7501_<prefix>_<ITEM> (USER_ID -> INSPCT_USER_ID)."""
    import xml.etree.ElementTree as ET
    import forms_digest as fd
    fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', FORM + '_fmb.xml')).getroot().find(fd.NS + 'FormModule')
    hints = {}
    for b in fm.findall(fd.NS + 'Block'):
        for it in b.findall(fd.NS + 'Item'):
            if not fd.prop(it, 'CanvasName') or fd.prop(it, 'Visible') == 'false':
                continue
            h = fd.U(fd.prop(it, 'Hint') or '').replace('- list of values available', '').strip(' -')
            if h and not h.startswith('Enter value'):
                hints.setdefault(it.get('Name'), h)
    return hints


def inline_help(text):
    hints = forms_hints()
    for m in reversed(list(re.finditer(r"p_name=>'%s(\w+)'" % PI, text))):
        name = m.group(1)
        h = hints.get(name) or next((v for k, v in hints.items() if name.endswith('_' + k)), None)
        j = text.index('\n);', m.start())
        if not h or 'p_inline_help_text' in text[m.start():j] or "p_display_as=>'NATIVE_HIDDEN'" in text[m.start():j]:
            continue
        text = text[:j] + "\n,p_inline_help_text=>%s" % q(h) + text[j:]
    return text


def item_attributes(text):
    """locked items (readonly + no focus, still submitted) and upper-case Text Fields: page_item has no option for them"""
    def one(text, name, edit):
        i = text.index("p_name=>'%s%s'" % (PI, name))
        j = text.index('\n);', i)
        return text[:i] + edit(text[i:j]) + text[j:]
    for n in LOCKED_ITEMS:
        text = one(text, n, lambda c: c + "\n,p_tag_attributes=>'%s'" % LOCK_ATTRIBUTES.replace("'", "''"))
    for n in UPPER_ITEMS:
        text = one(text, n, lambda c: c.replace(",p_attribute_02=>'N'", ",p_attribute_02=>'N'\n,p_attribute_03=>'UPPER'", 1))
    return text


# ---------------------------------------------------------------------------------------------------------------------
# dialog 750102: LOV form LOV_XRAY_CNTNR_IMG_HANG (function CD01_DEL_CNTNR_IMG) - waiting X-ray images, tick, OK = status 9
# ---------------------------------------------------------------------------------------------------------------------
HANG_PAGE = 750102
HANG_SQL = """SELECT xci.ROWID AS row_id, xci.cntnr_mrk AS l_vc_cntnr_mrk, xci.mfst_nbr,
       FORMS_APX.HIJRI_TEXT(xci.mfst_dt) AS mfst_dt,
       (SELECT cg.rv_meaning FROM cg_ref_codes cg WHERE cg.rv_domain = 'MFST_TYPES'
           AND cg.rv_low_value = TO_CHAR(xci.mfst_type)) AS u_mfst_types_meaning,
       xci.cntnr_seq, TO_CHAR(xci.entry_date_time, :GREGORIAN_DATETIME_FORMAT) AS entry_date_time,
       xci.xray_scan_id, xci.cstms_ws_id
  FROM xray_cntnr_inspcts xci
 WHERE xci.rec_status_cd = 2"""
HANG_COLS = [('ROW_ID', 'ROW_ID', 'VARCHAR2', 'pk'), ('L_VC_CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2', 'col'),
             ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'col'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'col'),
             ('U_MFST_TYPES_MEANING', 'نوع المانفيست', 'VARCHAR2', 'col'), ('CNTNR_SEQ', 'م.حاوية', 'NUMBER', 'col'),
             ('ENTRY_DATE_TIME', 'وقت الفحص', 'VARCHAR2', 'col'), ('XRAY_SCAN_ID', 'رقم الفحص', 'VARCHAR2', 'col'),
             ('CSTMS_WS_ID', 'جهاز الفحص', 'VARCHAR2', 'col')]
HANG_COLLECT_JS = ("var v = apex.region('XRAY_CNTNRS_INSPCTS').widget().interactiveGrid('getViews', 'grid'); "
                   "$s('P750102_SELECTED', v.getSelectedRecords().map(function (r) { return v.model.getValue(r, 'ROW_ID'); }).join(':'));\n"
                   "apex.page.submit({request: 'PB_OK', showWait: true});")


def hang_dialog_page():
    pg, form = HANG_PAGE, 'LOV_XRAY_CNTNR_IMG_HANG'
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(form)), ('p_alias', q(form.replace('_', '-'))),
        ('p_page_mode', q('MODAL')), ('p_step_title', q('حذف صور الأشعة المعلقة')), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('600')),
        ('p_dialog_width', q('1100')), ('p_protection_level', q('C')),
        ('p_page_comment', src('%s.fmb (LOV form) called by SPSS7501 function CD01_DEL_CNTNR_IMG / spec D4' % form)),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: %s (CALL_FORM from SPSS7501)' % form))
    ck = k(pg, 'CTRL_BLK')
    A(hero_region(ck, 'حذف صور الأشعة المعلقة', 'CTRL_BLK', 10, '%s.CTRL_BLK (PB_OK, PB_CANCEL, select all)' % form))
    g = dict(key=k(pg, 'IG'), block='XRAY_CNTNRS_INSPCTS', title='صور الأشعة التي تنتظر نتيجة', seq=20, sql=HANG_SQL,
             uid='750102000000100', items='', cols=HANG_COLS,
             src='%s.XRAY_CNTNRS_INSPCTS (rec_status_cd 2; the tick SELECT_FLAG = row selector, PB_SELECT_ALL = header '
                 'checkbox; caller passes no P_CSTMS_WS_ID = every station - spec D14)' % form)
    grid = list_grid(pg, g, None, None)
    nid(g['key'] + ':col:APEX$ROW_SELECTOR', 2)
    sel = call('create_region_column', [('p_id', ref(g['key'] + ':col:APEX$ROW_SELECTOR')),
                                        ('p_name', q('APEX$ROW_SELECTOR')), ('p_item_type', q('NATIVE_ROW_SELECTOR')),
                                        ('p_display_sequence', '5'), ('p_attribute_01', q('Y')), ('p_attribute_02', q('Y')),
                                        ('p_attribute_03', q('N'))])
    grid.insert(1, sel)
    grid = [x.replace("p_select_first_row=>true", "p_select_first_row=>false") for x in grid]
    P_.extend(grid)
    A(page_item(pg, ck, 10, dict(name='P750102_SELECTED', kind='NATIVE_HIDDEN', value_protected='N',
                                 comment='Source: %s XRAY_CNTNRS_INSPCTS.SELECT_FLAG (ROWIDs of the ticked rows, ":" separated)' % form)))
    A(button(pg, '%d:btn:PB_OK' % pg, ck, 10, 'PB_OK', 'موافق', 'fa-check', 'cg-b-save', 'DEFINED_BY_DA',
             '%s.CTRL_BLK.PB_OK (COPY_SELECTED_VALUES: rec_status_cd 9 + activity 29)' % form))
    A(button(pg, '%d:btn:CANCEL' % pg, ck, 20, 'CANCEL', 'إلغاء', 'fa-times', 'cg-b-clear', 'DEFINED_BY_DA',
             '%s.CTRL_BLK.PB_CANCEL (EXIT_FORM)' % form))
    A(da(pg, 1, 'PB_OK WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:PB_OK' % pg), None, False,
         [dict(action='JS', code=HANG_COLLECT_JS)], '%s.CTRL_BLK.PB_OK.WHEN-BUTTON-PRESSED' % form))
    A(da(pg, 2, 'PB_CANCEL WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:CANCEL' % pg), None, False,
         [dict(action='NATIVE_DIALOG_CANCEL')], '%s.CTRL_BLK.PB_CANCEL.WHEN-BUTTON-PRESSED (EXIT_FORM)' % form))
    A(process('%d:proc:AS:PB_OK' % pg, 10, 'AFTER_SUBMIT', 'PB_OK WHEN-BUTTON-PRESSED',
              'SPSS7501.HANG_XRAY_IMAGES(P_ROW_IDS => :P750102_SELECTED, SSO_APP_USER => :SSO_APP_USER, '
              'P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, P_MESSAGE => :P750102_MESSAGE);',
              ":REQUEST = 'PB_OK'", '%s.CTRL_BLK.PB_OK.WHEN-BUTTON-PRESSED (PU COPY_SELECTED_VALUES)' % form))
    A(page_item(pg, ck, 20, dict(name='P750102_MESSAGE', kind='NATIVE_HIDDEN', value_protected='N',
                                 comment='Source: %s (message of PB_OK)' % form)))
    A(process('%d:proc:AS:Close Dialog' % pg, 90, 'AFTER_SUBMIT', 'Close Dialog', None, ":REQUEST = 'PB_OK'",
              '%s EXIT_FORM after PB_OK' % form, ptype='NATIVE_CLOSE_WINDOW', success='&P750102_MESSAGE.'))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%05d' % pg, '\n'.join(P_))



# dialog 750103: LOV form LOV_INSPCT_DEC_CNTNR (function DSP_DEC_CNTNR_LOV) - delivered items of the declaration whose
# container is sent for inspection; display only (the caller does not use :GLOBAL.PRCSD_ITEM_SEQ)
DEC_PAGE = 750103
DEC_SQL = """SELECT sdi.ROWID AS row_id, sdi.prcsd_item_seq, sdi.mfst_nbr, FORMS_APX.HIJRI_TEXT(sdi.mfst_dt) AS mfst_dt,
       vbi.cntnr_seq, l_vc.cntnr_mrk AS l_vc_cntnr_mrk, vbi.item_gds_desc AS vbi_item_gds_desc,
       l_cntt.cntnr_type AS l_cntt_cntnr_type
  FROM sea_dlvy_items sdi, vssl_bl_items vbi, vssl_cntnrs l_vc, cntnr_types l_cntt
 WHERE vbi.mfst_dt (+) = sdi.mfst_dt AND vbi.mfst_type (+) = sdi.mfst_type AND vbi.port_cd (+) = sdi.mfst_port_cd
   AND vbi.item_seq (+) = sdi.item_seq AND vbi.bl_seq (+) = sdi.bl_seq AND vbi.mfst_nbr (+) = sdi.mfst_nbr
   AND l_vc.port_cd (+) = vbi.port_cd AND l_vc.mfst_nbr (+) = vbi.mfst_nbr AND l_vc.mfst_type (+) = vbi.mfst_type
   AND l_vc.mfst_dt (+) = vbi.mfst_dt AND l_vc.cntnr_seq (+) = vbi.cntnr_seq
   AND l_cntt.cntnr_type_cd (+) = l_vc.cntnr_type_cd
   AND (EXISTS (SELECT NULL FROM sea_dlvy_orders sdo
                 WHERE sdo.port_cd = sdi.port_cd AND sdo.dcltn_isn = :P750103_P_DCLTN_ISN
                   AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt)
        OR :P750103_P_DCLTN_ISN IS NULL)
   AND (EXISTS (SELECT NULL FROM vssl_cntnr_inspcts ci
                 WHERE ci.port_cd = l_vc.port_cd AND ci.mfst_type = l_vc.mfst_type AND ci.mfst_nbr = l_vc.mfst_nbr
                   AND ci.mfst_dt = l_vc.mfst_dt AND ci.cntnr_seq = l_vc.cntnr_seq
                   AND ci.inspct_actn_cd = 0 AND ci.inspct_sta_cd = 1)
        OR sdi.mfst_dt IS NULL OR sdi.mfst_type IS NULL OR sdi.mfst_port_cd IS NULL OR sdi.item_seq IS NULL
        OR sdi.bl_seq IS NULL OR sdi.mfst_nbr IS NULL)"""
DEC_COLS = [('ROW_ID', 'ROW_ID', 'VARCHAR2', 'pk'), ('PRCSD_ITEM_SEQ', 'مسلسل', 'NUMBER', 'col'),
            ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'col'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'col'),
            ('CNTNR_SEQ', 'م.الحاوية', 'NUMBER', 'col'), ('L_VC_CNTNR_MRK', 'علامة الحاوية', 'VARCHAR2', 'col'),
            ('VBI_ITEM_GDS_DESC', 'وصف البضاعة', 'VARCHAR2', 'col'), ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2', 'col')]


def dec_dialog_page():
    pg, form = DEC_PAGE, 'LOV_INSPCT_DEC_CNTNR'
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(form)), ('p_alias', q(form.replace('_', '-'))),
        ('p_page_mode', q('MODAL')), ('p_step_title', q('قائمة فحص الحاويات')), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('600')),
        ('p_dialog_width', q('1100')), ('p_protection_level', q('C')),
        ('p_page_comment', src('%s.fmb (LOV form, display only) called by SPSS7501 function DSP_DEC_CNTNR_LOV' % form)),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: %s (CALL_FORM from SPSS7501 PU CALL_LOV_INSPCT_DEC_CNT)' % form))
    ck = k(pg, 'CTRL_BLK')
    A(hero_region(ck, 'قائمة فحص الحاويات', 'CTRL_BLK', 10, '%s.CTRL_BLK (PB_CANCEL; parameter P_DCLTN_ISN)' % form))
    g = dict(key=k(pg, 'IG'), block='DLVY_ITEMS', title='قائمة فحص الحاويات', seq=20, sql=DEC_SQL, uid='750103000000100',
             items='P750103_P_DCLTN_ISN', cols=DEC_COLS,
             src='%s.DLVY_ITEMS (SEA_DLVY_ITEMS + POST-QUERY CGFK$QRY_DLVY_ITEMS_SDI_VBI_FK as outer joins; ORDER BY '
                 'PRCSD_ITEM_SEQ = column sorting)' % form)
    P_.extend(list_grid(pg, g, None, None))
    A(page_item(pg, ck, 10, dict(name='P750103_P_DCLTN_ISN', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
                                 comment='Source: %s :PARAMETER.P_DCLTN_ISN (DCLTN_ITEMS.DCLTN_ISN of SPSS7501)' % form)))
    A(button(pg, '%d:btn:CANCEL' % pg, ck, 10, 'CANCEL', 'إغلاق', 'fa-times', 'cg-b-clear', 'DEFINED_BY_DA',
             '%s.CTRL_BLK.PB_CANCEL (EXIT_FORM); PB_OK only sets :GLOBAL.PRCSD_ITEM_SEQ, unused by SPSS7501' % form))
    A(da(pg, 1, 'PB_CANCEL WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:CANCEL' % pg), None, False,
         [dict(action='NATIVE_DIALOG_CANCEL')], '%s.CTRL_BLK.PB_CANCEL.WHEN-BUTTON-PRESSED (EXIT_FORM)' % form))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%05d' % pg, '\n'.join(P_))



# dialog 750104: LOV form LOV_PENDING_RSLTS (functions ADD_INTL_RSLT / ADD_INTL_RSLT_S, PU CALL_PENDING_RSLTS_LOV,
# P_PORT_TYPE = 1): the preliminary X-ray result sent to the second-level analyst (XRAY_PENDING_RESULTS). Control block
# CTR_BLK only; the parameters are read again from the container (SPSS7501.PENDING_RESULTS_PARAMETERS).
PEND_PAGE = 750104
PEND_CONFIRM = SAVE_CONFIRM   # STR.DISPARBMSG(18, 363, 'CONFIRM') of CHK_B4_SENDING_SEA (mode 3 only)
PEND_SEND_JS = ("var go = function () { apex.page.submit({request: 'BTN_SND', showWait: true}); }; "
                "if ($v('P750104_P_OPRTN_MODE') === '3') { apex.message.confirm('%s', function (ok) { if (ok) { go(); } }); } else { go(); }"
                % PEND_CONFIRM)


def pending_dialog_page():
    pg, form = PEND_PAGE, 'LOV_PENDING_RSLTS'
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(form)), ('p_alias', q(form.replace('_', '-'))),
        ('p_page_mode', q('MODAL')), ('p_step_title', q('قائمة الإختيار')), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('520')),
        ('p_dialog_width', q('900')), ('p_protection_level', q('C')),
        ('p_page_comment', src('%s.fmb (called form) opened by SPSS7501 functions ADD_INTL_RSLT / ADD_INTL_RSLT_S' % form)),
        ('p_last_upd_yyyymmddhh24miss', q('20261215000000'))],
        'Source: %s (CALL_FORM from SPSS7501 PU CALL_PENDING_RSLTS_LOV)' % form))
    ck = k(pg, 'CTR_BLK')
    A(hero_region(ck, 'تسجيل النتيجة المبدئية', 'CTR_BLK', 10,
                  '%s.CTR_BLK (control block; WINDOW_TITLE default قائمة الإختيار)' % form))
    items = [
        dict(name='P750104_P_PAGE_PK', kind='NATIVE_HIDDEN', value_protected='Y', protect='S', persistent=True,
             comment='Source: %s parameters P_PORT_CD / P_MFST_* / P_CNTNR_SEQ (the VSSL_CNTNRS ROWID of SPSS7501 P0_PAGE_PK)' % form),
        dict(name='P750104_P_OPRTN_MODE', kind='NATIVE_HIDDEN', value_protected='Y', protect='S', persistent=True,
             comment='Source: %s :PARAMETER.P_OPRTN_MODE (3 X-ray result / 4 supervisor)' % form),
        dict(name='P750104_P_WORK_MODE', kind='NATIVE_HIDDEN', value_protected='Y', protect='S', persistent=True,
             comment='Source: %s :PARAMETER.P_WORK_MODE (1 automatic / 2 manual)' % form),
        dict(name='P750104_RESULT_LIST', kind='NATIVE_HIDDEN', value_protected='Y', persistent=True,
             comment='Source: %s WHEN-NEW-FORM-INSTANCE populate_list_with_query RESULT_CD ... IN (...) of the mode' % form),
        dict(name='P750104_SEND_LABEL', kind='NATIVE_HIDDEN', value_protected='Y', persistent=True,
             comment="Source: %s WHEN-NEW-FORM-INSTANCE set_item_property('BTN_SND', label, ...)" % form),
        dict(name='P750104_REINSPECT_LOCKED', kind='NATIVE_HIDDEN', value_protected='Y', persistent=True, default='N',
             comment="Source: %s WHEN-NEW-FORM-INSTANCE Make_Field_Entrable('REINSPCT_RSNS', FALSE)" % form),
        dict(name='P750104_MESSAGE', kind='NATIVE_HIDDEN', value_protected='N',
             comment='Source: %s STR.DISPALERT texts of BTN_SND (success message of Close Dialog)' % form),
        dict(name='P750104_RESULT_CD', kind='NATIVE_SELECT_LIST', label='النتيجة', lov='LOV_PENDING_RESULTS', req=True,
             span=6, newline=True, comment='Source: %s.CTR_BLK.RESULT_CD (list item, values of the mode)' % form),
        dict(name='P750104_REINSPCT_RSNS', kind='NATIVE_SELECT_LIST', label='سبب أعادة الفحص',
             lov='LOV_REINSPECTION_REASONS', span=6, newline=True,
             comment='Source: %s.CTR_BLK.REINSPCT_RSNS (list item CG_REF_CODES REINSPCT_RSNS; locked by DA REINSPCT_RSNS LOCK)' % form),
        dict(name='P750104_REMARKS', kind='NATIVE_TEXT_FIELD', label='ملاحظات للمشغل', maxlen=200, span=12, newline=True,
             comment='Source: %s.CTR_BLK.REMARKS (INSPCT_RMRKS of the request)' % form),
        dict(name='P750104_INTRNL_INSPCT_REMARKS', kind='NATIVE_TEXT_FIELD', label='ملاحظات داخلية', maxlen=200, span=12,
             newline=True, comment='Source: %s.CTR_BLK.INTRNL_INSPCT_REMARKS (required with REMARKS in mode 4)' % form),
    ]
    for i, it in enumerate(items, 1):
        A(page_item(pg, ck, i * 10, it))
    A(button(pg, '%d:btn:BTN_SND' % pg, ck, 10, 'BTN_SND', '&P750104_SEND_LABEL.', 'fa-send', 'cg-b-save', 'DEFINED_BY_DA',
             '%s.CTR_BLK.BTN_SND (SEND_RESULT_APPROVAL / SEND_RESULT_APPR_SPRVISR)' % form))
    A(button(pg, '%d:btn:CANCEL' % pg, ck, 20, 'CANCEL', 'إلغاء', 'fa-times', 'cg-b-clear', 'DEFINED_BY_DA',
             '%s.CTRL_BLK.PB_CANCEL (EXIT_FORM)' % form))
    A(da(pg, 1, 'REINSPCT_RSNS LOCK', 'ready', None, ('SERVER', ":P750104_REINSPECT_LOCKED = 'Y'"), True,
         [dict(action='LOCK', items='P750104_REINSPCT_RSNS')],
         "%s WHEN-NEW-FORM-INSTANCE Make_Field_Entrable('REINSPCT_RSNS', FALSE) (mode 4 / no declaration; locked, still submitted)" % form))
    A(da(pg, 2, 'RESULT_CD WHEN-LIST-CHANGED', 'change', ('ITEM', 'P750104_RESULT_CD'), None, False,
         [dict(action='UNLOCK', items='P750104_REINSPCT_RSNS'),
          dict(action='JS', code="if ($v('P750104_RESULT_CD') !== '4') { $s('P750104_REINSPCT_RSNS', ''); }")],
         '%s.CTR_BLK.RESULT_CD.WHEN-LIST-CHANGED / WHEN-VALIDATE-ITEM (P_PORT_TYPE 1: REINSPCT_RSNS enterable, '
         'cleared unless the result is 4)' % form))
    A(da(pg, 3, 'BTN_SND WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:BTN_SND' % pg), None, False,
         [dict(action='JS', code=PEND_SEND_JS)],
         '%s.CTR_BLK.BTN_SND.WHEN-BUTTON-PRESSED (confirm 18-363 of CHK_B4_SENDING_SEA in mode 3, then submit)' % form))
    A(da(pg, 4, 'PB_CANCEL WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:CANCEL' % pg), None, False,
         [dict(action='NATIVE_DIALOG_CANCEL')], '%s.CTRL_BLK.PB_CANCEL.WHEN-BUTTON-PRESSED (EXIT_FORM)' % form))
    A(process('%d:proc:BH:WHEN-NEW-FORM-INSTANCE' % pg, 10, 'BEFORE_HEADER', 'WHEN-NEW-FORM-INSTANCE',
              'SPSS7501.PENDING_RESULTS_PARAMETERS(P_PAGE_PK => :P750104_P_PAGE_PK, P_OPRTN_MODE => :P750104_P_OPRTN_MODE, '
              'P_RESULT_LIST => :P750104_RESULT_LIST, P_SEND_LABEL => :P750104_SEND_LABEL, '
              'P_REINSPECT_LOCKED => :P750104_REINSPECT_LOCKED);',
              ':P750104_P_PAGE_PK IS NOT NULL',
              '%s FORM.WHEN-NEW-FORM-INSTANCE (result list / BTN_SND label / REINSPCT_RSNS of the mode)' % form))
    A(process('%d:proc:AS:BTN_SND' % pg, 10, 'AFTER_SUBMIT', 'BTN_SND WHEN-BUTTON-PRESSED',
              'SPSS7501.SEND_PENDING_RESULT(P_PAGE_PK => :P750104_P_PAGE_PK, P_OPRTN_MODE => :P750104_P_OPRTN_MODE, '
              'P_WORK_MODE => :P750104_P_WORK_MODE, P_RESULT_CD => :P750104_RESULT_CD, '
              'P_REINSPCT_RSNS => :P750104_REINSPCT_RSNS, P_REMARKS => :P750104_REMARKS, '
              'P_INTRNL_INSPCT_REMARKS => :P750104_INTRNL_INSPCT_REMARKS, P_SEARCH_CNTNR => :P7501_SEARCH_CNTNR, '
              'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID, '
              'P_MESSAGE => :P750104_MESSAGE);',
              ":REQUEST = 'BTN_SND'", '%s.CTR_BLK.BTN_SND.WHEN-BUTTON-PRESSED' % form))
    A(process('%d:proc:AS:Close Dialog' % pg, 90, 'AFTER_SUBMIT', 'Close Dialog', None, ":REQUEST = 'BTN_SND'",
              '%s CHK_AFTER_SENDING_SEA (:GLOBAL.PENDING_RSLT := 1; EXIT_FORM)' % form, ptype='NATIVE_CLOSE_WINDOW',
              success='&P750104_MESSAGE.'))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%05d' % pg, '\n'.join(P_))



# dialog 750105: called form ocr_SPSS01 (function SHOW_OCR, PU UPDATE_CNTNR_MRK; Customs setting NEW_OCR_IMG = 1): the OCR
# readings of today not yet scanned (or the one image of the container); the user ticks USED_FLAG on the wrong reading and
# MANUAL_CNTNR_MRK becomes the container mark searched in SPSS7501. Block OCR_CNTNR_IMAGES: 8 rows, update / query only.
OCR_PAGE = 750105
OCR_SQL = """SELECT oci.ROWID AS row_id, oci.ocr_id_nbr, oci.cntnr_mrk, oci.ocr_image_file_name, oci.ocr_image_path,
       oci.manual_cntnr_mrk, TO_CHAR(NVL(oci.used_flag, 2)) AS used_flag, oci.notes
  FROM ocr_cntnr_images oci
 WHERE (oci.ocr_cntnr_image_isn = :P750105_P_OCR_CNTNR_IMAGE_ISN AND :P750105_P_OCR_CNTNR_IMAGE_ISN IS NOT NULL)
    OR (NVL(oci.used_flag, 2) = 2 AND oci.xray_scan_id IS NULL AND TRUNC(oci.entry_date_time) = TRUNC(SYSDATE)
        AND :P750105_P_OCR_CNTNR_IMAGE_ISN IS NULL)"""


def ocr_dialog_page():
    pg, form = OCR_PAGE, 'OCR_SPSS01'
    P_ = []
    A = P_.append
    S_ = 'Source: %s.OCR_CNTNR_IMAGES.' % form
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(form)), ('p_alias', q(form.replace('_', '-'))),
        ('p_page_mode', q('MODAL')), ('p_step_title', q('التعديل على رقم الحاوية')), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('640')),
        ('p_dialog_width', q('1300')), ('p_protection_level', q('C')),
        ('p_page_comment', src('%s.fmb (called form, update / query) opened by SPSS7501 function SHOW_OCR' % form)),
        ('p_last_upd_yyyymmddhh24miss', q('20261215000000'))],
        'Source: %s (CALL_FORM from SPSS7501 PU UPDATE_CNTNR_MRK)' % form))
    ck = k(pg, 'CTRL_BLK')
    A(hero_region(ck, 'التعديل على رقم الحاوية', 'CTRL_BLK', 10,
                  '%s parameters P_MANUAL_CNTNR_MRK / P_OCR_CNTNR_IMAGE_ISN and the toolbar SAVE / EXIT' % form))
    rk = k(pg, 'OCR_CNTNR_IMAGES')
    nid(rk, 1)
    A(call('create_page_plug', [
        ('p_id', ref(rk)), ('p_plug_name', q('صور قراءة أرقام الحاويات')), ('p_region_name', q('OCR_CNTNR_IMAGES')),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', '20'), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(OCR_SQL)), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_ajax_items_to_submit', q('P750105_P_OCR_CNTNR_IMAGE_ISN')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_comment', src('%s.OCR_CNTNR_IMAGES (OCR_CNTNR_IMAGES, 8 rows, update / query; WHERE of the block; key '
                               'mode ROWID; image item IMAGE_OCR_IMAGE not converted, spec D1)' % form))]))
    cols = [
        dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (key)'),
        dict(name='OCR_ID_NBR', kind='OUTPUT', data_type='VARCHAR2', heading='رقم فحص الصورة', maxlen=100,
             comment=S_ + 'OCR_ID_NBR (Update Allowed = No)'),
        dict(name='CNTNR_MRK', kind='OUTPUT', data_type='VARCHAR2', heading='رقم الحاوية', maxlen=25,
             comment=S_ + 'CNTNR_MRK (OCR reading; Update Allowed = No)'),
        dict(name='OCR_IMAGE_FILE_NAME', kind='OUTPUT', data_type='VARCHAR2', heading='اسم ملف الصورة', maxlen=100,
             comment=S_ + 'OCR_IMAGE_FILE_NAME (Update Allowed = No)'),
        dict(name='OCR_IMAGE_PATH', kind='OUTPUT', data_type='VARCHAR2', heading='مسار الصورة', maxlen=150,
             comment=S_ + 'OCR_IMAGE_PATH (Update Allowed = No; READ_IMAGE_FILE of path + file name, spec D1)'),
        dict(name='USED_FLAG', kind='SELECT', data_type='VARCHAR2', heading='تعديل', lov='LOV_OCR_USED_FLAG', default='2',
             comment=S_ + 'USED_FLAG (check box 1 / 2, Initial Value 2; Select List, spec D2)'),
        dict(name='MANUAL_CNTNR_MRK', kind='OUTPUT', data_type='VARCHAR2', heading='رقم الحاوية الصحيحة', maxlen=25,
             comment=S_ + 'MANUAL_CNTNR_MRK (display item, set by USED_FLAG WHEN-CHECKBOX-CHANGED)'),
        dict(name='NOTES', kind='TEXT', data_type='VARCHAR2', heading='ملاحظات', maxlen=250,
             comment=S_ + 'NOTES (required with USED_FLAG 1 in PRE-UPDATE)'),
    ]
    P_.extend(grid_row_columns(rk))
    for i, c in enumerate(cols):
        A(grid_column(rk, c, (i + 3) * 10))
    P_.extend(editable_grid(rk, '750105000000100', 'u', [c['name'] for c in cols], ['ROW_ID'],
                            'لا توجد صور', 8))
    for i, it in enumerate([
            dict(name='P750105_P_MANUAL_CNTNR_MRK', kind='NATIVE_HIDDEN', value_protected='Y', protect='S', persistent=True,
                 comment='Source: %s :PARAMETER.P_MANUAL_CNTNR_MRK (SPSS7501 SEARCH_BLK.SEARCH_CNTNR)' % form),
            dict(name='P750105_P_OCR_CNTNR_IMAGE_ISN', kind='NATIVE_HIDDEN', value_protected='Y', protect='S', persistent=True,
                 comment='Source: %s :PARAMETER.P_OCR_CNTNR_IMAGE_ISN (image of the container today, else all of today)' % form)], 1):
        A(page_item(pg, ck, i * 10, it))
    A(button(pg, '%d:btn:SAVE' % pg, ck, 10, 'SAVE', 'حفظ', 'fa-save', 'cg-b-save', 'DEFINED_BY_DA',
             '%s TOOLBAR.SAVE (KEY-F5 COMMIT)' % form))
    A(button(pg, '%d:btn:CANCEL' % pg, ck, 20, 'CANCEL', 'خروج', 'fa-times', 'cg-b-clear', 'DEFINED_BY_DA',
             '%s TOOLBAR.EXIT (KEY-EXIT EXIT_FORM)' % form))
    A(da(pg, 1, 'OCR_CNTNR_IMAGES USED_FLAG WHEN-CHECKBOX-CHANGED', 'change', ('COLUMN', rk, 'USED_FLAG'), None, False,
         [native('SPSS7501.USED_FLAG_CHECKBOX_CHANGED(USED_FLAG => :USED_FLAG, '
                 'P_MANUAL_CNTNR_MRK => :P750105_P_MANUAL_CNTNR_MRK, MANUAL_CNTNR_MRK => :MANUAL_CNTNR_MRK);',
                 ['USED_FLAG', 'P750105_P_MANUAL_CNTNR_MRK'], ['MANUAL_CNTNR_MRK'])],
         '%s.OCR_CNTNR_IMAGES.USED_FLAG.WHEN-CHECKBOX-CHANGED' % form))
    A(da(pg, 2, 'SAVE WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:SAVE' % pg), None, False,
         [dict(action='SUBMIT', request='SAVE')], '%s KEY-F5 (COMMIT)' % form))
    A(da(pg, 3, 'EXIT WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:CANCEL' % pg), None, False,
         [dict(action='NATIVE_DIALOG_CANCEL')], '%s KEY-EXIT (EXIT_FORM)' % form))
    A(process('%d:proc:AS:OCR_CNTNR_IMAGES SAVE_ROW' % pg, 10, 'AFTER_SUBMIT', 'OCR_CNTNR_IMAGES SAVE_ROW', None,
              ":REQUEST = 'SAVE'", '%s.OCR_CNTNR_IMAGES PRE-UPDATE + update (PL/SQL code)' % form,
              ptype='NATIVE_IG_DML', region=rk,
              extra=[('p_attribute_01', q('PLSQL_CODE')),
                     ('p_attribute_04', lit('SPSS7501.OCR_CNTNR_IMAGES_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, '
                                            'ROW_ID => :ROW_ID, USED_FLAG => :USED_FLAG, NOTES => :NOTES, '
                                            'P_MANUAL_CNTNR_MRK => :P750105_P_MANUAL_CNTNR_MRK, '
                                            'SSO_APP_USER => :SSO_APP_USER);')),
                     ('p_attribute_05', q('Y')), ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))]))
    A(process('%d:proc:AS:Close Dialog' % pg, 90, 'AFTER_SUBMIT', 'Close Dialog', None, ":REQUEST = 'SAVE'",
              '%s COMMIT, then back to SPSS7501 (spec D4)' % form, ptype='NATIVE_CLOSE_WINDOW', success=SAVED))
    A(hide_toolbar(pg, 30))
    return block('application/pages/page_%05d' % pg, '\n'.join(P_))


# search page 750101 SPSS7501_SEARCH (user decision 2026-12-13): containers sent for inspection in the user's port (a
# VSSL_CNTNR_INSPCTS row, its last action shown); Forms has no search screen - the row link puts the mark in
# SEARCH_CNTNR and the page runs SEARCH_CNTNR KEY-NEXT-ITEM, so every Forms check still applies. No ORDER BY (rule 3c).
PG_SEARCH = 750101


def _decode(column, lov):
    values = dict((n, v) for n, v, s in STATIC_LOVS)[lov]
    return 'DECODE(%s, %s)' % (column, ', '.join("%s, '%s'" % (v, n) for n, v in values))


# three lists in one page (user request 2026-12-14: no search Popup LOVs on page 7501):
#   1 the containers inspected in the period in the user's port (search page of 2026-12-13);
#   2 LOV form LOV_CNTNRS_INSP: the containers of the caller's declaration sent for inspection (only with a declaration);
#   3 LOV form LOV_XRAY_CNTNRS: the X-ray images waiting for a result on the station (automatic work mode only).
_VC_JOIN = ('vc.port_cd = {a}.port_cd AND vc.mfst_type = {a}.mfst_type AND vc.mfst_nbr = {a}.mfst_nbr '
            'AND vc.mfst_dt = {a}.mfst_dt AND vc.cntnr_seq = {a}.cntnr_seq')
SEARCH_SQL = '\n'.join([
    '-- one search text over the shown columns (rule 3b); no ORDER BY (rule 3c)',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vc.ROWID), '+/', '-_') AS row_id,   -- URL-safe ROWID of VSSL_CNTNRS: a '+' in f?p arrives as a space",
    "               'فحص في الفترة' AS list_name, vc.cntnr_mrk, vc.mfst_nbr, TO_CHAR(vc.mfst_dt, :HIJRI_DATE_FORMAT) AS mfst_dt,",
    '               vc.cntnr_seq, ci.inspct_actn_seq, TO_CHAR(ci.inspct_actn_date, :HIJRI_DATE_FORMAT) AS inspct_actn_date,',
    '               ' + _decode('ci.inspct_actn_cd', 'LOV_INSPECTION_ACTIONS') + ' AS inspct_actn,',
    '               ' + _decode('ci.inspct_result_cd', 'LOV_INSPECTION_RESULTS') + ' AS inspct_result,',
    '               NULL AS xray_scan_id, NULL AS cstms_ws_id',
    '          FROM vssl_cntnr_inspcts ci, vssl_cntnrs vc',
    '         WHERE ci.port_cd = :P_CURR_PORT_CD',
    '           AND ci.inspct_actn_date >= (SELECT FORMS_APX.HIJRI_TEXT_TO_DATE(:P750101_FROM_DATE) FROM dual)',
    '           AND ci.inspct_actn_date < (SELECT FORMS_APX.HIJRI_TEXT_TO_DATE(:P750101_TO_DATE) + 1 FROM dual)',
    '           AND NOT EXISTS (SELECT 1 FROM vssl_cntnr_inspcts l   -- the last action of the container',
    '                            WHERE l.port_cd = ci.port_cd AND l.mfst_type = ci.mfst_type AND l.mfst_nbr = ci.mfst_nbr',
    '                              AND l.mfst_dt = ci.mfst_dt AND l.cntnr_seq = ci.cntnr_seq',
    '                              AND l.inspct_actn_seq > ci.inspct_actn_seq)',
    '           AND ' + _VC_JOIN.format(a='ci'),
    '        UNION ALL',
    "        SELECT TRANSLATE(ROWIDTOCHAR(vc.ROWID), '+/', '-_'), 'حاويات البيان المحالة للفحص', vc.cntnr_mrk, vc.mfst_nbr, TO_CHAR(vc.mfst_dt, :HIJRI_DATE_FORMAT),",
    '               vc.cntnr_seq, vci.inspct_actn_seq, TO_CHAR(vci.inspct_actn_date, :HIJRI_DATE_FORMAT),',
    '               ' + _decode('vci.inspct_actn_cd', 'LOV_INSPECTION_ACTIONS') + ',',
    '               ' + _decode('vci.inspct_result_cd', 'LOV_INSPECTION_RESULTS') + ', NULL, NULL',
    '          FROM vssl_cntnr_inspcts vci, vssl_cntnrs vc',
    '         WHERE :P750101_DCLTN_ISN IS NOT NULL   -- LOV_CNTNRS_INSP: only for the declaration of the caller',
    '           AND ' + _VC_JOIN.format(a='vci'),
    '           AND ((vci.inspct_actn_cd = 5 AND vci.inspct_result_cd = 8',
    '                 AND (vci.dcltn_isn = :P750101_DCLTN_ISN OR vci.dcltn_isn IS NULL))',
    '                OR (vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 2))',
    '           AND (vci.port_cd, vci.mfst_type, vci.mfst_nbr, vci.mfst_dt, vci.cntnr_seq) IN (',
    '               SELECT c.port_cd, c.mfst_type, c.mfst_nbr, c.mfst_dt, c.cntnr_seq',
    '                 FROM sea_dlvy_orders o, sea_dlvy_items i, vssl_bl_items bi, vssl_cntnrs c',
    '                WHERE o.port_cd = :P750101_PORT_CD AND o.dcltn_isn = :P750101_DCLTN_ISN',
    '                  AND o.port_cd = i.port_cd AND o.shpg_agnt_nbr = i.shpg_agnt_nbr AND o.do_nbr = i.do_nbr',
    '                  AND o.do_iss_dt = i.do_iss_dt AND i.mfst_port_cd = bi.port_cd AND i.mfst_type = bi.mfst_type',
    '                  AND i.mfst_nbr = bi.mfst_nbr AND i.mfst_dt = bi.mfst_dt AND i.bl_seq = bi.bl_seq',
    '                  AND i.item_seq = bi.item_seq AND bi.port_cd = c.port_cd AND bi.mfst_type = c.mfst_type',
    '                  AND bi.mfst_nbr = c.mfst_nbr AND bi.mfst_dt = c.mfst_dt AND bi.cntnr_seq = c.cntnr_seq',
    '               UNION ALL',
    '               SELECT c.port_cd, c.mfst_type, c.mfst_nbr, c.mfst_dt, c.cntnr_seq',
    '                 FROM vssl_bl_items bi, vssl_bls b, vssl_cntnrs c',
    '                WHERE b.port_cd = :P750101_PORT_CD AND b.dcltn_isn = :P750101_DCLTN_ISN',
    '                  AND bi.port_cd = b.port_cd AND bi.mfst_nbr = b.mfst_nbr AND bi.mfst_type = b.mfst_type',
    '                  AND bi.mfst_dt = b.mfst_dt AND bi.bl_seq = b.bl_seq AND bi.cntnr_seq IS NOT NULL',
    '                  AND bi.port_cd = c.port_cd AND bi.mfst_type = c.mfst_type AND bi.mfst_nbr = c.mfst_nbr',
    '                  AND bi.mfst_dt = c.mfst_dt AND bi.cntnr_seq = c.cntnr_seq)',
    '        UNION ALL',
    "        SELECT TRANSLATE(ROWIDTOCHAR(vc.ROWID), '+/', '-_'), 'تنتظر نتيجة الأشعة على الجهاز', vc.cntnr_mrk, x.mfst_nbr, TO_CHAR(x.mfst_dt, :HIJRI_DATE_FORMAT),",
    '               x.cntnr_seq, NULL, TO_CHAR(x.entry_date_time, :GREGORIAN_DATETIME_FORMAT), NULL, NULL,',
    '               x.xray_scan_id, x.cstms_ws_id',
    '          FROM xray_cntnr_inspcts x, vssl_cntnrs vc',
    "         WHERE :P750101_WORK_MODE = '1'   -- LOV_XRAY_CNTNRS: automatic work mode only",
    '           AND ' + _VC_JOIN.format(a='x'),
    '           AND (x.cstms_ws_id = :P750101_WS_ID OR :P750101_WS_ID IS NULL)',
    '           AND (x.rec_status_cd = :P750101_REC_STATUS OR :P750101_REC_STATUS IS NULL)) x',
    " WHERE (:P750101_SEARCH IS NULL OR INSTR(UPPER(x.list_name || '|' || x.cntnr_mrk || '|' || x.mfst_nbr || '|' ||",
    "                   x.mfst_dt || '|' || x.inspct_actn || '|' || x.inspct_result || '|' || x.xray_scan_id),",
    '                   UPPER(TRIM(:P750101_SEARCH))) > 0)'])

SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'),
    ('LIST_NAME', 'القائمة', 'VARCHAR2', 'text'),
    ('CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2', 'link'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'text'),
    ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'), ('CNTNR_SEQ', 'م.حاوية', 'NUMBER', 'text'),
    ('INSPCT_ACTN_SEQ', 'مسلسل آخر عملية', 'NUMBER', 'text'), ('INSPCT_ACTN_DATE', 'تاريخ العملية / الفحص', 'VARCHAR2', 'text'),
    ('INSPCT_ACTN', 'العملية', 'VARCHAR2', 'text'), ('INSPCT_RESULT', 'النتيجة', 'VARCHAR2', 'text'),
    ('XRAY_SCAN_ID', 'رقم الفحص', 'VARCHAR2', 'text'), ('CSTMS_WS_ID', 'جهاز الفحص', 'VARCHAR2', 'text')]

# the link returns the ROWID of the container in P0_PAGE_PK (user request 2026-12-15: rowid invalid) and the mark in
# SEARCH_CNTNR; no cache clear, so the mode items of page 7501 keep their session state; P0_PAGE_PK CHECK decodes it
SEARCH_LINK = 'f?p=&APP_ID.:7501:&SESSION.:SEARCH_LINK:&DEBUG.::P0_PAGE_PK,P7501_SEARCH_CNTNR:&ROW_ID.,&CNTNR_MRK.'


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
        ('p_page_comment', src('SPSS7501 containers sent for inspection in the port of the user (user decision 2026-12-13; Forms has no search screen) / spec')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('الحاويات المحالة للفحص')),
        ('p_region_name', q('VC_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('VC search criteria as one search text / spec'))]))
    g = dict(key='%d:plug:IG' % pg, block='VC_SEARCH', title='الحاويات', seq=20, uid='750101000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL, items='P750101_SEARCH,P750101_FROM_DATE,P750101_TO_DATE,P750101_DCLTN_ISN,P750101_PORT_CD,P750101_WORK_MODE,P750101_WS_ID,P750101_REC_STATUS', cols=SEARCH_COLUMNS,
             src='VSSL_CNTNRS + last VSSL_CNTNR_INSPCTS row, port P_CURR_PORT_CD; one search text over all columns')
    P_.extend(list_grid(pg, g, None, SEARCH_LINK, search=True))
    A(page_item(pg, crit, 10, dict(
        name='P750101_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: VC search criteria (container mark, manifest, last action) as one text')))
    for seq, name, label in [(12, 'FROM_DATE', 'من تاريخ فحص'), (14, 'TO_DATE', 'إلى تاريخ فحص')]:
        A(page_item(pg, crit, seq, dict(
            name='P750101_%s' % name, kind='NATIVE_TEXT_FIELD', label=label, hijri=True, span=2, newline=False, persistent=True,
            comment='Source: inspection period of the search (last action date; default today - 30 .. today, '
                    'as LOV_CNTNR_DATA_CMPLT) - the whole table filled TEMP (ORA-01652, user report 2026-12-13)')))
    for seq, name, s in [(20, 'DCLTN_ISN', ':PARAMETER.P_DCLTN_ISN of SPSS7501 (list 2, LOV_CNTNRS_INSP)'),
                         (21, 'PORT_CD', ':PARAMETER.P_PORT_CD of SPSS7501 (list 2)'),
                         (22, 'WORK_MODE', ':PARAMETER.P_WORK_MODE of SPSS7501 (list 3 only in the automatic mode 1)'),
                         (23, 'WS_ID', ':PARAMETER.P_WS_ID2 of SPSS7501 (list 3, LOV_XRAY_CNTNRS P_CSTMS_WS_ID)'),
                         (24, 'REC_STATUS', 'V_REC_STATUS_CD of PU CALL_LOV_XRAY_CNTNR (list 3)')]:
        A(page_item(pg, crit, seq, dict(name='P750101_%s' % name, kind='NATIVE_HIDDEN', value_protected='Y',
                                        persistent=True, comment='Source: ' + s)))
    A(process('%d:proc:BH:PERIOD' % pg, 20, 'BEFORE_HEADER', 'INSPECTION PERIOD',
              ':P750101_FROM_DATE := NVL(:P750101_FROM_DATE, SPSS7501.INSPECTION_PERIOD_START); '
              ':P750101_TO_DATE := NVL(:P750101_TO_DATE, FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE)); '
              ':P750101_DCLTN_ISN := :P7501_P_DCLTN_ISN; :P750101_PORT_CD := :P7501_P_PORT_CD; '
              ':P750101_WORK_MODE := :P7501_P_WORK_MODE; :P750101_WS_ID := :P7501_XRAY_WS_ID2; '
              ':P750101_REC_STATUS := :P7501_XRAY_REC_STATUS;',
              None, 'default inspection period of the search page (LOV_CNTNR_DATA_CMPLT WHEN-NEW-FORM-INSTANCE)'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'refresh of the list'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS7501 %s / spec' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'VC_SEARCH EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P750101_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'VC_SEARCH KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P750101_SEARCH'))], refresh],
             'VC_SEARCH new search criteria / spec 3')]:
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
    W(hang_dialog_page())
    W(dec_dialog_page())
    W(pending_dialog_page())
    W(ocr_dialog_page())
    W(search_page_block())
    W('''prompt --application/end_environment
begin
wwv_flow_api.component_end;
end;
/
set verify on feedback on define on
prompt  ...done
''')
    text = item_attributes('\n'.join(out))
    text = lock_items.fix(text) if hasattr(lock_items, 'fix') else text
    text = never_process.fix(ig_sort.fix(search_page.fix(client_condition.fix(items_to_submit.fix(readonly_text.fix(text))))))
    text = tabs_container.fix(text)
    text = ig_column_action.fix(text)
    text = static_ids.fix(ig_popup_lov.fix(text))
    # text = inline_help(text)   # D13 withdrawn by the user 2026-12-13: no Inline Help Text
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
