# -*- coding: utf-8 -*-
"""
gen_apex_spss9205.py - step 04: APEX 21.2 component export of SPSS9205 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard; report screen as the approved standard 13-b / 13-c.

Form SPSS9205 (report parameter form of SPSS9205.rdf, short report of the delivery orders whose key was changed
by a customs support letter: SEA_DLVY_ORDERS_JN rows filtered by letter port / title / number / date or period / user,
manifest type / number / date, shipping agent / DO number / DO date, new or old key JN_OLDKEY): control block
CALLING_PARAMETERS + REP.Run_Product. Page 9205 = hero + static region CALLING_PARAMETERS; page 0 shows PRINT, CLEAR,
BACK only (P9205_REPORT). PRINT -> DA REPORT_PRINT -> SPSS9205.PRINT_CHECK_VAL returns the ardpdf link of SPSS9205_ARD
(plsql/SPSS9205, scripts/gen_ard_spss_reports.py). No search page, no DML. Clone of gen_apex_spss9204.py; LOV forms
REP_LOV_SD_PORTS (2x), LOV_SUPP_TITLES, LOV_USER, LOV_VSSL_MFSTS, LOV_SHPG_AGNTS, LOV_SEA_DLVY_ORDERS -> Popup LOVs on
LOV_APX functions (LOV_APX 059 unchanged: LOV_SEA_DELIVERY_ORDERS of SPSS8250).

Design: analysis/SPSS9205/SPSS9205_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS9205/f345_spss9205.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS9205/step04/uncertain.json parameters f345 does not show

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss9205.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS9205'
PG = 9205
PI = 'P9205_'
SHARED_BASE = 89205                # SPSS forms: 8 + form number
TITLE = 'تقرير مختصر عن البوالص المفتحات بالجمرك'   # :PARAMETER.P_MODULE_NAME of the form

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS9205_SUPP_TITLES', lov_apx.call('LOV_SUPP_TITLES'),
     [('D', 'رمز الجهة', 'NUMBER'), ('SUPP_TITLE_NM', 'جهة الخطاب', 'VARCHAR2')],
     'CALLING_PARAMETERS.SUPP_TITLE_CD.KEY-LISTVAL / P_LOV_SUPP_TITLES -> LOV form LOV_SUPP_TITLES '
     '(:GLOBAL.SUPP_TITLE_NM = Additional Output)'),
    ('SPSS9205_USERS', lov_apx.call('LOV_USER', P_PORT_ITEM='P9205_P_PORT_CD', P_DEFAULT_PORT_ITEM='P_CURR_PORT_CD'),
     [('D', 'رمز المستخدم', 'VARCHAR2'), ('USR_ANAME', 'الاسم العربي', 'VARCHAR2')],
     'CALLING_PARAMETERS.USER_ID.KEY-LISTVAL / BUT1 -> PU LOV_USER (LOV form LOV_USER, PORT_CD = :P_PORT_CD; '
     ':GLOBAL.USR_ANAME = Additional Output; bound to P9205_P_PORT_CD, else P_CURR_PORT_CD)'),
    ('SPSS9205_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P9205_P_PORT_CD',
                                               P_MFST_TYPE_ITEM='P9205_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'السنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'),
      ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'CALLING_PARAMETERS.MFST_NBR.KEY-LISTVAL / MFST_LOV_BUT -> PU SHOW_MNFST_LOV (LOV form LOV_VSSL_MFSTS: '
     'P_MFST_NBR, P_MFST_TYPE, P_PORT_CD; :GLOBAL.MFST_DT = Additional Output)'),
    ('SPSS9205_DELIVERY_ORDERS', lov_apx.call('LOV_SEA_DELIVERY_ORDERS', P_PORT_ITEM='P9205_P_PORT_CD',
                                              P_DEFAULT_PORT_ITEM='P_CURR_PORT_CD', P_AGENT_ITEM='P9205_SHPG_AGNT_NBR'),
     [('D', 'إذن التسليم', 'NUMBER'), ('DO_ISS_DT', 'تاريخه', 'VARCHAR2'), ('OWNER_NAME', 'اسم مالك البوليصة', 'VARCHAR2'),
      ('SHPG_AGNT_NBR', 'الوكيل', 'NUMBER'), ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2')],
     'CALLING_PARAMETERS.DO_NBR.KEY-LISTVAL / DO_LOV_BUT -> PU CALL_DO_LOV (LOV form LOV_SEA_DLVY_ORDERS, P_PORT_CD, '
     'P_SHPG_AGNT = :SHPG_AGNT_NBR, P_DO_NBR; :GLOBAL.DO_ISS_DT = Additional Output; LOV_APX function of SPSS8250, '
     'agent required - spec D4)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_MFST_TYPES', 'LOV_SHPG_AGNTS']

MESSAGES = []   # no table written: no constraint message

# ----------------------------------------------------------------------------- page 9205
R_HERO, R_PARAMS = '9205:plug:HERO', '9205:plug:CALLING_PARAMETERS'
S = 'Source: SPSS9205.CALLING_PARAMETERS.'

PARAM_ITEMS = [   # Forms navigation order (canvas CG$PAGE_1)
    dict(name='P9205_P_PORT_CD', kind='NATIVE_POPUP_LOV', label='رمز الجمرك', lov='LOV_SD_PORTS', maxlen=4, span=3,
         outputs='PORT_NAME:P9205_P_PORT_NAME',
         comment=S + 'P_PORT_CD (P_LOV_PORT / KEY-LISTVAL -> REP_LOV_SD_PORTS = Popup LOV, name = Additional Output; '
                     'hidden outside head office - WHEN-NEW-FORM-INSTANCE; port of the user / manifest / DO LOVs, spec D2)'),
    dict(name='P9205_P_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم الجمرك', newline=False, span=9,
         comment=S + 'P_PORT_NAME (not enterable; :GLOBAL.PORT_NAME of REP_LOV_SD_PORTS)'),
    dict(name='P9205_START_DT', kind='NATIVE_TEXT_FIELD', label='من تاريخ', maxlen=10, span=3, hijri=True,
         comment=S + "START_DT (Datetime10 MI-MM-RRRR Hijri, WHEN-VALIDATE-ITEM VALID_HIJ_DATE; letter date "
                     "SUPP_LETR_DT >= START_DT)"),
    dict(name='P9205_END_DT', kind='NATIVE_TEXT_FIELD', label='إلى تاريخ', maxlen=10, span=3, hijri=True,
         newline=False,
         comment=S + "END_DT (Datetime10 MI-MM-RRRR Hijri, WHEN-VALIDATE-ITEM VALID_HIJ_DATE; END_DT < START_DT -> "
                     "message in CHECK_VAL)"),
    dict(name='P9205_SUP_PORT_CD', kind='NATIVE_POPUP_LOV', label='جمرك الخطاب', lov='LOV_SD_PORTS', maxlen=4,
         span=3, outputs='PORT_NAME:P9205_SUP_PORT_NAME',
         comment=S + 'SUP_PORT_CD (non-database; KEY-LISTVAL / SUPP_PORT_CD_LOV -> REP_LOV_SD_PORTS = Popup LOV; '
                     'WHEN-VALIDATE-ITEM name = Additional Output, unknown port refused by the Popup LOV)'),
    dict(name='P9205_SUP_PORT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم جمرك الخطاب', newline=False, span=9,
         comment=S + 'SUP_PORT_NAME (non-database, not enterable)'),
    dict(name='P9205_SUPP_TITLE_CD', kind='NATIVE_POPUP_LOV', label='جهة الخطاب', lov='SPSS9205_SUPP_TITLES',
         maxlen=2, span=3, outputs='SUPP_TITLE_NM:P9205_SUPP_TITLE_NM',
         comment=S + 'SUPP_TITLE_CD (non-database; KEY-LISTVAL / P_LOV_SUPP_TITLES -> LOV form LOV_SUPP_TITLES = '
                     'Popup LOV; WHEN-VALIDATE-ITEM name = Additional Output)'),
    dict(name='P9205_SUPP_TITLE_NM', kind='NATIVE_DISPLAY_ONLY', label='اسم جهة الخطاب', newline=False, span=9,
         comment=S + 'SUPP_TITLE_NM (non-database, not enterable)'),
    dict(name='P9205_LETTER_NBR', kind='NATIVE_TEXT_FIELD', label='رقم الخطاب', maxlen=50, span=3,
         comment=S + 'LETTER_NBR (non-database, Char 50; SUPP_LETR_NO = NVL(:LETTER_NBR, SUPP_LETR_NO))'),
    dict(name='P9205_LETTER_DT', kind='NATIVE_TEXT_FIELD', label='تاريخ الخطاب', maxlen=10, span=3, hijri=True,
         newline=False,
         comment=S + 'LETTER_DT (non-database Datetime10 Hijri; with START_DT / END_DT -> message in CHECK_VAL)'),
    dict(name='P9205_USER_ID', kind='NATIVE_POPUP_LOV', label='رمز المستخدم', lov='SPSS9205_USERS', maxlen=240,
         span=3, outputs='USR_ANAME:P9205_USR_USR_ANAME',
         comment=S + 'USER_ID (KEY-LISTVAL / BUT1 -> PU LOV_USER, LOV form LOV_USER = Popup LOV, USR_ANAME = '
                     'Additional Output; WHEN-VALIDATE-ITEM kept: USER_ID_VALIDATION, DispArbMsg(1,80))'),
    dict(name='P9205_USR_USR_ANAME', kind='NATIVE_DISPLAY_ONLY', label='اسم المستخدم', newline=False, span=9,
         comment=S + 'USR_USR_ANAME (not enterable; :GLOBAL.USR_ANAME of LOV_USER)'),
    dict(name='P9205_MFST_TYPE', kind='NATIVE_SELECT_LIST', label='نوع المانفيست', lov='LOV_MFST_TYPES',
         lov_null='NO', default='1', span=3,
         comment=S + 'MFST_TYPE (List Item, Initial Value 1; WHEN-NEW-FORM-INSTANCE POPULATE_LIST from CG_REF_CODES '
                     'MFST_TYPES = shared LOV LOV_MFST_TYPES)'),
    dict(name='P9205_MFST_NBR', kind='NATIVE_POPUP_LOV', label='رقم المانفيست', lov='SPSS9205_MANIFEST_NUMBERS',
         maxlen=7, span=3, newline=False, cascade='P9205_P_PORT_CD,P9205_MFST_TYPE',
         outputs='MFST_DT:P9205_MFST_DT',
         comment=S + 'MFST_NBR (Number7, optional; KEY-LISTVAL / MFST_LOV_BUT -> PU SHOW_MNFST_LOV, LOV form '
                     'LOV_VSSL_MFSTS = Popup LOV, MFST_DT = Additional Output; WHEN-VALIDATE-ITEM kept: '
                     'MANIFEST_VALIDATION, DispArbMsg(18,710))'),
    dict(name='P9205_MFST_DT', kind='NATIVE_TEXT_FIELD', label='تاريخ المانفيست', maxlen=10, span=3, hijri=True,
         newline=False,
         comment=S + 'MFST_DT (non-database Datetime10 Hijri, enterable; filled by the manifest Popup LOV)'),
    dict(name='P9205_SHPG_AGNT_NBR', kind='NATIVE_POPUP_LOV', label='وكيل الشحن', lov='LOV_SHPG_AGNTS', maxlen=5,
         span=3, outputs='AGNT_ARBC_NAME:P9205_AGNT_ARBC_NAME',
         comment=S + 'SHPG_AGNT_NBR (non-database Number5; KEY-LISTVAL / SHPG_AGNT_NBR2 -> PU CALL_AGNTS_LOV, LOV form '
                     'LOV_SHPG_AGNTS (type 9, status 2) = Popup LOV, AGNT_ARBC_NAME = Additional Output; '
                     'WHEN-VALIDATE-ITEM kept: AGENT_VALIDATION, SEA_SHPMT.CHK_AGNT_IS_ACTV)'),
    dict(name='P9205_AGNT_ARBC_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم وكيل الشحن', newline=False, span=9,
         comment=S + 'AGNT_ARBC_NAME (non-database Char 50, not enterable; :GLOBAL.AGNT_ARBC_NAME)'),
    dict(name='P9205_DO_NBR', kind='NATIVE_POPUP_LOV', label='رقم إذن التسليم', lov='SPSS9205_DELIVERY_ORDERS',
         maxlen=11, span=3, cascade='P9205_P_PORT_CD,P9205_SHPG_AGNT_NBR', outputs='DO_ISS_DT:P9205_DO_ISS_DT',
         comment=S + 'DO_NBR (non-database Number11; KEY-LISTVAL / DO_LOV_BUT -> PU CALL_DO_LOV, LOV form '
                     'LOV_SEA_DLVY_ORDERS = Popup LOV of the agent, DO_ISS_DT = Additional Output; WHEN-VALIDATE-ITEM '
                     'kept: DO_NBR_VALIDATION, DispArbMsg(18,171))'),
    dict(name='P9205_DO_ISS_DT', kind='NATIVE_TEXT_FIELD', label='تاريخه', maxlen=10, span=3, hijri=True,
         newline=False,
         comment=S + 'DO_ISS_DT (non-database Datetime10 Hijri, enterable; filled by the DO Popup LOV)'),
]
HERO_ITEMS = [
    dict(name='P9205_REPORT', kind='NATIVE_HIDDEN', value_protected='Y', default='Y',
         comment='Source: SPSS9205 report screen - the f345 report-page flag: page 0 shows only REPORT_PRINT, CLEAR, '
                 'BACK when P<page>_REPORT exists (scripts/report_toolbar.py, DEC-018); no Forms item'),
    dict(name='P9205_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS9205.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME) - hero, sent to the report as P_MODULE_NAME'),
    dict(name='P9205_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS9205 :PARAMETER.P_MODULE_ID (f345, kept by SCREEN ENTRY RESET)'),
    dict(name='P9205_REPORT_NO', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS9205.REPORT_NO (P_SYS_ID - P_REP_NO, WHEN-NEW-FORM-INSTANCE) - report parameter P_REPORT_NO'),
    dict(name='P9205_P_CURR_PORT_NAME', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS9205 :P_CURR_PORT_NAME (port name of the user, WHEN-NEW-FORM-INSTANCE) - hero'),
    dict(name='P9205_REPORT_URL', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS9205 REP.Run_Product (CHECK_VAL) - ardpdf link of SPSS9205_ARD returned by FOS, '
                 'opened in a new tab'),
]

PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- a report page holds no record', None,
     'f345 P0_PAGE_PK CHECK - report page'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P9205_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P9205_MODULE_ID, FORM_NAME => 'SPSS9205');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS9205.WHEN_NEW_FORM_INSTANCE(P_REPORT_NO => :P9205_REPORT_NO, P_PORT_CD => :P9205_P_PORT_CD, '
     'P_CURR_PORT_NAME => :P9205_P_CURR_PORT_NAME, P_MODULE_ID => :P9205_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     None, 'WHEN-NEW-FORM-INSTANCE'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P9205_MODULE_ID, P_HERO_TITLE => :P9205_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title (OLB block TITLE, SCREEN_NAME = P_MODULE_NAME)'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def CLEAR(items, result='TRUE'):
    return dict(action='NATIVE_CLEAR', items=','.join(items), result=result)

PRINT_ARGS = ('P_PORT_CD => :P9205_P_PORT_CD, P_START_DT => :P9205_START_DT, P_END_DT => :P9205_END_DT, '
              'P_SUP_PORT_CD => :P9205_SUP_PORT_CD, P_SUPP_TITLE_CD => :P9205_SUPP_TITLE_CD, '
              'P_LETTER_NBR => :P9205_LETTER_NBR, P_LETTER_DT => :P9205_LETTER_DT, P_USER_ID => :P9205_USER_ID, '
              'P_MFST_TYPE => :P9205_MFST_TYPE, P_MFST_NBR => :P9205_MFST_NBR, P_MFST_DT => :P9205_MFST_DT, '
              'P_SHPG_AGNT_NBR => :P9205_SHPG_AGNT_NBR, P_DO_NBR => :P9205_DO_NBR, P_DO_ISS_DT => :P9205_DO_ISS_DT, '
              'P_REPORT_NO => :P9205_REPORT_NO, P_HERO_TITLE => :P9205_HERO_TITLE, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
              'P_REPORT_URL => :P9205_REPORT_URL')
PRINT_SUBMIT = ['P9205_P_PORT_CD', 'P9205_START_DT', 'P9205_END_DT', 'P9205_SUP_PORT_CD', 'P9205_SUPP_TITLE_CD',
                'P9205_LETTER_NBR', 'P9205_LETTER_DT', 'P9205_USER_ID', 'P9205_MFST_TYPE', 'P9205_MFST_NBR',
                'P9205_MFST_DT', 'P9205_SHPG_AGNT_NBR', 'P9205_DO_NBR', 'P9205_DO_ISS_DT',
                'P9205_REPORT_NO', 'P9205_HERO_TITLE', 'P9205_REPORT_URL']
OPEN_URL = "var u = $v('P9205_REPORT_URL'); if (u) { window.open(u, '_blank'); }"

USER_CHECK = ('FORMS_APX.CHECK_ERROR(SPSS9205.USER_ID_VALIDATION(P_PORT_CD => :P9205_P_PORT_CD, '
              'P_USER_ID => :P9205_USER_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD));')
MANIFEST_CHECK = ('FORMS_APX.CHECK_ERROR(SPSS9205.MANIFEST_VALIDATION(P_PORT_CD => :P9205_P_PORT_CD, '
                  'P_MFST_TYPE => :P9205_MFST_TYPE, P_MFST_NBR => :P9205_MFST_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD));')
AGENT_CHECK = 'FORMS_APX.CHECK_ERROR(SPSS9205.AGENT_VALIDATION(P_SHPG_AGNT_NBR => :P9205_SHPG_AGNT_NBR));'
DO_CHECK = ('FORMS_APX.CHECK_ERROR(SPSS9205.DO_NBR_VALIDATION(P_PORT_CD => :P9205_P_PORT_CD, '
            'P_SHPG_AGNT_NBR => :P9205_SHPG_AGNT_NBR, P_DO_NBR => :P9205_DO_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD));')

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [   # name, event, selection, condition, init, actions, source  (gen_common.da)
    ('PORT HIDE', 'ready', None, ('SERVER', 'NOT SPSS9205.PORT_IS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)'), False,
     [dict(action='NATIVE_HIDE', items='P9205_P_PORT_CD,P9205_P_PORT_NAME')],
     'WHEN-NEW-FORM-INSTANCE (P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible when P_CURR_PORT_CD != 99)'),
    ('P_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_P_PORT_CD'), None, False,
     [CLEAR(['P9205_P_PORT_NAME', 'P9205_DO_ISS_DT'])],
     'CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV; the DO is cleared '
     'by its cascading LOV, its date here)'),
    ('START_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_START_DT'), None, False,
     [DATE_CHECK('P9205_START_DT')], 'CALLING_PARAMETERS.START_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('END_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_END_DT'), None, False,
     [DATE_CHECK('P9205_END_DT')], 'CALLING_PARAMETERS.END_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('SUP_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_SUP_PORT_CD'), None, False,
     [CLEAR(['P9205_SUP_PORT_NAME'])],
     'CALLING_PARAMETERS.SUP_PORT_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV)'),
    ('SUPP_TITLE_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_SUPP_TITLE_CD'), None, False,
     [CLEAR(['P9205_SUPP_TITLE_NM'])],
     'CALLING_PARAMETERS.SUPP_TITLE_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV)'),
    ('LETTER_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_LETTER_DT'), None, False,
     [DATE_CHECK('P9205_LETTER_DT')], 'LETTER_DT Datetime10 Hijri (format check)'),
    ('USER_ID WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_USER_ID'), ('NOT_NULL', None), False,
     [FOS(USER_CHECK, ['P9205_P_PORT_CD', 'P9205_USER_ID']), CLEAR(['P9205_USR_USR_ANAME'], 'FALSE')],
     'CALLING_PARAMETERS.USER_ID.WHEN-VALIDATE-ITEM (SC_USERS of the port; none -> DispArbMsg(1,80); name = '
     'Additional Output; empty -> name emptied)'),
    ('MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_MFST_NBR'), ('NOT_NULL', None), False,
     [FOS(MANIFEST_CHECK, ['P9205_P_PORT_CD', 'P9205_MFST_TYPE', 'P9205_MFST_NBR'])],
     'CALLING_PARAMETERS.MFST_NBR.WHEN-VALIDATE-ITEM (no manifest -> DispArbMsg(18,710); MFST_DT = Additional '
     'Output of the Popup LOV, several -> the LOV itself)'),
    ('MFST_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_MFST_DT'), None, False,
     [DATE_CHECK('P9205_MFST_DT')], 'CALLING_PARAMETERS.MFST_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('SHPG_AGNT_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_SHPG_AGNT_NBR'), ('NOT_NULL', None), False,
     [FOS(AGENT_CHECK, ['P9205_SHPG_AGNT_NBR']), CLEAR(['P9205_DO_ISS_DT']),
      CLEAR(['P9205_AGNT_ARBC_NAME', 'P9205_DO_ISS_DT'], 'FALSE')],
     'CALLING_PARAMETERS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (SEA_SHPMT.CHK_AGNT_IS_ACTV = 0 -> its message; name = '
     'Additional Output; empty -> name emptied; the DO is cleared by its cascading LOV, its date here)'),
    ('DO_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_DO_NBR'), ('NOT_NULL', None), False,
     [FOS(DO_CHECK, ['P9205_P_PORT_CD', 'P9205_SHPG_AGNT_NBR', 'P9205_DO_NBR'])],
     'CALLING_PARAMETERS.DO_NBR.WHEN-VALIDATE-ITEM (with the agent: SEA_DLVY_ORDERS count 0 -> DispArbMsg(18,171); '
     'DO_ISS_DT = Additional Output of the Popup LOV, several -> CALL_DO_LOV = the Popup LOV itself)'),
    ('DO_ISS_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P9205_DO_ISS_DT'), None, False,
     [DATE_CHECK('P9205_DO_ISS_DT')], 'CALLING_PARAMETERS.DO_ISS_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT', ('DOCUMENT',), None, False,
     [CLEAR(['P9205_REPORT_URL']),
      FOS('SPSS9205.PRINT_CHECK_VAL(%s);' % PRINT_ARGS, PRINT_SUBMIT, ['P9205_REPORT_URL']),
      dict(action='JS', code=OPEN_URL)],
     'KEY-F4 / KEY-F5 -> PU CHECK_VAL (KEY-PRINT PU PRINT_CHECK_VAL identical with DESTYPE PRINTER) -> report '
     'SPSS9205_ARD (page 0 button REPORT_PRINT triggers the custom event; standard 13-b)'),
]
gen_common.load(globals(), 'body')   # q, page_item, da, process, shared_components, selfcheck

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS9205/f345_spss9205.sql
-- Generated by: Claude Code (scripts/gen_apex_spss9205.py, step 04) from
--               analysis/SPSS9205/SPSS9205_apex_page_spec.md, %s, form SPSS9205 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d; report screen as the approved standard 13-b / 13-c (P9205_REPORT, page 0
--               REPORT_PRINT custom event, PRINT_CHECK_VAL returns the ardpdf link of SPSS9205_ARD). One-line calls
--               into package SPSS9205 (version 001), FORMS_APX and LOV_APX (version 059).
-- Contents    : component export INTO application 203530: page 9205 (report parameters)%s.
--               Reuses the page group SPSS (SPSS1100) and the LOVs %s. No search page, no DML.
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
''' % (DATE, TITLE, ''.join(', LOV ' + l[0] for l in LOVS), ', '.join(REUSED_LOVS))

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS9205.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) - report parameter form of '
                               'SPSS9205.rdf / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS9205.fmb - spec 2 / f345 standard 4, standard 13-b'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-print" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">تقارير المانفيست</div><div class="cg-hero-t">&P9205_HERO_TITLE.</div>'
            '<div class="cg-hero-d">&P9205_P_CURR_PORT_NAME.</div></div></div>'
            '<div class="cg-kpis"><div class="cg-kpi"><b>&P9205_REPORT_NO.</b><span>رقم التقرير</span></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '10'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS9205.TITLE (SCREEN_NAME, REPORT_NO, P_CURR_PORT_NAME; OLB) -> f345 hero / spec 3'))]))
    nid(R_PARAMS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_PARAMS)), ('p_plug_name', q('معاملات التقرير')), ('p_region_name', q('CALLING_PARAMETERS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '20'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS9205.CALLING_PARAMETERS (control block, report parameters) / spec 3'))]))
    UNCERTAIN.add('static content region (control block) with the Form-region template and classes zatca-forms cg-form '
                  'cg-card (as the IMPR report pages)')
    for i, it in enumerate(PARAM_ITEMS, 1):
        A(page_item(PG, R_PARAMS, i * 10, it))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq, name, code, cond, s in PROCESSES:
        A(process('9205:proc:%s:%s' % (point, name), seq, point, name, code, cond, 'SPSS9205 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('DA on a custom event of document (REPORT_PRINT, as the IMPR report pages / real export f202604)')
    return block('application/pages/page_09205', '\n'.join(P_))

def gen():
    out = [header()]
    out.extend(shared_components())
    out.append(main_page())
    out.append('''prompt --application/end_environment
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
    print('uncertain parameters:')
    for u in sorted(UNCERTAIN):
        print('  -', u)
    os.makedirs(os.path.join(ROOT, 'work', FORM, 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', FORM, 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
