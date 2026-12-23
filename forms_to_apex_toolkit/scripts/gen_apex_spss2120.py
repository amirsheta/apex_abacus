# -*- coding: utf-8 -*-
"""
gen_apex_spss2120.py - step 04: APEX 21.2 component export of SPSS2120 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).
Phase 1 (2026-11-30): manifest choice + the four detail blocks. Phase 2 (2026-11-30): the functions of the side menu
(PU ADJ_FUNS / EXEC_FUNS) on the functions drawer of page 2120 (user decision), the dialogs in function mode
(CHOSEN_FUN), the list dialogs 9006 LOV_CNTNR_BLS, 9007 LOV_BL_CNTNRS, 9008 LOV_BL_INSTS (9003 LOV_VSSL_BLS of SPSS2110).
Layout (user decision 2026-11-30): page 2120 = read-only manifest header + Tabs Container with 4 read-only grids;
a grid link / an add button opens a modal Form dialog per block (212002 VSSL_BLS, 212003 VSSL_CNTNRS,
212004 VSSL_BL_ITEMS, 212005 BL_OWNER) that saves one record, as the single-record Forms blocks.
Helpers cloned from scripts/gen_apex_spss2110.py (q, lit, nid, ref, call, page_item, da, process, static_region);
modal Form dialog = new (G_LAST_PAGE KEEP + Close Dialog as gen_apex_impr1110.py page 111002).

Design: analysis/SPSS2120/SPSS2120_apex_page_spec.md. The design data is in this file (APP_ITEMS, LOVS, MESSAGES,
HEADER_ITEMS, GRIDS, DIALOGS ...): change it here and re-run (the spec is rendered by work/SPSS2120/step03/build_spec.py).

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOV names, items)
  apex/*/f345_*.sql                   every component export (id clashes)
  plsql/SPSS2120/spss2120_spec.sql    members of package SPSS2120 (checks)
Writes
  apex/SPSS2120/f345_spss2120.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS2120/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss2120.py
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
import ig_popup_lov    # grid Popup LOV: column Static ID = name, settable value targets (user 2026-12-03, rule 4c.3i)
import static_ids      # no '$' in a Static ID (user report 2026-12-03, rule 4c.3i)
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
PKG = os.path.join(ROOT, 'plsql', 'SPSS2120', 'spss2120_spec.sql')
OUT = os.path.join(ROOT, 'apex', 'SPSS2120', 'f345_spss2120.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + 'SPSS2120' + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
DATE, STAMP = '2026-11-30', '20261130000000'
FORM = 'SPSS2120'
PG, PG_SEARCH = 2120, 212001
PG_BLS, PG_CNTNRS, PG_ITEMS, PG_OWNER = 212002, 212003, 212004, 212005
PI = 'P2120_'
SHARED_BASE = 82120                # SPSS forms: 8 + form number
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
TITLE = 'تفاصيل المانفيست'

F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322', BLANK='11621859120066869682')
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
# Tabs Container: simple tabs, as SPSS2110 (user report 2026-12-03 "tabs not work", rule 4c.3i)
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'
LOCK_ATTRIBUTES = 'readonly tabindex="-1" style="pointer-events:none"'   # CLAUDE.md 3a / 3l: locked, still submitted
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI
DATETIME_MASK = '&GREGORIAN_DATETIME_FORMAT.'   # common format (FORMS_APX 008, user 2026-12-10)
SAVED = 'تم الحفظ بنجاح'
DELETE_CONFIRM = 'هل أنت متأكد من عملية الحذف'     # FORM.KEY-DELREC STR.DispAlert(..., 'WARNING')

# ============================================================================= design data (spec sections 4-10)
# application items created by this export (none of them is in 203530 yet - spec 13): the caller's parameters of
# FORM.WHEN-NEW-FORM-INSTANCE (SPSS2110 CD20_OPEN_DTLS_FRM) and the menu parameter P_MOSAFANEH
APP_ITEMS = [
    ('P_MFST_PORT_CD', ':PARAMETER.P_MFST_PORT_CD (manifest of the caller - SPSS2110 CD20_OPEN_DTLS_FRM; used once)'),
    ('P_MFST_NBR', ':PARAMETER.P_MFST_NBR (manifest of the caller; used once)'),
    ('P_MFST_DT', ':PARAMETER.P_MFST_DT (manifest of the caller, Hijri text; used once)'),
    ('P_MFST_STAT', ':PARAMETER.P_MFST_STAT (stage of the caller\'s manifest: <= 1 -> 18-810)'),
    ('P_MOSAFANEH', ':PARAMETER.P_MOSAFANEH (transshipment menu entry: 1 = manifests with a BL in the transshipment yard, '
                    'X-ray transfer items; set by the navigation link)'),
]
USERS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'
PK = 'P_PAGE_PK => :P0_PAGE_PK'

# shared LOVs (spec 6): name, LOV_APX call, list columns (None = Select List / Display Only), source
REF_CODES = [   # CGDV$POPULATE_DYNAMIC_LISTS (CG_REF_CODES domains)
    ('LOV_BL_TYPES', 'BL_TYPES', 'VSSL_BLS.VB_TYPE'),
    ('LOV_SHPMT_TYPE', 'SHPMT_TYPE', 'VSSL_BLS.SHPMT_TYPE_CD'),
    ('LOV_OIL_UNLD_STAT', 'OIL_UNLD_STAT', 'VSSL_BLS.OIL_UNLD_PORT_STA'),
    ('LOV_YES_NO', 'YES_NO', 'VSSL_BLS.XRAY_PLC_TRANSFER / SUSP_GOV_FLAG'),
    ('LOV_INSPCT_REASONS', 'INSPCT_REASONS', 'VSSL_BLS.DSP_INSPCT_REASONS / VSSL_CNTNRS.INSPCT_REASONS_CD'),
    ('LOV_STRG_LOC', 'STRG_LOC', 'STRG_LOC_CD of VSSL_BLS / VSSL_CNTNRS / VSSL_BL_ITEMS'),
    ('LOV_PNLTY_STATUS', 'PNLTY_STATUS', 'VSSL_BLS.PNLTY_STA'),
    ('LOV_BL_STAGES', 'BL_STAGES', 'VSSL_BLS.BL_STG_CD'),
    ('LOV_BL_STATUS', 'BL_STATUS', 'VSSL_BLS.BL_STA_CD'),
    ('LOV_CNTNR_SHPMT_TYPE', 'CNTNR_SHPMT_TYPE', 'VSSL_CNTNRS.SHPMT_TYPE_CD'),
    ('LOV_TABALE_STA', 'TABALE_STA', 'VSSL_CNTNRS.TABALE_STA_CD'),
    ('LOV_DANGER_STATUS', 'DANGER_STATUS', 'VSSL_BL_ITEMS.DANGER_STA_CD'),
    ('LOV_BL_ITEM_STATUS', 'BL_ITEM_STATUS', 'VSSL_BL_ITEMS.ITEM_STA_CD'),
]
LOVS = [(n, lov_apx.call('REFERENCE_CODES', P_DOMAIN=d), None, 'CGDV$POPULATE_DYNAMIC_LISTS %s (CG_REF_CODES %s)' % (s, d))
        for n, d, s in REF_CODES] + [
    ('LOV_FRAME_AGNTS', lov_apx.call('LOV_FRAME_AGNTS', P_MANIFEST_ITEM='P0_PAGE_PK'),
     [('D', 'رقم الوكيل', 'NUMBER'), ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2')],
     'PU CALL_AGNTS_LOV -> LOV form LOV_FRAME_AGNTS (agents of the frames of the manifest)'),
    ('LOV_BL_OWNERS', lov_apx.call('LOV_BL_OWNERS', P_MANIFEST_ITEM='P0_PAGE_PK'),
     [('D', 'رقم المالك', 'NUMBER'), ('OWNER_NAME', 'اسم المالك', 'VARCHAR2'), ('IMPR_NBR', 'المستورد', 'NUMBER')],
     'PU SHOW_BL_OWNERS -> LOV form LOV_BL_OWNERS (owners of the manifest)'),
    ('LOV_VSSL_CNTNRS', lov_apx.call('LOV_VSSL_CNTNRS', P_MANIFEST_ITEM='P0_PAGE_PK'),
     [('D', 'مسلسل الحاوية', 'NUMBER'), ('CNTNR_MRK', 'العلامة المميزة', 'VARCHAR2'), ('CNTNR_TYPE', 'نوعها', 'VARCHAR2'),
      ('SHPG_AGNT_NBR', 'الوكيل', 'NUMBER')],
     'VSSL_BL_ITEMS.CNTNR_SEQ CGFK$VSSL_BL_ITEMS_CNTNR_SEQ / CALL_MULTI_CNTNR_LOV (containers of the manifest)'),
    ('LOV_OIL_BUYERS', lov_apx.call('LOV_OIL_BUYERS', P_PORT_ITEM='P212002_PORT_CD'),
     [('D', 'رقم المشتري', 'NUMBER'), ('BUYER_ARBC_NAME', 'اسم المشتري', 'VARCHAR2'), ('BUYER_ENG_NAME', 'انجليزي', 'VARCHAR2')],
     'VSSL_BLS.BUYER_NBR.KEY-LISTVAL -> LOV form LOV_OIL_BUYERS (P_PORT_CD, P_STATUS 1)'),
    ('LOV_CNTNR_TYPES', lov_apx.call('LOV_CNTNR_TYPES'),
     [('D', 'رمز النوع', 'NUMBER'), ('CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2'), ('MIN_TARE_WGT', 'الوزن الفارغ', 'NUMBER')],
     'VSSL_CNTNRS.CNTNR_TYPE_CD.KEY-LISTVAL -> LOV form LOV_CNTNR_TYPES'),
    ('LOV_SEA_GOODS_TYPES', lov_apx.call('LOV_SEA_GOODS_TYPES'),
     [('D', 'رمز النوع', 'NUMBER'), ('GDS_TYPE_DESC', 'نوع البضاعة', 'VARCHAR2')],
     'VSSL_BL_ITEMS.GDS_TYPE_CD (CGFK$VSSL_BL_ITEMS_GDS_TYPE_CD)'),
    ('LOV_PKG_TYPES', lov_apx.call('LOV_PKG_TYPES'),
     [('D', 'رمز الطرد', 'NUMBER'), ('PKG_TYPE_DESC', 'نوع الطرد', 'VARCHAR2')],
     'VSSL_BL_ITEMS.PKG_TYPE_CD (CGFK$VSSL_BL_ITEMS_PKG_TYPE_CD)'),
    ('LOV_BL_FRGN_PORTS', lov_apx.call('SEA_FOREIGN_PORTS', P_COUNTRY_ITEM='P212002_CTRY_CD'),
     [('D', 'رمز الميناء', 'VARCHAR2'), ('PORT_ENG_NAME', 'اسم الميناء', 'VARCHAR2'), ('PORT_ARBC_NAME', 'الاسم العربي', 'VARCHAR2'),
      ('CTRY_CD', 'الدولة', 'NUMBER')],
     'VSSL_BLS.FRGN_PORT_CD.KEY-LISTVAL -> PU CALL_FRGN_PORTS_LOV (LOV form LOV_SEA_FRGN_PORTS, country CTRY_CD)'),
    ('LOV_OWNER_FRGN_PORTS', lov_apx.call('SEA_FOREIGN_PORTS', P_COUNTRY_ITEM='P212005_FP_CTRY_CD'),
     [('D', 'رمز الميناء', 'VARCHAR2'), ('PORT_ENG_NAME', 'اسم الميناء', 'VARCHAR2'), ('PORT_ARBC_NAME', 'الاسم العربي', 'VARCHAR2'),
      ('CTRY_CD', 'الدولة', 'NUMBER')],
     'BL_OWNER.FP_PORT_CD.KEY-LISTVAL -> PU CALL_FRGN_PORTS_LOV (LOV form LOV_SEA_FRGN_PORTS, country FP_CTRY_CD)'),
    ('LOV_OPEN_MANIFESTS', lov_apx.call('VESSEL_MANIFESTS', P_PORT_ITEM='P212002_TARGET_PORT_CD', P_OPEN_ONLY='Y',
                                        P_MFST_TYPE_ITEM='P212002_TARGET_MFST_TYPE'),
     [('D', 'المانفيست', 'VARCHAR2'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('SHIP_CD', 'رمز الباخرة', 'NUMBER'), ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2')],
     'PU CALL_VSSL_MNFST_LOV(port, type, 1) -> LOV form LOV_VSSL_MFSTS P_OPEN_ONLY (TRNFR_BL_TO_ANTHR_MFST, RE_EXPORT_BILL)'),
    ('LOV_MULTI_CNTNRS', lov_apx.call('LOV_MULTI_CNTNRS', P_MANIFEST_ITEM='P0_PAGE_PK', P_BL_SEQ_ITEM='P212004_CURRENT_BL_SEQ',
                                      P_ITEM_WT_ITEM='P212004_ACTL_WGT'),
     None, 'PU CALL_MULTI_CNTNR_LOV -> LOV form LOV_MULTI_CNTNRS (CD50_INSRT_CNTNRS_GRP; Checkbox Group)'),
    ('LOV_MULTI_BL_ITEMS', lov_apx.call('LOV_MULTI_BL_ITEMS', P_MANIFEST_ITEM='P0_PAGE_PK', P_BL_SEQ_ITEM='P212002_BL_SEQ'),
     None, 'PU CALL_MULTI_BL_ITEMS_LOV -> LOV form LOV_MULTI_BL_ITEMS (BL_DECOMP / BL_PARTATIONS; Checkbox Group)'),
    ('LOV_OWNER_CITIES', lov_apx.call('CITIES', P_COUNTRY_ITEM='P212005_FP_CTRY_CD'),
     [('D', 'رمز المدينة', 'NUMBER'), ('CITY_ARB_NAME', 'اسم المدينة', 'VARCHAR2')],
     'BL_OWNER.CITY_CD.KEY-LISTVAL (CGFK$BL_OWNER_CITY_CD, cities of FP_CTRY_CD)'),
    # Forms v19 (2026-12-23): last in the list so the ids of the older LOVs stay the same
    ('LOV_ENDORSEMENT_STATS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='ENDORSEMENT_STATS'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS VSSL_BLS.ENDORSEMENT (CG_REF_CODES ENDORSEMENT_STATS, Forms v19)'),
]
REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_COUNTRIES', 'LOV_IMPR', 'LOV_PORT_CONTRACTORS', 'LOV_MFST_TYPES', 'LOV_MFST_STATUS',
               'LOV_EDI_STAUS_CODES']
MESSAGES = [   # ON-ERROR texts of the constraints (MSGGETTEXT = CIC_AMSG mess_list) - f345 apex_error_handler
    ('VB_VM_FK', 'رقم المانفيست غير صحيح', 'VSSL_BLS.ON-ERROR (ORA-02291)'),
    ('VB_SHAG_FK', 'لا يوجد وكيل شحن مسجل بهذا الرقم', 'VSSL_BLS.ON-ERROR (ORA-02291)'),
    ('VB_SDP_FK', 'لا يوجد جمرك بهذا الرمز', 'VSSL_BLS.ON-ERROR (ORA-02291)'),
    ('VB_OBYR_FK', 'لم يمكن الوصول الى المشتري مسجل بهذا الرقم', 'VSSL_BLS.ON-ERROR (ORA-02291)'),
    ('VB_MPC_FK', cic_amsg.msg_get_text(13, 'This <p1> does not exist', 'متعهد التفريغ'), 'VSSL_BLS.ON-ERROR (ORA-02291, MSGGETTEXT 13)'),
    ('VB_FP_FK', 'لا يوجد ميناء شحن خارجي بهذا الرمز', 'VSSL_BLS.ON-ERROR (ORA-02291)'),
    ('VB_DCLTN_FK', 'لا يوجد بيان استيراد بهذا الرقم', 'VSSL_BLS.ON-ERROR (ORA-02291)'),
    ('VB_BO_FK', 'لا يوجد مالك بوليصة بهذا الرقم ضمن المانفيست الحالي', 'VSSL_BLS.ON-ERROR (ORA-02291)'),
    ('VB_SD_FK', 'لا يوجد بيان إحصائي بهذا الرقم', 'VSSL_BLS.ON-ERROR (ORA-02291)'),
    ('VC_VM_FK', 'لا يوجد مانفيست بهذا الرقم في هذا التاريخ', 'VSSL_CNTNRS.ON-ERROR (ORA-02291)'),
    ('VC_SHAG_FK', 'لا يوجد وكيل شحن بهذا الرقم', 'VSSL_CNTNRS.ON-ERROR (ORA-02291)'),
    ('VC_CT_FK', 'لا يوجد نوع حاوية بهذا الرمز', 'VSSL_CNTNRS.ON-ERROR (ORA-02291)'),
    ('VBI_VC_FK', 'لا يوجد حاوية بهذا المسلسل', 'VSSL_BL_ITEMS.ON-ERROR (ORA-02291)'),
    ('VBI_VB_FK', 'لا يوجد بوليصة بهذا الرقم', 'VSSL_BL_ITEMS.ON-ERROR (ORA-02291)'),
    ('VBI_SGT_FK', 'لا يوجد نوع بضاعة بهذا الرمز', 'VSSL_BL_ITEMS.ON-ERROR (ORA-02291)'),
    ('VBI_PT_FK', 'لا يوجد وحدة تعبئة بهذا الرمز', 'VSSL_BL_ITEMS.ON-ERROR (ORA-02291)'),
    ('BO_IMP_FK', cic_amsg.msg_get_text(13, 'This <p1> does not exist', 'المستــــــورد'), 'BL_OWNER.ON-ERROR (ORA-02291, MSGGETTEXT 13)'),
    ('BO_FP_FK', cic_amsg.msg_get_text(13, 'This <p1> does not exist', 'بلــد التسليـم,ميناء التسليم'), 'BL_OWNER.ON-ERROR (ORA-02291, MSGGETTEXT 13)'),
    ('BO_CT_FK', 'لا يوجد مدينة بهذا الرقم', 'BL_OWNER.ON-ERROR (ORA-02291)'),
    ('SDO_BO_FK', cic_amsg.msg_get_text(5, 'Cannot delete <p1> while dependent <p2> exists', 'مالك البوليصة', 'اذن التسليم'),
     'BL_OWNER.ON-ERROR (ORA-02292, MSGGETTEXT 5)'),
    ('DSD_BO_FK', cic_amsg.msg_get_text(5, 'Cannot delete <p1> while dependent <p2> exists', 'مالك البوليصة', 'اذن التسليم'),
     'BL_OWNER.ON-ERROR (ORA-02292, MSGGETTEXT 5)'),
]
DECIMAL_ITEMS = ('BL_TOT_KG_WGT', 'TONS_QTY', 'BARRELS_QTY', 'CNCNTRTN_LVL', 'ACTL_TARE_WT', 'GOODS_WT', 'REGSTRD_WT',
                 'ACTL_WGT')   # weights / quantities with decimals: no number_only (SPSS1300 rule)


# ----------------------------------------------------------------------------- page 2120 (header + lists)
R_FORM, R_ACTIONS, R_MTABS = '2120:plug:VSSL_MFSTS', '2120:plug:DETAILS_ACTIONS', '2120:plug:CG$M_TAB_1'
RECORD = ':P0_PAGE_PK IS NOT NULL'
EXPORT_TYPES = (2, 3, 5)
# items in canvas order: region, name, column, type, label, data type, newline, span, extra
HEADER_ITEMS = [
    (R_FORM, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(lov='LOV_SD_PORTS', maxlen=4, read_only=RECORD + ' OR NVL(:P_CURR_PORT_CD, 0) <> 34',
          src='VSSL_MFSTS.PORT_CD (CGSO$CHAR_ARB_DO Required; INIT_REC: the user\'s port, entrable for port 34 only)')),
    (R_FORM, 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 3,
     dict(src='VSSL_MFSTS.PORT_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_MFSTS_VM_SDP_FK / INIT_REC)')),
    (R_FORM, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_DISPLAY_ONLY', 'نوع المانفيست', 'NUMBER', False, 3,
     dict(default='1', lov='LOV_MFST_TYPES', send=True,
          src='VSSL_MFSTS.MFST_TYPE (CGSO$COMBO, CG_REF_CODES MFST_TYPES, not entrable - INIT_FORM; INIT_REC := P_MFST_TYPE)')),
    (R_FORM, 'MFST_NBR', 'MFST_NBR', 'NATIVE_NUMBER_FIELD', 'رقم المانفيست', 'NUMBER', True, 2,
     dict(maxlen=7, read_only=RECORD,
          src='VSSL_MFSTS.MFST_NBR (CGSO$NUMBER; KEY-NEXT-ITEM queries the manifest; LOV button MFST_LOV_BUT -> LOV_VSSL_MFSTS)')),
    (R_FORM, 'MFST_DT', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ المانفيست', 'DATE', False, 2,
     dict(mask='&P2120_HIJRI_DATE_FORMAT.', send=True,
          src='VSSL_MFSTS.MFST_DT (CGSO$HDATE_ARB Required, Hijri; KEY-NEXT-ITEM / SHOW_MFST_LOV choose the date)')),
    (R_FORM, 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_DISPLAY_ONLY', 'الوكيل الملاحي', 'NUMBER', True, 2,
     dict(send=True, src='VSSL_MFSTS.SHPG_AGNT_NBR (CGSO$CHAR_ARB_DO Required, display only)')),
    (R_FORM, 'AGNT_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الوكيل', None, False, 4,
     dict(src='VSSL_MFSTS.AGNT_ARBC_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK)')),
    (R_FORM, 'SHIP_CD', 'SHIP_CD', 'NATIVE_DISPLAY_ONLY', 'الباخرة', 'NUMBER', True, 2,
     dict(send=True, src='VSSL_MFSTS.SHIP_CD (CGSO$CHAR_ARB_DO, display only)')),
    (R_FORM, 'L_SHP_VSSL_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الباخرة', None, False, 4,
     dict(src='VSSL_MFSTS.L_SHP_VSSL_ARBC_NAME (non-database; POST-QUERY CGFK$QRY_VSSL_MFSTS_VM_SHP_FK)')),
]
HEADER_HIDDEN = [   # name, column, data type, value protected, default, source
    ('ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_MFSTS ROWID (Form region primary key, = P0_PAGE_PK)'),
    ('MFST_STG_CD', 'MFST_STG_CD', 'NUMBER', 'Y', None, 'VSSL_MFSTS.MFST_STG_CD (not displayed; CGSO$COMBO_MD MFST_STATUS)'),
    ('L_SHP_NTLY_CTRY_CD', None, None, 'Y', None, 'VSSL_MFSTS.L_SHP_NTLY_CTRY_CD (non-database, not displayed; POST-QUERY)'),
    ('MFST_EXISTS', None, None, 'N', 'N',
     'MFST_NBR.KEY-NEXT-ITEM: Y = one manifest with the typed number, M = several (search page 212001); default N '
     '(user rule 2026-11-26: tested by the Submit action of DA MFST_NBR WHEN-VALIDATE-ITEM)'),
    ('FRAME_CNTNRS', None, None, 'Y', '0', 'PRE-RECORD CHECK_MFST_CNTNRS: SUM(MFST_FRAMES.AGNT_TOT_CNTNRS) (containers tab)'),
    ('DETAILS_INSERT', None, None, 'Y', 'N',
     'detail blocks insert rule of the manifest (P_PORT_TYPE 2, EDI manifest of an agent user) - add buttons'),
    ('BL_SEQ', None, None, 'N', None,
     ':VSSL_BLS.BL_SEQ of the current BL record = BL row selected in the grid (DA VSSL_BLS SELECTION CHANGE; items grid, '
     'dialogs 212003 - 212005)'),
    ('CALL_URL', None, None, 'N', None, 'URL of the dialog of an add button (FOS SPSS2120.OPEN_DIALOG; set by Ajax)'),
    ('FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    ('FUNCTION_PENDING', None, None, 'N', None, 'support function waiting for the SUPPORT_ENTRY dialog 9001 (CHOSEN_DIALOG)'),
    ('FUNCTION_MESSAGE', None, None, 'N', None, 'INFORMATION text of the function (success message of EXECUTE-FUNCTION)'),
    ('CONFIRM_TEXT', None, None, 'N', None, 'CONFIRM question of the function (STR.DISPALERT / DISPARBMSG CONFIRM)'),
    ('CALL_TARGET', None, None, 'N', None, 'how to open P2120_CALL_URL (SUBMIT / REDIRECT / _blank / SUPPORT / NONE)'),
    ('CNTNR_SEQ', None, None, 'N', None, ':VSSL_CNTNRS.CNTNR_SEQ of the current container = row selected in the containers grid'),
    ('ITEM_BL_SEQ', None, None, 'N', None, ':VSSL_BL_ITEMS.BL_SEQ of the current item = row selected in the items grid'),
    ('ITEM_SEQ', None, None, 'N', None, ':VSSL_BL_ITEMS.ITEM_SEQ of the current item'),
    ('OWNER_NBR', None, None, 'N', None, ':BL_OWNER.OWNER_NBR of the current owner = row selected in the owners grid'),
    ('CURRENT_BLOCK', None, None, 'N', 'VSSL_BLS',
     'block of the cursor (GET_ITEM_PROPERTY(:PARAMETER.P_CURRENT_ITEM, BLOCK_NAME) / topmost tab) = grid clicked last'),
    ('MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID'),
    ('HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    ('HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]
MASTER = ("x.port_cd = :P2120_PORT_CD AND x.mfst_type = :P2120_MFST_TYPE AND x.mfst_nbr = :P2120_MFST_NBR\n"
          "   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2120_MFST_DT)")
KEYS_SUBMIT = 'P2120_PORT_CD,P2120_MFST_TYPE,P2120_MFST_NBR,P2120_MFST_DT'
def meaning(alias, domain, column):
    return ("%s.rv_domain (+) = '%s' AND %s.rv_low_value (+) = TO_CHAR(%s)" % (alias, domain, alias, column))
def link(page):
    return 'f?p=&APP_ID.:%d:&SESSION.::&DEBUG.:%d:P%d_ROW_ID:&ROW_ID.' % (page, page, page)
GRIDS = [
    dict(key='2120:plug:VSSL_BLS', block='VSSL_BLS', title='البوالص', seq=10, page=PG_BLS, uid='212000000110',
         display=':P2120_MFST_TYPE <> 5',
         src='SPSS2120.VSSL_BLS (tab page CG$M_TAB_1_PAGE_1; single-record block - list + dialog 212002; hidden for type 5 - '
             'SETUP_MNSFT_TYPE)',
         sql='\n'.join([
             '-- block VSSL_BLS of the manifest (copy-value-from VSSL_MFSTS), ORDER BY BL_SEQ; POST-QUERY names.',
             "SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,   -- URL-safe for the dialog link",
             '       x.bl_seq, x.bl_nbr, typ.rv_meaning AS vb_type_name, x.shpg_agnt_nbr, shag.agnt_arbc_name,',
             '       NVL(bo.owner_name, bo.owner_eng_name) AS ownr_nm, x.bl_shpmt_gnrl_desc, sht.rv_meaning AS shpmt_type_name,',
             '       x.bl_tot_items, x.bl_cntnrs_qty, x.bl_tot_kg_wgt, pst.rv_meaning AS pnlty_sta_name,',
             '       stg.rv_meaning AS bl_stg_name, sta.rv_meaning AS bl_sta_name',
             '  FROM vssl_bls x, shpg_agnts shag, bl_owners bo, cg_ref_codes typ, cg_ref_codes sht, cg_ref_codes pst,',
             '       cg_ref_codes stg, cg_ref_codes sta',
             ' WHERE ' + MASTER,
             '   AND shag.shpg_agnt_nbr (+) = x.shpg_agnt_nbr',
             '   AND bo.port_cd (+) = x.port_cd AND bo.mfst_type (+) = x.mfst_type AND bo.mfst_nbr (+) = x.mfst_nbr',
             '   AND bo.mfst_dt (+) = x.mfst_dt AND bo.owner_nbr (+) = x.owner_nbr',
             '   AND ' + meaning('typ', 'BL_TYPES', 'x.vb_type'),
             '   AND ' + meaning('sht', 'SHPMT_TYPE', 'x.shpmt_type_cd'),
             '   AND ' + meaning('pst', 'PNLTY_STATUS', 'x.pnlty_sta'),
             '   AND ' + meaning('stg', 'BL_STAGES', 'x.bl_stg_cd'),
             '   AND ' + meaning('sta', 'BL_STATUS', 'x.bl_sta_cd'),
             ' ORDER BY x.bl_seq']),
         items=KEYS_SUBMIT,
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('BL_SEQ', 'المسلسل', 'NUMBER', 'link'),
               ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2', 'text'), ('VB_TYPE_NAME', 'نوعها', 'VARCHAR2', 'text'),
               ('SHPG_AGNT_NBR', 'وكيل الشحن', 'NUMBER', 'text'), ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2', 'text'),
               ('OWNR_NM', 'المالك', 'VARCHAR2', 'text'), ('BL_SHPMT_GNRL_DESC', 'الوصف', 'VARCHAR2', 'text'),
               ('SHPMT_TYPE_NAME', 'نوع الارسالية', 'VARCHAR2', 'text'), ('BL_TOT_ITEMS', 'عدد الأصناف بالبوليصة', 'NUMBER', 'text'),
               ('BL_CNTNRS_QTY', 'عدد الحاويات للبوليصة', 'NUMBER', 'text'), ('BL_TOT_KG_WGT', 'اجمالي وزن البوليصة', 'NUMBER', 'text'),
               ('PNLTY_STA_NAME', 'نقص / زيادة', 'VARCHAR2', 'text'), ('BL_STG_NAME', 'المرحلة', 'VARCHAR2', 'text'),
               ('BL_STA_NAME', 'الحالة', 'VARCHAR2', 'text')]),
    dict(key='2120:plug:VSSL_CNTNRS', block='VSSL_CNTNRS', title='الحاويات', seq=20, page=PG_CNTNRS, uid='212000000210',
         display=':P2120_MFST_TYPE <> 3 AND (:P2120_FRAME_CNTNRS > 0 OR :P2120_MFST_TYPE = 5)',
         src='SPSS2120.VSSL_CNTNRS (tab page CG$M_TAB_1_PAGE_2; list + dialog 212003; hidden for oil and when the frames '
             'have no containers - SETUP_MNSFT_TYPE / CHECK_MFST_CNTNRS)',
         sql='\n'.join([
             '-- block VSSL_CNTNRS of the manifest, ORDER BY CNTNR_SEQ; POST-QUERY names.',
             "SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,",
             '       x.cntnr_seq, x.cntnr_mrk, ct.cntnr_type, x.shpg_agnt_nbr, shag.agnt_arbc_name,',
             '       sht.rv_meaning AS shpmt_type_name, loc.rv_meaning AS strg_loc_name, x.actl_tare_wt, x.goods_wt',
             '  FROM vssl_cntnrs x, cntnr_types ct, shpg_agnts shag, cg_ref_codes sht, cg_ref_codes loc',
             ' WHERE ' + MASTER,
             '   AND ct.cntnr_type_cd (+) = x.cntnr_type_cd AND shag.shpg_agnt_nbr (+) = x.shpg_agnt_nbr',
             '   AND ' + meaning('sht', 'CNTNR_SHPMT_TYPE', 'x.shpmt_type_cd'),
             '   AND ' + meaning('loc', 'STRG_LOC', 'x.strg_loc_cd'),
             ' ORDER BY x.cntnr_seq']),
         items=KEYS_SUBMIT + ',P2120_FRAME_CNTNRS',
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('CNTNR_SEQ', 'مسلسل الحاوية', 'NUMBER', 'link'),
               ('CNTNR_MRK', 'العلامة المميزة', 'VARCHAR2', 'text'), ('CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2', 'text'),
               ('SHPG_AGNT_NBR', 'وكيل الشحن', 'NUMBER', 'text'), ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2', 'text'),
               ('SHPMT_TYPE_NAME', 'نوع الأرسالية', 'VARCHAR2', 'text'), ('STRG_LOC_NAME', 'التخزين', 'VARCHAR2', 'text'),
               ('ACTL_TARE_WT', 'الوزن الفارغ', 'NUMBER', 'text'), ('GOODS_WT', 'وزن البضاعة', 'NUMBER', 'text')]),
    dict(key='2120:plug:VSSL_BL_ITEMS', block='VSSL_BL_ITEMS', title='الأصناف', seq=30, page=PG_ITEMS, uid='212000000310',
         display=':P2120_MFST_TYPE NOT IN (3, 5)',
         src='SPSS2120.VSSL_BL_ITEMS (tab page CG$M_TAB_1_PAGE_3; items of the current BL - WHERE BL_SEQ = NVL(:VSSL_BLS.BL_SEQ, '
             'BL_SEQ); list + dialog 212004; hidden for types 3 and 5)',
         sql='\n'.join([
             '-- block VSSL_BL_ITEMS: items of the BL selected in the BL grid (all items when none), ORDER BY BL_SEQ, ITEM_SEQ.',
             "SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,",
             '       x.bl_seq, x.item_seq, sgt.gds_type_desc, x.item_gds_desc, pt.pkg_type_desc, x.item_mark, x.cntnr_seq,',
             '       vc.cntnr_mrk, x.regstrd_qty, x.actl_qty, x.regstrd_wt, x.actl_wgt, ist.rv_meaning AS item_sta_name',
             '  FROM vssl_bl_items x, sea_goods_types sgt, pkg_types pt, vssl_cntnrs vc, cg_ref_codes ist',
             ' WHERE ' + MASTER,
             '   AND x.bl_seq = NVL(:P2120_BL_SEQ, x.bl_seq)',
             '   AND sgt.gds_type_cd (+) = x.gds_type_cd AND pt.pkg_type_cd (+) = x.pkg_type_cd',
             '   AND vc.port_cd (+) = x.port_cd AND vc.mfst_type (+) = x.mfst_type AND vc.mfst_nbr (+) = x.mfst_nbr',
             '   AND vc.mfst_dt (+) = x.mfst_dt AND vc.cntnr_seq (+) = x.cntnr_seq',
             '   AND ' + meaning('ist', 'BL_ITEM_STATUS', 'x.item_sta_cd'),
             ' ORDER BY x.bl_seq, x.item_seq']),
         items=KEYS_SUBMIT + ',P2120_BL_SEQ',
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('BL_SEQ', 'مسلسل البوليصة', 'NUMBER', 'text'),
               ('ITEM_SEQ', 'المسلسل', 'NUMBER', 'link'), ('GDS_TYPE_DESC', 'نوع البضاعة', 'VARCHAR2', 'text'),
               ('ITEM_GDS_DESC', 'الوصف', 'VARCHAR2', 'text'), ('PKG_TYPE_DESC', 'نوع الطرد', 'VARCHAR2', 'text'),
               ('ITEM_MARK', 'علامة/شاسيه', 'VARCHAR2', 'text'), ('CNTNR_SEQ', 'حاوية', 'NUMBER', 'text'),
               ('CNTNR_MRK', 'علامة الحاوية', 'VARCHAR2', 'text'), ('REGSTRD_QTY', 'كمية مسجلة', 'NUMBER', 'text'),
               ('ACTL_QTY', 'كمية فعلية', 'NUMBER', 'text'), ('REGSTRD_WT', 'وزن مسجل', 'NUMBER', 'text'),
               ('ACTL_WGT', 'الوزن الفعلي', 'NUMBER', 'text'), ('ITEM_STA_NAME', 'حالة الصنف', 'VARCHAR2', 'text')]),
    dict(key='2120:plug:BL_OWNER', block='BL_OWNER', title='المالك', seq=40, page=PG_OWNER, uid='212000000410',
         display=':P2120_MFST_TYPE NOT IN (3, 5)',
         src='SPSS2120.BL_OWNER (base table BL_OWNERS, tab page CG$M_TAB_1_PAGE_4; list + dialog 212005; hidden for types 3, 5)',
         sql='\n'.join([
             '-- block BL_OWNER (BL_OWNERS) of the manifest, ORDER BY OWNER_NBR; POST-QUERY names.',
             "SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,",
             '       x.owner_nbr, x.owner_name, x.owner_eng_name, x.impr_nbr, imp.arbc_impr_name, ctry.crty_arbc_name,',
             '       x.fp_port_cd, ct.city_arb_name, x.tel_nbr',
             '  FROM bl_owners x, importers imp, countries ctry, cities ct',
             ' WHERE ' + MASTER,
             '   AND imp.port_cd (+) = x.port_cd AND imp.impr_nbr (+) = x.impr_nbr AND ctry.ctry_cd (+) = x.fp_ctry_cd',
             '   AND ct.ctry_cd (+) = x.ctry_cd AND ct.city_cd (+) = x.city_cd',
             ' ORDER BY x.owner_nbr']),
         items=KEYS_SUBMIT,
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('OWNER_NBR', 'رقم المالك', 'NUMBER', 'link'),
               ('OWNER_NAME', 'اسم المالك', 'VARCHAR2', 'text'), ('OWNER_ENG_NAME', 'اسمه في EDI', 'VARCHAR2', 'text'),
               ('IMPR_NBR', 'المستورد', 'NUMBER', 'text'), ('ARBC_IMPR_NAME', 'اسم المستورد', 'VARCHAR2', 'text'),
               ('CRTY_ARBC_NAME', 'بلد التسليم', 'VARCHAR2', 'text'), ('FP_PORT_CD', 'ميناء التسليم', 'VARCHAR2', 'text'),
               ('CITY_ARB_NAME', 'مدينة العنوان', 'VARCHAR2', 'text'), ('TEL_NBR', 'رقم الهاتف', 'VARCHAR2', 'text')]),
]
ADD_BUTTONS = [   # button, label, icon, block, condition, source
    ('ADD_VSSL_BLS', 'إضافة بوليصة', 'fa-file-text-o', 'VSSL_BLS', ':P2120_MFST_TYPE <> 5',
     'CREATE_RECORD in block VSSL_BLS (tab البوالص)'),
    ('ADD_VSSL_CNTNRS', 'إضافة حاوية', 'fa-cube', 'VSSL_CNTNRS',
     ':P2120_MFST_TYPE <> 3 AND (:P2120_FRAME_CNTNRS > 0 OR :P2120_MFST_TYPE = 5)', 'CREATE_RECORD in block VSSL_CNTNRS'),
    ('ADD_VSSL_BL_ITEMS', 'إضافة صنف للبوليصة المختارة', 'fa-list', 'VSSL_BL_ITEMS', ':P2120_MFST_TYPE NOT IN (3, 5)',
     'CREATE_RECORD in block VSSL_BL_ITEMS (items of the current BL)'),
    ('ADD_BL_OWNER', 'إضافة مالك', 'fa-user-plus', 'BL_OWNER', ':P2120_MFST_TYPE NOT IN (3, 5)',
     'CREATE_RECORD in block BL_OWNER'),
]
SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).',
    '-- Block VSSL_MFSTS WHERE: MFST_TYPE of the menu, MFST_STG_CD <> 1, P_MOSAFANEH (as SPSS2120.PRE_QUERY); LOV form',
    '-- LOV_VSSL_MFSTS of SHOW_MFST_LOV (ORDER BY MFST_DT DESC, MFST_NBR DESC).',
    '-- No ORDER BY and no grid sorting: the sort over every manifest took too long (user request 2026-11-30, SPSS2110).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vm.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               vm.mfst_nbr, FORMS_APX.HIJRI_TEXT(vm.mfst_dt) AS mfst_dt, vm.port_cd, vm.shpg_agnt_nbr,',
    '               shag.agnt_arbc_name, vm.ship_cd, shp.vssl_arbc_name, stg.rv_meaning AS mfst_stg_name',
    '          FROM vssl_mfsts vm, shpg_agnts shag, ships shp, cg_ref_codes stg',
    '         WHERE vm.mfst_type = NVL(:P_MFST_TYPE, vm.mfst_type)',
    '           AND vm.mfst_stg_cd <> 1',
    '           -- same filters as page 2120 (SPSS2120.PRE_QUERY, 2026-12-23): block WHERE P_MOSAFANEH (Forms subquery',
    '           -- kept as written) and SHOW_MFST_LOV VALIDE_REC (customs user 2 not stage 1, agent 3 not 1 / 4 / 6)',
    '           AND (NVL(:P_MOSAFANEH, 0) = 0 OR EXISTS (SELECT 1 FROM vssl_bls vb WHERE vb.strg_loc_cd = 3))',
    '           AND NOT (NVL(:V_USR_TYPE, 0) = 3 AND vm.mfst_stg_cd IN (4, 6))',
    '           AND shag.shpg_agnt_nbr (+) = vm.shpg_agnt_nbr',
    '           AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd',
    "           AND stg.rv_domain (+) = 'MFST_STATUS' AND stg.rv_low_value (+) = TO_CHAR(vm.mfst_stg_cd)) x",
    " WHERE (:P212001_SEARCH IS NULL OR INSTR(UPPER(x.mfst_nbr || '|' || x.mfst_dt || '|' || x.port_cd || '|' ||",
    "                   x.shpg_agnt_nbr || '|' || x.agnt_arbc_name || '|' || x.ship_cd || '|' || x.vssl_arbc_name || '|' ||",
    "                   x.mfst_stg_name), UPPER(TRIM(:P212001_SEARCH))) > 0)"])
SEARCH_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'link'),
    ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'), ('PORT_CD', 'الجمرك', 'NUMBER', 'text'),
    ('SHPG_AGNT_NBR', 'الوكيل', 'NUMBER', 'text'), ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2', 'text'),
    ('SHIP_CD', 'الباخرة', 'NUMBER', 'text'), ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2', 'text'),
    ('MFST_STG_NAME', 'حالة المانفيست', 'VARCHAR2', 'text')]

# ----------------------------------------------------------------------------- dialogs 212002 - 212005
def ro(pg, *flags, extra=None):
    """Read Only condition of a dialog item: the record may not be inserted / updated (WHEN-NEW-RECORD-INSTANCE flags),
       or a MAKE_FIELD_ENTRABLE(FALSE) flag of the item is Y"""
    p = 'P%d_' % pg
    parts = ["(:%sROW_ID IS NULL AND :%sINSERT_ALLOWED = 'N')" % (p, p), "(:%sROW_ID IS NOT NULL AND :%sUPDATE_ALLOWED = 'N')" % (p, p)]
    parts += ["NVL(:%s%s, 'N') = 'Y'" % (p, f) for f in flags]
    if extra:
        parts.append(extra)
    return ' OR '.join(parts)
NOT_EXPORT = lambda pg: ':P%d_MFST_TYPE NOT IN (2, 3, 5)' % pg
def context_items(pg, region):
    """the manifest keys of the detail row (Designer copy-value-from VSSL_MFSTS.*): readonly Form columns"""
    return [
        (region, 'PORT_CD', 'PORT_CD', 'NATIVE_DISPLAY_ONLY', 'رمز الجمرك', 'NUMBER', True, 2,
         dict(send=True, src='PORT_CD (not displayed in Forms; copy-value-from VSSL_MFSTS.PORT_CD)')),
        (region, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_DISPLAY_ONLY', 'نوع المانفيست', 'NUMBER', False, 3,
         dict(default='1', lov='LOV_MFST_TYPES', send=True, src='MFST_TYPE (copy-value-from VSSL_MFSTS.MFST_TYPE)')),
        (region, 'MFST_NBR', 'MFST_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم المانفيست', 'NUMBER', False, 2,
         dict(send=True, src='MFST_NBR (copy-value-from VSSL_MFSTS.MFST_NBR)')),
        (region, 'MFST_DT', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ المانفيست', 'DATE', False, 2,
         dict(send=True, mask='&P%d_HIJRI_DATE_FORMAT.' % pg, src='MFST_DT (copy-value-from VSSL_MFSTS.MFST_DT, Hijri)')),
    ]
def flags(*names):
    return [(n, None, None, 'Y', None, 'WHEN-NEW-RECORD-INSTANCE flag (Y / N) - Read Only / button conditions') for n in names]
COMMON_HIDDEN = [
    ('ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'ROWID of the row (Form region primary key; URL-safe in the grid link)'),
    ('HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
    ('DELETE_CONFIRM', None, None, 'Y', None, 'text of the DELETE confirmation (FORM.KEY-DELREC / block KEY-DELREC)'),
    ('MESSAGE', None, None, 'N', None, 'information text of a PRE-* member (STR.DISPALERT INFORMATION) - success message'),
]
CURRENT_BL = [('CURRENT_BL_SEQ', None, None, 'Y', None, ':VSSL_BLS.BL_SEQ of the current BL = P2120_BL_SEQ (Before Header)')]

B, C, I, O = PG_BLS, PG_CNTNRS, PG_ITEMS, PG_OWNER
XRAY_SHOWN = ":P212002_XRAY_VISIBLE = 'Y' OR :P212002_CHOSEN_FUN = 'CD_04453'"
INSPCT_SHOWN = ":P212003_INSPCT_VISIBLE = 'Y' OR :P212003_CHOSEN_FUN = 'CD_04453'"
def k(pg, name):
    return '%d:plug:%s' % (pg, name)
BLS_ITEMS = context_items(B, k(B, 'CONTEXT')) + [
    (k(B, 'FORM'), 'BL_SEQ', 'BL_SEQ', 'NATIVE_DISPLAY_ONLY', 'المسلسل', 'NUMBER', True, 2,
     dict(send=True, src='VSSL_BLS.BL_SEQ (CGSO$NUMBER, Update Allowed = false; PRE-INSERT MAX + 1; KEY-LISTVAL LOV_VSSL_BLS = the grid)')),
    (k(B, 'FORM'), 'VB_TYPE', 'VB_TYPE', 'NATIVE_SELECT_LIST', 'نوعها', 'NUMBER', False, 3,
     dict(req=True, lov='LOV_BL_TYPES', lov_null='NO', default='1', tag=LOCK_ATTRIBUTES,
          src='VSSL_BLS.VB_TYPE (CGSO$POP_DO Required, inherited Enabled = false, never enabled: locked; CG_REF_CODES '
              'BL_TYPES, default 1; WHEN-CREATE-RECORD := MFST_TYPE; review 2026-12-10)')),
    (k(B, 'FORM'), 'BL_NBR', 'BL_NBR', 'NATIVE_TEXT_FIELD', 'الرقم الأصلي', 'VARCHAR2', False, 3,
     dict(req=True, maxlen=25, read_only=ro(B), src='VSSL_BLS.BL_NBR (CGSO$CHAR_EN_CAP Required, 25 characters)')),
    (k(B, 'FORM'), 'DECOMP_BLS', None, 'NATIVE_NUMBER_FIELD', 'الفرز', None, False, 2,
     dict(maxlen=3, default='0', read_only='1 = 1',
          display_when=":P212002_DECOMP_VISIBLE = 'Y' OR :P212002_CHOSEN_FUN = 'BL_DECOMP'",
          src='VSSL_BLS.DECOMP_BLS (non-database, default 0; visible for a type 1 BL in correction with several items; '
              'entered for the function BL_DECOMP)')),
    (k(B, 'FORM'), 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_POPUP_LOV', 'وكيل الشحن', 'NUMBER', True, 2,
     dict(lov='LOV_FRAME_AGNTS', maxlen=5, read_only=ro(B, 'AGENT_LOCKED'),
          src='VSSL_BLS.SHPG_AGNT_NBR (CGSO$NUMBER_MD; KEY-LISTVAL CALL_AGNTS_LOV / SEA_SHPMT_CALL_AGNTS_LOV)')),
    (k(B, 'FORM'), 'AGNT_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الوكيل', None, False, 4,
     dict(src='VSSL_BLS.AGNT_ARBC_NAME (non-database; CGFK$QRY_VSSL_BLS_VB_SHAG_FK)')),
    (k(B, 'FORM'), 'BL_SHPR_NAME', 'BL_SHPR_NAME', 'NATIVE_TEXT_FIELD', 'شاحن أجنبي', 'VARCHAR2', True, 4,
     dict(maxlen=50, read_only=ro(B), display_when=NOT_EXPORT(B), src='VSSL_BLS.BL_SHPR_NAME (CGSO$CHAR, hidden for export - SETUP_MNSFT_TYPE)')),
    (k(B, 'FORM'), 'SHPMT_TYPE_CD', 'SHPMT_TYPE_CD', 'NATIVE_SELECT_LIST', 'نوع الارسالية', 'NUMBER', False, 4,
     dict(lov='LOV_SHPMT_TYPE', lov_null='NO', default='1', read_only=ro(B, 'SHPMT_TYPE_LOCKED'), display_when=NOT_EXPORT(B),
          src='VSSL_BLS.SHPMT_TYPE_CD (List Item, CG_REF_CODES SHPMT_TYPE, default 1; fixed once the BL has items)')),
    (k(B, 'FORM'), 'BL_SHPMT_GNRL_DESC', 'BL_SHPMT_GNRL_DESC', 'NATIVE_TEXTAREA', 'الوصف', 'VARCHAR2', True, 8,
     dict(req=True, maxlen=4000, read_only=ro(B), src='VSSL_BLS.BL_SHPMT_GNRL_DESC (CGSO$CHAR_ARB Required; type 3 := بترول)')),
    (k(B, 'FORM'), 'OWNER_NBR', 'OWNER_NBR', 'NATIVE_POPUP_LOV', 'المالك', 'NUMBER', True, 2,
     dict(lov='LOV_BL_OWNERS', maxlen=5, read_only=ro(B), display_when=':P212002_MFST_TYPE <> 3',
          src='VSSL_BLS.OWNER_NBR (CGSO$NUMBER; KEY-LISTVAL SHOW_BL_OWNERS; a new owner is added by PRE-INSERT)')),
    (k(B, 'FORM'), 'OWNR_NM', None, 'NATIVE_TEXT_FIELD', 'اسم المالك', None, False, 4,
     dict(maxlen=200, read_only=ro(B), display_when=':P212002_MFST_TYPE <> 3',
          src='VSSL_BLS.OWNR_NM (non-database CGSO$CHAR_ARB; owner name of BL_OWNERS / of a new owner)')),
    (k(B, 'FORM'), 'IMPR_NBR', None, 'NATIVE_POPUP_LOV', 'رقم المستورد', 'NUMBER', False, 2,
     dict(lov='LOV_IMPR', maxlen=11, read_only=ro(B), display_when=NOT_EXPORT(B),
          src='VSSL_BLS.IMPR_NBR (non-database CGSO$NUM_CD; KEY-LISTVAL LOV form LOV_IMPR; importer of the new owner)')),
    (k(B, 'FORM'), 'ENDORSEMENT', 'ENDORSEMENT', 'NATIVE_SELECT_LIST', 'تجيير', 'NUMBER', False, 2,
     dict(lov='LOV_ENDORSEMENT_STATS', lov_null='NO', default='0', read_only=ro(B, 'ENDORSEMENT_LOCKED'),
          src='VSSL_BLS.ENDORSEMENT (List Item, CG_REF_CODES ENDORSEMENT_STATS since Forms v19, default 0; locked when endorsed and ALLOW_BILL_TRANSFORM = 1 - POST-QUERY)')),
    (k(B, 'FORM'), 'OPERATION_YARD_IN', 'OPERATION_YARD_IN', 'NATIVE_DISPLAY_ONLY', 'وقت تفريغ البوليصة', 'DATE', True, 3,
     dict(send=True, mask=DATETIME_MASK, src='VSSL_BLS.OPERATION_YARD_IN (CGSO$GDATE_ARB, Insert / Update Allowed = false)')),
    (k(B, 'FORM'), 'OPERATION_YARD_OUT', 'OPERATION_YARD_OUT', 'NATIVE_DISPLAY_ONLY', 'وقت الخروج من ساحة المشغل', 'DATE', False, 3,
     dict(send=True, mask=DATETIME_MASK, src='VSSL_BLS.OPERATION_YARD_OUT (CGSO$GDATE_ARB, Insert / Update Allowed = false)')),
    (k(B, 'FORM'), 'XRAY_PLC_TRANSFER', None, 'NATIVE_SELECT_LIST', 'تحويل للأشعة', None, True, 2,
     dict(lov='LOV_YES_NO', lov_null='NO', default='1', read_only=ro(B, 'XRAY_LOCKED'), display_when=XRAY_SHOWN,
          src='VSSL_BLS.XRAY_PLC_TRANSFER (non-database, YES_NO, default 1; DO_SET_2_COLS; used by the X-ray functions - phase 2)')),
    (k(B, 'FORM'), 'DSP_INSPCT_REASONS', None, 'NATIVE_SELECT_LIST', 'سبب التحويل', None, False, 3,
     dict(lov='LOV_INSPCT_REASONS', lov_null='NO', default='1', read_only=ro(B, 'XRAY_LOCKED'),
          display_when=XRAY_SHOWN, src='VSSL_BLS.DSP_INSPCT_REASONS (non-database, INSPCT_REASONS, default 1)')),
    (k(B, 'FORM'), 'BILL_INSPCT_REASONS', None, 'NATIVE_TEXT_FIELD', 'تفاصيل سبب التحويل', None, False, 3,
     dict(maxlen=240, read_only=ro(B, 'XRAY_LOCKED'), display_when=XRAY_SHOWN,
          src='VSSL_BLS.BILL_INSPCT_REASONS (non-database CGSO$CHAR, no prompt in Forms - APEX label)')),
    (k(B, 'FORM'), 'SUSP_GOV_FLAG', None, 'NATIVE_DISPLAY_ONLY', 'حوكمة', None, True, 2,
     dict(default='2', lov='LOV_YES_NO', src='VSSL_BLS.SUSP_GOV_FLAG (non-database YES_NO, default 2; POST-QUERY HAWKMA.IS_HAWKAMA_CNTNR_COMPLT of the BL containers - Forms v19)')),
    (k(B, 'FORM'), 'BILL_TYPE', None, 'NATIVE_DISPLAY_ONLY', 'نوع البوليصة', None, False, 3,
     dict(src='VSSL_BLS.BILL_TYPE (non-database; POST-QUERY: مسافنة / مناطق ايداع)')),
    # tab page CG$TAB_PAGE_1 بلد الشحن (Forms v19 label)
    (k(B, 'T1'), 'CTRY_CD', 'CTRY_CD', 'NATIVE_POPUP_LOV', '&P212002_CTRY_LABEL.', 'NUMBER', True, 2,
     dict(lov='LOV_COUNTRIES', maxlen=4, read_only=ro(B), src='VSSL_BLS.CTRY_CD (CGSO$NUMBER_MD; KEY-LISTVAL CALL_CTRY_LOV; prompt بلد التفريغ for export)')),
    (k(B, 'T1'), 'CRTY_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الدولة', None, False, 4,
     dict(src='VSSL_BLS.CRTY_ARBC_NAME (non-database; CGFK$QRY_VSSL_BLS_VB_FP_FK)')),
    (k(B, 'T1'), 'FRGN_PORT_CD', 'FRGN_PORT_CD', 'NATIVE_POPUP_LOV', '&P212002_FRGN_PORT_LABEL.', 'VARCHAR2', True, 2,
     dict(req=True, lov='LOV_BL_FRGN_PORTS', maxlen=3, read_only=ro(B),
          src='VSSL_BLS.FRGN_PORT_CD (CGSO$CHAR_EN_UP Required; KEY-LISTVAL CALL_FRGN_PORTS_LOV of CTRY_CD; prompt ميناء التفريغ for export)')),
    (k(B, 'T1'), 'PORT_ENG_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الميناء', None, False, 4,
     dict(src='VSSL_BLS.PORT_ENG_NAME (non-database CGSO$CHAR_EN_DO_MLINE)')),
    (k(B, 'T1'), 'OIL_UNLD_PORT_STA', 'OIL_UNLD_PORT_STA', 'NATIVE_SELECT_LIST', 'حالة التفريغ', 'NUMBER', True, 4,
     dict(lov='LOV_OIL_UNLD_STAT', lov_null='NO', default='1', read_only=ro(B), display_when=':P212002_MFST_TYPE = 3',
          src='VSSL_BLS.OIL_UNLD_PORT_STA (CGSO$COMBO, OIL_UNLD_STAT, default 1; visible for oil only - SETUP_MNSFT_TYPE)')),
    (k(B, 'T1'), 'DLVRY_PORT_CD', 'DLVRY_PORT_CD', 'NATIVE_POPUP_LOV', '&P212002_DLVRY_PORT_LABEL.', 'NUMBER', True, 2,
     dict(lov='LOV_SD_PORTS', maxlen=4, read_only=ro(B, extra=':P212002_MFST_TYPE = 4'), display_when=NOT_EXPORT(B),
          src='VSSL_BLS.DLVRY_PORT_CD (CGSO$NUMBER; PORTS_LOV; not entrable for type 4 (جمرك المسافنة) - SETUP_MNSFT_TYPE)')),
    (k(B, 'T1'), 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 4,
     dict(display_when=NOT_EXPORT(B), src='VSSL_BLS.PORT_NAME (non-database; CGFK$QRY_VSSL_BLS_VB_SDP_FK)')),
    (k(B, 'T1'), 'PORT_CNTRCTR_CD', 'PORT_CNTRCTR_CD', 'NATIVE_POPUP_LOV', 'متعهد التفريغ', 'VARCHAR2', True, 2,
     dict(lov='LOV_PORT_CONTRACTORS', maxlen=3, read_only=ro(B),
          src='VSSL_BLS.PORT_CNTRCTR_CD (CGSO$CHAR; required by WHEN-VALIDATE-ITEM / PRE-INSERT 18-406)')),
    (k(B, 'T1'), 'PC_PORT_CNTRCTR_ANAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم المتعهد', None, False, 4,
     dict(src='VSSL_BLS.PC_PORT_CNTRCTR_ANAME (non-database; CGFK$QRY_VSSL_BLS_VB_PC_FK)')),
    # tab page CG$TAB_PAGE_2 اجمالي وزن البوليصة
    (k(B, 'T2'), 'BL_TOT_KG_WGT', 'BL_TOT_KG_WGT', 'NATIVE_NUMBER_FIELD', 'اجمالي وزن البوليصة', 'NUMBER', True, 3,
     dict(decimal=True, maxlen=22, read_only=ro(B), src='VSSL_BLS.BL_TOT_KG_WGT (CGSO$CHAR_ARB, mask FM9999999999990D09999)')),
    (k(B, 'T2'), 'BL_TOT_ITEMS', 'BL_TOT_ITEMS', 'NATIVE_NUMBER_FIELD', 'عدد الأصناف بالبوليصة', 'NUMBER', True, 3,
     dict(maxlen=5, read_only=ro(B), src='VSSL_BLS.BL_TOT_ITEMS (CGSO$CHAR_ARB)')),
    (k(B, 'T2'), 'BL_CNTNRS_QTY', 'BL_CNTNRS_QTY', 'NATIVE_NUMBER_FIELD', 'عدد الحاويات للبوليصة', 'NUMBER', True, 3,
     dict(maxlen=5, read_only=ro(B), src='VSSL_BLS.BL_CNTNRS_QTY (CGSO$CHAR_ARB; set by SHPMT_TYPE_CD / BL_TOT_ITEMS)')),
    # tab page CG$TAB_PAGE_3 تاريخ التفريغ
    (k(B, 'T3'), 'BL_UNLD_DT', 'BL_UNLD_DT', 'NATIVE_TEXT_FIELD', 'تاريخ التفريغ', 'DATE', True, 3,
     dict(hijri=True, maxlen=10, mask='&P212002_HIJRI_DATE_FORMAT.', read_only='1 = 1', display_when=NOT_EXPORT(B),
          src='VSSL_BLS.BL_UNLD_DT (CGSO$HDATE_ARB, not entrable - opened only by SUP_CHNG_BL_UNLD_DT / CD40_CRCT_BL_UNLD_DT)')),
    (k(B, 'T3'), 'STRG_LOC_CD', 'STRG_LOC_CD', 'NATIVE_SELECT_LIST', 'موقع التخزين', 'NUMBER', False, 3,
     dict(lov='LOV_STRG_LOC', lov_null='NO', default='0', read_only=ro(B, extra=':P212002_MFST_TYPE = 4'), display_when=NOT_EXPORT(B),
          src='VSSL_BLS.STRG_LOC_CD (CGSO$POP_MD, STRG_LOC, default 0; type 4 := 3, not entrable)')),
    (k(B, 'T3'), 'BL_RMRKS', 'BL_RMRKS', 'NATIVE_TEXT_FIELD', 'ملاحظات', 'VARCHAR2', True, 6,
     dict(maxlen=200, read_only=ro(B, 'RMRKS_LOCKED'), src='VSSL_BLS.BL_RMRKS (CGSO$CHAR_ARB; locked for a BL made by the split)')),
    (k(B, 'T3'), 'PNLTY_STA', 'PNLTY_STA', 'NATIVE_SELECT_LIST', 'نقص / زيادة', 'NUMBER', True, 3,
     dict(lov='LOV_PNLTY_STATUS', lov_null='NO', default='0', read_only=ro(B, 'PNLTY_STA_LOCKED'), display_when=NOT_EXPORT(B),
          src='VSSL_BLS.PNLTY_STA (CGSO$POP_MD, PNLTY_STATUS, default 0; entrable for an agent with excess / shortage BLs)')),
    (k(B, 'T3'), 'BL_STG_CD', 'BL_STG_CD', 'NATIVE_DISPLAY_ONLY', 'المرحلة', 'NUMBER', True, 3,
     dict(lov='LOV_BL_STAGES', send=True, default='2', src='VSSL_BLS.BL_STG_CD (List Item CGSO$CHAR_ARB_DO Required, BL_STAGES, default 2)')),
    (k(B, 'T3'), 'BL_STA_CD', 'BL_STA_CD', 'NATIVE_DISPLAY_ONLY', 'الحالة', 'NUMBER', False, 3,
     dict(lov='LOV_BL_STATUS', send=True, default='1',
          src='VSSL_BLS.BL_STA_CD (List Item Required, BL_STATUS, default 1; PNLTY_STA 2 -> 11; status 33 of an agent recomputed)')),
    (k(B, 'T3'), 'APP_NBR', None, 'NATIVE_DISPLAY_ONLY', '&P212002_APP_NBR_LABEL.', None, True, 3,
     dict(display_when=':P212002_BL_STA_CD IN (6, 7, 8, 21)', src='VSSL_BLS.APP_NBR (non-database; FILL_LOAD_PERMIT / FILL_STRG_REQ / FILL_VYG)')),
    (k(B, 'T3'), 'APP_DT', None, 'NATIVE_DISPLAY_ONLY', '&P212002_APP_DT_LABEL.', None, False, 3,
     dict(display_when=':P212002_BL_STA_CD IN (6, 7, 8, 21)', src='VSSL_BLS.APP_DT (non-database Hijri)')),
    (k(B, 'T3'), 'EDI_STA_CD2', 'EDI_STA_CD', 'NATIVE_DISPLAY_ONLY', 'تبادل بيانات', 'NUMBER', True, 4,
     dict(lov='LOV_EDI_STAUS_CODES', send=True, src='VSSL_BLS.EDI_STA_CD2 (column EDI_STA_CD, CGSO$POP_DO EDI_STAUS_CODES)')),
    # tab page CG$TAB_PAGE_4 المشتري (Forms v19: was CG$TAB_PAGE_5; DISABLE_PTROL shows it for oil / type 5)
    (k(B, 'T4'), 'BUYER_NBR', 'BUYER_NBR', 'NATIVE_POPUP_LOV', 'المشتري', 'NUMBER', True, 2,
     dict(lov='LOV_OIL_BUYERS', maxlen=7, read_only=ro(B), src='VSSL_BLS.BUYER_NBR (CGSO$NUMBER; LOV form LOV_OIL_BUYERS; required for oil)')),
    (k(B, 'T4'), 'BUYER_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم المشتري', None, False, 4,
     dict(src='VSSL_BLS.BUYER_ARBC_NAME (non-database; CGFK$QRY_VSSL_BLS_VB_OBYR_FK)')),
    (k(B, 'T4'), 'BUYER_ENG_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم المشتري/انجليزي', None, True, 4,
     dict(src='VSSL_BLS.BUYER_ENG_NAME (non-database)')),
    (k(B, 'T4'), 'TONS_QTY', 'TONS_QTY', 'NATIVE_NUMBER_FIELD', 'الكمية بالطن', 'NUMBER', False, 2,
     dict(decimal=True, maxlen=14, read_only=ro(B), src='VSSL_BLS.TONS_QTY (CGSO$NUMBER; > 0 for oil)')),
    (k(B, 'T4'), 'CONS_ARBC_NAME', 'CONS_ARBC_NAME', 'NATIVE_TEXT_FIELD', 'المرسل اليه/عربي', 'VARCHAR2', True, 4,
     dict(maxlen=50, read_only=ro(B), src='VSSL_BLS.CONS_ARBC_NAME (CGSO$CHAR)')),
    (k(B, 'T4'), 'BARRELS_QTY', 'BARRELS_QTY', 'NATIVE_NUMBER_FIELD', 'الكمية بالبرميل', 'NUMBER', False, 2,
     dict(decimal=True, maxlen=14, read_only=ro(B), src='VSSL_BLS.BARRELS_QTY (CGSO$NUMBER; 18-885 message for oil)')),
    (k(B, 'T4'), 'CONS_ENG_NAME', 'CONS_ENG_NAME', 'NATIVE_TEXT_FIELD', 'المرسل اليه/انجليزي', 'VARCHAR2', True, 4,
     dict(maxlen=50, read_only=ro(B), src='VSSL_BLS.CONS_ENG_NAME (CGSO$CHAR_EN)')),
    (k(B, 'T4'), 'CNCNTRTN_LVL', 'CNCNTRTN_LVL', 'NATIVE_NUMBER_FIELD', 'الكثافة', 'NUMBER', False, 2,
     dict(decimal=True, maxlen=14, read_only=ro(B), src='VSSL_BLS.CNCNTRTN_LVL (CGSO$NUMBER)')),
    # tab page CG$TAB_PAGE_5 نوع البيان (Forms v19: was CG$TAB_PAGE_4)
    (k(B, 'T5'), 'DCLTN_STAT_TYPE', None, 'NATIVE_DISPLAY_ONLY', 'نوع البيان', None, True, 3,
     dict(src='VSSL_BLS.DCLTN_STAT_TYPE (non-database; POST-QUERY SHOW_DCLTN / declaration)')),
    (k(B, 'T5'), 'DCLTN_STA_DESC', None, 'NATIVE_DISPLAY_ONLY', 'حالة البيان', None, False, 3,
     dict(display_when=":P212002_DCLTN_STA_VISIBLE = 'Y'",
          src='VSSL_BLS.L_DCLTN_ST_DCLTN_STA_DESC (non-database; page item without the L_DCLTN_ST_ prefix: 33 bytes > 30)')),
    (k(B, 'T5'), 'DCLTN_ISN', 'DCLTN_ISN', 'NATIVE_DISPLAY_ONLY', 'الرقم المبدئي', 'NUMBER', True, 3,
     dict(send=True, display_when=':P212002_STATS_DCLTN_ISN IS NULL', src='VSSL_BLS.DCLTN_ISN (CGSO$CHAR_ARB_DO, column usage SEL)')),
    (k(B, 'T5'), 'STATS_DCLTN_ISN', 'STATS_DCLTN_ISN', 'NATIVE_DISPLAY_ONLY', 'الرقم المبدئي', 'NUMBER', False, 3,
     dict(send=True, display_when=':P212002_DCLTN_ISN IS NULL AND :P212002_STATS_DCLTN_ISN IS NOT NULL',
          src='VSSL_BLS.STATS_DCLTN_ISN (CGSO$CHAR_ARB_DO; shown in place of DCLTN_ISN - WHEN-NEW-RECORD-INSTANCE)')),
    (k(B, 'T5'), 'DCLTN_NBR', None, 'NATIVE_DISPLAY_ONLY', 'رقم البيان', None, False, 3,
     dict(src='VSSL_BLS.DCLTN_NBR (non-database)')),
    (k(B, 'T5'), 'DCLTN_DT', None, 'NATIVE_DISPLAY_ONLY', 'تاريخه', None, False, 3,
     dict(src='VSSL_BLS.DCLTN_DT (non-database Hijri)')),
    (k(B, 'T5'), 'DO_NO', None, 'NATIVE_DISPLAY_ONLY', 'اذن التسليم', None, True, 3,
     dict(display_when=':P212002_MFST_TYPE = 1', src='VSSL_BLS.DO_NO (non-database; SHOW_DCLTN; visible for type 1 - SETUP_MNSFT_TYPE)')),
    (k(B, 'T5'), 'DO_DATE', None, 'NATIVE_DISPLAY_ONLY', 'تاريخ الاذن', None, False, 3,
     dict(display_when=':P212002_MFST_TYPE = 1', src='VSSL_BLS.DO_DATE (non-database Hijri)')),
]
FUN_HIDDEN = [
    ('CHOSEN_FUN', None, None, 'Y', None, ':<BLOCK>.CHOSEN_FUN - the function of the dialog (URL of SPSS2120.CALL_FUNCTION / CHOSEN_DIALOG)'),
    ('FUNCTION_ITEMS', None, None, 'Y', None, 'items the function opens (SPSS2120.FUNCTION_MODE; * = every item)'),
    ('FUNCTION_ONLY', None, None, 'Y', 'N', 'Y = the other items stay closed (CHANGE_BLOCK_ITEMS_PROPS)'),
]
BLS_FUNCTION_ITEMS = [
    (k(B, 'FUNCTION'), 'TARGET_MFST', None, 'NATIVE_POPUP_LOV', 'المانفيست المنقول إليه', None, True, 6,
     dict(lov='LOV_OPEN_MANIFESTS', read_only='1 = 1',
          display_when=":P212002_CHOSEN_FUN IN ('TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT')",
          src='PU CALL_VSSL_MNFST_LOV (:GLOBAL.MFST_NBR / MFST_DT; RE_EXPORT_PAYMENT: empty = for the payment only)')),
    (k(B, 'FUNCTION'), 'DECOMP_ITEMS', None, 'NATIVE_CHECKBOX', 'أصناف البوليصة الناتجة رقم &P212002_DECOMP_STEP.', None, True, 12,
     dict(lov='LOV_MULTI_BL_ITEMS', lov_null='NO', read_only='1 = 1', display_when=":P212002_CHOSEN_FUN = 'BL_DECOMP'",
          src='PU BL_PARTATIONS -> CALL_MULTI_BL_ITEMS_LOV (:GLOBAL.SELECTED_ITEMS of the round)')),
]
ITEMS_FUNCTION_ITEMS = [
    (k(I, 'FUNCTION'), 'SELECTED_CNTNRS', None, 'NATIVE_CHECKBOX', 'الحاويات', None, True, 12,
     dict(lov='LOV_MULTI_CNTNRS', lov_null='NO', read_only='1 = 1', display_when=":P212004_CHOSEN_FUN = 'CD50_INSRT_CNTNRS_GRP'",
          src='PU CALL_MULTI_CNTNR_LOV (:GLOBAL.SELECTED_CNTNRS)')),
    (k(I, 'FUNCTION'), 'SH_COUNT', None, 'NATIVE_NUMBER_FIELD', 'عدد الشاسيهات', None, True, 2,
     dict(maxlen=5, read_only='1 = 1', display_when=":P212004_CHOSEN_FUN = 'CD55_INSRT_CHASIH_GRP'",
          src='VSSL_BL_ITEMS.SH_COUNT (non-database; chassis of the group CD55_INSRT_CHASIH_GRP, ITEM_MARK = #first+step#)')),
]
BLS_HIDDEN = COMMON_HIDDEN + FUN_HIDDEN + [
    ('TARGET_PORT_CD', None, None, 'Y', None, 'port of CALL_VSSL_MNFST_LOV (BL port / the user port for RE_EXPORT_BILL)'),
    ('TARGET_MFST_TYPE', None, None, 'Y', None, 'type of CALL_VSSL_MNFST_LOV (BL type / 2 for RE_EXPORT_BILL)'),
    ('DECOMP_STEP', None, None, 'Y', None, 'BL_PARTATIONS: the round of the split (FOR I IN 1 .. BL_COUNT)'),
    ('DECOMP_DONE', None, None, 'Y', 'N', 'BL_PARTATIONS: the split is done (Close Dialog)'),
    ('UPDATE_ITEMS', None, None, 'N', 'N', 'SUP_CHNG_BL_SHPMT_GNRL_DESC: answer of STR.DISPARBMSG(18,279,CONFIRM) (Y / N)'),
    ('ITEMS_DESC_CONFIRM', None, None, 'Y', None, 'text of message 18-279 (FORMS_APX.ARABIC_MESSAGE)'),
    ('DEST_PORT_CD', 'DEST_PORT_CD', 'VARCHAR2', 'Y', None, 'VSSL_BLS.DEST_PORT_CD (not displayed; PRE-INSERT := P_CURR_PORT_CD for another port)'),
    ('FRGN_PORT_TYPE_CD', 'FRGN_PORT_TYPE_CD', 'VARCHAR2', 'Y', None, 'VSSL_BLS.FRGN_PORT_TYPE_CD (not displayed; PRE-INSERT := 1)'),
    ('SRCE_SITE', None, None, 'Y', None, 'VSSL_BLS.SRCE_SITE (non-database, not displayed; WHEN-NEW-RECORD-INSTANCE)'),
    ('EDI_STA_CD', None, None, 'Y', None, 'VSSL_BLS.EDI_STA_CD (non-database, not displayed; WHEN-NEW-RECORD-INSTANCE, EDI 4 = query only)'),
    ('DLVY_EDI_PENDING', None, None, 'Y', '0', 'VSSL_BLS.DLVY_EDI_PENDING (non-database, default 0; delivery order waiting for EDI)'),
    ('OLD_STRG_LOC_CD', None, None, 'Y', None, ':GLOBAL.BL_STRG_LOC_CD (storage location when the record was read - POST-UPDATE)'),
    ('DLVRY_PORT_LABEL', None, None, 'Y', None, 'DLVRY_PORT_CD prompt (POST-QUERY: جمرك الخروج / جمرك التسليم; type 4 جمرك المسافنة)'),
    ('APP_NBR_LABEL', None, None, 'Y', None, 'APP_NBR prompt (FILL_LOAD_PERMIT / FILL_STRG_REQ / FILL_VYG)'),
    ('APP_DT_LABEL', None, None, 'Y', None, 'APP_DT prompt'),
    ('CTRY_LABEL', None, None, 'Y', None, 'CTRY_CD prompt (SETUP_MNSFT_TYPE: بلد التفريغ for export, بلد الشحن otherwise)'),
    ('FRGN_PORT_LABEL', None, None, 'Y', None, 'FRGN_PORT_CD prompt (SETUP_MNSFT_TYPE: ميناء التفريغ / ميناء الشحن)'),
    ('MSG_885', None, None, 'Y', None, 'text of STR.DISPARBMSG(18,885,ERROR) (BARRELS_QTY of an oil BL; message only, no RAISE)'),
] + flags('INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED', 'AGENT_LOCKED', 'SHPMT_TYPE_LOCKED', 'PNLTY_STA_LOCKED',
          'DECOMP_VISIBLE', 'RMRKS_LOCKED', 'DCLTN_STA_VISIBLE', 'XRAY_VISIBLE', 'XRAY_LOCKED', 'ENDORSEMENT_LOCKED',
          'CNTNRS_QTY_LOCKED')


CNTNRS_ITEMS = context_items(C, k(C, 'CONTEXT')) + [
    (k(C, 'FORM'), 'INSPCT_REASONS_CD', 'INSPCT_REASONS_CD', 'NATIVE_SELECT_LIST', 'سبب التحويل للأشعة', 'NUMBER', True, 3,
     dict(lov='LOV_INSPCT_REASONS', read_only=ro(C, 'INSPCT_LOCKED'), display_when=INSPCT_SHOWN,
          src='VSSL_CNTNRS.INSPCT_REASONS_CD (List Item INSPCT_REASONS; PRE-RECORD ADJ_1_COL: open while not set)')),
    (k(C, 'FORM'), 'INSPCT_REASONS', 'INSPCT_REASONS', 'NATIVE_TEXT_FIELD', 'تفاصيل السبب', 'VARCHAR2', False, 5,
     dict(maxlen=240, read_only=ro(C, 'INSPCT_LOCKED'), display_when=INSPCT_SHOWN,
          src='VSSL_CNTNRS.INSPCT_REASONS (CGSO$CHAR, no prompt in Forms - APEX label)')),
    (k(C, 'FORM'), 'XRAY_RESULT', None, 'NATIVE_DISPLAY_ONLY', 'نتيجة فحص الأشعة', None, False, 4,
     dict(display_when=':P212003_XRAY_RESULT IS NOT NULL',
          src='VSSL_CNTNRS.XRAY_RESULT (non-database; WHEN-NEW-RECORD-INSTANCE: last VSSL_CNTNR_INSPCTS of a transshipment container)')),
    (k(C, 'FORM'), 'CNTNR_SEQ', 'CNTNR_SEQ', 'NATIVE_DISPLAY_ONLY', 'مسلسل الحاوية', 'NUMBER', True, 2,
     dict(send=True, src='VSSL_CNTNRS.CNTNR_SEQ (CGSO$NUMBER, Update Allowed = false; PRE-INSERT below 5000 / from 5001)')),
    (k(C, 'FORM'), 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_POPUP_LOV', 'وكيل الشحن', 'NUMBER', False, 2,
     dict(lov='LOV_FRAME_AGNTS', maxlen=5, read_only=ro(C, 'AGENT_LOCKED'),
          src='VSSL_CNTNRS.SHPG_AGNT_NBR (CGSO$NUMBER_MD; KEY-LISTVAL CALL_AGNTS_LOV)')),
    (k(C, 'FORM'), 'AGNT_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الوكيل', None, False, 4,
     dict(src='VSSL_CNTNRS.AGNT_ARBC_NAME (non-database; CGFK$QRY_VSSL_CNTNRS_VC_SHAG_F)')),
    (k(C, 'FORM'), 'SHPMT_TYPE_CD', 'SHPMT_TYPE_CD', 'NATIVE_SELECT_LIST', 'نوع الأرسالية', 'NUMBER', True, 4,
     dict(lov='LOV_CNTNR_SHPMT_TYPE', lov_null='NO', default='1', read_only=ro(C, 'SHPMT_TYPE_LOCKED'), display_when=NOT_EXPORT(C),
          src='VSSL_CNTNRS.SHPMT_TYPE_CD (List Item CNTNR_SHPMT_TYPE, default 1; type 2 := 5; hidden for export)')),
    (k(C, 'FORM'), 'TABALE_STA_CD', 'TABALE_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة الطبالي', 'NUMBER', False, 3,
     dict(lov='LOV_TABALE_STA', send=True, src='VSSL_CNTNRS.TABALE_STA_CD (List Item CGSO$CHAR_ARB_DO, TABALE_STA)')),
    (k(C, 'FORM'), 'CNTNR_MRK', 'CNTNR_MRK', 'NATIVE_TEXT_FIELD', 'العلامة المميزة', 'VARCHAR2', True, 3,
     dict(req=True, maxlen=25, read_only=ro(C), src='VSSL_CNTNRS.CNTNR_MRK (CGSO$CHAR_CNTNR_MRK Required: AAAA 9999999)')),
    (k(C, 'FORM'), 'CNTNR_TYPE_CD', 'CNTNR_TYPE_CD', 'NATIVE_POPUP_LOV', 'نوع الحاوية', 'NUMBER', True, 2,
     dict(lov='LOV_CNTNR_TYPES', maxlen=3, read_only=ro(C), src='VSSL_CNTNRS.CNTNR_TYPE_CD (CGSO$NUMBER_MD; LOV form LOV_CNTNR_TYPES)')),
    (k(C, 'FORM'), 'CNTNR_TYPE', None, 'NATIVE_DISPLAY_ONLY', 'اسم النوع', None, False, 3,
     dict(src='VSSL_CNTNRS.CNTNR_TYPE (non-database; CGFK$QRY_VSSL_CNTNRS_VC_CT_FK)')),
    (k(C, 'FORM'), 'ACTL_TARE_WT', 'ACTL_TARE_WT', 'NATIVE_NUMBER_FIELD', 'الوزن الفارغ', 'NUMBER', False, 3,
     dict(decimal=True, maxlen=18, read_only=ro(C), src='VSSL_CNTNRS.ACTL_TARE_WT (CGSO$NUMBER_MD; >= MIN_TARE_WGT of the type)')),
    (k(C, 'FORM'), 'STRG_LOC_CD', 'STRG_LOC_CD', 'NATIVE_SELECT_LIST', 'التخزين', 'NUMBER', True, 4,
     dict(lov='LOV_STRG_LOC', lov_null='NO', default='0', read_only=ro(C, 'STRG_LOC_LOCKED', extra=':P212003_MFST_TYPE = 4'),
          display_when=NOT_EXPORT(C), src='VSSL_CNTNRS.STRG_LOC_CD (CGSO$POP_MD STRG_LOC, default 0; type 4 := 3)')),
    (k(C, 'FORM'), 'GOODS_WT', 'GOODS_WT', 'NATIVE_NUMBER_FIELD', 'وزن البضاعة', 'NUMBER', False, 3,
     dict(decimal=True, maxlen=18, read_only=ro(C, 'GOODS_WT_LOCKED'), src='VSSL_CNTNRS.GOODS_WT (CGSO$NUMBER_MD; > 0, >= weight of the items)')),
    (k(C, 'FORM'), 'CNTNR_RMRKS', 'CNTNR_RMRKS', 'NATIVE_TEXT_FIELD', 'ملاحظات', 'VARCHAR2', True, 8,
     dict(maxlen=200, read_only=ro(C), src='VSSL_CNTNRS.CNTNR_RMRKS (CGSO$CHAR_ARB)')),
    (k(C, 'FORM'), 'EMPTY_BL_SEQ', None, 'NATIVE_DISPLAY_ONLY', 'مسلسل البوليصة', None, True, 2,
     dict(display_when=":P212003_EMPTY_BL_VISIBLE = 'Y'", src='VSSL_CNTNRS.EMPTY_BL_SEQ (non-database; BL of an empty container, type 8)')),
    (k(C, 'FORM'), 'EMPTY_BL_NBR', None, 'NATIVE_DISPLAY_ONLY', 'الرقم الأصلي', None, False, 3,
     dict(display_when=":P212003_EMPTY_BL_VISIBLE = 'Y'", src='VSSL_CNTNRS.EMPTY_BL_NBR (non-database)')),
    (k(C, 'FORM'), 'OPERATION_YARD_IN', 'OPERATION_YARD_IN', 'NATIVE_DISPLAY_ONLY', 'وقت تفريغ الحاوية', 'DATE', True, 3,
     dict(send=True, mask=DATETIME_MASK, src='VSSL_CNTNRS.OPERATION_YARD_IN (CGSO$GDATE_ARB, Insert / Update Allowed = false)')),
    (k(C, 'FORM'), 'OPERATION_YARD_OUT', 'OPERATION_YARD_OUT', 'NATIVE_DISPLAY_ONLY', 'وقت خروجها من ساحة المشغل', 'DATE', False, 3,
     dict(send=True, mask=DATETIME_MASK, src='VSSL_CNTNRS.OPERATION_YARD_OUT (CGSO$GDATE_ARB, Insert / Update Allowed = false)')),
]
CNTNRS_HIDDEN = COMMON_HIDDEN + FUN_HIDDEN + CURRENT_BL + [
    ('DEST_PORT_CD', 'DEST_PORT_CD', 'VARCHAR2', 'Y', None, 'VSSL_CNTNRS.DEST_PORT_CD (not displayed; PRE-INSERT for another port)'),
    ('CNTNR_STA_CD', 'CNTNR_STA_CD', 'NUMBER', 'Y', None, 'VSSL_CNTNRS.CNTNR_STA_CD (not displayed database item)'),
    ('MIN_TARE_WGT', None, None, 'Y', None, ':GLOBAL.MIN_TARE_WGT (MIN_TARE_WGT of the container type)'),
    ('INSPECTION_COUNT', None, None, 'Y', '0', 'PRE-DELETE: X-ray inspections of the container (1 = confirmation, > 1 = refused)'),
] + flags('INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED', 'AGENT_LOCKED', 'SHPMT_TYPE_LOCKED', 'STRG_LOC_LOCKED',
          'GOODS_WT_LOCKED', 'EMPTY_BL_VISIBLE', 'INSPCT_VISIBLE', 'INSPCT_LOCKED')

ITEMS_ITEMS = context_items(I, k(I, 'CONTEXT')) + [
    (k(I, 'FORM'), 'ITEM_BL_SEQ', None, 'NATIVE_DISPLAY_ONLY', 'مسلسل البوليصة', None, True, 2,
     dict(src='VSSL_BL_ITEMS.ITEM_BL_SEQ (non-database CGSO$CHAR_DO; the current BL)')),
    (k(I, 'FORM'), 'ITEM_BL_NO', None, 'NATIVE_DISPLAY_ONLY', 'الرقم الأصلي', None, False, 4,
     dict(src='VSSL_BL_ITEMS.ITEM_BL_NO (non-database CGSO$CHAR_EN_DO)')),
    (k(I, 'FORM'), 'ITEM_SEQ', 'ITEM_SEQ', 'NATIVE_DISPLAY_ONLY', 'المسلسل', 'NUMBER', True, 2,
     dict(send=True, src='VSSL_BL_ITEMS.ITEM_SEQ (CGSO$NUMBER, Update Allowed = false; PRE-INSERT MAX + 1 of the BL)')),
    (k(I, 'FORM'), 'GDS_TYPE_CD', 'GDS_TYPE_CD', 'NATIVE_POPUP_LOV', 'نوع البضاعة', 'NUMBER', False, 2,
     dict(lov='LOV_SEA_GOODS_TYPES', maxlen=3, default='99', read_only=ro(I),
          src='VSSL_BL_ITEMS.GDS_TYPE_CD (CGSO$NUMBER_MD, default 99; CGFK LOV SEA_GOODS_TYPES)')),
    (k(I, 'FORM'), 'GDS_TYPE_DESC', None, 'NATIVE_DISPLAY_ONLY', 'اسم النوع', None, False, 4,
     dict(src='VSSL_BL_ITEMS.GDS_TYPE_DESC (non-database; CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT)')),
    (k(I, 'FORM'), 'ITEM_GDS_DESC', 'ITEM_GDS_DESC', 'NATIVE_TEXT_FIELD', 'الوصف', 'VARCHAR2', True, 8,
     dict(req=True, maxlen=4000, read_only=ro(I), src='VSSL_BL_ITEMS.ITEM_GDS_DESC (CGSO$CHAR_ARB Required; := BL description)')),
    (k(I, 'FORM'), 'PKG_TYPE_CD', 'PKG_TYPE_CD', 'NATIVE_POPUP_LOV', 'نوع الطرد', 'NUMBER', True, 2,
     dict(lov='LOV_PKG_TYPES', maxlen=4, read_only=ro(I, 'MARK_REQUIRED'), src='VSSL_BL_ITEMS.PKG_TYPE_CD (CGSO$NUMBER_MD; CGFK LOV PKG_TYPES)')),
    (k(I, 'FORM'), 'PKG_TYPE_DESC', None, 'NATIVE_DISPLAY_ONLY', 'اسم الطرد', None, False, 4,
     dict(src='VSSL_BL_ITEMS.PKG_TYPE_DESC (non-database; CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_)')),
    (k(I, 'FORM'), 'ITEM_MARK', 'ITEM_MARK', 'NATIVE_TEXT_FIELD', 'علامة/شاسيه', 'VARCHAR2', True, 3,
     dict(maxlen=22, read_only=ro(I), src='VSSL_BL_ITEMS.ITEM_MARK (CGSO$CHAR_EN_CAP; required when the goods type needs a mark)')),
    (k(I, 'FORM'), 'OPERATION_YARD_IN', 'OPERATION_YARD_IN', 'NATIVE_DISPLAY_ONLY', 'وقت تفريغ الصنف', 'DATE', False, 3,
     dict(send=True, mask=DATETIME_MASK, src='VSSL_BL_ITEMS.OPERATION_YARD_IN (CGSO$GDATE_ARB, Insert / Update Allowed = false)')),
    (k(I, 'FORM'), 'OPERATION_YARD_OUT', 'OPERATION_YARD_OUT', 'NATIVE_DISPLAY_ONLY', 'وقت خروج الحاوية', 'DATE', False, 3,
     dict(send=True, mask=DATETIME_MASK, src='VSSL_BL_ITEMS.OPERATION_YARD_OUT (CGSO$GDATE_ARB, Insert / Update Allowed = false)')),
    (k(I, 'FORM'), 'CNTNR_SEQ', 'CNTNR_SEQ', 'NATIVE_POPUP_LOV', 'حاوية', 'NUMBER', True, 2,
     dict(lov='LOV_VSSL_CNTNRS', maxlen=5, read_only=ro(I, 'CNTNR_SEQ_LOCKED'),
          src='VSSL_BL_ITEMS.CNTNR_SEQ (CGSO$NUMBER; not entrable when the BL has no containers)')),
    (k(I, 'FORM'), 'L_VC_CNTNR_MRK', None, 'NATIVE_TEXT_FIELD', 'علامة الحاوية', None, False, 3,
     dict(maxlen=25, tag=LOCK_ATTRIBUTES,
          src='VSSL_BL_ITEMS.L_VC_CNTNR_MRK (non-database CGSO$CHAR_EN_DO, inherited Enabled = false, never enabled: locked; '
              'shown from CNTNR_SEQ - POST-QUERY / CNTNR_SEQ validation; review 2026-12-10)')),
    (k(I, 'FORM'), 'L_VC_CNTNR_TYPE_CD', None, 'NATIVE_DISPLAY_ONLY', 'نوعها', None, False, 1,
     dict(src='VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD (non-database)')),
    (k(I, 'FORM'), 'L_CNTT_CNTNR_TYPE', None, 'NATIVE_DISPLAY_ONLY', 'نوع الحاوية', None, False, 3,
     dict(src='VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE (non-database)')),
    (k(I, 'FORM'), 'REGSTRD_QTY', 'REGSTRD_QTY', 'NATIVE_NUMBER_FIELD', 'كمية مسجلة', 'NUMBER', True, 3,
     dict(maxlen=18, read_only=ro(I, 'MARK_REQUIRED'), src='VSSL_BL_ITEMS.REGSTRD_QTY (CGSO$NUMBER_MD; > 0, no decimals)')),
    (k(I, 'FORM'), 'ACTL_QTY', 'ACTL_QTY', 'NATIVE_NUMBER_FIELD', 'كمية فعلية', 'NUMBER', False, 3,
     dict(maxlen=18, read_only=ro(I, 'MARK_REQUIRED'), src='VSSL_BL_ITEMS.ACTL_QTY (CGSO$NUMBER_MD; > 0, no decimals)')),
    (k(I, 'FORM'), 'REGSTRD_WT', 'REGSTRD_WT', 'NATIVE_NUMBER_FIELD', 'وزن مسجل', 'NUMBER', True, 3,
     dict(decimal=True, maxlen=18, read_only=ro(I), src='VSSL_BL_ITEMS.REGSTRD_WT (CGSO$NUMBER_MD, mask FM9999999999990D09999)')),
    (k(I, 'FORM'), 'ACTL_WGT', 'ACTL_WGT', 'NATIVE_NUMBER_FIELD', 'الوزن الفعلي', 'NUMBER', False, 3,
     dict(decimal=True, maxlen=18, read_only=ro(I), src='VSSL_BL_ITEMS.ACTL_WGT (CGSO$NUMBER_MD; within the BL / container weight)')),
    (k(I, 'FORM'), 'STRG_LOC_CD', 'STRG_LOC_CD', 'NATIVE_SELECT_LIST', 'موقع التخزين', 'NUMBER', True, 3,
     dict(lov='LOV_STRG_LOC', lov_null='NO', default='0', read_only=ro(I, 'STRG_LOC_LOCKED'), display_when=NOT_EXPORT(I),
          src='VSSL_BL_ITEMS.STRG_LOC_CD (CGSO$POP_MD STRG_LOC, default 0; CHK_BL_STRG)')),
    (k(I, 'FORM'), 'DANGER_STA_CD', 'DANGER_STA_CD', 'NATIVE_SELECT_LIST', 'الخطورة', 'NUMBER', False, 3,
     dict(lov='LOV_DANGER_STATUS', lov_null='NO', default='1', read_only=ro(I), display_when=NOT_EXPORT(I),
          src='VSSL_BL_ITEMS.DANGER_STA_CD (CGSO$POP_MD DANGER_STATUS, default 1)')),
    (k(I, 'FORM'), 'ITEM_STA_CD', 'ITEM_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة الصنف', 'NUMBER', True, 3,
     dict(lov='LOV_BL_ITEM_STATUS', send=True, default='1', src='VSSL_BL_ITEMS.ITEM_STA_CD (List Item CGSO$CHAR_ARB_DO BL_ITEM_STATUS, default 1)')),
    (k(I, 'FORM'), 'EDI_STA_CD', 'EDI_STA_CD', 'NATIVE_DISPLAY_ONLY', 'تبادل البيانات', 'NUMBER', False, 3,
     dict(lov='LOV_EDI_STAUS_CODES', send=True, src='VSSL_BL_ITEMS.EDI_STA_CD (CGSO$POP_DO EDI_STAUS_CODES)')),
]
ITEMS_HIDDEN = COMMON_HIDDEN + FUN_HIDDEN + CURRENT_BL + [
    ('BL_SEQ', 'BL_SEQ', 'NUMBER', 'Y', None, 'VSSL_BL_ITEMS.BL_SEQ (not displayed; copy-value-from VSSL_BLS.BL_SEQ = the current BL)'),
    ('QTY_BALC', 'QTY_BALC', 'NUMBER', 'Y', None, 'VSSL_BL_ITEMS.QTY_BALC (not displayed; := REGSTRD_QTY / ACTL_QTY)'),
    ('WT_BALC', 'WT_BALC', 'NUMBER', 'Y', None, 'VSSL_BL_ITEMS.WT_BALC (not displayed; := REGSTRD_WT / ACTL_WGT)'),
    ('DEST_PORT_CD', 'DEST_PORT_CD', 'VARCHAR2', 'Y', None, 'VSSL_BL_ITEMS.DEST_PORT_CD (not displayed; PRE-INSERT for another port)'),
    ('VARIANCE_QTY', 'VARIANCE_QTY', 'NUMBER', 'Y', None, 'VSSL_BL_ITEMS.VARIANCE_QTY (not displayed; set -> no update / delete)'),
    ('VARIANCE_WT', 'VARIANCE_WT', 'NUMBER', 'Y', None, 'VSSL_BL_ITEMS.VARIANCE_WT (not displayed)'),
    ('VARIANCE_STA_CD', 'VARIANCE_STA_CD', 'NUMBER', 'Y', None, 'VSSL_BL_ITEMS.VARIANCE_STA_CD (not displayed)'),
    ('L_VC_SHPG_AGNT_NBR', None, None, 'Y', None, 'VSSL_BL_ITEMS.L_VC_SHPG_AGNT_NBR (non-database, not displayed)'),
    ('ITEM_WT', None, None, 'Y', '0', ':GLOBAL.ITEM_WT (stored ACTL_WGT of the item, 0 for a new one)'),
    ('MARK_REQUIRED', None, None, 'Y', 'N', 'GDS_TYPE_CD.WHEN-VALIDATE-ITEM: ITEM_MARK required, package / quantities locked (Y / N)'),
] + flags('INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED', 'CNTNR_SEQ_LOCKED', 'STRG_LOC_LOCKED')

OWNER_ITEMS = context_items(O, k(O, 'CONTEXT')) + [
    (k(O, 'FORM'), 'OWNER_NBR', 'OWNER_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم المالك', 'NUMBER', True, 2,
     dict(send=True, src='BL_OWNER.OWNER_NBR (CGSO$NUMBER_DO; PRE-INSERT below 800 / from 801)')),
    (k(O, 'FORM'), 'OWNER_NAME', 'OWNER_NAME', 'NATIVE_TEXT_FIELD', 'اسم المالك', 'VARCHAR2', False, 6,
     dict(maxlen=200, read_only=ro(O), src='BL_OWNER.OWNER_NAME (CGSO$CHAR, no prompt in Forms; OWNER_STD_NAME := STR.StrFormat)')),
    (k(O, 'FORM'), 'OWNER_ENG_NAME', 'OWNER_ENG_NAME', 'NATIVE_TEXT_FIELD', 'اسمه في EDI', 'VARCHAR2', True, 8,
     dict(maxlen=200, read_only=ro(O), src='BL_OWNER.OWNER_ENG_NAME (CGSO$CHAR_EN; := OWNER_NAME when empty)')),
    (k(O, 'FORM'), 'OWNER_ADRS', 'OWNER_ADRS', 'NATIVE_TEXT_FIELD', 'العنوان', 'VARCHAR2', True, 8,
     dict(maxlen=80, read_only=ro(O), src='BL_OWNER.OWNER_ADRS (CGSO$CHAR)')),
    (k(O, 'FORM'), 'IMPR_NBR', 'IMPR_NBR', 'NATIVE_POPUP_LOV', 'المستورد', 'NUMBER', True, 2,
     dict(lov='LOV_IMPR', maxlen=11, read_only=ro(O), display_when=NOT_EXPORT(O),
          src='BL_OWNER.IMPR_NBR (CGSO$NUMBER; CGFK LOV of the importers; hidden for export - SETUP_MNSFT_TYPE)')),
    (k(O, 'FORM'), 'ARBC_IMPR_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم المستورد', None, False, 6,
     dict(display_when=NOT_EXPORT(O), src='BL_OWNER.ARBC_IMPR_NAME (non-database; CGFK$QRY_BL_OWNER_BO_IMP_FK)')),
    (k(O, 'FORM'), 'FP_CTRY_CD', 'FP_CTRY_CD', 'NATIVE_POPUP_LOV', 'بلد التسليم', 'NUMBER', True, 2,
     dict(lov='LOV_COUNTRIES', maxlen=4, read_only=ro(O), src='BL_OWNER.FP_CTRY_CD (CGSO$NUMBER; CALL_CTRY_LOV)')),
    (k(O, 'FORM'), 'CRTY_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الدولة', None, False, 6,
     dict(src='BL_OWNER.CRTY_ARBC_NAME (non-database)')),
    (k(O, 'FORM'), 'FP_PORT_CD', 'FP_PORT_CD', 'NATIVE_POPUP_LOV', 'ميناء التسليم', 'VARCHAR2', True, 2,
     dict(lov='LOV_OWNER_FRGN_PORTS', maxlen=3, read_only=ro(O), src='BL_OWNER.FP_PORT_CD (CGSO$CHAR_EN_UP; CALL_FRGN_PORTS_LOV of FP_CTRY_CD)')),
    (k(O, 'FORM'), 'FP_PORT_ENG_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الميناء', None, False, 6,
     dict(src='BL_OWNER.FP_PORT_ENG_NAME (non-database)')),
    (k(O, 'FORM'), 'CITY_CD', 'CITY_CD', 'NATIVE_POPUP_LOV', 'مدينة العنوان', 'NUMBER', True, 2,
     dict(lov='LOV_OWNER_CITIES', maxlen=4, read_only=ro(O), src='BL_OWNER.CITY_CD (CGSO$NUMBER; CGFK LOV cities of FP_CTRY_CD)')),
    (k(O, 'FORM'), 'CITY_ARB_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم المدينة', None, False, 6,
     dict(src='BL_OWNER.CITY_ARB_NAME (non-database)')),
    (k(O, 'FORM'), 'TEL_NBR', 'TEL_NBR', 'NATIVE_TEXT_FIELD', 'رقم الهاتف', 'VARCHAR2', True, 4,
     dict(maxlen=15, read_only=ro(O), src='BL_OWNER.TEL_NBR (CGSO$CHAR)')),
    (k(O, 'FORM'), 'FAX_NBR', 'FAX_NBR', 'NATIVE_TEXT_FIELD', 'رقم الفاكس', 'VARCHAR2', False, 4,
     dict(maxlen=15, read_only=ro(O), src='BL_OWNER.FAX_NBR (CGSO$CHAR)')),
    (k(O, 'FORM'), 'POB_NBR', 'POB_NBR', 'NATIVE_NUMBER_FIELD', 'صندوق البريد', 'NUMBER', True, 4,
     dict(maxlen=11, read_only=ro(O), src='BL_OWNER.POB_NBR (CGSO$NUMBER)')),
    (k(O, 'FORM'), 'PSTL_NBR', 'PSTL_NBR', 'NATIVE_NUMBER_FIELD', 'الرمز البريدي', 'NUMBER', False, 4,
     dict(maxlen=11, read_only=ro(O), src='BL_OWNER.PSTL_NBR (CGSO$NUMBER)')),
    (k(O, 'FORM'), 'EMAIL_ADDRESS', 'EMAIL_ADDRESS', 'NATIVE_TEXT_FIELD', 'بريد الكتروني', 'VARCHAR2', True, 8,
     dict(maxlen=100, read_only=ro(O), src='BL_OWNER.EMAIL_ADDRESS (CGSO$CHAR)')),
]
OWNER_HIDDEN = COMMON_HIDDEN + CURRENT_BL + [
    ('CTRY_CD', 'CTRY_CD', 'NUMBER', 'Y', None, 'BL_OWNER.CTRY_CD (not displayed; := FP_CTRY_CD when CITY_CD is set - PRE-INSERT)'),
    ('OWNER_STD_NAME', 'OWNER_STD_NAME', 'VARCHAR2', 'Y', None, 'BL_OWNER.OWNER_STD_NAME (not displayed; STR.StrFormat(OWNER_NAME))'),
    ('FP_PORT_TYPE_CD', 'FP_PORT_TYPE_CD', 'VARCHAR2', 'Y', None, 'BL_OWNER.FP_PORT_TYPE_CD (not displayed; 1 with country and port)'),
    ('DEST_PORT_CD', 'DEST_PORT_CD', 'VARCHAR2', 'Y', None, 'BL_OWNER.DEST_PORT_CD (not displayed; PRE-INSERT for another port)'),
    ('BLS_COUNT', None, None, 'Y', '0', 'PRE-UPDATE: BLs of the owner (> 0: confirmation 18-283 before SAVE)'),
    ('SAVE_CONFIRM', None, None, 'Y', None, 'text of STR.DISPARBMSG(18,283,CONFIRM) when the owner has BLs (computation)'),
] + flags('INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED')

# ----------------------------------------------------------------------------- dialog logic: processes, validations, DAs
def P(pg, name):
    return ':P%d_%s' % (pg, name)
def binds(pg, *names, **renamed):
    """'P_X => :P<pg>_X, ...' for page items; renamed: parameter => bind text"""
    out = ['P_%s => %s' % (n, P(pg, n)) for n in names]
    out += ['%s => %s' % (a, b) for a, b in renamed.items()]
    return ', '.join(out)
NEW, ROW = ':P%d_ROW_ID IS NULL', ':P%d_ROW_ID IS NOT NULL'
CRE, SAV, DLT = ":REQUEST = 'CREATE'", ":REQUEST = 'SAVE'", ":REQUEST = 'DELETE'"
SAVE_REQ = ":REQUEST IN ('CREATE', 'SAVE')"
LETTER = ('G_PORT_CD => :G_PORT_CD, G_SUPP_TITLE_CD => :G_SUPP_TITLE_CD, G_LETTER_NBR => :G_LETTER_NBR, '
          'G_LETTER_DT => :G_LETTER_DT')
FUNCTION_MODE = lambda pg, blk: (65, 'FUNCTION MODE',
    "SPSS2120.FUNCTION_MODE(P_BLOCK => '%s', %s);" % (blk, binds(pg, 'CHOSEN_FUN', 'INSERT_ALLOWED', 'UPDATE_ALLOWED',
                                                                  'DELETE_ALLOWED', 'FUNCTION_ITEMS', 'FUNCTION_ONLY')),
    ':P%d_CHOSEN_FUN IS NOT NULL' % pg,
    'WHEN-NEW-RECORD-INSTANCE CHOSEN_FUN branches (CHANGE_BLOCK_ITEMS_PROPS, :GLOBAL.BL_UNLD_DT / CRRCT_CNTNR)')
DML_REQ = ":REQUEST IN ('CREATE', 'SAVE', 'DELETE')"
def V(pg, name, item, code, src, cond=SAVE_REQ):
    return (name, item, 'RETURN SPSS2120.%s;' % code, cond, src)
def chk(code, submit):
    return dict(action='FOS', code='FORMS_APX.CHECK_ERROR(SPSS2120.%s);' % code, submit=list(submit), ret=[])
def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def items(pg, *names):
    return ['P%d_%s' % (pg, n) for n in names]

BLS_NRI = ('SPSS2120.VSSL_BLS_NEW_RECORD_INSTANCE(%s, %s, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, '
           'P_PORT_TYPE => :P_PORT_TYPE, P_JOB_ID => :P_JOB_ID, P_MOSAFANEH => :P_MOSAFANEH, %s);'
           % (PK, binds(B, 'BL_SEQ', 'BL_STG_CD', 'BL_STA_CD', 'SHPG_AGNT_NBR', 'SHPMT_TYPE_CD', 'BL_TOT_ITEMS', 'DCLTN_ISN',
                        'STATS_DCLTN_ISN', 'BL_RMRKS', 'STRG_LOC_CD'),
              binds(B, 'INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED', 'AGENT_LOCKED', 'SHPMT_TYPE_LOCKED',
                    'PNLTY_STA_LOCKED', 'DECOMP_VISIBLE', 'RMRKS_LOCKED', 'DCLTN_STA_VISIBLE', 'XRAY_VISIBLE', 'XRAY_LOCKED',
                    'EDI_STA_CD', 'DLVY_EDI_PENDING', 'SRCE_SITE', 'OLD_STRG_LOC_CD')))
BLS_POST_QUERY = ('SPSS2120.VSSL_BLS_POST_QUERY(%s, P_CURR_PORT_CD => :P_CURR_PORT_CD, %s, %s);'
                  % (PK, binds(B, 'BL_SEQ', 'OWNER_NBR', 'STRG_LOC_CD', 'ENDORSEMENT', 'PORT_CNTRCTR_CD', 'BL_STA_CD',
                               'SHPG_AGNT_NBR', 'DLVRY_PORT_CD', 'BUYER_NBR', 'CTRY_CD', 'FRGN_PORT_CD', 'DCLTN_ISN',
                               'STATS_DCLTN_ISN'),
                     binds(B, 'OWNR_NM', 'IMPR_NBR', 'SUSP_GOV_FLAG', 'BILL_TYPE', 'DCLTN_STAT_TYPE', 'DCLTN_NBR', 'DCLTN_DT',
                           'DO_NO', 'DO_DATE', 'DLVRY_PORT_LABEL', 'ENDORSEMENT_LOCKED', 'PC_PORT_CNTRCTR_ANAME', 'APP_NBR',
                           'APP_DT', 'APP_NBR_LABEL', 'APP_DT_LABEL', 'AGNT_ARBC_NAME', 'PORT_NAME', 'BUYER_ARBC_NAME',
                           'BUYER_ENG_NAME', 'CRTY_ARBC_NAME', 'PORT_ENG_NAME',
                           'DCLTN_STA_DESC')))
BLS_CREATE = ('SPSS2120.VSSL_BLS_WHEN_CREATE_RECORD(%s, P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, '
              'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, %s);'
              % (PK, binds(B, 'SHPG_AGNT_NBR', 'AGNT_ARBC_NAME', 'BL_UNLD_DT', 'DLVRY_PORT_CD', 'PORT_NAME', 'BL_SHPMT_GNRL_DESC',
                           'VB_TYPE', 'STRG_LOC_CD', 'SHPMT_TYPE_CD')))
BLS_LABELS = '\n'.join([
    ":P212002_CTRY_LABEL := CASE WHEN :P212002_MFST_TYPE IN (2, 3, 5) THEN 'بـــلد التفريغ' ELSE 'بـــلد الشـحن' END;",
    ":P212002_FRGN_PORT_LABEL := CASE WHEN :P212002_MFST_TYPE IN (2, 3, 5) THEN 'ميناء التفريغ' ELSE 'ميناء الشحن' END;",
    ":P212002_DLVRY_PORT_LABEL := NVL(:P212002_DLVRY_PORT_LABEL, CASE WHEN :P212002_MFST_TYPE = 4 THEN 'جمرك المسافنة' ELSE 'جمرك التسليم' END);"])
DIALOG_COMMON_BEFORE = lambda pg: [
    (5, 'ROW_ID FROM URL', ':P%d_ROW_ID := FORMS_APX.ROWID_FROM_URL(:P%d_ROW_ID);' % (pg, pg), ROW % pg,
     'URL-safe ROWID of the grid link (TRANSLATE +/ -> -_, memory rule ROWID links)'),
]
DIALOG_CONTEXT = lambda pg: (40, 'MANIFEST CONTEXT', 'SPSS2120.MANIFEST_CONTEXT(%s, %s);' % (PK, binds(pg, 'PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT')),
                             NEW % pg, 'copy-value-from VSSL_MFSTS.PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT of a new detail row')
CURRENT_BL_PROC = lambda pg: (10, 'CURRENT BL', ':P%d_CURRENT_BL_SEQ := :P2120_BL_SEQ;' % pg, None,
                              ':VSSL_BLS.BL_SEQ = the BL row selected on page 2120 (session state of P2120_BL_SEQ)')

DIALOGS = [
    dict(page=B, block='VSSL_BLS', table='VSSL_BLS', title='البوالص', width=1300, height=860, items=BLS_ITEMS, hidden=BLS_HIDDEN,
         tabs=[('T1', 'CG_TAB_PAGE_1', 'بلد الشحن', None), ('T2', 'CG_TAB_PAGE_2', 'اجمالي وزن البوليصة', ':P212002_MFST_TYPE <> 3'),
               ('T3', 'CG_TAB_PAGE_3', 'تاريخ التفريغ', None), ('T4', 'CG_TAB_PAGE_4', 'المشتري', ':P212002_MFST_TYPE IN (3, 5)'),
               ('T5', 'CG_TAB_PAGE_5', 'نـوع البيان', ':P212002_MFST_TYPE <> 4')],
         src='SPSS2120.VSSL_BLS (tab page CG$M_TAB_1_PAGE_1 البوالص, single record, insert / update / delete; tab canvas CG$TAB_1)',
         before=DIALOG_COMMON_BEFORE(B) + [
             (30, 'VSSL_BLS POST-QUERY', BLS_POST_QUERY, ROW % B, 'VSSL_BLS.POST-QUERY'),
             DIALOG_CONTEXT(B),
             (50, 'VSSL_BLS WHEN-CREATE-RECORD', BLS_CREATE, NEW % B, 'VSSL_BLS.WHEN-CREATE-RECORD'),
             (60, 'VSSL_BLS WHEN-NEW-RECORD-INSTANCE', BLS_NRI, None, 'VSSL_BLS.WHEN-NEW-RECORD-INSTANCE (block / item rules)'),
             (70, 'LABELS', BLS_LABELS, None, 'SETUP_MNSFT_TYPE SET_ITEM_PROPERTY PROMPT_TEXT (CTRY_CD, FRGN_PORT_CD, DLVRY_PORT_CD)'),
             FUNCTION_MODE(B, 'VSSL_BLS'),
             (66, 'TARGET MANIFEST',
              ":P212002_TARGET_PORT_CD := CASE WHEN :P212002_CHOSEN_FUN = 'RE_EXPORT_PAYMENT' THEN :P_CURR_PORT_CD ELSE :P212002_PORT_CD END;\n"
              ":P212002_TARGET_MFST_TYPE := CASE WHEN :P212002_CHOSEN_FUN = 'RE_EXPORT_PAYMENT' THEN 2 ELSE :P212002_MFST_TYPE END;",
              ":P212002_CHOSEN_FUN IN ('TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT')",
              'CALL_VSSL_MNFST_LOV(:VSSL_BLS.PORT_CD, :VSSL_BLS.MFST_TYPE, 1) / RE_EXPORT_BILL (P_CURR_PORT_CD, 2, 1)'),
             (67, 'DECOMP START', 'SPSS2120.DECOMP_START(P_DECOMP_STEP => :P212002_DECOMP_STEP);',
              ":P212002_CHOSEN_FUN = 'BL_DECOMP' AND :P212002_DECOMP_STEP IS NULL",
              'PU BL_PARTATIONS (start of the loop: :GLOBAL.SELECTED_ITEMS empty)'),
             (68, 'ITEMS DESC CONFIRM', ':P212002_ITEMS_DESC_CONFIRM := FORMS_APX.ARABIC_MESSAGE(18, 279);',
              ":P212002_CHOSEN_FUN = 'SUP_CHNG_BL_SHPMT_GNRL_DESC'",
              'VSSL_BLS.PRE-UPDATE SUP_CHNG_BL_SHPMT_GNRL_DESC: STR.DISPARBMSG(18,279,CONFIRM) text'),
             (80, 'MESSAGE 18-885', ':P212002_MSG_885 := FORMS_APX.ARABIC_MESSAGE(18, 885);', ':P212002_MFST_TYPE = 3',
              'VSSL_BLS.BARRELS_QTY.WHEN-VALIDATE-ITEM STR.DISPARBMSG(18,885,ERROR) text (CIC_AMSG table)')],
         fun_items=BLS_FUNCTION_ITEMS,
         fun_buttons=[
             ('CD_04453', 'تحويل للأشعة', 'fa-crosshairs', 'SUBMIT', None, 'EXEC_FUN_CD_04453 (tab البوالص)'),
             ('TRNFR_BL_TO_ANTHR_MFST', 'نقل البوليصة', 'fa-share', 'DEFINED_BY_DA',
              'سوف يتم نقل البوليصة إلى مانفيست آخر. هل أنت متأكد؟', 'PU TRNFR_BL_TO_ANTHR_MFST (CONFIRM)'),
             ('RE_EXPORT_PAYMENT', 'إعادة التصدير', 'fa-reply', 'DEFINED_BY_DA',
              'سوف يتم تحويل البوليصة من مفتحة إلى معاد تصديرها. هل أنت متأكد؟', 'PU RE_EXPORT_BILL (CONFIRM)'),
             ('DECOMP_NEXT', 'اعتماد أصناف البوليصة', 'fa-check', 'SUBMIT', None, 'PU BL_PARTATIONS (one round)')],
         fun_after=[
             (15, 'BLS FUNCTION',
              'SPSS2120.BLS_FUNCTION(FUNCTION_CODE => :REQUEST, %s, %s, P_MOSAFANEH => :P_MOSAFANEH, V_USR_TYPE => :V_USR_TYPE, '
              'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, %s, P_MESSAGE => :P212002_MESSAGE);'
              % (PK, binds(B, 'BL_SEQ', 'XRAY_PLC_TRANSFER', 'DSP_INSPCT_REASONS', 'BILL_INSPCT_REASONS', 'TARGET_MFST'), USERS),
              ":REQUEST IN ('CD_04453', 'TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT')",
              'EXEC_FUN_CD_04453 / TRNFR_BL_TO_ANTHR_MFST / RE_EXPORT_BILL (functions of the dialog)'),
             (16, 'DECOMP NEXT',
              'SPSS2120.DECOMP_NEXT(%s, %s, %s, P_DONE => :P212002_DECOMP_DONE, P_MESSAGE => :P212002_MESSAGE);'
              % (PK, binds(B, 'BL_SEQ', 'DECOMP_BLS', 'APP_NBR', 'DECOMP_ITEMS', 'DECOMP_STEP'), USERS),
              ":REQUEST = 'DECOMP_NEXT'", 'PU BL_PARTATIONS (CALL_MULTI_BL_ITEMS_LOV round, split after the last round)')],
         close_extra=":REQUEST IN ('CD_04453', 'TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT') "
                     "OR (:REQUEST = 'DECOMP_NEXT' AND :P212002_DECOMP_DONE = 'Y')",
         save_js=("if ($v('P212002_CHOSEN_FUN') === 'SUP_CHNG_BL_SHPMT_GNRL_DESC') { apex.message.confirm("
                  "$v('P212002_ITEMS_DESC_CONFIRM'), function (ok) { $s('P212002_UPDATE_ITEMS', ok ? 'Y' : 'N'); "
                  "apex.page.submit('SAVE'); }); } else { apex.page.submit('SAVE'); }"),
         validations=[
             ('VSSL_BLS WHEN-VALIDATE-RECORD', None,
              'RETURN SPSS2120.VSSL_BLS_RECORD_VALIDATION(%s);' % binds(B, 'MFST_TYPE', 'SHPMT_TYPE_CD', 'BL_CNTNRS_QTY',
                                                                         'BL_TOT_ITEMS', 'BL_UNLD_DT', 'DLVRY_PORT_CD'),
              SAVE_REQ, 'VSSL_BLS.WHEN-VALIDATE-RECORD + DLVRY_PORT_CD check constraint'),
             V(B, 'BL_SEQ VALIDATION', 'BL_SEQ', 'BL_SEQ_VALIDATION(%s, V_USR_TYPE => :V_USR_TYPE, P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR)' % PK,
               'VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM (new BL: CHECK_BL_AGNT)', CRE),
             V(B, 'BL_NBR VALIDATION', 'BL_NBR', 'BL_NBR_VALIDATION(%s, %s)' % (PK, binds(B, 'ROW_ID', 'BL_NBR')),
               'VSSL_BLS.BL_NBR.WHEN-VALIDATE-ITEM'),
             V(B, 'VSSL_BLS SHPG_AGNT_NBR VALIDATION', 'SHPG_AGNT_NBR',
               'BLS_SHPG_AGNT_NBR_VALIDATION(%s, %s, P_CURR_PORT_CD => :P_CURR_PORT_CD)' % (PK, binds(B, 'ROW_ID', 'SHPG_AGNT_NBR')),
               'VSSL_BLS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM'),
             V(B, 'VSSL_BLS SHPMT_TYPE_CD VALIDATION', 'SHPMT_TYPE_CD',
               'BLS_SHPMT_TYPE_CD_VALIDATION(%s, %s)' % (PK, binds(B, 'SHPMT_TYPE_CD', 'SHPG_AGNT_NBR')),
               'VSSL_BLS.SHPMT_TYPE_CD.WHEN-VALIDATE-ITEM'),
             V(B, 'OWNER_NBR VALIDATION', 'OWNER_NBR', 'OWNER_NBR_VALIDATION(%s, %s)' % (PK, binds(B, 'OWNER_NBR')),
               'VSSL_BLS.OWNER_NBR.WHEN-VALIDATE-ITEM'),
             V(B, 'VSSL_BLS IMPR_NBR VALIDATION', 'IMPR_NBR', 'BLS_IMPR_NBR_VALIDATION(%s, %s)' % (PK, binds(B, 'IMPR_NBR')),
               'VSSL_BLS.IMPR_NBR.WHEN-VALIDATE-ITEM'),
             V(B, 'FRGN_PORT_CD VALIDATION', 'FRGN_PORT_CD', 'FRGN_PORT_CD_VALIDATION(%s)' % binds(B, 'CTRY_CD', 'FRGN_PORT_CD'),
               'VSSL_BLS.FRGN_PORT_CD.WHEN-VALIDATE-ITEM'),
             V(B, 'BL_TOT_KG_WGT VALIDATION', 'BL_TOT_KG_WGT', 'BL_TOT_KG_WGT_VALIDATION(%s, %s)' % (PK, binds(B, 'BL_SEQ', 'BL_TOT_KG_WGT')),
               'VSSL_BLS.BL_TOT_KG_WGT.WHEN-VALIDATE-ITEM'),
             V(B, 'BL_TOT_ITEMS VALIDATION', 'BL_TOT_ITEMS', 'BL_TOT_ITEMS_VALIDATION(%s, %s)' % (PK, binds(B, 'BL_SEQ', 'BL_TOT_ITEMS')),
               'VSSL_BLS.BL_TOT_ITEMS.WHEN-VALIDATE-ITEM'),
             V(B, 'BL_CNTNRS_QTY VALIDATION', 'BL_CNTNRS_QTY', 'BL_CNTNRS_QTY_VALIDATION(%s, %s)' % (PK, binds(B, 'BL_SEQ', 'BL_CNTNRS_QTY')),
               'VSSL_BLS.BL_CNTNRS_QTY.WHEN-VALIDATE-ITEM'),
             V(B, 'VSSL_BLS STRG_LOC_CD VALIDATION', 'STRG_LOC_CD', 'BLS_STRG_LOC_CD_VALIDATION(%s, %s)' % (PK, binds(B, 'STRG_LOC_CD')),
               'VSSL_BLS.STRG_LOC_CD.WHEN-VALIDATE-ITEM'),
             V(B, 'VSSL_BLS CTRY_CD VALIDATION', 'CTRY_CD', 'BLS_CTRY_CD_VALIDATION(%s)' % binds(B, 'CTRY_CD'),
               'VSSL_BLS.CTRY_CD.WHEN-VALIDATE-ITEM'),
             V(B, 'DLVRY_PORT_CD VALIDATION', 'DLVRY_PORT_CD', 'DLVRY_PORT_CD_VALIDATION(%s)' % binds(B, 'DLVRY_PORT_CD'),
               'VSSL_BLS.DLVRY_PORT_CD.WHEN-VALIDATE-ITEM'),
             V(B, 'PORT_CNTRCTR_CD VALIDATION', 'PORT_CNTRCTR_CD', 'PORT_CNTRCTR_CD_VALIDATION(%s)' % binds(B, 'PORT_CNTRCTR_CD'),
               'VSSL_BLS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM'),
             V(B, 'BUYER_NBR VALIDATION', 'BUYER_NBR', 'BUYER_NBR_VALIDATION(%s, %s)' % (PK, binds(B, 'BUYER_NBR')),
               'VSSL_BLS.BUYER_NBR.WHEN-VALIDATE-ITEM'),
             V(B, 'TONS_QTY VALIDATION', 'TONS_QTY', 'TONS_QTY_VALIDATION(%s)' % binds(B, 'MFST_TYPE', 'TONS_QTY'),
               'VSSL_BLS.TONS_QTY.WHEN-VALIDATE-ITEM'),
             V(B, 'BL_UNLD_DT VALIDATION', 'BL_UNLD_DT',
               'BL_UNLD_DT_VALIDATION(%s, %s)' % (PK, binds(B, 'BL_UNLD_DT', 'CHOSEN_FUN')),
               'VSSL_BLS.BL_UNLD_DT.WHEN-VALIDATE-ITEM (the item is open for SUP_CHNG_BL_UNLD_DT / CD40_CRCT_BL_UNLD_DT)',
               SAVE_REQ + " AND :P212002_CHOSEN_FUN IN ('SUP_CHNG_BL_UNLD_DT', 'CD40_CRCT_BL_UNLD_DT')")],
         after=[
             (10, 'VSSL_BLS PRE-INSERT',
              'SPSS2120.VSSL_BLS_PRE_INSERT(%s, %s, P_PORT_TYPE => :P_PORT_TYPE, %s);'
              % (PK, binds(B, 'SHPG_AGNT_NBR', 'PNLTY_STA', 'PORT_CNTRCTR_CD', 'OWNR_NM', 'IMPR_NBR', 'STRG_LOC_CD', 'BL_NBR',
                           'BL_SEQ', 'OWNER_NBR', 'DEST_PORT_CD', 'FRGN_PORT_TYPE_CD', 'SHPMT_TYPE_CD', 'BL_STA_CD', 'MESSAGE'), USERS),
              CRE, 'VSSL_BLS.PRE-INSERT (+ PNLTY_STA.WHEN-VALIDATE-ITEM)'),
             (20, 'VSSL_BLS PRE-UPDATE',
              'SPSS2120.VSSL_BLS_PRE_UPDATE(%s, %s, %s, %s, %s);'
              % (PK, binds(B, 'ROW_ID', 'BL_SEQ', 'SHPG_AGNT_NBR', 'PNLTY_STA', 'PORT_CNTRCTR_CD', 'STRG_LOC_CD', 'OWNR_NM', 'IMPR_NBR',
                           'OWNER_NBR', 'BL_STA_CD', 'MESSAGE'), USERS,
                 binds(B, 'BL_SHPMT_GNRL_DESC', 'CHOSEN_FUN', 'UPDATE_ITEMS'), LETTER),
              SAV, 'VSSL_BLS.PRE-UPDATE (+ PNLTY_STA.WHEN-VALIDATE-ITEM; HAWKMA refusal of Forms v19)'),
             (30, 'VSSL_BLS PRE-DELETE',
              'SPSS2120.VSSL_BLS_PRE_DELETE(%s, %s, P_PORT_TYPE => :P_PORT_TYPE, %s);' % (PK, binds(B, 'BL_SEQ', 'SHPG_AGNT_NBR'), USERS),
              DLT, 'VSSL_BLS.KEY-DELREC + PRE-DELETE + CGRI$CHK_VSSL_BLS'),
             (50, 'VSSL_BLS POST-INSERT', 'SPSS2120.DISABLE_MAFAME;', CRE, 'VSSL_BLS.POST-INSERT'),
             (60, 'VSSL_BLS POST-UPDATE',
              'SPSS2120.VSSL_BLS_POST_UPDATE(%s, %s);' % (PK, binds(B, 'BL_SEQ', 'STRG_LOC_CD', 'SHPMT_TYPE_CD', 'OLD_STRG_LOC_CD')),
              SAV, 'VSSL_BLS.POST-UPDATE'),
             (70, 'VSSL_BLS POST-DELETE', 'SPSS2120.DISABLE_MAFAME;', DLT, 'VSSL_BLS.POST-DELETE')],
         das=[
             ('BL_NBR WHEN-VALIDATE-ITEM', 'BL_NBR', [chk('BL_NBR_VALIDATION(%s, %s)' % (PK, binds(B, 'ROW_ID', 'BL_NBR')), items(B, 'ROW_ID', 'BL_NBR'))],
              'VSSL_BLS.BL_NBR.WHEN-VALIDATE-ITEM'),
             ('VSSL_BLS SHPG_AGNT_NBR WHEN-VALIDATE-ITEM', 'SHPG_AGNT_NBR', [
                 chk('BLS_SHPG_AGNT_NBR_VALIDATION(%s, %s, P_CURR_PORT_CD => :P_CURR_PORT_CD)' % (PK, binds(B, 'ROW_ID', 'SHPG_AGNT_NBR')),
                     items(B, 'ROW_ID', 'SHPG_AGNT_NBR')),
                 fos('SPSS2120.BLS_AGNT_WHEN_VALIDATE_ITEM(%s, %s, P_PORT_TYPE => :P_PORT_TYPE, %s);'
                     % (PK, binds(B, 'SHPG_AGNT_NBR', 'BL_STG_CD'), binds(B, 'AGNT_ARBC_NAME', 'PNLTY_STA_LOCKED')),
                     items(B, 'SHPG_AGNT_NBR', 'BL_STG_CD'), items(B, 'AGNT_ARBC_NAME', 'PNLTY_STA_LOCKED'))],
              'VSSL_BLS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (also after the Popup LOV)'),
             ('VSSL_BLS SHPMT_TYPE_CD WHEN-VALIDATE-ITEM', 'SHPMT_TYPE_CD', [
                 chk('BLS_SHPMT_TYPE_CD_VALIDATION(%s, %s)' % (PK, binds(B, 'SHPMT_TYPE_CD', 'SHPG_AGNT_NBR')), items(B, 'SHPMT_TYPE_CD', 'SHPG_AGNT_NBR')),
                 fos('SPSS2120.SHPMT_TYPE_WHEN_VALIDATE_ITEM(%s, P_CNTNRS_QTY_LOCKED => :P212002_CNTNRS_QTY_LOCKED);'
                     % binds(B, 'MFST_TYPE', 'SHPMT_TYPE_CD', 'BL_CNTNRS_QTY'),
                     items(B, 'MFST_TYPE', 'SHPMT_TYPE_CD', 'BL_CNTNRS_QTY'), items(B, 'BL_CNTNRS_QTY', 'CNTNRS_QTY_LOCKED'))],
              'VSSL_BLS.SHPMT_TYPE_CD.WHEN-VALIDATE-ITEM'),
             ('OWNER_NBR WHEN-VALIDATE-ITEM', 'OWNER_NBR', [
                 chk('OWNER_NBR_VALIDATION(%s, %s)' % (PK, binds(B, 'OWNER_NBR')), items(B, 'OWNER_NBR')),
                 fos('SPSS2120.OWNER_NBR_WHEN_VALIDATE_ITEM(%s, %s);' % (PK, binds(B, 'OWNER_NBR', 'OWNR_NM', 'IMPR_NBR')),
                     items(B, 'OWNER_NBR'), items(B, 'OWNR_NM', 'IMPR_NBR'))],
              'VSSL_BLS.OWNER_NBR.WHEN-VALIDATE-ITEM (also after the Popup LOV SHOW_BL_OWNERS)'),
             ('OWNR_NM WHEN-VALIDATE-ITEM', 'OWNR_NM', [
                 fos('SPSS2120.OWNR_NM_WHEN_VALIDATE_ITEM(%s, %s);' % (PK, binds(B, 'OWNR_NM', 'OWNER_NBR', 'CHOSEN_FUN')),
                     items(B, 'OWNR_NM', 'OWNER_NBR', 'CHOSEN_FUN'), items(B, 'OWNER_NBR'))],
              'VSSL_BLS.OWNR_NM.WHEN-VALIDATE-ITEM'),
             ('VSSL_BLS IMPR_NBR WHEN-VALIDATE-ITEM', 'IMPR_NBR', [
                 chk('BLS_IMPR_NBR_VALIDATION(%s, %s)' % (PK, binds(B, 'IMPR_NBR')), items(B, 'IMPR_NBR')),
                 fos('SPSS2120.IMPR_NBR_WHEN_VALIDATE_ITEM(%s, %s);' % (PK, binds(B, 'IMPR_NBR', 'OWNR_NM')),
                     items(B, 'IMPR_NBR', 'OWNR_NM'), items(B, 'OWNR_NM'))],
              'VSSL_BLS.IMPR_NBR.WHEN-VALIDATE-ITEM (also after the Popup LOV LOV_IMPR)'),
             ('FRGN_PORT_CD WHEN-VALIDATE-ITEM', 'FRGN_PORT_CD', [
                 chk('FRGN_PORT_CD_VALIDATION(%s)' % binds(B, 'CTRY_CD', 'FRGN_PORT_CD'), items(B, 'CTRY_CD', 'FRGN_PORT_CD')),
                 fos('SPSS2120.FRGN_PORT_WHEN_VALIDATE_ITEM(%s);' % binds(B, 'CTRY_CD', 'FRGN_PORT_CD', 'PORT_ENG_NAME'),
                     items(B, 'CTRY_CD', 'FRGN_PORT_CD'), items(B, 'PORT_ENG_NAME'))],
              'VSSL_BLS.FRGN_PORT_CD.WHEN-VALIDATE-ITEM'),
             ('BL_TOT_KG_WGT WHEN-VALIDATE-ITEM', 'BL_TOT_KG_WGT', [
                 chk('BL_TOT_KG_WGT_VALIDATION(%s, %s)' % (PK, binds(B, 'BL_SEQ', 'BL_TOT_KG_WGT')), items(B, 'BL_SEQ', 'BL_TOT_KG_WGT'))],
              'VSSL_BLS.BL_TOT_KG_WGT.WHEN-VALIDATE-ITEM'),
             ('BL_TOT_ITEMS WHEN-VALIDATE-ITEM', 'BL_TOT_ITEMS', [
                 chk('BL_TOT_ITEMS_VALIDATION(%s, %s)' % (PK, binds(B, 'BL_SEQ', 'BL_TOT_ITEMS')), items(B, 'BL_SEQ', 'BL_TOT_ITEMS')),
                 fos('SPSS2120.BL_TOT_ITEMS_VALIDATE_ITEM(%s);' % binds(B, 'MFST_TYPE', 'SHPMT_TYPE_CD', 'BL_TOT_ITEMS', 'BL_TOT_KG_WGT',
                                                                         'BL_RMRKS', 'BL_CNTNRS_QTY'),
                     items(B, 'MFST_TYPE', 'SHPMT_TYPE_CD', 'BL_TOT_ITEMS', 'BL_TOT_KG_WGT', 'BL_RMRKS', 'BL_CNTNRS_QTY'),
                     items(B, 'BL_RMRKS', 'BL_CNTNRS_QTY'))],
              'VSSL_BLS.BL_TOT_ITEMS.WHEN-VALIDATE-ITEM'),
             ('BL_CNTNRS_QTY WHEN-VALIDATE-ITEM', 'BL_CNTNRS_QTY', [
                 chk('BL_CNTNRS_QTY_VALIDATION(%s, %s)' % (PK, binds(B, 'BL_SEQ', 'BL_CNTNRS_QTY')), items(B, 'BL_SEQ', 'BL_CNTNRS_QTY'))],
              'VSSL_BLS.BL_CNTNRS_QTY.WHEN-VALIDATE-ITEM'),
             ('VSSL_BLS STRG_LOC_CD WHEN-VALIDATE-ITEM', 'STRG_LOC_CD', [
                 chk('BLS_STRG_LOC_CD_VALIDATION(%s, %s)' % (PK, binds(B, 'STRG_LOC_CD')), items(B, 'STRG_LOC_CD'))],
              'VSSL_BLS.STRG_LOC_CD.WHEN-VALIDATE-ITEM'),
             ('VSSL_BLS CTRY_CD WHEN-VALIDATE-ITEM', 'CTRY_CD', [
                 chk('BLS_CTRY_CD_VALIDATION(%s)' % binds(B, 'CTRY_CD'), items(B, 'CTRY_CD')),
                 fos('SPSS2120.BLS_CTRY_WHEN_VALIDATE_ITEM(%s);' % binds(B, 'CTRY_CD', 'CRTY_ARBC_NAME', 'FRGN_PORT_CD', 'PORT_ENG_NAME'),
                     items(B, 'CTRY_CD'), items(B, 'CRTY_ARBC_NAME', 'FRGN_PORT_CD', 'PORT_ENG_NAME'))],
              'VSSL_BLS.CTRY_CD.WHEN-VALIDATE-ITEM (the foreign port is cleared)'),
             ('DLVRY_PORT_CD WHEN-VALIDATE-ITEM', 'DLVRY_PORT_CD', [
                 chk('DLVRY_PORT_CD_VALIDATION(%s)' % binds(B, 'DLVRY_PORT_CD'), items(B, 'DLVRY_PORT_CD')),
                 fos('SPSS2120.DLVRY_PORT_WHEN_VALIDATE_ITEM(%s);' % binds(B, 'DLVRY_PORT_CD', 'PORT_NAME'), items(B, 'DLVRY_PORT_CD'),
                     items(B, 'PORT_NAME'))],
              'VSSL_BLS.DLVRY_PORT_CD.WHEN-VALIDATE-ITEM'),
             ('PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM', 'PORT_CNTRCTR_CD', [
                 chk('PORT_CNTRCTR_CD_VALIDATION(%s)' % binds(B, 'PORT_CNTRCTR_CD'), items(B, 'PORT_CNTRCTR_CD')),
                 fos('SPSS2120.CNTRCTR_WHEN_VALIDATE_ITEM(%s);' % binds(B, 'PORT_CNTRCTR_CD', 'PC_PORT_CNTRCTR_ANAME'),
                     items(B, 'PORT_CNTRCTR_CD'), items(B, 'PC_PORT_CNTRCTR_ANAME'))],
              'VSSL_BLS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM'),
             ('BUYER_NBR WHEN-VALIDATE-ITEM', 'BUYER_NBR', [
                 chk('BUYER_NBR_VALIDATION(%s, %s)' % (PK, binds(B, 'BUYER_NBR')), items(B, 'BUYER_NBR')),
                 fos('SPSS2120.BUYER_NBR_WHEN_VALIDATE_ITEM(%s, %s);' % (PK, binds(B, 'BUYER_NBR', 'BUYER_ARBC_NAME', 'BUYER_ENG_NAME')),
                     items(B, 'BUYER_NBR'), items(B, 'BUYER_ARBC_NAME', 'BUYER_ENG_NAME'))],
              'VSSL_BLS.BUYER_NBR.WHEN-VALIDATE-ITEM'),
             ('BL_UNLD_DT WHEN-VALIDATE-ITEM', 'BL_UNLD_DT', [
                 chk('BL_UNLD_DT_VALIDATION(%s, %s)' % (PK, binds(B, 'BL_UNLD_DT', 'CHOSEN_FUN')), items(B, 'BL_UNLD_DT', 'CHOSEN_FUN'))],
              'VSSL_BLS.BL_UNLD_DT.WHEN-VALIDATE-ITEM (date of the manifest unloading, days of MFST_DT_CHK_DAYS)'),
             ('TONS_QTY WHEN-VALIDATE-ITEM', 'TONS_QTY', [
                 chk('TONS_QTY_VALIDATION(%s)' % binds(B, 'MFST_TYPE', 'TONS_QTY'), items(B, 'MFST_TYPE', 'TONS_QTY'))],
              'VSSL_BLS.TONS_QTY.WHEN-VALIDATE-ITEM'),
             ('BARRELS_QTY WHEN-VALIDATE-ITEM', 'BARRELS_QTY', [
                 dict(action='NATIVE_ALERT', text='&P212002_MSG_885.',
                      when=('JAVASCRIPT_EXPRESSION', None, "$v('P212002_MFST_TYPE') == '3' && !(Number($v('P212002_BARRELS_QTY')) > 0)"))],
              'VSSL_BLS.BARRELS_QTY.WHEN-VALIDATE-ITEM (oil: STR.DISPARBMSG(18,885,ERROR) without RAISE - message only)')]),
]


CNTNRS_NRI = ('SPSS2120.CNTNRS_NEW_RECORD_INSTANCE(%s, %s, P_MOSAFANEH => :P_MOSAFANEH, V_USR_TYPE => :V_USR_TYPE, '
              'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, %s);'
              % (PK, binds(C, 'CURRENT_BL_SEQ', 'CNTNR_SEQ', 'SHPG_AGNT_NBR', 'CNTNR_TYPE_CD'),
                 binds(C, 'INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED', 'AGENT_LOCKED', 'SHPMT_TYPE_LOCKED',
                       'STRG_LOC_LOCKED', 'GOODS_WT_LOCKED', 'EMPTY_BL_VISIBLE', 'INSPCT_VISIBLE', 'INSPCT_LOCKED', 'MIN_TARE_WGT')))
ITEMS_NRI = ('SPSS2120.BL_ITEMS_NEW_RECORD_INSTANCE(%s, %s, V_USR_TYPE => :V_USR_TYPE, P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, %s);'
             % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'ACTL_WGT', 'VARIANCE_QTY', 'VARIANCE_WT', 'VARIANCE_STA_CD'),
                binds(I, 'INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED', 'CNTNR_SEQ_LOCKED', 'ITEM_WT')))
OWNER_NRI = ('SPSS2120.BL_OWNER_NEW_RECORD_INSTANCE(%s, %s, V_USR_TYPE => :V_USR_TYPE, %s);'
             % (PK, binds(O, 'CURRENT_BL_SEQ', 'OWNER_NBR'), binds(O, 'INSERT_ALLOWED', 'UPDATE_ALLOWED', 'DELETE_ALLOWED')))
INSPECTION_CONFIRM = 'سبق اختيار هذه الحاوية للفحص بالأشعة. هل تريد الغاء سجل الاحالة للفحص؟'

DIALOGS += [
    dict(page=C, block='VSSL_CNTNRS', table='VSSL_CNTNRS', title='الحاويات', width=1200, height=720, items=CNTNRS_ITEMS,
         hidden=CNTNRS_HIDDEN, tabs=[],
         src='SPSS2120.VSSL_CNTNRS (tab page CG$M_TAB_1_PAGE_2 الحاويات, single record, insert / update / delete)',
         before=DIALOG_COMMON_BEFORE(C) + [
             CURRENT_BL_PROC(C),
             (30, 'VSSL_CNTNRS POST-QUERY',
              'SPSS2120.VSSL_CNTNRS_POST_QUERY(%s, %s, %s);'
              % (PK, binds(C, 'CURRENT_BL_SEQ', 'CNTNR_SEQ', 'SHPG_AGNT_NBR', 'CNTNR_TYPE_CD', 'STRG_LOC_CD'),
                 binds(C, 'AGNT_ARBC_NAME', 'CNTNR_TYPE', 'XRAY_RESULT', 'EMPTY_BL_SEQ', 'EMPTY_BL_NBR', 'INSPECTION_COUNT')),
              ROW % C, 'VSSL_CNTNRS.POST-QUERY + WHEN-NEW-RECORD-INSTANCE XRAY_RESULT / EMPTY_BL_SEQ'),
             DIALOG_CONTEXT(C),
             (50, 'VSSL_CNTNRS WHEN-CREATE-RECORD',
              'SPSS2120.VSSL_CNTNRS_WHEN_CREATE_RECORD(%s, %s, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, %s);'
              % (PK, binds(C, 'CURRENT_BL_SEQ'), binds(C, 'SHPG_AGNT_NBR', 'AGNT_ARBC_NAME', 'STRG_LOC_CD', 'SHPMT_TYPE_CD',
                                                       'EMPTY_BL_SEQ', 'EMPTY_BL_NBR')),
              NEW % C, 'VSSL_CNTNRS.WHEN-CREATE-RECORD'),
             (60, 'VSSL_CNTNRS WHEN-NEW-RECORD-INSTANCE', CNTNRS_NRI, None,
              'VSSL_CNTNRS.WHEN-NEW-RECORD-INSTANCE + PRE-RECORD ADJ_1_COL'),
             FUNCTION_MODE(C, 'VSSL_CNTNRS'),
             (70, 'DELETE CONFIRM',
              ":P212003_DELETE_CONFIRM := CASE WHEN :P212003_INSPECTION_COUNT = 1 THEN '%s' ELSE '%s' END;"
              % (INSPECTION_CONFIRM, DELETE_CONFIRM), None,
              'VSSL_CNTNRS.KEY-DELREC (one X-ray inspection: USR_CONFIRM question; else FORM.KEY-DELREC)')],
         fun_items=[],
         fun_buttons=[('CD_04453', 'تحويل للأشعة', 'fa-crosshairs', 'SUBMIT', None, 'EXEC_FUN_CD_04453 (tab الحاويات)')],
         fun_after=[
             (15, 'CNTNRS FUNCTION',
              'SPSS2120.CNTNRS_FUNCTION(FUNCTION_CODE => :REQUEST, %s, %s, P_MOSAFANEH => :P_MOSAFANEH, %s, '
              'P_MESSAGE => :P212003_MESSAGE);'
              % (PK, binds(C, 'CNTNR_SEQ', 'CURRENT_BL_SEQ', 'INSPCT_REASONS_CD', 'INSPCT_REASONS'), USERS),
              ":REQUEST = 'CD_04453'", 'EXEC_FUN_CD_04453 (X-ray transfer of the container)')],
         close_extra=":REQUEST = 'CD_04453'",
         validations=[
             ('VSSL_CNTNRS WHEN-VALIDATE-RECORD', 'STRG_LOC_CD',
              'RETURN SPSS2120.CNTNRS_RECORD_VALIDATION(%s);' % binds(C, 'SHPMT_TYPE_CD', 'STRG_LOC_CD'), SAVE_REQ,
              'VSSL_CNTNRS.WHEN-VALIDATE-RECORD + STRG_LOC_CD.WHEN-VALIDATE-ITEM'),
             V(C, 'CNTNR_SEQ VALIDATION', 'CNTNR_SEQ',
               'CNTNR_SEQ_VALIDATION(%s, V_USR_TYPE => :V_USR_TYPE, P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR)' % PK,
               'VSSL_CNTNRS.CNTNR_SEQ.WHEN-VALIDATE-ITEM (new container: CHECK_CNTNR_AGNT)', CRE),
             V(C, 'VSSL_CNTNRS SHPG_AGNT_NBR VALIDATION', 'SHPG_AGNT_NBR',
               'CNTNRS_AGNT_NBR_VALIDATION(%s, %s)' % (PK, binds(C, 'ROW_ID', 'SHPG_AGNT_NBR')),
               'VSSL_CNTNRS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM'),
             V(C, 'CNTNR_MRK VALIDATION', 'CNTNR_MRK', 'CNTNR_MRK_VALIDATION(%s, %s)' % (PK, binds(C, 'ROW_ID', 'CNTNR_MRK')),
               'VSSL_CNTNRS.CNTNR_MRK.WHEN-VALIDATE-ITEM'),
             V(C, 'CNTNR_TYPE_CD VALIDATION', 'CNTNR_TYPE_CD', 'CNTNR_TYPE_CD_VALIDATION(%s)' % binds(C, 'CNTNR_TYPE_CD'),
               'VSSL_CNTNRS.CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM'),
             V(C, 'ACTL_TARE_WT VALIDATION', 'ACTL_TARE_WT', 'ACTL_TARE_WT_VALIDATION(%s)' % binds(C, 'CNTNR_TYPE_CD', 'ACTL_TARE_WT'),
               'VSSL_CNTNRS.ACTL_TARE_WT.WHEN-VALIDATE-ITEM'),
             V(C, 'GOODS_WT VALIDATION', 'GOODS_WT',
               'GOODS_WT_VALIDATION(%s, %s)' % (PK, binds(C, 'CNTNR_SEQ', 'SHPMT_TYPE_CD', 'GOODS_WT')),
               'VSSL_CNTNRS.GOODS_WT.WHEN-VALIDATE-ITEM')],
         after=[
             (10, 'VSSL_CNTNRS PRE-INSERT',
              'SPSS2120.VSSL_CNTNRS_PRE_INSERT(%s, %s, %s, %s);'
              % (PK, binds(C, 'CNTNR_MRK', 'CNTNR_SEQ', 'DEST_PORT_CD'), USERS, binds(C, 'CHOSEN_FUN')),
              CRE, 'VSSL_CNTNRS.PRE-INSERT'),
             (20, 'VSSL_CNTNRS PRE-UPDATE',
              'SPSS2120.VSSL_CNTNRS_PRE_UPDATE(%s, %s, %s, %s, %s);'
              % (PK, binds(C, 'ROW_ID', 'CURRENT_BL_SEQ', 'CNTNR_SEQ', 'CNTNR_MRK', 'SHPMT_TYPE_CD', 'EMPTY_BL_SEQ', 'CNTNR_TYPE',
                           'ACTL_TARE_WT', 'STRG_LOC_CD'), USERS, binds(C, 'CNTNR_TYPE_CD', 'GOODS_WT', 'CHOSEN_FUN'), LETTER),
              SAV, 'VSSL_CNTNRS.PRE-UPDATE'),
             (30, 'VSSL_CNTNRS PRE-DELETE',
              'SPSS2120.VSSL_CNTNRS_PRE_DELETE(%s, %s, %s);'
              % (PK, binds(C, 'CURRENT_BL_SEQ', 'CNTNR_SEQ', 'SHPMT_TYPE_CD', 'SHPG_AGNT_NBR'), USERS),
              DLT, 'VSSL_CNTNRS.KEY-DELREC + PRE-DELETE + CGRI$CHK_VSSL_CNTNRS'),
             (50, 'VSSL_CNTNRS POST-INSERT',
              'SPSS2120.VSSL_CNTNRS_POST_INSERT(%s, %s);'
              % (PK, binds(C, 'CURRENT_BL_SEQ', 'CNTNR_SEQ', 'SHPMT_TYPE_CD', 'CNTNR_TYPE', 'ACTL_TARE_WT', 'STRG_LOC_CD')),
              CRE, 'VSSL_CNTNRS.POST-INSERT'),
             (60, 'VSSL_CNTNRS POST-UPDATE', 'SPSS2120.VSSL_CNTNRS_POST_UPDATE;', SAV, 'VSSL_CNTNRS.POST-UPDATE'),
             (70, 'VSSL_CNTNRS POST-DELETE', 'SPSS2120.DISABLE_MAFAME;', DLT, 'VSSL_CNTNRS.POST-DELETE')],
         das=[
             ('VSSL_CNTNRS SHPG_AGNT_NBR WHEN-VALIDATE-ITEM', 'SHPG_AGNT_NBR', [
                 chk('CNTNRS_AGNT_NBR_VALIDATION(%s, %s)' % (PK, binds(C, 'ROW_ID', 'SHPG_AGNT_NBR')), items(C, 'ROW_ID', 'SHPG_AGNT_NBR')),
                 fos('SPSS2120.CNTNRS_AGNT_VALIDATE_ITEM(%s);' % binds(C, 'SHPG_AGNT_NBR', 'AGNT_ARBC_NAME'),
                     items(C, 'SHPG_AGNT_NBR'), items(C, 'AGNT_ARBC_NAME'))],
              'VSSL_CNTNRS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM'),
             ('CNTNR_MRK WHEN-VALIDATE-ITEM', 'CNTNR_MRK', [
                 chk('CNTNR_MRK_VALIDATION(%s, %s)' % (PK, binds(C, 'ROW_ID', 'CNTNR_MRK')), items(C, 'ROW_ID', 'CNTNR_MRK'))],
              'VSSL_CNTNRS.CNTNR_MRK.WHEN-VALIDATE-ITEM'),
             ('CNTNR_TYPE_CD WHEN-VALIDATE-ITEM', 'CNTNR_TYPE_CD', [
                 chk('CNTNR_TYPE_CD_VALIDATION(%s)' % binds(C, 'CNTNR_TYPE_CD'), items(C, 'CNTNR_TYPE_CD')),
                 fos('SPSS2120.CNTNR_TYPE_WHEN_VALIDATE_ITEM(%s);' % binds(C, 'CNTNR_TYPE_CD', 'CNTNR_TYPE', 'ACTL_TARE_WT', 'MIN_TARE_WGT'),
                     items(C, 'CNTNR_TYPE_CD', 'ACTL_TARE_WT'), items(C, 'CNTNR_TYPE', 'ACTL_TARE_WT', 'MIN_TARE_WGT'))],
              'VSSL_CNTNRS.CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (also after the Popup LOV LOV_CNTNR_TYPES)'),
             ('ACTL_TARE_WT WHEN-VALIDATE-ITEM', 'ACTL_TARE_WT', [
                 chk('ACTL_TARE_WT_VALIDATION(%s)' % binds(C, 'CNTNR_TYPE_CD', 'ACTL_TARE_WT'), items(C, 'CNTNR_TYPE_CD', 'ACTL_TARE_WT')),
                 fos('SPSS2120.ACTL_TARE_WT_VALIDATE_ITEM(%s);' % binds(C, 'SHPMT_TYPE_CD', 'ACTL_TARE_WT', 'GOODS_WT'),
                     items(C, 'SHPMT_TYPE_CD', 'ACTL_TARE_WT', 'GOODS_WT'), items(C, 'GOODS_WT'))],
              'VSSL_CNTNRS.ACTL_TARE_WT.WHEN-VALIDATE-ITEM'),
             ('VSSL_CNTNRS STRG_LOC_CD WHEN-VALIDATE-ITEM', 'STRG_LOC_CD', [
                 chk('CNTNRS_RECORD_VALIDATION(%s)' % binds(C, 'SHPMT_TYPE_CD', 'STRG_LOC_CD'), items(C, 'SHPMT_TYPE_CD', 'STRG_LOC_CD'))],
              'VSSL_CNTNRS.STRG_LOC_CD.WHEN-VALIDATE-ITEM'),
             ('GOODS_WT WHEN-VALIDATE-ITEM', 'GOODS_WT', [
                 chk('GOODS_WT_VALIDATION(%s, %s)' % (PK, binds(C, 'CNTNR_SEQ', 'SHPMT_TYPE_CD', 'GOODS_WT')),
                     items(C, 'CNTNR_SEQ', 'SHPMT_TYPE_CD', 'GOODS_WT'))],
              'VSSL_CNTNRS.GOODS_WT.WHEN-VALIDATE-ITEM')]),
    dict(page=I, block='VSSL_BL_ITEMS', table='VSSL_BL_ITEMS', title='الأصناف', width=1200, height=760, items=ITEMS_ITEMS,
         hidden=ITEMS_HIDDEN, tabs=[],
         src='SPSS2120.VSSL_BL_ITEMS (tab page CG$M_TAB_1_PAGE_3 الأصناف, items of the current BL, insert / update / delete)',
         before=DIALOG_COMMON_BEFORE(I) + [
             CURRENT_BL_PROC(I),
             (30, 'VSSL_BL_ITEMS POST-QUERY',
              'SPSS2120.VSSL_BL_ITEMS_POST_QUERY(%s, %s, %s);'
              % (PK, binds(I, 'BL_SEQ', 'CNTNR_SEQ', 'GDS_TYPE_CD', 'PKG_TYPE_CD'),
                 binds(I, 'ITEM_BL_SEQ', 'ITEM_BL_NO', 'L_VC_CNTNR_MRK', 'L_VC_CNTNR_TYPE_CD', 'L_CNTT_CNTNR_TYPE',
                       'L_VC_SHPG_AGNT_NBR', 'GDS_TYPE_DESC', 'PKG_TYPE_DESC')),
              ROW % I, 'VSSL_BL_ITEMS.POST-QUERY'),
             DIALOG_CONTEXT(I),
             (50, 'VSSL_BL_ITEMS WHEN-CREATE-RECORD',
              'SPSS2120.VSSL_BL_ITEMS_CREATE_RECORD(%s, %s, %s);'
              % (PK, binds(I, 'CURRENT_BL_SEQ'),
                 binds(I, 'BL_SEQ', 'ITEM_BL_SEQ', 'ITEM_BL_NO', 'ITEM_GDS_DESC', 'GDS_TYPE_CD', 'PKG_TYPE_CD', 'ITEM_MARK',
                       'REGSTRD_QTY', 'ACTL_QTY', 'REGSTRD_WT', 'ACTL_WGT', 'STRG_LOC_CD', 'DANGER_STA_CD', 'STRG_LOC_LOCKED')),
              NEW % I, 'VSSL_BL_ITEMS.WHEN-CREATE-RECORD'),
             (60, 'VSSL_BL_ITEMS WHEN-NEW-RECORD-INSTANCE', ITEMS_NRI, None, 'VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE'),
             FUNCTION_MODE(I, 'VSSL_BL_ITEMS')],
         fun_items=ITEMS_FUNCTION_ITEMS,
         fun_buttons=[
             ('CD50_INSRT_CNTNRS_GRP', 'إضافة مجموعة الحاويات', 'fa-cubes', 'SUBMIT', None,
              'EXEC_FUNS CD50_INSRT_CNTNRS_GRP (ADD_CNTNS_GRP_ITEMS)'),
             ('CD55_INSRT_CHASIH_GRP', 'إضافة مجموعة الشاسيهات', 'fa-car', 'SUBMIT', None,
              'EXEC_FUNS CD55_INSRT_CHASIH_GRP (INSERT_CHASIH_GROUP)')],
         fun_after=[
             (15, 'BL_ITEMS GROUP INSERT',
              'SPSS2120.BL_ITEMS_GROUP_INSERT(FUNCTION_CODE => :REQUEST, %s, %s, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
              'P_MESSAGE => :P212004_MESSAGE);'
              % (PK, binds(I, 'CURRENT_BL_SEQ', 'GDS_TYPE_CD', 'PKG_TYPE_CD', 'ITEM_GDS_DESC', 'ITEM_MARK', 'REGSTRD_QTY',
                           'ACTL_QTY', 'REGSTRD_WT', 'ACTL_WGT', 'STRG_LOC_CD', 'DANGER_STA_CD', 'ITEM_STA_CD', 'CNTNR_SEQ',
                           'SELECTED_CNTNRS', 'SH_COUNT')),
              ":REQUEST IN ('CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP')",
              'CD50_INSRT_CNTNRS_GRP / CD55_INSRT_CHASIH_GRP (the item of the dialog is the pattern of the group)')],
         close_extra=":REQUEST IN ('CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP')",
         create_extra=" AND NVL(:P212004_CHOSEN_FUN, 'X') NOT IN ('CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP')",
         validations=[
             V(I, 'ITEM_SEQ VALIDATION', 'ITEM_SEQ', 'ITEM_SEQ_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ')),
               'VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM (new item: more than BL_TOT_ITEMS -> 18-900)', CRE),
             V(I, 'GDS_TYPE_CD VALIDATION', 'GDS_TYPE_CD',
               'GDS_TYPE_CD_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'GDS_TYPE_CD', 'ITEM_MARK')),
               'VSSL_BL_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM / ITEM_MARK.WHEN-VALIDATE-ITEM (18-891)'),
             ('ITEM_MARK REQUIRED', 'ITEM_MARK',
              "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P212004_ITEM_MARK, ITEM_LABEL => 'علامة/شاسيه');",
              SAVE_REQ + " AND :P212004_MARK_REQUIRED = 'Y'",
              'VSSL_BL_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM SET_ITEM_PROPERTY(ITEM_MARK, REQUIRED, TRUE)'),
             V(I, 'PKG_TYPE_CD VALIDATION', 'PKG_TYPE_CD', 'PKG_TYPE_CD_VALIDATION(%s)' % binds(I, 'PKG_TYPE_CD'),
               'VSSL_BL_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM'),
             V(I, 'VSSL_BL_ITEMS CNTNR_SEQ VALIDATION', 'CNTNR_SEQ',
               'ITEMS_CNTNR_SEQ_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'CNTNR_SEQ')),
               'VSSL_BL_ITEMS.CNTNR_SEQ.WHEN-VALIDATE-ITEM'),
             V(I, 'REGSTRD_QTY VALIDATION', 'REGSTRD_QTY', 'REGSTRD_QTY_VALIDATION(%s)' % binds(I, 'REGSTRD_QTY'),
               'VSSL_BL_ITEMS.REGSTRD_QTY.WHEN-VALIDATE-ITEM'),
             V(I, 'ACTL_QTY VALIDATION', 'ACTL_QTY', 'ACTL_QTY_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'ACTL_QTY')),
               'VSSL_BL_ITEMS.ACTL_QTY.WHEN-VALIDATE-ITEM'),
             V(I, 'REGSTRD_WT VALIDATION', 'REGSTRD_WT', 'REGSTRD_WT_VALIDATION(%s)' % binds(I, 'REGSTRD_WT'),
               'VSSL_BL_ITEMS.REGSTRD_WT.WHEN-VALIDATE-ITEM'),
             V(I, 'ACTL_WGT VALIDATION', 'ACTL_WGT',
               'ACTL_WGT_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'CNTNR_SEQ', 'ACTL_WGT', 'ITEM_WT')),
               'VSSL_BL_ITEMS.ACTL_WGT.WHEN-VALIDATE-ITEM'),
             V(I, 'VSSL_BL_ITEMS STRG_LOC_CD VALIDATION', 'STRG_LOC_CD',
               'ITEMS_STRG_LOC_CD_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'STRG_LOC_CD')),
               'VSSL_BL_ITEMS.STRG_LOC_CD.WHEN-VALIDATE-ITEM -> CHK_BL_STRG')],
         after=[
             (10, 'VSSL_BL_ITEMS PRE-INSERT',
              'SPSS2120.VSSL_BL_ITEMS_PRE_INSERT(%s, %s, P_CURR_PORT_CD => :P_CURR_PORT_CD);'
              % (PK, binds(I, 'BL_SEQ', 'GDS_TYPE_CD', 'ITEM_MARK', 'STRG_LOC_CD', 'ITEM_SEQ', 'DEST_PORT_CD')),
              CRE, 'VSSL_BL_ITEMS.PRE-INSERT'),
             (20, 'VSSL_BL_ITEMS PRE-UPDATE',
              'SPSS2120.VSSL_BL_ITEMS_PRE_UPDATE(%s, %s, %s, %s, %s);'
              % (PK, binds(I, 'ROW_ID', 'BL_SEQ', 'ITEM_SEQ', 'CNTNR_SEQ', 'GDS_TYPE_CD', 'ITEM_MARK', 'REGSTRD_QTY', 'REGSTRD_WT'),
                 USERS, binds(I, 'CHOSEN_FUN'), LETTER),
              SAV, 'VSSL_BL_ITEMS.PRE-UPDATE (+ ACTION_CRCT_ITEM_QTY / _WT)'),
             (30, 'VSSL_BL_ITEMS PRE-DELETE',
              'SPSS2120.VSSL_BL_ITEMS_PRE_DELETE(%s, %s);' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ')),
              DLT, 'VSSL_BL_ITEMS.KEY-DELREC + PRE-DELETE'),
             (50, 'VSSL_BL_ITEMS POST-INSERT', 'SPSS2120.DISABLE_MAFAME;', CRE, 'VSSL_BL_ITEMS.POST-INSERT'),
             (60, 'VSSL_BL_ITEMS POST-UPDATE', 'SPSS2120.VSSL_BL_ITEMS_POST_UPDATE;', SAV, 'VSSL_BL_ITEMS.POST-UPDATE'),
             (70, 'VSSL_BL_ITEMS POST-DELETE', 'SPSS2120.DISABLE_MAFAME;', DLT, 'VSSL_BL_ITEMS.POST-DELETE')],
         das=[
             ('GDS_TYPE_CD WHEN-VALIDATE-ITEM', 'GDS_TYPE_CD', [
                 chk('GDS_TYPE_CD_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'GDS_TYPE_CD', 'ITEM_MARK')),
                     items(I, 'BL_SEQ', 'ITEM_SEQ', 'GDS_TYPE_CD', 'ITEM_MARK')),
                 fos('SPSS2120.GDS_TYPE_WHEN_VALIDATE_ITEM(%s, %s);'
                     % (PK, binds(I, 'BL_SEQ', 'GDS_TYPE_CD', 'GDS_TYPE_DESC', 'MARK_REQUIRED', 'PKG_TYPE_CD', 'PKG_TYPE_DESC',
                                  'ACTL_QTY', 'REGSTRD_QTY', 'CHOSEN_FUN')),
                     items(I, 'BL_SEQ', 'GDS_TYPE_CD', 'PKG_TYPE_CD', 'PKG_TYPE_DESC', 'ACTL_QTY', 'REGSTRD_QTY', 'CHOSEN_FUN'),
                     items(I, 'GDS_TYPE_DESC', 'MARK_REQUIRED', 'PKG_TYPE_CD', 'PKG_TYPE_DESC', 'ACTL_QTY', 'REGSTRD_QTY'))],
              'VSSL_BL_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM (also after the Popup LOV)'),
             ('ITEM_MARK WHEN-VALIDATE-ITEM', 'ITEM_MARK', [
                 chk('GDS_TYPE_CD_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'GDS_TYPE_CD', 'ITEM_MARK')),
                     items(I, 'BL_SEQ', 'ITEM_SEQ', 'GDS_TYPE_CD', 'ITEM_MARK'))],
              'VSSL_BL_ITEMS.ITEM_MARK.WHEN-VALIDATE-ITEM (18-891)'),
             ('PKG_TYPE_CD WHEN-VALIDATE-ITEM', 'PKG_TYPE_CD', [
                 chk('PKG_TYPE_CD_VALIDATION(%s)' % binds(I, 'PKG_TYPE_CD'), items(I, 'PKG_TYPE_CD')),
                 fos('SPSS2120.PKG_TYPE_WHEN_VALIDATE_ITEM(%s);' % binds(I, 'PKG_TYPE_CD', 'PKG_TYPE_DESC'),
                     items(I, 'PKG_TYPE_CD'), items(I, 'PKG_TYPE_DESC'))],
              'VSSL_BL_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM'),
             ('VSSL_BL_ITEMS CNTNR_SEQ WHEN-VALIDATE-ITEM', 'CNTNR_SEQ', [
                 chk('ITEMS_CNTNR_SEQ_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'CNTNR_SEQ')),
                     items(I, 'BL_SEQ', 'ITEM_SEQ', 'CNTNR_SEQ')),
                 fos('SPSS2120.ITEMS_CNTNR_VALIDATE_ITEM(%s, %s);'
                     % (PK, binds(I, 'BL_SEQ', 'CNTNR_SEQ', 'L_VC_CNTNR_MRK', 'L_VC_CNTNR_TYPE_CD', 'L_CNTT_CNTNR_TYPE',
                                  'L_VC_SHPG_AGNT_NBR', 'STRG_LOC_CD', 'STRG_LOC_LOCKED')),
                     items(I, 'BL_SEQ', 'CNTNR_SEQ', 'STRG_LOC_CD'),
                     items(I, 'L_VC_CNTNR_MRK', 'L_VC_CNTNR_TYPE_CD', 'L_CNTT_CNTNR_TYPE', 'L_VC_SHPG_AGNT_NBR', 'STRG_LOC_CD',
                           'STRG_LOC_LOCKED'))],
              'VSSL_BL_ITEMS.CNTNR_SEQ.WHEN-VALIDATE-ITEM (also after the Popup LOV)'),
             ('L_VC_CNTNR_MRK WHEN-VALIDATE-ITEM', 'L_VC_CNTNR_MRK', [
                 fos('SPSS2120.CNTNR_MRK_WHEN_VALIDATE_ITEM(%s, %s);'
                     % (PK, binds(I, 'L_VC_CNTNR_MRK', 'CNTNR_SEQ', 'L_VC_CNTNR_TYPE_CD', 'L_CNTT_CNTNR_TYPE')),
                     items(I, 'L_VC_CNTNR_MRK', 'CNTNR_SEQ'), items(I, 'CNTNR_SEQ', 'L_VC_CNTNR_TYPE_CD', 'L_CNTT_CNTNR_TYPE'))],
              'VSSL_BL_ITEMS.L_VC_CNTNR_MRK.WHEN-VALIDATE-ITEM'),
             ('REGSTRD_QTY WHEN-VALIDATE-ITEM', 'REGSTRD_QTY', [
                 chk('REGSTRD_QTY_VALIDATION(%s)' % binds(I, 'REGSTRD_QTY'), items(I, 'REGSTRD_QTY')),
                 fos('SPSS2120.REGSTRD_QTY_VALIDATE_ITEM(%s);' % binds(I, 'REGSTRD_QTY', 'ACTL_QTY', 'QTY_BALC'),
                     items(I, 'REGSTRD_QTY'), items(I, 'ACTL_QTY', 'QTY_BALC'))],
              'VSSL_BL_ITEMS.REGSTRD_QTY.WHEN-VALIDATE-ITEM'),
             ('ACTL_QTY WHEN-VALIDATE-ITEM', 'ACTL_QTY', [
                 chk('ACTL_QTY_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'ACTL_QTY')), items(I, 'BL_SEQ', 'ITEM_SEQ', 'ACTL_QTY')),
                 dict(action='SET_VALUE', item='P212004_QTY_BALC', js="$v('P212004_ACTL_QTY')")],
              'VSSL_BL_ITEMS.ACTL_QTY.WHEN-VALIDATE-ITEM (QTY_BALC := ACTL_QTY)'),
             ('REGSTRD_WT WHEN-VALIDATE-ITEM', 'REGSTRD_WT', [
                 chk('REGSTRD_WT_VALIDATION(%s)' % binds(I, 'REGSTRD_WT'), items(I, 'REGSTRD_WT')),
                 fos('SPSS2120.REGSTRD_WT_VALIDATE_ITEM(%s);' % binds(I, 'REGSTRD_WT', 'ACTL_WGT', 'WT_BALC'),
                     items(I, 'REGSTRD_WT'), items(I, 'ACTL_WGT', 'WT_BALC'))],
              'VSSL_BL_ITEMS.REGSTRD_WT.WHEN-VALIDATE-ITEM'),
             ('ACTL_WGT WHEN-VALIDATE-ITEM', 'ACTL_WGT', [
                 chk('ACTL_WGT_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'ITEM_SEQ', 'CNTNR_SEQ', 'ACTL_WGT', 'ITEM_WT')),
                     items(I, 'BL_SEQ', 'ITEM_SEQ', 'CNTNR_SEQ', 'ACTL_WGT', 'ITEM_WT')),
                 dict(action='SET_VALUE', item='P212004_WT_BALC', js="$v('P212004_ACTL_WGT')")],
              'VSSL_BL_ITEMS.ACTL_WGT.WHEN-VALIDATE-ITEM (WT_BALC := ACTL_WGT)'),
             ('VSSL_BL_ITEMS STRG_LOC_CD WHEN-VALIDATE-ITEM', 'STRG_LOC_CD', [
                 chk('ITEMS_STRG_LOC_CD_VALIDATION(%s, %s)' % (PK, binds(I, 'BL_SEQ', 'STRG_LOC_CD')), items(I, 'BL_SEQ', 'STRG_LOC_CD'))],
              'VSSL_BL_ITEMS.STRG_LOC_CD.WHEN-VALIDATE-ITEM')]),
    dict(page=O, block='BL_OWNER', table='BL_OWNERS', title='المالك', width=1100, height=720, items=OWNER_ITEMS,
         hidden=OWNER_HIDDEN, tabs=[],
         src='SPSS2120.BL_OWNER (base table BL_OWNERS, tab page CG$M_TAB_1_PAGE_4 المالك, insert / update / delete)',
         before=DIALOG_COMMON_BEFORE(O) + [
             CURRENT_BL_PROC(O),
             (30, 'BL_OWNER POST-QUERY',
              'SPSS2120.BL_OWNER_POST_QUERY(%s, %s, %s);'
              % (PK, binds(O, 'OWNER_NBR', 'IMPR_NBR', 'FP_CTRY_CD', 'FP_PORT_CD', 'FP_PORT_TYPE_CD', 'CTRY_CD', 'CITY_CD'),
                 binds(O, 'ARBC_IMPR_NAME', 'CRTY_ARBC_NAME', 'FP_PORT_ENG_NAME', 'CITY_ARB_NAME', 'BLS_COUNT')),
              ROW % O, 'BL_OWNER.POST-QUERY'),
             DIALOG_CONTEXT(O),
             (60, 'BL_OWNER WHEN-NEW-RECORD-INSTANCE', OWNER_NRI, None, 'BL_OWNER.WHEN-NEW-RECORD-INSTANCE'),
             (70, 'SAVE CONFIRM',
              ':P212005_SAVE_CONFIRM := CASE WHEN :P212005_BLS_COUNT > 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 283) END;', None,
              'BL_OWNER.PRE-UPDATE STR.DISPARBMSG(18,283,CONFIRM) for an owner with BLs')],
         validations=[
             V(O, 'FP_CTRY_CD VALIDATION', 'FP_CTRY_CD', 'FP_CTRY_CD_VALIDATION(%s)' % binds(O, 'FP_CTRY_CD'),
               'BL_OWNER.FP_CTRY_CD.WHEN-VALIDATE-ITEM'),
             V(O, 'FP_PORT_CD VALIDATION', 'FP_PORT_CD', 'FP_PORT_CD_VALIDATION(%s)' % binds(O, 'FP_CTRY_CD', 'FP_PORT_CD'),
               'BL_OWNER.FP_PORT_CD.WHEN-VALIDATE-ITEM'),
             V(O, 'CITY_CD VALIDATION', 'CITY_CD', 'CITY_CD_VALIDATION(%s)' % binds(O, 'FP_CTRY_CD', 'CITY_CD'),
               'BL_OWNER.CITY_CD.WHEN-VALIDATE-ITEM')],
         after=[
             (10, 'BL_OWNER PRE-INSERT',
              'SPSS2120.BL_OWNER_PRE_INSERT(%s, %s, %s);'
              % (PK, binds(O, 'FP_CTRY_CD', 'FP_PORT_CD', 'CITY_CD', 'OWNER_NAME', 'OWNER_NBR', 'DEST_PORT_CD', 'FP_PORT_TYPE_CD',
                           'CTRY_CD', 'OWNER_STD_NAME', 'OWNER_ENG_NAME'), USERS),
              CRE, 'BL_OWNER.PRE-INSERT'),
             (20, 'BL_OWNER PRE-UPDATE',
              'SPSS2120.BL_OWNER_PRE_UPDATE(%s, %s, %s);'
              % (PK, binds(O, 'OWNER_NBR', 'FP_CTRY_CD', 'FP_PORT_CD', 'CITY_CD', 'OWNER_NAME', 'FP_PORT_TYPE_CD', 'CTRY_CD',
                           'OWNER_STD_NAME', 'OWNER_ENG_NAME'), USERS),
              SAV, 'BL_OWNER.PRE-UPDATE + OWNER_NAME.WHEN-VALIDATE-ITEM'),
             (30, 'BL_OWNER PRE-DELETE',
              'SPSS2120.BL_OWNER_PRE_DELETE(%s, %s, %s);' % (PK, binds(O, 'OWNER_NBR'), USERS),
              DLT, 'BL_OWNER.PRE-DELETE'),
             (60, 'BL_OWNER POST-UPDATE', 'SPSS2120.DISABLE_MAFAME;', SAV, 'BL_OWNER.POST-UPDATE')],
         das=[
             ('BL_OWNER IMPR_NBR WHEN-VALIDATE-ITEM', 'IMPR_NBR', [
                 fos('SPSS2120.OWNER_IMPR_WHEN_VALIDATE_ITEM(%s, %s);' % (PK, binds(O, 'IMPR_NBR', 'ARBC_IMPR_NAME')),
                     items(O, 'IMPR_NBR'), items(O, 'ARBC_IMPR_NAME'))],
              'BL_OWNER.IMPR_NBR.WHEN-VALIDATE-ITEM (CGFK$CHK_BL_OWNER_BO_IMP_FK)'),
             ('FP_CTRY_CD WHEN-VALIDATE-ITEM', 'FP_CTRY_CD', [
                 chk('FP_CTRY_CD_VALIDATION(%s)' % binds(O, 'FP_CTRY_CD'), items(O, 'FP_CTRY_CD')),
                 fos('SPSS2120.FP_CTRY_WHEN_VALIDATE_ITEM(%s);' % binds(O, 'FP_CTRY_CD', 'CRTY_ARBC_NAME'), items(O, 'FP_CTRY_CD'),
                     items(O, 'CRTY_ARBC_NAME'))],
              'BL_OWNER.FP_CTRY_CD.WHEN-VALIDATE-ITEM'),
             ('FP_PORT_CD WHEN-VALIDATE-ITEM', 'FP_PORT_CD', [
                 chk('FP_PORT_CD_VALIDATION(%s)' % binds(O, 'FP_CTRY_CD', 'FP_PORT_CD'), items(O, 'FP_CTRY_CD', 'FP_PORT_CD')),
                 fos('SPSS2120.FP_PORT_WHEN_VALIDATE_ITEM(%s);' % binds(O, 'FP_CTRY_CD', 'FP_PORT_CD', 'FP_PORT_ENG_NAME'),
                     items(O, 'FP_CTRY_CD', 'FP_PORT_CD'), items(O, 'FP_PORT_ENG_NAME'))],
              'BL_OWNER.FP_PORT_CD.WHEN-VALIDATE-ITEM'),
             ('CITY_CD WHEN-VALIDATE-ITEM', 'CITY_CD', [
                 chk('CITY_CD_VALIDATION(%s)' % binds(O, 'FP_CTRY_CD', 'CITY_CD'), items(O, 'FP_CTRY_CD', 'CITY_CD')),
                 fos('SPSS2120.CITY_CD_WHEN_VALIDATE_ITEM(%s);' % binds(O, 'FP_CTRY_CD', 'CITY_CD', 'CITY_ARB_NAME'),
                     items(O, 'FP_CTRY_CD', 'CITY_CD'), items(O, 'CITY_ARB_NAME'))],
              'BL_OWNER.CITY_CD.WHEN-VALIDATE-ITEM')]),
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
    if it.get('tag'):
        p.append(('p_tag_attributes', q(it['tag'])))
    elif it.get('hijri'):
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
    # a tab page of a Tabs Container: template Blank with Attributes (the tab shows the title), as SPSS2110 and the real
    # 21.2 export f202604 (page 2210 D2210_TP1); user report 2026-12-03 "tabs not work", rule 4c.3i
    p += [('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
          ('p_plug_template', fid('BLANK') if parent else fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)),
          ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML'))]
    if condition:
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(condition)),
              ('p_plug_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('region display condition EXPRESSION + p_plug_display_when_cond2 PLSQL (tab pages of SPSS2110)')
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)

# ============================================================================= SPSS2120 builders
def lov_id(name):
    """id of a shared LOV of this export or of another 203530 export"""
    key = '%d:lov:%s' % (SHARED_BASE, name)
    return ref(key) if key in _ids else 'wwv_flow_api.id(%s)' % OTHER_LOV_IDS[name]

def tabs_region(pg, key, name, sid, seq, parent, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    # Static ID without '$' (CG_M_TAB_1 / CG_TAB_1 for the Forms canvases CG$M_TAB_1 / CG$TAB_1): the template writes it
    # into the HTML id and a jQuery id selector cannot take '$' (user report 2026-12-03, rule 4c.3i)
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

FUNCTION_PAGES = (PG_BLS, PG_CNTNRS, PG_ITEMS)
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
        # a locked item (Forms Enabled = false, no function opens it) gets no read-only condition: never entered, still submitted
        if pg in FUNCTION_PAGES and kind in EDITABLE and not x.get('tag'):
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

def dialog_page(d):
    pg = d['page']
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(modal_page(pg, '%s_%s' % (FORM, d['block']), '%s-%s' % (FORM, d['block'].replace('_', '-')), d['title'], d['height'], d['width'],
                 '%s - dialog of the single-record block %s / spec 2' % (d['src'], d['block'])))
    rk_ctrl, rk_ctx, rk_form = k(pg, 'CTRL_BLK'), k(pg, 'CONTEXT'), k(pg, 'FORM')
    A(hero_region(rk_ctrl, d['title'], 'CTRL_BLK', 5, '%s - buttons of the block (Forms toolbar / KEY-COMMIT, KEY-DELREC) / spec 3' % d['block']))
    A(static_region(rk_ctx, 'المانفيست', 'VSSL_MFSTS', 10, None,
                    'SPSS2120.VSSL_MFSTS (query-only master of the block %s: the manifest of the row) / spec 3' % d['block']))
    edit_ops = 'i:u:d'
    A(form_region(rk_form, d['title'], d['block'], 20, d['table'], edit_ops, d['src'] + ' / spec 3'))
    if d.get('fun_items'):
        A(static_region(k(pg, 'FUNCTION'), 'الوظيفة', 'FUNCTION', 25, None,
                        'SPSS2120 functions of the side menu that need data in the record (EXEC_FUNS) / spec 3',
                        ':P%d_CHOSEN_FUN IS NOT NULL' % pg))
    if d['tabs']:
        A(tabs_region(pg, k(pg, 'CG$TAB_1'), 'تفاصيل البوليصة', 'CG_TAB_1', 30, None,
                      'SPSS2120 tab canvas CG$TAB_1 of block %s / spec 3' % d['block']))
        for i, (t, sid, name, cond) in enumerate(d['tabs'], 1):
            A(static_region(k(pg, t), name, sid, i * 10, k(pg, 'CG$TAB_1'),
                            'SPSS2120 tab page %s (SETUP_MNSFT_TYPE / DISABLE_PTROL / DISABLE_IMP) / spec 3' % sid.replace('CG_', 'CG$'), cond))
    # items (Form region columns shown in the context / tab sub-regions)
    set_by_da = set()
    for name, item, acts, s in d['das']:
        for a in acts:
            set_by_da |= set(a.get('ret', [])) | ({a['item']} if a['action'] == 'SET_VALUE' else set())
    for c in page_items(pg, rk_form, d['items'] + d.get('fun_items', []), d['hidden'], set_by_da=set_by_da):
        A(c)
    UNCERTAIN.add('Form region items in sub-regions (context / tab pages): p_item_plug_id = sub-region, p_item_source_plug_id = Form region')
    A(computation(pg, 1, 'P%d_HIJRI_DATE_FORMAT' % pg, 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items'))
    if pg != C:
        A(computation(pg, 2, 'P%d_DELETE_CONFIRM' % pg, "'%s'" % DELETE_CONFIRM, 'FORM.KEY-DELREC confirmation text'))
    # buttons (page-specific: a dialog has no page 0 toolbar)
    ins, upd, dele = (":P%d_ROW_ID IS NULL AND :P%d_INSERT_ALLOWED = 'Y'" % (pg, pg),
                      ":P%d_ROW_ID IS NOT NULL AND :P%d_UPDATE_ALLOWED = 'Y'" % (pg, pg),
                      ":P%d_ROW_ID IS NOT NULL AND :P%d_DELETE_ALLOWED = 'Y'" % (pg, pg))
    save_confirm = pg == O
    A(button(pg, '%d:btn:CREATE' % pg, rk_ctrl, 10, 'CREATE', 'حفظ', 'fa-save', 'cg-b-save', 'SUBMIT',
             '%s INSERT (Forms toolbar SAVE on a new record; MAKE_BLOCK_FULL_OPERATION insert) / spec 5' % d['block'],
             ins + d.get('create_extra', '')))
    A(button(pg, '%d:btn:SAVE' % pg, rk_ctrl, 20, 'SAVE', 'حفظ التعديل', 'fa-pencil', 'cg-b-save',
             'DEFINED_BY_DA' if save_confirm or d.get('save_js') else 'SUBMIT',
             '%s UPDATE (Forms toolbar SAVE; MAKE_BLOCK_FULL_OPERATION update) / spec 5' % d['block'], upd))
    A(button(pg, '%d:btn:DELETE' % pg, rk_ctrl, 30, 'DELETE', 'حذف', 'fa-trash-o', 'cg-b-delete', 'DEFINED_BY_DA',
             '%s KEY-DELREC (confirmation, MAKE_BLOCK_FULL_OPERATION delete) / spec 5' % d['block'], dele))
    A(button(pg, '%d:btn:CANCEL' % pg, rk_ctrl, 40, 'CANCEL', 'إغلاق', 'fa-times', 'cg-b-clear', 'DEFINED_BY_DA',
             'Forms toolbar EXIT / back to the manifest / spec 5'))
    for i, (name, label, icon, action, confirm, s) in enumerate(d.get('fun_buttons', []), 1):
        cond = ":P%d_CHOSEN_FUN = '%s'" % (pg, 'BL_DECOMP' if name == 'DECOMP_NEXT' else name)
        if name in ('CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP'):
            cond += ' AND :P%d_ROW_ID IS NULL' % pg
        A(button(pg, '%d:btn:%s' % (pg, name), rk_ctrl, 50 + i * 10, name, label, icon, 'cg-b-save', action,
                 '%s (function of the side menu in the dialog) / spec 5' % s, cond))
    UNCERTAIN.add('dialog buttons CREATE / SAVE with p_button_action SUBMIT (request = button name) and a PL/SQL button condition')
    # validations
    for n, (name, item, code, cond, s) in enumerate(d['validations'], 1):
        A(validation(pg, n, name, item, code, cond, s))
    # processes
    form_dml = [('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')), ('p_attribute_08', q('Y'))]
    A(process('%d:proc:BH:Initialize form' % pg, 20, 'BEFORE_HEADER', 'Initialize form', None, None,
              '%s fetch of the row (P%d_ROW_ID) / spec 8' % (d['block'], pg), ptype='NATIVE_FORM_INIT', region=rk_form))
    for seq, name, code, cond, s in d['before']:
        A(process('%d:proc:BH:%s' % (pg, name), seq, 'BEFORE_HEADER', name, code, cond, '%s.%s / spec 8' % (FORM, s)))
    A(process('%d:proc:AH:KEEP' % pg, 10, 'AFTER_HEADER', 'G_LAST_PAGE KEEP', ':G_LAST_PAGE := 2120;', None,
              'f345 SCREEN ENTRY RESET keeps the open record only for <page> and <page>01; without this the manifest of 2120 is '
              'cleared (as IMPR1110 111002 / IMPR1125 112502) / standard 4'))
    for seq, name, code, cond, s in d['after'] + d.get('fun_after', []):
        A(process('%d:proc:AS:%s' % (pg, name), seq, 'AFTER_SUBMIT', name, code, cond, '%s.%s / spec 8' % (FORM, s)))
    A(process('%d:proc:AS:Process form' % pg, 40, 'AFTER_SUBMIT', 'Process form', None, DML_REQ,
              '%s DML (insert / update / delete of the row) / spec 8' % d['block'], ptype='NATIVE_FORM_DML', extra=form_dml,
              region=rk_form))
    A(process('%d:proc:AS:Close Dialog' % pg, 90, 'AFTER_SUBMIT', 'Close Dialog', None,
              DML_REQ + (' OR ' + d['close_extra'] if d.get('close_extra') else ''),
              'COMMIT + back to the block list of page 2120 (as IMPR1110 111002 Close Dialog) / spec 8', ptype='NATIVE_CLOSE_WINDOW',
              success='%s &P%d_MESSAGE.' % (SAVED, pg)))
    UNCERTAIN.add('NATIVE_CLOSE_WINDOW process with a success message (shown by the DIALOG CLOSED DA of page 2120)')
    # dynamic actions: item WHEN-VALIDATE-ITEMs, buttons, toolbar
    das = []
    for name, item, acts, s in d['das']:
        das.append((name, 'change', ('ITEM', 'P%d_%s' % (pg, item)), None, False, acts, s))
    if d.get('save_js'):
        das.append(('SAVE WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:SAVE' % pg), None, False,
                    [dict(action='JS', code=d['save_js'])],
                    'VSSL_BLS.PRE-UPDATE SUP_CHNG_BL_SHPMT_GNRL_DESC: STR.DISPARBMSG(18,279,CONFIRM) - the items get the '
                    'description too (P212002_UPDATE_ITEMS), then COMMIT'))
    for name, label, icon, action, confirm, s in d.get('fun_buttons', []):
        if action == 'DEFINED_BY_DA':
            das.append(('%s WHEN-BUTTON-PRESSED' % name, 'click', ('BUTTON', '%d:btn:%s' % (pg, name)), None, False,
                        [dict(action='NATIVE_CONFIRM', text=confirm), dict(action='SUBMIT', request=name)], s))
    if save_confirm:
        das.append(('SAVE WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:SAVE' % pg), None, False,
                    [dict(action='NATIVE_CONFIRM', text='&P%d_SAVE_CONFIRM.' % pg, when=('NOT_NULL', 'P%d_SAVE_CONFIRM' % pg, None)),
                     dict(action='SUBMIT', request='SAVE')],
                    'BL_OWNER.PRE-UPDATE STR.DISPARBMSG(18,283,CONFIRM) for an owner with BLs, then COMMIT'))
    das.append(('DELETE WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:DELETE' % pg), None, False,
                [dict(action='NATIVE_CONFIRM', text='&P%d_DELETE_CONFIRM.' % pg), dict(action='SUBMIT', request='DELETE')],
                '%s.KEY-DELREC (STR.DispAlert confirmation, Delete_record, COMMIT)' % d['block']))
    das.append(('CANCEL WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '%d:btn:CANCEL' % pg), None, False,
                [dict(action='NATIVE_DIALOG_CANCEL')], 'Forms EXIT (no change)'))
    for n, x in enumerate(das, 1):
        A(da(pg, n, *x))
    A(hide_toolbar(pg, (len(das) + 1) * 10))
    return block('application/pages/page_%05d' % pg, '\n'.join(P_))


# ============================================================================= page 2120 design (processes, DAs)
# the context of a function: the rows selected in the grids and the user (SPSS2120.CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS)
FUNCTION_CTX = ('P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, P_CNTNR_SEQ => :P2120_CNTNR_SEQ, '
                'P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, P_OWNER_NBR => :P2120_OWNER_NBR, '
                'P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_MODULE_ID => :P2120_MODULE_ID, V_USR_TYPE => :V_USR_TYPE, '
                'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_TYPE => :P_PORT_TYPE, P_MOSAFANEH => :P_MOSAFANEH, '
                + USERS)
FUNCTION_ITEMS_SUBMIT = ['P2120_BL_SEQ', 'P2120_CNTNR_SEQ', 'P2120_ITEM_BL_SEQ', 'P2120_ITEM_SEQ', 'P2120_OWNER_NBR',
                         'P2120_CURRENT_BLOCK', 'P2120_MODULE_ID']
# codes of PU EXEC_FUNS (TMPLT functions of SPSS2120 in SC_SYSTEM_OBJECTS); CD5_TRNFR2REVIEW is disabled in every block
FUNCTIONS = ['CD25_OPEN_MSTR_FRM', 'ISSUE_SHORT_CERTFY', 'PRINT_SHORT_CERTFY', 'CD10_DSP_CNTNR_BLS', 'CRRCT_CNTNR',
             'CD20_CRCT_CNTNR_MRK', 'CD30_DSP_BL_CNTNRS', 'APPROVE_BL_CRCT', 'CD35_ACPT_SPCL_BL', 'BL_BACK2AGNT',
             'BL_REVIW_DATA', 'SUBMIT_BL', 'CD40_CRCT_BL_UNLD_DT', 'CD45_OPEN_JRNLS_FRM', 'DEL_ALL_ITEMS', 'CRRCT_BL',
             'BL_DECOMP', 'CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP', 'CD60_DSP_OWNR_BLS', 'CD60_DSP_OWNR_CNTNRS',
             'CRCT_CNTNR_WT', 'CRCT_BL_WT', 'CRCT_BL_NBR', 'SUP_CHNG_BL_SHPMT_GNRL_DESC', 'SUP_CHNG_OWNR_NM',
             'SUP_CHNG_BL_UNLD_DT', 'CRCT_ITEM_QTY', 'CRCT_ITEM_WT', 'CHNG_ITEM_CNTNR', 'SUP_CHNG_ITEM_GDS_DESC',
             'SUP_CHNG_GDS_TYPE_CD', 'SUP_CHNG_PKG_TYPE_CD', 'CRCT_CHASIH', 'SUP_CHNG_CNTNR_TYPE', 'UPDT_ALL_ITEMS_DESC',
             'CANCL_BL_INSTS', 'RE_EXPORT_PAYMENT', 'MODIFY_WITH_DCLTN_ATCHD', 'TRNFR_BL_TO_ANTHR_MFST', 'FORCE_SAVE_CNTNR',
             'OPEN_BL_ACTNS_FRM', 'CRCT_UNLD_PORT', 'CRCT_BL_PNLTY_STAT', 'CRCT_SHPMT_TYPE', 'SHOW_BL_INSTS', 'CANCEL_BL',
             'UPD_CNTNR_STATUS', 'DEL_INDORSEMENT', 'CANCEL_OLD_CNTN', 'CD_04453', 'CD_04451']
CONFIRM_JS = ("if ($v('P2120_CONFIRM_TEXT')) { apex.message.confirm($v('P2120_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")
DISPATCH_JS = ("var t = $v('P2120_CALL_TARGET'), u = $v('P2120_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (t === '_blank') { window.open(u, '_blank'); } else if (u && t !== 'NONE') "
               "{ apex.navigation.redirect(u); }")
WNFI = 'SPSS2120.WHEN_NEW_FORM_INSTANCE(V_USR_TYPE => :V_USR_TYPE, P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR);'
PARAMS_ENTRY = ('SPSS2120.PARAMETERS_ENTRY(P_MFST_PORT_CD => :P_MFST_PORT_CD, P_MFST_NBR => :P_MFST_NBR, '
                'P_MFST_DT => :P_MFST_DT, P_MFST_STAT => :P_MFST_STAT, APP_P_MFST_TYPE => :P_MFST_TYPE, '
                'P_MOSAFANEH => :P_MOSAFANEH, V_USR_TYPE => :V_USR_TYPE, P_PAGE_PK => :P0_PAGE_PK);')
POST_QUERY = ('SPSS2120.POST_QUERY(P_PORT_CD => :P2120_PORT_CD, P_MFST_TYPE => :P2120_MFST_TYPE, P_MFST_NBR => :P2120_MFST_NBR, '
              'P_MFST_DT => :P2120_MFST_DT, P_SHIP_CD => :P2120_SHIP_CD, P_SHPG_AGNT_NBR => :P2120_SHPG_AGNT_NBR, '
              'P_PORT_NAME => :P2120_PORT_NAME, P_AGNT_ARBC_NAME => :P2120_AGNT_ARBC_NAME, '
              'P_L_SHP_VSSL_ARBC_NAME => :P2120_L_SHP_VSSL_ARBC_NAME, P_L_SHP_NTLY_CTRY_CD => :P2120_L_SHP_NTLY_CTRY_CD, '
              'P_FRAME_CNTNRS => :P2120_FRAME_CNTNRS);')
WCR = ('SPSS2120.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, APP_P_MFST_TYPE => :P_MFST_TYPE, '
       'P_PORT_CD => :P2120_PORT_CD, P_PORT_NAME => :P2120_PORT_NAME, P_MFST_TYPE => :P2120_MFST_TYPE);')
PROCESSES = [   # point, seq, name, code, condition, source
    ('BEFORE_HEADER', 15, 'PARAMETERS ENTRY', PARAMS_ENTRY, ':P_MFST_NBR IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE: manifest of the caller (P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT; P_MFST_STAT <= 1 -> 18-810)'),
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK',
     'SPSS2120.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK, APP_P_MFST_TYPE => :P_MFST_TYPE, P_MOSAFANEH => :P_MOSAFANEH, '
     'V_USR_TYPE => :V_USR_TYPE);', None,
     'f345 key (ROWID of VSSL_MFSTS, URL-safe from page 212001; block WHERE MFST_TYPE, MFST_STG_CD <> 1, P_MOSAFANEH)'),
    ('BEFORE_HEADER', 30, 'WHEN-NEW-FORM-INSTANCE', WNFI, None, 'FORM.WHEN-NEW-FORM-INSTANCE (agent user 18-70) + INIT_FORM'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P2120_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P2120_MODULE_ID, FORM_NAME => 'SPSS2120');", None,
     'f345 module id of the Page Functions list'),
    ('BEFORE_HEADER', 70, 'P0_PAGE_PK', ':P2120_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)'),
    ('BEFORE_HEADER', 80, 'Initialize form', None, None, 'block VSSL_MFSTS fetch (query only)'),
    ('BEFORE_HEADER', 82, 'POST-QUERY', POST_QUERY, ':P2120_ROW_ID IS NOT NULL', 'VSSL_MFSTS.POST-QUERY + PRE-RECORD CHECK_MFST_CNTNRS'),
    ('BEFORE_HEADER', 84, 'WHEN-CREATE-RECORD', WCR, ':P2120_ROW_ID IS NULL', 'VSSL_MFSTS.WHEN-CREATE-RECORD -> INIT_REC'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P2120_MODULE_ID, P_HERO_TITLE => :P2120_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)'),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS2120.PRE_QUERY(P_PORT_CD => :P2120_PORT_CD, P_MFST_TYPE => :P2120_MFST_TYPE, '
     'P_MFST_NBR => :P2120_MFST_NBR, P_MOSAFANEH => :P_MOSAFANEH, V_USR_TYPE => :V_USR_TYPE);\n:P2120_BL_SEQ := NULL;',
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (EXECUTE_QUERY of the manifest)'),
    ('AFTER_SUBMIT', 30, 'PRE-DELETE', 'SPSS2120.PRE_DELETE;', ":REQUEST = 'DELETE'",
     'block VSSL_MFSTS Delete Allowed = false (page 0 DELETE)'),
    ('AFTER_SUBMIT', 7, 'EXECUTE-FUNCTION',
     'SPSS2120.EXEC_FUNS(FUNCTION_CODE => :P2120_FUNCTION_CODE, %s, P_MESSAGE => :P2120_FUNCTION_MESSAGE);' % FUNCTION_CTX,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (data functions; TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P2120_FUNCTION_MESSAGE.'),
]
COMPUTATIONS_2120 = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
    ('DETAILS_INSERT', 'SPSS2120.DETAILS_INSERT_ALLOWED(P_PAGE_PK => :P0_PAGE_PK, P_PORT_TYPE => :P_PORT_TYPE, V_USR_TYPE => :V_USR_TYPE)',
     'insert rule of the detail blocks (P_PORT_TYPE 2, EDI manifest of an agent user) - add buttons'),
]
SEARCH_DIALOG_JS = ("apex.navigation.dialog($v('P0_SEARCH_URL'), {title: 'بحث', height: '800', width: '1800', "
                    "maxWidth: '100%', modal: true}, 't-Dialog-page--standard', apex.jQuery(document));")
OPEN_JS = "apex.navigation.redirect($v('P2120_CALL_URL'));"
GRID_KEYS = [g['key'] for g in GRIDS]
CLOSED_JS = "if (this.data && this.data.successMessage) { apex.message.showPageSuccess(this.data.successMessage.text); }"
DAS_2120 = [   # name, event, selection, client condition, fire on init, actions, source
    ('MFST_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2120_MFST_NBR'), ('NOT_NULL', None), False,
     [fos('SPSS2120.MFST_NBR_WHEN_VALIDATE_ITEM(P_PORT_CD => :P2120_PORT_CD, P_MFST_TYPE => :P2120_MFST_TYPE, '
          'P_MFST_NBR => :P2120_MFST_NBR, P_MFST_EXISTS => :P2120_MFST_EXISTS);',
          ['P2120_PORT_CD', 'P2120_MFST_TYPE', 'P2120_MFST_NBR'], ['P2120_MFST_EXISTS']),
      dict(action='SUBMIT', request='EXECUTE_QUERY', when=('EQUALS', 'P2120_MFST_EXISTS', 'Y')),
      dict(action='JS', code=SEARCH_DIALOG_JS, when=('EQUALS', 'P2120_MFST_EXISTS', 'M'))],
     'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (COUNT = 1 -> EXECUTE_QUERY; 0 -> 18-710; > 1 -> SHOW_MFST_LOV = search page 212001)'),
    ('VSSL_BLS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', '2120:plug:VSSL_BLS'), None, False,
     [dict(action='SET_VALUE', item='P2120_BL_SEQ',
           js="this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'BL_SEQ') : ''"),
      fos('NULL;  -- keeps the current BL in session state (dialogs 212003 - 212005)', ['P2120_BL_SEQ']),
      dict(action='NATIVE_REFRESH', region='2120:plug:VSSL_BL_ITEMS')],
     'current record of VSSL_BLS (:VSSL_BLS.BL_SEQ): VSSL_BL_ITEMS WHERE BL_SEQ = NVL(:VSSL_BLS.BL_SEQ, BL_SEQ) (Copy Value From)'),
] + [('%s CREATE-RECORD' % blk, 'click', ('BUTTON', '2120:btn:%s' % b), None, False,
      [fos("SPSS2120.OPEN_DIALOG(P_BLOCK => '%s', P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, APP_ID => :APP_ID, "
           "P_CALL_URL => :P2120_CALL_URL);" % blk, ['P2120_BL_SEQ'], ['P2120_CALL_URL']),
       dict(action='JS', code=OPEN_JS)], '%s (Forms toolbar INSERT_RECORD in the block)' % s)
     for b, label, icon, blk, cond, s in ADD_BUTTONS] + [
    ('VSSL_CNTNRS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', '2120:plug:VSSL_CNTNRS'),
     None, False,
     [dict(action='SET_VALUE', item='P2120_CNTNR_SEQ',
           js="this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'CNTNR_SEQ') : ''")],
     'current record of VSSL_CNTNRS (:VSSL_CNTNRS.CNTNR_SEQ of the functions)'),
    ('VSSL_BL_ITEMS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange',
     ('REGION', '2120:plug:VSSL_BL_ITEMS'), None, False,
     [dict(action='SET_VALUE', item='P2120_ITEM_BL_SEQ',
           js="this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'BL_SEQ') : ''"),
      dict(action='SET_VALUE', item='P2120_ITEM_SEQ',
           js="this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'ITEM_SEQ') : ''")],
     'current record of VSSL_BL_ITEMS (:VSSL_BL_ITEMS.BL_SEQ / ITEM_SEQ of the functions)'),
    ('BL_OWNER SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', '2120:plug:BL_OWNER'),
     None, False,
     [dict(action='SET_VALUE', item='P2120_OWNER_NBR',
           js="this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'OWNER_NBR') : ''")],
     'current record of BL_OWNER (:BL_OWNER.OWNER_NBR of the functions)'),
] + [('%s CURSOR' % g['block'], 'click', ('REGION', g['key']), None, False,
      [dict(action='SET_VALUE', item='P2120_CURRENT_BLOCK', static=g['block'])],
      'the block of the cursor (ADJ_FUNS CURR_BLOCK / topmost tab page of CG$M_TAB_1) = the grid clicked last')
     for g in GRIDS] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P2120_FUNCTION_CODE := '%s';\nSPSS2120.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, P_CONFIRM_TEXT => :P2120_CONFIRM_TEXT);"
          % (code, code, FUNCTION_CTX), FUNCTION_ITEMS_SUBMIT, ['P2120_FUNCTION_CODE', 'P2120_CONFIRM_TEXT']),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS record rules + the checks of PU EXEC_FUNS, then the CONFIRM of the function' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS2120.CALL_FUNCTION(FUNCTION_CODE => :P2120_FUNCTION_CODE, %s, APP_ID => :APP_ID, P_CALL_URL => :P2120_CALL_URL, '
          'P_CALL_TARGET => :P2120_CALL_TARGET, P_FUNCTION_PENDING => :P2120_FUNCTION_PENDING);' % FUNCTION_CTX,
          ['P2120_FUNCTION_CODE'] + FUNCTION_ITEMS_SUBMIT, ['P2120_CALL_URL', 'P2120_CALL_TARGET', 'P2120_FUNCTION_PENDING']),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit), CALL_FORM of a list / module / SUPPORT_ENTRY / the record '
     'in the function mode, REP.Run_Product of a report'),
    ('SUPPORT_ENTRY DIALOG CLOSED', 'apexafterclosedialog', ('DOCUMENT',),
     ('JAVASCRIPT_EXPRESSION', 'this.data && this.data.dialogPageId == 9001'), False,
     [fos('SPSS2120.CHOSEN_DIALOG(FUNCTION_CODE => :P2120_FUNCTION_PENDING, P_PAGE_PK => :P0_PAGE_PK, P_BL_SEQ => :P2120_BL_SEQ, '
          'P_CNTNR_SEQ => :P2120_CNTNR_SEQ, P_ITEM_BL_SEQ => :P2120_ITEM_BL_SEQ, P_ITEM_SEQ => :P2120_ITEM_SEQ, '
          'P_CURRENT_BLOCK => :P2120_CURRENT_BLOCK, P_CURR_PORT_CD => :P_CURR_PORT_CD, G_LETTER_NBR => :G_LETTER_NBR, '
          'APP_ID => :APP_ID, P_CALL_URL => :P2120_CALL_URL);',
          ['P2120_FUNCTION_PENDING', 'P2120_BL_SEQ', 'P2120_CNTNR_SEQ', 'P2120_ITEM_BL_SEQ', 'P2120_ITEM_SEQ',
           'P2120_CURRENT_BLOCK'], ['P2120_CALL_URL']),
      dict(action='JS', code="if ($v('P2120_CALL_URL')) { apex.navigation.redirect($v('P2120_CALL_URL')); }")],
     'CALL_FORM(SUPPORT_ENTRY) return of the support functions: :GLOBAL.LETTER_NBR set -> CHOSEN_FUN + GO_ITEM'),
    ('DIALOG CLOSED', 'apexafterclosedialog', ('DOCUMENT',), None, False,
     [dict(action='NATIVE_REFRESH', region=g) for g in GRID_KEYS] + [dict(action='JS', code=CLOSED_JS)],
     'COMMIT of a detail block: the block lists are queried again (Forms keeps the blocks in step)'),
]


# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS2120/f345_spss2120.sql
-- Generated by: Claude Code (scripts/gen_apex_spss2120.py, step 04) from
--               analysis/SPSS2120/SPSS2120_apex_page_spec.md, %s, form SPSS2120 (%s), phase 1 of 2
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: query-only native Form region on
--               VSSL_MFSTS (key ROWID), 4 read-only Interactive Grids in a Tabs Container, one modal Form dialog per
--               detail block (native Form region, key ROWID, i:u:d), shared LOVs on LOV_APX, FOS + native dynamic
--               actions, one-line calls into package SPSS2120 (version 001) and FORMS_APX (004).
-- Contents    : component export INTO application 203530: %d application items, %d LOVs, %d Text Messages,
--               pages 2120 (main), 212001 (search), 212002 VSSL_BLS, 212003 VSSL_CNTNRS, 212004 VSSL_BL_ITEMS,
--               212005 BL_OWNER. Reuses the page group SPSS (SPSS1100) and the LOVs %s.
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

def shared_components(W):
    b = []
    for name, s in APP_ITEMS:
        key = '%d:app:%s' % (SHARED_BASE, name)
        nid(key, 7)
        b.append(call('create_flow_item', [('p_id', ref(key)), ('p_name', q(name)), ('p_protection_level', q('I')),
                                           ('p_item_comment', q('Source: SPSS2120 ' + s + ' / spec 13'))]))
    W(block('application/shared_components/logic/application_items', '\n'.join(b)))
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, cols, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: SPSS2120 ' + s + ' / spec 6')]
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
        if name in taken:   # same constraint, other error (ORA-02292 text of a code-table form): FORMS_APX 005
            name = '%s_%s' % (name, re.search(r'ORA-(\d{5})', s).group(1))   # looks up <constraint>_<code> first
        nid(key, 3)
        W(block('application/shared_components/globalization/messages/' + name.lower(),
                call('create_message', [('p_id', ref(key)), ('p_name', q(name)),
                                        ('p_message_language', q('ar-sa')), ('p_message_text', q(text))],
                     'Source: SPSS2120.%s (constraint %s) / spec 11' % (s, name))))

def other_message_names():
    """Text Message names of the other component exports of the application (one name per message)."""
    names = set()
    for d in sorted(os.listdir(os.path.join(ROOT, 'apex'))):
        f = os.path.join(ROOT, 'apex', d, 'f345_%s.sql' % d.lower())
        if d != 'SPSS2120' and os.path.isfile(f):
            names |= set(re.findall(r"create_message\(\s*p_id=>[^\n]*\n,p_name=>'([^']+)'", open(f, encoding='utf-8').read()))
    return names


def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS2120.fmb (window CGSO$WINDOW_1, canvases CG$PAGE_1, CG$M_TAB_1, CG$TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS2120.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-list-alt" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">المنافيست البحرية</div><div class="cg-hero-t">&P2120_HERO_TITLE.</div>'
            '<div class="cg-hero-d">البوالص والحاويات والأصناف وملاك البوالص للمانفيست</div></div></div></div>')
    nid('2120:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('2120:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VSSL_MFSTS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS2120.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region(R_FORM, 'المانفيست', 'VSSL_MFSTS', 10, 'VSSL_MFSTS', None,
                  'SPSS2120.VSSL_MFSTS (master, single record, query only: Insert / Update / Delete Allowed = false; WHERE '
                  'MFST_TYPE of the menu, MFST_STG_CD <> 1; key mode ROWID) / spec 3'))
    UNCERTAIN.add('query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT')
    A(hero_region(R_ACTIONS, 'إضافة', 'DETAILS_ACTIONS', 20,
                  'add buttons of the detail blocks (Forms CREATE_RECORD in the block of the current tab) / spec 5', RECORD))
    for i, (b, label, icon, blk, cond, s) in enumerate(ADD_BUTTONS, 1):
        A(button(PG, '2120:btn:%s' % b, R_ACTIONS, i * 10, b, label, icon, 'cg-b-save', 'DEFINED_BY_DA',
                 'SPSS2120.%s / spec 5' % s, "%s AND :P2120_DETAILS_INSERT = 'Y'" % cond))
    A(tabs_region(PG, R_MTABS, TITLE, 'CG_M_TAB_1', 30, None,
                  'SPSS2120 tab canvas CG$M_TAB_1 (البوالص / الحاويات / الأصناف / المالك); the details need the queried manifest '
                  '/ spec 3', RECORD))
    UNCERTAIN.add('Tabs Container region (template 11621923018393869712) with IG sub-regions (p_parent_plug_id; as SPSS2110)')
    for g in GRIDS:
        P_.extend(list_grid(PG, g, R_MTABS, g['page']))
    nid('2120:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('2120:branch:STAY')), ('p_branch_name', q('SPSS2120 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:2120:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the manifest after EXECUTE_QUERY (P0_PAGE_PK kept) / spec 12'))]))
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in HEADER_ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        A(page_item(PG, R_FORM, seq, it, form_region=True))
    seq = 1000
    for name, col, dt, vp, default, s in HEADER_HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp, pk=(name == 'ROW_ID'),
                  default=default, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, R_FORM, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS_2120, 1):
        A(computation(PG, n, PI + item, expr, s))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for row in PROCESSES:
        point, seq, name, code, cond, s = row[:6]
        key = '2120:proc:%s:%s' % (point, name)
        if name == 'Initialize form':
            A(process(key, seq, point, name, None, None, 'SPSS2120 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=R_FORM))
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS2120 ' + s + ' / spec 8', success=row[6] if len(row) > 6 else None))
    for n, d in enumerate(DAS_2120, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('OPEN_DIALOG: APEX_PAGE.GET_URL of a modal page returns javascript:apex.navigation.dialog(...); '
                  'apex.navigation.redirect runs a javascript: URL')
    UNCERTAIN.add('DA on document apexafterclosedialog (closing a dialog opened by an IG link or an add button)')
    return block('application/pages/page_02120', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS2120 Enter-Query / Execute-Query of block VSSL_MFSTS + LOV form LOV_VSSL_MFSTS (SHOW_MFST_LOV) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('بحث')), ('p_region_name', q('VSSL_MFSTS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('SPSS2120.VSSL_MFSTS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='VSSL_MFSTS_SEARCH', title='المنافيست', seq=20, uid='212001000201', empty='لا توجد نتائج',
             sql=SEARCH_SQL, items='P212001_SEARCH', cols=SEARCH_COLUMNS,
             src='SPSS2120.VSSL_MFSTS block query (manifests of the menu type, stage <> 1) with the POST-QUERY names; one search '
                 'text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:2120:&SESSION.::&DEBUG.:2120:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P212001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: SPSS2120.VSSL_MFSTS query criteria (QBE of MFST_NBR, MFST_DT, SHPG_AGNT_NBR, SHIP_CD ...) as one text')))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of block VSSL_MFSTS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS2120 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'SPSS2120 EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P212001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'SPSS2120 KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P212001_SEARCH'))], refresh],
             'SPSS2120 TOOLBAR.CLEAR_ALL (search criteria) / spec 3')]:
        nid(ek, 8)
        A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(seq))] + trig + extra
               + [('p_da_event_comment', src(s))]))
        for i, a in enumerate(acts, 1):
            nid('%s:%d' % (ek, i * 10), 9)
            A(call('create_page_da_action', [('p_id', ref('%s:%d' % (ek, i * 10))), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                             ('p_action_sequence', str(i * 10)), ('p_execute_on_page_init', q('N'))] + a))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%d' % pg, '\n'.join(P_))

LIST_KEYS = ['P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT']
def list_where(alias, page):
    return ('%s.port_cd = :P%d_P_PORT_CD AND %s.mfst_type = :P%d_P_MFST_TYPE AND %s.mfst_nbr = :P%d_P_MFST_NBR\n'
            '   AND %s.mfst_dt = NVL(FORMS_APX.HIJRI_TEXT_TO_DATE(:P%d_P_MFST_DT), %s.mfst_dt)'
            % (alias, page, alias, page, alias, page, alias, page, alias))
LIST_DIALOGS = [
    dict(page=9006, form='LOV_CNTNR_BLS', title='قائمة البـــوالص', width=1000, keys=LIST_KEYS + ['P_CNTNR_SEQ'],
         caller='PU DSP_CNTNR_BLS (CD10_DSP_CNTNR_BLS)', block='BL_ITEMS', uid='900600000201',
         src='LOV_CNTNR_BLS.BL_ITEMS (VSSL_BL_ITEMS of the container, ORDER BY BL_SEQ; POST-QUERY one row per BL; '
             'CGFK$QRY_BL_ITEMS_VBI_VB_FK)',
         sql='\n'.join([
             'SELECT ROWIDTOCHAR(vb.ROWID) AS row_id, vb.bl_seq, vb.bl_nbr AS l_vb_bl_nbr,',
             '       vb.bl_shpmt_gnrl_desc AS l_vb_bl_shpmt_gnrl_desc, vb.owner_nbr AS l_vb_owner_nbr,',
             '       bo.owner_name AS l_bo_owner_name, sta.rv_meaning AS l_vb_bl_sta_name',
             '  FROM vssl_bls vb, bl_owners bo, cg_ref_codes sta',
             ' WHERE ' + list_where('vb', 9006),
             '   AND EXISTS (SELECT 1 FROM vssl_bl_items vbi',
             '                WHERE vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr',
             '                  AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq AND vbi.cntnr_seq = :P9006_P_CNTNR_SEQ)',
             '   AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr',
             '   AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr',
             "   AND sta.rv_domain (+) = 'BL_STATUS' AND sta.rv_low_value (+) = TO_CHAR(vb.bl_sta_cd)",
             ' ORDER BY vb.bl_seq']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('BL_SEQ', 'مسلسل', 'NUMBER', 'text'),
               ('L_VB_BL_NBR', 'رقم أصلي للبوليصة', 'VARCHAR2', 'text'), ('L_VB_BL_SHPMT_GNRL_DESC', 'وصف البضاعة', 'VARCHAR2', 'text'),
               ('L_VB_OWNER_NBR', 'المالك', 'NUMBER', 'text'), ('L_BO_OWNER_NAME', 'اسم المالك', 'VARCHAR2', 'text'),
               ('L_VB_BL_STA_NAME', 'حالة البوليصة', 'VARCHAR2', 'text')]),
    dict(page=9007, form='LOV_BL_CNTNRS', title='قائمة الحاويات', width=900, keys=LIST_KEYS + ['P_BL_SEQ'],
         caller='PU DSP_BL_CNTNRS (CD30_DSP_BL_CNTNRS)', block='BL_ITEMS', uid='900700000201',
         src='LOV_BL_CNTNRS.BL_ITEMS (VSSL_BL_ITEMS of the BL, ORDER BY CNTNR_SEQ; POST-QUERY one row per container; '
             'CGFK$QRY_BL_ITEMS_VBI_VC_FK)',
         sql='\n'.join([
             'SELECT ROWIDTOCHAR(vc.ROWID) AS row_id, vc.cntnr_seq, vc.cntnr_mrk AS l_vc_cntnr_mrk,',
             '       ct.cntnr_type AS l_cntt_cntnr_type',
             '  FROM vssl_cntnrs vc, cntnr_types ct',
             ' WHERE ' + list_where('vc', 9007),
             '   AND EXISTS (SELECT 1 FROM vssl_bl_items vbi',
             '                WHERE vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr',
             '                  AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq AND vbi.bl_seq = :P9007_P_BL_SEQ)',
             '   AND ct.cntnr_type_cd = vc.cntnr_type_cd',
             ' ORDER BY vc.cntnr_seq']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('CNTNR_SEQ', 'مسلسل الحاوية', 'NUMBER', 'text'),
               ('L_VC_CNTNR_MRK', 'العلامة المميزة', 'VARCHAR2', 'text'), ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2', 'text')]),
    dict(page=9008, form='LOV_BL_INSTS', title='قائمة التعليمات التي على البوالص', width=1200,
         keys=LIST_KEYS + ['P_BL_SEQ', 'P_BL_NBR'], caller='PU CALL_BL_INSTS (SHOW_BL_INSTS)', block='CSTMS_INSTS',
         uid='900800000201',
         src='LOV_BL_INSTS.CSTMS_INSTS (PRE-QUERY: instructions on a container of the BL or on its BL number; the dynamic SQL '
             'of the form written with binds)',
         sql='\n'.join([
             'SELECT ROWIDTOCHAR(ci.ROWID) AS row_id, ci.inst_isn, ci.inst_dt, st.rv_meaning AS mean_inst_status,',
             '       ci.inst_source, ci.sea_bl_nbr, ci.sea_cntnr_mrk, ci.notes',
             '  FROM cstms_insts ci, cg_ref_codes st',
             ' WHERE (ci.sea_bl_nbr = :P9008_P_BL_NBR',
             '        OR EXISTS (SELECT 1 FROM vssl_bl_items vbi, vssl_cntnrs vc',
             '                    WHERE vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr',
             '                      AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq',
             '                      AND ' + list_where('vbi', 9008),
             '                      AND vbi.bl_seq = :P9008_P_BL_SEQ AND vc.cntnr_mrk = ci.sea_cntnr_mrk))',
             "   AND st.rv_domain (+) = 'INSTRUCTION_STATUS' AND st.rv_low_value (+) = TO_CHAR(ci.inst_status)"]),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('INST_ISN', 'مسلسل التعليمة', 'NUMBER', 'text'),
               ('INST_DT', 'تاريخ التعليمة', 'DATE', 'text'), ('MEAN_INST_STATUS', 'حالة التعليمة', 'VARCHAR2', 'text'),
               ('INST_SOURCE', 'مصدر التعليمة', 'VARCHAR2', 'text'), ('SEA_BL_NBR', 'رقم البوليصة', 'VARCHAR2', 'text'),
               ('SEA_CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2', 'text'), ('NOTES', 'ملاحظات', 'VARCHAR2', 'text')]),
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
        ('p_page_comment', src('%s.fmb (LOV form, display only) called by SPSS2120 %s / spec 2' % (d['form'], d['caller']))),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: %s (CALL_FORM from SPSS2120)' % d['form']))
    ck = k(pg, 'CTRL_BLK')
    A(hero_region(ck, d['title'], 'CTRL_BLK', 10, '%s.CTRL_BLK (window title, PB_CANCEL; the parameters of the form) / spec 3'
                  % d['form']))
    g = dict(key=k(pg, 'IG'), block=d['block'], title=d['title'], seq=20, sql=d['sql'], uid=d['uid'],
             items=','.join('P%d_%s' % (pg, x) for x in d['keys']), cols=d['cols'],
             src='%s (display only; the OK button COPY_SELECTED_VALUES is not used by SPSS2120)' % d['src'])
    P_.extend(list_grid(pg, g, None, None))
    for i, x in enumerate(d['keys'], 1):
        A(page_item(pg, ck, i * 10, dict(name='P%d_%s' % (pg, x), kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
                                          comment='Source: %s :PARAMETER.%s (Add_Parameter of SPSS2120 %s)'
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
    text = tabs_container.fix(text)   # children of a Tabs Container in the slot Tabs (user request 2026-11-30)
    text = static_ids.fix(ig_popup_lov.fix(text))   # rule 4c.3i (user 2026-12-03)
    text = ig_column_action.fix(text)   # grid columns: native Execute Server-side Code, not FOS (user report 2026-11-30)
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
    for n in ('SSO_APP_USER', 'P_CURR_PORT_CD', 'P_GLOBAL_V_WS_ID', 'V_USR_TYPE', 'P_PORT_TYPE', 'P_MFST_TYPE',
              'P_SHPG_AGNT_NBR', 'P_JOB_ID', 'G_LAST_PAGE'):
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
    for m in re.finditer(r'SPSS2120\.([A-Z_0-9]+)(\(([^()]*(?:\([^()]*\)[^()]*)*)\))?', code):
        name, args = m.group(1), m.group(3) or ''
        if name not in members:
            problems.append('SPSS2120.%s not in spss2120_spec.sql' % name)
            continue
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if given - members[name]:
            problems.append('call SPSS2120.%s: unknown parameters %s' % (name, sorted(given - members[name])))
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS2120', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS2120', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
