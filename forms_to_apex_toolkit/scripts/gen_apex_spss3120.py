# -*- coding: utf-8 -*-
"""
gen_apex_spss3120.py - step 04: APEX 21.2 component export of SPSS3120 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS3120: entries (gate-in) of the items of an export sea BL - master block VSSL_BL_ITEMS (single record, never saved:
the keys port / manifest type 2 or 6 / manifest number / BL sequence / item sequence choose the item) and detail block
BL_ITEM_ENTRIES (relation CGFK$BIN_VBI_FK, insert / update / delete: the quantity and weight entered for the item).
Layout: page 3120 = native Form region VSSL_BL_ITEMS (key ROWID = P0_PAGE_PK, fetch only; typed keys -> DAs -> Submit
EXECUTE_QUERY) + editable Interactive Grid BL_ITEM_ENTRIES (PL/SQL row save SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW, keys from
the open item); LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS = Popup LOVs on the column items MFST_NBR / BL_SEQ /
ITEM_SEQ with Additional Outputs = the :GLOBAL values and cascading parents MFST_TYPE -> MFST_NBR / MFST_DT -> BL_SEQ ->
ITEM_SEQ (LOV_APX 021; no _PK item: MFST_NBR repeats, so its Popup LOV has no manual entry - typing opens the list
already searched; user 2026-12-02); search page
312001 = page 0 SEARCH (the BL items of the export manifests of the port); list dialog 9014 = LOV form LOV_BL_ENTRD_ITEMS (functions DSP_ITEM_ENTRS / DSP_DT_ENTRS /
DSP_BL_ENTRS); function ENTR_ALL_BL_ITEMS on submit (SPSS2400 pattern CHECK_FUNCTION -> confirm -> CALL_FUNCTION).
New LOVs LOV_EXPORT_MFST_TYPES (static), LOV_ENTRY_TYPES, LOV_BL_ITEM_ENTRY_LOC (LOV_APX.REFERENCE_CODES),
LOV_MANIFEST_NUMBERS, LOV_MANIFEST_BLS, LOV_MANIFEST_BL_ITEMS (LOV_APX 017); Text Messages BIN_PK,
BIN_VBI_FK.
Model: scripts/gen_apex_spss2410.py (helpers, checks, Form region VSSL_BL_ITEMS), grid from gen_apex_spss2140.py, list
dialog from gen_apex_spss2130.py, functions from gen_apex_spss2400.py.

Design: analysis/SPSS3120/SPSS3120_apex_page_spec.md. The design data is in this file (ITEMS, HIDDEN, PROCESSES, DAS ...):
change it here and re-run.

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOVs, items, ids)
  apex/*/f345_*.sql                   every component export (id clashes)
  plsql/SPSS3120/spss3120_spec.sql    members of package SPSS3120 (checks)
Writes
  apex/SPSS3120/f345_spss3120.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS3120/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss3120.py
"""
import os, re, sys, json, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import number_only      # Number Field items: CSS class number_only + one page-load handler on page 0
import page_popup_lov   # Popup LOV Additional Outputs: readonly Text Field targets, no second lookup (user 2026-12-05)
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
PKG = os.path.join(ROOT, 'plsql', 'SPSS3120', 'spss3120_spec.sql')
OUT = os.path.join(ROOT, 'apex', 'SPSS3120', 'f345_spss3120.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + 'SPSS3120' + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
DATE, STAMP = '2026-12-01', '20261201000000'
FORM = 'SPSS3120'
PG, PG_SEARCH, PG_ENTRIES = 3120, 312001, 9014
PI = 'P3120_'
SHARED_BASE = 83120                # SPSS forms: 8 + form number
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
TITLE = 'إدخال أصناف بوالص الصادر'
SAVED = 'تم الحفظ بنجاح'

F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322')
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI
DATETIME_MASK = 'DD-MM-YYYY HH24:MI:SS'

# ============================================================================= design data (spec sections 3-12)
APP_ITEMS = []      # no application item (P_CURR_PORT_CD, P_CLASS_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID are f345 items)
LOVS = [   # name, LOV_APX call (None = static), static values, source
    ('LOV_EXPORT_MFST_TYPES', None, [('مانفيست صادر بضائع', '2'), ('صادر ايداع', '6')],
     "FORM.WHEN-NEW-FORM-INSTANCE populate_list VSSL_BL_ITEMS.MFST_TYPE (CG_REF_CODES MFST_TYPES, RV_LOW_VALUE IN ('2', '6'); "
     'labels of the XML list)'),
    ('LOV_ENTRY_TYPES', lov_apx.call('REFERENCE_CODES', P_DOMAIN='ENTRY_TYPES'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS BL_ITEM_ENTRIES.ENTRY_TYPE_CD (CG_REF_CODES ENTRY_TYPES; XML list 1 حاوية كاملة, 2 طرود, '
     '3 شحنة سائلة, 4 سايب, 5 وحدة)'),
    ('LOV_BL_ITEM_ENTRY_LOC', lov_apx.call('REFERENCE_CODES', P_DOMAIN='BL_ITEM_ENTRY_LOC'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS BL_ITEM_ENTRIES.ENTRY_LOC_CD (CG_REF_CODES BL_ITEM_ENTRY_LOC; XML list 1 البوابة الجمركية, '
     '2 المتروكات, 3 الساحة الجمركية, 4 منطقة الايداع; the class filter of WHEN-NEW-FORM-INSTANCE = validation, D3)'),
    # LOV forms of the typed keys as Popup LOVs (user request 2026-12-02): name, LOV_APX call, list columns (4th value =
    # hidden column, only an Additional Output), source
    ('LOV_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P3120_PORT_CD', P_MFST_TYPE_ITEM='P3120_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'), ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'MFST_NBR.KEY-LISTVAL / MF_LOV_BUT -> PU CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS (:GLOBAL.MFST_NBR)'),
    ('LOV_MANIFEST_BLS', lov_apx.call('LOV_MANIFEST_BLS', P_PORT_ITEM='P3120_PORT_CD', P_MFST_TYPE_ITEM='P3120_MFST_TYPE',
                                      P_MFST_NBR_ITEM='P3120_MFST_NBR', P_MFST_DT_ITEM='P3120_MFST_DT'),
     [('D', 'مسلسل البوليصة', 'NUMBER'), ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2'), ('OWNER_NAME', 'مالك البوليصة', 'VARCHAR2'),
      ('OWNER_ENG_NAME', 'مالك انجليزى', 'VARCHAR2'), ('BL_CNTNRS_QTY', 'عدد الحاويات', 'NUMBER'),
      ('BL_TOT_ITEMS', 'عدد الأصناف', 'NUMBER'), ('AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2')],
     'BL_SEQ.KEY-LISTVAL / BL_LOV_BUT -> PU CALL_MFST_BLS_LOV -> LOV form LOV_VSSL_BLS (:GLOBAL.BL_SEQ)'),
    ('LOV_MANIFEST_BL_ITEMS', lov_apx.call('LOV_MANIFEST_BL_ITEMS', P_PORT_ITEM='P3120_PORT_CD', P_MFST_TYPE_ITEM='P3120_MFST_TYPE',
                                           P_MFST_NBR_ITEM='P3120_MFST_NBR', P_MFST_DT_ITEM='P3120_MFST_DT',
                                           P_BL_SEQ_ITEM='P3120_BL_SEQ'),
     [('D', 'مسلسل الصنف', 'NUMBER'), ('ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2'), ('ITEM_MARK', 'علامة الصنف/الشاسيه', 'VARCHAR2'),
      ('CNTNR_SEQ', 'مسلسل الحاوية', 'NUMBER'), ('CNTNR_MRK', 'علامة الحاوية', 'VARCHAR2')],
     'ITEM_SEQ.KEY-LISTVAL / BLI_LOV_BUT -> PU CALL_BL_ITEMS_LOV -> LOV form LOV_VSSL_BL_ITEMS (:GLOBAL.ITEM_SEQ)'),
]
POPUP_LOVS = LOVS[-3:]
LOVS = LOVS[:-3]
REUSED_LOVS = []
MESSAGES = [   # BL_ITEM_ENTRIES.ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO texts (MSGGETTEXT = CIC_AMSG mess_list) - apex_error_handler
    ('BIN_PK', 'يوجد سجل سابق بنفس البيانات الرئيسية', 'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, BIN_PK; Forms text)'),
    ('BIN_VBI_FK', cic_amsg.msg_get_text(13, 'This <p1> does not exist', 'رمز الجمرك,رقم المانفيست,تاريخ المانفيست,نوع الما'),
     'BL_ITEM_ENTRIES.ON-ERROR (ORA-02291, MSGGETTEXT 13; parameter text truncated as in Forms)'),
]
DECIMAL_ITEMS = ()

# ----------------------------------------------------------------------------- page 3120
R = '3120:plug:VSSL_BL_ITEMS'
R_ENTRIES = '3120:plug:BL_ITEM_ENTRIES'
RECORD = ':P0_PAGE_PK IS NOT NULL'
NO_RECORD = ':P0_PAGE_PK IS NULL'
HIJRI = '&P3120_HIJRI_DATE_FORMAT.'
D_ = lambda s: dict(send=True, src=s)
# items in canvas order: region, name, column, type, label, data type, newline, span, extra
ITEMS = [
    (R, 'PORT_CD', 'PORT_CD', 'NATIVE_DISPLAY_ONLY', 'رمز الجمرك', 'NUMBER', True, 2,
     D_('VSSL_BL_ITEMS.PORT_CD (Required; := :PARAMETER.P_CURR_PORT_CD in WHEN-NEW-FORM-INSTANCE / WHEN-CREATE-RECORD, '
        'MAKE_FIELD_ENTRABLE FALSE; LOV CGFK$VSSL_BL_ITEMS_PORT_CD never shown)')),
    (R, 'L_SDP_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 3,
     dict(src='VSSL_BL_ITEMS.L_SDP_PORT_NAME (non-database; WHEN-CREATE-RECORD SD_PORTS / POST-QUERY)')),
    (R, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_SELECT_LIST', 'نوع المانفيست', 'NUMBER', False, 3,
     dict(lov='LOV_EXPORT_MFST_TYPES', lov_null='NO', default='2', req_label=True, read_only=RECORD,
          src='VSSL_BL_ITEMS.MFST_TYPE (list item, InitializeValue 2; Update Allowed = false: read-only when a record is open; WHEN-NEW-FORM-INSTANCE list MFST_TYPES 2 / 6; '
              'WHEN-VALIDATE-ITEM = Designer FK check)')),
    (R, 'MFST_NBR', 'MFST_NBR', 'NATIVE_POPUP_LOV', 'رقم المانفيست', 'NUMBER', False, 2,
     dict(maxlen=7, req_label=True, lov='LOV_MANIFEST_NUMBERS', cascade='P3120_MFST_TYPE', read_only=RECORD,
          outputs='MFST_DT:P3120_MFST_DT,VSSL_ARBC_NAME:P3120_L_SHP_VSSL_ARBC_NAME',
          src='VSSL_BL_ITEMS.MFST_NBR (Update Allowed = false: read-only when a record is open, CLEAR for new keys; WHEN-VALIDATE-ITEM 18-570 / date / vessel; KEY-LISTVAL / MF_LOV_BUT -> LOV form '
              'LOV_VSSL_MFSTS = Popup LOV; the number repeats every year: no manual entry (a typed number opens the list '
              'searched by it, the user picks the manifest) so the chosen row gives :GLOBAL.MFST_DT / vessel = Additional '
              'Outputs, no look-up; cascading parent MFST_TYPE)')),
    (R, 'MFST_DT', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ المانفيست', 'DATE', False, 2,
     dict(mask=HIJRI, send=True,
          src='VSSL_BL_ITEMS.MFST_DT (Hijri, Required; :GLOBAL.MFST_DT of the LOV form = Additional Output of the '
              'P3120_MFST_NBR Popup LOV)')),
    (R, 'L_SHP_VSSL_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'الباخرة', None, True, 4,
     dict(src='VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME (non-database; MFST_NBR.WHEN-VALIDATE-ITEM / POST-QUERY SHIPS)')),
    (R, 'BL_SEQ', 'BL_SEQ', 'NATIVE_POPUP_LOV', 'مسلسل البوليصة', 'NUMBER', False, 2,
     dict(maxlen=10, req_label=True, lov='LOV_MANIFEST_BLS', manual=True, outputs='BL_NBR:P3120_L_VB_BL_NBR', read_only=RECORD,
          cascade='P3120_MFST_TYPE,P3120_MFST_NBR,P3120_MFST_DT',
          src='VSSL_BL_ITEMS.BL_SEQ (Update Allowed = false: read-only when a record is open; WHEN-VALIDATE-ITEM -> DISP_BL_DATA, 18-440; KEY-LISTVAL / BL_LOV_BUT -> LOV form '
              'LOV_VSSL_BLS = Popup LOV, typing allowed)')),
    (R, 'L_VB_BL_NBR', None, 'NATIVE_DISPLAY_ONLY', 'رقم البوليصة', None, False, 3,
     dict(src='VSSL_BL_ITEMS.L_VB_BL_NBR (non-database; DISP_BL_DATA / POST-QUERY VSSL_BLS)')),
    (R, 'L_DCLTN_DCLTN_NBR', None, 'NATIVE_DISPLAY_ONLY', 'رقم البيان', None, True, 3,
     dict(src='VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR (non-database; POST-QUERY / DISP_BL_DATA DECLARATIONS / STATS_DCLTNS)')),
    (R, 'L_DCLTN_DCLTN_DT', None, 'NATIVE_DISPLAY_ONLY', 'تاريخ البيان', None, False, 2,
     dict(src='VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT (non-database, format mi-mm-yyyy = Hijri text; POST-QUERY)')),
    (R, 'L_DCLTN_DCLTN_STA_CD', None, 'NATIVE_DISPLAY_ONLY', 'حالة البيان', None, False, 2,
     dict(src='VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD (non-database; POST-QUERY)')),
    (R, 'L_DCLTN_ST_STA_DESC', None, 'NATIVE_DISPLAY_ONLY', 'وصف حالة البيان', None, False, 5,
     dict(src='VSSL_BL_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC (page item name > 30 bytes: DCLTN_ dropped; non-database; POST-QUERY DCLTN_STATUS / CG_REF_CODES STATS_STATUS)')),
    (R, 'ITEM_SEQ', 'ITEM_SEQ', 'NATIVE_POPUP_LOV', 'مسلسل الصنف', 'NUMBER', True, 2,
     dict(maxlen=5, req_label=True, lov='LOV_MANIFEST_BL_ITEMS', manual=True, cascade='P3120_BL_SEQ', read_only=RECORD,
          outputs='ITEM_GDS_DESC:P3120_ITEM_GDS_DESC,ITEM_MARK:P3120_ITEM_MARK,CNTNR_SEQ:P3120_CNTNR_SEQ,'
                  'CNTNR_MRK:P3120_L_VC_CNTNR_MRK',
          src='VSSL_BL_ITEMS.ITEM_SEQ (Update Allowed = false: read-only when a record is open; WHEN-VALIDATE-ITEM: BL / declaration checks + DISP_ITEM_DATA; KEY-LISTVAL / '
              'BLI_LOV_BUT -> LOV form LOV_VSSL_BL_ITEMS = Popup LOV, typing allowed)')),
    (R, 'ITEM_GDS_DESC', 'ITEM_GDS_DESC', 'NATIVE_DISPLAY_ONLY', 'وصف الصنف', 'VARCHAR2', False, 6,
     D_('VSSL_BL_ITEMS.ITEM_GDS_DESC (DISP_ITEM_DATA)')),
    (R, 'GDS_TYPE_CD', 'GDS_TYPE_CD', 'NATIVE_DISPLAY_ONLY', 'نوع البضاعة', 'NUMBER', False, 1,
     D_('VSSL_BL_ITEMS.GDS_TYPE_CD (DISP_ITEM_DATA; Required = true is a Designer flag of a column never entered here)')),
    (R, 'L_SGT_GDS_TYPE_DESC', None, 'NATIVE_DISPLAY_ONLY', 'وصف نوع البضاعة', None, False, 3,
     dict(src='VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC (non-database; DISP_ITEM_DATA / POST-QUERY SEA_GOODS_TYPES)')),
    (R, 'ITEM_MARK', 'ITEM_MARK', 'NATIVE_DISPLAY_ONLY', 'العلامة المميزة', 'VARCHAR2', True, 4,
     D_('VSSL_BL_ITEMS.ITEM_MARK (DISP_ITEM_DATA; mark / chassis)')),
    (R, 'CNTNR_SEQ', 'CNTNR_SEQ', 'NATIVE_DISPLAY_ONLY', 'الحاوية', 'NUMBER', False, 2,
     D_('VSSL_BL_ITEMS.CNTNR_SEQ (DISP_ITEM_DATA; no container -> BL_ITEM_ENTRIES.ENTRY_TYPE_CD := 2, not entrable)')),
    (R, 'L_VC_CNTNR_MRK', None, 'NATIVE_DISPLAY_ONLY', 'علامة الحاوية', None, False, 3,
     dict(src='VSSL_BL_ITEMS.L_VC_CNTNR_MRK (non-database; DISP_ITEM_DATA / POST-QUERY VSSL_CNTNRS)')),
    (R, 'L_CNTT_CNTNR_TYPE', None, 'NATIVE_DISPLAY_ONLY', 'نوع الحاوية', None, False, 3,
     dict(src='VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE (non-database; DISP_ITEM_DATA / POST-QUERY CNTNR_TYPES)')),
    (R, 'ACTL_QTY', 'ACTL_QTY', 'NATIVE_DISPLAY_ONLY', 'إجمالي الكمية', 'NUMBER', True, 3,
     dict(D_('VSSL_BL_ITEMS.ACTL_QTY (DISP_ITEM_DATA)'), default='0')),
    (R, 'L_PT_PKG_TYPE_DESC', None, 'NATIVE_DISPLAY_ONLY', 'نوع الطرد', None, False, 3,
     dict(src='VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC (non-database; DISP_ITEM_DATA / POST-QUERY PKG_TYPES)')),
    (R, 'ACTL_WGT', 'ACTL_WGT', 'NATIVE_DISPLAY_ONLY', 'إجمالي الوزن', 'NUMBER', False, 3,
     dict(D_('VSSL_BL_ITEMS.ACTL_WGT (DISP_ITEM_DATA)'), default='0')),
    (R, 'TOT_ENTRD_QTY', None, 'NATIVE_DISPLAY_ONLY', 'إجمالي الكمية المدخلة', None, True, 3,
     dict(default='0', src='VSSL_BL_ITEMS.TOT_ENTRD_QTY (non-database; DSP_QTYS SUM(BL_ITEM_ENTRIES.ENTRD_QTY))')),
    (R, 'REST_QTY', None, 'NATIVE_DISPLAY_ONLY', 'متبقي الكمية بانتظار الإدخال', None, False, 3,
     dict(default='0', src='VSSL_BL_ITEMS.REST_QTY (non-database; DSP_QTYS ACTL_QTY - TOT_ENTRD_QTY)')),
    (R, 'TOT_ENTRD_WT', None, 'NATIVE_DISPLAY_ONLY', 'إجمالي الوزن المدخل', None, False, 3,
     dict(default='0', src='VSSL_BL_ITEMS.TOT_ENTRD_WT (non-database; DSP_QTYS SUM(BL_ITEM_ENTRIES.ENTRD_WT))')),
    (R, 'REST_WT', None, 'NATIVE_DISPLAY_ONLY', 'متبقي الوزن بانتظار الإدخال', None, False, 3,
     dict(default='0', src='VSSL_BL_ITEMS.REST_WT (non-database; DSP_QTYS ACTL_WGT - TOT_ENTRD_WT)')),
]
HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_BL_ITEMS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R, 'PKG_TYPE_CD', 'PKG_TYPE_CD', 'NUMBER', 'Y', None, 'VSSL_BL_ITEMS.PKG_TYPE_CD (Visible = false; key of the package type)'),
    (R, 'L_VM_SHIP_CD', None, None, 'Y', None, 'VSSL_BL_ITEMS.L_VM_SHIP_CD (non-database, Visible = false; POST-QUERY)'),
    (R, 'L_VB_BL_STG_CD', None, None, 'Y', None, 'VSSL_BL_ITEMS.L_VB_BL_STG_CD (non-database, Visible = false; POST-QUERY)'),
    (R, 'L_SGT_MARK_REQ', None, None, 'Y', None, 'VSSL_BL_ITEMS.L_SGT_MARK_REQ (non-database, Visible = false; POST-QUERY)'),
    (R, 'L_VC_CNTNR_TYPE_CD', None, None, 'Y', None, 'VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD (non-database, Visible = false; POST-QUERY)'),
    (R, 'L_VB_STATS_DCLTN_ISN', None, None, 'Y', None,
     'VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN (non-database, Visible = false; POST-QUERY / DISP_BL_DATA)'),
    (R, 'L_VB_DCLTN_ISN', None, None, 'Y', None, 'VSSL_BL_ITEMS.L_VB_DCLTN_ISN (non-database, Visible = false; POST-QUERY / DISP_BL_DATA)'),
    (R, 'PRINT_CNT', None, None, 'Y', None, 'VSSL_BL_ITEMS.PRINT_CNT (non-database, Visible = false; declaration print count)'),
    (R, 'L_DCLTN_EDI_STA_CD', None, None, 'Y', None, 'VSSL_BL_ITEMS.L_DCLTN_EDI_STA_CD (non-database, Visible = false; POST-QUERY)'),
    (R, 'BL_EXISTS', None, None, 'N', 'N', 'BL_SEQ.WHEN-VALIDATE-ITEM: Y = the BL has items -> EXECUTE_QUERY; default N'),
    (R, 'ITEM_EXISTS', None, None, 'N', 'N', 'ITEM_SEQ.WHEN-VALIDATE-ITEM: Y = the item may be opened -> EXECUTE_QUERY; default N'),
    (R, 'ENTRIES_LOCKED', None, None, 'Y', None,
     'MAKE_BLOCK_QUERY_ONLY(BL_ITEM_ENTRIES) of both WHEN-NEW-RECORD-INSTANCE triggers: alert text of the failing check (grid read only)'),
    (R, 'ENTRY_LOC_DEFAULT', None, None, 'Y', None,
     'FORM.WHEN-NEW-FORM-INSTANCE: default of BL_ITEM_ENTRIES.ENTRY_LOC_CD (3 for P_CLASS_CD 22, else 1)'),
    (R, 'ENTRY_ROW_ID', None, None, 'N', None, 'current BL_ITEM_ENTRIES record = the selected grid row (DSP_DT_ENTRS ENTRY_DT)'),
    (R, 'ENTRY_MESSAGE', None, None, 'N', None, 'success message of the grid save (+ X-ray notice of BL_ITEM_ENTRIES.POST-INSERT)'),
    (R, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R, 'CONFIRM_TEXT', None, None, 'N', None, 'STR.DISPARBMSG(18, 209, CONFIRM) text of ENTR_ALL_BL_ITEMS (FOS CHECK_FUNCTION)'),
    (R, 'CALL_URL', None, None, 'N', None, 'URL of the list dialog 9014 (FOS SPSS3120.CALL_FUNCTION)'),
    (R, 'CALL_TARGET', None, None, 'N', None, 'how to open P3120_CALL_URL (DIALOG / SUBMIT / NONE)'),
    (R, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS (Forms COMMIT)'),
    (R, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID'),
    (R, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]
KEYS_SUBMIT = ['P3120_PORT_CD', 'P3120_MFST_TYPE', 'P3120_MFST_NBR', 'P3120_MFST_DT', 'P3120_BL_SEQ']
KEYS = ('P_PORT_CD => :P3120_PORT_CD, P_MFST_TYPE => :P3120_MFST_TYPE, P_MFST_NBR => :P3120_MFST_NBR, '
        'P_MFST_DT => :P3120_MFST_DT, P_BL_SEQ => :P3120_BL_SEQ')

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).',
    '-- page 0 SEARCH (f345 search page <page>01; Forms: query mode of VSSL_BL_ITEMS): the BL items of the export',
    '-- manifests of the port, narrowed by the header keys already typed (D1). No ORDER BY (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vbi.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               vbi.mfst_nbr, FORMS_APX.HIJRI_TEXT(vbi.mfst_dt) AS mfst_dt, shp.vssl_arbc_name AS l_shp_vssl_arbc_name,',
    '               vbi.bl_seq, vb.bl_nbr AS l_vb_bl_nbr, vbi.item_seq, vbi.item_gds_desc, vbi.item_mark,',
    '               vbi.cntnr_seq, vc.cntnr_mrk AS l_vc_cntnr_mrk',
    '          FROM vssl_bl_items vbi, vssl_bls vb, vssl_mfsts vm, ships shp, vssl_cntnrs vc',
    '         WHERE vbi.port_cd = :P312001_P_PORT_CD AND vbi.mfst_type = :P312001_P_MFST_TYPE',
    '           AND (:P312001_P_MFST_NBR IS NULL OR vbi.mfst_nbr = :P312001_P_MFST_NBR)',
    '           AND (:P312001_P_MFST_DT IS NULL OR vbi.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P312001_P_MFST_DT))',
    '           AND (:P312001_P_BL_SEQ IS NULL OR vbi.bl_seq = :P312001_P_BL_SEQ)',
    '           AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr',
    '           AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq',
    '           AND vm.port_cd = vbi.port_cd AND vm.mfst_type = vbi.mfst_type AND vm.mfst_nbr = vbi.mfst_nbr',
    '           AND vm.mfst_dt = vbi.mfst_dt',
    '           AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd',
    '           AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
    '           AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq) x',
    " WHERE (:P312001_SEARCH IS NULL OR INSTR(UPPER(x.mfst_nbr || '|' || x.mfst_dt || '|' || x.l_shp_vssl_arbc_name || '|' ||",
    "                   x.bl_seq || '|' || x.l_vb_bl_nbr || '|' || x.item_seq || '|' || x.item_gds_desc || '|' ||",
    "                   x.item_mark || '|' || x.l_vc_cntnr_mrk), UPPER(TRIM(:P312001_SEARCH))) > 0)"])
SEARCH_COLUMNS = [   # page 0 SEARCH: the BL items with their manifest / BL columns
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'text'),
    ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'), ('L_SHP_VSSL_ARBC_NAME', 'الباخرة', 'VARCHAR2', 'text'),
    ('BL_SEQ', 'مسلسل البوليصة', 'NUMBER', 'text'), ('L_VB_BL_NBR', 'رقم البوليصة', 'VARCHAR2', 'text'),
    ('ITEM_SEQ', 'مسلسل الصنف', 'NUMBER', 'link'), ('ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2', 'text'),
    ('ITEM_MARK', 'علامة الصنف/الشاسيه', 'VARCHAR2', 'text'), ('CNTNR_SEQ', 'مسلسل الحاوية', 'NUMBER', 'text'),
    ('L_VC_CNTNR_MRK', 'علامة الحاوية', 'VARCHAR2', 'text')]
SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT', 'P_BL_SEQ']
SEARCH_PARAMETERS = ('-- page 0 SEARCH narrowed by the header keys already typed (session state of page 3120). The select list\n'
                     '-- MFST_TYPE default 2 is not in session state before a submit: NVL, else mfst_type = NULL = no rows.\n'
                     '-- The typed manifest / BL narrow only while no record is open (an open item would show only its BL).\n'
                     ':P312001_P_PORT_CD := NVL(:P3120_PORT_CD, :P_CURR_PORT_CD);\n'
                     ':P312001_P_MFST_TYPE := NVL(:P3120_MFST_TYPE, 2);\n'
                     ':P312001_P_MFST_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P3120_MFST_NBR END;\n'
                     ':P312001_P_MFST_DT := CASE WHEN :P0_PAGE_PK IS NULL THEN :P3120_MFST_DT END;\n'
                     ':P312001_P_BL_SEQ := CASE WHEN :P0_PAGE_PK IS NULL THEN :P3120_BL_SEQ END;')

# editable grid BL_ITEM_ENTRIES (entries of the open item; keys from P0_PAGE_PK = CopyValueFrom VSSL_BL_ITEMS.*)
ENTRIES_SQL = '\n'.join([
    '-- block BL_ITEM_ENTRIES of the open item (relation CGFK$BIN_VBI_FK: PORT_CD, MFST_NBR, MFST_DT, MFST_TYPE, ITEM_SEQ,',
    '-- BL_SEQ of VSSL_BL_ITEMS = the ROWID P0_PAGE_PK). No ORDER BY in Forms.',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, FORMS_APX.HIJRI_TEXT(x.entry_dt) AS entry_dt, x.entry_loc_cd, x.entry_type_cd,',
    '       x.entrd_qty, x.entrd_wt, x.entry_rmrks',
    '  FROM bl_item_entries x, vssl_bl_items vbi',
    ' WHERE vbi.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND x.port_cd = vbi.port_cd AND x.mfst_type = vbi.mfst_type AND x.mfst_nbr = vbi.mfst_nbr',
    '   AND x.mfst_dt = vbi.mfst_dt AND x.bl_seq = vbi.bl_seq AND x.item_seq = vbi.item_seq'])
LOCKED = ':P3120_ENTRIES_LOCKED IS NOT NULL'
GRID_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment='Source: SPSS3120.BL_ITEM_ENTRIES ROWID (grid key)'),
    dict(name='ENTRY_DT', kind='DISPLAY', data_type='VARCHAR2', heading='تاريخ الإدخال', query_only=True,
         comment='Source: SPSS3120.BL_ITEM_ENTRIES.ENTRY_DT (Required, Update Allowed = false; := HIJDATE.Cur_Hij_Date in '
                 'WHEN-CREATE-RECORD / PRE-INSERT - set by the save, shown as Hijri text)'),
    dict(name='ENTRY_LOC_CD', kind='SELECT', data_type='NUMBER', heading='جهة الإدخال', req=True, lov='LOV_BL_ITEM_ENTRY_LOC',
         default_item='P3120_ENTRY_LOC_DEFAULT', read_only=LOCKED + ' OR :P_CLASS_CD = 19', each_row=False,
         comment='Source: SPSS3120.BL_ITEM_ENTRIES.ENTRY_LOC_CD (list item, InitializeValue 1 / 3 for P_CLASS_CD 22; not '
                 'entrable for P_CLASS_CD 19 - WHEN-NEW-FORM-INSTANCE / WHEN-CREATE-RECORD)'),
    dict(name='ENTRY_TYPE_CD', kind='SELECT', data_type='NUMBER', heading='نوع الإدخال', req=True, lov='LOV_ENTRY_TYPES',
         default='2', read_only=LOCKED + ' OR :P3120_CNTNR_SEQ IS NULL', each_row=False,
         comment='Source: SPSS3120.BL_ITEM_ENTRIES.ENTRY_TYPE_CD (list item, InitializeValue 2; := 2 and not entrable when the '
                 'item has no container - WHEN-CREATE-RECORD; WHEN-VALIDATE-ITEM type 1 -> remaining quantity / weight)'),
    dict(name='ENTRD_QTY', kind='TEXT', data_type='NUMBER', heading='الكمية المدخلة', req=True, maxlen=18,
         read_only=LOCKED, each_row=False,
         comment='Source: SPSS3120.BL_ITEM_ENTRIES.ENTRD_QTY (WHEN-VALIDATE-ITEM 18-211 / 212, = REST_QTY -> ENTRD_WT; '
                 'WHEN-NEW-ITEM-INSTANCE :GLOBAL.LAST_QTY)'),
    dict(name='ENTRD_WT', kind='TEXT', data_type='NUMBER', heading='الوزن المدخل', req=True, maxlen=18, decimal=True,
         default='0', read_only=LOCKED, each_row=False,
         comment='Source: SPSS3120.BL_ITEM_ENTRIES.ENTRD_WT (InitializeValue 0; WHEN-VALIDATE-ITEM 18-213 / 214, = REST_WT -> '
                 'ENTRD_QTY; decimal weight: no number_only class)'),
    dict(name='ENTRY_RMRKS', kind='TEXT', data_type='VARCHAR2', heading='ملاحظات', read_only=LOCKED, each_row=False,
         comment='Source: SPSS3120.BL_ITEM_ENTRIES.ENTRY_RMRKS (SEL INS UPD NUL)'),
]
GRID_HIDDEN = ['ROW_ID']
SAVE_REQUEST = ":REQUEST IN ('CREATE', 'SAVE')"
SAVE_RECORD = SAVE_REQUEST + ' AND ' + RECORD   # no open item (P0_PAGE_PK null): the grid is not shown, nothing to save, no 'saved' message
GRID_ROW = SAVE_REQUEST + " AND :APEX$ROW_STATUS IN ('C', 'U')"
ROW = 'P_PAGE_PK => :P0_PAGE_PK, ROW_ID => :ROW_ID'
GRID_VALIDATIONS = [   # name, column, code, condition (per row), source
    ('BL_ITEM_ENTRIES LOCKED', None, 'RETURN :P3120_ENTRIES_LOCKED;',
     SAVE_REQUEST + " AND :APEX$ROW_STATUS IN ('C', 'U', 'D') AND :P3120_ENTRIES_LOCKED IS NOT NULL",
     'VSSL_BL_ITEMS / BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE (MAKE_BLOCK_QUERY_ONLY: no insert / update / delete)'),
    ('BL_ITEM_ENTRIES ENTRY_LOC_CD REQUIRED', 'ENTRY_LOC_CD',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :ENTRY_LOC_CD, ITEM_LABEL => 'جهة الإدخال');", GRID_ROW,
     'BL_ITEM_ENTRIES.ENTRY_LOC_CD (NOT NULL column of the table usage)'),
    ('BL_ITEM_ENTRIES ENTRY_TYPE_CD REQUIRED', 'ENTRY_TYPE_CD',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :ENTRY_TYPE_CD, ITEM_LABEL => 'نوع الإدخال');", GRID_ROW,
     'BL_ITEM_ENTRIES.ENTRY_TYPE_CD (NOT NULL column of the table usage)'),
    ('BL_ITEM_ENTRIES ENTRD_QTY REQUIRED', 'ENTRD_QTY',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :ENTRD_QTY, ITEM_LABEL => 'الكمية المدخلة');", GRID_ROW,
     'BL_ITEM_ENTRIES.ENTRD_QTY (NOT NULL column of the table usage)'),
    ('BL_ITEM_ENTRIES ENTRD_WT REQUIRED', 'ENTRD_WT',
     "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :ENTRD_WT, ITEM_LABEL => 'الوزن المدخل');", GRID_ROW,
     'BL_ITEM_ENTRIES.ENTRD_WT (NOT NULL column of the table usage)'),
    ('BL_ITEM_ENTRIES ENTRY_LOC_CD VALIDATION', 'ENTRY_LOC_CD',
     'RETURN SPSS3120.ENTRY_LOC_CD_VALIDATION(P_CLASS_CD => :P_CLASS_CD, ENTRY_LOC_CD => :ENTRY_LOC_CD);', GRID_ROW,
     'FORM.WHEN-NEW-FORM-INSTANCE ENTRY_LOC_CD list of the user class (D3)'),
    ('BL_ITEM_ENTRIES ENTRD_QTY VALIDATION', 'ENTRD_QTY',
     'RETURN SPSS3120.ENTRD_QTY_VALIDATION(%s, ENTRD_QTY => :ENTRD_QTY);' % ROW, GRID_ROW,
     'BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-VALIDATE-ITEM (18-211 / 212)'),
    ('BL_ITEM_ENTRIES ENTRD_WT VALIDATION', 'ENTRD_WT',
     'RETURN SPSS3120.ENTRD_WT_VALIDATION(%s, ENTRD_WT => :ENTRD_WT, P_CLASS_CD => :P_CLASS_CD);' % ROW, GRID_ROW,
     'BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM (18-213 / 214)'),
    ('BL_ITEM_ENTRIES WHEN-VALIDATE-RECORD', 'ENTRD_QTY',
     'RETURN SPSS3120.BL_ENTRIES_VALIDATE_RECORD(%s, ENTRD_QTY => :ENTRD_QTY, ENTRD_WT => :ENTRD_WT);' % ROW, GRID_ROW,
     'BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD (whole remaining weight / quantity)'),
]
USERS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'
GRID_SAVE = ('SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
             'P_PAGE_PK => :P0_PAGE_PK, ENTRY_LOC_CD => :ENTRY_LOC_CD, ENTRY_TYPE_CD => :ENTRY_TYPE_CD, '
             'ENTRD_QTY => :ENTRD_QTY, ENTRD_WT => :ENTRD_WT, ENTRY_RMRKS => :ENTRY_RMRKS, %s);' % USERS)

