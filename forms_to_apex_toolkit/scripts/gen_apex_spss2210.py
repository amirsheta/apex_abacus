# -*- coding: utf-8 -*-
"""
gen_apex_spss2210.py - step 04: APEX 21.2 component export of SPSS2210 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).
Phase 1 (2026-12-01): the voyage / transfer letter SHPMTS_TRNFR_LETRS and the four tab pages of CG$M_TAB_1
(transfer manifests, transferred BL items, container attach / detach, transport methods). Phase 2 (2026-12-01): the
side-menu functions (PU ADJ_FUNS / EXEC_FUNS: status changes, lists, reports, module calls) on the f345 functions drawer
of page 2210 (SPSS2120 phase-2 pattern: CHECK_FUNCTION -> confirm -> CALL_FUNCTION dispatch, EXEC_FUNS on submit), the
list dialogs 9011 LOV_TRNFR_BLS, 9012 LOV_TRNFR_CNTNRS, 9013 LOV_TRNFR_VEHICLS and the multi-select container attach of
DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL (LOV form LOV_CNTNRS_MULTI_SEL, missing source -> Checkbox Group).
Layout (SPSS2120 pattern, user decision 2026-11-30 for single-record detail blocks): page 2210 = editable header Form
region + Tabs Container with read-only grids; a grid link / an add button opens a modal Form dialog per block
(221002 SHPMTS_TRNFR_MFSTS, 221003 SHPMTS_TRNFR_ITEMS, 221004 TRNFR_MTHDS) that saves one record. The container tab
keeps the control block DUMMY (container mark + attach) and the grid SHPMTS_TRNFR_ITEMS_CNTNR (detach of the row).
Helpers copied verbatim from scripts/gen_apex_spss2120.py (q, lit, nid, ref, call, page_item, da, process, list_grid,
static_region, hero_region, form_region, button, computation, validation, page_items, modal_page).

Design: analysis/SPSS2210/SPSS2210_apex_page_spec.md. The design data is in this file (APP_ITEMS, LOVS, MESSAGES,
HEADER_ITEMS, GRIDS, DIALOGS ...): change it here and re-run.

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOV names, items)
  apex/*/f345_*.sql                   every component export (id clashes)
  plsql/SPSS2210/spss2210_spec.sql    members of package SPSS2210 (checks)
Writes
  apex/SPSS2210/f345_spss2210.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS2210/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss2210.py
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
import ig_popup_lov     # grid Popup LOV Additional Outputs: column Static IDs, settable targets (CLAUDE.md 3i)
import static_ids       # no $ in a Static ID (jQuery id selectors; user report 2026-12-03, SPSS2110)

REF = os.path.join(ROOT, 'apex', 'Reference', 'f345.sql')
PKG = os.path.join(ROOT, 'plsql', 'SPSS2210', 'spss2210_spec.sql')
OUT = os.path.join(ROOT, 'apex', 'SPSS2210', 'f345_spss2210.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + 'SPSS2210' + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
DATE, STAMP = '2026-12-01', '20261201000000'
FORM = 'SPSS2210'
PG, PG_SEARCH = 2210, 221001
PG_MFSTS, PG_ITEMS, PG_MTHDS = 221002, 221003, 221004
PI = 'P2210_'
SHARED_BASE = 82210                # SPSS forms: 8 + form number
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
TITLE = 'رحلات نقل البضائع بين الجمارك البحرية والميناء الجاف'

F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322', BLANK='11621859120066869682')
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
# Tabs Container template options, as SPSS2110 (review 2026-12-03, user report "tabs not work")
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI
SAVED = 'تم الحفظ بنجاح'
DELETE_CONFIRM = 'هل أنت متأكد من عملية الحذف'     # FORM.KEY-DELREC STR.DispAlert(..., 'WARNING')

# ============================================================================= design data (spec sections 4-11)
APP_ITEMS = [
    ('P_VYG_OPRTN', ':PARAMETER.P_VYG_OPRTN (1 = prepare the voyage in the source port: SRCE_PORT_CD := the user\'s port; '
                    '2 = maintain it in the destination port, the Forms default: DEST_PORT_CD := the user\'s port; set by '
                    'the navigation link)'),
]
USERS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'
PK = 'P_PAGE_PK => :P0_PAGE_PK'

LOVS = [   # name, LOV_APX call, list columns (None = Select List / Display Only), source
    ('LOV_TRNFR_VYG_STATUS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='TRNFR_VYG_STATUS'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS SHPMTS_TRNFR_LETRS.VYG_STA_CD (CG_REF_CODES TRNFR_VYG_STATUS)'),
    ('LOV_TRNSPORT_METHOD', lov_apx.call('REFERENCE_CODES', P_DOMAIN='TRNSPORT_METHOD'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS TRNFR_MTHDS.TRPRT_TYPE_CD (CG_REF_CODES TRNSPORT_METHOD)'),
    ('LOV_VSSL_MFSTS', lov_apx.call('VESSEL_MANIFESTS', P_PORT_ITEM='P221002_SRCE_PORT_CD',
                                    P_MFST_TYPE_ITEM='P221002_VSSL_MFST_TYPE'),
     [('D', 'المانفيست', 'VARCHAR2'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('SHIP_CD', 'رمز الباخرة', 'NUMBER'), ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2')],
     'SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR KEY-LISTVAL (CGFK$SHPMTS_TRNFR_MFSTS_VSSL_M) / PU CALL_VSSL_MFSTS_LOV -> LOV form '
     'LOV_VSSL_MFSTS (port of the voyage, type 1); R = ROWID'),
    ('LOV_VSSL_BLS', lov_apx.call('LOV_VSSL_BLS', P_PORT_ITEM='P221003_SRCE_PORT_CD', P_MFST_NBR_ITEM='P221003_VSSL_MFST_NBR',
                                  P_MFST_DT_ITEM='P221003_VSSL_MFST_DT', P_DLVRY_PORT_ITEM='P221003_LETRS_DEST_PORT_CD'),
     [('D', 'مسلسل البوليصة', 'NUMBER'), ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2'), ('OWNER_NAME', 'مالك البوليصة', 'VARCHAR2'),
      ('BL_CNTNRS_QTY', 'عدد الحاويات', 'NUMBER'), ('BL_TOT_ITEMS', 'عدد الأصناف', 'NUMBER'),
      ('AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2')],
     'SHPMTS_TRNFR_ITEMS.BL_SEQ_LOV_BUT -> PU CALL_MFST_BLS_LOV -> LOV form LOV_VSSL_BLS (P_DLVRY_PORT_CD = the voyage '
     'destination; open BLs, status < 2)'),
]
LOVS.append(('LOV_CNTNRS_MULTI_SEL', lov_apx.call('LOV_CNTNRS_MULTI_SEL', P_PORT_ITEM='P2210_SRCE_PORT_CD',
                                                 P_VYG_MFST_NBR_ITEM='P2210_VYG_MFST_NBR', P_VYG_MFST_DT_ITEM='P2210_VYG_MFST_DT',
                                                 P_DLVRY_PORT_ITEM='P2210_DEST_PORT_CD'), None,
              'DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL -> LOV form LOV_CNTNRS_MULTI_SEL (TODO: MISSING SOURCE; Checkbox Group of the '
              'containers with open BLs of the vessel manifest for the voyage destination)'))
REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_SHPMT_TYPE', 'LOV_EDI_STAUS_CODES']
MESSAGES = [   # ON-ERROR texts of the constraints (MSGGETTEXT = CIC_AMSG mess_list) - f345 apex_error_handler
    ('TV_SDP_GO_TO_FK', 'رمز جمرك الوصول غير صحيح', 'SHPMTS_TRNFR_LETRS.ON-ERROR (ORA-02291)'),
    ('TV_SDP_FK', 'رمز جمرك الاصدار غير صحيح', 'SHPMTS_TRNFR_LETRS.ON-ERROR (ORA-02291)'),
    ('TVM_VM_FK', 'مانفيست الباخرة غير موجود', 'SHPMTS_TRNFR_MFSTS.ON-ERROR (ORA-02291)'),
    ('TVM_STL_FK', 'لا يوجد رحلة نقل بهذا الرقم', 'SHPMTS_TRNFR_MFSTS.ON-ERROR (ORA-02291)'),
    ('TVM_SDP_FK', 'جمرك غير صحيح', 'SHPMTS_TRNFR_MFSTS.ON-ERROR (ORA-02291)'),
    ('SDO_TM_FK', cic_amsg.msg_get_text(5, 'Cannot delete <p1> while dependent <p2> exists', 'مانفيست رحلة نقل بضائع', 'اذن التسليم'),
     'SHPMTS_TRNFR_MFSTS.ON-ERROR (ORA-02292, MSGGETTEXT 5)'),
    ('DSD_TM_FK', cic_amsg.msg_get_text(5, 'Cannot delete <p1> while dependent <p2> exists', 'مانفيست رحلة نقل بضائع', 'اذن التسليم'),
     'SHPMTS_TRNFR_MFSTS.ON-ERROR (ORA-02292, MSGGETTEXT 5)'),
    ('STI_TVM_FK_02292', cic_amsg.msg_get_text(5, 'Cannot delete <p1> while dependent <p2> exists', 'مانفيست رحلة',
                                               'أصناف بمانفيست رحلة نقل'),
     'SHPMTS_TRNFR_MFSTS.ON-ERROR (ORA-02292, MSGGETTEXT 5; STI_TVM_FK also has an ORA-02291 text - FORMS_APX 005)'),
    ('STI_VBI_FK', 'لا يوجد صنف بوليصة بهذا التسلسل..راجع البيانات', 'SHPMTS_TRNFR_ITEMS.ON-ERROR (ORA-02291)'),
    ('STI_TVM_FK', 'لا يوجد مانفيست رحلة نقل بهذا الرقم', 'SHPMTS_TRNFR_ITEMS.ON-ERROR (ORA-02291)'),
    ('STI_STL_FK', 'لا يوجد رحلة نقل بهذا الرقم', 'SHPMTS_TRNFR_ITEMS.ON-ERROR (ORA-02291)'),
    ('TM_STL_FK', cic_amsg.msg_get_text(13, 'This <p1> does not exist', 'رمز المنفذ,Vyg Nbr,تاريخ الرحلة'),
     'TRNFR_MTHDS.ON-ERROR (ORA-02291, MSGGETTEXT 13)'),
]
DECIMAL_ITEMS = ('BL_TOT_KG_WGT', 'VBI_ACTL_WGT', 'VBI_ACTL_QTY')

# ----------------------------------------------------------------------------- page 2210 (header + tabs)
R_FORM, R_ACTIONS, R_MTABS = '2210:plug:SHPMTS_TRNFR_LETRS', '2210:plug:DETAILS_ACTIONS', '2210:plug:CG$M_TAB_1'
R_TAB_CNTNR, R_DUMMY = '2210:plug:CG$M_TAB_1_PAGE_3', '2210:plug:DUMMY'
RECORD = ':P0_PAGE_PK IS NOT NULL'
HIJRI_MASK = '&P2210_HIJRI_DATE_FORMAT.'
HDR_RO = "(:P0_PAGE_PK IS NOT NULL AND :P2210_HEADER_UPDATE = 'N')"
SRCE_RO = ':P0_PAGE_PK IS NOT NULL OR NVL(:P_VYG_OPRTN, 2) = 1'
DEST_RO = HDR_RO + ' OR NVL(:P_VYG_OPRTN, 2) <> 1'
HEADER_ITEMS = [   # region, name, column, type, label, data type, newline, span, extra
    (R_FORM, 'SRCE_PORT_CD', 'SRCE_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك الاصدار', 'NUMBER', True, 2,
     dict(req=True, lov='LOV_SD_PORTS', maxlen=4, read_only=SRCE_RO,
          src='SHPMTS_TRNFR_LETRS.SRCE_PORT_CD (CGSO$NUMBER Required, Update Allowed = false; LOV CGFK$SHPMTS_TRNFR_LETRS_SRCE_P '
              '/ DISP_SD_PORTS_LOV; P_VYG_OPRTN = 1: := P_CURR_PORT_CD, not entrable)')),
    (R_FORM, 'VYG_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الميناء', None, False, 3,
     dict(src='SHPMTS_TRNFR_LETRS.VYG_PORT_NAME (non-database CGSO$CHAR_ARB_DO; POST-QUERY / FILL_PORT_FLDS)')),
    (R_FORM, 'VYG_NBR', 'VYG_NBR', 'NATIVE_NUMBER_FIELD', 'رقم الرحلة', 'NUMBER', False, 2,
     dict(maxlen=11, read_only=RECORD,
          src='SHPMTS_TRNFR_LETRS.VYG_NBR (CGSO$NUMBER, Update Allowed = false; typed number queries the voyage - '
              'WHEN-VALIDATE-ITEM; a new voyage gets MAX + 1 in PRE-INSERT)')),
    (R_FORM, 'VYG_DT', 'VYG_DT', 'NATIVE_TEXT_FIELD', 'تاريخ الرحلة', 'DATE', False, 2,
     dict(req=True, hijri=True, mask=HIJRI_MASK, maxlen=10, read_only=RECORD,
          src='SHPMTS_TRNFR_LETRS.VYG_DT (CGSO$HDATE_ARB Required, Hijri, Update Allowed = false)')),
    (R_FORM, 'DEST_PORT_CD', 'DEST_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك وصول', 'NUMBER', True, 2,
     dict(req=True, lov='LOV_SD_PORTS', maxlen=4, read_only=DEST_RO,
          src='SHPMTS_TRNFR_LETRS.DEST_PORT_CD (CGSO$NUMBER Required; LOV CGFK$SHPMTS_TRNFR_LETRS_DEST_P; P_VYG_OPRTN <> 1: '
              ':= P_CURR_PORT_CD, not entrable)')),
    (R_FORM, 'DEST_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الميناء', None, False, 3,
     dict(src='SHPMTS_TRNFR_LETRS.DEST_PORT_NAME (non-database; POST-QUERY DISP_DEST_PORT_NM / FILL_PORT_FLDS)')),
    (R_FORM, 'TRNF_LETR_NBR', 'TRNF_LETR_NBR', 'NATIVE_NUMBER_FIELD', 'رقم خطاب', 'NUMBER', True, 2,
     dict(req=True, maxlen=7, read_only=HDR_RO, src='SHPMTS_TRNFR_LETRS.TRNF_LETR_NBR (CGSO$CHAR_ARB Number Required)')),
    (R_FORM, 'LETR_SUB_NBR', 'LETR_SUB_NBR', 'NATIVE_NUMBER_FIELD', '/', 'NUMBER', False, 1,
     dict(maxlen=4, read_only=HDR_RO, src='SHPMTS_TRNFR_LETRS.LETR_SUB_NBR (CGSO$NUMBER, تقسيم رقم الخطاب)')),
    (R_FORM, 'TRNF_LETR_DT', 'TRNF_LETR_DT', 'NATIVE_TEXT_FIELD', 'تاريخ خطاب', 'DATE', False, 2,
     dict(req=True, hijri=True, mask=HIJRI_MASK, maxlen=10, read_only=HDR_RO,
          src='SHPMTS_TRNFR_LETRS.TRNF_LETR_DT (CGSO$HDATE_ARB Required, Hijri)')),
    (R_FORM, 'VYG_ARVL_DT', 'VYG_ARVL_DT', 'NATIVE_TEXT_FIELD', 'تاريخ الوصول', 'DATE', False, 2,
     dict(req=True, hijri=True, mask=HIJRI_MASK, maxlen=10, read_only=HDR_RO,
          src='SHPMTS_TRNFR_LETRS.VYG_ARVL_DT (CGSO$HDATE_ARB Required, Hijri; date rules commented out in Forms)')),
    (R_FORM, 'VYG_UNLD_DT', 'VYG_UNLD_DT', 'NATIVE_TEXT_FIELD', 'انتهاء التفريغ', 'DATE', False, 2,
     dict(req=True, hijri=True, mask=HIJRI_MASK, maxlen=10, read_only=HDR_RO,
          src='SHPMTS_TRNFR_LETRS.VYG_UNLD_DT (CGSO$HDATE_ARB Required, Hijri; not before the arrival - 18-49)')),
    (R_FORM, 'TOT_VYG_MFSTS', None, 'NATIVE_DISPLAY_ONLY', 'عدد مانفيستات', None, True, 2,
     dict(default='0', src='SHPMTS_TRNFR_LETRS.TOT_VYG_MFSTS (non-database CGSO$NUM_CD_DO; DSP_TOTALS)')),
    (R_FORM, 'TOT_BLS', None, 'NATIVE_DISPLAY_ONLY', 'عدد البوالص', None, False, 2,
     dict(default='0', src='SHPMTS_TRNFR_LETRS.TOT_BLS (non-database; DSP_TOTALS)')),
    (R_FORM, 'TOT_CNTNRS', None, 'NATIVE_DISPLAY_ONLY', 'عدد الحاويات', None, False, 2,
     dict(default='0', src='SHPMTS_TRNFR_LETRS.TOT_CNTNRS (non-database; DSP_TOTALS)')),
    (R_FORM, 'TOT_CHASIH', None, 'NATIVE_DISPLAY_ONLY', 'عدد المركبات', None, False, 2,
     dict(default='0', src='SHPMTS_TRNFR_LETRS.TOT_CHASIH (non-database; DSP_TOTALS)')),
    (R_FORM, 'VYG_STA_CD', 'VYG_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة الرحلة', 'NUMBER', False, 4,
     dict(lov='LOV_TRNFR_VYG_STATUS', send=True, default='1',
          src='SHPMTS_TRNFR_LETRS.VYG_STA_CD (List Item CGSO$CHAR_ARB_DO Required, CG_REF_CODES TRNFR_VYG_STATUS, default 1; '
              'changed by the functions of phase 2)')),
    (R_FORM, 'VYG_RMRKS', 'VYG_RMRKS', 'NATIVE_TEXT_FIELD', 'ملاحظات', 'VARCHAR2', True, 12,
     dict(maxlen=200, read_only=HDR_RO, src='SHPMTS_TRNFR_LETRS.VYG_RMRKS (CGSO$CHAR, ملاحظات الرحلة)')),
]
HEADER_HIDDEN = [   # name, column, data type, value protected, default, source
    ('ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'SHPMTS_TRNFR_LETRS ROWID (Form region primary key, = P0_PAGE_PK)'),
    ('EDI_ACCOUNT_ID', 'EDI_ACCOUNT_ID', 'VARCHAR2', 'Y', None, 'SHPMTS_TRNFR_LETRS.EDI_ACCOUNT_ID (not displayed; EDI voyage)'),
    ('EDI_DOC_REF_NBR', 'EDI_DOC_REF_NBR', 'VARCHAR2', 'Y', None, 'SHPMTS_TRNFR_LETRS.EDI_DOC_REF_NBR (not displayed)'),
    ('VYG_EXISTS', None, None, 'N', 'N',
     'VYG_NBR.WHEN-VALIDATE-ITEM: Y = one voyage with the typed number, M = several (search page 221001); default N '
     '(user rule 2026-11-26: tested by the actions of DA VYG_NBR WHEN-VALIDATE-ITEM)'),
    ('VYG_DT_WARNING', None, None, 'N', None, 'VYG_DT.WHEN-VALIDATE-ITEM STR.DISPARBMSG(18,247) without RAISE (warning)'),
    ('HEADER_UPDATE', None, None, 'Y', 'Y', 'PU CHK_USR_STAT: update of SHPMTS_TRNFR_LETRS (Y / N) - Read Only conditions'),
    ('DETAILS_CHANGE', None, None, 'Y', 'N',
     'PU CHK_USR_STAT: update / delete of the detail blocks, container detach (Y / N) - detach button'),
    ('VYG_MFST_NBR', None, None, 'N', None,
     ':SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR of the current transfer manifest = row selected in the manifests grid'),
    ('VYG_MFST_DT', None, None, 'N', None, ':SHPMTS_TRNFR_MFSTS.VYG_MFST_DT of the current manifest (Hijri text)'),
    ('CNTNR_ROW_ID', None, None, 'N', None, 'current record of SHPMTS_TRNFR_ITEMS_CNTNR (KEY-DELREC) = row selected in its grid'),
    ('CALL_URL', None, None, 'N', None, 'URL of the dialog of an add button (FOS SPSS2210.OPEN_DIALOG; set by Ajax)'),
    ('CONFIRM_TEXT', None, None, 'N', None, 'SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC STR.DISPALERT CONFIRM text'),
    ('MESSAGE', None, None, 'N', None, 'INFORMATION text of the container attach / detach (success message)'),
    ('ADJ_FUNS', None, None, 'Y', None,
     'f345 Page Functions filter (PU ADJ_FUNS, voyage part: SPSS2210.ADJ_FUNS; block part checked by CHECK_FUNCTION)'),
    ('FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    ('FUNCTION_MESSAGE', None, None, 'N', None, 'INFORMATION text of the function (success message of EXECUTE-FUNCTION)'),
    ('CALL_TARGET', None, None, 'N', None, 'how to open P2210_CALL_URL (SUBMIT / REDIRECT / _blank)'),
    ('ITEM_ROW_ID', None, None, 'N', None, 'current record of SHPMTS_TRNFR_ITEMS = row selected in the items grid (functions)'),
    ('CURRENT_BLOCK', None, None, 'N', 'SHPMTS_TRNFR_LETRS',
     ':GLOBAL.CURSOR_BLOCK (WHEN-NEW-BLOCK-INSTANCE of the blocks) = the grid clicked last (ADJ_FUNS block part)'),
    ('MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID'),
    ('HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    ('HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]
DUMMY_ITEMS = [
    (R_DUMMY, 'SELECTED_CNTNRS', None, 'NATIVE_CHECKBOX', 'الحاويات المعدة للنقل على مانفيست الباخرة', None, True, 12,
     dict(lov='LOV_CNTNRS_MULTI_SEL', lov_null='NO',
          src='DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL / LOV_BUT -> LOV form LOV_CNTNRS_MULTI_SEL (:GLOBAL.SELECTED_CNTNRS; '
              'button ATTACH_SELECTED -> ATTACH_BLS_AND_CNTNRS)')),
    (R_DUMMY, 'VAR_CNTNR_MRK', None, 'NATIVE_TEXT_FIELD', 'علامة الحاوية', None, True, 4,
     dict(maxlen=25, src='DUMMY.VAR_CNTNR_MRK (CGSO$CHAR_CNTNR_MRK; WHEN-VALIDATE-ITEM format, KEY-NEXT-ITEM attaches the '
                         'BLs of the container - button ATTACH_CNTNR)')),
]
MASTER = ("x.srce_port_cd = :P2210_SRCE_PORT_CD AND x.vyg_nbr = :P2210_VYG_NBR\n"
          "   AND x.vyg_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2210_VYG_DT)")
MANIFEST = ("x.srce_port_cd = :P2210_SRCE_PORT_CD AND x.vyg_mfst_nbr = :P2210_VYG_MFST_NBR\n"
            "   AND x.vyg_mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2210_VYG_MFST_DT)")
KEYS_SUBMIT = 'P2210_SRCE_PORT_CD,P2210_VYG_NBR,P2210_VYG_DT'
MFST_SUBMIT = 'P2210_SRCE_PORT_CD,P2210_VYG_MFST_NBR,P2210_VYG_MFST_DT'
def link(page):
    return 'f?p=&APP_ID.:%d:&SESSION.::&DEBUG.:%d:P%d_ROW_ID:&ROW_ID.' % (page, page, page)
ITEMS_FROM = '\n'.join([
    '  FROM shpmts_trnfr_items x, vssl_bl_items vbi, vssl_bls vb, vssl_cntnrs vc, cntnr_types ct, shpg_agnts shag,',
    '       cg_ref_codes edi',
    ' WHERE ' + MANIFEST,
    '   AND vbi.port_cd (+) = x.srce_port_cd AND vbi.mfst_type (+) = x.mfst_type AND vbi.mfst_nbr (+) = x.vssl_mfst_nbr',
    '   AND vbi.mfst_dt (+) = x.vssl_mfst_dt AND vbi.bl_seq (+) = x.bl_seq AND vbi.item_seq (+) = x.bl_item_seq',
    '   AND vb.port_cd (+) = x.srce_port_cd AND vb.mfst_type (+) = x.mfst_type AND vb.mfst_nbr (+) = x.vssl_mfst_nbr',
    '   AND vb.mfst_dt (+) = x.vssl_mfst_dt AND vb.bl_seq (+) = x.bl_seq',
    '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq',
    '   AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd AND shag.shpg_agnt_nbr (+) = vc.shpg_agnt_nbr',
    "   AND edi.rv_domain (+) = 'EDI_STAUS_CODES' AND edi.rv_low_value (+) = TO_CHAR(vbi.edi_sta_cd)"])
GRIDS = [
    dict(key='2210:plug:SHPMTS_TRNFR_MFSTS', block='SHPMTS_TRNFR_MFSTS', title='المانفيست', seq=10, page=PG_MFSTS,
         uid='221000000110', items=KEYS_SUBMIT,
         src='SPSS2210.SHPMTS_TRNFR_MFSTS (tab page CG$M_TAB_1_PAGE_1; single-record block - list + dialog 221002; join '
             'SRCE_PORT_CD / VYG_NBR / VYG_DT of the voyage; ORDER BY VYG_MFST_NBR; POST-QUERY CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV)',
         sql='\n'.join([
             '-- block SHPMTS_TRNFR_MFSTS of the voyage (Designer join condition), ORDER BY VYG_MFST_NBR; POST-QUERY data.',
             "SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,   -- URL-safe for the dialog link",
             '       x.vyg_mfst_nbr, FORMS_APX.HIJRI_TEXT(x.vyg_mfst_dt) AS vyg_mfst_dt, x.vssl_mfst_nbr,',
             '       FORMS_APX.HIJRI_TEXT(x.vssl_mfst_dt) AS vssl_mfst_dt, vm.ship_cd AS vm_ship_cd, shp.vssl_arbc_name,',
             '       vm.shpg_agnt_nbr AS vm_shpg_agnt_nbr, shag.agnt_arbc_name, vm.vyg_nbr AS vm_vyg_nbr',
             '  FROM shpmts_trnfr_mfsts x, vssl_mfsts vm, ships shp, shpg_agnts shag',
             ' WHERE ' + MASTER,
             '   AND vm.port_cd (+) = x.srce_port_cd AND vm.mfst_type (+) = NVL(x.vssl_mfst_type, 1)',
             '   AND vm.mfst_nbr (+) = x.vssl_mfst_nbr AND vm.mfst_dt (+) = x.vssl_mfst_dt',
             '   AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd',
             '   AND shag.shpg_agnt_nbr (+) = vm.shpg_agnt_nbr',
             ' ORDER BY x.vyg_mfst_nbr']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_MFST_NBR', 'مانفيست النقل', 'NUMBER', 'link'),
               ('VYG_MFST_DT', 'تاريخه', 'VARCHAR2', 'text'), ('VSSL_MFST_NBR', 'مانفيست الباخرة', 'NUMBER', 'text'),
               ('VSSL_MFST_DT', 'تاريخه', 'VARCHAR2', 'text'), ('VM_SHIP_CD', 'الباخرة', 'NUMBER', 'text'),
               ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2', 'text'), ('VM_SHPG_AGNT_NBR', 'الوكيل الملاحي', 'NUMBER', 'text'),
               ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2', 'text'), ('VM_VYG_NBR', 'رحلة الباخرة', 'VARCHAR2', 'text')]),
    dict(key='2210:plug:SHPMTS_TRNFR_ITEMS', block='SHPMTS_TRNFR_ITEMS', title='البوالص', seq=20, page=PG_ITEMS,
         uid='221000000210', items=MFST_SUBMIT, empty='اختر مانفيست النقل من قائمة المانفيست',
         src='SPSS2210.SHPMTS_TRNFR_ITEMS (tab page CG$M_TAB_1_PAGE_2; items of the current transfer manifest - join '
             'SRCE_PORT_CD / VYG_MFST_NBR / VYG_MFST_DT; ORDER BY PRCSD_ITEM_SEQ, BL_SEQ; POST-QUERY CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST)',
         sql='\n'.join([
             '-- block SHPMTS_TRNFR_ITEMS of the transfer manifest selected in the manifests grid (P2210_VYG_MFST_NBR / _DT).',
             "SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,",
             '       x.prcsd_item_seq, x.bl_seq, vb.bl_nbr, x.bl_item_seq, vbi.item_gds_desc, vc.cntnr_mrk, vbi.item_mark,',
             '       x.trnfr_qty, x.trnfr_wt, x.trnsprt_car_mrk, edi.rv_meaning AS vbi_edi_sta_name',
             ITEMS_FROM,
             ' ORDER BY x.prcsd_item_seq, x.bl_seq']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('PRCSD_ITEM_SEQ', 'صنف مانفست نقل', 'NUMBER', 'link'),
               ('BL_SEQ', 'مسلسل بوليصة', 'NUMBER', 'text'), ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2', 'text'),
               ('BL_ITEM_SEQ', 'صنف البوليصة', 'NUMBER', 'text'), ('ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2', 'text'),
               ('CNTNR_MRK', 'علامة الحاوية', 'VARCHAR2', 'text'), ('ITEM_MARK', 'علامة الصنف', 'VARCHAR2', 'text'),
               ('TRNFR_QTY', 'الكمية المنقولة', 'NUMBER', 'text'), ('TRNFR_WT', 'الوزن المنقول', 'NUMBER', 'text'),
               ('TRNSPRT_CAR_MRK', 'رقم وسيلة النقل', 'VARCHAR2', 'text'), ('VBI_EDI_STA_NAME', 'تبادل البيانات', 'VARCHAR2', 'text')]),
    dict(key='2210:plug:SHPMTS_TRNFR_ITEMS_CNTNR', block='SHPMTS_TRNFR_ITEMS_CNTNR', title='حاويات المانفيست', seq=20, page=None,
         uid='221000000310', items=MFST_SUBMIT, parent=R_TAB_CNTNR, empty='اختر مانفيست النقل من قائمة المانفيست',
         src='SPSS2210.SHPMTS_TRNFR_ITEMS_CNTNR (tab page CG$M_TAB_1_PAGE_3, 5 rows, query only + KEY-DELREC detach; table '
             'SHPMTS_TRNFR_ITEMS of the current transfer manifest; POST-QUERY CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN)',
         sql='\n'.join([
             '-- block SHPMTS_TRNFR_ITEMS_CNTNR (no ORDER BY in Forms): the containers / vehicles of the transfer manifest.',
             "SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,",
             '       vbi.cntnr_seq AS l_vbi_cntnr_seq, vc.cntnr_mrk AS l_vcnts_cntnr_mrk, ct.cntnr_type AS l_cntt_cntnr_type,',
             '       vb.bl_nbr AS l_vb_bl_nbr, shag.agnt_arbc_name AS l_shag_agnt_arbc_name, vbi.item_mark AS l_vbi_item_mark',
             ITEMS_FROM]),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('L_VBI_CNTNR_SEQ', 'م.', 'NUMBER', 'text'),
               ('L_VCNTS_CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2', 'text'), ('L_CNTT_CNTNR_TYPE', 'نوعها', 'VARCHAR2', 'text'),
               ('L_VB_BL_NBR', 'الرقم الأصلي للبوليصة', 'VARCHAR2', 'text'),
               ('L_SHAG_AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2', 'text'), ('L_VBI_ITEM_MARK', 'الشاسيه', 'VARCHAR2', 'text')]),
    dict(key='2210:plug:TRNFR_MTHDS', block='TRNFR_MTHDS', title='وسيلة النقل', seq=40, page=PG_MTHDS,
         uid='221000000410', items=KEYS_SUBMIT,
         src='SPSS2210.TRNFR_MTHDS (tab page CG$M_TAB_1_PAGE_4; single-record block - list + dialog 221004; join SRCE_PORT_CD '
             '/ VYG_NBR / VYG_DT of the voyage)',
         sql='\n'.join([
             '-- block TRNFR_MTHDS of the voyage (Designer join condition; no ORDER BY in Forms).',
             "SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,",
             '       x.mthd_seq, trt.rv_meaning AS trprt_type_name, x.mthd_mrk_nbr, x.letr_nbr,',
             '       FORMS_APX.HIJRI_TEXT(x.letr_date) AS letr_date, x.driver_name, x.guard_name, x.remarks',
             '  FROM trnfr_mthds x, cg_ref_codes trt',
             ' WHERE ' + MASTER,
             "   AND trt.rv_domain (+) = 'TRNSPORT_METHOD' AND trt.rv_low_value (+) = TO_CHAR(x.trprt_type_cd)"]),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('MTHD_SEQ', 'مسلسل', 'NUMBER', 'link'),
               ('TRPRT_TYPE_NAME', 'نوع الوسيلة', 'VARCHAR2', 'text'), ('MTHD_MRK_NBR', 'الرقم المميز', 'VARCHAR2', 'text'),
               ('LETR_NBR', 'رقم الخطاب', 'NUMBER', 'text'), ('LETR_DATE', 'تاريخ الخطاب', 'VARCHAR2', 'text'),
               ('DRIVER_NAME', 'اسم السائق', 'VARCHAR2', 'text'), ('GUARD_NAME', 'اسم مندوب الأمن الجمركي', 'VARCHAR2', 'text'),
               ('REMARKS', 'ملاحظات', 'VARCHAR2', 'text')]),
]
ADD_BUTTONS = [   # button, label, icon, block, condition, source
    ('ADD_SHPMTS_TRNFR_MFSTS', 'إضافة مانفيست نقل', 'fa-file-text-o', 'SHPMTS_TRNFR_MFSTS', RECORD,
     'CREATE_RECORD in block SHPMTS_TRNFR_MFSTS (tab المانفيست)'),
    ('ADD_SHPMTS_TRNFR_ITEMS', 'إضافة بوليصة للمانفيست المختار', 'fa-list', 'SHPMTS_TRNFR_ITEMS', RECORD,
     'CREATE_RECORD in block SHPMTS_TRNFR_ITEMS (BL of the current transfer manifest; ON-INSERT attaches its items)'),
    ('ADD_TRNFR_MTHDS', 'إضافة وسيلة نقل', 'fa-truck', 'TRNFR_MTHDS', RECORD,
     'CREATE_RECORD in block TRNFR_MTHDS (tab وسيلة النقل)'),
]
SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).',
    '-- Block SHPMTS_TRNFR_LETRS (no WHERE clause; ORDER BY VYG_DT DESC, VYG_NBR DESC in Forms) + LOV form',
    '-- LOV_SEA_TRNFR_VYGS of CALL_TRNFR_VYGS_LOV. No ORDER BY and no grid sorting (search pages, user request 2026-11-30).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(stl.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               stl.srce_port_cd, sp.port_name AS vyg_port_name, stl.vyg_nbr, FORMS_APX.HIJRI_TEXT(stl.vyg_dt) AS vyg_dt,',
    '               stl.dest_port_cd, dp.port_name AS dest_port_name, stl.trnf_letr_nbr,',
    '               FORMS_APX.HIJRI_TEXT(stl.trnf_letr_dt) AS trnf_letr_dt, sta.rv_meaning AS vyg_sta_name',
    '          FROM shpmts_trnfr_letrs stl, sd_ports sp, sd_ports dp, cg_ref_codes sta',
    '         WHERE sp.port_cd (+) = stl.srce_port_cd AND dp.port_cd (+) = stl.dest_port_cd',
    "           AND sta.rv_domain (+) = 'TRNFR_VYG_STATUS' AND sta.rv_low_value (+) = TO_CHAR(stl.vyg_sta_cd)) x",
    " WHERE (:P221001_SEARCH IS NULL OR INSTR(UPPER(x.vyg_nbr || '|' || x.vyg_dt || '|' || x.srce_port_cd || '|' ||",
    "                   x.vyg_port_name || '|' || x.dest_port_cd || '|' || x.dest_port_name || '|' || x.trnf_letr_nbr || '|' ||",
    "                   x.trnf_letr_dt || '|' || x.vyg_sta_name), UPPER(TRIM(:P221001_SEARCH))) > 0)"])
SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_NBR', 'رقم الرحلة', 'NUMBER', 'link'),
    ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2', 'text'), ('SRCE_PORT_CD', 'جمرك الاصدار', 'NUMBER', 'text'),
    ('VYG_PORT_NAME', 'اسم الميناء', 'VARCHAR2', 'text'), ('DEST_PORT_CD', 'جمرك الوصول', 'NUMBER', 'text'),
    ('DEST_PORT_NAME', 'اسم الميناء', 'VARCHAR2', 'text'), ('TRNF_LETR_NBR', 'رقم الخطاب', 'NUMBER', 'text'),
    ('TRNF_LETR_DT', 'تاريخ الخطاب', 'VARCHAR2', 'text'), ('VYG_STA_NAME', 'حالة الرحلة', 'VARCHAR2', 'text')]

# ----------------------------------------------------------------------------- dialogs 221002 - 221004
def k(pg, name):
    return '%d:plug:%s' % (pg, name)
def ro(pg, *flags_, extra=None):
    """Read Only of a dialog item: the record may not be inserted / updated, or a lock flag of the item is Y"""
    p = 'P%d_' % pg
    parts = ["(:%sROW_ID IS NULL AND :%sINSERT_ALLOWED = 'N')" % (p, p), "(:%sROW_ID IS NOT NULL AND :%sUPDATE_ALLOWED = 'N')" % (p, p)]
    parts += ["NVL(:%s%s, 'N') = 'Y'" % (p, f) for f in flags_]
    if extra:
        parts.append(extra)
    return ' OR '.join(parts)
def flags(*names, default=None):
    return [(n, None, None, 'Y', default, 'WHEN-NEW-RECORD-INSTANCE flag (Y / N) - Read Only / button conditions') for n in names]
def P(pg, name):
    return ':P%d_%s' % (pg, name)
def binds(pg, *names, **renamed):
    out = ['P_%s => %s' % (n, P(pg, n)) for n in names]
    out += ['%s => %s' % (a, b) for a, b in renamed.items()]
    return ', '.join(out)
NEW, ROW = ':P%d_ROW_ID IS NULL', ':P%d_ROW_ID IS NOT NULL'
CRE, SAV, DLT = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"
SAVE_REQ = ":REQUEST IN ('CREATE', 'SAVE')"
DML_REQ = ":REQUEST IN ('CREATE', 'SAVE', 'DELETE')"
def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)
def items(pg, *names):
    return ['P%d_%s' % (pg, n) for n in names]
COMMON_HIDDEN = [
    ('ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'ROWID of the row (Form region primary key; URL-safe in the grid link)'),
    ('HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
    ('DELETE_CONFIRM', None, None, 'Y', None, 'text of the DELETE confirmation (FORM.KEY-DELREC / block KEY-DELREC)'),
    ('MESSAGE', None, None, 'N', None, 'information text of a member (success message)'),
]
def voyage_items(pg, region):
    """the voyage keys of the detail row (Designer join condition SHPMTS_TRNFR_LETRS.*): readonly Form columns"""
    return [
        (region, 'SRCE_PORT_CD', 'SRCE_PORT_CD', 'NATIVE_DISPLAY_ONLY', 'جمرك الاصدار', 'NUMBER', True, 2,
         dict(send=True, src='SRCE_PORT_CD (not displayed in Forms; join SHPMTS_TRNFR_LETRS.SRCE_PORT_CD)')),
        (region, 'VYG_NBR', 'VYG_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم الرحلة', 'NUMBER', False, 2,
         dict(send=True, src='VYG_NBR (join SHPMTS_TRNFR_LETRS.VYG_NBR)')),
        (region, 'VYG_DT', 'VYG_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الرحلة', 'DATE', False, 2,
         dict(send=True, mask='&P%d_HIJRI_DATE_FORMAT.' % pg, src='VYG_DT (join SHPMTS_TRNFR_LETRS.VYG_DT, Hijri)')),
    ]
M, I, T = PG_MFSTS, PG_ITEMS, PG_MTHDS
VM_OUT = ['VM_SHIP_CD', 'VSSL_ARBC_NAME', 'VM_SHPG_AGNT_NBR', 'AGNT_ARBC_NAME', 'VM_VYG_NBR', 'VM_ARRVL_DT', 'VM_UNLD_DT']
MFSTS_ITEMS = voyage_items(M, k(M, 'CONTEXT')) + [
    (k(M, 'FORM'), 'VYG_MFST_NBR', 'VYG_MFST_NBR', 'NATIVE_NUMBER_FIELD', 'مانفيست النقل', 'NUMBER', True, 2,
     dict(req=True, maxlen=11, read_only=ROW % M,
          src='SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR (CGSO$NUMBER_MD, Update Allowed = false; empty -> 18-555)')),
    (k(M, 'FORM'), 'VYG_MFST_DT', 'VYG_MFST_DT', 'NATIVE_TEXT_FIELD', 'تاريخه', 'DATE', False, 2,
     dict(req=True, hijri=True, mask='&P%d_HIJRI_DATE_FORMAT.' % M, maxlen=10, read_only=ROW % M,
          src='SHPMTS_TRNFR_MFSTS.VYG_MFST_DT (CGSO$HDATE_ARB Required, Hijri, Update Allowed = false)')),
    (k(M, 'FORM'), 'VSSL_MFST_NBR', 'VSSL_MFST_NBR', 'NATIVE_NUMBER_FIELD', 'مانفيست الباخرة', 'NUMBER', True, 2,
     dict(maxlen=7, read_only=ro(M, 'VSSL_MFST_LOCKED'),
          src='SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR (CGSO$NUMBER; not entrable when the manifest has items - '
              'CHK_VYG_MFST_DTLS_EXIST)')),
    (k(M, 'FORM'), 'VSSL_MFST_LOV_BUT', None, 'NATIVE_POPUP_LOV', 'اختيار مانفيست الباخرة', None, False, 4,
     dict(lov='LOV_VSSL_MFSTS', read_only=ro(M, 'VSSL_MFST_LOCKED'),
          src='SHPMTS_TRNFR_MFSTS.VSSL_MFST_LOV_BUT (LOV button -> KEY-LISTVAL CGFK LOV / CALL_VSSL_MFSTS_LOV)')),
    (k(M, 'FORM'), 'VSSL_MFST_DT', 'VSSL_MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخه', 'DATE', False, 2,
     dict(send=True, mask='&P%d_HIJRI_DATE_FORMAT.' % M,
          src='SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT (CGSO$HDATE_ARB_DO; set from the vessel manifest)')),
    (k(M, 'FORM'), 'VM_SHIP_CD', None, 'NATIVE_DISPLAY_ONLY', 'الباخرة', None, True, 2,
     dict(src='SHPMTS_TRNFR_MFSTS.VM_SHIP_CD (non-database; DISP_MFST_DATA)')),
    (k(M, 'FORM'), 'VSSL_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الباخرة', None, False, 4,
     dict(src='SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME (non-database; SHIPS)')),
    (k(M, 'FORM'), 'VM_VYG_NBR', None, 'NATIVE_DISPLAY_ONLY', 'رحلة الباخرة', None, False, 2,
     dict(src='SHPMTS_TRNFR_MFSTS.VM_VYG_NBR (non-database; DISP_MFST_DATA)')),
    (k(M, 'FORM'), 'VM_SHPG_AGNT_NBR', None, 'NATIVE_DISPLAY_ONLY', 'الوكيل الملاحي', None, True, 2,
     dict(src='SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR (non-database; DISP_MFST_DATA)')),
    (k(M, 'FORM'), 'AGNT_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الوكيل', None, False, 4,
     dict(src='SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME (non-database; SHPG_AGNTS)')),
    (k(M, 'FORM'), 'VM_ARRVL_DT', None, 'NATIVE_DISPLAY_ONLY', 'تاريخ وصولها', None, True, 2,
     dict(src='SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT (non-database Hijri; DISP_MFST_DATA)')),
    (k(M, 'FORM'), 'VM_UNLD_DT', None, 'NATIVE_DISPLAY_ONLY', 'تاريخ انتهاء تفريغها', None, False, 2,
     dict(src='SHPMTS_TRNFR_MFSTS.VM_UNLD_DT (non-database Hijri; DISP_MFST_DATA)')),
]
MFSTS_HIDDEN = COMMON_HIDDEN + [
    ('VSSL_MFST_TYPE', 'VSSL_MFST_TYPE', 'NUMBER', 'Y', '1', 'SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE (not displayed; WHEN-CREATE-RECORD := 1)'),
    ('DEST_PORT_CD', 'DEST_PORT_CD', 'VARCHAR2', 'Y', None, 'SHPMTS_TRNFR_MFSTS.DEST_PORT_CD (not displayed; PRE-INSERT port type 2)'),
] + flags('INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED', 'VSSL_MFST_LOCKED')
ITEM_OUT = ['BL_NBR', 'SHPMT_TYPE_CD', 'VB_OWNER_NBR', 'OWNER_NAME', 'VB_SHPG_AGNT_NBR', 'L_SHAG_AGNT_ARBC_NAME', 'BL_CNTNRS_QTY',
            'BL_TOT_ITEMS', 'BL_TOT_KG_WGT', 'VBI_EDI_STA_CD', 'VBI_CNTNR_SEQ', 'CNTNR_MRK', 'CNTNR_TYPE_CD', 'L_CNTT_CNTNR_TYPE',
            'ITEM_GDS_DESC', 'VBI_ACTL_QTY', 'VBI_ACTL_WGT', 'ITEM_MARK']
def disp(pg, region, name, label, newline, span, s, lov=None, default=None):
    x = dict(src='SHPMTS_TRNFR_ITEMS.%s (non-database CGSO$CHAR_ARB_DO; %s)' % (name, s))
    if default is not None:
        x['default'] = default   # Forms InitializeValue
    if lov:
        x['lov'] = lov
    return (region, name, None, 'NATIVE_DISPLAY_ONLY', label, None, newline, span, x)
ITEMS_ITEMS = [
    (k(I, 'CONTEXT'), 'VYG_MFST_NBR', 'VYG_MFST_NBR', 'NATIVE_DISPLAY_ONLY', 'مانفيست النقل', 'NUMBER', True, 2,
     dict(send=True, src='SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR (not displayed; copy-value-from SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR)')),
    (k(I, 'CONTEXT'), 'VYG_MFST_DT', 'VYG_MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخه', 'DATE', False, 2,
     dict(send=True, mask='&P%d_HIJRI_DATE_FORMAT.' % I, src='SHPMTS_TRNFR_ITEMS.VYG_MFST_DT (copy-value-from, Hijri)')),
    (k(I, 'CONTEXT'), 'VSSL_MFST_NBR', 'VSSL_MFST_NBR', 'NATIVE_DISPLAY_ONLY', 'مانفيست الباخرة', 'NUMBER', False, 2,
     dict(send=True, src='SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR (WHEN-CREATE-RECORD := SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR)')),
    (k(I, 'CONTEXT'), 'VSSL_MFST_DT', 'VSSL_MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخه', 'DATE', False, 2,
     dict(send=True, mask='&P%d_HIJRI_DATE_FORMAT.' % I, src='SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT (WHEN-CREATE-RECORD, Hijri)')),
    (k(I, 'FORM'), 'PRCSD_ITEM_SEQ', 'PRCSD_ITEM_SEQ', 'NATIVE_DISPLAY_ONLY', 'صنف مانفست نقل', 'NUMBER', True, 2,
     dict(send=True, src='SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ (GET_NEXT_TI_SEQ in ON-INSERT; one per item of the BL)')),
    (k(I, 'FORM'), 'BL_SEQ', 'BL_SEQ', 'NATIVE_POPUP_LOV', 'مسلسل بوليصة', 'NUMBER', False, 2,
     dict(req=True, lov='LOV_VSSL_BLS', maxlen=10, read_only=ROW % I,
          src='SHPMTS_TRNFR_ITEMS.BL_SEQ (CGSO$NUMBER, Update Allowed = false; BL_SEQ_LOV_BUT -> CALL_MFST_BLS_LOV; '
              'WHEN-VALIDATE-ITEM CHK_VALID_BL)')),
    disp(I, k(I, 'FORM'), 'BL_NBR', 'الرقم الأصلي', False, 3, 'DISP_BL_DATA'),
    disp(I, k(I, 'FORM'), 'SHPMT_TYPE_CD', 'نوع الارسالية', False, 3, 'List Item SHPMT_TYPE', lov='LOV_SHPMT_TYPE', default='1'),
    disp(I, k(I, 'FORM'), 'VB_OWNER_NBR', 'مالك البوليصة', True, 2, 'DISP_BL_DATA'),
    disp(I, k(I, 'FORM'), 'OWNER_NAME', 'اسم المالك', False, 4, 'BL_OWNERS'),
    disp(I, k(I, 'FORM'), 'VB_SHPG_AGNT_NBR', 'الوكيل', False, 2, 'DISP_BL_DATA'),
    disp(I, k(I, 'FORM'), 'L_SHAG_AGNT_ARBC_NAME', 'اسم الوكيل', False, 4, 'SHPG_AGNTS'),
    disp(I, k(I, 'FORM'), 'BL_CNTNRS_QTY', 'عدد الحاويات', True, 2, 'DISP_BL_DATA'),
    disp(I, k(I, 'FORM'), 'BL_TOT_ITEMS', 'عدد الأصناف', False, 2, 'DISP_BL_DATA'),
    disp(I, k(I, 'FORM'), 'BL_TOT_KG_WGT', 'الوزن الاجمالي', False, 2, 'DISP_BL_DATA'),
    (k(I, 'FORM'), 'BL_ITEM_SEQ', 'BL_ITEM_SEQ', 'NATIVE_DISPLAY_ONLY', 'صنف البوليصة', 'NUMBER', True, 2,
     dict(send=True, src='SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ (CGSO$NUMBER, Update Allowed = false; DISP_BL_ITEM_DATA: the first '
                         'item - ON-INSERT takes every item of the BL)')),
    disp(I, k(I, 'FORM'), 'VBI_EDI_STA_CD', 'تبادل البيانات', False, 3, 'List Item EDI_STAUS_CODES', lov='LOV_EDI_STAUS_CODES', default='0'),
    disp(I, k(I, 'FORM'), 'ITEM_GDS_DESC', 'وصف الصنف', False, 6, 'DISP_BL_ITEM_DATA'),
    disp(I, k(I, 'FORM'), 'VBI_CNTNR_SEQ', 'مسلسل الحاوية', True, 2, 'DISP_BL_ITEM_DATA'),
    disp(I, k(I, 'FORM'), 'CNTNR_MRK', 'علامة الحاوية', False, 3, 'VSSL_CNTNRS'),
    disp(I, k(I, 'FORM'), 'CNTNR_TYPE_CD', 'نوعها', False, 1, 'VSSL_CNTNRS'),
    disp(I, k(I, 'FORM'), 'L_CNTT_CNTNR_TYPE', 'نوع الحاوية', False, 3, 'CNTNR_TYPES'),
    disp(I, k(I, 'FORM'), 'VBI_ACTL_QTY', 'الكمية', True, 2, 'DISP_BL_ITEM_DATA'),
    disp(I, k(I, 'FORM'), 'VBI_ACTL_WGT', 'الوزن', False, 2, 'DISP_BL_ITEM_DATA'),
    disp(I, k(I, 'FORM'), 'ITEM_MARK', 'علامة الصنف', False, 3, 'DISP_BL_ITEM_DATA'),
    (k(I, 'FORM'), 'TRNSPRT_CAR_MRK', 'TRNSPRT_CAR_MRK', 'NATIVE_TEXT_FIELD', 'رقم وسيلة النقل', 'VARCHAR2', False, 3,
     dict(maxlen=20, read_only=ROW % I, src='SHPMTS_TRNFR_ITEMS.TRNSPRT_CAR_MRK (CGSO$CHAR, Update Allowed = false)')),
]
ITEMS_HIDDEN = COMMON_HIDDEN + [
    ('SRCE_PORT_CD', 'SRCE_PORT_CD', 'NUMBER', 'Y', None, 'SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD (copy-value-from SHPMTS_TRNFR_MFSTS)'),
    ('MFST_TYPE', 'MFST_TYPE', 'NUMBER', 'Y', '1', 'SHPMTS_TRNFR_ITEMS.MFST_TYPE (not displayed; WHEN-CREATE-RECORD := 1)'),
    ('LETRS_DEST_PORT_CD', None, None, 'Y', None, ':SHPMTS_TRNFR_LETRS.DEST_PORT_CD (LOV_VSSL_BLS P_DLVRY_PORT_CD)'),
    ('VYG_NBR', None, None, 'Y', None, ':SHPMTS_TRNFR_LETRS.VYG_NBR of a new row (ITEMS CONTEXT; ON-INSERT takes the voyage of P0_PAGE_PK)'),
    ('VYG_DT', None, None, 'Y', None, ':SHPMTS_TRNFR_LETRS.VYG_DT of a new row (Hijri text; ITEMS CONTEXT)'),
    ('VYG_STA_CD', None, None, 'Y', None, ':SHPMTS_TRNFR_LETRS.VYG_STA_CD (ON-INSERT / ON-DELETE refuse status 6)'),
] + flags('INSERT_ALLOWED', 'DELETE_ALLOWED') + flags('UPDATE_ALLOWED', default='N')
MTHDS_ITEMS = voyage_items(T, k(T, 'CONTEXT')) + [
    (k(T, 'FORM'), 'MTHD_SEQ', 'MTHD_SEQ', 'NATIVE_DISPLAY_ONLY', 'مسلسل', 'NUMBER', True, 2,
     dict(send=True, src='TRNFR_MTHDS.MTHD_SEQ (CGSO$CHAR_ARB, Insert / Update Allowed = false; PRE-INSERT MAX + 1)')),
    (k(T, 'FORM'), 'TRPRT_TYPE_CD', 'TRPRT_TYPE_CD', 'NATIVE_SELECT_LIST', 'نوع الوسيلة', 'NUMBER', False, 3,
     dict(lov='LOV_TRNSPORT_METHOD', lov_null='NO', default='1',
          src='TRNFR_MTHDS.TRPRT_TYPE_CD (CGSO$POP_MD, CG_REF_CODES TRNSPORT_METHOD, default 1)')),
    (k(T, 'FORM'), 'MTHD_MRK_NBR', 'MTHD_MRK_NBR', 'NATIVE_TEXT_FIELD', 'الرقم المميز', 'VARCHAR2', False, 3,
     dict(maxlen=25, src='TRNFR_MTHDS.MTHD_MRK_NBR (CGSO$CHAR_ARB)')),
    (k(T, 'FORM'), 'LETR_NBR', 'LETR_NBR', 'NATIVE_NUMBER_FIELD', 'رقم الخطاب', 'NUMBER', True, 2,
     dict(maxlen=9, src='TRNFR_MTHDS.LETR_NBR (CGSO$NUMBER)')),
    (k(T, 'FORM'), 'LETR_DATE', 'LETR_DATE', 'NATIVE_TEXT_FIELD', 'تاريخ الخطاب', 'DATE', False, 2,
     dict(hijri=True, mask='&P%d_HIJRI_DATE_FORMAT.' % T, maxlen=10, src='TRNFR_MTHDS.LETR_DATE (CGSO$HDATE_ARB, Hijri)')),
    (k(T, 'FORM'), 'DRIVER_NAME', 'DRIVER_NAME', 'NATIVE_TEXT_FIELD', 'اسم السائق', 'VARCHAR2', True, 4,
     dict(maxlen=50, src='TRNFR_MTHDS.DRIVER_NAME (CGSO$CHAR_ARB)')),
    (k(T, 'FORM'), 'GUARD_NAME', 'GUARD_NAME', 'NATIVE_TEXT_FIELD', 'اسم مندوب الأمن الجمركي', 'VARCHAR2', False, 4,
     dict(maxlen=50, src='TRNFR_MTHDS.GUARD_NAME (CGSO$CHAR_ARB)')),
    (k(T, 'FORM'), 'REMARKS', 'REMARKS', 'NATIVE_TEXTAREA', 'ملاحظات', 'VARCHAR2', True, 8,
     dict(maxlen=200, src='TRNFR_MTHDS.REMARKS (CGSO$CHAR_ARB_MLINE)')),
]
MTHDS_HIDDEN = COMMON_HIDDEN + flags('INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED', default='Y')

DIALOG_COMMON_BEFORE = lambda pg: [
    (5, 'ROW_ID FROM URL', ':P%d_ROW_ID := FORMS_APX.ROWID_FROM_URL(:P%d_ROW_ID);' % (pg, pg), ROW % pg,
     'URL-safe ROWID of the grid link (TRANSLATE +/ -> -_, memory rule ROWID links)')]
VOYAGE_CONTEXT = lambda pg: (40, 'VOYAGE CONTEXT', 'SPSS2210.VOYAGE_CONTEXT(%s, %s);' % (PK, binds(pg, 'SRCE_PORT_CD', 'VYG_NBR', 'VYG_DT')),
                             NEW % pg, 'copy-value-from SHPMTS_TRNFR_LETRS.SRCE_PORT_CD / VYG_NBR / VYG_DT of a new detail row')
MFSTS_VM = binds(M, *VM_OUT)
ITEMS_PQ = ('SPSS2210.ITEMS_POST_QUERY(%s, %s);' % (binds(I, 'SRCE_PORT_CD', 'MFST_TYPE', 'VSSL_MFST_NBR', 'VSSL_MFST_DT', 'BL_SEQ',
                                                          'BL_ITEM_SEQ'), binds(I, *ITEM_OUT)))
DIALOGS = [
    dict(page=M, block='SHPMTS_TRNFR_MFSTS', table='SHPMTS_TRNFR_MFSTS', title='مانفيست النقل', width=1100, height=640,
         items=MFSTS_ITEMS, hidden=MFSTS_HIDDEN, ops='i:u:d', buttons=('CREATE', 'SAVE', 'DELETE'),
         src='SPSS2210.SHPMTS_TRNFR_MFSTS (tab page CG$M_TAB_1_PAGE_1 المانفيست, single record, insert / update / delete)',
         before=DIALOG_COMMON_BEFORE(M) + [
             VOYAGE_CONTEXT(M),
             (50, 'SHPMTS_TRNFR_MFSTS POST-QUERY',
              'SPSS2210.MFSTS_POST_QUERY(%s, %s);' % (binds(M, 'SRCE_PORT_CD', 'VSSL_MFST_TYPE', 'VSSL_MFST_NBR', 'VSSL_MFST_DT'), MFSTS_VM),
              ROW % M, 'SHPMTS_TRNFR_MFSTS.POST-QUERY (CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV)'),
             (60, 'SHPMTS_TRNFR_MFSTS WHEN-NEW-RECORD-INSTANCE',
              'SPSS2210.MFSTS_NEW_RECORD_INSTANCE(%s, V_USR_TYPE => :V_USR_TYPE, %s);'
              % (PK, binds(M, 'SRCE_PORT_CD', 'VYG_MFST_NBR', 'VYG_MFST_DT', 'INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED',
                           'VSSL_MFST_LOCKED')),
              None, 'SHPMTS_TRNFR_MFSTS.WHEN-NEW-RECORD-INSTANCE (CHK_VYG_MFST_DTLS_EXIST) + CHK_USR_STAT')],
         validations=[
             ('VYG_MFST_NBR VALIDATION', 'VYG_MFST_NBR', 'RETURN SPSS2210.VYG_MFST_NBR_VALIDATION(%s);' % binds(M, 'VYG_MFST_NBR'),
              CRE, 'SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM (18-555)'),
             ('VYG_MFST_DT VALIDATION', 'VYG_MFST_DT', 'RETURN FORMS_APX.HIJRI_DATE_ERROR(:P221002_VYG_MFST_DT);', CRE,
              'SHPMTS_TRNFR_MFSTS.VYG_MFST_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
             ('VSSL_MFST_NBR VALIDATION', 'VSSL_MFST_NBR',
              'RETURN SPSS2210.VSSL_MFST_NBR_VALIDATION(%s);' % binds(M, 'SRCE_PORT_CD', 'VSSL_MFST_TYPE', 'VSSL_MFST_NBR', 'VSSL_MFST_DT'),
              SAVE_REQ, 'SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.WHEN-VALIDATE-ITEM (18-51; CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV)')],
         das=[
             ('VYG_MFST_DT WHEN-VALIDATE-ITEM', 'VYG_MFST_DT',
              [chk('FORMS_APX.HIJRI_DATE_ERROR(:P221002_VYG_MFST_DT)', items(M, 'VYG_MFST_DT'))],
              'SHPMTS_TRNFR_MFSTS.VYG_MFST_DT.WHEN-VALIDATE-ITEM'),
             ('VSSL_MFST_NBR WHEN-VALIDATE-ITEM', 'VSSL_MFST_NBR',
              [fos('SPSS2210.VSSL_MFST_NBR_VALIDATE_ITEM(%s, %s, %s);'
                   % (binds(M, 'SRCE_PORT_CD', 'VSSL_MFST_TYPE', 'VSSL_MFST_NBR'), binds(M, 'VSSL_MFST_DT'), MFSTS_VM),
                   items(M, 'SRCE_PORT_CD', 'VSSL_MFST_TYPE', 'VSSL_MFST_NBR'), items(M, 'VSSL_MFST_DT', *VM_OUT))],
              'SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.WHEN-VALIDATE-ITEM (one manifest -> date + DISP_MFST_DATA; several -> the list)'),
             ('VSSL_MFST_LOV_BUT WHEN-BUTTON-PRESSED', 'VSSL_MFST_LOV_BUT',
              [fos('SPSS2210.VSSL_MFST_LOV_BUT_SELECTED(%s, %s, %s);'
                   % (binds(M, 'VSSL_MFST_LOV_BUT'), binds(M, 'VSSL_MFST_NBR', 'VSSL_MFST_DT'), MFSTS_VM),
                   items(M, 'VSSL_MFST_LOV_BUT'), items(M, 'VSSL_MFST_NBR', 'VSSL_MFST_DT', *VM_OUT))],
              'SHPMTS_TRNFR_MFSTS.VSSL_MFST_LOV_BUT.WHEN-BUTTON-PRESSED (KEY-LISTVAL: the chosen vessel manifest)')],
         after=[
             (10, 'SHPMTS_TRNFR_MFSTS PRE-INSERT',
              'SPSS2210.SHPMTS_TRNFR_MFSTS_PRE_INSERT(%s, P_PORT_TYPE => :P_PORT_TYPE, %s);'
              % (binds(M, 'SRCE_PORT_CD', 'VYG_MFST_NBR', 'VYG_MFST_DT', 'VYG_NBR', 'VYG_DT', 'DEST_PORT_CD'), USERS),
              CRE, 'SHPMTS_TRNFR_MFSTS.PRE-INSERT'),
             (20, 'SHPMTS_TRNFR_MFSTS PRE-UPDATE',
              'SPSS2210.SHPMTS_TRNFR_MFSTS_PRE_UPDATE(%s, %s);' % (binds(M, 'SRCE_PORT_CD', 'VYG_MFST_NBR', 'VYG_MFST_DT'), USERS),
              SAV, 'SHPMTS_TRNFR_MFSTS.PRE-UPDATE'),
             (30, 'SHPMTS_TRNFR_MFSTS PRE-DELETE',
              'SPSS2210.SHPMTS_TRNFR_MFSTS_PRE_DELETE(%s, P_PORT_TYPE => :P_PORT_TYPE, %s);'
              % (binds(M, 'SRCE_PORT_CD', 'VYG_MFST_NBR', 'VYG_MFST_DT'), USERS),
              DLT, 'SHPMTS_TRNFR_MFSTS.PRE-DELETE (port type 2 refused)')]),
    dict(page=I, block='SHPMTS_TRNFR_ITEMS', table='SHPMTS_TRNFR_ITEMS', title='بوالص مانفيست النقل', width=1200, height=700,
         items=ITEMS_ITEMS, hidden=ITEMS_HIDDEN, ops=None, buttons=('CREATE', 'DELETE'),
         src='SPSS2210.SHPMTS_TRNFR_ITEMS (tab page CG$M_TAB_1_PAGE_2 البوالص, single record, insert (ON-INSERT attaches every '
             'item of the BL) / delete (ON-DELETE detaches the BL); Update Allowed = false)',
         before=DIALOG_COMMON_BEFORE(I) + [
             (40, 'ITEMS CONTEXT',
              ':P221003_VYG_MFST_NBR := :P2210_VYG_MFST_NBR;\n:P221003_VYG_MFST_DT := :P2210_VYG_MFST_DT;\n'
              'SPSS2210.ITEMS_CONTEXT(%s, %s, %s);'
              % (PK, binds(I, 'VYG_MFST_NBR', 'VYG_MFST_DT'),
                 binds(I, 'SRCE_PORT_CD', 'VYG_NBR', 'VYG_DT', 'VSSL_MFST_NBR', 'VSSL_MFST_DT', 'MFST_TYPE', 'LETRS_DEST_PORT_CD')),
              NEW % I, 'WHEN-CREATE-RECORD / WHEN-NEW-RECORD-INSTANCE + copy-value-from SHPMTS_TRNFR_MFSTS (the manifest selected '
                       'on page 2210 = session state of P2210_VYG_MFST_NBR / _DT)'),
             (50, 'SHPMTS_TRNFR_ITEMS POST-QUERY', ITEMS_PQ, ROW % I, 'SHPMTS_TRNFR_ITEMS.POST-QUERY (CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST)'),
             (60, 'SHPMTS_TRNFR_ITEMS WHEN-NEW-RECORD-INSTANCE',
              'SPSS2210.ITEMS_NEW_RECORD_INSTANCE(%s, V_USR_TYPE => :V_USR_TYPE, %s);'
              % (PK, binds(I, 'INSERT_ALLOWED', 'DELETE_ALLOWED', 'VYG_STA_CD')),
              None, 'CHK_USR_STAT rights of SHPMTS_TRNFR_ITEMS')],
         validations=[
             ('BL_SEQ VALIDATION', 'BL_SEQ',
              'RETURN SPSS2210.BL_SEQ_VALIDATION(%s, %s, P_CURR_PORT_CD => :P_CURR_PORT_CD);'
              % (PK, binds(I, 'VYG_MFST_NBR', 'VYG_MFST_DT', 'BL_SEQ')),
              CRE, 'SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM (PU CHK_VALID_BL)')],
         das=[
             ('BL_SEQ WHEN-VALIDATE-ITEM', 'BL_SEQ',
              [chk('SPSS2210.BL_SEQ_VALIDATION(%s, %s, P_CURR_PORT_CD => :P_CURR_PORT_CD)'
                   % (PK, binds(I, 'VYG_MFST_NBR', 'VYG_MFST_DT', 'BL_SEQ')), items(I, 'VYG_MFST_NBR', 'VYG_MFST_DT', 'BL_SEQ')),
               fos(':P221003_BL_ITEM_SEQ := NULL;\n' + ITEMS_PQ,
                   items(I, 'SRCE_PORT_CD', 'MFST_TYPE', 'VSSL_MFST_NBR', 'VSSL_MFST_DT', 'BL_SEQ'),
                   items(I, 'BL_ITEM_SEQ', *ITEM_OUT))],
              'SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM (CHK_VALID_BL + DISP_BL_DATA / DISP_BL_ITEM_DATA)')],
         after=[
             (10, 'SHPMTS_TRNFR_ITEMS ON-INSERT',
              'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_INSERT(%s, %s, P_PORT_TYPE => :P_PORT_TYPE, %s);'
              % (PK, binds(I, 'VYG_MFST_NBR', 'VYG_MFST_DT', 'BL_SEQ', 'TRNSPRT_CAR_MRK'), USERS),
              CRE, 'SHPMTS_TRNFR_ITEMS.PRE-INSERT + ON-INSERT (ATTCH_BL_ITEMS, CHNG_BL_STATUS) + POST-INSERT'),
             (30, 'SHPMTS_TRNFR_ITEMS ON-DELETE',
              'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_DELETE(%s, %s, %s);' % (PK, binds(I, 'VYG_MFST_NBR', 'VYG_MFST_DT', 'BL_SEQ'), USERS),
              DLT, 'SHPMTS_TRNFR_ITEMS.PRE-DELETE + ON-DELETE (DETACH_BL_ITEMS, CHNG_BL_STATUS) + POST-DELETE')]),
    dict(page=T, block='TRNFR_MTHDS', table='TRNFR_MTHDS', title='وسيلة النقل', width=1000, height=600,
         items=MTHDS_ITEMS, hidden=MTHDS_HIDDEN, ops='i:u:d', buttons=('CREATE', 'SAVE', 'DELETE'),
         src='SPSS2210.TRNFR_MTHDS (tab page CG$M_TAB_1_PAGE_4 وسيلة النقل, single record, insert / update / delete)',
         before=DIALOG_COMMON_BEFORE(T) + [VOYAGE_CONTEXT(T)],
         validations=[
             ('LETR_DATE VALIDATION', 'LETR_DATE', 'RETURN FORMS_APX.HIJRI_DATE_ERROR(:P221004_LETR_DATE);', SAVE_REQ,
              'TRNFR_MTHDS.LETR_DATE.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)')],
         das=[
             ('LETR_DATE WHEN-VALIDATE-ITEM', 'LETR_DATE',
              [chk('FORMS_APX.HIJRI_DATE_ERROR(:P221004_LETR_DATE)', items(T, 'LETR_DATE'))],
              'TRNFR_MTHDS.LETR_DATE.WHEN-VALIDATE-ITEM')],
         after=[
             (10, 'TRNFR_MTHDS PRE-INSERT',
              'SPSS2210.TRNFR_MTHDS_PRE_INSERT(%s);' % binds(T, 'SRCE_PORT_CD', 'VYG_NBR', 'VYG_DT', 'MTHD_SEQ'),
              CRE, 'TRNFR_MTHDS.PRE-INSERT (MTHD_SEQ)')]),
]


# ============================================================================= helpers (cloned from gen_apex_spss2110.py)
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

def static_region(key, name, sid, seq, parent, comment, condition=None, tab_page=False):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    # a tab page of a Tabs Container: template Blank with Attributes (the tab shows the title), as the real 21.2 export
    # f202604 (page 2210 D2210_TP1) and SPSS2110; review 2026-12-03, user report "tabs not work"
    p += [('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
          ('p_plug_template', fid('BLANK') if tab_page else fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)),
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
    UNCERTAIN.add('IG link column to a modal page (p_link_target f?p=...:2120nn:...:P2120nn_ROW_ID:&ROW_ID.): APEX opens it as a dialog')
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

FUNCTION_PAGES = ()   # no function mode in phase 1
EDITABLE = ('NATIVE_TEXT_FIELD', 'NATIVE_NUMBER_FIELD', 'NATIVE_POPUP_LOV', 'NATIVE_SELECT_LIST', 'NATIVE_TEXTAREA',
            'NATIVE_CHECKBOX')

def function_read_only(pg, name, cond):
    """Read Only of a dialog item with the function mode (WHEN-NEW-RECORD-INSTANCE CHOSEN_FUN): an item the function
       opens is entrable, the other items are closed when FUNCTION_ONLY = Y, else they keep their own rule"""
    p = 'P%d_' % pg
    opened = ("(:{p}FUNCTION_ITEMS = '*' OR INSTR(',' || :{p}FUNCTION_ITEMS || ',', ',{n},') > 0)").format(p=p, n=name)
    return "NOT %s AND (:%sFUNCTION_ONLY = 'Y' OR %s)" % (opened, p, '(%s)' % cond if cond else '1 = 0')

def page_items(pg, plug_default, items_list, hidden, seq0=0, set_by_da=()):
    out, seq = [], seq0
    for region, name, col, kind, label, dt, newline, span, x in items_list:
        seq += 10
        if pg in FUNCTION_PAGES and kind in EDITABLE:
            x = dict(x, read_only=function_read_only(pg, name, x.get('read_only')))
        it = dict(name='P%d_%s' % (pg, name), kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: b for a, b in x.items() if a != 'src'})
        out.append(page_item(pg, plug_default, seq, it, form_region=True))
    seq = 1000
    for name, col, dt, vp, default, s in hidden:
        seq += 10
        if 'P%d_%s' % (pg, name) in set_by_da:   # set by a FOS / Set Value action: not value protected
            vp = 'N'
        it = dict(name='P%d_%s' % (pg, name), kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(name == 'ROW_ID'), default=default, protect='S' if name in ('MODULE_ID',) else None,
                  comment='Source: %s - %s' % (FORM, s))
        out.append(page_item(pg, plug_default, seq, it, form_region=True))
    return out

def modal_page(pg, name, alias, title, height, width, comment):
    return call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(name)), ('p_alias', q(alias)),
        ('p_page_mode', q('MODAL')), ('p_step_title', q(title)), ('p_warn_on_unsaved_changes', q('Y')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q(str(height))),
        ('p_dialog_width', q(str(width))), ('p_protection_level', q('C')),
        ('p_page_comment', src(comment)), ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: ' + comment)



# ============================================================================= SPSS2210 dialogs
def dialog_page(d):
    pg = d['page']
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(modal_page(pg, '%s_%s' % (FORM, d['block']), '%s-%s' % (FORM, d['block'].replace('_', '-')), d['title'], d['height'], d['width'],
                 '%s - dialog of the single-record block %s / spec 2' % (d['src'], d['block'])))
    rk_ctrl, rk_ctx, rk_form = k(pg, 'CTRL_BLK'), k(pg, 'CONTEXT'), k(pg, 'FORM')
    A(hero_region(rk_ctrl, d['title'], 'CTRL_BLK', 5, '%s - buttons of the block (Forms toolbar / KEY-COMMIT, KEY-DELREC) / spec 3' % d['block']))
    ctx_title = 'مانفيست النقل' if pg == PG_ITEMS else 'الرحلة'
    A(static_region(rk_ctx, ctx_title, 'SHPMTS_TRNFR_MFSTS' if pg == PG_ITEMS else 'SHPMTS_TRNFR_LETRS', 10, None,
                    'SPSS2210 master of the block %s (Designer join condition: the keys of the row) / spec 3' % d['block']))
    A(form_region(rk_form, d['title'], d['block'], 20, d['table'], d['ops'], d['src'] + ' / spec 3'))
    set_by_da = set()
    for name, item, acts, s in d['das']:
        for a in acts:
            set_by_da |= set(a.get('ret', []))
    for c in page_items(pg, rk_form, d['items'], d['hidden'], set_by_da=set_by_da):
        A(c)
    UNCERTAIN.add('Form region items in sub-regions (context): p_item_plug_id = sub-region, p_item_source_plug_id = Form region')
    A(computation(pg, 1, 'P%d_HIJRI_DATE_FORMAT' % pg, 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items'))
    A(computation(pg, 2, 'P%d_DELETE_CONFIRM' % pg, "'%s'" % DELETE_CONFIRM, 'FORM.KEY-DELREC confirmation text'))
    conds = dict(CREATE=":P%d_ROW_ID IS NULL AND :P%d_INSERT_ALLOWED = 'Y'" % (pg, pg),
                 SAVE=":P%d_ROW_ID IS NOT NULL AND :P%d_UPDATE_ALLOWED = 'Y'" % (pg, pg),
                 DELETE=":P%d_ROW_ID IS NOT NULL AND :P%d_DELETE_ALLOWED = 'Y'" % (pg, pg))
    spec = dict(CREATE=(10, 'حفظ', 'fa-save', 'cg-b-save', 'SUBMIT', 'INSERT (Forms toolbar SAVE on a new record)'),
                SAVE=(20, 'حفظ التعديل', 'fa-pencil', 'cg-b-save', 'SUBMIT', 'UPDATE (Forms toolbar SAVE)'),
                DELETE=(30, 'حذف', 'fa-trash-o', 'cg-b-delete', 'DEFINED_BY_DA', 'KEY-DELREC (confirmation)'))
    for b in d['buttons']:
        seq, label, icon, css, action, s = spec[b]
        A(button(pg, '%d:btn:%s' % (pg, b), rk_ctrl, seq, b, label, icon, css, action, '%s %s / spec 5' % (d['block'], s), conds[b]))
    A(button(pg, '%d:btn:CANCEL' % pg, rk_ctrl, 40, 'CANCEL', 'إغلاق', 'fa-times', 'cg-b-clear', 'DEFINED_BY_DA',
             'Forms toolbar EXIT / back to the voyage / spec 5'))
    UNCERTAIN.add('dialog buttons CREATE / SAVE with p_button_action SUBMIT (request = button name) and a PL/SQL button condition')
    for n, (name, item, code, cond, s) in enumerate(d['validations'], 1):
        A(validation(pg, n, name, item, code, cond, s))
    form_dml = [('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')), ('p_attribute_08', q('Y'))]
    A(process('%d:proc:BH:Initialize form' % pg, 20, 'BEFORE_HEADER', 'Initialize form', None, None,
              '%s fetch of the row (P%d_ROW_ID) / spec 8' % (d['block'], pg), ptype='NATIVE_FORM_INIT', region=rk_form))
    for seq, name, code, cond, s in d['before']:
        A(process('%d:proc:BH:%s' % (pg, name), seq, 'BEFORE_HEADER', name, code, cond, '%s.%s / spec 8' % (FORM, s)))
    A(process('%d:proc:AH:KEEP' % pg, 10, 'AFTER_HEADER', 'G_LAST_PAGE KEEP', ':G_LAST_PAGE := 2210;', None,
              'f345 SCREEN ENTRY RESET keeps the open record only for <page> and <page>01; without this the voyage of 2210 is '
              'cleared (as SPSS2120 212002) / standard 4'))
    for seq, name, code, cond, s in d['after']:
        A(process('%d:proc:AS:%s' % (pg, name), seq, 'AFTER_SUBMIT', name, code, cond, '%s.%s / spec 8' % (FORM, s)))
    if d['ops']:
        A(process('%d:proc:AS:Process form' % pg, 40, 'AFTER_SUBMIT', 'Process form', None, DML_REQ,
                  '%s DML (insert / update / delete of the row) / spec 8' % d['block'], ptype='NATIVE_FORM_DML', extra=form_dml,
                  region=rk_form))
    A(process('%d:proc:AS:Close Dialog' % pg, 90, 'AFTER_SUBMIT', 'Close Dialog', None, DML_REQ,
              'COMMIT + back to the block list of page 2210 (as SPSS2120 Close Dialog) / spec 8', ptype='NATIVE_CLOSE_WINDOW',
              success='%s &P%d_MESSAGE.' % (SAVED, pg)))
    UNCERTAIN.add('NATIVE_CLOSE_WINDOW process with a success message (shown by the DIALOG CLOSED DA of page 2210)')
    das = []
    for name, item, acts, s in d['das']:
        das.append((name, 'change', ('ITEM', 'P%d_%s' % (pg, item)), None, False, acts, s))
    if 'DELETE' in d['buttons']:
        das.append(('DELETE WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:DELETE' % pg), None, False,
                    [dict(action='NATIVE_CONFIRM', text='&P%d_DELETE_CONFIRM.' % pg), dict(action='SUBMIT', request='DELETE')],
                    '%s.KEY-DELREC (STR.DispAlert confirmation, Delete_record, COMMIT)' % d['block']))
    das.append(('CANCEL WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:CANCEL' % pg), None, False,
                [dict(action='NATIVE_DIALOG_CANCEL')], 'Forms EXIT (no change)'))
    for n, x in enumerate(das, 1):
        A(da(pg, n, *x))
    A(hide_toolbar(pg, (len(das) + 1) * 10))
    return block('application/pages/page_%05d' % pg, '\n'.join(P_))


# ============================================================================= page 2210 design (processes, validations, DAs)
I2 = lambda *names: [PI + n for n in names]
POST_QUERY = ('SPSS2210.POST_QUERY(P_SRCE_PORT_CD => :P2210_SRCE_PORT_CD, P_VYG_NBR => :P2210_VYG_NBR, P_VYG_DT => :P2210_VYG_DT, '
              'P_DEST_PORT_CD => :P2210_DEST_PORT_CD, P_VYG_PORT_NAME => :P2210_VYG_PORT_NAME, '
              'P_DEST_PORT_NAME => :P2210_DEST_PORT_NAME, P_TOT_VYG_MFSTS => :P2210_TOT_VYG_MFSTS, P_TOT_BLS => :P2210_TOT_BLS, '
              'P_TOT_CNTNRS => :P2210_TOT_CNTNRS, P_TOT_CHASIH => :P2210_TOT_CHASIH);')
WCR = ('SPSS2210.WHEN_CREATE_RECORD(P_VYG_OPRTN => :P_VYG_OPRTN, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
       'P_SRCE_PORT_CD => :P2210_SRCE_PORT_CD, P_DEST_PORT_CD => :P2210_DEST_PORT_CD, P_VYG_PORT_NAME => :P2210_VYG_PORT_NAME, '
       'P_DEST_PORT_NAME => :P2210_DEST_PORT_NAME, P_VYG_STA_CD => :P2210_VYG_STA_CD);')
LETTER_KEYS = 'P_SRCE_PORT_CD => :P2210_SRCE_PORT_CD, P_VYG_NBR => :P2210_VYG_NBR, P_VYG_DT => :P2210_VYG_DT'
MFST_KEYS = 'P_VYG_MFST_NBR => :P2210_VYG_MFST_NBR, P_VYG_MFST_DT => :P2210_VYG_MFST_DT'
CREATE, SAVE_ = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'"
PROCESSES = [   # point, seq, name, code, condition, source, success message
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', 'SPSS2210.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of SHPMTS_TRNFR_LETRS, URL-safe from page 221001)', None),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P2210_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P2210_MODULE_ID, FORM_NAME => 'SPSS2210');", None,
     'f345 module id of the Page Functions list', None),
    ('BEFORE_HEADER', 70, 'P0_PAGE_PK', ':P2210_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None),
    ('BEFORE_HEADER', 80, 'Initialize form', None, None, 'block SHPMTS_TRNFR_LETRS fetch', None),
    ('BEFORE_HEADER', 82, 'POST-QUERY', POST_QUERY, ':P2210_ROW_ID IS NOT NULL',
     'SHPMTS_TRNFR_LETRS.POST-QUERY (DISP_DEST_PORT_NM, DSP_TOTALS, port names)', None),
    ('BEFORE_HEADER', 84, 'WHEN-CREATE-RECORD', WCR, ':P2210_ROW_ID IS NULL',
     'SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE of a new record (P_VYG_OPRTN ports, FILL_PORT_FLDS)', None),
    ('BEFORE_HEADER', 86, 'CHK_USR_STAT',
     'SPSS2210.CHK_USR_STAT(P_PAGE_PK => :P0_PAGE_PK, V_USR_TYPE => :V_USR_TYPE, P_HEADER_UPDATE => :P2210_HEADER_UPDATE, '
     'P_DETAILS_CHANGE => :P2210_DETAILS_CHANGE);', None,
     'SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE -> PU CHK_USR_STAT (rights by status and user type)', None),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P2210_MODULE_ID, P_HERO_TITLE => :P2210_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None),
    ('BEFORE_HEADER', 88, 'ADJ_FUNS',
     ':P2210_ADJ_FUNS := SPSS2210.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, V_USR_TYPE => :V_USR_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     ':P2210_ROW_ID IS NOT NULL', 'PU ADJ_FUNS (voyage part; the block part is CHECK_FUNCTION)', None),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS2210.EXEC_FUNS(FUNCTION_CODE => :P2210_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, V_USR_TYPE => :V_USR_TYPE, '
     '%s, P_MESSAGE => :P2210_FUNCTION_MESSAGE);' % USERS,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (data functions; TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P2210_FUNCTION_MESSAGE.'),
    ('AFTER_SUBMIT', 8, 'ATTACH_BLS_AND_CNTNRS',
     'SPSS2210.ATTACH_BLS_AND_CNTNRS(P_PAGE_PK => :P0_PAGE_PK, %s, P_SELECTED_CNTNRS => :P2210_SELECTED_CNTNRS, '
     'P_PORT_TYPE => :P_PORT_TYPE, %s, P_MESSAGE => :P2210_MESSAGE);' % (MFST_KEYS, USERS),
     ":REQUEST = 'ATTACH_SELECTED'", 'DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL -> LOV_CNTNRS_MULTI_SEL -> PU ATTACH_BLS_AND_CNTNRS (COMMIT)',
     '&P2210_MESSAGE.'),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS2210.PRE_QUERY(P_SRCE_PORT_CD => :P2210_SRCE_PORT_CD, P_VYG_NBR => :P2210_VYG_NBR);',
     ":REQUEST = 'EXECUTE_QUERY'", 'SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM / VYG_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY)',
     None),
    ('AFTER_SUBMIT', 6, 'VAR_CNTNR_MRK KEY-NEXT-ITEM',
     'SPSS2210.VAR_CNTNR_MRK_KEY_NEXT_ITEM(P_PAGE_PK => :P0_PAGE_PK, %s, P_VAR_CNTNR_MRK => :P2210_VAR_CNTNR_MRK, '
     'P_PORT_TYPE => :P_PORT_TYPE, %s, P_MESSAGE => :P2210_MESSAGE);' % (MFST_KEYS, USERS),
     ":REQUEST = 'ATTACH_CNTNR'", 'DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM (every BL of the container into the voyage, COMMIT)',
     '&P2210_MESSAGE.'),
    ('AFTER_SUBMIT', 7, 'SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC',
     'SPSS2210.ITEMS_CNTNR_KEY_DELREC(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_ROW_ID => :P2210_CNTNR_ROW_ID, V_USR_TYPE => :V_USR_TYPE, '
     '%s, P_MESSAGE => :P2210_MESSAGE);' % USERS,
     ":REQUEST = 'DETACH_CNTNR'", 'SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC (detach the BL / the BLs of the container, COMMIT)',
     '&P2210_MESSAGE.'),
    ('AFTER_SUBMIT', 10, 'PRE-INSERT',
     'SPSS2210.PRE_INSERT(%s, %s);' % (LETTER_KEYS, USERS), CREATE, 'SHPMTS_TRNFR_LETRS.PRE-INSERT', None),
    ('AFTER_SUBMIT', 20, 'PRE-UPDATE',
     'SPSS2210.PRE_UPDATE(%s, P_EDI_ACCOUNT_ID => :P2210_EDI_ACCOUNT_ID, %s);' % (LETTER_KEYS, USERS), SAVE_,
     'SHPMTS_TRNFR_LETRS.PRE-UPDATE', None),
    ('AFTER_SUBMIT', 30, 'PRE-DELETE', 'SPSS2210.PRE_DELETE;', ":REQUEST = 'DELETE'",
     'block SHPMTS_TRNFR_LETRS Delete Allowed = false (page 0 DELETE)', None),
    ('AFTER_SUBMIT', 40, 'Process form', None, ":REQUEST IN ('CREATE', 'SAVE')", 'block SHPMTS_TRNFR_LETRS DML (insert / update)',
     SAVED),
    ('AFTER_SUBMIT', 45, 'POST-UPDATE', 'SPSS2210.POST_UPDATE;', SAVE_, 'SHPMTS_TRNFR_LETRS.POST-UPDATE (SEA_SHPMT.DISABLE_MAFAME)',
     None),
    ('AFTER_SUBMIT', 80, 'P0_PAGE_PK AFTER INSERT', ':P0_PAGE_PK := :P2210_ROW_ID;', CREATE, 'f345', None),
]
VALIDATIONS = [   # name, item, code, condition, source
    ('SHPMTS_TRNFR_LETRS UPDATE', None,
     'RETURN SPSS2210.HEADER_UPDATE_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, V_USR_TYPE => :V_USR_TYPE);', SAVE_,
     'CHK_USR_STAT MAKE_BLOCK_FULL_OPERATION(SHPMTS_TRNFR_LETRS, TRUE, FALSE, FALSE) (FRM-40200)'),
    ('SRCE_PORT_CD VALIDATION', 'SRCE_PORT_CD', 'RETURN SPSS2210.SRCE_PORT_CD_VALIDATION(P_SRCE_PORT_CD => :P2210_SRCE_PORT_CD);',
     CREATE, 'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM'),
    ('VYG_DT VALIDATION', 'VYG_DT', 'RETURN SPSS2210.VYG_DT_VALIDATION(P_VYG_DT => :P2210_VYG_DT);', CREATE,
     'SHPMTS_TRNFR_LETRS.VYG_DT.WHEN-VALIDATE-ITEM (18-46)'),
    ('DEST_PORT_CD VALIDATION', 'DEST_PORT_CD', 'RETURN SPSS2210.DEST_PORT_CD_VALIDATION(P_DEST_PORT_CD => :P2210_DEST_PORT_CD);',
     ":REQUEST IN ('CREATE', 'SAVE')", 'SHPMTS_TRNFR_LETRS.DEST_PORT_CD.WHEN-VALIDATE-ITEM'),
    ('TRNF_LETR_DT VALIDATION', 'TRNF_LETR_DT', 'RETURN FORMS_APX.HIJRI_DATE_ERROR(:P2210_TRNF_LETR_DT);',
     ":REQUEST IN ('CREATE', 'SAVE')", 'SHPMTS_TRNFR_LETRS.TRNF_LETR_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('VYG_ARVL_DT VALIDATION', 'VYG_ARVL_DT', 'RETURN FORMS_APX.HIJRI_DATE_ERROR(:P2210_VYG_ARVL_DT);',
     ":REQUEST IN ('CREATE', 'SAVE')", 'SHPMTS_TRNFR_LETRS.VYG_ARVL_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('VYG_UNLD_DT VALIDATION', 'VYG_UNLD_DT',
     'RETURN SPSS2210.VYG_UNLD_DT_VALIDATION(P_VYG_ARVL_DT => :P2210_VYG_ARVL_DT, P_VYG_UNLD_DT => :P2210_VYG_UNLD_DT);',
     ":REQUEST IN ('CREATE', 'SAVE')", 'SHPMTS_TRNFR_LETRS.VYG_UNLD_DT.WHEN-VALIDATE-ITEM (18-49)'),
    ('VAR_CNTNR_MRK VALIDATION', 'VAR_CNTNR_MRK',
     'RETURN SPSS2210.VAR_CNTNR_MRK_VALIDATION(P_VAR_CNTNR_MRK => :P2210_VAR_CNTNR_MRK);', ":REQUEST = 'ATTACH_CNTNR'",
     'DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM'),
]
SEARCH_DIALOG_JS = ("apex.navigation.dialog($v('P0_SEARCH_URL'), {title: 'بحث', height: '800', width: '1800', "
                    "maxWidth: '100%', modal: true}, 't-Dialog-page--standard', apex.jQuery(document));")
OPEN_JS = "apex.navigation.redirect($v('P2210_CALL_URL'));"
CLOSED_JS = "if (this.data && this.data.successMessage) { apex.message.showPageSuccess(this.data.successMessage.text); }"
WARNING_JS = "if ($v('P2210_VYG_DT_WARNING')) { apex.message.alert($v('P2210_VYG_DT_WARNING')); }"
DETACH_JS = ("if ($v('P2210_CONFIRM_TEXT')) { apex.message.confirm($v('P2210_CONFIRM_TEXT'), function (ok) { if (ok) { "
             "apex.page.submit({request: 'DETACH_CNTNR', showWait: true}); } }); }")
def sel(col):
    return "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], '%s') : ''" % col
GRID_KEYS = [g['key'] for g in GRIDS]
# codes of the side menu (PU ADJ_FUNS / EXEC_FUNS; TMPLT functions of SPSS2210 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['TRNFR2AGNT', 'TRNFR2REVIEW', 'ACCEPT_VYG', 'REJECT_VYG', 'BACK4CRRCT', 'TRNFR2DEST', 'ADD_VYG_BLS',
             'RE_OPEN_VYG_BLS', 'RE_OPEN_ADD_VYG_BLS', 'DSP_BLS', 'DSP_SHRTG_BLS', 'DSP_CNTNRS', 'DSP_CHASIH', 'PRINT_VYG',
             'PRINT_VYG_MFST', 'PRINT_TRNMNF', 'REVIW_BL', 'CD45_OPEN_JRNLS_FRM', 'OPEN_VSSL_DTLS']
FUNCTION_CTX = ('P_PAGE_PK => :P0_PAGE_PK, P_VYG_MFST_NBR => :P2210_VYG_MFST_NBR, P_VYG_MFST_DT => :P2210_VYG_MFST_DT, '
                'P_ITEM_ROW_ID => :P2210_ITEM_ROW_ID, P_CURRENT_BLOCK => :P2210_CURRENT_BLOCK')
FUNCTION_USER = 'V_USR_TYPE => :V_USR_TYPE, P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD'
FUNCTION_ITEMS_SUBMIT = ['P2210_VYG_MFST_NBR', 'P2210_VYG_MFST_DT', 'P2210_ITEM_ROW_ID', 'P2210_CURRENT_BLOCK']
CONFIRM_JS = ("if ($v('P2210_CONFIRM_TEXT')) { apex.message.confirm($v('P2210_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")
DISPATCH_JS = ("var t = $v('P2210_CALL_TARGET'), u = $v('P2210_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (t === '_blank') { window.open(u, '_blank'); } else if (u) "
               "{ apex.navigation.redirect(u); }")
DAS_2210 = [   # name, event, selection, client condition, fire on init, actions, source
    ('VYG_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2210_VYG_NBR'), ('NOT_NULL', None), False,
     [fos('SPSS2210.VYG_NBR_WHEN_VALIDATE_ITEM(P_SRCE_PORT_CD => :P2210_SRCE_PORT_CD, P_VYG_NBR => :P2210_VYG_NBR, '
          'P_VYG_EXISTS => :P2210_VYG_EXISTS);', I2('SRCE_PORT_CD', 'VYG_NBR'), I2('VYG_EXISTS')),
      dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P2210_VYG_EXISTS', 'Y')),
      dict(action='JS', code=SEARCH_DIALOG_JS, when=('EQUALS', 'P2210_VYG_EXISTS', 'M'))],
     'SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM (COUNT = 1 -> EXECUTE_QUERY; 0 -> 18-44; > 1 -> CALL_TRNFR_VYGS_LOV = '
     'search page 221001)'),
    ('SRCE_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2210_SRCE_PORT_CD'), None, False,
     [fos('SPSS2210.SRCE_PORT_CD_VALIDATE_ITEM(P_SRCE_PORT_CD => :P2210_SRCE_PORT_CD, P_VYG_PORT_NAME => :P2210_VYG_PORT_NAME);',
          I2('SRCE_PORT_CD'), I2('VYG_PORT_NAME'))],
     'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM (active port, name)'),
    ('VYG_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2210_VYG_DT'), ('NOT_NULL', None), False,
     [fos('SPSS2210.VYG_DT_WHEN_VALIDATE_ITEM(P_VYG_DT => :P2210_VYG_DT, P_VYG_DT_WARNING => :P2210_VYG_DT_WARNING);',
          I2('VYG_DT'), I2('VYG_DT_WARNING')),
      dict(action='JS', code=WARNING_JS)],
     'SHPMTS_TRNFR_LETRS.VYG_DT.WHEN-VALIDATE-ITEM (18-46 error; 18-247 warning)'),
    ('DEST_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2210_DEST_PORT_CD'), None, False,
     [fos('SPSS2210.DEST_PORT_CD_VALIDATE_ITEM(P_DEST_PORT_CD => :P2210_DEST_PORT_CD, P_DEST_PORT_NAME => :P2210_DEST_PORT_NAME);',
          I2('DEST_PORT_CD'), I2('DEST_PORT_NAME'))],
     'SHPMTS_TRNFR_LETRS.DEST_PORT_CD.WHEN-VALIDATE-ITEM (DISP_DEST_PORT_NM)'),
    ('TRNF_LETR_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2210_TRNF_LETR_DT'), None, False,
     [chk('FORMS_APX.HIJRI_DATE_ERROR(:P2210_TRNF_LETR_DT)', I2('TRNF_LETR_DT'))],
     'SHPMTS_TRNFR_LETRS.TRNF_LETR_DT.WHEN-VALIDATE-ITEM'),
    ('VYG_ARVL_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2210_VYG_ARVL_DT'), None, False,
     [chk('FORMS_APX.HIJRI_DATE_ERROR(:P2210_VYG_ARVL_DT)', I2('VYG_ARVL_DT'))],
     'SHPMTS_TRNFR_LETRS.VYG_ARVL_DT.WHEN-VALIDATE-ITEM'),
    ('VYG_UNLD_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2210_VYG_UNLD_DT'), None, False,
     [chk('SPSS2210.VYG_UNLD_DT_VALIDATION(P_VYG_ARVL_DT => :P2210_VYG_ARVL_DT, P_VYG_UNLD_DT => :P2210_VYG_UNLD_DT)',
          I2('VYG_ARVL_DT', 'VYG_UNLD_DT'))],
     'SHPMTS_TRNFR_LETRS.VYG_UNLD_DT.WHEN-VALIDATE-ITEM (18-49)'),
    ('VAR_CNTNR_MRK WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2210_VAR_CNTNR_MRK'), None, False,
     [chk('SPSS2210.VAR_CNTNR_MRK_VALIDATION(P_VAR_CNTNR_MRK => :P2210_VAR_CNTNR_MRK)', I2('VAR_CNTNR_MRK'))],
     'DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM (رقم الحاوية غير صحيح)'),
    ('SHPMTS_TRNFR_MFSTS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange',
     ('REGION', '2210:plug:SHPMTS_TRNFR_MFSTS'), None, False,
     [dict(action='SET_VALUE', item='P2210_VYG_MFST_NBR', js=sel('VYG_MFST_NBR')),
      dict(action='SET_VALUE', item='P2210_VYG_MFST_DT', js=sel('VYG_MFST_DT')),
      dict(action='NATIVE_REFRESH', region='2210:plug:SHPMTS_TRNFR_ITEMS'),
      dict(action='NATIVE_REFRESH', region='2210:plug:SHPMTS_TRNFR_ITEMS_CNTNR')],
     'current record of SHPMTS_TRNFR_MFSTS: the items / containers blocks follow it (Designer join, CGBS$ ON-POPULATE-DETAILS)'),
    ('SHPMTS_TRNFR_ITEMS_CNTNR SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange',
     ('REGION', '2210:plug:SHPMTS_TRNFR_ITEMS_CNTNR'), None, False,
     [dict(action='SET_VALUE', item='P2210_CNTNR_ROW_ID', js=sel('ROW_ID'))],
     'current record of SHPMTS_TRNFR_ITEMS_CNTNR (the row of KEY-DELREC)'),
    ('SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC', 'click', ('BUTTON', '2210:btn:DETACH_CNTNR'), None, False,
     [fos(':P2210_CONFIRM_TEXT := SPSS2210.ITEMS_CNTNR_CONFIRM_TEXT(P_CNTNR_ROW_ID => :P2210_CNTNR_ROW_ID);',
          I2('CNTNR_ROW_ID'), I2('CONFIRM_TEXT')),
      dict(action='JS', code=DETACH_JS)],
     'SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC (STR.DISPALERT CONFIRM, then the detach and COMMIT)'),
] + [('%s CREATE-RECORD' % blk, 'click', ('BUTTON', '2210:btn:%s' % b), None, False,
      [fos("SPSS2210.OPEN_DIALOG(P_BLOCK => '%s', P_PAGE_PK => :P0_PAGE_PK, %s, APP_ID => :APP_ID, "
           "P_CALL_URL => :P2210_CALL_URL);" % (blk, MFST_KEYS), I2('VYG_MFST_NBR', 'VYG_MFST_DT'), I2('CALL_URL')),
       dict(action='JS', code=OPEN_JS)], '%s (Forms toolbar INSERT_RECORD in the block)' % s)
     for b, label, icon, blk, cond, s in ADD_BUTTONS] + [
    ('SHPMTS_TRNFR_ITEMS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange',
     ('REGION', '2210:plug:SHPMTS_TRNFR_ITEMS'), None, False,
     [dict(action='SET_VALUE', item='P2210_ITEM_ROW_ID', js=sel('ROW_ID'))],
     'current record of SHPMTS_TRNFR_ITEMS (:SHPMTS_TRNFR_ITEMS.BL_SEQ of the functions)'),
] + [('%s CURSOR' % g['block'], 'click', ('REGION', g['key']), None, False,
      [dict(action='SET_VALUE', item='P2210_CURRENT_BLOCK', static=g['block'])],
      '%s.WHEN-NEW-BLOCK-INSTANCE (:GLOBAL.CURSOR_BLOCK) = the grid clicked last' % g['block'])
     for g in GRIDS] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P2210_FUNCTION_CODE := '%s';\nSPSS2210.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, %s, P_CONFIRM_TEXT => :P2210_CONFIRM_TEXT);"
          % (code, code, FUNCTION_CTX, FUNCTION_USER), FUNCTION_ITEMS_SUBMIT, ['P2210_FUNCTION_CODE', 'P2210_CONFIRM_TEXT']),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS2210.CALL_FUNCTION(FUNCTION_CODE => :P2210_FUNCTION_CODE, %s, P_MODULE_ID => :P2210_MODULE_ID, %s, APP_ID => :APP_ID, '
          'P_CALL_URL => :P2210_CALL_URL, P_CALL_TARGET => :P2210_CALL_TARGET);' % (FUNCTION_CTX, FUNCTION_USER),
          ['P2210_FUNCTION_CODE', 'P2210_MODULE_ID'] + FUNCTION_ITEMS_SUBMIT, ['P2210_CALL_URL', 'P2210_CALL_TARGET']),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit), CALL_FORM of a list / module, REP.Run_Product of a report'),
    ('DIALOG CLOSED', 'apexafterclosedialog', ('DOCUMENT',), None, False,
     [dict(action='NATIVE_REFRESH', region=g) for g in GRID_KEYS] + [dict(action='JS', code=CLOSED_JS)],
     'COMMIT of a detail block: the block lists are queried again (Forms keeps the blocks in step)'),
]


# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS2210/f345_spss2210.sql
-- Generated by: Claude Code (scripts/gen_apex_spss2210.py, step 04) from
--               analysis/SPSS2210/SPSS2210_apex_page_spec.md, %s, form SPSS2210 (%s), phase 2 (functions)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: native Form region on SHPMTS_TRNFR_LETRS
--               (key ROWID, insert / update), read-only Interactive Grids in a Tabs Container, one modal Form dialog
--               per single-record detail block, shared LOVs on LOV_APX, FOS + native dynamic actions, one-line calls
--               into package SPSS2210 (version 002) and FORMS_APX.
-- Contents    : component export INTO application 203530: %d application items, %d LOVs, %d Text Messages,
--               pages 2210 (main), 221001 (search), 221002 SHPMTS_TRNFR_MFSTS, 221003 SHPMTS_TRNFR_ITEMS,
--               221004 TRNFR_MTHDS, list dialogs 9011 LOV_TRNFR_BLS, 9012 LOV_TRNFR_CNTNRS,
--               9013 LOV_TRNFR_VEHICLS. Reuses the page group SPSS (SPSS1100) and the LOVs %s.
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
''' % (DATE, TITLE, len(APP_ITEMS), len(LOVS), len(MESSAGES), ', '.join(REUSED_LOVS))

def other_message_names():
    names = set()
    for d in sorted(os.listdir(os.path.join(ROOT, 'apex'))):
        f = os.path.join(ROOT, 'apex', d, 'f345_%s.sql' % d.lower())
        if d != FORM and os.path.isfile(f):
            names |= set(re.findall(r"create_message\(\s*p_id=>[^\n]*\n,p_name=>'([^']+)'", open(f, encoding='utf-8').read()))
    return names

def shared_components(W):
    b = []
    for name, s in APP_ITEMS:
        key = '%d:app:%s' % (SHARED_BASE, name)
        nid(key, 7)
        b.append(call('create_flow_item', [('p_id', ref(key)), ('p_name', q(name)), ('p_protection_level', q('I')),
                                           ('p_item_comment', q('Source: SPSS2210 ' + s + ' / spec 13'))]))
    W(block('application/shared_components/logic/application_items', '\n'.join(b)))
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, cols, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: SPSS2210 ' + s + ' / spec 6')]
        for i, (c, h, dt, visible) in enumerate(lov_apx.column_definitions(cols)):
            ck = '%d:lovc:%s:%s' % (SHARED_BASE, name, c)
            nid(ck, 6)
            b.append(call('create_list_of_values_cols', [
                ('p_id', ref(ck)), ('p_lov_id', ref(key)), ('p_query_column_name', q(c)),
                ('p_heading', q(h)), ('p_display_sequence', str((i + 1) * 10)), ('p_data_type', q(dt))]
                + lov_apx.column_attributes(visible)))
        W(block('application/shared_components/user_interface/lovs/' + name.lower(), '\n'.join(b)))
    taken = other_message_names()
    for name, text, s in MESSAGES:
        key = '%d:msg:%s' % (SHARED_BASE, name)
        if name in taken:   # same constraint, other error: FORMS_APX 005 looks up <constraint>_<code> first
            name = '%s_%s' % (name, re.search(r'ORA-(\d{5})', s).group(1))
        if name in taken:
            raise SystemExit('Text Message %s already exists in another export' % name)
        nid(key, 3)
        W(block('application/shared_components/globalization/messages/' + name.lower(),
                call('create_message', [('p_id', ref(key)), ('p_name', q(name)),
                                        ('p_message_language', q('ar-sa')), ('p_message_text', q(text))],
                     'Source: SPSS2210.%s (constraint %s) / spec 11' % (s, name))))

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS2210.fmb (window CGSO$WINDOW_1, canvases CG$PAGE_1, CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS2210.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-train" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">المنافيست البحرية</div><div class="cg-hero-t">&P2210_HERO_TITLE.</div>'
            '<div class="cg-hero-d">خطاب الرحلة ومانفيستات النقل والبوالص والحاويات ووسائل النقل</div></div></div></div>')
    nid('2210:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('2210:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('SHPMTS_TRNFR_LETRS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS2210.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region(R_FORM, 'خطاب الرحلة', 'SHPMTS_TRNFR_LETRS', 10, 'SHPMTS_TRNFR_LETRS', 'i:u',
                  'SPSS2210.SHPMTS_TRNFR_LETRS (master, single record; Delete Allowed = false; ORDER BY VYG_DT DESC, VYG_NBR DESC '
                  '= search page 221001; key mode ROWID) / spec 3'))
    A(hero_region(R_ACTIONS, 'إضافة', 'DETAILS_ACTIONS', 20,
                  'add buttons of the detail blocks (Forms CREATE_RECORD in the block of the current tab) / spec 5', RECORD))
    for i, (b, label, icon, blk, cond, s) in enumerate(ADD_BUTTONS, 1):
        A(button(PG, '2210:btn:%s' % b, R_ACTIONS, i * 10, b, label, icon, 'cg-b-save', 'DEFINED_BY_DA', 'SPSS2210.%s / spec 5' % s,
                 cond))
    A(tabs_region(PG, R_MTABS, 'تفاصيل الرحلة', 'CG_M_TAB_1', 30, None,
                  'SPSS2210 tab canvas CG$M_TAB_1 (المانفيست / البوالص / الحاويات / وسيلة النقل); the details need the queried '
                  'voyage / spec 3', RECORD))
    UNCERTAIN.add('Tabs Container region (template 11621923018393869712) with IG sub-regions (p_parent_plug_id; as SPSS2110)')
    for g in GRIDS[:2]:
        P_.extend(list_grid(PG, g, R_MTABS, g['page']))
    A(static_region(R_TAB_CNTNR, 'الحاويات', 'CG_M_TAB_1_PAGE_3', 30, R_MTABS,
                    'SPSS2210 tab page CG$M_TAB_1_PAGE_3 (blocks DUMMY + SHPMTS_TRNFR_ITEMS_CNTNR) / spec 3', tab_page=True))
    A(static_region(R_DUMMY, 'إضافة حاوية', 'DUMMY', 10, R_TAB_CNTNR,
                    'SPSS2210.DUMMY (control block: container mark + LOV button; KEY-NEXT-ITEM attaches its BLs) / spec 3'))
    P_.extend(list_grid(PG, GRIDS[2], R_TAB_CNTNR, None))
    P_.extend(list_grid(PG, GRIDS[3], R_MTABS, GRIDS[3]['page']))
    A(button(PG, '2210:btn:ATTACH_CNTNR', R_DUMMY, 10, 'ATTACH_CNTNR', 'إضافة البوالص المربوطة على الحاوية', 'fa-plus', 'cg-b-save',
             'SUBMIT', 'SPSS2210.DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM (Enter in the container mark) / spec 5'))
    A(button(PG, '2210:btn:ATTACH_SELECTED', R_DUMMY, 15, 'ATTACH_SELECTED', 'إضافة بوالص الحاويات المختارة', 'fa-check-square-o',
             'cg-b-save', 'SUBMIT', 'SPSS2210.DUMMY.LOV_BUT / KEY-LISTVAL (LOV_CNTNRS_MULTI_SEL -> ATTACH_BLS_AND_CNTNRS) / spec 5'))
    A(button(PG, '2210:btn:DETACH_CNTNR', R_DUMMY, 20, 'DETACH_CNTNR', 'فصل الحاوية / البوليصة المختارة', 'fa-chain-broken',
             'cg-b-delete', 'DEFINED_BY_DA', 'SPSS2210.SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC (row selected in the grid) / spec 5',
             ":P2210_DETAILS_CHANGE = 'Y'"))
    nid('2210:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('2210:branch:STAY')), ('p_branch_name', q('SPSS2210 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:2210:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the voyage after a save / EXECUTE_QUERY (P0_PAGE_PK kept) / spec 12'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in HEADER_ITEMS + DUMMY_ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        c = page_item(PG, R_FORM, seq, it, form_region=True)
        if name == 'SELECTED_CNTNRS':   # the list follows the transfer manifest selected in the grid
            c = c.replace(",p_lov_display_null=>'NO'", ",p_lov_display_null=>'NO'\n,p_lov_cascade_parent_items=>"
                          "'P2210_VYG_MFST_NBR,P2210_VYG_MFST_DT'\n,p_ajax_optimize_refresh=>'Y'")
            UNCERTAIN.add('Checkbox Group P2210_SELECTED_CNTNRS: p_lov_cascade_parent_items (refreshed when the Set Value of the '
                          'manifest selection fires change)')
        A(c)
    seq = 1000
    set_by_da = {a.get('item') for d in DAS_2210 for a in d[5] if a['action'] == 'SET_VALUE'} | \
                {r for d in DAS_2210 for a in d[5] for r in a.get('ret', [])}
    for name, col, dt, vp, default, s in HEADER_HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt,
                  value_protected='N' if PI + name in set_by_da else vp, pk=(name == 'ROW_ID'),
                  default=default, protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, R_FORM, seq, it, form_region=True))
    A(computation(PG, 1, PI + 'HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    form_dml = [('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')), ('p_attribute_08', q('Y'))]
    for point, seq_, name, code, cond, s, success in PROCESSES:
        key = '2210:proc:%s:%s' % (point, name)
        if name == 'Initialize form':
            A(process(key, seq_, point, name, None, None, 'SPSS2210 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=R_FORM))
        elif name == 'Process form':
            A(process(key, seq_, point, name, None, cond, 'SPSS2210 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML', extra=form_dml,
                      region=R_FORM, success=success))
        else:
            A(process(key, seq_, point, name, code, cond, 'SPSS2210 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS_2210, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('OPEN_DIALOG: APEX_PAGE.GET_URL of a modal page returns javascript:apex.navigation.dialog(...); '
                  'apex.navigation.redirect runs a javascript: URL')
    UNCERTAIN.add('DA on document apexafterclosedialog (closing a dialog opened by an IG link or an add button)')
    return block('application/pages/page_02210', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS2210 Enter-Query / Execute-Query of block SHPMTS_TRNFR_LETRS + LOV form LOV_SEA_TRNFR_VYGS '
                               '(CALL_TRNFR_VYGS_LOV) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('بحث')), ('p_region_name', q('SHPMTS_TRNFR_LETRS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('SPSS2210.SHPMTS_TRNFR_LETRS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='SHPMTS_TRNFR_LETRS_SEARCH', title='الرحلات', seq=20, uid='221001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL, items='P221001_SEARCH', cols=SEARCH_COLUMNS,
             src='SPSS2210.SHPMTS_TRNFR_LETRS block query (all voyages, no WHERE in Forms) with the POST-QUERY port names; one '
                 'search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:2210:&SESSION.::&DEBUG.:2210:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P221001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: SPSS2210.SHPMTS_TRNFR_LETRS query criteria (QBE of VYG_NBR, VYG_DT, ports, letter ...) as one text')))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of block SHPMTS_TRNFR_LETRS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS2210 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'SPSS2210 EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P221001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'SPSS2210 KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P221001_SEARCH'))], refresh],
             'SPSS2210 TOOLBAR.CLEAR_ALL (search criteria) / spec 3')]:
        nid(ek, 8)
        A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(seq))] + trig + extra
               + [('p_da_event_comment', src(s))]))
        for i, a in enumerate(acts, 1):
            nid('%s:%d' % (ek, i * 10), 9)
            A(call('create_page_da_action', [('p_id', ref('%s:%d' % (ek, i * 10))), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                             ('p_action_sequence', str(i * 10)), ('p_execute_on_page_init', q('N'))] + a))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%d' % pg, '\n'.join(P_))

LIST_KEYS = ['P_SRCE_PORT_CD', 'P_VYG_NBR', 'P_VYG_DT', 'P_VYG_MFST_NBR', 'P_VYG_MFST_DT']
def list_where(page):
    """LOV forms LOV_TRNFR_*: the items of the voyage (P_SRCE_PORT_CD / P_VYG_NBR / P_VYG_DT), of one transfer manifest
       when P_VYG_MFST_NBR / _DT are given (cursor in SHPMTS_TRNFR_MFSTS)"""
    return '\n'.join([
        ' WHERE x.srce_port_cd = :P%d_P_SRCE_PORT_CD' % page,
        '   AND x.vyg_mfst_nbr = NVL(:P%d_P_VYG_MFST_NBR, x.vyg_mfst_nbr)' % page,
        '   AND x.vyg_mfst_dt = NVL(FORMS_APX.HIJRI_TEXT_TO_DATE(:P%d_P_VYG_MFST_DT), x.vyg_mfst_dt)' % page,
        '   AND EXISTS (SELECT 1 FROM shpmts_trnfr_mfsts l_tvm',
        '                WHERE l_tvm.srce_port_cd = x.srce_port_cd AND l_tvm.vyg_mfst_nbr = x.vyg_mfst_nbr',
        '                  AND l_tvm.vyg_mfst_dt = x.vyg_mfst_dt AND l_tvm.vyg_nbr = :P%d_P_VYG_NBR' % page,
        '                  AND l_tvm.vyg_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P%d_P_VYG_DT))' % page])
LIST_DIALOGS = [
    dict(page=9011, form='LOV_TRNFR_BLS', title='قائمة البوالص', width=1100, keys=LIST_KEYS,
         caller='PU DSP_BLS (DSP_BLS / DSP_SHRTG_BLS)', block='TRNFR_ITEMS', uid='901100000201',
         src='LOV_TRNFR_BLS.TRNFR_ITEMS (SHPMTS_TRNFR_ITEMS of the voyage, ORDER BY VYG_MFST_NBR; POST-QUERY one row per BL; '
             'CGFK$QRY_TRNFR_ITEMS_STI_VBI_F; P_SHRTG_BLS of DSP_SHRTG_BLS is not a parameter of the form)',
         sql='\n'.join([
             'SELECT MIN(ROWIDTOCHAR(x.ROWID)) AS row_id, x.vyg_mfst_nbr, x.vssl_mfst_nbr, x.bl_seq, vb.bl_nbr AS l_vb_bl_nbr,',
             '       shag.agnt_arbc_name AS l_shag_agnt_arbc_name, vb.owner_nbr AS l_vb_owner_nbr, bo.owner_name AS l_bo_owner_name',
             '  FROM shpmts_trnfr_items x, vssl_bls vb, shpg_agnts shag, bl_owners bo',
             list_where(9011),
             '   AND vb.port_cd (+) = x.srce_port_cd AND vb.mfst_type (+) = x.mfst_type AND vb.mfst_nbr (+) = x.vssl_mfst_nbr',
             '   AND vb.mfst_dt (+) = x.vssl_mfst_dt AND vb.bl_seq (+) = x.bl_seq AND shag.shpg_agnt_nbr (+) = vb.shpg_agnt_nbr',
             '   AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr',
             '   AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr',
             ' GROUP BY x.srce_port_cd, x.mfst_type, x.vssl_mfst_dt, x.vyg_mfst_nbr, x.vssl_mfst_nbr, x.bl_seq, vb.bl_nbr,',
             '          shag.agnt_arbc_name, vb.owner_nbr, bo.owner_name',
             ' ORDER BY x.vyg_mfst_nbr']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_MFST_NBR', 'مانفيست النقل', 'NUMBER', 'text'),
               ('VSSL_MFST_NBR', 'مانفيست الباخرة', 'NUMBER', 'text'), ('BL_SEQ', 'مسلسل البوليصة', 'NUMBER', 'text'),
               ('L_VB_BL_NBR', 'الرقم الأصلي', 'VARCHAR2', 'text'), ('L_SHAG_AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2', 'text'),
               ('L_VB_OWNER_NBR', 'رقم المالك', 'NUMBER', 'text'), ('L_BO_OWNER_NAME', 'اسم مالك البوليصة', 'VARCHAR2', 'text')]),
    dict(page=9012, form='LOV_TRNFR_CNTNRS', title='قائمة الحاويات', width=1100, keys=LIST_KEYS,
         caller='PU DSP_CNTNRS', block='TRNFR_ITEMS', uid='901200000201',
         src='LOV_TRNFR_CNTNRS.TRNFR_ITEMS (SHPMTS_TRNFR_ITEMS of the voyage with a container; one row per container - '
             ':GLOBAL.CNTNR; CGFK$QRY_TRNFR_ITEMS_STI_VBI_F)',
         sql='\n'.join([
             'SELECT MIN(ROWIDTOCHAR(x.ROWID)) AS row_id, x.vyg_mfst_nbr, x.vssl_mfst_nbr, vbi.cntnr_seq,',
             '       ct.cntnr_type AS l_cntt_cntnr_type, vc.cntnr_mrk AS l_vc_cntnr_mrk, vc.shpg_agnt_nbr AS l_vc_shpg_agnt_nbr,',
             '       shag.agnt_arbc_name AS l_shag_agnt_arbc_name',
             '  FROM shpmts_trnfr_items x, vssl_bl_items vbi, vssl_cntnrs vc, cntnr_types ct, shpg_agnts shag',
             list_where(9012),
             '   AND vbi.port_cd = x.srce_port_cd AND vbi.mfst_type = x.mfst_type AND vbi.mfst_nbr = x.vssl_mfst_nbr',
             '   AND vbi.mfst_dt = x.vssl_mfst_dt AND vbi.bl_seq = x.bl_seq AND vbi.item_seq = x.bl_item_seq',
             '   AND vbi.cntnr_seq IS NOT NULL',
             '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
             '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq',
             '   AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd AND shag.shpg_agnt_nbr (+) = vc.shpg_agnt_nbr',
             ' GROUP BY x.vyg_mfst_nbr, x.vssl_mfst_nbr, x.vssl_mfst_dt, vbi.cntnr_seq, ct.cntnr_type, vc.cntnr_mrk,',
             '          vc.shpg_agnt_nbr, shag.agnt_arbc_name']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_MFST_NBR', 'مانفيست النقل', 'NUMBER', 'text'),
               ('VSSL_MFST_NBR', 'مانفيست الباخرة', 'NUMBER', 'text'), ('CNTNR_SEQ', 'مسلسل الحاوية', 'NUMBER', 'text'),
               ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2', 'text'), ('L_VC_CNTNR_MRK', 'علامة الحاوية', 'VARCHAR2', 'text'),
               ('L_VC_SHPG_AGNT_NBR', 'رقم وكيل الشحن', 'NUMBER', 'text'),
               ('L_SHAG_AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2', 'text')]),
    dict(page=9013, form='LOV_TRNFR_VEHICLS', title='قائمة السيارات', width=1100, keys=LIST_KEYS,
         caller='PU DSP_CHASIH', block='TRNFR_ITEMS', uid='901300000201',
         src='LOV_TRNFR_VEHICLS.TRNFR_ITEMS (SHPMTS_TRNFR_ITEMS of the voyage whose goods type needs a mark - SEA_GOODS_TYPES '
             'MARK_REQ = 1; CGFK$QRY_TRNFR_ITEMS_STI_VBI_F)',
         sql='\n'.join([
             'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.vyg_mfst_nbr, x.vssl_mfst_nbr, x.bl_seq, vb.bl_nbr AS l_vb_bl_nbr,',
             '       vbi.item_gds_desc AS l_vbi_item_gds_desc, vbi.item_mark AS l_vbi_item_mark',
             '  FROM shpmts_trnfr_items x, vssl_bl_items vbi, sea_goods_types sgt, vssl_bls vb',
             list_where(9013),
             '   AND vbi.port_cd = x.srce_port_cd AND vbi.mfst_type = x.mfst_type AND vbi.mfst_nbr = x.vssl_mfst_nbr',
             '   AND vbi.mfst_dt = x.vssl_mfst_dt AND vbi.bl_seq = x.bl_seq AND vbi.item_seq = x.bl_item_seq',
             '   AND sgt.gds_type_cd = vbi.gds_type_cd AND sgt.mark_req = 1',
             '   AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr',
             '   AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_MFST_NBR', 'مانفيست النقل', 'NUMBER', 'text'),
               ('VSSL_MFST_NBR', 'مانفيست الباخرة', 'NUMBER', 'text'), ('BL_SEQ', 'مسلسل البوليصة', 'NUMBER', 'text'),
               ('L_VB_BL_NBR', 'الرقم الأصلي للبوليصة', 'VARCHAR2', 'text'),
               ('L_VBI_ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2', 'text'),
               ('L_VBI_ITEM_MARK', 'العلامة المميزة/الشاسيه', 'VARCHAR2', 'text')]),
]

def list_dialog_page(d):
    """read-only list dialog named after the LOV form (as 9002 - 9005 of SPSS2110): CTRL_BLK + PB_CANCEL, the grid"""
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
        ('p_page_comment', src('%s.fmb (LOV form, display only) called by SPSS2210 %s / spec 2' % (d['form'], d['caller']))),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: %s (CALL_FORM from SPSS2210)' % d['form']))
    ck = k(pg, 'CTRL_BLK')
    A(hero_region(ck, d['title'], 'CTRL_BLK', 10, '%s.CTRL_BLK (window title, PB_CANCEL; the parameters of the form) / spec 3'
                  % d['form']))
    g = dict(key=k(pg, 'IG'), block=d['block'], title=d['title'], seq=20, sql=d['sql'], uid=d['uid'],
             items=','.join('P%d_%s' % (pg, x) for x in d['keys']), cols=d['cols'],
             src='%s (display only; the OK button COPY_SELECTED_VALUES is not used by SPSS2210)' % d['src'])
    P_.extend(list_grid(pg, g, None, None))
    for i, x in enumerate(d['keys'], 1):
        A(page_item(pg, ck, i * 10, dict(name='P%d_%s' % (pg, x), kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
                                          comment='Source: %s :PARAMETER.%s (Add_Parameter of SPSS2210 %s)'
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
    shared_components(W)
    W(main_page())
    W(search_page_block())
    for d in DIALOGS:
        W(dialog_page(d))
    for d in LIST_DIALOGS:
        W(list_dialog_page(d))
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
    problems = (ig_popup_lov.check(text) + static_ids.check(text) + tabs_container.check(text) + ig_column_action.check(text) + never_process.check(text) + ig_sort.check(text) + readonly_text.check(text) + items_to_submit.check(text) + client_condition.check(text)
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
    if re.search(r'\bpkg_\w+\.|IMPR\d{4}\.|SPSS2110\.', code, re.I): problems.append('page calls pkg_ / another form package')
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
    for n in ('SSO_APP_USER', 'P_CURR_PORT_CD', 'P_GLOBAL_V_WS_ID', 'V_USR_TYPE', 'P_PORT_TYPE', 'G_LAST_PAGE', 'P_VYG_OPRTN'):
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
    for m in re.finditer(r'SPSS2210\.([A-Z_0-9]+)(\(([^()]*(?:\([^()]*\)[^()]*)*)\))?', code):
        name, args = m.group(1), m.group(3) or ''
        if name not in members:
            problems.append('SPSS2210.%s not in spss2210_spec.sql' % name)
            continue
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if given - members[name]:
            problems.append('call SPSS2210.%s: unknown parameters %s' % (name, sorted(given - members[name])))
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS2210', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS2210', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)

