# -*- coding: utf-8 -*-
"""
gen_apex_spss2400.py - step 04: APEX 21.2 component export of SPSS2400 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS2400 (title SPSS2400_IN_PORTS): penalty reports of an incoming sea BL - the BL header VSSL_BLS (query only,
typed key PORT_CD2 + MFST_NBR + BL_SEQ) and its action report SEA_BL_ACTN_RPTS (1 record, insert / update / delete,
key from SEA_BL_ACTNS action 10 / 11). Layout: page 2400 = Form region VSSL_BLS (not editable) + Form region
SEA_BL_ACTN_RPTS (i:u:d, shown for a penalty BL); search page 240001 = LOV forms LOV_VSSL_BLS / LOV_VSSL_MFSTS (BLs of
the port, optional manifest filter); the functions of PU EXEC_FUNS on the f345 functions drawer (SPSS2210 pattern:
CHECK_FUNCTION -> confirm -> CALL_FUNCTION dispatch, EXEC_FUNS on submit). New LOVs LOV_RESPONSIBLE_COMMET, LOV_RPT_STA,
LOV_COLL_DURTNS (LOV_APX 012); Text Messages of SEA_BL_ACTN_RPTS.ON-ERROR.
Helpers and checks cloned from scripts/gen_apex_spss2220.py (q, lit, nid, ref, call, page_item, da, process, list_grid ...).

Design: analysis/SPSS2400/SPSS2400_apex_page_spec.md. The design data is in this file (HEADER_ITEMS, REPORT_ITEMS,
PROCESSES, DAS ...): change it here and re-run.

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOVs, items, ids)
  apex/*/f345_*.sql                   every component export (id clashes)
  plsql/SPSS2400/spss2400_spec.sql    members of package SPSS2400 (checks)
Writes
  apex/SPSS2400/f345_spss2400.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS2400/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss2400.py
"""
import os, re, sys, json, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import number_only      # Number Field items: CSS class number_only + one page-load handler on page 0
import functions_drawer # the FUNCS region is on page 0, never on a form page
import item_icons       # Post Text icon next to every entry item
import items_to_submit  # every page item a query / LOV / FOS call reads is in its Items to Submit
import never_process    # no disabled (condition Never) page process (user request 2026-11-30)
import tabs_container   # child regions of a Tabs Container in its slot Tabs (user request 2026-11-30)
import ig_column_action # a DA action with grid columns is the native Execute Server-side Code (user report 2026-11-30)
import ig_sort          # IG source query without ORDER BY: report column sorting (user request 2026-11-30)
import client_condition # an item in an item-type client-side condition has a default value (user rule 2026-11-26)
import search_page      # a search page <page>01 shows every row on opening (user request 2026-11-26)
import readonly_text    # database items: readonly Text Field, never Display Only (sent on submit)
import lock_items       # no Disable / Enable of items (user decision 2026-11-26)
import lov_apx          # shared LOVs: function body returning SQL, code in LOV_APX (CLAUDE.md 4d)
import cic_amsg         # Des$Form_errors.MSGGETTEXT texts of the library CIC_AMSG (user review 2026-11-29)
import forms_apx_helpers
import parameter_names