# list dialog 9014 = LOV form LOV_BL_ENTRD_ITEMS (functions DSP_ITEM_ENTRS / DSP_DT_ENTRS / DSP_BL_ENTRS)
ENTRIES_DIALOG = dict(
    page=PG_ENTRIES, form='LOV_BL_ENTRD_ITEMS', title='قائمة الكميات المدخلة لأصناف بوالص الصادر', width=1200,
    keys=['P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT', 'P_BL_SEQ', 'P_ITEM_SEQ', 'P_ENTRY_DT'],
    caller='PU CALL_ENTRD_ITEMS_LOV (DSP_ITEM_ENTRS / DSP_DT_ENTRS / DSP_BL_ENTRS)', block='BL_ITEM_ENTRIES', uid='901400000201',
    src='LOV_BL_ENTRD_ITEMS.BL_ITEM_ENTRIES (entries of the BL; block WHERE the BL keys AND ITEM_SEQ like NVL(:P_ITEM_SEQ, '
        'ITEM_SEQ) AND ENTRY_DT like NVL(:P_ENTRY_DT, ENTRY_DT); POST-QUERY CGFK$QRY_BL_ITEM_ENTRIES_BIN_V item / container)',
    sql='\n'.join([
        'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.item_seq, vbi.item_gds_desc, vbi.actl_qty AS vbi_actl_qty,',
        '       vbi.actl_wgt AS vbi_actl_wgt, vc.cntnr_mrk AS l_vc_cntnr_mrk, FORMS_APX.HIJRI_TEXT(x.entry_dt) AS entry_dt,',
        '       x.entrd_qty, x.entrd_wt',
        '  FROM bl_item_entries x, vssl_bl_items vbi, vssl_cntnrs vc',
        ' WHERE x.port_cd = :P9014_P_PORT_CD AND x.mfst_type = :P9014_P_MFST_TYPE AND x.mfst_nbr = :P9014_P_MFST_NBR',
        '   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P9014_P_MFST_DT) AND x.bl_seq = :P9014_P_BL_SEQ',
        '   AND x.item_seq = NVL(:P9014_P_ITEM_SEQ, x.item_seq)',
        '   AND x.entry_dt = NVL(FORMS_APX.HIJRI_TEXT_TO_DATE(:P9014_P_ENTRY_DT), x.entry_dt)',
        '   AND vbi.port_cd (+) = x.port_cd AND vbi.mfst_type (+) = x.mfst_type AND vbi.mfst_nbr (+) = x.mfst_nbr',
        '   AND vbi.mfst_dt (+) = x.mfst_dt AND vbi.bl_seq (+) = x.bl_seq AND vbi.item_seq (+) = x.item_seq',
        '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
        '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq']),
    cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('ITEM_SEQ', 'م. صنف', 'NUMBER', 'text'),
          ('ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2', 'text'), ('VBI_ACTL_QTY', 'كمية الصنف', 'NUMBER', 'text'),
          ('VBI_ACTL_WGT', 'وزن الصنف', 'NUMBER', 'text'), ('L_VC_CNTNR_MRK', 'الحاوية', 'VARCHAR2', 'text'),
          ('ENTRY_DT', 'تاريخ دخول', 'VARCHAR2', 'text'), ('ENTRD_QTY', 'كمية مدخلة', 'NUMBER', 'text'),
          ('ENTRD_WT', 'وزن مدخل', 'NUMBER', 'text')])

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"
FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)
IG_DML = "'IG'"      # marker: Interactive Grid - Automatic Row Processing (PL/SQL code)
PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', 'SPSS3120.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of VSSL_BL_ITEMS, URL-safe from page 312001)', None, None),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P3120_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P3120_MODULE_ID, FORM_NAME => 'SPSS3120');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 50, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS3120.WHEN_NEW_FORM_INSTANCE(P_CLASS_CD => :P_CLASS_CD, P_ENTRY_LOC_DEFAULT => :P3120_ENTRY_LOC_DEFAULT);', None,
     'FORM.WHEN-NEW-FORM-INSTANCE (ENTRY_LOC_CD list / default by :PARAMETER.P_CLASS_CD)', None, None),
    ('BEFORE_HEADER', 70, 'P0_PAGE_PK', ':P3120_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 80, 'Initialize form VSSL_BL_ITEMS', FORM_INIT, None, 'block VSSL_BL_ITEMS fetch', None, R),
    ('BEFORE_HEADER', 82, 'POST-QUERY',
     'SPSS3120.POST_QUERY(%s, P_CNTNR_SEQ => :P3120_CNTNR_SEQ, P_GDS_TYPE_CD => :P3120_GDS_TYPE_CD, '
     'P_PKG_TYPE_CD => :P3120_PKG_TYPE_CD, P_L_CNTT_CNTNR_TYPE => :P3120_L_CNTT_CNTNR_TYPE, '
     'P_L_VC_CNTNR_TYPE_CD => :P3120_L_VC_CNTNR_TYPE_CD, P_L_VC_CNTNR_MRK => :P3120_L_VC_CNTNR_MRK, '
     'P_L_SHP_VSSL_ARBC_NAME => :P3120_L_SHP_VSSL_ARBC_NAME, P_L_SDP_PORT_NAME => :P3120_L_SDP_PORT_NAME, '
     'P_L_VM_SHIP_CD => :P3120_L_VM_SHIP_CD, P_L_VB_DCLTN_ISN => :P3120_L_VB_DCLTN_ISN, '
     'P_L_VB_STATS_DCLTN_ISN => :P3120_L_VB_STATS_DCLTN_ISN, P_L_VB_BL_NBR => :P3120_L_VB_BL_NBR, '
     'P_L_VB_BL_STG_CD => :P3120_L_VB_BL_STG_CD, P_L_SGT_GDS_TYPE_DESC => :P3120_L_SGT_GDS_TYPE_DESC, '
     'P_L_SGT_MARK_REQ => :P3120_L_SGT_MARK_REQ, P_L_PT_PKG_TYPE_DESC => :P3120_L_PT_PKG_TYPE_DESC, '
     'P_L_DCLTN_DCLTN_NBR => :P3120_L_DCLTN_DCLTN_NBR, P_L_DCLTN_DCLTN_DT => :P3120_L_DCLTN_DCLTN_DT, '
     'P_L_DCLTN_DCLTN_STA_CD => :P3120_L_DCLTN_DCLTN_STA_CD, P_L_DCLTN_ST_STA_DESC => :P3120_L_DCLTN_ST_STA_DESC, '
     'P_PRINT_CNT => :P3120_PRINT_CNT, P_L_DCLTN_EDI_STA_CD => :P3120_L_DCLTN_EDI_STA_CD);' % KEYS,
     ':P3120_ROW_ID IS NOT NULL', 'VSSL_BL_ITEMS.POST-QUERY (declaration, CGFK$QRY_* container, BL / vessel / port, goods and '
     'package types) = DISP_BL_DATA + DISP_ITEM_DATA', None, None),
    ('BEFORE_HEADER', 84, 'WHEN-NEW-RECORD-INSTANCE',
     'SPSS3120.WHEN_NEW_RECORD_INSTANCE(P_PAGE_PK => :P0_PAGE_PK, P_TOT_ENTRD_QTY => :P3120_TOT_ENTRD_QTY, '
     'P_REST_QTY => :P3120_REST_QTY, P_TOT_ENTRD_WT => :P3120_TOT_ENTRD_WT, P_REST_WT => :P3120_REST_WT, '
     'P_ENTRIES_LOCKED => :P3120_ENTRIES_LOCKED);',
     ':P3120_ROW_ID IS NOT NULL', 'VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE (DSP_QTYS + checks 18-218 / 995 / 996 / 997) + '
     'BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE (24HOURSEXP, status 17 / EDI 2): MAKE_BLOCK_QUERY_ONLY', None, None),
    ('BEFORE_HEADER', 86, 'WHEN-CREATE-RECORD',
     'SPSS3120.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P3120_PORT_CD, '
     'P_L_SDP_PORT_NAME => :P3120_L_SDP_PORT_NAME);',
     ':P3120_ROW_ID IS NULL', 'VSSL_BL_ITEMS.WHEN-CREATE-RECORD (port = P_CURR_PORT_CD + port name)', None, None),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P3120_MODULE_ID, P_HERO_TITLE => :P3120_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS3120.EXEC_FUNS(FUNCTION_CODE => :P3120_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, %s, '
     'P_MESSAGE => :P3120_FUNCTION_MESSAGE);' % USERS,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS ENTR_ALL_BL_ITEMS (TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P3120_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY', ':P0_PAGE_PK := SPSS3120.PRE_QUERY(%s, P_ITEM_SEQ => :P3120_ITEM_SEQ);' % KEYS,
     ":REQUEST = 'EXECUTE_QUERY'", 'EXECUTE_QUERY of the typed keys (DISP_BL_DATA / DISP_ITEM_DATA)', None, None),
    ('AFTER_SUBMIT', 10, 'KEY-DELREC', 'SPSS3120.KEY_DELREC;', DELETE_,
     'KEY-DELREC on VSSL_BL_ITEMS (Delete Allowed = false; an entry is deleted in the grid)', None, None),
    ('AFTER_SUBMIT', 110, 'BL_ITEM_ENTRIES - Save Interactive Grid Data', IG_DML, SAVE_RECORD,
     'block BL_ITEM_ENTRIES DML (insert / update / delete + PRE-INSERT / PRE-UPDATE / PRE-DELETE; TOOLBAR.SAVE / KEY-F5 '
     'COMMIT = page 0 CREATE / SAVE)', SAVED, R_ENTRIES),
    ('AFTER_SUBMIT', 120, 'BL_ITEM_ENTRIES POST-INSERT',
     'SPSS3120.BL_ITEM_ENTRIES_POST_INSERT(P_PAGE_PK => :P0_PAGE_PK, %s, P_MESSAGE => :P3120_ENTRY_MESSAGE);' % USERS,
     SAVE_RECORD, 'BL_ITEM_ENTRIES.POST-INSERT (SADR_INI Tabadul DECINI + X-ray notice) after the grid save',
     '&P3120_ENTRY_MESSAGE.', None),
]
REQUIRED = [('MFST_NBR', 'رقم المانفيست'), ('BL_SEQ', 'مسلسل البوليصة'), ('ITEM_SEQ', 'مسلسل الصنف')]
EXECUTE_QUERY = ":REQUEST = 'EXECUTE_QUERY'"
VALIDATIONS = [   # name, item, code, condition, source
    ('%s REQUIRED' % n, n, "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P3120_%s, ITEM_LABEL => '%s');" % (n, label),
     EXECUTE_QUERY, 'VSSL_BL_ITEMS.POST-QUERY (MSGGETTEXT 78 <p1> must be entered: the keys of the item)')
    for n, label in REQUIRED] + [
    ('MFST_NBR VALIDATION', 'MFST_NBR',
     'RETURN SPSS3120.MFST_NBR_VALIDATION(P_PORT_CD => :P3120_PORT_CD, P_MFST_TYPE => :P3120_MFST_TYPE, '
     'P_MFST_NBR => :P3120_MFST_NBR);', EXECUTE_QUERY, 'VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM (18-570)'),
    ('BL_SEQ VALIDATION', 'BL_SEQ', 'RETURN SPSS3120.BL_SEQ_VALIDATION(%s);' % KEYS, EXECUTE_QUERY,
     'VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM -> DISP_BL_DATA (18-440)'),
    ('ITEM_SEQ VALIDATION', 'ITEM_SEQ', 'RETURN SPSS3120.ITEM_SEQ_VALIDATION(%s, P_ITEM_SEQ => :P3120_ITEM_SEQ);' % KEYS,
     EXECUTE_QUERY, 'VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM (18-218 / 995 / 996 / 997, DISP_ITEM_DATA 18-440)'),
]
COMPUTATIONS_3120 = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]
# codes of the side menu (PU EXEC_FUNS; TMPLT functions of SPSS3120 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['DSP_ITEM_ENTRS', 'DSP_DT_ENTRS', 'DSP_BL_ENTRS', 'ENTR_ALL_BL_ITEMS']
CONFIRM_JS = ("if ($v('P3120_CONFIRM_TEXT')) { apex.message.confirm($v('P3120_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")
DISPATCH_JS = ("var t = $v('P3120_CALL_TARGET'), u = $v('P3120_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (t === 'DIALOG' && u) { apex.navigation.redirect(u); }")
SELECTED_ROW_ID = "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'ROW_ID') : ''"
I = lambda *names: [PI + n for n in names]
DAS_3120 = [   # name, event, selection, client condition, fire on init, actions, source
    ('BL_SEQ WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P3120_BL_SEQ'), ('NOT_NULL', None), False,
     [fos('SPSS3120.BL_SEQ_WHEN_VALIDATE_ITEM(%s, P_ITEM_SEQ => :P3120_ITEM_SEQ, P_BL_EXISTS => :P3120_BL_EXISTS);' % KEYS,
          KEYS_SUBMIT, I('ITEM_SEQ', 'BL_EXISTS')),
      dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P3120_BL_EXISTS', 'Y'))],
     'VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM -> DISP_BL_DATA (18-440; the first item of the BL) + EXECUTE_QUERY'),
    ('ITEM_SEQ WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P3120_ITEM_SEQ'), ('NOT_NULL', None), False,
     [fos('SPSS3120.ITEM_SEQ_WHEN_VALIDATE_ITEM(%s, P_ITEM_SEQ => :P3120_ITEM_SEQ, P_ITEM_EXISTS => :P3120_ITEM_EXISTS);'
          % KEYS, KEYS_SUBMIT + I('ITEM_SEQ'), I('ITEM_EXISTS')),
      dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P3120_ITEM_EXISTS', 'Y'))],
     'VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM (BL / declaration checks, DISP_ITEM_DATA) + EXECUTE_QUERY'),
    ('ENTRIES LOCKED', 'ready', None, ('JAVASCRIPT_EXPRESSION', "$v('P3120_ENTRIES_LOCKED') !== ''"), False,
     [dict(action='NATIVE_ALERT', text='&P3120_ENTRIES_LOCKED.')],
     'VSSL_BL_ITEMS / BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE (STR.DISPARBMSG / DISPALERT ERROR of the failing check)'),
    ('BL_ITEM_ENTRIES ENTRY_TYPE_CD WHEN-VALIDATE-ITEM', 'change', ('COLUMN', R_ENTRIES, 'ENTRY_TYPE_CD'), None, False,
     [fos('SPSS3120.ENTRY_TYPE_CD_VALIDATE_ITEM(P_PAGE_PK => :P0_PAGE_PK, ENTRY_TYPE_CD => :ENTRY_TYPE_CD, '
          'ENTRD_QTY => :ENTRD_QTY, ENTRD_WT => :ENTRD_WT);', ['ENTRY_TYPE_CD', 'ENTRD_QTY', 'ENTRD_WT'], ['ENTRD_QTY', 'ENTRD_WT'])],
     'BL_ITEM_ENTRIES.ENTRY_TYPE_CD.WHEN-VALIDATE-ITEM (type 1 -> ENTRD_QTY := REST_QTY, ENTRD_WT := REST_WT)'),
    ('BL_ITEM_ENTRIES ENTRD_QTY WHEN-VALIDATE-ITEM', 'change', ('COLUMN', R_ENTRIES, 'ENTRD_QTY'), None, False,
     [fos('SPSS3120.ENTRD_QTY_WHEN_VALIDATE_ITEM(%s, ENTRD_QTY => :ENTRD_QTY, ENTRD_WT => :ENTRD_WT, '
          'ENTRY_TYPE_CD => :ENTRY_TYPE_CD);' % ROW, ['ROW_ID', 'ENTRD_QTY', 'ENTRD_WT', 'ENTRY_TYPE_CD'],
          ['ENTRD_WT', 'ENTRY_TYPE_CD'])],
     'BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-VALIDATE-ITEM (18-211 / 212; = REST_QTY -> ENTRD_WT; < ACTL_QTY -> type 2) + '
     'WHEN-NEW-ITEM-INSTANCE (:GLOBAL.LAST_QTY = stored value of the row)'),
    ('BL_ITEM_ENTRIES ENTRD_WT WHEN-VALIDATE-ITEM', 'change', ('COLUMN', R_ENTRIES, 'ENTRD_WT'), None, False,
     [fos('SPSS3120.ENTRD_WT_WHEN_VALIDATE_ITEM(%s, ENTRD_WT => :ENTRD_WT, P_CLASS_CD => :P_CLASS_CD, '
          'ENTRD_QTY => :ENTRD_QTY);' % ROW, ['ROW_ID', 'ENTRD_WT', 'ENTRD_QTY'], ['ENTRD_QTY'])],
     'BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM (18-213 / 214; = REST_WT -> ENTRD_QTY) + WHEN-NEW-ITEM-INSTANCE '
     '(:GLOBAL.LAST_WT)'),
    ('BL_ITEM_ENTRIES SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_ENTRIES), None,
     False, [dict(action='SET_VALUE', item='P3120_ENTRY_ROW_ID', js=SELECTED_ROW_ID)],
     'current BL_ITEM_ENTRIES record (:BL_ITEM_ENTRIES.ENTRY_DT of DSP_DT_ENTRS) = the selected grid row'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P3120_FUNCTION_CODE := '%s';\nSPSS3120.CHECK_FUNCTION(FUNCTION_CODE => '%s', P_PAGE_PK => :P0_PAGE_PK, "
          "P_CONFIRM_TEXT => :P3120_CONFIRM_TEXT);" % (code, code), [], I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): CALL_ENTRD_ITEMS_LOV needs the BL; ENTR_ALL_BL_ITEMS asks 18-209' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS3120.CALL_FUNCTION(FUNCTION_CODE => :P3120_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, '
          'P_ENTRY_ROW_ID => :P3120_ENTRY_ROW_ID, APP_ID => :APP_ID, P_CALL_URL => :P3120_CALL_URL, '
          'P_CALL_TARGET => :P3120_CALL_TARGET);', I('FUNCTION_CODE', 'ENTRY_ROW_ID'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: CALL_ENTRD_ITEMS_LOV (list dialog 9014) or EXEC_FUNS ENTR_ALL_BL_ITEMS (submit)'),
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
        if it.get('cascade'):   # LOV filtered by other items: refreshed / cleared when they change (as f202604 page 2210)
            p += [('p_lov_cascade_parent_items', q(it['cascade'])), ('p_ajax_optimize_refresh', q('Y'))]
            UNCERTAIN.add('Popup LOV p_lov_cascade_parent_items + p_ajax_optimize_refresh Y (as the real 21.2 export '
                          'f202604, page 2210 DCLTN_STA_CD)')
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
        p += [('p_field_template', fid('LABEL_REQ' if it.get('req') or it.get('req_label') else 'LABEL_OPT')),
              ('p_item_template_options', q(ITEM_OPTS))]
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
        if it.get('manual'):   # unique typed keys: Manual Entry Y (APEX fetches the outputs of the typed value itself)
            p += [('p_attribute_04', q('Y')), ('p_attribute_05', q('Y'))]
            UNCERTAIN.add('Popup LOV p_attribute_04 Manual Entry Y / p_attribute_05 Search As You Type Y (f202604 shows '
                          '04 N / 05 Y; the unique Forms keys BL_SEQ / ITEM_SEQ are also typed)')
        else:                  # as f202604: typing opens the list searched by the typed text
            p += [('p_attribute_04', q('N')), ('p_attribute_05', q('Y'))]
        if it.get('outputs'):   # the :GLOBAL values of the LOV form: no second lookup (UI-LOV-003)
            p.append(('p_attribute_10', q(it['outputs'])))
            UNCERTAIN.add('Popup LOV p_attribute_10 Additional Outputs COLUMN:ITEM,... (21.2 plugin attribute 10 '
                          'confirmed in apex_21.2 f4411.sql; not used in f345 / f202604)')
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
        elif act in ('LOCK', 'UNLOCK'):  # lock / unlock items without disabling them (scripts/lock_items.py, one line)
            base += [('p_action', q('NATIVE_JAVASCRIPT_CODE')), ('p_affected_elements_type', q('ITEM')),
                     ('p_affected_elements', q(a['items'])),
                     ('p_attribute_01', q(lock_items.LOCK_JS if act == 'LOCK' else lock_items.UNLOCK_JS))]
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



def grid_column(rk, c, seq):
    """c: name, kind (HIDDEN / TEXT / SELECT / DISPLAY), data_type, heading, pk, req, maxlen, lov, query_only, read_only,
       each_row (read-only condition for each row, default True), default / default_item, decimal, comment
       (as gen_apex_spss2140.py + the item default and the page-level read-only condition)"""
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
            if c['data_type'] == 'NUMBER' and not c.get('decimal'):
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
        if c.get('read_only'):
            each = c.get('each_row', True)
            p += [('p_readonly_condition_type', q('EXPRESSION')), ('p_readonly_condition', lit(c['read_only'])),
                  ('p_readonly_condition2', q('PLSQL')), ('p_readonly_for_each_row', 'true' if each else 'false')]
            UNCERTAIN.add('IG column read-only condition EXPRESSION / PLSQL (p_readonly_for_each_row false: one test for the '
                          'grid - MAKE_BLOCK_QUERY_ONLY, P_CLASS_CD 19, no container)')
        if c.get('default'):     # Forms Initial Value, as gen_apex_spss2110.py
            p += [('p_default_type', q('STATIC')), ('p_default_expression', q(c['default']))]
            UNCERTAIN.add('IG column static default: p_default_type => STATIC + p_default_expression (Forms Initial Value)')
        elif c.get('default_item'):
            p += [('p_default_type', q('ITEM')), ('p_default_expression', q(c['default_item']))]
            UNCERTAIN.add('IG column default from a page item: p_default_type => ITEM + p_default_expression => P3120_ENTRY_LOC_DEFAULT')
        p += FILTER + [('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    return call('create_region_column', p, c.get('comment'))


def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS3120/f345_spss3120.sql
-- Generated by: Claude Code (scripts/gen_apex_spss3120.py, step 04) from
--               analysis/SPSS3120/SPSS3120_apex_page_spec.md, %s, form SPSS3120 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: native Form region on VSSL_BL_ITEMS
--               (key ROWID, fetch only) + editable grid BL_ITEM_ENTRIES (PL/SQL row save), FOS + native dynamic
--               actions, one-line calls into package SPSS3120 (version 003) and FORMS_APX.
-- Contents    : component export INTO application 203530: LOVs LOV_EXPORT_MFST_TYPES, LOV_ENTRY_TYPES,
--               LOV_BL_ITEM_ENTRY_LOC, LOV_MANIFEST_NUMBERS, LOV_MANIFEST_BLS, LOV_MANIFEST_BL_ITEMS
--               (Popup LOVs with Additional Outputs = LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS), Text Messages BIN_PK,
--               BIN_VBI_FK, pages 3120 (main), 312001 (search = page 0 SEARCH), 9014 (list dialog LOV_BL_ENTRD_ITEMS).
--               Reuses the page group SPSS (SPSS1100). Imported through the full application apex/f203530_full.sql only.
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
''' % (DATE, TITLE)


def other_message_names():
    """Text Message names of the other component exports of the application (one name per message, as SPSS2120)."""
    names = set()
    for d in sorted(os.listdir(os.path.join(ROOT, 'apex'))):
        f = os.path.join(ROOT, 'apex', d, 'f345_%s.sql' % d.lower())
        if d != FORM and os.path.isfile(f):
            names |= set(re.findall(r"create_message\(\s*p_id=>[^\n]*\n,p_name=>'([^']+)'", open(f, encoding='utf-8').read()))
    return names


def shared_components():
    """shared LOVs (static as SPSS2140, function body with D / R columns as SPSS2410) and Text Messages (as SPSS2140)"""
    out = []
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, static, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        if sql:
            b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                      'Source: SPSS3120 ' + s + ' / spec 6')]
            for i, (c, h, dt, visible) in enumerate(lov_apx.column_definitions(None)):
                ck = '%d:lovc:%s:%s' % (SHARED_BASE, name, c)
                nid(ck, 6)
                b.append(call('create_list_of_values_cols', [
                    ('p_id', ref(ck)), ('p_lov_id', ref(key)), ('p_query_column_name', q(c)),
                    ('p_heading', q(h)), ('p_display_sequence', str((i + 1) * 10)), ('p_data_type', q(dt))]
                    + lov_apx.column_attributes(visible)))
        else:   # static LOV (values from the XML), as IMPR1140 LOV_ALL_BRNCH_FLAG
            b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name)),
                                                ('p_lov_query', "'.'||%s||'.'" % ref(key)), ('p_location', q('STATIC'))],
                      'Source: SPSS3120 ' + s + ' / spec 6')]
            for i, (d, r) in enumerate(static, 1):
                dk = '%d:lovd:%s:%s' % (SHARED_BASE, name, r)
                nid(dk, 6)
                b.append(call('create_static_lov_data', [('p_id', ref(dk)), ('p_lov_disp_sequence', str(i)),
                                                         ('p_lov_disp_value', q(d)), ('p_lov_return_value', q(r))]))
        out.append(block('application/shared_components/user_interface/lovs/' + name.lower(), '\n'.join(b)))
    for name, sql, cols, s in POPUP_LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: SPSS3120 ' + s + ' / spec 6')]
        definitions = (lov_apx.column_definitions([c for c in cols if len(c) == 3])
                       + [(c[0], c[1], c[2], False) for c in cols if len(c) == 4])
        for i, (c, h, dt, visible) in enumerate(definitions):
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
        if name in taken:   # same constraint, other error text of another export: FORMS_APX 005 looks up <name>_<code> first
            name = '%s_%s' % (name, re.search(r'ORA-(\d{5})', s).group(1))
        nid(key, 3)
        out.append(block('application/shared_components/globalization/messages/' + name.lower(),
                         call('create_message', [('p_id', ref(key)), ('p_name', q(name)),
                                                 ('p_message_language', q('ar-sa')), ('p_message_text', q(text))],
                              'Source: SPSS3120.%s (constraint %s) / spec 11' % (s, name))))
    UNCERTAIN.add('wwv_flow_api.create_message (Text Message; f345 has none; IMPR1110 / IMPR1120 / IMPR1140 use it) - '
                  'p_message_language ar-sa')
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
        ('p_page_comment', src('SPSS3120.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS3120.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-sign-in" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الشحن البحري</div><div class="cg-hero-t">&P3120_HERO_TITLE.</div>'
            '<div class="cg-hero-d">إدخال كميات وأوزان أصناف بوالص الصادر</div></div></div></div>')
    nid('3120:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('3120:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VSSL_BL_ITEMS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS3120.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_shown(R, 'صنف البوليصة', 'VSSL_BL_ITEMS', 10, 'VSSL_BL_ITEMS', None,
                        'SPSS3120.VSSL_BL_ITEMS (single record, base table VSSL_BL_ITEMS, Update / Delete Allowed = false: only '
                        'the keys are typed - POST-RECORD QUERY_STATUS; fetch only, key mode ROWID) / spec 3'))
    UNCERTAIN.add('non-editable NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT')
    # editable grid BL_ITEM_ENTRIES (detail of the open item)
    nid(R_ENTRIES, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_ENTRIES)), ('p_plug_name', q('مدخلات صنف البوليصة')), ('p_region_name', q('BL_ITEM_ENTRIES')),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', '20'), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(ENTRIES_SQL)), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_plug_comment', src('SPSS3120.BL_ITEM_ENTRIES (base table BL_ITEM_ENTRIES, insert / update / delete; relation '
                               'CGFK$BIN_VBI_FK: the entries of the open item; shown while an item is open) / spec 3'))]))
    P_.extend(grid_row_columns(R_ENTRIES))
    for i, c in enumerate(GRID_COLUMNS):
        A(grid_column(R_ENTRIES, c, (i + 3) * 10))
    P_.extend(editable_grid(R_ENTRIES, '312000000210', 'i:u:d', [c['name'] for c in GRID_COLUMNS], GRID_HIDDEN,
                            'لا توجد مدخلات لهذا الصنف', 5))
    UNCERTAIN.add('editable IG with p_edit_operations i:u:d and Select List columns on shared LOVs (static and SQL)')
    nid('3120:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('3120:branch:STAY')), ('p_branch_name', q('SPSS3120 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:3120:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the item after EXECUTE_QUERY / COMMIT (P0_PAGE_PK kept) / spec 12'))]))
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
                  pk=(col == 'ROWID'), region=region, default=default,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS_3120, 1):
        A(computation(PG, n, PI + item, expr, s))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    for n, (name, col, code, cond, s) in enumerate(GRID_VALIDATIONS, 1):
        key = '3120:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_tabular_form_region_id', ref(R_ENTRIES)), ('p_validation_name', q(name)),
            ('p_validation_sequence', str(100 + n * 10)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
            ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS3120.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)')
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '3120:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS3120 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == IG_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS3120 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=region,
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID_SAVE)), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS3120 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS_3120, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('page-load DA with a JavaScript-expression condition and NATIVE_ALERT text &P3120_ENTRIES_LOCKED. '
                  '(substitution at render)')
    return block('application/pages/page_03120', '\n'.join(P_))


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
        ('p_page_comment', src('SPSS3120 page 0 SEARCH (f345 search page; Forms: query mode of VSSL_BL_ITEMS): one list of '
                               'the BL items with their manifest / BL columns; the chosen item opens (D1) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة أصناف البوالـيـص')), ('p_region_name', q('VSSL_BL_ITEMS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('page 0 SEARCH (f345 search page) - VSSL_BL_ITEMS query criteria as one search text over all columns '
                               '/ spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='VSSL_BL_ITEMS_SEARCH', title='أصناف البوالص', seq=20, uid='312001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P312001_SEARCH'] + ['P312001_' + x for x in SEARCH_PARAMETER_NAMES]), cols=SEARCH_COLUMNS,
             src='page 0 SEARCH (BL items of the export manifests of the port, narrowed by '
                 'the typed manifest / BL); one search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:3120:&SESSION.::&DEBUG.:3120:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P312001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: VSSL_BL_ITEMS query criteria (QBE of ENTER_QUERY) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P312001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: SPSS3120 header key %s already typed (P3120_%s; process PARAMETERS)' % (x, x[2:]))))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS3120 page 0 SEARCH narrowed by the header keys already typed (after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of VSSL_BL_ITEMS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS3120 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'VSSL_BL_ITEMS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P312001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P312001_SEARCH'))], refresh],
             'new search criteria / spec 3')]:
        nid(ek, 8)
        A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(seq))] + trig + extra
               + [('p_da_event_comment', src(s))]))
        for i, a in enumerate(acts, 1):
            nid('%s:%d' % (ek, i * 10), 9)
            A(call('create_page_da_action', [('p_id', ref('%s:%d' % (ek, i * 10))), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                             ('p_action_sequence', str(i * 10)), ('p_execute_on_page_init', q('N'))] + a))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%d' % pg, '\n'.join(P_))


def list_dialog_page(d):
    """read-only list dialog named after the LOV form (as 9009 / 9010 of SPSS2130): CTRL_BLK + PB_CANCEL, the grid"""
    pg = d['page']
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(d['form'])), ('p_alias', q(d['form'].replace('_', '-'))),
        ('p_page_mode', q('MODAL')), ('p_step_title', q(d['title'])), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('600')),
        ('p_dialog_width', q(str(d['width']))), ('p_protection_level', q('C')),
        ('p_page_comment', src('%s.fmb (LOV form, display only) called by SPSS3120 %s / spec 2' % (d['form'], d['caller']))),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: %s (CALL_FORM from SPSS3120)' % d['form']))
    ck = k(pg, 'CTRL_BLK')
    A(hero_region(ck, d['title'], 'CTRL_BLK', 10, '%s.CTRL_BLK (window title, PB_CANCEL; the parameters of the form) / spec 3'
                  % d['form']))
    g = dict(key=k(pg, 'IG'), block=d['block'], title=d['title'], seq=20, sql=d['sql'], uid=d['uid'],
             items=','.join('P%d_%s' % (pg, x) for x in d['keys']), cols=d['cols'],
             src='%s (display only; PB_OK COPY_SELECTED_VALUES -> :GLOBAL.ENTRY_SEQ + re-query of BL_ITEM_ENTRIES is not '
                 'needed: the grid shows every entry of the item, D2)' % d['src'])
    P_.extend(list_grid(pg, g, None, None))
    for i, x in enumerate(d['keys'], 1):
        A(page_item(pg, ck, i * 10, dict(name='P%d_%s' % (pg, x), kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
                                          comment='Source: %s :PARAMETER.%s (Add_Parameter of SPSS3120 %s)'
                                                  % (d['form'], x, d['caller']))))
    A(button(pg, '%d:btn:CANCEL' % pg, ck, 10, 'CANCEL', 'إغلاق', 'fa-times', 'cg-b-clear', 'DEFINED_BY_DA',
             '%s.CTRL_BLK.PB_CANCEL (EXIT_FORM) / spec 5' % d['form']))
    A(da(pg, 1, 'PB_CANCEL WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:CANCEL' % pg), None, False,
         [dict(action='NATIVE_DIALOG_CANCEL')], '%s.CTRL_BLK.PB_CANCEL.WHEN-BUTTON-PRESSED (EXIT_FORM)' % d['form']))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%05d' % pg, '\n'.join(P_))


def gen():
    out = [header()]
    W = out.append
    out.extend(shared_components())
    W(main_page())
    W(search_page_block())
    W(list_dialog_page(ENTRIES_DIALOG))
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
    text = page_popup_lov.fix(text)   # Additional Output targets settable (user request 2026-12-05)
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
                + search_page.check(text) + item_icons.check(text) + lov_apx.check(text) + page_popup_lov.check(text) + functions_drawer.check_form_page(text)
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
    if re.search(r'\bpkg_\w+\.|IMPR\d{4}\.|SPSS(?!3120)\d{4}\.', code, re.I): problems.append('page calls pkg_ / another form package')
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
    for n in ('SSO_APP_USER', 'P_CURR_PORT_CD'):
        if n not in ref_items: problems.append('application item %s not in f345 / the 203530 exports' % n)
    lovs_here = set(re.findall(r"p_lov_name=>'([^']+)'", text))
    other_lovs = set(re.findall(r"p_lov_name=>'([^']+)'", ref_txt + others))
    for n in lovs_here & other_lovs: problems.append('LOV %s already exists (f345 / other export)' % n)
    for n in REUSED_LOVS:  # none in SPSS3120
        if n not in OTHER_LOV_IDS: problems.append('reused LOV %s not in the 203530 exports' % n)
    for n in set(re.findall(r"p_named_lov=>'([^']+)'", text)):
        if n not in lovs_here | other_lovs: problems.append('named LOV %s not defined' % n)
    spec_raw = open(PKG, encoding='utf-8').read()
    body_raw = open(PKG.replace('_spec.sql', '_body.sql'), encoding='utf-8').read()
    members = {}
    for m in re.finditer(r'(?ms)^\s*(?:PROCEDURE|FUNCTION)\s+(\w+)\s*(\((.*?)\))?\s*(?:RETURN\s+\w+\s*)?;', pkg_txt):
        members[m.group(1).upper()] = set(re.findall(r'(?m)(?:^|,|\()\s*([A-Z_0-9$]+)\s+(?:IN|OUT)\b', m.group(3) or ''))
    for m in re.finditer(r'SPSS3120\.([A-Z_0-9]+)(\(([^()]*(?:\([^()]*\)[^()]*)*)\))?', code):
        name, args = m.group(1), m.group(3) or ''
        if name not in members:
            problems.append('SPSS3120.%s not in spss3120_spec.sql' % name)
            continue
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if given - members[name]:
            problems.append('call SPSS3120.%s: unknown parameters %s' % (name, sorted(given - members[name])))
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS3120', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS3120', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)

