# -*- coding: utf-8 -*-
"""
gen_apex_spss4120.py - step 04: APEX 21.2 component export of SPSS4120 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS4120: storage requests of the bonded (deposit) area - the request BA_STRG_REQS (single record, insert / update /
delete, number from PRE-INSERT), its ownership BA_OWNERSHIPS (tab page 1, single record: the newest ownership; a new one
is added by the function CHANGE_OWNER) and its transfer from another customs EXT_TRNFR_SHPMTS (tab page 2, shown for
GOODS_ORIGIN_CD 3). Layout: page 4120 = Form region BA_STRG_REQS (i:u:d, Process form) + Tabs Container CG$M_TAB_1 with
the fetch-only Form regions BA_OWNERSHIPS / EXT_TRNFR_SHPMTS (saved together with the request by
SPSS4120.BA_OWNERSHIPS_SAVE_ROW / EXT_TRNFR_SHPMTS_SAVE_ROW, as SPSS2410 SAVE_ROW: insert or update in one submit);
search page 412001 = LOV form LOV_BA_STRG_REQS; the functions of PU EXEC_FUNS on the f345 functions drawer (SPSS2400
pattern). New LOVs LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS, LOV_BA_DIRECTION_TYPES, LOV_EXT_SHPMT_TRNFR_REASONS,
LOV_BUS_ID_TYPES, LOV_BA_BUILDING, LOV_BA_WHOUSE (LOV_APX 015); Text Messages of the three ON-ERROR triggers.
Helpers and checks copied from scripts/gen_apex_spss2400.py (q, lit, nid, ref, call, page_item, da, process ...), with the
DA action types LOCK / UNLOCK of gen_apex_spss2410.py and page_item(req_label) for a required label without Value Required.

Design: analysis/SPSS4120/SPSS4120_apex_page_spec.md. The design data is in this file (REQUEST_ITEMS, OWNER_ITEMS,
PROCESSES, DAS ...): change it here and re-run.

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOVs, items, ids)
  apex/*/f345_*.sql                   every component export (id clashes)
  plsql/SPSS4120/spss4120_spec.sql    members of package SPSS4120 (checks)
Writes
  apex/SPSS4120/f345_spss4120.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS4120/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss4120.py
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
import ig_popup_lov     # grid columns: Static ID = name, Popup LOV output targets settable (CLAUDE.md 3i)
import static_ids       # no $ in a Static ID (CLAUDE.md 3i, review 2026-12-03)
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
PKG = os.path.join(ROOT, 'plsql', 'SPSS4120', 'spss4120_spec.sql')
OUT = os.path.join(ROOT, 'apex', 'SPSS4120', 'f345_spss4120.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + 'SPSS4120' + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
DATE, STAMP = '2026-12-02', '20261202000000'
FORM = 'SPSS4120'
PG, PG_SEARCH = 4120, 412001
PI = 'P4120_'
SHARED_BASE = 84120                # SPSS forms: 8 + form number
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
TITLE = 'طلبات التخزين في منطقة الإيداع'

F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322', BLANK='11621859120066869682')
# Tabs Container: simple tabs, as SPSS2110 (review 2026-12-03, user report "tabs not work")
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI

# ============================================================================= design data (spec sections 4-12)
APP_ITEMS = []      # no application item: the form has no caller parameters (its :GLOBAL key is the search page)
LOVS = [   # name, LOV_APX call, list columns (Popup LOV) or None, source
    ('LOV_REQUEST_STATUS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='REQUEST_STATUS'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS BA_STRG_REQS.REQ_STA_CD (CG_REF_CODES REQUEST_STATUS; XML list 1-6)'),
    ('LOV_BA_GDS_ORIGINS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='BA_GDS_ORIGINS'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS BA_STRG_REQS.GOODS_ORIGIN_CD (CG_REF_CODES BA_GDS_ORIGINS; XML list 1-3)'),
    ('LOV_BA_DIRECTION_TYPES', lov_apx.call('REFERENCE_CODES', P_DOMAIN='BA_DIRECTION_TYPES'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS BA_OWNERSHIPS.DIRECTION_CD (CG_REF_CODES BA_DIRECTION_TYPES; XML list 1-6)'),
    ('LOV_EXT_SHPMT_TRNFR_REASONS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='EXT_SHPMT_TRNFR_REASONS'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS EXT_TRNFR_SHPMTS.TRNFR_REASON_CD (CG_REF_CODES EXT_SHPMT_TRNFR_REASONS; XML list 1-4)'),
    ('LOV_BUS_ID_TYPES', lov_apx.call('LOV_BUS_ID_TYPES'),
     [('D', 'رمز نوع الرقم الاستدلالى', 'NUMBER'), ('BUS_ID_TYPE_NAME', 'مسمى نوع الرقم الاستدلالى', 'VARCHAR2')],
     'BA_OWNERSHIPS.BUS_ID_TYPE_CD.KEY-LISTVAL -> LOV form LOV_BUS_ID (STATUS 1)'),
    ('LOV_BA_BUILDING', lov_apx.call('LOV_BA_BUILDING', P_PORT_ITEM='P_CURR_PORT_CD'),
     [('D', 'رقم المبنى', 'VARCHAR2'), ('BLDG_NAME', 'اسم المبنى', 'VARCHAR2')],
     'BA_OWNERSHIPS.BLUID_CD.KEY-LISTVAL -> LOV form LOV_BA_BUILDING (P_PORT_CD = the request port = the user\'s port, D2)'),
    ('LOV_BA_WHOUSE', lov_apx.call('LOV_BA_WHOUSE', P_PORT_ITEM='P_CURR_PORT_CD', P_BUILDING_ITEM='P4120_BLUID_CD'),
     [('D', 'رمز المستودع', 'VARCHAR2'), ('WHSE_NBR', 'رقم المستودع', 'NUMBER'), ('WHSE_NAME', 'مسمى المستودع', 'VARCHAR2')],
     'BA_OWNERSHIPS.WHSE_CD2.KEY-LISTVAL -> LOV form LOV_BA_WHOUSE (P_PORT_CD, P_BLDG_CD = BLUID_CD; bound to the page '
     'item P4120_BLUID_CD - another page needs its own LOV)'),
]
REUSED_LOVS = ['LOV_COUNTRIES', 'LOV_IMPR', 'LOV_SD_PORTS']
C5 = 'Cannot delete <p1> while dependent <p2> exists'
MESSAGES = [  # ON-ERROR constraint texts (CGTE$STRIP_CONSTRAINT); name, text, source (ORA code used for a taken name)
    ('BASR_SHAG_FK', cic_amsg.msg_get_text(13, 'This <p1> does not exist', 'SHPG_AGNT_NBR'), 'BA_STRG_REQS.ON-ERROR (ORA-02291)'),
    ('BASR_SDP_FK', 'رمز الجمرك غير صحيح', 'BA_STRG_REQS.ON-ERROR (ORA-02291)'),
    ('REPRQ_BASR_FK', cic_amsg.msg_get_text(5, C5, 'BA_STRG_REQS', 'BA_REPKG_REQS'), 'BA_STRG_REQS.ON-ERROR (ORA-02292)'),
    ('BOW_BASR_FK', cic_amsg.msg_get_text(5, C5, 'BA_STRG_REQS', 'BA_OWNERSHIPS'), 'BA_STRG_REQS.ON-ERROR (ORA-02292)'),
    ('OTRQ_BASR_FK', cic_amsg.msg_get_text(5, C5, 'BA_STRG_REQS', 'BA_OUT_REQS'), 'BA_STRG_REQS.ON-ERROR (ORA-02292)'),
    ('SRI_BASR_FK', cic_amsg.msg_get_text(5, C5, 'BA_STRG_REQS', 'BA_STRG_REQ_ITEMS'), 'BA_STRG_REQS.ON-ERROR (ORA-02292)'),
    ('BSC_BASR_FK', cic_amsg.msg_get_text(5, C5, 'BA_STRG_REQS', 'BA_STRG_CNTNRS'), 'BA_STRG_REQS.ON-ERROR (ORA-02292)'),
    ('BOW_IMP_FK', 'مستورد غير صحيح', 'BA_OWNERSHIPS.ON-ERROR (ORA-02291)'),
    ('BOW_CTRY_FK', 'رمز الدولة غير صحيح', 'BA_OWNERSHIPS.ON-ERROR (ORA-02291)'),
    ('BOW_BW_FK', 'رمز مستودع غير صحيح', 'BA_OWNERSHIPS.ON-ERROR (ORA-02291)'),
    ('BOW_BIT_FK', 'رمز غير صحيح', 'BA_OWNERSHIPS.ON-ERROR (ORA-02291)'),
    ('BOW_BASR_FK', 'رقم الطلب غير صحيح', 'BA_OWNERSHIPS.ON-ERROR (ORA-02291)'),
    ('TS_TM_FK', cic_amsg.msg_get_text(13, 'This <p1> does not exist', 'جمــرك الإحـــــــــــالة'),
     'EXT_TRNFR_SHPMTS.ON-ERROR (ORA-02291)'),
    ('TS_SRC_SDP_FK', 'رمز جمرك المصدر غير صحيح', 'EXT_TRNFR_SHPMTS.ON-ERROR (ORA-02291)'),
    ('TS_SDP_FK', 'جمرك غير صحيح', 'EXT_TRNFR_SHPMTS.ON-ERROR (ORA-02291)'),
    ('TS_FP_FK2', 'جمرك غير صحيح', 'EXT_TRNFR_SHPMTS.ON-ERROR (ORA-02291)'),
    ('TS_FP_FK', 'جمرك غير صحيح', 'EXT_TRNFR_SHPMTS.ON-ERROR (ORA-02291)'),
    ('TS_BASR_FK', cic_amsg.msg_get_text(13, 'This <p1> does not exist', 'Ba Strg Req Nbr,Ba Strg Req Dt,Ba Port Cd'),
     'EXT_TRNFR_SHPMTS.ON-ERROR (ORA-02291)'),
    ('BSC_TS_FK', cic_amsg.msg_get_text(5, C5, 'EXT_TRNFR_SHPMTS', 'BA_STRG_CNTNRS'), 'EXT_TRNFR_SHPMTS.ON-ERROR (ORA-02292)'),
]
DECIMAL_ITEMS = ()

# ----------------------------------------------------------------------------- page 4120
R_REQ, R_TABS = '4120:plug:BA_STRG_REQS', '4120:plug:CG_M_TAB_1'
R_OWN, R_EXT = '4120:plug:BA_OWNERSHIPS', '4120:plug:EXT_TRNFR_SHPMTS'
RECORD = ':P0_PAGE_PK IS NOT NULL'
HIJRI = '&P4120_HIJRI_DATE_FORMAT.'
RO_REQ = 'SPSS4120.BA_STRG_REQS_IS_READ_ONLY(P_PAGE_PK => :P0_PAGE_PK, P_OWNERSHIP => :P4120_OWNERSHIP)'
RO_OWN = ('SPSS4120.BA_OWNERSHIPS_IS_READ_ONLY(P_PAGE_PK => :P0_PAGE_PK, P_OWN_ROW_ID => :P4120_OWN_ROW_ID, '
          'P_OWNERSHIP => :P4120_OWNERSHIP)')
RO_OWN_INSERT_ONLY = ':P4120_OWN_ROW_ID IS NOT NULL OR ' + RO_OWN
RO_EXT_INSERT_ONLY = ':P4120_SHPMT_ROW_ID IS NOT NULL'
# items in canvas order: region, name, column, type, label, data type, newline, span, extra
REQUEST_ITEMS = [
    (R_REQ, 'PORT_CD', 'PORT_CD', 'NATIVE_DISPLAY_ONLY', 'جمرك التسجـــــيل', 'NUMBER', True, 2,
     dict(send=True, req_label=True,
          src='BA_STRG_REQS.PORT_CD (Required, Insert / Update Allowed = false; INIT_REQ_REC: P_CURR_PORT_CD)')),
    (R_REQ, 'L_SDP_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الميناء', None, False, 4,
     dict(src='BA_STRG_REQS.L_SDP_PORT_NAME (non-database; POST-QUERY CGFK$QRY_BA_STRG_REQS_BASR_SDP / INIT_REQ_REC)')),
    (R_REQ, 'REQ_STA_CD', 'REQ_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة الطلب', 'NUMBER', False, 4,
     dict(lov='LOV_REQUEST_STATUS', default='1', send=True,
          src='BA_STRG_REQS.REQ_STA_CD (list item, InitializeValue 1; never entrable: INIT_FORM Make_Field_Entrable '
              'FALSE; set by EXEC_FUNS)')),
    (R_REQ, 'STRG_REQ_NBR', 'STRG_REQ_NBR', 'NATIVE_NUMBER_FIELD', 'رقـم طلب التخزيـن', 'NUMBER', True, 2,
     dict(maxlen=7, read_only=RECORD,
          src='BA_STRG_REQS.STRG_REQ_NBR (Update Allowed = false; set by PRE-INSERT; typed on a new record to find a '
              'request: KEY-NEXT-ITEM; KEY-LISTVAL / REQ_NBR_LOV_BUT -> LOV form LOV_BA_STRG_REQS = page 0 SEARCH)')),
    (R_REQ, 'STRG_REQ_DT', 'STRG_REQ_DT', 'NATIVE_TEXT_FIELD', 'بتاريــــــــخ', 'DATE', False, 2,
     dict(req_label=True, mask=HIJRI, hijri=True, maxlen=10, read_only=RECORD,
          src='BA_STRG_REQS.STRG_REQ_DT (Hijri, Required, Update Allowed = false; WHEN-VALIDATE-ITEM; INIT_REQ_REC: '
              'today)')),
    (R_REQ, 'GOODS_ORIGIN_CD', 'GOODS_ORIGIN_CD', 'NATIVE_SELECT_LIST', 'جهة ورود البضاعة', 'NUMBER', False, 4,
     dict(req_label=True, lov='LOV_BA_GDS_ORIGINS', lov_null='NO', default='1', read_only=RECORD,
          src='BA_STRG_REQS.GOODS_ORIGIN_CD (list item, Required, InitializeValue 1, Update Allowed = false; '
              'POST-CHANGE: tab page 2 for 3)')),
    (R_REQ, 'STRG_REQ_RMRKS', 'STRG_REQ_RMRKS', 'NATIVE_TEXTAREA', 'مـــلاحظـــــــــــات', 'VARCHAR2', True, 12,
     dict(maxlen=200, read_only=RO_REQ,
          src='BA_STRG_REQS.STRG_REQ_RMRKS (request query only for REQ_STA_CD 4 / 6: WHEN-NEW-RECORD-INSTANCE)')),
]
OWNER_ITEMS = [
    (R_OWN, 'OWN_SEQ', 'OWN_SEQ', 'NATIVE_DISPLAY_ONLY', 'مسلسل الملكـيـــــــة', 'NUMBER', True, 2,
     dict(send=True, src='BA_OWNERSHIPS.OWN_SEQ (Update Allowed = false; set by PRE-INSERT; KEY-NEXT-ITEM / OWN_SEQ2 '
                         'only re-query the block)')),
    (R_OWN, 'DIRECTION_CD', 'DIRECTION_CD', 'NATIVE_SELECT_LIST', 'غرض التخزين بالايداع', 'NUMBER', False, 4,
     dict(req_label=True, lov='LOV_BA_DIRECTION_TYPES', lov_null='NO', default='1', read_only=RO_OWN,
          src='BA_OWNERSHIPS.DIRECTION_CD (list item, InitializeValue 1; WHEN-VALIDATE-ITEM)')),
    (R_OWN, 'OWN_DT', 'OWN_DT', 'NATIVE_TEXT_FIELD', 'تاريخ التملك بالايداع', 'DATE', False, 3,
     dict(req_label=True, mask=HIJRI, hijri=True, maxlen=10, read_only=RO_OWN,
          src='BA_OWNERSHIPS.OWN_DT (Hijri, Required; WHEN-VALIDATE-ITEM; INIT_OWNER_REC: today)')),
    (R_OWN, 'NTLY_CTRY_CD', 'NTLY_CTRY_CD', 'NATIVE_POPUP_LOV', 'جنسيــة المــــــالـــك', 'NUMBER', True, 2,
     dict(lov='LOV_COUNTRIES', maxlen=4, read_only=RO_OWN,
          src='BA_OWNERSHIPS.NTLY_CTRY_CD (WHEN-VALIDATE-ITEM 18-204; KEY-LISTVAL / NTLY_CTRY_CD2 -> CALL_CTRY_LOV = LOV '
              'form LOV_COUNTRIES STATUS 1; INIT_OWNER_REC: 100)')),
    (R_OWN, 'L_CTRY_CRTY_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الدولة', None, False, 4,
     dict(src='BA_OWNERSHIPS.L_CTRY_CRTY_ARBC_NAME (non-database; POST-QUERY / NTLY_CTRY_CD.WHEN-VALIDATE-ITEM)')),
    (R_OWN, 'IMPR_NBR', 'IMPR_NBR', 'NATIVE_POPUP_LOV', 'رقــــم المستــــــورد', 'NUMBER', False, 3,
     dict(lov='LOV_IMPR', maxlen=11, read_only=RO_OWN,
          src='BA_OWNERSHIPS.IMPR_NBR (entrable for NTLY_CTRY_CD 100 only; WHEN-VALIDATE-ITEM 18-220; KEY-LISTVAL / '
              'IMPR_NBR2 -> LOV form LOV_IMPR of the request port)')),
    (R_OWN, 'OWNERSHIPS_OWNER_NAME', 'OWNER_NAME', 'NATIVE_TEXT_FIELD', 'اســــــم المــــــالـــك', 'VARCHAR2', True, 6,
     dict(req_label=True, maxlen=200, read_only=RO_OWN_INSERT_ONLY,
          src='BA_OWNERSHIPS.OWNER_NAME (Update Allowed = false; from the importer, entrable and required without one: '
              'IMPR_NBR.WHEN-VALIDATE-ITEM; copied into BA_STRG_REQS.OWNER_NAME)')),
    (R_OWN, 'BUS_ID_TYPE_CD', 'BUS_ID_TYPE_CD', 'NATIVE_POPUP_LOV', 'نوع الرقم الاستدلالى', 'NUMBER', False, 2,
     dict(lov='LOV_BUS_ID_TYPES', maxlen=4, read_only=RO_OWN,
          src='BA_OWNERSHIPS.BUS_ID_TYPE_CD (WHEN-VALIDATE-ITEM; KEY-LISTVAL / BUS_ID_TYPE_CD2 -> LOV form LOV_BUS_ID)')),
    (R_OWN, 'L_BIT_BUS_ID_TYPE_NAME', None, 'NATIVE_DISPLAY_ONLY', 'مسمى  نوع الرقم الاستدلالى', None, False, 4,
     dict(src='BA_OWNERSHIPS.L_BIT_BUS_ID_TYPE_NAME (non-database; POST-QUERY / BUS_ID_TYPE_CD.WHEN-VALIDATE-ITEM)')),
    (R_OWN, 'ID_NBR', 'ID_NBR', 'NATIVE_TEXT_FIELD', 'الرقم الاستدلالي', 'VARCHAR2', True, 3,
     dict(maxlen=15, read_only=RO_OWN, src='BA_OWNERSHIPS.ID_NBR')),
    (R_OWN, 'ID_SUB', 'ID_SUB', 'NATIVE_TEXT_FIELD', '/', 'VARCHAR2', False, 2,
     dict(maxlen=10, read_only=RO_OWN, src='BA_OWNERSHIPS.ID_SUB')),
    (R_OWN, 'OWNER_TEL', 'OWNER_TEL', 'NATIVE_TEXT_FIELD', 'رقــــم الهـــــــــاتف', 'VARCHAR2', False, 3,
     dict(maxlen=20, read_only=RO_OWN, src='BA_OWNERSHIPS.OWNER_TEL')),
    (R_OWN, 'OWNER_ADDRESS', 'OWNER_ADDRESS', 'NATIVE_TEXT_FIELD', 'العنــــــــــــــــــــوان', 'VARCHAR2', True, 8,
     dict(maxlen=100, read_only=RO_OWN, src='BA_OWNERSHIPS.OWNER_ADDRESS')),
    (R_OWN, 'BLUID_CD', None, 'NATIVE_POPUP_LOV', 'التخزين فى المبنى', 'VARCHAR2', True, 2,
     dict(lov='LOV_BA_BUILDING', maxlen=20, read_only=RO_OWN,
          src='BA_OWNERSHIPS.BLUID_CD (non-database; WHEN-VALIDATE-ITEM -> BLDG_NAME; KEY-LISTVAL / BLUID_CD2 -> LOV form '
              'LOV_BA_BUILDING; filter of the warehouse list)')),
    (R_OWN, 'BLDG_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم المبنى', None, False, 4,
     dict(src='BA_OWNERSHIPS.BLDG_NAME (non-database; POST-QUERY CGFK$QRY_BA_OWNERSHIPS_BOW_BW_ / BLUID_CD)')),
    (R_OWN, 'WHSE_CD2', 'WHSE_CD', 'NATIVE_POPUP_LOV', 'بالـمستــودع', 'VARCHAR2', False, 2,
     dict(lov='LOV_BA_WHOUSE', maxlen=25, read_only=RO_OWN,
          src='BA_OWNERSHIPS.WHSE_CD2 (column WHSE_CD; WHEN-VALIDATE-ITEM; KEY-LISTVAL / WHSE_CD22 -> LOV form '
              'LOV_BA_WHOUSE of the building)')),
    (R_OWN, 'WHSE_NAME', None, 'NATIVE_DISPLAY_ONLY', 'مسمى المستودع', None, False, 4,
     dict(src='BA_OWNERSHIPS.WHSE_NAME (non-database; POST-QUERY / WHSE_CD2.WHEN-VALIDATE-ITEM)')),
    (R_OWN, 'OWN_TRNFR_REF_NBR', 'OWN_TRNFR_REF_NBR', 'NATIVE_TEXT_FIELD', ' رقـم مرجعية الملكية', 'VARCHAR2', True, 3,
     dict(maxlen=20, read_only=RO_OWN, src='BA_OWNERSHIPS.OWN_TRNFR_REF_NBR')),
    (R_OWN, 'OWN_TRNFR_REF_DT', 'OWN_TRNFR_REF_DT', 'NATIVE_TEXT_FIELD', 'بتــــاريـــــخ', 'DATE', False, 3,
     dict(mask=HIJRI, hijri=True, maxlen=10, read_only=RO_OWN,
          src='BA_OWNERSHIPS.OWN_TRNFR_REF_DT (Hijri; WHEN-VALIDATE-ITEM)')),
    (R_OWN, 'OWN_TRNFR_RMRKS', 'OWN_TRNFR_RMRKS', 'NATIVE_TEXTAREA', 'مـــلاحظــــــــــــــات', 'VARCHAR2', True, 12,
     dict(maxlen=200, read_only=RO_OWN, src='BA_OWNERSHIPS.OWN_TRNFR_RMRKS')),
]
SHIPMENT_ITEMS = [
    (R_EXT, 'SRCE_SAUDI_PORT_CD', 'SRCE_SAUDI_PORT_CD', 'NATIVE_POPUP_LOV', 'جمــرك الإحـــــــــــالة', 'NUMBER', True, 2,
     dict(req_label=True, lov='LOV_SD_PORTS', maxlen=4, read_only=RO_EXT_INSERT_ONLY,
          src='EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD (Update Allowed = false; WHEN-VALIDATE-ITEM; KEY-LISTVAL / '
              'SRCE_SAUDI_PORT_CD2 -> LOV form PORTS_LOV P_STATUS 1, D1)')),
    (R_EXT, 'SDP_PORT_NAME2', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 4,
     dict(src='EXT_TRNFR_SHPMTS.SDP_PORT_NAME2 (non-database; POST-QUERY / SRCE_SAUDI_PORT_CD.WHEN-VALIDATE-ITEM)')),
    (R_EXT, 'TRNFR_REASON_CD', 'TRNFR_REASON_CD', 'NATIVE_SELECT_LIST', 'سبب التحـــــــــويــــل', 'NUMBER', False, 4,
     dict(lov='LOV_EXT_SHPMT_TRNFR_REASONS', lov_null='NO', default='1',
          src='EXT_TRNFR_SHPMTS.TRNFR_REASON_CD (list item, InitializeValue 1)')),
    (R_EXT, 'ORGINAL_MFST_NBR', 'ORGINAL_MFST_NBR', 'NATIVE_NUMBER_FIELD', 'رقم المانفيست الأصلي', 'NUMBER', True, 3,
     dict(maxlen=11, src='EXT_TRNFR_SHPMTS.ORGINAL_MFST_NBR')),
    (R_EXT, 'ORIGINAL_MFST_DT', 'ORIGINAL_MFST_DT', 'NATIVE_TEXT_FIELD', 'تـاريخـه', 'DATE', False, 2,
     dict(req_label=True, mask=HIJRI, hijri=True, maxlen=10,
          src='EXT_TRNFR_SHPMTS.ORIGINAL_MFST_DT (Hijri, Required; WHEN-VALIDATE-ITEM)')),
    (R_EXT, 'ORGINAL_BL_NBR', 'ORGINAL_BL_NBR', 'NATIVE_TEXT_FIELD', 'رقم البوليصـة', 'VARCHAR2', False, 3,
     dict(maxlen=20, src='EXT_TRNFR_SHPMTS.ORGINAL_BL_NBR')),
    (R_EXT, 'TRNFR_SHPMTS_OWNER_NAME', 'OWNER_NAME', 'NATIVE_TEXT_FIELD', 'اســــم المــــــالـــــــك', 'VARCHAR2', True, 6,
     dict(maxlen=60, src='EXT_TRNFR_SHPMTS.OWNER_NAME (name used by BA_STRG_REQS / BA_OWNERSHIPS too: '
                         'P4120_EXT_TRNFR_SHPMTS_OWNER_NAME > 30 bytes)')),
    (R_EXT, 'SHPMT_GNRL_DESCRPTN', 'SHPMT_GNRL_DESCRPTN', 'NATIVE_TEXT_FIELD', 'وصـــــف البضــــاعــة', 'VARCHAR2', True, 8,
     dict(maxlen=100, src='EXT_TRNFR_SHPMTS.SHPMT_GNRL_DESCRPTN')),
    (R_EXT, 'REMARKS', 'REMARKS', 'NATIVE_TEXTAREA', 'مـــــلاحظـــــــــــــــات', 'VARCHAR2', True, 12,
     dict(maxlen=200, src='EXT_TRNFR_SHPMTS.REMARKS')),
]
HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_REQ, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'BA_STRG_REQS ROWID (Form region BA_STRG_REQS primary key, = P0_PAGE_PK)'),
    (R_REQ, 'TOT_CNTNRS_QTY', 'TOT_CNTNRS_QTY', 'NUMBER', 'Y', '0',
     'BA_STRG_REQS.TOT_CNTNRS_QTY (Visible = false, InitializeValue 0)'),
    (R_REQ, 'STRG_DIRECTION_CD', 'STRG_DIRECTION_CD', 'NUMBER', 'Y', '1',
     'BA_STRG_REQS.STRG_DIRECTION_CD (Visible = false, InitializeValue 1; = BA_OWNERSHIPS.DIRECTION_CD: PRE-INSERT / '
     'PRE-UPDATE)'),
    (R_REQ, 'OWNER_NAME', 'OWNER_NAME', 'VARCHAR2', 'Y', None,
     'BA_STRG_REQS.OWNER_NAME (Visible = false; = BA_OWNERSHIPS.OWNER_NAME: PRE-INSERT / PRE-UPDATE)'),
    (R_OWN, 'OWN_ROW_ID', 'ROWID', 'ROWID', 'Y', None,
     'BA_OWNERSHIPS ROWID (Form region BA_OWNERSHIPS primary key; relation CGFK$BOW_BASR_FK, newest OWN_SEQ first)'),
    (R_EXT, 'SHPMT_ROW_ID', 'ROWID', 'ROWID', 'Y', None,
     'EXT_TRNFR_SHPMTS ROWID (Form region EXT_TRNFR_SHPMTS primary key; relation CGFK$TS_BASR_FK)'),
    (R_REQ, 'STRG_REQ_EXISTS', None, None, 'N', 'N',
     'STRG_REQ_NBR.KEY-NEXT-ITEM: Y = one request (EXECUTE_QUERY), M = several (search page 412001); default N '
     '(user rule 2026-11-26)'),
    (R_REQ, 'OWNERSHIP', None, None, 'N', 'N',
     ':GLOBAL.OWNERSHIP (Y while a change of owner is entered: EXEC_FUNS CHANGE_OWNER; N after the save / '
     'EXECUTE_QUERY)'),
    (R_REQ, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_REQ, 'CONFIRM_TEXT', None, None, 'N', None, 'STR.DISPARBMSG(18, n, CONFIRM) text of the function (FOS CHECK_FUNCTION)'),
    (R_REQ, 'CALL_URL', None, None, 'N', None, 'URL of the module / report of a function (FOS SPSS4120.CALL_FUNCTION)'),
    (R_REQ, 'CALL_TARGET', None, None, 'N', None, 'how to open P4120_CALL_URL (SUBMIT / REDIRECT / _blank / NONE)'),
    (R_REQ, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS (Forms commit message)'),
    (R_REQ, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS4120.ADJ_FUNS)'),
    (R_REQ, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID'),
    (R_REQ, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_REQ, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]
USERS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'
OWNER_VALUES = ('P_DIRECTION_CD => :P4120_DIRECTION_CD, P_OWN_DT => :P4120_OWN_DT, P_NTLY_CTRY_CD => :P4120_NTLY_CTRY_CD, '
                'P_IMPR_NBR => :P4120_IMPR_NBR, P_OWNERSHIPS_OWNER_NAME => :P4120_OWNERSHIPS_OWNER_NAME, '
                'P_BUS_ID_TYPE_CD => :P4120_BUS_ID_TYPE_CD, P_ID_NBR => :P4120_ID_NBR, P_ID_SUB => :P4120_ID_SUB, '
                'P_OWNER_ADDRESS => :P4120_OWNER_ADDRESS, P_OWNER_TEL => :P4120_OWNER_TEL, P_WHSE_CD2 => :P4120_WHSE_CD2, '
                'P_OWN_TRNFR_REF_NBR => :P4120_OWN_TRNFR_REF_NBR, P_OWN_TRNFR_REF_DT => :P4120_OWN_TRNFR_REF_DT, '
                'P_OWN_TRNFR_RMRKS => :P4120_OWN_TRNFR_RMRKS')
SHIPMENT_VALUES = ('P_SRCE_SAUDI_PORT_CD => :P4120_SRCE_SAUDI_PORT_CD, P_TRNFR_REASON_CD => :P4120_TRNFR_REASON_CD, '
                   'P_ORGINAL_MFST_NBR => :P4120_ORGINAL_MFST_NBR, P_ORIGINAL_MFST_DT => :P4120_ORIGINAL_MFST_DT, '
                   'P_ORGINAL_BL_NBR => :P4120_ORGINAL_BL_NBR, P_TRNFR_SHPMTS_OWNER_NAME => :P4120_TRNFR_SHPMTS_OWNER_NAME, '
                   'P_SHPMT_GNRL_DESCRPTN => :P4120_SHPMT_GNRL_DESCRPTN, P_REMARKS => :P4120_REMARKS')

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every request of the port while the search text is empty (user request',
    '-- 2026-11-26). LOV form LOV_BA_STRG_REQS of STRG_REQ_NBR.KEY-LISTVAL / SHOW_STG_REQ_LOV: block BA_STRG_REQS WHERE',
    '-- PORT_CD = NVL(:PARAMETER.P_PORT_CD, PORT_CD) AND STRG_REQ_NBR = NVL(:PARAMETER.P_REQ_NBR, STRG_REQ_NBR) (P_REQ_DT /',
    '-- P_REQ_STA_CD are not passed by SPSS4120); the list items shown by their meaning. ORDER BY STRG_REQ_DT DESC,',
    '-- STRG_REQ_NBR DESC not kept: no ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(bsr.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               bsr.strg_req_nbr, FORMS_APX.HIJRI_TEXT(bsr.strg_req_dt) AS strg_req_dt, bsr.owner_name,',
    '               gdo.rv_meaning AS goods_origin, dir.rv_meaning AS strg_direction, sta.rv_meaning AS req_sta',
    '          FROM ba_strg_reqs bsr, cg_ref_codes gdo, cg_ref_codes dir, cg_ref_codes sta',
    '         WHERE bsr.port_cd = NVL(:P412001_P_PORT_CD, bsr.port_cd)',
    '           AND (:P412001_P_REQ_NBR IS NULL OR bsr.strg_req_nbr = :P412001_P_REQ_NBR)',
    "           AND gdo.rv_domain (+) = 'BA_GDS_ORIGINS' AND gdo.rv_low_value (+) = TO_CHAR(bsr.goods_origin_cd)",
    "           AND dir.rv_domain (+) = 'BA_DIRECTION_TYPES' AND dir.rv_low_value (+) = TO_CHAR(bsr.strg_direction_cd)",
    "           AND sta.rv_domain (+) = 'REQUEST_STATUS' AND sta.rv_low_value (+) = TO_CHAR(bsr.req_sta_cd)) x",
    " WHERE (:P412001_SEARCH IS NULL OR INSTR(UPPER(x.strg_req_nbr || '|' || x.strg_req_dt || '|' || x.owner_name || '|' ||",
    "                   x.goods_origin || '|' || x.strg_direction || '|' || x.req_sta), UPPER(TRIM(:P412001_SEARCH))) > 0)"])
SEARCH_COLUMNS = [   # LOV_BA_STRG_REQS.BA_STRG_REQS items in canvas order
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('STRG_REQ_NBR', 'رقم الطلب', 'NUMBER', 'link'),
    ('STRG_REQ_DT', 'تاريخ الطلب', 'VARCHAR2', 'text'), ('OWNER_NAME', 'اسم المالك', 'VARCHAR2', 'text'),
    ('GOODS_ORIGIN', 'جهة ورود البضاعة', 'VARCHAR2', 'text'), ('STRG_DIRECTION', 'الغرض من الايداع', 'VARCHAR2', 'text'),
    ('REQ_STA', 'حالة الطلب', 'VARCHAR2', 'text')]
SEARCH_PARAMETER_NAMES = ['P_PORT_CD', 'P_REQ_NBR']
SEARCH_PARAMETERS = ('-- STRG_REQ_NBR.KEY-LISTVAL / SHOW_STG_REQ_LOV: Add_Parameter P_PORT_CD / P_REQ_NBR of the request\n'
                     ':P412001_P_PORT_CD := :P4120_PORT_CD;\n'
                     ':P412001_P_REQ_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P4120_STRG_REQ_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

CREATE, SAVE_, DELETE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"
CREATE_SAVE = ":REQUEST IN ('CREATE', 'SAVE')"
REQUEST_UPDATE = ":REQUEST = 'SAVE' AND NOT " + RO_REQ
OWN_EDIT = CREATE_SAVE + ' AND NOT ' + RO_OWN
EXT_ENTERED = (CREATE_SAVE + ' AND :P4120_GOODS_ORIGIN_CD = 3 AND (:P4120_SHPMT_ROW_ID IS NOT NULL OR COALESCE('
               ':P4120_SRCE_SAUDI_PORT_CD, :P4120_ORGINAL_MFST_NBR, :P4120_ORIGINAL_MFST_DT, :P4120_ORGINAL_BL_NBR, '
               ':P4120_TRNFR_SHPMTS_OWNER_NAME, :P4120_SHPMT_GNRL_DESCRPTN, :P4120_REMARKS) IS NOT NULL)')
FORM_DML = "'DML'"   # marker: Process form (NATIVE_FORM_DML)
FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)
PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS4120.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of BA_STRG_REQS, URL-safe from page 412001)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P4120_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P4120_MODULE_ID, FORM_NAME => 'SPSS4120');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P4120_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form BA_STRG_REQS', FORM_INIT, None, 'block BA_STRG_REQS fetch', None, R_REQ),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS4120.POST_QUERY(P_PORT_CD => :P4120_PORT_CD, P_L_SDP_PORT_NAME => :P4120_L_SDP_PORT_NAME);',
     ':P4120_ROW_ID IS NOT NULL', 'BA_STRG_REQS.POST-QUERY (port name)', None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS4120.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_PORT_CD => :P4120_PORT_CD, '
     'P_STRG_REQ_DT => :P4120_STRG_REQ_DT, P_L_SDP_PORT_NAME => :P4120_L_SDP_PORT_NAME);',
     ':P4120_ROW_ID IS NULL AND :P4120_PORT_CD IS NULL',
     'BA_STRG_REQS.WHEN-NEW-RECORD-INSTANCE -> PU INIT_REQ_REC (new request: port, today, port name)', None, None),
    ('BEFORE_HEADER', 70, 'BA_OWNERSHIPS PRE-QUERY',
     ':P4120_OWN_ROW_ID := SPSS4120.BA_OWNERSHIPS_PRE_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_OWNERSHIP => :P4120_OWNERSHIP);',
     None, 'relation CGFK$BOW_BASR_FK + ORDER BY OWN_SEQ DESC (newest ownership; none while CHANGE_OWNER is entered)',
     None, None),
    ('BEFORE_HEADER', 80, 'Initialize form BA_OWNERSHIPS', FORM_INIT, None, 'block BA_OWNERSHIPS fetch', None, R_OWN),
    ('BEFORE_HEADER', 90, 'BA_OWNERSHIPS POST-QUERY',
     'SPSS4120.BA_OWNERSHIPS_POST_QUERY(P_PORT_CD => :P4120_PORT_CD, P_NTLY_CTRY_CD => :P4120_NTLY_CTRY_CD, '
     'P_BUS_ID_TYPE_CD => :P4120_BUS_ID_TYPE_CD, P_WHSE_CD2 => :P4120_WHSE_CD2, '
     'P_L_CTRY_CRTY_ARBC_NAME => :P4120_L_CTRY_CRTY_ARBC_NAME, P_L_BIT_BUS_ID_TYPE_NAME => :P4120_L_BIT_BUS_ID_TYPE_NAME, '
     'P_BLDG_NAME => :P4120_BLDG_NAME, P_WHSE_NAME => :P4120_WHSE_NAME);',
     ':P4120_OWN_ROW_ID IS NOT NULL', 'BA_OWNERSHIPS.POST-QUERY (country, business id type, warehouse / building names)',
     None, None),
    ('BEFORE_HEADER', 100, 'BA_OWNERSHIPS WHEN-CREATE-RECORD',
     'SPSS4120.BA_OWNERSHIPS_CREATE_RECORD(P_OWN_DT => :P4120_OWN_DT, P_NTLY_CTRY_CD => :P4120_NTLY_CTRY_CD, '
     'P_L_CTRY_CRTY_ARBC_NAME => :P4120_L_CTRY_CRTY_ARBC_NAME);',
     ':P4120_OWN_ROW_ID IS NULL AND :P4120_OWN_DT IS NULL',
     'BA_OWNERSHIPS.WHEN-CREATE-RECORD -> PU INIT_OWNER_REC (OWN_DT today, NTLY_CTRY_CD 100)', None, None),
    ('BEFORE_HEADER', 110, 'EXT_TRNFR_SHPMTS PRE-QUERY',
     ':P4120_SHPMT_ROW_ID := SPSS4120.EXT_TRNFR_SHPMTS_PRE_QUERY(P_PAGE_PK => :P0_PAGE_PK);', None,
     'relation CGFK$TS_BASR_FK (transfer of the request)', None, None),
    ('BEFORE_HEADER', 120, 'Initialize form EXT_TRNFR_SHPMTS', FORM_INIT, None, 'block EXT_TRNFR_SHPMTS fetch', None, R_EXT),
    ('BEFORE_HEADER', 130, 'EXT_TRNFR_SHPMTS POST-QUERY',
     'SPSS4120.EXT_TRNFR_SHPMTS_POST_QUERY(P_SRCE_SAUDI_PORT_CD => :P4120_SRCE_SAUDI_PORT_CD, '
     'P_SDP_PORT_NAME2 => :P4120_SDP_PORT_NAME2);',
     ':P4120_SHPMT_ROW_ID IS NOT NULL', 'EXT_TRNFR_SHPMTS.POST-QUERY (source port name)', None, None),
    ('BEFORE_HEADER', 140, 'ADJ_FUNS', ':P4120_ADJ_FUNS := SPSS4120.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK);',
     None, 'PU ADJ_FUNS (allow-list of the side menu)', None, None),
    ('BEFORE_HEADER', 150, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P4120_MODULE_ID, P_HERO_TITLE => :P4120_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS4120.EXEC_FUNS(FUNCTION_CODE => :P4120_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, %s, '
     'P_OWNERSHIP => :P4120_OWNERSHIP, P_MESSAGE => :P4120_FUNCTION_MESSAGE);' % USERS,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (data functions; TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P4120_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS4120.PRE_QUERY(P_PORT_CD => :P4120_PORT_CD, P_STRG_REQ_NBR => :P4120_STRG_REQ_NBR);\n'
     ":P4120_OWNERSHIP := 'N';",
     ":REQUEST = 'EXECUTE_QUERY'", 'BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM + PRE-QUERY (EXECUTE_QUERY of the request)',
     None, None),
    ('AFTER_SUBMIT', 10, 'BA_STRG_REQS PRE-INSERT',
     'SPSS4120.PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_PORT_CD => :P4120_PORT_CD, P_STRG_REQ_DT => :P4120_STRG_REQ_DT, '
     'P_OWNERSHIPS_OWNER_NAME => :P4120_OWNERSHIPS_OWNER_NAME, P_DIRECTION_CD => :P4120_DIRECTION_CD, %s, '
     'P_STRG_REQ_NBR => :P4120_STRG_REQ_NBR, P_OWNER_NAME => :P4120_OWNER_NAME, '
     'P_STRG_DIRECTION_CD => :P4120_STRG_DIRECTION_CD);' % USERS,
     CREATE, 'BA_STRG_REQS.PRE-INSERT (number in the fiscal year, owner / purpose of the ownership, ACTIVITY 18-8-1)',
     None, None),
    ('AFTER_SUBMIT', 20, 'BA_STRG_REQS PRE-UPDATE',
     'SPSS4120.PRE_UPDATE(P_PAGE_PK => :P0_PAGE_PK, P_OWNERSHIPS_OWNER_NAME => :P4120_OWNERSHIPS_OWNER_NAME, '
     'P_DIRECTION_CD => :P4120_DIRECTION_CD, %s, P_OWNER_NAME => :P4120_OWNER_NAME, '
     'P_STRG_DIRECTION_CD => :P4120_STRG_DIRECTION_CD);' % USERS,
     REQUEST_UPDATE, 'BA_STRG_REQS.PRE-UPDATE (ACTIVITY 18-8-2) + BA_OWNERSHIPS.PRE-UPDATE (owner / purpose copy)',
     None, None),
    ('AFTER_SUBMIT', 30, 'BA_STRG_REQS PRE-DELETE',
     'SPSS4120.PRE_DELETE(P_PAGE_PK => :P0_PAGE_PK, %s);' % USERS,
     DELETE_, 'BA_STRG_REQS.KEY-DELREC + CGRI$CHK_BA_STRG_REQS + PRE-DELETE (ownership / transfer deleted with it, D3)',
     None, None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML,
     "%s OR (%s) OR %s" % (CREATE, REQUEST_UPDATE, DELETE_),
     'block BA_STRG_REQS DML (TOOLBAR.SAVE / KEY-F5 COMMIT, KEY-DELREC)', 'تم الحفظ بنجاح', R_REQ),
    ('AFTER_SUBMIT', 50, 'P0_PAGE_PK',
     ':P0_PAGE_PK := SPSS4120.REQUEST_PAGE_PK(P_PORT_CD => :P4120_PORT_CD, P_STRG_REQ_NBR => :P4120_STRG_REQ_NBR, '
     'P_STRG_REQ_DT => :P4120_STRG_REQ_DT);',
     CREATE, 'f345 key of the inserted request (the record stays current after COMMIT_FORM)', None, None),
    ('AFTER_SUBMIT', 60, 'BA_OWNERSHIPS SAVE_ROW',
     'SPSS4120.BA_OWNERSHIPS_SAVE_ROW(P_PAGE_PK => :P0_PAGE_PK, P_OWN_ROW_ID => :P4120_OWN_ROW_ID, '
     'P_OWNERSHIP => :P4120_OWNERSHIP, %s, %s);' % (OWNER_VALUES, USERS),
     CREATE_SAVE, 'BA_OWNERSHIPS.PRE-INSERT / PRE-UPDATE + the block DML (posted after its master)', None, None),
    ('AFTER_SUBMIT', 70, 'EXT_TRNFR_SHPMTS SAVE_ROW',
     'SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW(P_PAGE_PK => :P0_PAGE_PK, P_GOODS_ORIGIN_CD => :P4120_GOODS_ORIGIN_CD, '
     'P_SHPMT_ROW_ID => :P4120_SHPMT_ROW_ID, %s, P_CURR_PORT_CD => :P_CURR_PORT_CD);' % SHIPMENT_VALUES,
     CREATE_SAVE, 'EXT_TRNFR_SHPMTS.PRE-INSERT + the block DML (GOODS_ORIGIN_CD 3 only)', None, None),
]
def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P4120_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)
def hijri(item, cond, s):
    return ('%s VALIDATION' % item, item, 'RETURN FORMS_APX.HIJRI_DATE_ERROR(:P4120_%s);' % item, cond, s)
VALIDATIONS = [   # name, item, code, condition, source
    required('STRG_REQ_NBR', 'رقـم طلب التخزيـن', ":REQUEST = 'EXECUTE_QUERY'", 'BA_STRG_REQS.STRG_REQ_NBR (query key)'),
    ('STRG_REQ_NBR VALIDATION', 'STRG_REQ_NBR',
     'RETURN SPSS4120.STRG_REQ_NBR_VALIDATION(P_PORT_CD => :P4120_PORT_CD, P_STRG_REQ_NBR => :P4120_STRG_REQ_NBR);',
     ":REQUEST = 'EXECUTE_QUERY'", 'BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM (18-225)'),
    required('STRG_REQ_DT', 'بتاريــــــــخ', CREATE, 'BA_STRG_REQS.STRG_REQ_DT (Required = true)'),
    hijri('STRG_REQ_DT', CREATE, 'BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    required('GOODS_ORIGIN_CD', 'جهة ورود البضاعة', CREATE, 'BA_STRG_REQS.GOODS_ORIGIN_CD (Required = true)'),
    required('DIRECTION_CD', 'غرض التخزين بالايداع', OWN_EDIT, 'BA_OWNERSHIPS.DIRECTION_CD (column NOT NULL)'),
    ('DIRECTION_CD VALIDATION', 'DIRECTION_CD',
     'RETURN SPSS4120.DIRECTION_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_GOODS_ORIGIN_CD => :P4120_GOODS_ORIGIN_CD, '
     'P_DIRECTION_CD => :P4120_DIRECTION_CD);', OWN_EDIT, 'BA_OWNERSHIPS.DIRECTION_CD.WHEN-VALIDATE-ITEM'),
    required('OWN_DT', 'تاريخ التملك بالايداع', OWN_EDIT, 'BA_OWNERSHIPS.OWN_DT (Required = true)'),
    hijri('OWN_DT', OWN_EDIT, 'BA_OWNERSHIPS.OWN_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('NTLY_CTRY_CD VALIDATION', 'NTLY_CTRY_CD',
     'RETURN SPSS4120.NTLY_CTRY_CD_VALIDATION(P_NTLY_CTRY_CD => :P4120_NTLY_CTRY_CD);', OWN_EDIT,
     'BA_OWNERSHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (18-204)'),
    ('IMPR_NBR VALIDATION', 'IMPR_NBR',
     'RETURN SPSS4120.IMPR_NBR_VALIDATION(P_PORT_CD => :P4120_PORT_CD, P_IMPR_NBR => :P4120_IMPR_NBR);', OWN_EDIT,
     'BA_OWNERSHIPS.IMPR_NBR.WHEN-VALIDATE-ITEM (18-220)'),
    required('OWNERSHIPS_OWNER_NAME', 'اســــــم المــــــالـــك', OWN_EDIT + ' AND :P4120_OWN_ROW_ID IS NULL',
             'BA_OWNERSHIPS.OWNER_NAME (REQUIRED without importer: IMPR_NBR.WHEN-VALIDATE-ITEM; BA_STRG_REQS.PRE-INSERT)'),
    ('BUS_ID_TYPE_CD VALIDATION', 'BUS_ID_TYPE_CD',
     'RETURN SPSS4120.BUS_ID_TYPE_CD_VALIDATION(P_BUS_ID_TYPE_CD => :P4120_BUS_ID_TYPE_CD);', OWN_EDIT,
     'BA_OWNERSHIPS.BUS_ID_TYPE_CD.WHEN-VALIDATE-ITEM'),
    ('BLUID_CD VALIDATION', 'BLUID_CD',
     'RETURN SPSS4120.BLUID_CD_VALIDATION(P_PORT_CD => :P4120_PORT_CD, P_BLUID_CD => :P4120_BLUID_CD);', OWN_EDIT,
     'BA_OWNERSHIPS.BLUID_CD.WHEN-VALIDATE-ITEM'),
    ('WHSE_CD2 VALIDATION', 'WHSE_CD2',
     'RETURN SPSS4120.WHSE_CD2_VALIDATION(P_PORT_CD => :P4120_PORT_CD, P_WHSE_CD2 => :P4120_WHSE_CD2);', OWN_EDIT,
     'BA_OWNERSHIPS.WHSE_CD2.WHEN-VALIDATE-ITEM'),
    hijri('OWN_TRNFR_REF_DT', OWN_EDIT, 'BA_OWNERSHIPS.OWN_TRNFR_REF_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    required('SRCE_SAUDI_PORT_CD', 'جمــرك الإحـــــــــــالة', EXT_ENTERED,
             'EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD (key column, D8)'),
    ('SRCE_SAUDI_PORT_CD VALIDATION', 'SRCE_SAUDI_PORT_CD',
     'RETURN SPSS4120.SRCE_SAUDI_PORT_CD_VALIDATION(P_SRCE_SAUDI_PORT_CD => :P4120_SRCE_SAUDI_PORT_CD);', EXT_ENTERED,
     'EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD.WHEN-VALIDATE-ITEM'),
    required('ORIGINAL_MFST_DT', 'تـاريخـه', EXT_ENTERED, 'EXT_TRNFR_SHPMTS.ORIGINAL_MFST_DT (Required = true)'),
    hijri('ORIGINAL_MFST_DT', EXT_ENTERED, 'EXT_TRNFR_SHPMTS.ORIGINAL_MFST_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
]
COMPUTATIONS_4120 = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]
SEARCH_DIALOG_JS = ("apex.navigation.dialog($v('P0_SEARCH_URL'), {title: 'بحث', height: '800', width: '1800', "
                    "maxWidth: '100%', modal: true}, 't-Dialog-page--standard', apex.jQuery(document));")
TAB_JS = "$('#EXT_TRNFR_SHPMTS_tab').toggle($v('P4120_GOODS_ORIGIN_CD') === '3');"
# codes of the side menu (PU ADJ_FUNS / EXEC_FUNS; TMPLT functions of SPSS4120 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['TRNFR2REVIEW', 'REJECT_REQ', 'ACCEPT_REQ', 'CRRCT_REQ', 'OPEN_IN_ITEMS', 'OPEN_OUT_ITEMS', 'CHANGE_OWNER',
             'PRINT_REQ', 'UPT_ITEMS_Q_WT']
CONFIRM_JS = ("if ($v('P4120_CONFIRM_TEXT')) { apex.message.confirm($v('P4120_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")
DISPATCH_JS = ("var t = $v('P4120_CALL_TARGET'), u = $v('P4120_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (t === '_blank') { window.open(u, '_blank'); } else if (u) "
               "{ apex.navigation.redirect(u); }")
I = lambda *names: [PI + n for n in names]
def hijri_da(item, s):
    return ('%s WHEN-VALIDATE-ITEM' % item, 'change', ('ITEM', PI + item), ('NOT_NULL', None), False,
            [chk('FORMS_APX.HIJRI_DATE_ERROR(:P4120_%s)' % item, I(item))], s)
DAS_4120 = [   # name, event, selection, client condition, fire on init, actions, source
    ('STRG_REQ_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4120_STRG_REQ_NBR'), ('NOT_NULL', None), False,
     [fos('SPSS4120.STRG_REQ_NBR_VALIDATE_ITEM(P_PORT_CD => :P4120_PORT_CD, P_STRG_REQ_NBR => :P4120_STRG_REQ_NBR, '
          'P_STRG_REQ_EXISTS => :P4120_STRG_REQ_EXISTS);', I('PORT_CD', 'STRG_REQ_NBR'), I('STRG_REQ_EXISTS')),
      dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P4120_STRG_REQ_EXISTS', 'Y')),
      dict(action='JS', code=SEARCH_DIALOG_JS, when=('EQUALS', 'P4120_STRG_REQ_EXISTS', 'M'))],
     'BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM (0 -> 18-225; 1 -> EXECUTE_QUERY; > 1 -> LIST_VALUES = search page 412001)'),
    hijri_da('STRG_REQ_DT', 'BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('GOODS_ORIGIN_CD POST-CHANGE', 'change', ('ITEM', 'P4120_GOODS_ORIGIN_CD'), None, True,
     [dict(action='JS', code=TAB_JS)],
     'BA_STRG_REQS.GOODS_ORIGIN_CD.POST-CHANGE / WHEN-NEW-RECORD-INSTANCE (SET_TAB_PAGE_PROPERTY CG$M_TAB_1_PAGE_2 '
     'VISIBLE for 3; also on page load)'),
    ('DIRECTION_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4120_DIRECTION_CD'), ('NOT_NULL', None), False,
     [chk('SPSS4120.DIRECTION_CD_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, P_GOODS_ORIGIN_CD => :P4120_GOODS_ORIGIN_CD, '
          'P_DIRECTION_CD => :P4120_DIRECTION_CD)', I('GOODS_ORIGIN_CD', 'DIRECTION_CD'))],
     'BA_OWNERSHIPS.DIRECTION_CD.WHEN-VALIDATE-ITEM (origin / purpose, transhipment BLs)'),
    hijri_da('OWN_DT', 'BA_OWNERSHIPS.OWN_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('NTLY_CTRY_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4120_NTLY_CTRY_CD'), None, False,
     [fos('SPSS4120.NTLY_CTRY_CD_VALIDATE_ITEM(P_NTLY_CTRY_CD => :P4120_NTLY_CTRY_CD, '
          'P_L_CTRY_CRTY_ARBC_NAME => :P4120_L_CTRY_CRTY_ARBC_NAME);', I('NTLY_CTRY_CD'), I('L_CTRY_CRTY_ARBC_NAME'))],
     'BA_OWNERSHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (18-204; country name; null -> CGSF$CLRLU_BA_OWNERSHIPS_BOW_C)'),
    ('NTLY_CTRY_CD LOCK', 'change', ('ITEM', 'P4120_NTLY_CTRY_CD'), None, True,
     [dict(action='LOCK', items='P4120_IMPR_NBR', when=('JAVASCRIPT_EXPRESSION', None, "$v('P4120_NTLY_CTRY_CD') !== '100'")),
      dict(action='UNLOCK', items='P4120_IMPR_NBR', when=('JAVASCRIPT_EXPRESSION', None, "$v('P4120_NTLY_CTRY_CD') === '100'"))],
     'BA_OWNERSHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (100 -> MAKE_FIELD_ENTRABLE IMPR_NBR TRUE / IMPR_NBR2 ENABLED, '
     'else FALSE; also on page load)'),
    ('IMPR_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4120_IMPR_NBR'), ('NOT_NULL', None), False,
     [fos('SPSS4120.IMPR_NBR_WHEN_VALIDATE_ITEM(P_PORT_CD => :P4120_PORT_CD, P_IMPR_NBR => :P4120_IMPR_NBR, '
          'P_OWNERSHIPS_OWNER_NAME => :P4120_OWNERSHIPS_OWNER_NAME, P_BUS_ID_TYPE_CD => :P4120_BUS_ID_TYPE_CD, '
          'P_ID_NBR => :P4120_ID_NBR, P_ID_SUB => :P4120_ID_SUB, P_OWNER_TEL => :P4120_OWNER_TEL, '
          'P_L_BIT_BUS_ID_TYPE_NAME => :P4120_L_BIT_BUS_ID_TYPE_NAME);', I('PORT_CD', 'IMPR_NBR'),
          I('OWNERSHIPS_OWNER_NAME', 'BUS_ID_TYPE_CD', 'ID_NBR', 'ID_SUB', 'OWNER_TEL', 'L_BIT_BUS_ID_TYPE_NAME'))],
     'BA_OWNERSHIPS.IMPR_NBR.WHEN-VALIDATE-ITEM (18-220; owner name, business id, telephone of the importer)'),
    ('IMPR_NBR LOCK', 'change', ('ITEM', 'P4120_IMPR_NBR'), None, True,
     [dict(action='LOCK', items='P4120_OWNERSHIPS_OWNER_NAME', when=('JAVASCRIPT_EXPRESSION', None, "$v('P4120_IMPR_NBR') !== ''")),
      dict(action='UNLOCK', items='P4120_OWNERSHIPS_OWNER_NAME',
           when=('JAVASCRIPT_EXPRESSION', None, "$v('P4120_IMPR_NBR') === ''"))],
     'BA_OWNERSHIPS.IMPR_NBR.WHEN-VALIDATE-ITEM (importer -> MAKE_FIELD_ENTRABLE OWNER_NAME FALSE, else TRUE + '
     'REQUIRED; also on page load)'),
    ('BUS_ID_TYPE_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4120_BUS_ID_TYPE_CD'), None, False,
     [fos('SPSS4120.BUS_ID_TYPE_CD_VALIDATE_ITEM(P_BUS_ID_TYPE_CD => :P4120_BUS_ID_TYPE_CD, '
          'P_L_BIT_BUS_ID_TYPE_NAME => :P4120_L_BIT_BUS_ID_TYPE_NAME);', I('BUS_ID_TYPE_CD'), I('L_BIT_BUS_ID_TYPE_NAME'))],
     'BA_OWNERSHIPS.BUS_ID_TYPE_CD.WHEN-VALIDATE-ITEM (type name; null -> CGSF$CLRLU_BA_OWNERSHIPS_BOW_B)'),
    ('BLUID_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4120_BLUID_CD'), None, False,
     [fos('SPSS4120.BLUID_CD_WHEN_VALIDATE_ITEM(P_PORT_CD => :P4120_PORT_CD, P_BLUID_CD => :P4120_BLUID_CD, '
          'P_BLDG_NAME => :P4120_BLDG_NAME);', I('PORT_CD', 'BLUID_CD'), I('BLDG_NAME'))],
     'BA_OWNERSHIPS.BLUID_CD.WHEN-VALIDATE-ITEM / KEY-LISTVAL (:GLOBAL.BLDG_NAME)'),
    ('WHSE_CD2 WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4120_WHSE_CD2'), None, False,
     [fos('SPSS4120.WHSE_CD2_WHEN_VALIDATE_ITEM(P_PORT_CD => :P4120_PORT_CD, P_WHSE_CD2 => :P4120_WHSE_CD2, '
          'P_WHSE_NAME => :P4120_WHSE_NAME);', I('PORT_CD', 'WHSE_CD2'), I('WHSE_NAME'))],
     'BA_OWNERSHIPS.WHSE_CD2.WHEN-VALIDATE-ITEM / KEY-LISTVAL (:GLOBAL.WHSE_NAME)'),
    hijri_da('OWN_TRNFR_REF_DT', 'BA_OWNERSHIPS.OWN_TRNFR_REF_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('SRCE_SAUDI_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P4120_SRCE_SAUDI_PORT_CD'), ('NOT_NULL', None), False,
     [fos('SPSS4120.SRCE_SAUDI_PORT_VALIDATE_ITEM(P_SRCE_SAUDI_PORT_CD => :P4120_SRCE_SAUDI_PORT_CD, '
          'P_SDP_PORT_NAME2 => :P4120_SDP_PORT_NAME2);', I('SRCE_SAUDI_PORT_CD'), I('SDP_PORT_NAME2'))],
     'EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD.WHEN-VALIDATE-ITEM (source port name; CGFK check)'),
    hijri_da('ORIGINAL_MFST_DT', 'EXT_TRNFR_SHPMTS.ORIGINAL_MFST_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P4120_FUNCTION_CODE := '%s';\nSPSS4120.CHECK_FUNCTION(FUNCTION_CODE => '%s', P_PAGE_PK => :P0_PAGE_PK, "
          "P_CONFIRM_TEXT => :P4120_CONFIRM_TEXT);" % (code, code), [], I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules, then the CONFIRM of PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS4120.CALL_FUNCTION(FUNCTION_CODE => :P4120_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, '
          'P_MODULE_ID => :P4120_MODULE_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD, APP_ID => :APP_ID, '
          'P_CALL_URL => :P4120_CALL_URL, P_CALL_TARGET => :P4120_CALL_TARGET);',
          I('FUNCTION_CODE', 'MODULE_ID'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit), CALL_FORM of a module, REP.Run_Product of a report'),
]


# ============================================================================= helpers (copied from gen_apex_spss2400.py)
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
        p += [('p_field_template', fid('LABEL_REQ' if it.get('req') or it.get('req_label') else 'LABEL_OPT')), ('p_item_template_options', q(ITEM_OPTS))]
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
    # a static tab page of a Tabs Container: template Blank with Attributes (the tab shows the title), as SPSS2110
    p += [('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
          ('p_plug_template', fid('BLANK') if parent else fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)),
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
    p += [('p_region_template_options', q(TABS_OPTIONS)), ('p_plug_template', fid('REGION_TABS')),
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



def form_region_child(key, name, sid, seq, table, edit_ops, comment, parent=None):
    """native Form region (as gen_apex_spss2400.form_region_shown) in an optional parent region (Tabs Container)"""
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
          ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)), ('p_query_type', q('TABLE')),
          ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
          ('p_is_editable', 'true' if edit_ops else 'false'), ('p_edit_operations', q(edit_ops)),
          ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
          ('p_plug_comment', src(comment))]
    return call('create_page_plug', p)


def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS4120/f345_spss4120.sql
-- Generated by: Claude Code (scripts/gen_apex_spss4120.py, step 04) from
--               analysis/SPSS4120/SPSS4120_apex_page_spec.md, %s, form SPSS4120 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: native Form region on BA_STRG_REQS
--               (key ROWID, i:u:d) + Tabs Container with the fetch-only native Form regions BA_OWNERSHIPS and
--               EXT_TRNFR_SHPMTS (key ROWID; saved by SPSS4120.*_SAVE_ROW), FOS + native dynamic actions, one-line
--               calls into package SPSS4120 (version 001) and FORMS_APX.
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR triggers, pages 4120 (main), 412001 (search = LOV_BA_STRG_REQS).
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


def other_message_names():
    """Text Message names of the other component exports of the application (one name per message, as SPSS2120)."""
    names = set()
    for d in sorted(os.listdir(os.path.join(ROOT, 'apex'))):
        f = os.path.join(ROOT, 'apex', d, 'f345_%s.sql' % d.lower())
        if d != FORM and os.path.isfile(f):
            names |= set(re.findall(r"create_message\(\s*p_id=>[^\n]*\n,p_name=>'([^']+)'", open(f, encoding='utf-8').read()))
    return names


MESSAGE_NAMES = []   # final Text Message names (spec section 11)

def shared_components():
    """shared LOVs and Text Messages of this export (as gen_apex_spss2400.py; a name used twice in this export or by
       another export gets the suffix _<ORA code>, FORMS_APX 005)"""
    out = []
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, cols, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: SPSS4120 ' + s + ' / spec 6')]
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
        if name in taken or name in MESSAGE_NAMES:
            name = '%s_%s' % (name, re.search(r'ORA-(\d{5})', s).group(1))   # FORMS_APX 005 looks up <constraint>_<code> first
        if name in taken or name in MESSAGE_NAMES:
            raise SystemExit('Text Message name %s used twice' % name)
        MESSAGE_NAMES.append(name)
        key = '%d:msg:%s' % (SHARED_BASE, name)
        nid(key, 3)
        out.append(block('application/shared_components/globalization/messages/' + name.lower(),
                         call('create_message', [('p_id', ref(key)), ('p_name', q(name)),
                                                 ('p_message_language', q('ar-sa')), ('p_message_text', q(text))],
                              'Source: SPSS4120.%s (constraint %s) / spec 11' % (s, name))))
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
        ('p_page_comment', src('SPSS4120.fmb (window CGSO$WINDOW_1, canvases CG$PAGE_1 / tab canvas CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS4120.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-building" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">منطقة الإيداع</div><div class="cg-hero-t">&P4120_HERO_TITLE.</div>'
            '<div class="cg-hero-d">طلبات التخزين وملكيتها والإحالة من جمرك آخر</div></div></div></div>')
    nid('4120:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('4120:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('BA_STRG_REQS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS4120.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_REQ, 'طلب التخزين', 'BA_STRG_REQS', 10, 'BA_STRG_REQS', 'i:u:d',
                        'SPSS4120.BA_STRG_REQS (master, single record, base table BA_STRG_REQS, insert / update / delete; '
                        'query only for REQ_STA_CD 4 / 6; key mode ROWID) / spec 3'))
    A(tabs_region(PG, R_TABS, 'ملكية الطلب والإحالة', 'CG_M_TAB_1', 20, None,
                  'SPSS4120 tab canvas CG$M_TAB_1 (pages CG$M_TAB_1_PAGE_1 BA_OWNERSHIPS, CG$M_TAB_1_PAGE_2 EXT_TRNFR_SHPMTS) / spec 3'))
    A(form_region_child(R_OWN, 'ملكية الطلب', 'BA_OWNERSHIPS', 10, 'BA_OWNERSHIPS', None,
                        'SPSS4120.BA_OWNERSHIPS (tab page CG$M_TAB_1_PAGE_1 «ملكية الطلب», single record, relation '
                        'CGFK$BOW_BASR_FK, newest OWN_SEQ first; fetch only - saved by SPSS4120.BA_OWNERSHIPS_SAVE_ROW; '
                        'key mode ROWID) / spec 3', R_TABS))
    A(form_region_child(R_EXT, 'احالة من جمرك آخر', 'EXT_TRNFR_SHPMTS', 20, 'EXT_TRNFR_SHPMTS', None,
                        'SPSS4120.EXT_TRNFR_SHPMTS (tab page CG$M_TAB_1_PAGE_2 «احالة من جمرك آخر», single record, relation '
                        'CGFK$TS_BASR_FK, shown for GOODS_ORIGIN_CD 3; fetch only - saved by '
                        'SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW; key mode ROWID) / spec 3', R_TABS))
    UNCERTAIN.add('three native Form regions on one page: BA_STRG_REQS i:u:d with its Process form (p_region_id), '
                  'BA_OWNERSHIPS / EXT_TRNFR_SHPMTS not editable (p_is_editable false) with NATIVE_FORM_INIT only, inside '
                  'a Tabs Container (p_parent_plug_id) - the save is a package call, as SPSS2410')
    UNCERTAIN.add("tab of a Tabs Container shown / hidden by JavaScript on the tab element '#<static id>_tab' (Universal "
                  "Theme region display selector of 21.2)")
    nid('4120:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('4120:branch:STAY')), ('p_branch_name', q('SPSS4120 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:4120:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the request after EXECUTE_QUERY / COMMIT (P0_PAGE_PK kept) / spec 12'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in REQUEST_ITEMS + OWNER_ITEMS + SHIPMENT_ITEMS:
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
    for n, (item, expr, s) in enumerate(COMPUTATIONS_4120, 1):
        A(computation(PG, n, PI + item, expr, s))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    for point, seq, name, code, cond, s, success, region in PROCESSES:
        key = '4120:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq, point, name, None, None, 'SPSS4120 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code == FORM_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS4120 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', region=region,
                      extra=[('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                             ('p_attribute_08', q('Y'))], success=success))
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS4120 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS_4120, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('CALL_FUNCTION: APEX_PAGE.GET_URL of a module page; the report link opens in a new tab (as SPSS2400)')
    return block('application/pages/page_04120', '\n'.join(P_))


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
        ('p_page_comment', src('SPSS4120 STRG_REQ_NBR.KEY-LISTVAL / REQ_NBR_LOV_BUT / PU SHOW_STG_REQ_LOV -> LOV form '
                               'LOV_BA_STRG_REQS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة طلبات التخزين فى منطقة الايداع')),
        ('p_region_name', q('BA_STRG_REQS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_BA_STRG_REQS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='BA_STRG_REQS_SEARCH', title='طلبات التخزين', seq=20, uid='412001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P412001_SEARCH'] + ['P412001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_BA_STRG_REQS.BA_STRG_REQS (requests of NVL(P_PORT_CD, PORT_CD), optional request number); one '
                 'search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:4120:&SESSION.::&DEBUG.:4120:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P412001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_BA_STRG_REQS query criteria (QBE of STRG_REQ_NBR, STRG_REQ_DT, OWNER_NAME ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P412001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_BA_STRG_REQS :PARAMETER.%s (Add_Parameter of SPSS4120 '
                                                    'STRG_REQ_NBR.KEY-LISTVAL; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS4120 STRG_REQ_NBR.KEY-LISTVAL / SHOW_STG_REQ_LOV (Add_Parameter of the request; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_BA_STRG_REQS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS4120 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_BA_STRG_REQS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P412001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_BA_STRG_REQS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P412001_SEARCH'))], refresh],
             'LOV_BA_STRG_REQS new search criteria / spec 3')]:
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
    text = static_ids.fix(ig_popup_lov.fix(text))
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
    problems = (tabs_container.check(text) + ig_popup_lov.check(text) + static_ids.check(text) + ig_column_action.check(text) + never_process.check(text) + ig_sort.check(text) + readonly_text.check(text) + items_to_submit.check(text) + client_condition.check(text)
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
    if re.search(r'\bpkg_\w+\.|IMPR\d{4}\.|SPSS(?!4120)\d{4}\.', code, re.I): problems.append('page calls pkg_ / another form package')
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
    for m in re.finditer(r'SPSS4120\.([A-Z_0-9]+)(\(([^()]*(?:\([^()]*\)[^()]*)*)\))?', code):
        name, args = m.group(1), m.group(3) or ''
        if name not in members:
            problems.append('SPSS4120.%s not in spss4120_spec.sql' % name)
            continue
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if given - members[name]:
            problems.append('call SPSS4120.%s: unknown parameters %s' % (name, sorted(given - members[name])))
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS4120', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS4120', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