REF = os.path.join(ROOT, 'apex', 'Reference', 'f345.sql')
PKG = os.path.join(ROOT, 'plsql', 'SPSS2400', 'spss2400_spec.sql')
OUT = os.path.join(ROOT, 'apex', 'SPSS2400', 'f345_spss2400.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + 'SPSS2400' + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
DATE, STAMP = '2026-12-01', '20261201000000'
FORM = 'SPSS2400'
PG, PG_SEARCH = 2400, 240001
PI = 'P2400_'
SHARED_BASE = 82400                # SPSS forms: 8 + form number
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
TITLE = 'محاضر الزيادة والنقص للبوالص الواردة'

F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322')
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI
DATETIME_MASK = 'DD-MM-YYYY HH24:MI:SS'

# ============================================================================= design data (spec sections 4-12)
APP_ITEMS = []      # no application item: the caller parameters are page items P2400_P_* (page_url convention)
LOVS = [   # name, LOV_APX call, list columns (Popup LOV) or None, source
    ('LOV_RESPONSIBLE_COMMET', lov_apx.call('REFERENCE_CODES', P_DOMAIN='RESPONSIBLE_COMMET'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD (CG_REF_CODES RESPONSIBLE_COMMET)'),
    ('LOV_RPT_STA', lov_apx.call('REFERENCE_CODES', P_DOMAIN='RPT_STA'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS SEA_BL_ACTN_RPTS.RPT_STA (CG_REF_CODES RPT_STA; XML list 1 مبدئي, 2 معتمد, 3 معتمد و مسدد, 4 ملغي)'),
    ('LOV_COLL_DURTNS', lov_apx.call('LOV_COLL_DURTNS', P_PORT_ITEM='P2400_PORT_CD', P_DATE_ITEM='P2400_REV_DT'),
     [('D', 'البنك - الفرع', 'VARCHAR2'), ('PORT_NAME', 'اسم المنفذ', 'VARCHAR2'), ('BANK_NAME', 'اسم البنك', 'VARCHAR2'),
      ('BANK_BRNCH_NAME', 'اسم فرع البنك', 'VARCHAR2')],
     'PU CALL_BANK_LOV -> LOV form LOV_COLL_DURTNS (P_PORT_CD = SEA_BL_ACTN_RPTS.PORT_CD, P_DATE = REV_DT)'),
]
REUSED_LOVS = ['LOV_MFST_TYPES', 'LOV_BL_STATUS', 'LOV_BL_STAGES', 'LOV_PNLTY_STATUS']
MESSAGES = [  # SEA_BL_ACTN_RPTS.ON-ERROR constraint texts (CGTE$STRIP_CONSTRAINT)
    ('SBAR_SRT_FK', 'لا يوجد تقرير أو محضر بهذا الرمز', 'SEA_BL_ACTN_RPTS.ON-ERROR (ORA-02291)'),
    ('SBAR_SDP_FK', 'رمز الجمرك غير صحيح', 'SEA_BL_ACTN_RPTS.ON-ERROR (ORA-02291)'),
    ('SBAR_BR_FK', 'لم يصدر ايصال بهذا الرقم  من هذا البنك', 'SEA_BL_ACTN_RPTS.ON-ERROR (ORA-02291)'),
    ('SBA_SBAR_FK', cic_amsg.msg_get_text(5, 'Cannot delete <p1> while dependent <p2> exists',
                                          'محاضر على بوليصة,اجراءات على بوليصة'),
     'SEA_BL_ACTN_RPTS.ON-ERROR / CGRI$CHK_SEA_BL_ACTN_RPTS (ORA-02292, MSGGETTEXT 5)'),
]
DECIMAL_ITEMS = ('PNLTY_FEES',)

# ----------------------------------------------------------------------------- page 2400
R_BL, R_RPT = '2400:plug:VSSL_BLS', '2400:plug:SEA_BL_ACTN_RPTS'
RECORD = ':P0_PAGE_PK IS NOT NULL'
REPORT_SHOWN = ':P0_PAGE_PK IS NOT NULL AND NVL(:P2400_PNLTY_STA, 0) <> 0'
HIJRI = '&P2400_HIJRI_DATE_FORMAT.'
RO_REPORT = 'SPSS2400.SEA_BL_ACTN_RPTS_IS_READ_ONLY(P_RPT_ROW_ID => :P2400_RPT_ROW_ID, P_PAYMENT_UPDATE => :P2400_PAYMENT_UPDATE)'
RO_NON_PAYMENT = RO_REPORT + " OR NVL(:P2400_PAYMENT_UPDATE, 'N') = 'Y'"
RO_PAYMENT = "NVL(:P2400_PAYMENT_UPDATE, 'N') <> 'Y'"
# items in canvas order: region, name, column, type, label, data type, newline, span, extra
HEADER_ITEMS = [
    (R_BL, 'PORT_CD2', 'PORT_CD', 'NATIVE_NUMBER_FIELD', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(req=True, maxlen=4, read_only=RECORD + ' OR NVL(:P_PORT_TYPE, 0) <> 2',
          src='VSSL_BLS.PORT_CD2 (column PORT_CD, Required, Update Allowed = false; entrable only for P_PORT_TYPE = 2 '
              '(Make_Field_Entrable of WHEN-NEW-RECORD-INSTANCE); the Designer LOV is never shown - KEY-LISTVAL guard only)')),
    (R_BL, 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الميناء', None, False, 3,
     dict(src='VSSL_BLS.PORT_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_BLS_VB_VM_FK / WHEN-NEW-RECORD-INSTANCE)')),
    (R_BL, 'MFST_NBR', 'MFST_NBR', 'NATIVE_NUMBER_FIELD', 'رقم المانفيست', 'NUMBER', False, 2,
     dict(req=True, maxlen=7, read_only=RECORD,
          src='VSSL_BLS.MFST_NBR (Required, Update Allowed = false; WHEN-VALIDATE-ITEM; KEY-LISTVAL / MFST_LOV_BUT -> '
              'CALL_MFST_LOV = page 0 SEARCH)')),
    (R_BL, 'MFST_DT', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ المانفيست', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='VSSL_BLS.MFST_DT (Hijri, Insert / Update Allowed = false; set by MFST_NBR.WHEN-VALIDATE-ITEM)')),
    (R_BL, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_DISPLAY_ONLY', 'نوعه', 'NUMBER', False, 3,
     dict(lov='LOV_MFST_TYPES', default='1', send=True,
          src='VSSL_BLS.MFST_TYPE (list item, InitializeValue 1, CGDV$ CG_REF_CODES MFST_TYPES)')),
    (R_BL, 'BL_SEQ', 'BL_SEQ', 'NATIVE_NUMBER_FIELD', 'مسلسل البوليصة', 'NUMBER', True, 2,
     dict(req=True, maxlen=10, read_only=RECORD,
          src='VSSL_BLS.BL_SEQ (Required, Update Allowed = false; WHEN-VALIDATE-ITEM -> EXECUTE_QUERY; KEY-LISTVAL / '
              'BL_LOV_BUT -> CALL_BLS_LOV = page 0 SEARCH)')),
    (R_BL, 'BL_NBR', 'BL_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم أصلي', 'VARCHAR2', False, 3,
     dict(send=True, src='VSSL_BLS.BL_NBR (query only block)')),
    (R_BL, 'BL_SHPMT_GNRL_DESC', 'BL_SHPMT_GNRL_DESC', 'NATIVE_DISPLAY_ONLY', 'وصف البضاعة', 'VARCHAR2', False, 5,
     dict(send=True, src='VSSL_BLS.BL_SHPMT_GNRL_DESC (never entrable: Make_Field_Entrable FALSE)')),
    (R_BL, 'SHPG_AGNT_NBR2', 'SHPG_AGNT_NBR', 'NATIVE_DISPLAY_ONLY', 'وكيل الشحن', 'NUMBER', True, 2,
     dict(send=True, src='VSSL_BLS.SHPG_AGNT_NBR2 (column SHPG_AGNT_NBR, query only block)')),
    (R_BL, 'AGNT_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الوكيل', None, False, 4,
     dict(src='VSSL_BLS.AGNT_ARBC_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_BLS_VB_SHAG_FK)')),
    (R_BL, 'OWNER_NBR2', 'OWNER_NBR', 'NATIVE_DISPLAY_ONLY', 'المالك', 'NUMBER', False, 2,
     dict(send=True, src='VSSL_BLS.OWNER_NBR2 (column OWNER_NBR, query only block)')),
    (R_BL, 'OWNER_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم المالك', None, False, 4,
     dict(src='VSSL_BLS.OWNER_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_BLS_VB_BO_FK)')),
    (R_BL, 'BL_STA_CD', 'BL_STA_CD', 'NATIVE_DISPLAY_ONLY', 'الحالة', 'NUMBER', True, 4,
     dict(default='0', lov='LOV_BL_STATUS', send=True, src='VSSL_BLS.BL_STA_CD (list item, CGDV$ CG_REF_CODES BL_STATUS)')),
    (R_BL, 'BL_STG_CD', 'BL_STG_CD', 'NATIVE_DISPLAY_ONLY', 'المرحلة', 'NUMBER', False, 4,
     dict(default='1', lov='LOV_BL_STAGES', send=True, src='VSSL_BLS.BL_STG_CD (list item, CGDV$ CG_REF_CODES BL_STAGES)')),
    (R_BL, 'PNLTY_STA', 'PNLTY_STA', 'NATIVE_DISPLAY_ONLY', 'حالة الغرامة', 'NUMBER', False, 4,
     dict(default='0', lov='LOV_PNLTY_STATUS', send=True, src='VSSL_BLS.PNLTY_STA (list item, CGDV$ CG_REF_CODES PNLTY_STATUS; set by EXEC_FUNS)')),
]
REPORT_ITEMS = [
    (R_RPT, 'RPT_NBR', 'RPT_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم المحضر', 'NUMBER', True, 2,
     dict(send=True, src='SEA_BL_ACTN_RPTS.RPT_NBR (set by PRE-INSERT: GNRL.GET_SEQUENCE_VALUE SEA_BL_RPT_SEQ)')),
    (R_RPT, 'RPT_DT', 'RPT_DT', 'NATIVE_TEXT_FIELD', 'تاريخ المحضر', 'DATE', False, 2,
     dict(req=True, mask=HIJRI, hijri=True, maxlen=10, read_only=':P2400_RPT_ROW_ID IS NOT NULL',
          src='SEA_BL_ACTN_RPTS.RPT_DT (Hijri, Required, Update Allowed = false; WHEN-VALIDATE-ITEM; KEY-LISTVAL / KEY-F4 '
              'calendar)')),
    (R_RPT, 'L_SRT_RPT_TYPE_DESC', None, 'NATIVE_DISPLAY_ONLY', 'نوعه', None, False, 3,
     dict(src='SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC (non-database; SEA_RPT_TYPES of RPT_TYPE_CD, WHEN-NEW-RECORD-INSTANCE)')),
    (R_RPT, 'RESPONS_COMMTE_CD', 'RESPONS_COMMTE_CD', 'NATIVE_SELECT_LIST', 'الجهة المسئولة', 'NUMBER', False, 3,
     dict(lov='LOV_RESPONSIBLE_COMMET', lov_null='NO', default='4', read_only=RO_REPORT,
          src='SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD (list item, InitializeValue 4, CGDV$ CG_REF_CODES RESPONSIBLE_COMMET)')),
    (R_RPT, 'RPT_STA', 'RPT_STA', 'NATIVE_SELECT_LIST', 'حالة المحضر', 'NUMBER', False, 2,
     dict(lov='LOV_RPT_STA', lov_null='NO', default='1', read_only=RO_REPORT,
          src='SEA_BL_ACTN_RPTS.RPT_STA (list item, InitializeValue 1, CGDV$ CG_REF_CODES RPT_STA; set by EXEC_FUNS / '
              'PRE-UPDATE)')),
    (R_RPT, 'RPT_NOTE', 'RPT_NOTE', 'NATIVE_TEXTAREA', 'ملاحظات', 'VARCHAR2', True, 8,
     dict(maxlen=1000, read_only=RO_NON_PAYMENT,
          src='SEA_BL_ACTN_RPTS.RPT_NOTE (ENABLE_NON_PAYMENT_FIELDS)')),
    (R_RPT, 'PNLTY_FEES', 'PNLTY_FEES', 'NATIVE_NUMBER_FIELD', 'قيمة الغرامة', 'NUMBER', False, 4,
     dict(maxlen=18, decimal=True, read_only=RO_NON_PAYMENT,
          src='SEA_BL_ACTN_RPTS.PNLTY_FEES (WHEN-VALIDATE-ITEM 18-1; ENABLE_NON_PAYMENT_FIELDS; decimal amount)')),
    (R_RPT, 'RCPT_NBR', 'RCPT_NBR', 'NATIVE_NUMBER_FIELD', 'ايصال السداد', 'NUMBER', True, 2,
     dict(maxlen=11, read_only=RO_PAYMENT,
          src='SEA_BL_ACTN_RPTS.RCPT_NBR (ENABLE_PAYMENT_FIELDS; Designer LOV CGFK$SEA_BL_ACTN_RPTS_RCPT_NBR never shown)')),
    (R_RPT, 'REV_DT', 'REV_DT', 'NATIVE_TEXT_FIELD', 'تاريخ السداد', 'DATE', False, 2,
     dict(mask=HIJRI, hijri=True, maxlen=10, read_only=RO_PAYMENT,
          src='SEA_BL_ACTN_RPTS.REV_DT (Hijri; WHEN-VALIDATE-ITEM 18-180 / 18-185; ENABLE_PAYMENT_FIELDS)')),
    (R_RPT, 'NEW_BANK_LOV_BUT', None, 'NATIVE_POPUP_LOV', 'البنك / الفرع', 'VARCHAR2', False, 4,
     dict(lov='LOV_COLL_DURTNS', read_only=RO_PAYMENT,
          src='SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT (button -> CALL_BANK_LOV = LOV form LOV_COLL_DURTNS; enabled by '
              'ENABLE_PAYMENT_FIELDS) as a Popup LOV')),
    (R_RPT, 'BANK_CD', 'BANK_CD', 'NATIVE_DISPLAY_ONLY', 'في بنك', 'NUMBER', True, 2,
     dict(send=True, src='SEA_BL_ACTN_RPTS.BANK_CD (KEY-LISTVAL / WHEN-VALIDATE-ITEM / WHEN-NEW-ITEM-INSTANCE -> CALL_BANK_LOV; '
                         'set from NEW_BANK_LOV_BUT, D4)')),
    (R_RPT, 'BANK_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم البنك', None, False, 4,
     dict(src='SEA_BL_ACTN_RPTS.BANK_NAME (non-database; POST-QUERY BANKS / :GLOBAL.BANK_NAME)')),
    (R_RPT, 'BANK_BRNCH_CD', 'BANK_BRNCH_CD', 'NATIVE_DISPLAY_ONLY', 'فرع', 'NUMBER', False, 2,
     dict(send=True, src='SEA_BL_ACTN_RPTS.BANK_BRNCH_CD (set by CALL_BANK_LOV)')),
    (R_RPT, 'L_BBC_BANK_BRNCH_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الفرع', None, False, 4,
     dict(src='SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME (non-database; POST-QUERY BANK_BRNCHS / :GLOBAL.BANK_BRNCH_NAME)')),
]
HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_BL, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_BLS ROWID (Form region VSSL_BLS primary key, = P0_PAGE_PK)'),
    (R_RPT, 'RPT_ROW_ID', 'ROWID', 'ROWID', 'Y', None,
     'SEA_BL_ACTN_RPTS ROWID (Form region SEA_BL_ACTN_RPTS primary key; SEA_BL_ACTN_RPTS.PRE-QUERY)'),
    (R_RPT, 'RPT_TYPE_CD', 'RPT_TYPE_CD', 'NUMBER', 'Y', None,
     'SEA_BL_ACTN_RPTS.RPT_TYPE_CD (Visible = false; 5 excess / 6 shortage, WHEN-NEW-RECORD-INSTANCE)'),
    (R_RPT, 'PORT_CD', 'PORT_CD', 'NUMBER', 'Y', None,
     'SEA_BL_ACTN_RPTS.PORT_CD (Visible = false; the user\'s port, WHEN-NEW-RECORD-INSTANCE)'),
    (R_RPT, 'RCPT_TYPE', 'RCPT_TYPE', 'NUMBER', 'Y', None,
     'SEA_BL_ACTN_RPTS.RCPT_TYPE (list item without canvas: not shown, kept as the column value)'),
    (R_BL, 'MFST_EXISTS', None, None, 'N', 'N',
     'MFST_NBR.WHEN-VALIDATE-ITEM: Y = one manifest, M = several (search page 240001); default N (user rule 2026-11-26)'),
    (R_BL, 'BL_EXISTS', None, None, 'N', 'N',
     'BL_SEQ.WHEN-VALIDATE-ITEM: Y = the BL exists (EXECUTE_QUERY); default N (user rule 2026-11-26)'),
    (R_BL, 'PAYMENT_UPDATE', None, None, 'N', 'N',
     ':GLOBAL.PAYMENT_UPDATE (Y while a payment is entered: EXEC_FUNS CD15_PAYMT; N after the save / EXECUTE_QUERY)'),
    (R_BL, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_BL, 'CONFIRM_TEXT', None, None, 'N', None, 'STR.DISPARBMSG(18, n, CONFIRM) text of the function (FOS CHECK_FUNCTION)'),
    (R_BL, 'CALL_URL', None, None, 'N', None, 'URL of the module / report of a function (FOS SPSS2400.CALL_FUNCTION)'),
    (R_BL, 'CALL_TARGET', None, None, 'N', None, 'how to open P2400_CALL_URL (SUBMIT / REDIRECT / _blank / NONE)'),
    (R_BL, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS (Forms commit message)'),
    (R_BL, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS2400.ADJ_FUNS)'),
    (R_BL, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID'),
    (R_BL, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_BL, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
] + [(R_BL, 'P_' + x, None, None, 'N', None,
      'caller parameter :PARAMETER.P_%s (Add_Parameter of the calling function; page_url P2400_P_%s; WHEN-NEW-FORM-INSTANCE)'
      % (x, x)) for x in ('MFST_PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'BL_SEQ')]
KEYS_SUBMIT = ['P2400_PORT_CD2', 'P2400_MFST_TYPE', 'P2400_MFST_NBR', 'P2400_MFST_DT', 'P2400_BL_SEQ']
KEYS = ('P_PORT_CD2 => :P2400_PORT_CD2, P_MFST_TYPE => :P2400_MFST_TYPE, P_MFST_NBR => :P2400_MFST_NBR, '
        'P_MFST_DT => :P2400_MFST_DT, P_BL_SEQ => :P2400_BL_SEQ')
USERS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'
RPT = 'P_RPT_ROW_ID => :P2400_RPT_ROW_ID'

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every BL of the port while the search text is empty (user request',
    '-- 2026-11-26). LOV form LOV_VSSL_BLS of CALL_BLS_LOV: block LOV_VSSL_BLS WHERE PORT_CD = :PARAMETER.P_PORT_CD AND',
    '-- MFST_TYPE = P_MFST_TYPE AND MFST_NBR = P_MFST_NBR AND MFST_DT = P_MFST_DT (the other parameters are not passed by',
    '-- SPSS2400: NVL / IS NULL branches); POST-QUERY owner / agent names. The manifest filter is optional here, so the',
    '-- page also serves CALL_MFST_LOV (LOV form LOV_VSSL_MFSTS of the typed manifest number: its manifests and dates, D1).',
    '-- ORDER BY BL_SEQ not kept: no ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vb.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               vb.mfst_nbr, FORMS_APX.HIJRI_TEXT(vb.mfst_dt) AS mfst_dt, vb.bl_seq, vb.bl_nbr,',
    '               bo.owner_name AS l_bo_owner_name, bo.owner_eng_name AS l_bo_owner_eng_name, vb.bl_cntnrs_qty,',
    '               vb.bl_tot_items, shag.agnt_arbc_name AS l_shag_agnt_arbc_name',
    '          FROM vssl_bls vb, bl_owners bo, shpg_agnts shag',
    '         WHERE vb.port_cd = NVL(:P240001_P_PORT_CD, :P_CURR_PORT_CD)',
    '           AND vb.mfst_type = NVL(:P240001_P_MFST_TYPE, 1)',
    '           AND (:P240001_P_MFST_NBR IS NULL OR vb.mfst_nbr = :P240001_P_MFST_NBR)',
    '           AND (:P240001_P_MFST_DT IS NULL OR vb.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P240001_P_MFST_DT))',
    '           AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr',
    '           AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr',
    '           AND shag.shpg_agnt_nbr (+) = vb.shpg_agnt_nbr) x',
    " WHERE (:P240001_SEARCH IS NULL OR INSTR(UPPER(x.mfst_nbr || '|' || x.mfst_dt || '|' || x.bl_seq || '|' || x.bl_nbr || '|' ||",
    "                   x.l_bo_owner_name || '|' || x.l_bo_owner_eng_name || '|' || x.l_shag_agnt_arbc_name),",
    "                   UPPER(TRIM(:P240001_SEARCH))) > 0)"])
SEARCH_COLUMNS = [   # LOV_VSSL_BLS.LOV_VSSL_BLS items in canvas order (+ the manifest of LOV_VSSL_MFSTS)
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'text'),
    ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'), ('BL_SEQ', 'مسلسل البوليصة', 'NUMBER', 'link'),
    ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2', 'text'), ('L_BO_OWNER_NAME', 'مالك البوليصة', 'VARCHAR2', 'text'),
    ('L_BO_OWNER_ENG_NAME', 'مالك انجليزى', 'VARCHAR2', 'text'), ('BL_CNTNRS_QTY', 'عدد الحاويات', 'NUMBER', 'text'),
    ('BL_TOT_ITEMS', 'عدد الأصناف', 'NUMBER', 'text'), ('L_SHAG_AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2', 'text')]
SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT']
SEARCH_PARAMETERS = ('-- CALL_BLS_LOV / CALL_MFST_LOV: Add_Parameter P_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT of the header\n'
                     ':P240001_P_PORT_CD := :P2400_PORT_CD2;\n'
                     ':P240001_P_MFST_TYPE := :P2400_MFST_TYPE;\n'
                     ':P240001_P_MFST_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P2400_MFST_NBR END;\n'
                     ':P240001_P_MFST_DT := CASE WHEN :P0_PAGE_PK IS NULL THEN :P2400_MFST_DT END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"
FORM_DML = "'DML'"   # marker: Process form (NATIVE_FORM_DML)
FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)
PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS2400.WHEN_NEW_FORM_INSTANCE(P_MFST_PORT_CD => :P2400_P_MFST_PORT_CD, P_MFST_TYPE => :P2400_P_MFST_TYPE, '
     'P_MFST_NBR => :P2400_P_MFST_NBR, P_MFST_DT => :P2400_P_MFST_DT, P_BL_SEQ => :P2400_P_BL_SEQ, P_PAGE_PK => :P0_PAGE_PK);',
     ':P2400_P_BL_SEQ IS NOT NULL', 'FORM.WHEN-NEW-FORM-INSTANCE (caller parameters P_MFST_* / P_BL_SEQ -> EXECUTE_QUERY)',
     None, None),
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', 'SPSS2400.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of VSSL_BLS, URL-safe from page 240001)', None, None),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P2400_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P2400_MODULE_ID, FORM_NAME => 'SPSS2400');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 70, 'P0_PAGE_PK', ':P2400_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 80, 'Initialize form VSSL_BLS', FORM_INIT, None, 'block VSSL_BLS fetch (query only)', None, R_BL),
    ('BEFORE_HEADER', 82, 'POST-QUERY',
     'SPSS2400.POST_QUERY(P_PORT_CD2 => :P2400_PORT_CD2, P_MFST_TYPE => :P2400_MFST_TYPE, P_MFST_NBR => :P2400_MFST_NBR, '
     'P_MFST_DT => :P2400_MFST_DT, P_SHPG_AGNT_NBR2 => :P2400_SHPG_AGNT_NBR2, P_OWNER_NBR2 => :P2400_OWNER_NBR2, '
     'P_PORT_NAME => :P2400_PORT_NAME, P_AGNT_ARBC_NAME => :P2400_AGNT_ARBC_NAME, P_OWNER_NAME => :P2400_OWNER_NAME);',
     ':P2400_ROW_ID IS NOT NULL', 'VSSL_BLS.POST-QUERY (port, agent and owner names)', None, None),
    ('BEFORE_HEADER', 84, 'WHEN-CREATE-RECORD',
     'SPSS2400.WHEN_CREATE_RECORD(P_PORT_TYPE => :P_PORT_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
     'P_PORT_CD2 => :P2400_PORT_CD2, P_PORT_NAME => :P2400_PORT_NAME);',
     ':P2400_ROW_ID IS NULL AND :P2400_PORT_CD2 IS NULL',
     'VSSL_BLS.WHEN-NEW-RECORD-INSTANCE (empty PORT_CD2: 30 for P_PORT_TYPE 2, else P_CURR_PORT_CD; PORT_NAME)', None, None),
    ('BEFORE_HEADER', 86, 'SEA_BL_ACTN_RPTS PRE-QUERY',
     ':P2400_RPT_ROW_ID := SPSS2400.SEA_BL_ACTN_RPTS_PRE_QUERY(P_PAGE_PK => :P0_PAGE_PK);', None,
     'SEA_BL_ACTN_RPTS.PRE-QUERY + VSSL_BLS.WHEN-NEW-RECORD-INSTANCE (report of a penalty BL: SEA_BL_ACTNS 10 / 11)', None, None),
    ('BEFORE_HEADER', 88, 'Initialize form SEA_BL_ACTN_RPTS', FORM_INIT, None, 'block SEA_BL_ACTN_RPTS fetch', None, R_RPT),
    ('BEFORE_HEADER', 90, 'SEA_BL_ACTN_RPTS POST-QUERY',
     'SPSS2400.SEA_BL_ACTN_RPTS_POST_QUERY(P_BANK_CD => :P2400_BANK_CD, P_BANK_BRNCH_CD => :P2400_BANK_BRNCH_CD, '
     'P_RPT_TYPE_CD => :P2400_RPT_TYPE_CD, P_BANK_NAME => :P2400_BANK_NAME, '
     'P_L_BBC_BANK_BRNCH_NAME => :P2400_L_BBC_BANK_BRNCH_NAME, P_L_SRT_RPT_TYPE_DESC => :P2400_L_SRT_RPT_TYPE_DESC);',
     ':P2400_RPT_ROW_ID IS NOT NULL', 'SEA_BL_ACTN_RPTS.POST-QUERY (bank / branch names) + report type description', None, None),
    ('BEFORE_HEADER', 92, 'SEA_BL_ACTN_RPTS WHEN-NEW-RECORD-INSTANCE',
     'SPSS2400.SEA_BL_ACTN_RPTS_NEW_RECORD(P_PAGE_PK => :P0_PAGE_PK, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
     'P_RPT_STA => :P2400_RPT_STA, P_RPT_DT => :P2400_RPT_DT, P_RPT_TYPE_CD => :P2400_RPT_TYPE_CD, '
     'P_PORT_CD => :P2400_PORT_CD, P_RESPONS_COMMTE_CD => :P2400_RESPONS_COMMTE_CD, '
     'P_L_SRT_RPT_TYPE_DESC => :P2400_L_SRT_RPT_TYPE_DESC);',
     ':P2400_RPT_ROW_ID IS NULL AND ' + REPORT_SHOWN,
     'SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE of a new record (RPT_STA 1, today, report type 5 / 6, port, committee 4)',
     None, None),
    ('BEFORE_HEADER', 94, 'ADJ_FUNS',
     ':P2400_ADJ_FUNS := SPSS2400.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, P_RPT_ROW_ID => :P2400_RPT_ROW_ID, P_JOB_ID => :V_JOB_ID);',
     None, 'PU ADJ_FUNS (allow-list of the side menu; P_JOB_ID = f345 V_JOB_ID)', None, None),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P2400_MODULE_ID, P_HERO_TITLE => :P2400_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS2400.EXEC_FUNS(FUNCTION_CODE => :P2400_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, %s, P_JOB_ID => :V_JOB_ID, %s, '
     'P_PAYMENT_UPDATE => :P2400_PAYMENT_UPDATE, P_MESSAGE => :P2400_FUNCTION_MESSAGE);' % (RPT, USERS),
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (data functions; TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P2400_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS2400.PRE_QUERY(%s);\n:P2400_RPT_ROW_ID := NULL;\n:P2400_PAYMENT_UPDATE := \'N\';' % KEYS,
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM + VSSL_BLS.PRE-QUERY (EXECUTE_QUERY of the BL)', None, None),
    ('AFTER_SUBMIT', 10, 'SEA_BL_ACTN_RPTS PRE-INSERT',
     'SPSS2400.SEA_BL_ACTN_RPTS_PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, %s, P_RPT_DT => :P2400_RPT_DT, '
     'P_RPT_TYPE_CD => :P2400_RPT_TYPE_CD, P_PORT_CD => :P2400_PORT_CD, %s, P_RPT_NBR => :P2400_RPT_NBR);' % (RPT, USERS),
     CREATE, 'SEA_BL_ACTN_RPTS.PRE-INSERT (+ PRE-BLOCK, one report per BL)', None, None),
    ('AFTER_SUBMIT', 20, 'SEA_BL_ACTN_RPTS PRE-UPDATE',
     'SPSS2400.SEA_BL_ACTN_RPTS_PRE_UPDATE(%s, P_RCPT_NBR => :P2400_RCPT_NBR, P_REV_DT => :P2400_REV_DT, '
     'P_BANK_CD => :P2400_BANK_CD, P_BANK_BRNCH_CD => :P2400_BANK_BRNCH_CD, %s, '
     'P_PAYMENT_UPDATE => :P2400_PAYMENT_UPDATE, P_RPT_STA => :P2400_RPT_STA);' % (RPT, USERS),
     SAVE_, 'SEA_BL_ACTN_RPTS.PRE-UPDATE (payment checks, RPT_STA 3) + Update Allowed of the block', None, None),
    ('AFTER_SUBMIT', 30, 'SEA_BL_ACTN_RPTS PRE-DELETE',
     'SPSS2400.SEA_BL_ACTN_RPTS_PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, %s, %s);' % (RPT, USERS),
     DELETE_, 'SEA_BL_ACTN_RPTS.KEY-DELREC + PRE-DELETE (SEA_BL_ACTNS, activities)', None, None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML,
     ":P0_PAGE_PK IS NOT NULL AND :REQUEST IN ('CREATE', 'SAVE', 'DELETE')",
     'block SEA_BL_ACTN_RPTS DML (TOOLBAR.SAVE / KEY-F5 COMMIT, KEY-DELREC)', 'تم الحفظ بنجاح', R_RPT),
    ('AFTER_SUBMIT', 50, 'SEA_BL_ACTN_RPTS POST-INSERT',
     'SPSS2400.SEA_BL_ACTN_RPTS_POST_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_RPT_NBR => :P2400_RPT_NBR, '
     'P_RPT_DT => :P2400_RPT_DT, P_RPT_TYPE_CD => :P2400_RPT_TYPE_CD, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     CREATE, 'SEA_BL_ACTN_RPTS.POST-INSERT (SEA_BL_ACTNS action 10 / 11 of the BL)', None, None),
]
VALIDATIONS = [   # name, item, code, condition, source
    ('PORT_CD2 REQUIRED', 'PORT_CD2',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P2400_PORT_CD2, ITEM_LABEL => 'رمز الجمرك');",
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_BLS.PORT_CD2 (Required = true)'),
    ('PORT_CD2 VALIDATION', 'PORT_CD2', 'RETURN SPSS2400.PORT_CD2_VALIDATION(P_PORT_CD2 => :P2400_PORT_CD2);',
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_BLS.PORT_CD2.WHEN-VALIDATE-ITEM (18-200)'),
    ('MFST_NBR REQUIRED', 'MFST_NBR',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P2400_MFST_NBR, ITEM_LABEL => 'رقم المانفيست');",
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_BLS.MFST_NBR (Required = true)'),
    ('MFST_NBR VALIDATION', 'MFST_NBR',
     'RETURN SPSS2400.MFST_NBR_VALIDATION(P_PORT_CD2 => :P2400_PORT_CD2, P_MFST_NBR => :P2400_MFST_NBR);',
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM (18-205)'),
    ('BL_SEQ REQUIRED', 'BL_SEQ',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P2400_BL_SEQ, ITEM_LABEL => 'مسلسل البوليصة');",
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_BLS.BL_SEQ (Required = true)'),
    ('BL_SEQ VALIDATION', 'BL_SEQ', 'RETURN SPSS2400.BL_SEQ_VALIDATION(%s);' % KEYS,
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM (18-210)'),
    ('RPT_DT REQUIRED', 'RPT_DT',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P2400_RPT_DT, ITEM_LABEL => 'تاريخ المحضر');",
     CREATE, 'SEA_BL_ACTN_RPTS.RPT_DT (Required = true)'),
    ('RPT_DT VALIDATION', 'RPT_DT', 'RETURN SPSS2400.RPT_DT_VALIDATION(P_RPT_DT => :P2400_RPT_DT);',
     CREATE, 'SEA_BL_ACTN_RPTS.RPT_DT.WHEN-VALIDATE-ITEM (Hijri, 18-175)'),
    ('PNLTY_FEES VALIDATION', 'PNLTY_FEES', 'RETURN SPSS2400.PNLTY_FEES_VALIDATION(P_PNLTY_FEES => :P2400_PNLTY_FEES);',
     ":REQUEST IN ('CREATE', 'SAVE')", 'SEA_BL_ACTN_RPTS.PNLTY_FEES.WHEN-VALIDATE-ITEM (18-1)'),
    ('REV_DT VALIDATION', 'REV_DT',
     'RETURN SPSS2400.REV_DT_VALIDATION(P_RPT_DT => :P2400_RPT_DT, P_REV_DT => :P2400_REV_DT);',
     SAVE_, 'SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM (Hijri, 18-180, 18-185)'),
]
COMPUTATIONS_2400 = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]
SEARCH_DIALOG_JS = ("apex.navigation.dialog($v('P0_SEARCH_URL'), {title: 'بحث', height: '800', width: '1800', "
                    "maxWidth: '100%', modal: true}, 't-Dialog-page--standard', apex.jQuery(document));")
# codes of the side menu (PU ADJ_FUNS / EXEC_FUNS; TMPLT functions of SPSS2400 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['CD5_ACCEPT_RPT', 'CD10_CANCEL_ACCEPT', 'CD15_PAYMT', 'CD20_CANCEL_PAYMT', 'PRNT_RPT', 'APPLY_EXCESS',
             'APPLY_FULL_SHORT', 'APPLY_PART_SHORT', 'CANCEL_PNLTY', 'OPEN_ITEMS_FRM', 'PRNT_PNLTY_RPT']
FUNCTION_CTX = 'P_PAGE_PK => :P0_PAGE_PK, P_RPT_ROW_ID => :P2400_RPT_ROW_ID, P_JOB_ID => :V_JOB_ID'
CONFIRM_JS = ("if ($v('P2400_CONFIRM_TEXT')) { apex.message.confirm($v('P2400_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")
DISPATCH_JS = ("var t = $v('P2400_CALL_TARGET'), u = $v('P2400_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (t === '_blank') { window.open(u, '_blank'); } else if (u) "
               "{ apex.navigation.redirect(u); }")
I = lambda *names: [PI + n for n in names]
DAS_2400 = [   # name, event, selection, client condition, fire on init, actions, source
    ('PORT_CD2 WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2400_PORT_CD2'), ('NOT_NULL', None), False,
     [fos('SPSS2400.PORT_CD2_WHEN_VALIDATE_ITEM(P_PORT_CD2 => :P2400_PORT_CD2, P_PORT_NAME => :P2400_PORT_NAME);',
          I('PORT_CD2'), I('PORT_NAME'))],
     'VSSL_BLS.PORT_CD2.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS 1 -> 18-200; PORT_NAME)'),
    ('MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2400_MFST_NBR'), ('NOT_NULL', None), False,
     [fos('SPSS2400.MFST_NBR_WHEN_VALIDATE_ITEM(P_PORT_CD2 => :P2400_PORT_CD2, P_MFST_NBR => :P2400_MFST_NBR, '
          'P_MFST_DT => :P2400_MFST_DT, P_MFST_EXISTS => :P2400_MFST_EXISTS);',
          I('PORT_CD2', 'MFST_NBR'), I('MFST_DT', 'MFST_EXISTS')),
      dict(action='JS', code=SEARCH_DIALOG_JS, when=('EQUALS', 'P2400_MFST_EXISTS', 'M'))],
     'VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM (0 -> 18-205; 1 -> MFST_DT; > 1 -> CALL_MFST_LOV = search page 240001)'),
    ('BL_SEQ WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2400_BL_SEQ'), ('NOT_NULL', None), False,
     [fos('SPSS2400.BL_SEQ_WHEN_VALIDATE_ITEM(%s, P_BL_EXISTS => :P2400_BL_EXISTS);' % KEYS, KEYS_SUBMIT, I('BL_EXISTS')),
      dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P2400_BL_EXISTS', 'Y'))],
     'VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM (0 -> 18-210; else :GLOBAL key + EXECUTE_QUERY)'),
    ('RPT_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2400_RPT_DT'), ('NOT_NULL', None), False,
     [chk('SPSS2400.RPT_DT_VALIDATION(P_RPT_DT => :P2400_RPT_DT)', I('RPT_DT'))],
     'SEA_BL_ACTN_RPTS.RPT_DT.WHEN-VALIDATE-ITEM (Hijri, 18-175)'),
    ('PNLTY_FEES WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2400_PNLTY_FEES'), None, False,
     [chk('SPSS2400.PNLTY_FEES_VALIDATION(P_PNLTY_FEES => :P2400_PNLTY_FEES)', I('PNLTY_FEES'))],
     'SEA_BL_ACTN_RPTS.PNLTY_FEES.WHEN-VALIDATE-ITEM (18-1)'),
    ('REV_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2400_REV_DT'), ('NOT_NULL', None), False,
     [chk('SPSS2400.REV_DT_VALIDATION(P_RPT_DT => :P2400_RPT_DT, P_REV_DT => :P2400_REV_DT)', I('RPT_DT', 'REV_DT'))],
     'SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM (Hijri, 18-180, 18-185)'),
    ('NEW_BANK_LOV_BUT WHEN-BUTTON-PRESSED', 'change', ('ITEM', 'P2400_NEW_BANK_LOV_BUT'), ('NOT_NULL', None), False,
     [fos('SPSS2400.NEW_BANK_LOV_BUT_PRESSED(P_NEW_BANK_LOV_BUT => :P2400_NEW_BANK_LOV_BUT, P_BANK_CD => :P2400_BANK_CD, '
          'P_BANK_BRNCH_CD => :P2400_BANK_BRNCH_CD, P_BANK_NAME => :P2400_BANK_NAME, '
          'P_L_BBC_BANK_BRNCH_NAME => :P2400_L_BBC_BANK_BRNCH_NAME);',
          I('NEW_BANK_LOV_BUT'), I('BANK_CD', 'BANK_BRNCH_CD', 'BANK_NAME', 'L_BBC_BANK_BRNCH_NAME'))],
     'SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED / BANK_CD.KEY-LISTVAL -> CALL_BANK_LOV (:GLOBAL.BANK_*)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P2400_FUNCTION_CODE := '%s';\nSPSS2400.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, P_CONFIRM_TEXT => :P2400_CONFIRM_TEXT);"
          % (code, code, FUNCTION_CTX), I('RPT_ROW_ID'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules, then the CONFIRM of PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS2400.CALL_FUNCTION(FUNCTION_CODE => :P2400_FUNCTION_CODE, %s, P_MODULE_ID => :P2400_MODULE_ID, '
          'P_CURR_PORT_CD => :P_CURR_PORT_CD, APP_ID => :APP_ID, P_CALL_URL => :P2400_CALL_URL, '
          'P_CALL_TARGET => :P2400_CALL_TARGET);' % FUNCTION_CTX,
          I('FUNCTION_CODE', 'MODULE_ID', 'RPT_ROW_ID'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit), CALL_FORM of a module, REP.Run_Product of a report'),
]

# ============================================================================= helpers (cloned from gen_apex_spss2130.py)
def q(s):
    """SQL literal; non-ASCII text -> unistr() as in a real APEX export."""
    if s is None:
        return 'null'
    s = str(s)
    if all(ord(ch) < 128 for ch in s):
        return "'" + s.replace("'", "''") + "'"
    out = []
    for ch in s:
        o = ord(ch)
        out.append('\\005C' if ch == '\\' else "''" if ch == "'" else ch if o < 128 else '\\%04X' % o)
    return "unistr('" + ''.join(out) + "')"

def lit(s):
    """long literal: lines joined with wwv_flow_string.join, pieces < 3000 chars"""
    if s is None:
        return 'null'
    if len(s) <= 3000 and '\n' not in s:
        return q(s)
    lines = []
    for line in s.split('\n'):
        parts = [line[i:i + 3000] for i in range(0, len(line), 3000)] or ['']
        lines.append('\n||'.join(q(p) for p in parts))
    return 'wwv_flow_string.join(wwv_flow_t_varchar2(\n' + ',\n'.join(lines) + '))'

_ids = {}
def nid(key, kind):
    """deterministic id <page or shared base><kind 2><seq 6>"""
    if key in _ids:
        return _ids[key]
    page = key.split(':')[0]
    # page-based ids get the SPSS prefix 8 and a trailing 0 (pages 2110 / 211001 exist in 202530 as IMPR2110):
    # 2110 -> 821100..., 211001 -> 82110010...; shared components 82110... (13 digits, never the same length)
    base = int('8' + page + '0') if page.isdigit() and page != str(SHARED_BASE) else SHARED_BASE
    n = sum(1 for k in _ids if k.split(':')[0] == page and _ids[k][len(str(base)):len(str(base)) + 2] == '%02d' % kind) + 1
    _ids[key] = '%d%02d%06d' % (base, kind, n * 10)
    return _ids[key]
def ref(key):
    if key not in _ids:
        raise KeyError('undefined id ' + key)
    return 'wwv_flow_api.id(%s)' % _ids[key]
def fid(name):
    return 'wwv_flow_api.id(%s)' % F345[name]
def call(proc, params, comment=None):
    lines = ['-- ' + comment] if comment else []
    lines.append('wwv_flow_api.%s(' % proc)
    first = True
    for k, v in params:
        if v is None or v == 'null':
            continue
        lines.append('%s%s=>%s' % (' ' if first else ',', k, v))
        first = False
    lines.append(');')
    return '\n'.join(lines)
def block(title, body):
    return 'prompt --%s\nbegin\n%s\nend;\n/\n' % (title, body)
src = lambda s: q('Source: ' + s)
UNCERTAIN = set()

def page_item(page, plug_key, seq, it, form_region=False):
    """create_page_item: attributes as gen_apex_impr1140.page_item (+ Hijri text field and textarea of gen_apex_impr1110)
       it: name, kind, label, column, data_type, pk, req, lov, lov_null, default, mask, maxlen, read_only, hijri, send,
           value_protected, protect, span, newline, hidden_column, comment"""
    name, k = it['name'], it['kind']
    p = [('p_id', 'wwv_flow_api.id(%s)' % nid('%s:item:%s' % (page, name), 4)), ('p_name', q(name))]
    if form_region and it.get('column'):
        p.append(('p_source_data_type', q(it['data_type'])))
        if it.get('pk'):
            p.append(('p_is_primary_key', 'true'))
    if it.get('req'):
        p.append(('p_is_required', 'true'))
    p += [('p_item_sequence', str(seq)), ('p_item_plug_id', ref(it.get('region') or plug_key))]
    if form_region and it.get('column'):
        p.append(('p_item_source_plug_id', ref(plug_key)))
    p += [('p_item_default', q(it.get('default'))), ('p_prompt', q(it.get('label'))), ('p_format_mask', q(it.get('mask')))]
    if form_region and it.get('column'):
        p += [('p_source', q(it['column'])), ('p_source_type', q('REGION_SOURCE_COLUMN'))]
    p.append(('p_display_as', q(k)))
    if it.get('lov'):
        p += [('p_named_lov', q(it['lov'])), ('p_lov_display_null', q(it.get('lov_null', 'YES')))]
        if it.get('lov_null', 'YES') == 'YES' and k == 'NATIVE_SELECT_LIST':
            p.append(('p_lov_null_text', q('-')))
    if it.get('static'):
        # Forms radio group: static values from the XML (RadioButton labels / values)
        p += [('p_lov', q(it['static'])), ('p_lov_display_null', q('NO'))]
        UNCERTAIN.add('NATIVE_RADIOGROUP with an inline STATIC2 LOV, p_attribute_01 (columns) / 02 (page action NONE) - '
                      'no radio group in f345 / f202604')
    if k in ('NATIVE_TEXT_FIELD', 'NATIVE_NUMBER_FIELD', 'NATIVE_POPUP_LOV', 'NATIVE_TEXTAREA', 'NATIVE_DATE_PICKER_JET'):
        p.append(('p_cSize', '30'))
    if it.get('maxlen') and k in ('NATIVE_TEXT_FIELD', 'NATIVE_NUMBER_FIELD', 'NATIVE_POPUP_LOV', 'NATIVE_TEXTAREA'):
        p.append(('p_cMaxlength', str(it['maxlen'])))
    if k == 'NATIVE_TEXTAREA':
        p.append(('p_cHeight', '3'))
    # a decimal Number Field (none in SPSS1900; MIN_TARE_WGT of SPSS1300) has no number_only class: the page 0 handler keeps digits only
    css = number_only.add_class(None) if k == 'NATIVE_NUMBER_FIELD' and not it.get('decimal') else ('hijri-date-default' if it.get('hijri') else None)
    if css:
        p.append(('p_tag_css_classes', q(css)))
    if item_icons.post_text(name, k):
        p.append(('p_post_element_text', q(item_icons.post_text(name, k))))
    if k != 'NATIVE_HIDDEN':
        p.append(('p_begin_on_new_line', q('YES' if it.get('newline', True) else 'NO')))
        if it.get('span'):
            p.append(('p_colspan', str(it['span'])))
        if it.get('hidden_column'):
            p.append(('p_grid_column_css_classes', q('u-hidden')))
    if it.get('display_when'):
        p += [('p_display_when', q(it['display_when'])), ('p_display_when2', q('PLSQL')), ('p_display_when_type', q('EXPRESSION'))]
    ro = it.get('read_only')
    if ro:
        p += [('p_read_only_when', q(ro)), ('p_read_only_when2', q('PLSQL')), ('p_read_only_when_type', q('EXPRESSION'))]
        UNCERTAIN.add('p_read_only_when2 => PLSQL with p_read_only_when_type => EXPRESSION (f345 shows the pattern only for p_display_when)')
    if k != 'NATIVE_HIDDEN':
        p += [('p_field_template', fid('LABEL_REQ' if it.get('req') else 'LABEL_OPT')), ('p_item_template_options', q(ITEM_OPTS))]
    if it.get('hijri'):
        p.append(('p_tag_attributes', q(HIJRI_PLACEHOLDER)))
    p.append(('p_is_persistent', q('N')))
    if it.get('protect'):
        p.append(('p_protection_level', q(it['protect'])))
    if k == 'NATIVE_TEXT_FIELD':
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH'))]
    elif k == 'NATIVE_NUMBER_FIELD':
        if it.get('min') or it.get('max'):   # Forms LowestAllowedValue / HighestAllowedValue -> Minimum / Maximum Value
            p += [('p_attribute_01', q(it.get('min'))), ('p_attribute_02', q(it.get('max')))]
            UNCERTAIN.add('Number Field p_attribute_01 / p_attribute_02 = Minimum / Maximum Value (decimal item; '
                          'the real 21.2 export f202604 sets only p_attribute_03)')
        p += [('p_attribute_03', q('right'))]
    elif k == 'NATIVE_SELECT_LIST':
        p += [('p_attribute_01', q('NONE')), ('p_attribute_02', q('N'))]
    elif k == 'NATIVE_POPUP_LOV':
        p += [('p_attribute_01', q('DIALOG')), ('p_attribute_02', q('FIRST_ROWSET')), ('p_attribute_03', q('N'))]
    elif k == 'NATIVE_RADIOGROUP':
        p += [('p_attribute_01', q('2')), ('p_attribute_02', q('NONE'))]
    elif k == 'NATIVE_CHECKBOX':     # Checkbox Group of a multi-select LOV form (values separated by ':')
        p += [('p_attribute_01', q('1'))]
        UNCERTAIN.add('NATIVE_CHECKBOX (Checkbox Group) page item on a shared LOV, p_attribute_01 = 1 column (not in f345)')
    elif k == 'NATIVE_DATE_PICKER_JET':
        # 04 Show = button, 05 Show Other Months = N, 07 Navigation List for Year = NONE (APEX 21.2 JET date picker);
        # the format mask is the Forms mask dd-mm-yyyy
        p += [('p_attribute_04', q('button')), ('p_attribute_05', q('N')), ('p_attribute_07', q('NONE'))]
        UNCERTAIN.add('NATIVE_DATE_PICKER_JET page item p_attribute_04 button / 05 N / 07 NONE, p_format_mask DD-MM-YYYY '
                      '(no date item in f345 / f202604 / the converted pages; f345 has only the plug-in setting)')
    elif k == 'NATIVE_SINGLE_CHECKBOX':
        # 01 Use Defaults = N, 02 Checked Value = 1, 03 Unchecked Value = 0 (the Forms check box values)
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('1')), ('p_attribute_03', q('0'))]
        UNCERTAIN.add('NATIVE_SINGLE_CHECKBOX page item p_attribute_01 N / 02 1 / 03 0 (as the grid column REC_STATUS of '
                      'f202604; no checkbox page item in f345 / f202604)')
    elif k == 'NATIVE_TEXTAREA':
        p += [('p_attribute_01', q('Y')), ('p_attribute_02', q('N')), ('p_attribute_03', q('N')), ('p_attribute_04', q('BOTH'))]
    elif k == 'NATIVE_DISPLAY_ONLY':
        # p_attribute_01 = Send On Page Submit (N: server value set by processes / FOS; Y: PORT_CD read by FOS)
        p += [('p_attribute_01', q('Y' if it.get('send') else 'N')), ('p_attribute_02', q('LOV' if it.get('lov') else 'VALUE')),
              ('p_attribute_04', q('N')),
              ('p_attribute_05', q('PLAIN'))]
    elif k == 'NATIVE_HIDDEN':
        p += [('p_attribute_01', q(it.get('value_protected') or 'Y'))]
    p.append(('p_item_comment', q(it.get('comment'))))
    return call('create_page_item', p)

def da(page, n, name, event, selection, condition, init, actions, source):
    ek = '%s:da:%s' % (page, name)
    nid(ek, 8)
    prm = [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(n * 10))]
    if selection and selection[0] == 'ITEM':
        prm += [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q(selection[1]))]
    elif selection and selection[0] == 'COLUMN':
        prm += [('p_triggering_element_type', q('COLUMN')), ('p_triggering_region_id', ref(selection[1])),
                ('p_triggering_element', q(selection[2]))]
    elif selection and selection[0] == 'DOCUMENT':
        prm += [('p_triggering_element_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_element', q('document'))]
    elif selection and selection[0] == 'BUTTON':
        prm += [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref(selection[1]))]
        UNCERTAIN.add('button DA: p_triggering_button_id (as page 113001 SEARCH; IMPR1110 uses it)')
    elif selection and selection[0] == 'REGION':
        prm += [('p_triggering_element_type', q('REGION')), ('p_triggering_region_id', ref(selection[1]))]
        UNCERTAIN.add('IG Selection Change DA: p_triggering_element_type REGION + p_bind_event_type '
                      "'NATIVE_IG|REGION TYPE|interactivegridselectionchange' (21.2 export form; not in f345)")
    if condition:
        prm.append(('p_triggering_condition_type', q(condition[0])))
        if condition[1]:
            prm.append(('p_triggering_expression', q(condition[1])))
        UNCERTAIN.add('DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)')
    if event.startswith('custom:'):
        prm += [('p_bind_type', q('bind')), ('p_bind_event_type', q('custom')), ('p_bind_event_type_custom', q(event[7:]))]
    else:
        prm += [('p_bind_type', q('bind')), ('p_bind_event_type', q(event))]
    prm.append(('p_da_event_comment', src('%s.%s / spec 10' % (FORM, source))))
    out = [call('create_page_da_event', prm)]
    seq = {'TRUE': 0, 'FALSE': 0}
    for a in actions:
        res = a.get('result', 'TRUE')
        seq[res] += 10
        ak = '%s:daa:%s:%s:%d' % (page, name, res, seq[res])
        nid(ak, 9)
        base = [('p_id', ref(ak)), ('p_event_id', ref(ek)), ('p_event_result', q(res)),
                ('p_action_sequence', str(seq[res])), ('p_execute_on_page_init', q('Y' if init else 'N'))]
        act = a['action']
        if act == 'FOS':
            base += [('p_action', q('PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE')), ('p_attribute_01', lit(a['code'])),
                     ('p_attribute_02', q(','.join(a['submit']) or None)), ('p_attribute_03', q(','.join(a['ret']) or None)),
                     ('p_attribute_05', q('#SQLERRM#')), ('p_attribute_15', q('suppressChangeEvent:escape-message')),
                     ('p_wait_for_result', q('Y'))]
        elif act == 'SUBMIT':
            base += [('p_action', q('NATIVE_SUBMIT_PAGE')), ('p_attribute_01', q(a['request'])), ('p_attribute_02', q('Y'))]
            UNCERTAIN.add('NATIVE_SUBMIT_PAGE attributes 01 / 02 (f202604 shows the same pair for DELETE)')
        elif act in ('NATIVE_HIDE', 'NATIVE_SHOW', 'NATIVE_SET_FOCUS'):
            base += [('p_action', q(act)), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['items']))]
            if act == 'NATIVE_HIDE':
                base.append(('p_attribute_01', q('N')))
            UNCERTAIN.add('NATIVE_SHOW / NATIVE_HIDE / NATIVE_SET_FOCUS with p_affected_elements items (f345 hides a region only)')
        elif act == 'NATIVE_CONFIRM':
            base += [('p_action', q('NATIVE_CONFIRM')), ('p_attribute_01', q(a['text']))]
            UNCERTAIN.add('NATIVE_CONFIRM with the text in p_attribute_01 (as page 1125); &P2110_CONFIRM_372. substitution in it')
        elif act == 'NATIVE_REFRESH':
            base += [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')),
                     ('p_affected_region_id', ref(a['region']))]
        elif act == 'SET_VALUE':     # as gen_apex_impr1110.py (Static / JavaScript Expression)
            if 'static' in a:
                base += [('p_action', q('NATIVE_SET_VALUE')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['item'])),
                         ('p_attribute_01', q('STATIC_ASSIGNMENT')), ('p_attribute_02', q(a['static'])),
                         ('p_attribute_09', q('N')), ('p_wait_for_result', q('Y'))]
            else:
                base += [('p_action', q('NATIVE_SET_VALUE')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['item'])),
                         ('p_attribute_01', q('JAVASCRIPT_EXPRESSION')), ('p_attribute_05', q(a['js'])),
                         ('p_attribute_09', q('N')), ('p_wait_for_result', q('Y'))]
            UNCERTAIN.add('NATIVE_SET_VALUE attributes 01 / 02 / 05 / 09 (not in f345; as IMPR1110)')
        elif act == 'JS':            # one line: open the SUPPORT_ENTRY dialog (IMPR1110 functions F1 ...)
            base += [('p_action', q('NATIVE_JAVASCRIPT_CODE')), ('p_attribute_01', lit(a['code']))]
        elif act in ('NATIVE_DIALOG_CANCEL', 'NATIVE_DIALOG_CLOSE'):
            base += [('p_action', q(act))]
        elif act == 'NATIVE_ALERT':
            base += [('p_action', q('NATIVE_ALERT')), ('p_attribute_01', q(a['text']))]
            UNCERTAIN.add('NATIVE_ALERT with the text in p_attribute_01 (as page 1140; not in f345)')
        else:
            raise ValueError(act)
        if a.get('when'):     # action client-side condition: (type, item, value)
            base += [('p_client_condition_type', q(a['when'][0])), ('p_client_condition_element', q(a['when'][1])),
                     ('p_client_condition_expression', q(a['when'][2]))]
            UNCERTAIN.add('DA action client-side condition p_client_condition_type EQUALS / p_client_condition_element / '
                          'p_client_condition_expression (Submit EXECUTE_QUERY only when P2110_MFST_EXISTS = Y; not in f345 / f202604)')
        out.append(call('create_page_da_action', base))
    return '\n'.join(out)

