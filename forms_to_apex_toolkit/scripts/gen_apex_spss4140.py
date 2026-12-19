# -*- coding: utf-8 -*-
"""
gen_apex_spss4140.py - step 04: APEX 21.2 component export of SPSS4140 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS4140 (items and containers of a bonded-area storage request whose goods come from the customs yard,
GOODS_ORIGIN_CD 1, opened by SPSS4120 function OPEN_OUT_ITEMS with P_PORT_CD / P_REQ_NBR / P_REQ_DT): the header
BA_STRG_REQS (single record, query only) and on the tab canvas CG$M_TAB_1 the detail blocks BA_STRG_REQ_ITEMS (a
manifest BL attached on insert, detached on delete) and BA_STRG_CNTNRS (alternate containers of status 3), plus the
side-menu functions CNTNR_UNPACK, ADD_NEW_CNTNR, MV_ALL_ITEMS_TO_NEW_CNTNR and MV_ITEM_TO_NEW_CNTNR. Layout: page 4140 =
hero + header Form region (fetch only) + Tabs Container CG$M_TAB_1 with the editable Interactive Grids
BA_STRG_REQ_ITEMS and BA_STRG_CNTNRS (row saves in SPSS4140.*_SAVE_ROW). No search page (the request comes from the
caller, spec D2).
Cloned from scripts/gen_apex_spss4130.py (header by caller parameters, tabs, helpers, checks) + the Popup LOV grid
columns with Additional Outputs / cascade / Select List / Text Field outputs of gen_apex_spss2110.py, the grid
selection DAs of gen_apex_spss3140.py and the function DAs of gen_apex_spss4120.py.

Design: analysis/SPSS4140/SPSS4140_apex_page_spec.md. The design data is in this file (HEADER_ITEMS, GRIDS,
PROCESSES ...): change it here and re-run.

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOVs, items, ids)
  apex/*/f345_*.sql                   every component export (id clashes, Text Message names)
  plsql/SPSS4140/spss4140_spec.sql    members of package SPSS4140 (checks)
Writes
  apex/SPSS4140/f345_spss4140.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS4140/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss4140.py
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
import ig_popup_lov     # grid columns: Static ID = name; a column that receives a value is settable (CLAUDE.md 3i)
import static_ids       # no $ in a Static ID (jQuery id selectors; user report 2026-12-03 SPSS2110)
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
PKG = os.path.join(ROOT, 'plsql', 'SPSS4140', 'spss4140_spec.sql')
OUT = os.path.join(ROOT, 'apex', 'SPSS4140', 'f345_spss4140.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + 'SPSS4140' + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
DATE, STAMP = '2026-12-05', '20261205000000'
FORM = 'SPSS4140'
PG = 4140
PI = 'P4140_'
SHARED_BASE = 84140                # SPSS forms: 8 + form number
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
TITLE = 'أصناف وحاويات طلب التخزين الواردة من الساحة الجمركية'

F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322')
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI
SAVED = 'تم الحفظ بنجاح'

# ============================================================================= design data (spec sections 4-12)
APP_ITEMS = []      # no :GLOBAL / cross-page parameter needs an application item (caller parameters = page items)
LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS4140_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P4140_PORT_CD', P_MFST_TYPE_ITEM='MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'السنة', 'NUMBER'), ('MFST_DT', 'تاريخه', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'), ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'BA_STRG_REQ_ITEMS.MFST_NBR2.KEY-LISTVAL / MFST_NBR_LOV -> PU SHOW_VSSL_MNFST_LOV / MNFST_LOV (LOV form LOV_VSSL_MFSTS: '
     'P_PORT_CD, P_MFST_TYPE; :GLOBAL.MFST_NBR / MFST_DT / ARRVL_DT / VSSL_ARBC_NAME / VYG_NBR = Additional Outputs; bound '
     'to P4140_PORT_CD and the grid column MFST_TYPE - another page needs its own LOV)'),
    ('LOV_STORAGE_REQUEST_BLS', lov_apx.call('LOV_STORAGE_REQUEST_BLS', P_PORT_ITEM='P4140_PORT_CD', P_MFST_TYPE_ITEM='MFST_TYPE',
                                             P_MFST_NBR_ITEM='MFST_NBR2', P_MFST_DT_ITEM='MFST_DT2',
                                             P_DIRECTION_ITEM='P4140_STRG_DIRECTION_CD'),
     [('D', 'مسلسل البوليصة', 'NUMBER'), ('BL_NBR', 'رقمها الأصلي', 'VARCHAR2'), ('OWNER_NAME', 'اسم المالك', 'VARCHAR2'),
      ('BL_TOT_ITEMS', 'عدد الأصناف', 'NUMBER'), ('BL_TOT_KG_WGT', 'الوزن', 'NUMBER'), ('STRG_LOC_CD', 'موقع التخزين', 'NUMBER')],
     'BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL / BL_SEQ_BTN (LOV form LOV_VSSL_BLS: P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, '
     'P_STRG_LOC_CD 3 for STRG_DIRECTION_CD 4 else 1; :GLOBAL.BL_SEQ / BL_NBR / BL_TOT_ITEMS / BL_TOT_KG_WGT = Additional '
     'Outputs; bound to P4140_PORT_CD / P4140_STRG_DIRECTION_CD and the grid columns MFST_TYPE / MFST_NBR2 / MFST_DT2)'),
    ('SPSS4140_BL_ITEMS', lov_apx.call('LOV_MANIFEST_BL_ITEMS', P_PORT_ITEM='P4140_PORT_CD', P_MFST_TYPE_ITEM='MFST_TYPE',
                                       P_MFST_NBR_ITEM='MFST_NBR2', P_MFST_DT_ITEM='MFST_DT2', P_BL_SEQ_ITEM='BL_SEQ2'),
     [('D', 'مسلسل الصنف', 'NUMBER'), ('ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2'), ('ITEM_MARK', 'العلامة', 'VARCHAR2'),
      ('CNTNR_SEQ', 'مسلسل الحاوية', 'NUMBER'), ('CNTNR_MRK', 'العلامة المميزة', 'VARCHAR2')],
     'BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL / BL_ITEMS_SEQ_BUT (GOODS_ORIGIN_CD 2: LOV form LOV_VSSL_BL_ITEMS, '
     ':GLOBAL.ITEM_SEQ; P_BL_SEQ = BL_SEQ2, spec D7)'),
    ('LOV_BA_ALTERNATE_CNTNRS', lov_apx.call('LOV_BA_ALTERNATE_CNTNRS', P_PORT_ITEM='P4140_PORT_CD',
                                             P_REQ_NBR_ITEM='P4140_STRG_REQ_NBR', P_REQ_DT_ITEM='P4140_STRG_REQ_DT'),
     [('D', 'مسلسل الحاوية بالطلب', 'NUMBER'), ('CNTNR_MRK', 'العلامة المميزة', 'VARCHAR2'), ('GDS_WGT', 'وزن البضاعة', 'NUMBER')],
     'PU SHOW_BA_CNTNR_LOV / SHOW_NEW_CNTNR_LOV (LOV form LOV_BA_STRG_CNTNRS with P_CNTNR_STA 3: the alternate containers '
     'of the request; bound to P4140_PORT_CD / STRG_REQ_NBR / STRG_REQ_DT)'),
]
REUSED_LOVS = ['LOV_REQUEST_STATUS', 'LOV_BA_GDS_ORIGINS', 'LOV_BA_DIRECTION_TYPES', 'LOV_CNTNR_TYPES', 'LOV_MFST_TYPES']
C5 = 'Cannot delete <p1> while dependent <p2> exists'
C6 = 'Row exists already with same <p1>'
C13 = 'This <p1> does not exist'
MESSAGES = [  # ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO texts of the columns written here; name, text, source (ORA code)
    ('SRI_VBI_FK', cic_amsg.msg_get_text(13, C13, 'MFST_TYPE,BL_ITEM_SEQ,BL_SEQ,MFST_NBR'), 'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02291)'),
    ('SRI_TS_FK', 'مسلسل ارسالية منقولة غير صحيح', 'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02291)'),
    ('SRI_SGT_FK', cic_amsg.msg_get_text(13, C13, 'نوع البضاعة'), 'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02291)'),
    ('SRI_REPRQ_FK', 'رقم الطلب غير صحيح', 'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02291)'),
    ('SRI_PT_FK', cic_amsg.msg_get_text(13, C13, 'نوع الطرد'), 'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02291)'),
    ('SRI_CHNG_BSC_FK', 'خطأ في رمز الحاوية البديلة بالايداع', 'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02291)'),
    ('SRI_BSC_FK', 'مسلسل حاوية غير موجود', 'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02291)'),
    ('SRI_BASR_FK', 'رقم الطلب غير صحيح', 'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02291)'),
    ('RRI_SRI_FK', cic_amsg.msg_get_text(5, C5, 'أصنا', 'أصناف ناتجة عن التغليف بالايداع'),
     'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02292)'),
    ('OTI_SRI_FK', cic_amsg.msg_get_text(5, C5, 'BA_STRG_REQ_ITEMS', 'BA_OUT_ITEMS'), 'BA_STRG_REQ_ITEMS.ON-ERROR (ORA-02292)'),
    ('SRI_PK', cic_amsg.msg_get_text(6, C6, 'المسلسل بالطلـب,رقم طلب التخزين,تاريخ ال'), 'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
    ('BSC_VC_FK', 'مسلسل غير صحيح', 'BA_STRG_CNTNRS.ON-ERROR (ORA-02291)'),
    ('BSC_TS_FK', 'مسلسل ارساليه منقوله غير صحيح', 'BA_STRG_CNTNRS.ON-ERROR (ORA-02291)'),
    ('BSC_CT_FK', 'رمز غير صحيح', 'BA_STRG_CNTNRS.ON-ERROR (ORA-02291)'),
    ('BSC_BASR_FK', 'رقم الطلب غير صحيح', 'BA_STRG_CNTNRS.ON-ERROR (ORA-02291)'),
    ('SRI_BSC_FK', cic_amsg.msg_get_text(5, C5, 'BA_STRG_CNTNRS', 'BA_STRG_REQ_ITEMS'), 'BA_STRG_CNTNRS.ON-ERROR (ORA-02292)'),
    ('BSC_PK', cic_amsg.msg_get_text(6, C6, 'رقم طلب التخزين,تاريخ الطلب,رمز جمرك الت'), 'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
]
DECIMAL_ITEMS = ()

# ----------------------------------------------------------------------------- page 4140
R_FORM, R_TABS = '4140:plug:BA_STRG_REQS', '4140:plug:CG$M_TAB_1'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'
R_ITEMS, R_CNTNRS = '4140:plug:BA_STRG_REQ_ITEMS', '4140:plug:BA_STRG_CNTNRS'
RECORD = ':P0_PAGE_PK IS NOT NULL'
HIJRI = '&P4140_HIJRI_DATE_FORMAT.'
USERS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'
# items in canvas order: region, name, column, type, label, data type, newline, span, extra
HEADER_ITEMS = [
    (R_FORM, 'PORT_CD', 'PORT_CD', 'NATIVE_DISPLAY_ONLY', 'جمــــرك التسجيــل', 'NUMBER', True, 2,
     dict(send=True, src='BA_STRG_REQS.PORT_CD (Required, INIT_FORM not entrable; never saved here)')),
    (R_FORM, 'L_SDP_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الميناء', None, False, 4,
     dict(src='BA_STRG_REQS.L_SDP_PORT_NAME (non-database; POST-QUERY CGFK$QRY_BA_STRG_REQS_BASR_SDP)')),
    (R_FORM, 'REQ_STA_CD', 'REQ_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حــــالــــة الـطـلــب', 'NUMBER', False, 6,
     dict(default='1', lov='LOV_REQUEST_STATUS', send=True,
          src='BA_STRG_REQS.REQ_STA_CD (list item 1-6, CG_REF_CODES REQUEST_STATUS; INIT_FORM not entrable; 4 / 6 make both '
              'grids query only)')),
    (R_FORM, 'STRG_REQ_NBR', 'STRG_REQ_NBR', 'NATIVE_DISPLAY_ONLY', 'رقـم طلب التخزيــن', 'NUMBER', True, 2,
     dict(send=True, src='BA_STRG_REQS.STRG_REQ_NBR (Update Allowed = false; KEY-NEXT-ITEM / KEY-LISTVAL LOV_BA_STRG_REQS '
                         'not converted: the request comes from SPSS4120, spec D2)')),
    (R_FORM, 'STRG_REQ_DT', 'STRG_REQ_DT', 'NATIVE_DISPLAY_ONLY', 'بتاريـــخ', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='BA_STRG_REQS.STRG_REQ_DT (CGSO$HDATE_ARB_DO, Hijri, Insert / Update Allowed = false)')),
    (R_FORM, 'OWNER_NAME', 'OWNER_NAME', 'NATIVE_DISPLAY_ONLY', 'اســـــم الـمـــــالـك', 'VARCHAR2', False, 8,
     dict(send=True, src='BA_STRG_REQS.OWNER_NAME (display only)')),
    (R_FORM, 'GOODS_ORIGIN_CD', 'GOODS_ORIGIN_CD', 'NATIVE_DISPLAY_ONLY', 'جهة ورود البضاعة', 'NUMBER', True, 6,
     dict(default='1', lov='LOV_BA_GDS_ORIGINS', send=True,
          src='BA_STRG_REQS.GOODS_ORIGIN_CD (list item 1-3, display only; 2 = one BL item per row, manifest type 6; its '
              'WHEN-VALIDATE-ITEM shows tab pages that do not exist in this form - spec D3)')),
    (R_FORM, 'STRG_DIRECTION_CD', 'STRG_DIRECTION_CD', 'NATIVE_DISPLAY_ONLY', 'الغرض من الايــداع', 'NUMBER', False, 6,
     dict(default='1', lov='LOV_BA_DIRECTION_TYPES', send=True,
          src='BA_STRG_REQS.STRG_DIRECTION_CD (list 1-6, display only; 4 = transhipment BLs in the BL list)')),
    (R_FORM, 'STRG_REQ_RMRKS', 'STRG_REQ_RMRKS', 'NATIVE_DISPLAY_ONLY', 'مـلاحظـــــــــــــات', 'VARCHAR2', True, 8,
     dict(send=True, src='BA_STRG_REQS.STRG_REQ_RMRKS (display only)')),
    (R_FORM, 'NEW_CNTNR_SEQ', None, 'NATIVE_POPUP_LOV', 'الحاوية البديلة', 'NUMBER', False, 4,
     dict(lov='LOV_BA_ALTERNATE_CNTNRS', maxlen=5, lov_null='YES',
          src='LOV form LOV_BA_STRG_CNTNRS (P_CNTNR_STA 3) of PU SHOW_BA_CNTNR_LOV / SHOW_NEW_CNTNR_LOV: the alternate '
              'container of the functions MV_ALL_ITEMS_TO_NEW_CNTNR / MV_ITEM_TO_NEW_CNTNR (:GLOBAL.STRD_CNTNR_SEQ; '
              'APEX page item, spec D5)')),
]
HEADER_HIDDEN = [   # name, column, data type, value protected, default, source
    ('ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'BA_STRG_REQS ROWID (Form region primary key, = P0_PAGE_PK)'),
    ('DCLTN_STATS_ISN', 'DCLTN_STATS_ISN', 'NUMBER', 'Y', None, 'BA_STRG_REQS.DCLTN_STATS_ISN (hidden; MFST_NBR2 origin 2 check)'),
    ('P_PORT_CD', None, None, 'Y', None, ':PARAMETER.P_PORT_CD (SPSS4120 OPEN_OUT_ITEMS; BA_STRG_REQS.PRE-QUERY)'),
    ('P_REQ_NBR', None, None, 'Y', None, ':PARAMETER.P_REQ_NBR (SPSS4120 OPEN_OUT_ITEMS; BA_STRG_REQS.PRE-QUERY)'),
    ('P_REQ_DT', None, None, 'Y', None,
     ":PARAMETER.P_REQ_DT (SPSS4120 OPEN_OUT_ITEMS, Hijri text; Forms TO_CHAR(STRG_REQ_DT, 'mi-mm-yyyy'))"),
    ('MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    ('HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    ('HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
    ('DEFAULT_MFST_TYPE', None, None, 'Y', None,
     'BA_STRG_REQ_ITEMS.MFST_TYPE Initial Value 1; WHEN-NEW-RECORD-INSTANCE GOODS_ORIGIN_CD 2 -> 6 (computation; default '
     'of the grid column)'),
    ('FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    ('CONFIRM_TEXT', None, None, 'N', None, 'STR.DISPARBMSG(18, n, CONFIRM) text of the function (FOS CHECK_FUNCTION)'),
    ('FUNCTION_MESSAGE', None, None, 'N', None, 'message of EXEC_FUNS (STR.DISPARBMSG(18, 71 / 77, INFORMATION))'),
    ('SELECTED_ITEM_SEQ', None, None, 'N', None, 'current record of BA_STRG_REQ_ITEMS (STRD_ITEM_SEQ; grid selection)'),
    ('SELECTED_CNTNR_SEQ', None, None, 'N', None, 'current record of BA_STRG_CNTNRS (STRD_CNTNR_SEQ; grid selection)'),
]

# editable grids (Designer joins PORT_CD / STRG_REQ_NBR / STRG_REQ_DT = BA_STRG_REQS.*); the request is P0_PAGE_PK
JOIN = ('  FROM %s x, ba_strg_reqs bsr%s',
        ' WHERE bsr.ROWID = CHARTOROWID(:P0_PAGE_PK)',
        '   AND x.port_cd = bsr.port_cd AND x.strg_req_nbr = bsr.strg_req_nbr AND x.strg_req_dt = bsr.strg_req_dt')
ITEMS_SQL = '\n'.join([
    '-- block BA_STRG_REQ_ITEMS of the open request (POST-QUERY CGFK$QRY_BA_STRG_REQ_ITEMS_SRI: the VSSL_BL_ITEMS item, its',
    '-- vessel container, BL and manifest; then the alternate container mark and the goods / package type names of the',
    '-- item; WHEN-NEW-RECORD-INSTANCE: an item without a BL (empty container, goods type 11) shows its own values).',
    '-- Column aliases = the Forms item names. Block ORDER BY STRD_ITEM_SEQ.',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.strd_item_seq, x.mfst_type, x.mfst_nbr AS mfst_nbr2,',
    '       FORMS_APX.HIJRI_TEXT(x.mfst_dt) AS mfst_dt2, vm.vyg_nbr, vm.vssl_arbc_name, FORMS_APX.HIJRI_TEXT(vm.arrvl_dt) AS arrvl_dt,',
    '       x.bl_seq AS bl_seq2, vb.bl_nbr, vb.bl_tot_items, vb.bl_tot_kg_wgt, x.bl_item_seq,',
    '       NVL(vbi.gds_type_cd, x.gds_type_cd) AS vbi_gds_type_cd, sgt.gds_type_desc AS vssl_gds_type_desc,',
    '       NVL(vbi.item_gds_desc, x.gds_desc) AS item_gds_desc, NVL(vbi.item_mark, x.item_mark) AS item_mark,',
    '       NVL(vbi.pkg_type_cd, x.pkg_type_cd) AS vbi_pkg_type_cd, pt.pkg_type_desc AS vssl_pkg_type_desc,',
    '       NVL(vbi.actl_qty, x.actl_qty) AS vbi_actl_qty, NVL(vbi.actl_wgt, x.actl_wgt) AS vbi_actl_wgt,',
    '       vbi.cntnr_seq AS vbi_cntnr_seq, vc.cntnr_mrk, x.new_strd_cntnr_seq, bsc.cntnr_mrk AS l_bsc_cntnr_mrk,',
    "       CASE x.strd_item_sta WHEN 1 THEN 'نفس الحالة عند التخزين بدون تغيير' WHEN 2 THEN 'مفرغ من الحاوية بالايداع'",
    "                            WHEN 3 THEN 'منقول الى حاوية بديلة بالايداع' END AS strd_item_sta,",
    '       x.strd_cntnr_seq',
    JOIN[0] % ('ba_strg_req_items', ', vssl_bl_items vbi, vssl_cntnrs vc, vssl_bls vb, vssl_mfsts vm, sea_goods_types sgt,'
               ' pkg_types pt, ba_strg_cntnrs bsc'), JOIN[1], JOIN[2],
    '   AND vbi.port_cd (+) = x.port_cd AND vbi.mfst_type (+) = x.mfst_type AND vbi.mfst_nbr (+) = x.mfst_nbr',
    '   AND vbi.mfst_dt (+) = x.mfst_dt AND vbi.bl_seq (+) = x.bl_seq AND vbi.item_seq (+) = x.bl_item_seq',
    '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq',
    '   AND vb.port_cd (+) = x.port_cd AND vb.mfst_type (+) = x.mfst_type AND vb.mfst_nbr (+) = x.mfst_nbr',
    '   AND vb.mfst_dt (+) = x.mfst_dt AND vb.bl_seq (+) = x.bl_seq',
    '   AND vm.port_cd (+) = x.port_cd AND vm.mfst_type (+) = x.mfst_type AND vm.mfst_nbr (+) = x.mfst_nbr',
    '   AND vm.mfst_dt (+) = x.mfst_dt',
    '   AND sgt.gds_type_cd (+) = x.gds_type_cd AND pt.pkg_type_cd (+) = x.pkg_type_cd',
    '   AND bsc.port_cd (+) = x.port_cd AND bsc.strg_req_nbr (+) = x.strg_req_nbr AND bsc.strg_req_dt (+) = x.strg_req_dt',
    '   AND bsc.strd_cntnr_seq (+) = x.new_strd_cntnr_seq'])
CNTNRS_SQL = '\n'.join([
    '-- block BA_STRG_CNTNRS of the open request (POST-QUERY CGFK$QRY_BA_STRG_CNTNRS_BSC_VC: the vessel container and its',
    '-- shipping remarks; the container type name); column aliases = the Forms item names. Block ORDER BY STRD_CNTNR_SEQ.',
    'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.strd_cntnr_seq, x.mfst_nbr AS vssl_mfst_nbr,',
    '       FORMS_APX.HIJRI_TEXT(x.mfst_dt) AS vssl_mfst_dt, x.origl_vssl_cntnr_seq AS vssl_cntnr_seq,',
    '       x.cntnr_mrk AS strd_cntnr_mrk, x.cntnr_type_cd AS strd_cntnr_type_cd, ct.cntnr_type AS vssl_cntnr_type,',
    '       x.actl_tare_wgt AS strd_cntnr_tare_wgt, x.gds_wgt AS strd_cntnr_gds_wgt, vc.cntnr_rmrks AS vc_cntnr_rmrks,',
    '       x.cntnr_rmrks AS strd_cntnr_rmrks, x.strd_cntnr_sta,',
    "       CASE x.strd_cntnr_sta WHEN 1 THEN 'نفس حالة التخزين بدون تغيير' WHEN 2 THEN 'تم تفريغها و تحويلها الى صنف بطلب التخزين'",
    "                             WHEN 3 THEN 'حاوية بديلة مضافة لطلب التخزين' END AS strd_cntnr_sta_desc",
    JOIN[0] % ('ba_strg_cntnrs', ', cntnr_types ct, vssl_cntnrs vc'), JOIN[1], JOIN[2],
    '   AND ct.cntnr_type_cd (+) = x.cntnr_type_cd',
    '   AND vc.port_cd (+) = x.port_cd AND vc.mfst_type (+) = x.mfst_type AND vc.mfst_nbr (+) = x.mfst_nbr',
    '   AND vc.mfst_dt (+) = x.mfst_dt AND vc.cntnr_seq (+) = x.origl_vssl_cntnr_seq'])

RO_ITEMS = 'SPSS4140.BA_STRG_REQ_ITEMS_IS_READ_ONLY(P_REQ_STA_CD => :P4140_REQ_STA_CD)'
RO_ITEM_SEQ = 'SPSS4140.BL_ITEM_SEQ_IS_READ_ONLY(P_REQ_STA_CD => :P4140_REQ_STA_CD, P_GOODS_ORIGIN_CD => :P4140_GOODS_ORIGIN_CD)'
RO_CNTNRS = 'SPSS4140.BA_STRG_CNTNRS_IS_READ_ONLY(P_REQ_STA_CD => :P4140_REQ_STA_CD, STRD_CNTNR_STA => :STRD_CNTNR_STA)'
S_ = 'Source: SPSS4140.BA_STRG_REQ_ITEMS.'
def out_col(name, heading, dt, s):   # a value set in the row by a Popup LOV output / a column DA (readonly Text Field)
    return dict(name=name, kind='OUTPUT', data_type=dt, heading=heading, comment=S_ + s)
ITEMS_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID (grid key)'),
    dict(name='STRD_ITEM_SEQ', kind='DISPLAY', data_type='NUMBER', heading='المسلسل بالطلـب',
         comment=S_ + 'STRD_ITEM_SEQ (ATTCH_BL_ITEMS GET_NEXT_ITEM_SEQ; Update Allowed = false; KEY-LISTVAL LOV_BA_STRG_ITEMS '
                      'not converted, spec D4)'),
    dict(name='MFST_TYPE', kind='SELECT', data_type='NUMBER', heading='نوع المانفيست', req=True, lov='LOV_MFST_TYPES',
         default_item='P4140_DEFAULT_MFST_TYPE', read_only=RO_ITEMS,
         comment=S_ + 'MFST_TYPE (list item, Update Allowed = false; WNFI list 1 / 4 / 6, Initial Value 1, origin 2 -> 6; '
                      'WHEN-VALIDATE-ITEM)'),
    dict(name='MFST_NBR2', kind='POPUP', data_type='NUMBER', heading='رقــم المـانفيست', req=True, maxlen=7,
         lov='SPSS4140_MANIFEST_NUMBERS', cascade='MFST_TYPE', read_only=RO_ITEMS,
         outputs='MFST_DT:MFST_DT2,VSSL_ARBC_NAME:VSSL_ARBC_NAME,VYG_NBR:VYG_NBR,ARRVL_DT:ARRVL_DT',
         comment=S_ + 'MFST_NBR2 (column MFST_NBR; KEY-LISTVAL / MFST_NBR_LOV LOV form LOV_VSSL_MFSTS; WHEN-VALIDATE-ITEM)'),
    dict(out_col('MFST_DT2', 'تاريخه', 'VARCHAR2', 'MFST_DT2 (column MFST_DT, Required, INIT_FORM not entrable; :GLOBAL.MFST_DT)'),
         req=True),
    out_col('VYG_NBR', 'رقــــم الرحلـه', 'VARCHAR2', 'VYG_NBR (non-database, VSSL_MFSTS.VYG_NBR)'),
    out_col('VSSL_ARBC_NAME', 'اســم البــاخـــرة', 'VARCHAR2', 'VSSL_ARBC_NAME (non-database)'),
    out_col('ARRVL_DT', 'تاريخ وصـول', 'VARCHAR2', 'ARRVL_DT (non-database, Hijri)'),
    dict(name='BL_SEQ2', kind='POPUP', data_type='NUMBER', heading='مسلسل البوليصة', req=True, maxlen=10,
         lov='LOV_STORAGE_REQUEST_BLS', cascade='MFST_NBR2', read_only=RO_ITEMS,
         outputs='BL_NBR:BL_NBR,BL_TOT_ITEMS:BL_TOT_ITEMS,BL_TOT_KG_WGT:BL_TOT_KG_WGT',
         comment=S_ + 'BL_SEQ2 (column BL_SEQ, Required; KEY-LISTVAL / BL_SEQ_BTN LOV form LOV_VSSL_BLS; WHEN-VALIDATE-ITEM '
                      'IS_BL_VALID + DISP_BL_DATA)'),
    out_col('BL_NBR', 'رقمها الأصلي', 'VARCHAR2', 'BL_NBR (non-database, VSSL_BLS.BL_NBR)'),
    out_col('BL_TOT_ITEMS', 'عدد أصنـــاف', 'NUMBER', 'BL_TOT_ITEMS (non-database)'),
    out_col('BL_TOT_KG_WGT', 'الوزن', 'NUMBER', 'BL_TOT_KG_WGT (non-database)'),
    dict(name='BL_ITEM_SEQ', kind='POPUP', data_type='NUMBER', heading='مسلسل الصنـــف', maxlen=5,
         lov='SPSS4140_BL_ITEMS', cascade='BL_SEQ2', read_only=RO_ITEM_SEQ, settable=True,
         comment=S_ + 'BL_ITEM_SEQ (KEY-LISTVAL / BL_ITEMS_SEQ_BUT only for GOODS_ORIGIN_CD 2, LOV form LOV_VSSL_BL_ITEMS; '
                      'DISP_BL_DATA sets the first item of the BL; WHEN-VALIDATE-ITEM)'),
    out_col('VBI_GDS_TYPE_CD', 'نـوع البضـاعة', 'NUMBER', 'VBI_GDS_TYPE_CD (non-database, VSSL_BL_ITEMS.GDS_TYPE_CD)'),
    out_col('VSSL_GDS_TYPE_DESC', 'مسمى نوع البضاعة', 'VARCHAR2', 'VSSL_GDS_TYPE_DESC (non-database, SEA_GOODS_TYPES)'),
    out_col('ITEM_GDS_DESC', 'وصـــف الصنـــف', 'VARCHAR2', 'ITEM_GDS_DESC (non-database, VSSL_BL_ITEMS.ITEM_GDS_DESC)'),
    out_col('ITEM_MARK', 'علامة/شاسيه', 'VARCHAR2', 'ITEM_MARK (non-database, VSSL_BL_ITEMS.ITEM_MARK)'),
    out_col('VBI_PKG_TYPE_CD', 'نـــــوع الطـــــرد', 'NUMBER', 'VBI_PKG_TYPE_CD (non-database, VSSL_BL_ITEMS.PKG_TYPE_CD)'),
    out_col('VSSL_PKG_TYPE_DESC', 'مسمى نوع الطرد', 'VARCHAR2', 'VSSL_PKG_TYPE_DESC (non-database, PKG_TYPES)'),
    out_col('VBI_ACTL_QTY', 'الكميه', 'NUMBER', 'VBI_ACTL_QTY (non-database, VSSL_BL_ITEMS.ACTL_QTY)'),
    out_col('VBI_ACTL_WGT', 'وزن الصنـــف', 'NUMBER', 'VBI_ACTL_WGT (non-database, VSSL_BL_ITEMS.ACTL_WGT)'),
    out_col('VBI_CNTNR_SEQ', 'مسلسل الحــاوية', 'NUMBER', 'VBI_CNTNR_SEQ (non-database, VSSL_BL_ITEMS.CNTNR_SEQ)'),
    dict(name='CNTNR_MRK', kind='DISPLAY', data_type='VARCHAR2', heading='العلامة المميزة', query_only=True,
         comment=S_ + 'CNTNR_MRK (non-database, VSSL_CNTNRS.CNTNR_MRK of the item container)'),
    dict(name='NEW_STRD_CNTNR_SEQ', kind='DISPLAY', data_type='NUMBER', heading='الحاوية البديلــــة',
         comment=S_ + 'NEW_STRD_CNTNR_SEQ (entrable only in the CHANGE_CNTNR mode of MV_ITEM_TO_NEW_CNTNR: set by the function)'),
    dict(name='L_BSC_CNTNR_MRK', kind='DISPLAY', data_type='VARCHAR2', heading='علامة الحاوية البديلة', query_only=True,
         comment=S_ + 'L_BSC_CNTNR_MRK (non-database, BA_STRG_CNTNRS.CNTNR_MRK of NEW_STRD_CNTNR_SEQ)'),
    dict(name='STRD_ITEM_STA', kind='DISPLAY', data_type='VARCHAR2', heading='حالة التعبئة', default='1',
         comment=S_ + 'STRD_ITEM_STA (list item 1-3, set by the functions; Forms list labels)'),
    dict(name='STRD_CNTNR_SEQ', kind='HIDDEN', data_type='NUMBER', comment=S_ + 'STRD_CNTNR_SEQ (hidden, request container)'),
]
S2 = 'Source: SPSS4140.BA_STRG_CNTNRS.'
CNTNRS_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S2 + 'ROWID (grid key)'),
    dict(name='STRD_CNTNR_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل الحاوية بالطلب',
         comment=S2 + 'STRD_CNTNR_SEQ (PRE-INSERT GET_NEXT_CNTNR_SEQ; Update Allowed = false)'),
    dict(name='VSSL_MFST_NBR', kind='DISPLAY', data_type='NUMBER', heading='مـانفيسـت البـــاخــــرة',
         comment=S2 + 'VSSL_MFST_NBR (column MFST_NBR, Insert / Update Allowed = false)'),
    dict(name='VSSL_MFST_DT', kind='DISPLAY', data_type='VARCHAR2', heading='تاريخ المانفيسـت',
         comment=S2 + 'VSSL_MFST_DT (column MFST_DT, Hijri, Insert / Update Allowed = false)'),
    dict(name='VSSL_CNTNR_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل بالمـانفيســــت',
         comment=S2 + 'VSSL_CNTNR_SEQ (column ORIGL_VSSL_CNTNR_SEQ, Insert / Update Allowed = false)'),
    dict(name='STRD_CNTNR_MRK', kind='TEXT', data_type='VARCHAR2', heading='العـلامـة المميــزه', req=True, maxlen=25,
         read_only=RO_CNTNRS, each_row=True,
         comment=S2 + 'STRD_CNTNR_MRK (column CNTNR_MRK, Required; WHEN-VALIDATE-ITEM format AAAA 9999)'),
    dict(name='STRD_CNTNR_TYPE_CD', kind='POPUP', data_type='NUMBER', heading='نــــوع الحــــــاويــــــة', maxlen=3,
         lov='LOV_CNTNR_TYPES', read_only=RO_CNTNRS, each_row=True,
         comment=S2 + 'STRD_CNTNR_TYPE_CD (column CNTNR_TYPE_CD; LOV CGFK$BA_STRG_CNTNRS_STRD_CNTNR; CNTNR_TYPE_LOV_BUT)'),
    dict(name='VSSL_CNTNR_TYPE', kind='OUTPUT', data_type='VARCHAR2', heading='مسمى نوع الحاوية',
         comment=S2 + 'VSSL_CNTNR_TYPE (non-database, CNTNR_TYPES.CNTNR_TYPE)'),
    dict(name='STRD_CNTNR_TARE_WGT', kind='TEXT', data_type='NUMBER', heading='وزن الحـــاويــة فــارغ', maxlen=18,
         decimal=True, read_only=RO_CNTNRS, each_row=True,
         comment=S2 + 'STRD_CNTNR_TARE_WGT (column ACTL_TARE_WGT; default MIN_TARE_WGT of the type)'),
    dict(name='STRD_CNTNR_GDS_WGT', kind='TEXT', data_type='NUMBER', heading='وزن البضــــاعــة', maxlen=18, decimal=True,
         read_only=RO_CNTNRS, each_row=True, comment=S2 + 'STRD_CNTNR_GDS_WGT (column GDS_WGT)'),
    dict(name='VC_CNTNR_RMRKS', kind='DISPLAY', data_type='VARCHAR2', heading='ملاحظــــــات الشحــــن', query_only=True,
         comment=S2 + 'VC_CNTNR_RMRKS (non-database, VSSL_CNTNRS.CNTNR_RMRKS; INTRFACE.MAKE_FIELD_ENTRABLE FALSE)'),
    dict(name='STRD_CNTNR_RMRKS', kind='TEXT', data_type='VARCHAR2', heading='ملاحظـــــات التخزيــــن', maxlen=200,
         read_only=RO_CNTNRS, each_row=True, comment=S2 + 'STRD_CNTNR_RMRKS (column CNTNR_RMRKS)'),
    dict(name='STRD_CNTNR_STA_DESC', kind='DISPLAY', data_type='VARCHAR2', heading='حــــــــالة التعبئـــــــة', query_only=True,
         comment=S2 + 'STRD_CNTNR_STA (list item 1-3: the Forms list labels; set by the functions)'),
    dict(name='STRD_CNTNR_STA', kind='HIDDEN', data_type='NUMBER', default='1', comment=S2 + 'STRD_CNTNR_STA (value of the list item)'),
]
ITEMS_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'"
CNTNRS_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')"

def _required(rk, block, cols, cond):
    return [(rk, '%s %s REQUIRED' % (block, c), c,
             "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :%s, ITEM_LABEL => '%s');" % (c, l), cond,
             '%s.%s (Required)' % (block, c)) for c, l in cols]
KEYS = 'P_PAGE_PK => :P0_PAGE_PK, MFST_TYPE => :MFST_TYPE, MFST_NBR2 => :MFST_NBR2, MFST_DT2 => :MFST_DT2'
GRID_VALIDATIONS = (
    _required(R_ITEMS, 'BA_STRG_REQ_ITEMS', [('MFST_TYPE', 'نوع المانفيست'), ('MFST_NBR2', 'رقــم المـانفيست'),
                                             ('MFST_DT2', 'تاريخه'), ('BL_SEQ2', 'مسلسل البوليصة')], ITEMS_ROW)
    + [(R_ITEMS, 'BA_STRG_REQ_ITEMS MFST_TYPE VALIDATION', 'MFST_TYPE',
        'RETURN SPSS4140.MFST_TYPE_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, MFST_TYPE => :MFST_TYPE);', ITEMS_ROW,
        'BA_STRG_REQ_ITEMS.MFST_TYPE.WHEN-VALIDATE-ITEM'),
       (R_ITEMS, 'BA_STRG_REQ_ITEMS MFST_NBR2 VALIDATION', 'MFST_NBR2',
        'RETURN SPSS4140.MFST_NBR2_VALIDATION(%s);' % KEYS, ITEMS_ROW, 'BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM'),
       (R_ITEMS, 'BA_STRG_REQ_ITEMS BL_SEQ2 VALIDATION', 'BL_SEQ2',
        'RETURN SPSS4140.BL_SEQ2_VALIDATION(%s, BL_SEQ2 => :BL_SEQ2);' % KEYS, ITEMS_ROW,
        'BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM (PU IS_BL_VALID)'),
       (R_ITEMS, 'BA_STRG_REQ_ITEMS BL_ITEM_SEQ VALIDATION', 'BL_ITEM_SEQ',
        'RETURN SPSS4140.BL_ITEM_SEQ_VALIDATION(%s, BL_SEQ2 => :BL_SEQ2, BL_ITEM_SEQ => :BL_ITEM_SEQ);' % KEYS, ITEMS_ROW,
        'BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM')]
    + _required(R_CNTNRS, 'BA_STRG_CNTNRS', [('STRD_CNTNR_MRK', 'العـلامـة المميــزه')], CNTNRS_ROW)
    + [(R_CNTNRS, 'BA_STRG_CNTNRS STRD_CNTNR_MRK VALIDATION', 'STRD_CNTNR_MRK',
        'RETURN SPSS4140.STRD_CNTNR_MRK_VALIDATION(STRD_CNTNR_MRK => :STRD_CNTNR_MRK);', CNTNRS_ROW,
        'BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM'),
       (R_CNTNRS, 'BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD VALIDATION', 'STRD_CNTNR_TYPE_CD',
        'RETURN SPSS4140.STRD_CNTNR_TYPE_CD_VALIDATION(STRD_CNTNR_TYPE_CD => :STRD_CNTNR_TYPE_CD);', CNTNRS_ROW,
        'BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM'),
       (R_CNTNRS, 'BA_STRG_CNTNRS STRD_CNTNR_TARE_WGT VALIDATION', 'STRD_CNTNR_TARE_WGT',
        'RETURN SPSS4140.STRD_CNTNR_TARE_WGT_VALIDATION(STRD_CNTNR_TYPE_CD => :STRD_CNTNR_TYPE_CD, '
        'STRD_CNTNR_TARE_WGT => :STRD_CNTNR_TARE_WGT);', CNTNRS_ROW, 'BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM'),
       (R_CNTNRS, 'BA_STRG_CNTNRS STRD_CNTNR_GDS_WGT VALIDATION', 'STRD_CNTNR_GDS_WGT',
        'RETURN SPSS4140.STRD_CNTNR_GDS_WGT_VALIDATION(P_PAGE_PK => :P0_PAGE_PK, STRD_CNTNR_SEQ => :STRD_CNTNR_SEQ, '
        'STRD_CNTNR_GDS_WGT => :STRD_CNTNR_GDS_WGT);', CNTNRS_ROW, 'BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM')])
ITEMS_SAVE = ('SPSS4140.BA_STRG_REQ_ITEMS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, %s, '
              'BL_SEQ2 => :BL_SEQ2, BL_ITEM_SEQ => :BL_ITEM_SEQ, %s);' % (KEYS, USERS))
CNTNRS_SAVE = ('SPSS4140.BA_STRG_CNTNRS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, P_PAGE_PK => :P0_PAGE_PK, '
               'STRD_CNTNR_MRK => :STRD_CNTNR_MRK, STRD_CNTNR_TYPE_CD => :STRD_CNTNR_TYPE_CD, '
               'STRD_CNTNR_TARE_WGT => :STRD_CNTNR_TARE_WGT, STRD_CNTNR_GDS_WGT => :STRD_CNTNR_GDS_WGT, '
               'STRD_CNTNR_RMRKS => :STRD_CNTNR_RMRKS);')
GRIDS = [   # key, static id / name, tab title, sql, columns, edit ops, uid, empty message, save code, source
    dict(key=R_ITEMS, block='BA_STRG_REQ_ITEMS', title='أصناف الطلب', sql=ITEMS_SQL, cols=ITEMS_COLUMNS, ops='i:d',
         uid='414000000210', empty='لا توجد أصناف لطلب التخزين', save=ITEMS_SAVE, seq=10,
         src='SPSS4140.BA_STRG_REQ_ITEMS (tab page CG$M_TAB_1_PAGE_1 أصناف الطلب; base table BA_STRG_REQ_ITEMS, custom DML '
             'ON-INSERT ATTCH_BL_ITEMS / ON-DELETE DETACH_BL_ITEMS, detail of BA_STRG_REQS, ORDER BY STRD_ITEM_SEQ; existing '
             'rows not updatable; query only for REQ_STA_CD 4 / 6)'),
    dict(key=R_CNTNRS, block='BA_STRG_CNTNRS', title='الحاويات بالطلب', sql=CNTNRS_SQL, cols=CNTNRS_COLUMNS, ops='i:u:d',
         uid='414000000220', empty='لا توجد حاويات لطلب التخزين', save=CNTNRS_SAVE, seq=20,
         src='SPSS4140.BA_STRG_CNTNRS (tab page CG$M_TAB_1_PAGE_2 الحاويات بالطلب; base table BA_STRG_CNTNRS, detail of '
             'BA_STRG_REQS, ORDER BY STRD_CNTNR_SEQ; new rows only through ADD_NEW_CNTNR (status 3); rows of status <> 3 '
             'read only; query only for REQ_STA_CD 4 / 6)'),
]

PROCESSES = [   # point, seq, name, code, condition, source[, success]
    ('BEFORE_HEADER', 15, 'PARAMETERS ENTRY',
     ':P0_PAGE_PK := SPSS4140.PARAMETERS_ENTRY(P_PORT_CD => :P4140_P_PORT_CD, P_REQ_NBR => :P4140_P_REQ_NBR, '
     'P_REQ_DT => :P4140_P_REQ_DT);', ':P4140_P_PORT_CD IS NOT NULL OR :P4140_P_REQ_NBR IS NOT NULL OR :P4140_P_REQ_DT IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE EXECUTE_QUERY + BA_STRG_REQS.PRE-QUERY (caller parameters; only when they are sent: the redirect after SAVE / a function keeps P0_PAGE_PK, SCREEN ENTRY RESET clears it on entry from another screen)'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P4140_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P4140_MODULE_ID, FORM_NAME => 'SPSS4140');", None,
     'f345 module id of the Page Functions list'),
    ('BEFORE_HEADER', 70, 'P0_PAGE_PK', ':P4140_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)'),
    ('BEFORE_HEADER', 80, 'Initialize form', None, None, 'block BA_STRG_REQS fetch (query only)'),
    ('BEFORE_HEADER', 82, 'POST-QUERY',
     'SPSS4140.POST_QUERY(P_PORT_CD => :P4140_PORT_CD, P_L_SDP_PORT_NAME => :P4140_L_SDP_PORT_NAME);',
     ':P4140_ROW_ID IS NOT NULL', 'BA_STRG_REQS.POST-QUERY'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P4140_MODULE_ID, P_HERO_TITLE => :P4140_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)'),
    ('AFTER_SUBMIT', 4, 'EXECUTE-FUNCTION',
     'SPSS4140.EXEC_FUNS(FUNCTION_CODE => :P4140_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, '
     'P_SELECTED_CNTNR_SEQ => :P4140_SELECTED_CNTNR_SEQ, P_SELECTED_ITEM_SEQ => :P4140_SELECTED_ITEM_SEQ, '
     'P_NEW_CNTNR_SEQ => :P4140_NEW_CNTNR_SEQ, P_MESSAGE => :P4140_FUNCTION_MESSAGE);',
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (TMPLT EXECUTE_FUNCTION of the Page Functions list; Forms COMMIT)',
     '&P4140_FUNCTION_MESSAGE.'),
    ('AFTER_SUBMIT', 10, 'PRE-INSERT', 'SPSS4140.PRE_INSERT;', ":REQUEST = 'CREATE'",
     'BA_STRG_REQS items Insert Allowed = false (page 0 CREATE; the requests are entered in SPSS4120)'),
    ('AFTER_SUBMIT', 30, 'PRE-DELETE', 'SPSS4140.PRE_DELETE;', ":REQUEST = 'DELETE'",
     'BA_STRG_REQS Delete Allowed = false (page 0 DELETE)'),
    ('AFTER_SUBMIT', 110, 'BA_STRG_REQ_ITEMS - Save Interactive Grid Data', 'IG:' + R_ITEMS,
     ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'",
     'block BA_STRG_REQ_ITEMS DML (ON-INSERT ATTCH_BL_ITEMS / ON-DELETE DETACH_BL_ITEMS, activity 18-4-11 / 12; '
     'TOOLBAR.SAVE / FORM.KEY-F5 COMMIT)', SAVED),
    ('AFTER_SUBMIT', 120, 'BA_STRG_CNTNRS - Save Interactive Grid Data', 'IG:' + R_CNTNRS,
     ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'",
     'block BA_STRG_CNTNRS DML (ON-INSERT while ADD_NEW_CNTNR, PRE-INSERT sequence; TOOLBAR.SAVE COMMIT)', SAVED),
    ('BEFORE_HEADER', 12, 'P0_PAGE_PK FROM URL', ':P0_PAGE_PK := FORMS_APX.ROWID_FROM_URL(:P0_PAGE_PK);', ':P0_PAGE_PK IS NOT NULL',
     'search page 414001 link: URL-safe ROWID back to the ROWID (user request 2026-12-17)'),
]
VALIDATIONS = []
COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
    ('DEFAULT_MFST_TYPE', "CASE WHEN :P4140_GOODS_ORIGIN_CD = '2' THEN '6' ELSE '1' END",
     'BA_STRG_REQ_ITEMS.MFST_TYPE Initial Value 1 / WHEN-NEW-RECORD-INSTANCE GOODS_ORIGIN_CD 2 -> 6'),
]
def native(code, submit, ret):   # grid column action: FOS form, turned into NATIVE_EXECUTE_PLSQL_CODE by ig_column_action.fix
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def fos(code, submit, ret):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
VBI_OUT = ['ITEM_GDS_DESC', 'VBI_CNTNR_SEQ', 'VBI_GDS_TYPE_CD', 'ITEM_MARK', 'VBI_ACTL_QTY', 'VBI_ACTL_WGT', 'VBI_PKG_TYPE_CD',
           'VSSL_GDS_TYPE_DESC', 'VSSL_PKG_TYPE_DESC']
VBI_ARGS = ', '.join('%s => :%s' % (c, c) for c in VBI_OUT)
SELECTED = "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], '%s') : ''"
# codes of the side menu (PU EXEC_FUNS / ADJ_FUNS; TMPLT functions of SPSS4140 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['CNTNR_UNPACK', 'ADD_NEW_CNTNR', 'MV_ALL_ITEMS_TO_NEW_CNTNR', 'MV_ITEM_TO_NEW_CNTNR']
CONFIRM_JS = ("if ($v('P4140_CONFIRM_TEXT')) { apex.message.confirm($v('P4140_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")
# ADD_NEW_CNTNR: :GLOBAL.CNTNR_INS := 1 -> a new row in the containers grid; the other functions run on the server
DISPATCH_JS = ("if ($v('P4140_FUNCTION_CODE') === 'ADD_NEW_CNTNR') { apex.region('BA_STRG_CNTNRS').call('getActions')"
               ".invoke('selection-add-row'); } else { apex.page.submit({request: 'EXECUTE_FUNCTION', showWait: true}); }")
I = lambda *names: ['P4140_' + n for n in names]
DAS = [   # name, event, selection, condition, init, actions, source
    ('BA_STRG_REQ_ITEMS BL_SEQ2 WHEN-VALIDATE-ITEM', 'change', ('COLUMN', R_ITEMS, 'BL_SEQ2'), None, False,
     [native('SPSS4140.BL_SEQ2_WHEN_VALIDATE_ITEM(%s, BL_SEQ2 => :BL_SEQ2, BL_NBR => :BL_NBR, BL_TOT_ITEMS => :BL_TOT_ITEMS, '
             'BL_TOT_KG_WGT => :BL_TOT_KG_WGT, BL_ITEM_SEQ => :BL_ITEM_SEQ, %s);' % (KEYS, VBI_ARGS),
             ['MFST_TYPE', 'MFST_NBR2', 'MFST_DT2', 'BL_SEQ2'],
             ['BL_NBR', 'BL_TOT_ITEMS', 'BL_TOT_KG_WGT', 'BL_ITEM_SEQ'] + VBI_OUT)],
     'BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM (IS_BL_VALID, DISP_BL_DATA: BL data and its first item)'),
    ('BA_STRG_REQ_ITEMS BL_ITEM_SEQ WHEN-VALIDATE-ITEM', 'change', ('COLUMN', R_ITEMS, 'BL_ITEM_SEQ'), None, False,
     [native('SPSS4140.BL_ITEM_SEQ_VALIDATE_ITEM(%s, BL_SEQ2 => :BL_SEQ2, BL_ITEM_SEQ => :BL_ITEM_SEQ, %s);' % (KEYS, VBI_ARGS),
             ['MFST_TYPE', 'MFST_NBR2', 'MFST_DT2', 'BL_SEQ2', 'BL_ITEM_SEQ'], VBI_OUT)],
     'BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM (origin 2: item checks and its VSSL_BL_ITEMS values)'),
    ('BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM', 'change', ('COLUMN', R_CNTNRS, 'STRD_CNTNR_TYPE_CD'), None, False,
     [native('SPSS4140.CNTNR_TYPE_CD_VALIDATE_ITEM(STRD_CNTNR_TYPE_CD => :STRD_CNTNR_TYPE_CD, VSSL_CNTNR_TYPE => '
             ':VSSL_CNTNR_TYPE, STRD_CNTNR_TARE_WGT => :STRD_CNTNR_TARE_WGT);',
             ['STRD_CNTNR_TYPE_CD', 'STRD_CNTNR_TARE_WGT'], ['VSSL_CNTNR_TYPE', 'STRD_CNTNR_TARE_WGT'])],
     'BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (type name, MIN_TARE_WGT)'),
    ('BA_STRG_REQ_ITEMS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_ITEMS), None,
     False, [dict(action='SET_VALUE', item='P4140_SELECTED_ITEM_SEQ', js=SELECTED % 'STRD_ITEM_SEQ')],
     'current record of BA_STRG_REQ_ITEMS (:BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ of EXEC_FUNS MV_ITEM_TO_NEW_CNTNR)'),
    ('BA_STRG_CNTNRS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_CNTNRS), None,
     False, [dict(action='SET_VALUE', item='P4140_SELECTED_CNTNR_SEQ', js=SELECTED % 'STRD_CNTNR_SEQ')],
     'current record of BA_STRG_CNTNRS (:BA_STRG_CNTNRS.STRD_CNTNR_SEQ of EXEC_FUNS CNTNR_UNPACK / MV_ALL_ITEMS_TO_NEW_CNTNR)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P4140_FUNCTION_CODE := '%s';\nSPSS4140.CHECK_FUNCTION(FUNCTION_CODE => '%s', P_PAGE_PK => :P0_PAGE_PK, "
          "P_SELECTED_CNTNR_SEQ => :P4140_SELECTED_CNTNR_SEQ, P_SELECTED_ITEM_SEQ => :P4140_SELECTED_ITEM_SEQ, "
          "P_NEW_CNTNR_SEQ => :P4140_NEW_CNTNR_SEQ, P_CONFIRM_TEXT => :P4140_CONFIRM_TEXT);" % (code, code),
          I('SELECTED_CNTNR_SEQ', 'SELECTED_ITEM_SEQ', 'NEW_CNTNR_SEQ'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules, then the CONFIRM of PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS on the server (page submit EXECUTE_FUNCTION; ADD_NEW_CNTNR adds a containers row)'),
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
    """c: name, kind (HIDDEN / TEXT / POPUP / DISPLAY / SELECT / OUTPUT), data_type, heading, pk, req, maxlen, lov, outputs,
       cascade, default_item, decimal, query_only, read_only (+ each_row: per-row test), comment
       (gen_apex_spss4130 + POPUP outputs / OUTPUT / SELECT / cascade / default_item of gen_apex_spss2110.py)"""
    key = '%s:col:%s' % (rk, c['name'])
    nid(key, 2)
    p = [('p_id', ref(key)), ('p_name', q(c['name'])), ('p_static_id', q(c['name'])), ('p_source_type', q('DB_COLUMN')),
         ('p_source_expression', q(c['name'])),
         ('p_data_type', q(c['data_type'])), ('p_is_query_only', 'true' if c.get('query_only') else 'false')]
    k_ = c['kind']
    if k_ == 'HIDDEN':
        p += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str(seq)), ('p_attribute_01', q('Y')),
              ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'),
              ('p_is_primary_key', 'true' if c.get('pk') else 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
        if c.get('default'):     # Forms Initial Value (InitializeValue)
            p += [('p_default_type', q('STATIC')), ('p_default_expression', q(c['default']))]
        return call('create_region_column', p, c.get('comment'))
    item_type = dict(TEXT='NATIVE_TEXT_FIELD', POPUP='NATIVE_POPUP_LOV', DISPLAY='NATIVE_DISPLAY_ONLY',
                     SELECT='NATIVE_SELECT_LIST', OUTPUT='NATIVE_TEXT_FIELD')[k_]
    p += [('p_item_type', q(item_type)), ('p_heading', q(c['heading'])), ('p_heading_alignment', q('CENTER')),
          ('p_display_sequence', str(seq)), ('p_value_alignment', q('CENTER'))]
    if k_ == 'TEXT':
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH'))]
        if c['data_type'] == 'NUMBER' and not c.get('decimal'):   # decimal columns keep the decimal point
            p.append(('p_item_css_classes', q(number_only.add_class(None))))
    elif k_ == 'POPUP':        # as SPSS2110 / AGR1100 page 11100 column CTRY_CD
        p += [('p_attribute_01', q('POPUP')), ('p_attribute_02', q('FIRST_ROWSET')), ('p_attribute_03', q('N')),
              ('p_attribute_04', q('N')), ('p_attribute_05', q('N'))]
        if c.get('outputs'):   # the values the LOV form returned with the key (:GLOBAL.*) -> Additional Outputs
            p.append(('p_attribute_10', q(c['outputs'])))
            UNCERTAIN.add('IG Popup LOV column p_attribute_10 Additional Outputs LOV_COLUMN:GRID_COLUMN (as SPSS2110)')
    elif k_ == 'DISPLAY':
        p += [('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))]
    elif k_ == 'OUTPUT':       # a value set in the row (Additional Output / column DA): readonly Text Field (CLAUDE.md 3i)
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH')),
              ('p_item_attributes', q('readonly tabindex="-1"'))]
        UNCERTAIN.add('IG column Custom Attributes p_item_attributes readonly tabindex="-1" (Text Field set by Additional '
                      'Outputs / a column DA; as SPSS2110)')
    elif k_ == 'SELECT':
        p += [('p_lov_type', q('SHARED')), ('p_lov_id', lov_id(c['lov'])), ('p_lov_display_extra', 'false'),
              ('p_lov_display_null', 'false')]
        UNCERTAIN.add('IG Select List column on a shared LOV without null entry (MFST_TYPE; as SPSS2110 VISA_TYPE_CD)')
    if k_ in ('TEXT', 'POPUP', 'SELECT', 'OUTPUT'):
        p.append(('p_is_required', 'true' if c.get('req') else 'false'))
    if c.get('maxlen'):
        p.append(('p_max_length', str(c['maxlen'])))
    if k_ == 'POPUP':
        p += [('p_lov_type', q('SHARED')), ('p_lov_id', lov_id(c['lov'])), ('p_lov_display_extra', 'false'),
              ('p_lov_display_null', 'true')]
        UNCERTAIN.add('IG popup LOV column on a shared LOV: p_lov_type => SHARED + p_lov_id (f345 shows only SQL_QUERY; '
                      'IMPR1120 / IMPR1140 / SPSS2110 use it)')
    if c.get('cascade'):       # LOV of the row's parent column (BL_SEQ2: BLs of MFST_NBR2)
        p += [('p_lov_cascade_parent_items', q(c['cascade'])), ('p_ajax_items_to_submit', q(c['cascade'])),
              ('p_ajax_optimize_refresh', 'true')]
        UNCERTAIN.add('IG popup LOV column with a cascading parent column (p_lov_cascade_parent_items, p_ajax_items_to_submit; '
                      'as SPSS2110)')
    if c.get('default'):         # Forms Initial Value (InitializeValue)
        p += [('p_default_type', q('STATIC')), ('p_default_expression', q(c['default']))]
    if c.get('default_item'):  # Forms Initial Value / WHEN-NEW-RECORD-INSTANCE default kept in a page item
        p += [('p_default_type', q('ITEM')), ('p_default_expression', q(c['default_item']))]
        UNCERTAIN.add('IG column default from a page item: p_default_type => ITEM + p_default_expression (as IMPR1140)')
    if c.get('read_only'):
        each = c.get('each_row', False)
        p += [('p_readonly_condition_type', q('EXPRESSION')), ('p_readonly_condition', lit(c['read_only'])),
              ('p_readonly_condition2', q('PLSQL')), ('p_readonly_for_each_row', 'true' if each else 'false')]
        UNCERTAIN.add('IG column read-only condition EXPRESSION / PLSQL: p_readonly_for_each_row false = one test for the grid '
                      '(MAKE_BLOCK_QUERY_ONLY for REQ_STA_CD 4 / 6), true = per row (container status <> 3; as SPSS3140)')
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
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS4140/f345_spss4140.sql
-- Generated by: Claude Code (scripts/gen_apex_spss4140.py, step 04) from
--               analysis/SPSS4140/SPSS4140_apex_page_spec.md, %s, form SPSS4140 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: query-only native Form region on
--               BA_STRG_REQS (key ROWID, fixed by the caller parameters), Tabs Container CG$M_TAB_1 with the editable
--               Interactive Grids BA_STRG_REQ_ITEMS (insert / delete) and BA_STRG_CNTNRS (insert / update / delete),
--               PL/SQL row saves, side-menu functions (custom events, EXECUTE_FUNCTION), one-line calls into package
--               SPSS4140 (version 001), FORMS_APX and LOV_APX (024).
-- Contents    : component export INTO application 203530: shared LOV %s, Text Messages of the ON-ERROR
--               constraints, page 4140 (main; no search page). Opened by SPSS4120 function OPEN_OUT_ITEMS. Reuses the
--               page group SPSS (SPSS1100) and the LOVs %s.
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
    """Text Messages of the other component exports of the application: name -> p_message_text literal (one name per
       message, as SPSS2120)."""
    names = {}
    for d in sorted(os.listdir(os.path.join(ROOT, 'apex'))):
        f = os.path.join(ROOT, 'apex', d, 'f345_%s.sql' % d.lower())
        if d != FORM and os.path.isfile(f):
            for m in re.finditer(r"create_message\(\s*p_id=>[^\n]*\n,p_name=>'([^']+)'(.*?)\n\);", open(f, encoding='utf-8').read(), re.S):
                t_ = re.search(r"\n,p_message_text=>(.*)", m.group(2))
                names[m.group(1)] = t_.group(1).strip() if t_ else None
    return names


MESSAGE_NAMES = []   # final Text Message names (spec section 11)
REUSED_MESSAGES = [] # Text Messages of another export with the same name and text (SPSS4130): used as they are

def shared_components():
    """shared LOVs and Text Messages of this export (as gen_apex_spss4120.py; a name used twice in this export or by
       another export gets the suffix _<ORA code>, FORMS_APX 005)"""
    out = []
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, cols, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: SPSS4140 ' + s + ' / spec 6')]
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
        code = re.search(r'ORA-(\d{5})', s).group(1)
        same = [n for n in (name, '%s_%s' % (name, code)) if taken.get(n) == q(text)]
        if same:             # the same constraint text exists already (SPSS4130): FORMS_APX finds it by name
            REUSED_MESSAGES.append(same[0])
            continue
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
                              'Source: SPSS4140.%s (constraint %s) / spec 11' % (s, name))))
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
        ('p_page_comment', src('SPSS4140.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1 + tab canvas CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS4140.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-cubes" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">منطقة الإيداع</div><div class="cg-hero-t">&P4140_HERO_TITLE.</div>'
            '<div class="cg-hero-d">ربط بوالص وأصناف المانفيست بطلب التخزين وتعديل حاوياته</div></div></div></div>')
    nid('4140:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('4140:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('BA_STRG_REQS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS4140.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region(R_FORM, 'طلب التخزين', 'BA_STRG_REQS', 10, 'BA_STRG_REQS', None,
                  'SPSS4140.BA_STRG_REQS (master, single record, query only: Update / Delete Allowed = false, every item '
                  'Insert Allowed = false; PRE-QUERY PORT_CD / STRG_REQ_NBR / STRG_REQ_DT = :PARAMETER.*; key mode ROWID) / spec 3'))
    UNCERTAIN.add('query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT')
    # Static ID CG_M_TAB_1 = Forms tab canvas CG$M_TAB_1 without $ (CLAUDE.md 3i)
    A(tabs_region(PG, R_TABS, 'CG$M_TAB_1', 'CG_M_TAB_1', 20, None,
                  'SPSS4140.CG$M_TAB_1 (tab canvas: CG$M_TAB_1_PAGE_1 BA_STRG_REQ_ITEMS, CG$M_TAB_1_PAGE_2 BA_STRG_CNTNRS) / spec 3',
                  condition=RECORD))
    for g in GRIDS:
        nid(g['key'], 1)
        A(call('create_page_plug', [
            ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
            ('p_parent_plug_id', ref(R_TABS)),
            ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
            ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])), ('p_query_type', q('SQL')),
            ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
            ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
            ('p_plug_comment', src(g['src'] + ' / spec 3'))]))
        P_.extend(grid_row_columns(g['key']))
        for i, c in enumerate(g['cols']):
            A(grid_column(g['key'], c, (i + 3) * 10))
        P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                                [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], 8))
    UNCERTAIN.add('editable IG with p_edit_operations i:d (BA_STRG_REQ_ITEMS: add / delete rows, existing rows not editable)')
    UNCERTAIN.add('decimal grid columns (4 decimals): Text Field on NUMBER data without the number_only class (the page 0 '
                  'handler keeps digits only), as SPSS4121')
    nid('4140:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('4140:branch:STAY')), ('p_branch_name', q('SPSS4140 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:4140:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the request after COMMIT (caller parameters kept in session) / spec 12'))]))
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
                  default=default, protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, R_FORM, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS, 1):
        A(computation(PG, n, PI + item, expr, s))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond, s))
    for n, (rk, name, col, code, cond, s) in enumerate(GRID_VALIDATIONS, 1):
        key = '4140:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_tabular_form_region_id', ref(rk)), ('p_validation_name', q(name)),
            ('p_validation_sequence', str(100 + n * 10)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
            ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS4140.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)')
    saves = {g['key']: g['save'] for g in GRIDS}
    for row in PROCESSES:
        point, seq, name, code, cond, s = row[:6]
        key = '4140:proc:%s:%s' % (point, name)
        if name == 'Initialize form':
            A(process(key, seq, point, name, None, None, 'SPSS4140 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=R_FORM))
        elif code and code.startswith('IG:'):
            rk = code[3:]
            A(process(key, seq, point, name, None, cond, 'SPSS4140 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=rk,
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(saves[rk])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=row[6]))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS4140 ' + s + ' / spec 8', success=row[6] if len(row) > 6 else None))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('grid column DA (Change of a column) with NATIVE_EXECUTE_PLSQL_CODE returning display-only columns '
                  '(BL_NBR ... VSSL_PKG_TYPE_DESC, VSSL_CNTNR_TYPE)')
    return block('application/pages/page_04140', '\n'.join(P_))


import gen_common     # search page part (user request 2026-12-17)
gen_common.load(globals(), 'search')

def gen():
    out = [header()]
    W = out.append
    out.extend(shared_components())
    W(main_page())
    W(search_page_for(storage_request_search()))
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
    if re.search(r'\bpkg_\w+\.|IMPR\d{4}\.|SPSS(?!4140)\d{4}\.', code, re.I): problems.append('page calls pkg_ / another form package')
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
    for n in REUSED_LOVS:
        if n not in OTHER_LOV_IDS: problems.append('reused LOV %s not in the 203530 exports' % n)
    for n in set(re.findall(r"p_named_lov=>'([^']+)'", text)):
        if n not in lovs_here | other_lovs: problems.append('named LOV %s not defined' % n)
    spec_raw = open(PKG, encoding='utf-8').read()
    body_raw = open(PKG.replace('_spec.sql', '_body.sql'), encoding='utf-8').read()
    members = {}
    for m in re.finditer(r'(?ms)^\s*(?:PROCEDURE|FUNCTION)\s+(\w+)\s*(\((.*?)\))?\s*(?:RETURN\s+\w+\s*)?;', pkg_txt):
        members[m.group(1).upper()] = set(re.findall(r'(?m)(?:^|,|\()\s*([A-Z_0-9$]+)\s+(?:IN|OUT)\b', m.group(3) or ''))
    for m in re.finditer(r'SPSS4140\.([A-Z_0-9]+)(\(([^()]*(?:\([^()]*\)[^()]*)*)\))?', code):
        name, args = m.group(1), m.group(3) or ''
        if name not in members:
            problems.append('SPSS4140.%s not in spss4140_spec.sql' % name)
            continue
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if given - members[name]:
            problems.append('call SPSS4140.%s: unknown parameters %s' % (name, sorted(given - members[name])))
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS4140', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS4140', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