def process(key, seq, point, name, code, cond, s, ptype='NATIVE_PLSQL', extra=None, region=None, success=None):
    nid(key, 7)
    prm = [('p_id', ref(key)), ('p_process_sequence', str(seq)), ('p_process_point', q(point))]
    if region:
        prm.append(('p_region_id', ref(region)))
    prm += [('p_process_type', q(ptype)), ('p_process_name', q(name)),
            ('p_process_sql_clob', lit(code) if code else None), ('p_process_clob_language', q('PLSQL') if code else None)]
    prm += (extra or [])
    prm.append(('p_error_display_location', q('INLINE_IN_NOTIFICATION')))
    if cond == 'NEVER':
        prm.append(('p_process_when_type', q('NEVER')))
    elif cond:
        prm += [('p_process_when', q(cond)), ('p_process_when_type', q('EXPRESSION')), ('p_process_when2', q('PLSQL'))]
    if success:
        prm.append(('p_process_success_message', q(success)))
    prm.append(('p_process_comment', src(s)))
    return call('create_page_process', prm)

def ig_region(page, rk, sql, items_submit, cols, uid, empty_msg, search, comment, name, static_id, seq, link=None):
    """read-only Interactive Grid (search grid 115001 / documents grid IMPORTER_DOCS)"""
    out = []
    nid(rk, 1)
    out.append(call('create_page_plug', [
        ('p_id', ref(rk)), ('p_plug_name', q(name)), ('p_region_name', q(static_id)),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(sql)), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_ajax_items_to_submit', q(items_submit)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_comment', src(comment))]))
    filt = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
            ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
            ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true'),
            ('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    for i, (c, h, dt, kind) in enumerate(cols):
        key = '%s:col:%s' % (rk, c)
        nid(key, 2)
        prm = [('p_id', ref(key)), ('p_name', q(c)), ('p_source_type', q('DB_COLUMN')), ('p_source_expression', q(c)),
               ('p_data_type', q(dt)), ('p_is_query_only', 'false')]
        if kind == 'pk':
            prm += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str((i + 1) * 10)), ('p_attribute_01', q('N')),
                    ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'), ('p_is_primary_key', 'true'),
                    ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
        elif kind == 'hidden':
            prm += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str((i + 1) * 10)), ('p_attribute_01', q('N')),
                    ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'), ('p_is_primary_key', 'false'),
                    ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
        elif kind == 'link':
            prm += [('p_item_type', q('NATIVE_LINK')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_link_target', q(link)), ('p_link_text', q('&%s.' % c)), ('p_link_attributes', q('target="_top"'))] + filt
        else:
            prm += [('p_item_type', q('NATIVE_DISPLAY_ONLY')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))] + filt
        out.append(call('create_region_column', prm))
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out.append(call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', uid), ('p_is_editable', 'false'), ('p_lazy_loading', 'true' if search else 'false'),
        ('p_requires_filter', 'false'), ('p_select_first_row', 'true'), ('p_fixed_row_height', 'true'), ('p_pagination_type', q('SET')),
        ('p_show_total_row_count', 'false' if search else 'true'), ('p_no_data_found_message', q(empty_msg)),
        ('p_show_toolbar', 'true'),
        ('p_toolbar_buttons', q('ACTIONS_MENU:RESET' if search else 'SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')),
        ('p_enable_save_public_report', 'false'), ('p_enable_subscriptions', 'true'), ('p_enable_flashback', 'true'),
        ('p_define_chart_view', 'true'), ('p_enable_download', 'true'), ('p_download_formats', q('CSV:HTML:XLSX:PDF')),
        ('p_enable_mail_download', 'true'), ('p_fixed_header', q('PAGE')), ('p_show_icon_view', 'false'), ('p_show_detail_view', 'false')]))
    out.append(call('create_ig_report', [('p_id', ref(rpk)), ('p_interactive_grid_id', ref(gk)), ('p_static_id', q(uid[:-1] + '2')),
                                         ('p_type', q('PRIMARY')), ('p_default_view', q('GRID')),
                                         ('p_show_row_number', 'false'), ('p_settings_area_expanded', 'true')]))
    out.append(call('create_ig_report_view', [('p_id', ref(vk)), ('p_report_id', ref(rpk)), ('p_view_type', q('GRID')),
                                              ('p_stretch_columns', 'true'), ('p_srv_exclude_null_values', 'false'),
                                              ('p_srv_only_display_columns', 'true'), ('p_edit_mode', 'false')]))
    for i, (c, h, dt, kind) in enumerate(cols):
        key = '%s:igc:%s' % (rk, c)
        nid(key, 3)
        out.append(call('create_ig_report_column', [('p_id', ref(key)), ('p_view_id', ref(vk)), ('p_display_seq', str((i + 1) * 10)),
                                                    ('p_column_id', ref('%s:col:%s' % (rk, c))),
                                                    ('p_is_visible', 'false' if kind in ('pk', 'hidden') else 'true'),
                                                    ('p_is_frozen', 'false')]))
    return out

# ============================================================================= generation
def other_lov_ids():
    """ids of the shared LOVs created by the other exports of 203530 (REUSED_LOVS)"""
    out = {}
    for f in OTHER_EXPORTS:
        t = open(f, encoding='utf-8', errors='replace').read()
        for m in re.finditer(r"create_list_of_values\(\n p_id=>wwv_flow_api\.id\((\d+)\)\n,p_lov_name=>'(\w+)'", t):
            out[m.group(2)] = m.group(1)
    return out
OTHER_LOV_IDS = other_lov_ids()

def lov_ref(key):
    if key.startswith('OTHER:'):
        return 'wwv_flow_api.id(%s)' % OTHER_LOV_IDS[key[6:]]
    return ref(key)

def static_region(key, name, sid, seq, parent, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
          ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)),
          ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML'))]
    if condition:
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(condition)),
              ('p_plug_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('region display condition EXPRESSION + p_plug_display_when_cond2 PLSQL (tab pages of SPSS2110)')
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)

# ============================================================================= builders (as SPSS2120)
def lov_id(name):
    """id of a shared LOV of this export or of another 203530 export"""
    key = '%d:lov:%s' % (SHARED_BASE, name)
    return ref(key) if key in _ids else 'wwv_flow_api.id(%s)' % OTHER_LOV_IDS[name]

def tabs_region(pg, key, name, sid, seq, parent, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_TABS')),
          ('p_plug_display_sequence', str(seq)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
          ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML'))]
    if condition == RECORD:
        p += [('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK'))]
    elif condition:
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(condition)),
              ('p_plug_display_when_cond2', q('PLSQL'))]
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)

def hero_region(key, name, sid, seq, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', str(seq)), ('p_attribute_01', q('N')),
         ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y'))]
    if condition == RECORD:
        p += [('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK'))]
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)

def form_region(key, name, sid, seq, table, edit_ops, comment):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)), ('p_query_type', q('TABLE')),
         ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
         ('p_is_editable', 'true' if edit_ops else 'false'), ('p_edit_operations', q(edit_ops)),
         ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
         ('p_plug_comment', src(comment))]
    return call('create_page_plug', p)

def button(pg, key, plug, seq, name, label, icon, css, action, comment, condition=None):
    nid(key, 2)
    p = [('p_id', ref(key)), ('p_button_sequence', str(seq)), ('p_button_plug_id', ref(plug)), ('p_button_name', q(name)),
         ('p_button_action', q(action)), ('p_button_template_options', q('#DEFAULT#:t-Button--iconLeft')),
         ('p_button_template_id', fid('BUTTON')), ('p_button_image_alt', q(label)), ('p_button_position', q('BODY')),
         ('p_icon_css_classes', q(icon)), ('p_button_css_classes', q(css))]
    if condition:
        p += [('p_button_condition', q(condition)), ('p_button_condition2', q('PLSQL')),
              ('p_button_condition_type', q('EXPRESSION'))]
    p.append(('p_button_comment', src(comment)))
    return call('create_page_button', p)

def list_grid(pg, g, parent, link_page, search=False):
    """read-only Interactive Grid of a detail block (a link column opens the Form dialog) or of the search page"""
    out = []
    rk = g['key']
    nid(rk, 1)
    p = [('p_id', ref(rk)), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block']))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
          ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])), ('p_query_type', q('SQL')),
          ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
          ('p_ajax_items_to_submit', q(g['items'])), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS'))]
    if g.get('display'):
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(g['display'])),
              ('p_plug_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('IG region display condition EXPRESSION in a Tabs Container (as SPSS2110 VSSL_PSNGR_STATS)')
    p.append(('p_plug_comment', src(g['src'] + ' / spec 3')))
    out.append(call('create_page_plug', p))
    filt = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
            ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
            ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true'),
            ('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    target = link(link_page) if isinstance(link_page, int) else link_page
    for i, (c, h, dt, kind) in enumerate(g['cols']):
        key = '%s:col:%s' % (rk, c)
        nid(key, 2)
        prm = [('p_id', ref(key)), ('p_name', q(c)), ('p_source_type', q('DB_COLUMN')), ('p_source_expression', q(c)),
               ('p_data_type', q(dt)), ('p_is_query_only', 'false')]
        if kind in ('pk', 'hidden'):
            prm += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str((i + 1) * 10)), ('p_attribute_01', q('N')),
                    ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'),
                    ('p_is_primary_key', 'true' if kind == 'pk' else 'false'), ('p_duplicate_value', 'true'),
                    ('p_include_in_export', 'false')]
        elif kind == 'link':
            prm += [('p_item_type', q('NATIVE_LINK')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_link_target', q(target)), ('p_link_text', q('&%s.' % c))]
            if search:
                prm.append(('p_link_attributes', q('target="_top"')))
            prm += filt
        else:
            prm += [('p_item_type', q('NATIVE_DISPLAY_ONLY')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))] + filt
        out.append(call('create_region_column', prm))
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out.append(call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', g['uid']), ('p_is_editable', 'false'), ('p_lazy_loading', 'true' if search else 'false'),
        ('p_requires_filter', 'false'), ('p_select_first_row', 'true'), ('p_fixed_row_height', 'true'), ('p_pagination_type', q('SET')),
        ('p_show_total_row_count', 'false' if search else 'true'), ('p_no_data_found_message', q(g.get('empty', 'لا توجد بيانات'))),
        ('p_show_toolbar', 'true'),
        ('p_toolbar_buttons', q('ACTIONS_MENU:RESET' if search else 'SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')),
        ('p_enable_save_public_report', 'false'), ('p_enable_subscriptions', 'true'), ('p_enable_flashback', 'true'),
        ('p_define_chart_view', 'true'), ('p_enable_download', 'true'), ('p_download_formats', q('CSV:HTML:XLSX:PDF')),
        ('p_enable_mail_download', 'true'), ('p_fixed_header', q('PAGE')), ('p_show_icon_view', 'false'), ('p_show_detail_view', 'false')]))
    out.append(call('create_ig_report', [('p_id', ref(rpk)), ('p_interactive_grid_id', ref(gk)), ('p_static_id', q(g['uid'][:-1] + '2')),
                                         ('p_type', q('PRIMARY')), ('p_default_view', q('GRID')),
                                         ('p_show_row_number', 'false'), ('p_settings_area_expanded', 'true')]))
    out.append(call('create_ig_report_view', [('p_id', ref(vk)), ('p_report_id', ref(rpk)), ('p_view_type', q('GRID')),
                                              ('p_stretch_columns', 'true'), ('p_srv_exclude_null_values', 'false'),
                                              ('p_srv_only_display_columns', 'true'), ('p_edit_mode', 'false')]))
    for i, (c, h, dt, kind) in enumerate(g['cols']):
        key = '%s:igc:%s' % (rk, c)
        nid(key, 3)
        out.append(call('create_ig_report_column', [('p_id', ref(key)), ('p_view_id', ref(vk)), ('p_display_seq', str((i + 1) * 10)),
                                                    ('p_column_id', ref('%s:col:%s' % (rk, c))),
                                                    ('p_is_visible', 'false' if kind in ('pk', 'hidden') else 'true'),
                                                    ('p_is_frozen', 'false')]))
    UNCERTAIN.add('IG link column to a modal page (p_link_target f?p=...): APEX opens it as a dialog')
    return out

def hide_toolbar(pg, seq):
    ek, ak = '%d:da:Hide' % pg, '%d:daa:Hide:10' % pg
    nid(ek, 8); nid(ak, 9)
    return '\n'.join([
        call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q('Hide')), ('p_event_sequence', str(seq)),
                                      ('p_bind_type', q('bind')), ('p_bind_event_type', q('ready')),
                                      ('p_da_event_comment', src('f345 AGR1100_SEARCH "Hide" (page 0 toolbar not used in a dialog)'))]),
        call('create_page_da_action', [('p_id', ref(ak)), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                       ('p_action_sequence', '10'), ('p_execute_on_page_init', q('Y')), ('p_action', q('NATIVE_HIDE')),
                                       ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', fid('P0_ACTIONS'))])])

def computation(pg, n, item, expr, s):
    key = '%d:comp:%s' % (pg, item)
    nid(key, 5)
    return call('create_page_computation', [
        ('p_id', ref(key)), ('p_computation_sequence', str(n * 10)), ('p_computation_item', q(item)),
        ('p_computation_point', q('BEFORE_HEADER')), ('p_computation_type', q('EXPRESSION')),
        ('p_computation_language', q('PLSQL')), ('p_computation', q(expr)),
        ('p_computation_comment', src('%s %s / spec 9' % (FORM, s)))])

def validation(pg, n, name, item, code, cond, s):
    key = '%d:val:%s' % (pg, name)
    nid(key, 6)
    p = [('p_id', ref(key)), ('p_validation_name', q(name)), ('p_validation_sequence', str(n * 10)),
         ('p_validation', lit(code)), ('p_validation2', q('PLSQL')), ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
         ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION'))]
    if item:
        p.append(('p_associated_item', 'wwv_flow_api.id(%s)' % _ids['%d:item:P%d_%s' % (pg, pg, item)]))
    p += [('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')), ('p_validation_comment', src('%s.%s / spec 7' % (FORM, s)))]
    return call('create_page_validation', p)

# ============================================================================= editable grid (from gen_apex_spss1600.py)
FILTER = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
          ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
          ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true')]

def grid_column(rk, c, seq):
    """c: name, kind (HIDDEN / TEXT / SELECT / DISPLAY), data_type, heading, pk, req, maxlen, lov, query_only, comment"""
    key = '%s:col:%s' % (rk, c['name'])
    nid(key, 2)
    p = [('p_id', ref(key)), ('p_name', q(c['name'])), ('p_source_type', q('DB_COLUMN')), ('p_source_expression', q(c['name'])),
         ('p_data_type', q(c['data_type'])), ('p_is_query_only', 'true' if c.get('query_only') else 'false')]
    k_ = c['kind']
    if k_ == 'HIDDEN':
        p += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str(seq)), ('p_attribute_01', q('Y')),
              ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'),
              ('p_is_primary_key', 'true' if c.get('pk') else 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
    else:
        item_type = dict(TEXT='NATIVE_TEXT_FIELD', SELECT='NATIVE_SELECT_LIST', DISPLAY='NATIVE_DISPLAY_ONLY')[k_]
        p += [('p_item_type', q(item_type)), ('p_heading', q(c['heading'])), ('p_heading_alignment', q('CENTER')),
              ('p_display_sequence', str(seq)), ('p_value_alignment', q('CENTER'))]
        if k_ == 'TEXT':
            p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH'))]
            if c['data_type'] == 'NUMBER':
                p.append(('p_item_css_classes', q(number_only.add_class(None))))
        elif k_ == 'DISPLAY':
            p += [('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))]
        if k_ == 'SELECT':      # as SPSS2110 VISA_TYPE_CD / IMPR1125 SUSPN_SIDE_CD
            p += [('p_lov_type', q('SHARED')), ('p_lov_id', lov_id(c['lov'])), ('p_lov_display_extra', 'false'),
                  ('p_lov_display_null', 'false')]
        if k_ in ('TEXT', 'SELECT'):
            p.append(('p_is_required', 'true' if c.get('req') else 'false'))
        if c.get('maxlen'):
            p.append(('p_max_length', str(c['maxlen'])))
        p += FILTER + [('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    return call('create_region_column', p, c.get('comment'))

def grid_row_columns(rk):
    out = []
    for name, itype, seq, extra in [('APEX$ROW_ACTION', 'NATIVE_ROW_ACTION', 20, []),
                                    ('APEX$ROW_SELECTOR', 'NATIVE_ROW_SELECTOR', 10,
                                     [('p_attribute_01', q('Y')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N'))])]:
        key = '%s:col:%s' % (rk, name)
        nid(key, 2)
        out.append(call('create_region_column', [('p_id', ref(key)), ('p_name', q(name)), ('p_item_type', q(itype)),
                                                 ('p_display_sequence', str(seq))] + extra))
    return out

def editable_grid(rk, uid, edit_ops, cols, hidden, empty_msg, rows):
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out = [call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', uid), ('p_is_editable', 'true'), ('p_edit_operations', q(edit_ops)),
        ('p_lost_update_check_type', q('VALUES')), ('p_add_row_if_empty', 'false'), ('p_submit_checked_rows', 'false'),
        ('p_lazy_loading', 'false'), ('p_requires_filter', 'false'), ('p_select_first_row', 'true'),
        ('p_fixed_row_height', 'true'), ('p_pagination_type', q('SET')), ('p_show_total_row_count', 'true'),
        ('p_no_data_found_message', q(empty_msg)), ('p_show_toolbar', 'true'),
        ('p_toolbar_buttons', q('SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')),
        ('p_enable_save_public_report', 'false'), ('p_enable_subscriptions', 'true'), ('p_enable_flashback', 'true'),
        ('p_define_chart_view', 'true'), ('p_enable_download', 'true'), ('p_download_formats', q('CSV:HTML:XLSX:PDF')),
        ('p_enable_mail_download', 'true'), ('p_fixed_header', q('PAGE')), ('p_show_icon_view', 'false'), ('p_show_detail_view', 'false')])]
    out.append(call('create_ig_report', [('p_id', ref(rpk)), ('p_interactive_grid_id', ref(gk)), ('p_static_id', q(uid[:-1] + '2')),
                                         ('p_type', q('PRIMARY')), ('p_default_view', q('GRID')), ('p_rows_per_page', str(rows)),
                                         ('p_show_row_number', 'false'), ('p_settings_area_expanded', 'true')]))
    UNCERTAIN.add('create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)')
    out.append(call('create_ig_report_view', [('p_id', ref(vk)), ('p_report_id', ref(rpk)), ('p_view_type', q('GRID')),
                                              ('p_stretch_columns', 'true'), ('p_srv_exclude_null_values', 'false'),
                                              ('p_srv_only_display_columns', 'true'), ('p_edit_mode', 'false')]))
    for i, name in enumerate(cols):
        key = '%s:igc:%s' % (rk, name)
        nid(key, 3)
        out.append(call('create_ig_report_column', [('p_id', ref(key)), ('p_view_id', ref(vk)), ('p_display_seq', str(i)),
                                                    ('p_column_id', ref('%s:col:%s' % (rk, name))),
                                                    ('p_is_visible', 'false' if name in hidden else 'true'), ('p_is_frozen', 'false')]))
    return out

def k(pg, name):
    return '%d:plug:%s' % (pg, name)


# ============================================================================= generation
def form_region_shown(key, name, sid, seq, table, edit_ops, comment, condition=None):
    """native Form region (as form_region) with an optional PL/SQL display condition"""
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)), ('p_query_type', q('TABLE')),
         ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
         ('p_is_editable', 'true' if edit_ops else 'false'), ('p_edit_operations', q(edit_ops)),
         ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS'))]
    if condition:
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(condition)),
              ('p_plug_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('region display condition EXPRESSION + p_plug_display_when_cond2 PLSQL (tab pages of SPSS2110)')
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)


def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS2400/f345_spss2400.sql
-- Generated by: Claude Code (scripts/gen_apex_spss2400.py, step 04) from
--               analysis/SPSS2400/SPSS2400_apex_page_spec.md, %s, form SPSS2400 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: query-only native Form region on
--               VSSL_BLS (key ROWID) + editable native Form region on SEA_BL_ACTN_RPTS (key ROWID, i:u:d), FOS +
--               native dynamic actions, one-line calls into package SPSS2400 (version 001) and FORMS_APX.
-- Contents    : component export INTO application 203530: LOVs LOV_RESPONSIBLE_COMMET, LOV_RPT_STA, LOV_COLL_DURTNS,
--               Text Messages of SEA_BL_ACTN_RPTS.ON-ERROR, pages 2400 (main), 240001 (search = LOV_VSSL_BLS /
--               LOV_VSSL_MFSTS). Reuses the page group SPSS (SPSS1100) and the LOVs %s.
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
''' % (DATE, TITLE, ', '.join(REUSED_LOVS))


def other_message_names():
    """Text Message names of the other component exports of the application (one name per message, as SPSS2120)."""
    names = set()
    for d in sorted(os.listdir(os.path.join(ROOT, 'apex'))):
        f = os.path.join(ROOT, 'apex', d, 'f345_%s.sql' % d.lower())
        if d != FORM and os.path.isfile(f):
            names |= set(re.findall(r"create_message\(\s*p_id=>[^\n]*\n,p_name=>'([^']+)'", open(f, encoding='utf-8').read()))
    return names


def shared_components():
    """shared LOVs and Text Messages of this export (as gen_apex_spss2120.py)"""
    out = []
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, cols, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: SPSS2400 ' + s + ' / spec 6')]
        for i, (c, h, dt, visible) in enumerate(lov_apx.column_definitions(cols)):
            ck = '%d:lovc:%s:%s' % (SHARED_BASE, name, c)
            nid(ck, 6)
            b.append(call('create_list_of_values_cols', [
                ('p_id', ref(ck)), ('p_lov_id', ref(key)), ('p_query_column_name', q(c)),
                ('p_heading', q(h)), ('p_display_sequence', str((i + 1) * 10)), ('p_data_type', q(dt))]
                + lov_apx.column_attributes(visible)))
        out.append(block('application/shared_components/user_interface/lovs/' + name.lower(), '\n'.join(b)))
    taken = other_message_names()
    for name, text, s in MESSAGES:
        key = '%d:msg:%s' % (SHARED_BASE, name)
        if name in taken:   # same constraint, other error (ORA-02292 text of a code-table form): FORMS_APX 005
            name = '%s_%s' % (name, re.search(r'ORA-(\d{5})', s).group(1))   # looks up <constraint>_<code> first
        nid(key, 3)
        out.append(block('application/shared_components/globalization/messages/' + name.lower(),
                         call('create_message', [('p_id', ref(key)), ('p_name', q(name)),
                                                 ('p_message_language', q('ar-sa')), ('p_message_text', q(text))],
                              'Source: SPSS2400.%s (constraint %s) / spec 11' % (s, name))))
    UNCERTAIN.add('wwv_flow_api.create_message (Text Message; f345 has none; IMPR1110 / IMPR1120 / IMPR1140 use it) - p_message_language ar-sa')
    return out


def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS2400.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS2400.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-balance-scale" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الشحن البحري</div><div class="cg-hero-t">&P2400_HERO_TITLE.</div>'
            '<div class="cg-hero-d">محاضر الزيادة والنقص على البوالص وسداد غراماتها</div></div></div></div>')
    nid('2400:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('2400:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VSSL_BLS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS2400.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_shown(R_BL, 'البوليصة', 'VSSL_BLS', 10, 'VSSL_BLS', None,
                        'SPSS2400.VSSL_BLS (master, single record, base table VSSL_BLS, query only: Update / Delete Allowed '
                        '= false, the key items only find a BL; key mode ROWID) / spec 3'))
    A(form_region_shown(R_RPT, 'محضر البوليصة', 'SEA_BL_ACTN_RPTS', 20, 'SEA_BL_ACTN_RPTS', 'i:u:d',
                        'SPSS2400.SEA_BL_ACTN_RPTS (1 record, base table SEA_BL_ACTN_RPTS, insert / update / delete; '
                        'PRE-BLOCK: only for a penalty BL (PNLTY_STA <> 0); key mode ROWID) / spec 3', REPORT_SHOWN))
    UNCERTAIN.add('two native Form regions on one page (VSSL_BLS query only, SEA_BL_ACTN_RPTS i:u:d), each with its own '
                  'NATIVE_FORM_INIT and the Process form NATIVE_FORM_DML of the editable one (p_region_id)')
    UNCERTAIN.add('query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT')
    nid('2400:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('2400:branch:STAY')), ('p_branch_name', q('SPSS2400 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:2400:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the BL after EXECUTE_QUERY / COMMIT (P0_PAGE_PK kept) / spec 12'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in HEADER_ITEMS + REPORT_ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        A(page_item(PG, region, seq, it, form_region=True))
    seq = 1000
    for region, name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(col == 'ROWID'), region=region, default=default,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS_2400, 1):
        A(computation(PG, n, PI + item, expr, s))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '2400:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS2400 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS2400 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS2400 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS_2400, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('CALL_FUNCTION: APEX_PAGE.GET_URL of a module page; the report link opens in a new tab (as SPSS2210)')
    return block('application/pages/page_02400', '\n'.join(P_))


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
        ('p_page_comment', src('SPSS2400 CALL_BLS_LOV -> LOV form LOV_VSSL_BLS (BL_SEQ.KEY-LISTVAL, BL_LOV_BUT) and CALL_MFST_LOV '
                               '-> LOV form LOV_VSSL_MFSTS (MFST_NBR.KEY-LISTVAL, MFST_LOV_BUT, several manifests) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة البوالص')), ('p_region_name', q('VSSL_BLS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_VSSL_BLS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='VSSL_BLS_SEARCH', title='البوالص', seq=20, uid='240001000201', empty='لا توجد نتائج',
             sql=SEARCH_SQL, items=','.join(['P240001_SEARCH'] + ['P240001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_VSSL_BLS.LOV_VSSL_BLS (BLs of NVL(P_PORT_CD, P_CURR_PORT_CD), manifest type, optional manifest number / '
                 'date; POST-QUERY owner / agent); one search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:2400:&SESSION.::&DEBUG.:2400:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P240001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_VSSL_BLS query criteria (QBE of BL_SEQ, BL_NBR, owner ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P240001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_VSSL_BLS :PARAMETER.%s (Add_Parameter of SPSS2400 '
                                                    'CALL_BLS_LOV / CALL_MFST_LOV; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS2400 PU CALL_BLS_LOV / CALL_MFST_LOV (Add_Parameter of the header; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_VSSL_BLS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS2400 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_VSSL_BLS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P240001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_VSSL_BLS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P240001_SEARCH'))], refresh],
             'LOV_VSSL_BLS new search criteria / spec 3')]:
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
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    return text

# ============================================================================= checks
def names_of(text, api):
    out = []
    for chunk in text.split('wwv_flow_api.%s(' % api)[1:]:
        m = re.search(r"\n[ ,]p_name=>'([^']+)'", chunk[:chunk.find('\n);')])
        if m: out.append(m.group(1))
    return out

def selfcheck(text):
    problems = (tabs_container.check(text) + ig_column_action.check(text) + never_process.check(text) + ig_sort.check(text) + readonly_text.check(text) + items_to_submit.check(text) + client_condition.check(text)
                + search_page.check(text) + item_icons.check(text) + lov_apx.check(text) + functions_drawer.check_form_page(text)
                + cic_amsg.check_export(text) + (lock_items.check(text) if hasattr(lock_items, 'check') else []))
    ref_txt = open(REF, encoding='utf-8', errors='replace').read()
    others = '\n'.join(open(f, encoding='utf-8', errors='replace').read() for f in OTHER_EXPORTS)
    pkg_txt = re.sub(r'--[^\n]*', '', open(PKG, encoding='utf-8').read())
    if 'wwv_flow_imp' in text: problems.append('wwv_flow_imp found')
    allowed = {'__WORKSPACE_ID__', '__APP_ID__', '__SCHEMA_NAME__', '__ID_OFFSET__'}
    ph = set(re.findall(r'__[A-Z_]+__', text))
    if ph - allowed: problems.append('unexpected placeholders %s' % sorted(ph - allowed))
    if re.search(r'password|pwd', text, re.I): problems.append('password text found')
    code = '\n'.join(l for l in text.splitlines() if not l.startswith('--') and not re.match(r'^[ ,]p_\w*comment=>', l))
    if re.search(r'\bAI_[A-Z]', code): problems.append('AI_ item name found')
    if re.search(r'\bpkg_\w+\.|IMPR\d{4}\.|SPSS(?!2400)\d{4}\.', code, re.I): problems.append('page calls pkg_ / another form package')
    fx = forms_apx_helpers.forms_apx_members(ROOT)
    for name in set(re.findall(r'FORMS_APX\.([A-Z0-9_$]+)', code)):
        if name not in fx: problems.append('FORMS_APX.%s not in forms_apx.sql' % name)
    for m in re.finditer(r'FORMS_APX\.([A-Z0-9_$]+)\(([^()]*(?:\([^()]*\)[^()]*)*)\)', code):
        name, args = m.groups()
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if name in fx and given and not given <= fx[name]:
            problems.append('call FORMS_APX.%s: unknown parameters %s' % (name, sorted(given - fx[name])))
    for j in re.findall(r"p_action=>'NATIVE_JAVASCRIPT_CODE'\n,p_attribute_01=>(.*?)\n(?=[,)])", text, re.S):
        if j.count("',\n") + 1 > 3: problems.append('JavaScript action > 3 lines')
    for bad in ('ON_DEMAND', 'p_javascript_file_urls', 'AJAX_FUNCTION', 'NATIVE_DISABLE', 'NATIVE_ENABLE'):
        if bad in code: problems.append('not allowed: ' + bad)
    defined = re.findall(r'[ ,]p_id=>wwv_flow_api\.id\((\d+)\)', text)
    if len(defined) != len(set(defined)): problems.append('duplicate p_id')
    ref_ids = set(re.findall(r'(?:^|[ ,])p_id=>wwv_flow_api\.id\((\d+)\)', ref_txt))
    if set(defined) & ref_ids: problems.append('ids clash with f345')
    other_ids = set(re.findall(r'(?:^|[ ,])p_id=>wwv_flow_api\.id\((\d+)\)', others))
    if set(defined) & other_ids: problems.append('ids clash with the other component exports: %s' % sorted(set(defined) & other_ids)[:5])
    all_ids = set(re.findall(r'(?:^|[ ,])p_id=>wwv_flow_api\.id\((\d+)\)', '\n'.join(
        open(f, encoding='utf-8', errors='replace').read() for f in ALL_EXPORTS)))
    if set(defined) & all_ids: problems.append('ids clash with a component export of 202530: %s' % sorted(set(defined) & all_ids)[:5])
    if PAGE_GROUP_SPSS not in other_ids: problems.append('page group SPSS %s not in the SPSS1100 export' % PAGE_GROUP_SPSS)
    missing = set(re.findall(r'wwv_flow_api\.id\((\d+)\)', text)) - set(defined) - ref_ids - other_ids
    if missing: problems.append('ids used but defined nowhere: %s' % sorted(missing))
    for k_, v in F345.items():
        if v not in ref_ids: problems.append('f345 id %s (%s) not in f345.sql' % (k_, v))
    ref_items = set(names_of(ref_txt, 'create_flow_item')) | set(names_of(others, 'create_flow_item'))
    for n in names_of(text, 'create_flow_item'):
        if n in ref_items: problems.append('application item %s already exists (f345 / other export)' % n)
    ref_items |= set(names_of(text, 'create_flow_item'))
    for n in ('SSO_APP_USER', 'P_CURR_PORT_CD', 'P_GLOBAL_V_WS_ID', 'V_USR_TYPE', 'P_PORT_TYPE', 'P_MFST_TYPE',
              'P_MFST_PORT_CD', 'P_MFST_NBR', 'P_MFST_DT'):
        if n not in ref_items: problems.append('application item %s not in f345 / the 203530 exports' % n)
    lovs_here = set(re.findall(r"p_lov_name=>'([^']+)'", text))
    other_lovs = set(re.findall(r"p_lov_name=>'([^']+)'", ref_txt + others))
    for n in lovs_here & other_lovs: problems.append('LOV %s already exists (f345 / other export)' % n)
    for n in REUSED_LOVS:
        if n not in OTHER_LOV_IDS: problems.append('reused LOV %s not in the 203530 exports' % n)
    for n in set(re.findall(r"p_named_lov=>'([^']+)'", text)):
        if n not in lovs_here | other_lovs: problems.append('named LOV %s not defined' % n)
    spec_raw = open(PKG, encoding='utf-8').read()
    body_raw = open(PKG.replace('_spec.sql', '_body.sql'), encoding='utf-8').read()
    members = {}
    for m in re.finditer(r'(?ms)^\s*(?:PROCEDURE|FUNCTION)\s+(\w+)\s*(\((.*?)\))?\s*(?:RETURN\s+\w+\s*)?;', pkg_txt):
        members[m.group(1).upper()] = set(re.findall(r'(?m)(?:^|,|\()\s*([A-Z_0-9$]+)\s+(?:IN|OUT)\b', m.group(3) or ''))
    for m in re.finditer(r'SPSS2400\.([A-Z_0-9]+)(\(([^()]*(?:\([^()]*\)[^()]*)*)\))?', code):
        name, args = m.group(1), m.group(3) or ''
        if name not in members:
            problems.append('SPSS2400.%s not in spss2400_spec.sql' % name)
            continue
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if given - members[name]:
            problems.append('call SPSS2400.%s: unknown parameters %s' % (name, sorted(given - members[name])))
    for name in re.findall(r"p_(?:name|process_name|validation_name)=>'([^']*)'", text):
        if '.' in name and ' ' not in name and not name.startswith('P'): problems.append('dot in component name ' + name)
    page_items_ = set(names_of(text, 'create_page_item'))
    for n in page_items_:
        if len(n.encode()) > 30: problems.append('page item name longer than 30 bytes: ' + n)
    app_items = ref_items | {'APP_USER', 'REQUEST', 'APP_ID'}
    for b in set(re.findall(r"(?<![\w$&])[:](P\d+_\w+|P_\w+|G_\w+|SSO_APP_USER|V_USR_TYPE|P0_PAGE_PK)\b", code)):
        if b not in page_items_ | app_items and not b.startswith('P0_'): problems.append('bind :%s has no item' % b)
    for b in set(re.findall(r"&(P\d+_\w+)\.", code)):
        if b not in page_items_ and not b.startswith('P0_'): problems.append('substitution &%s. has no item' % b)
    for b in set(re.findall(r"p_attribute_0[23]=>'([^']+)'", code)):
        for i in b.split(','):
            if re.match(r'P\d+_', i) and i not in page_items_: problems.append('FOS item %s missing' % i)
    if text.count('\nbegin\n') != text.count('\nend;\n/'): problems.append('begin/end not balanced')
    if "p_name=>'NUMBER ONLY'" in text: problems.append('NUMBER ONLY DA on a form page (it belongs to page 0)')
    for c in text.split('wwv_flow_api.create_page_item(')[1:]:
        c = c[:c.find('\n);')]
        if "p_display_as=>'NATIVE_NUMBER_FIELD'" in c and number_only.CLASS not in c and not any(
                re.search(r"p_name=>'P\d+_%s'" % d, c) for d in DECIMAL_ITEMS):
            problems.append('number field without class %s' % number_only.CLASS)
    for p in parameter_names.unqualified_in_sql(spec_raw, body_raw):
        problems.append('package body: parameter not qualified inside SQL: %s' % (p,))
    problems += ['package: BOOLEAN %s inside SQL in %s (no BOOLEAN in SQL on 12.1.0.2: ORA-00920)' % (b, m)
                 for m, b, _ in parameter_names.boolean_in_sql(spec_raw, body_raw)]
    problems += ['package: exception %s does not exist (PLS-00201): %s' % (x, l)
                 for x, l in parameter_names.unknown_exceptions(spec_raw, body_raw)]
    for p in parameter_names.private_functions_in_sql(spec_raw, body_raw):
        problems.append('package body: private function inside SQL: %s' % (p,))
    if re.search(r'\b[IO]{1,2}_[A-Z]\w*\s+(IN|OUT)\b', spec_raw): problems.append('I_ / IO_ / O_ parameter in the spec')
    for name in re.findall(r'(?m)^\s*(?:PROCEDURE|FUNCTION)\s+(\w+)', spec_raw + body_raw):
        if len(name.encode()) > 30: problems.append('identifier longer than 30 bytes: ' + name)
    for name in re.findall(r'(?m)^\s+([A-Z_0-9]+)\s+(?:IN|OUT)\b', spec_raw):
        if len(name.encode()) > 30: problems.append('parameter longer than 30 bytes: ' + name)
    problems += ['package: FORMS_APX helper copy %s' % (x,) for x in forms_apx_helpers.leftovers(body_raw)]
    problems += ['package: %s' % (x,) for x in forms_apx_helpers.unknown_calls(body_raw, ROOT)]
    counts = {k_: len(re.findall(r'wwv_flow_api\.%s\(' % k_, text)) for k_ in [
        'create_page', 'create_page_plug', 'create_page_item', 'create_page_button', 'create_page_validation',
        'create_page_process', 'create_page_da_event', 'create_page_da_action', 'create_page_computation', 'create_page_branch',
        'create_region_column', 'create_interactive_grid', 'create_ig_report_column', 'create_list_of_values', 'create_flow_item',
        'create_message']}
    counts['NATIVE_JAVASCRIPT_CODE actions'] = text.count("p_action=>'NATIVE_JAVASCRIPT_CODE'")
    counts['FOS actions'] = text.count("p_action=>'PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE'")
    return problems, counts, sorted(ph)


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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS2400', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS2400', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
