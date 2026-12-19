# -*- coding: utf-8 -*-
"""
gen_apex_spss7505.py - step 04: APEX 21.2 component export of SPSS7505 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS7505 (X-ray image of a container, استعراض صورة الفحص بالأشعة; modules 5855 import / 6655 export / 10717
transhipment): the container VSSL_CNTNRS is found from the list of X-rayed containers (LOV form LOV_XRAY_CNTNRS) or by
manifest + container sequence (CNTNR_SEQ2.KEY-NEXT-ITEM); the page shows the container VC (query only), the tab canvas
CG$M_TAB_1 (import BL items + delivery orders / export BL items), the declaration items and the X-ray images
XRAY_CNTNR_INSPCTS. Layout: page 7505 = hero + search region + query-only Form region VC + a real Tabs Container
CG_M_TAB_1 (Forms tab canvas, CLAUDE.md 3g / 3e) + Region Display Selector DCLTN_ITEMS / XRAY_IMG_BLK. No search page
(the search region is the Forms enter-query of VC). Cloned from scripts/gen_apex_spss7501.py (shared code in
scripts/gen_common/, gen_common.load).

Design: analysis/SPSS7505/SPSS7505_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS7505/f345_spss7505.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS7505/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss7505.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS7505'
PG = 7505
PI = 'P7505_'
SHARED_BASE = 87505                # SPSS forms: 8 + form number
TITLE = 'استعراض صورة الفحص بالأشعة'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS7505_XRAY_CONTAINERS', lov_apx.call('LOV_XRAY_CNTNRS', P_DCLTN_MODE_ITEM='P7505_P_DCLTN_MODE',
                                             P_DCLTN_ISN_ITEM='P7505_P_DCLTN_ISN'),
     [('D', 'علامة الحاوية', 'VARCHAR2'), ('MFST_NBR', 'المانفيست', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('CNTNR_SEQ', 'م.حاوية', 'NUMBER'), ('ENTRY_DATE_TIME', 'وقت الفحص', 'VARCHAR2'),
      ('XRAY_SCAN_ID', 'رقم الفحص', 'VARCHAR2'), ('CSTMS_WS_ID', 'جهاز الفحص', 'VARCHAR2')],
     'PU CALL_LOV_XRAY_CNTNR -> LOV form LOV_XRAY_CNTNRS (X-rayed containers; R = ROWID of VSSL_CNTNRS)'),
    ('SPSS7505_MANIFESTS', lov_apx.call('VESSEL_MANIFESTS', P_PORT_ITEM='P_CURR_PORT_CD',
                                       P_MFST_TYPE_ITEM='P7505_SEARCH_MFST_TYPE'),
     [('D', 'المانفيست', 'VARCHAR2'), ('SHIP_CD', 'رمز السفينة', 'NUMBER'), ('VSSL_ARBC_NAME', 'السفينة', 'VARCHAR2'),
      ('VYG_NBR', 'الرحلة', 'VARCHAR2')],
     'VC.SHOW_VSL_MNFST -> PU CALL_VSSL_MNFST_LOV -> LOV form LOV_VSSL_MFSTS (manifests of the port; R = ROWID)'),
    ('SPSS7505_CONTAINERS', lov_apx.call('LOV_VSSL_CNTNRS', P_MANIFEST_ITEM='P7505_SEARCH_MANIFEST'),
     [('D', 'م.الحاوية', 'NUMBER'), ('CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2'), ('CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2'),
      ('SHPG_AGNT_NBR', 'وكيل الشحن', 'NUMBER')],
     'VC.SHOW_CNTNR_LOV -> PU CALL_LOV_VSSL_CNTNRS -> LOV form LOV_VSSL_CNTNRS (containers of the manifest)'),
]

REUSED_LOVS = []

MESSAGES = []      # query-only form: no DML, no constraint text

# ----------------------------------------------------------------------------- page 7505
R_SEARCH, R_VC, R_TABS = '7505:plug:SEARCH_BLK', '7505:plug:VC', '7505:plug:CG_M_TAB_1'
R_TAB1, R_TAB2 = '7505:plug:CG_M_TAB_1_PAGE_1', '7505:plug:CG_M_TAB_1_PAGE_2'
R_MSG, R_RDS = '7505:plug:PAGE_MESSAGE', '7505:plug:VC_DETAILS'

HIJRI = '&P7505_HIJRI_DATE_FORMAT.'
IMPORT_ = 'NVL(:P7505_P_DCLTN_MODE, 1) <> 2'
EXPORT_ = ':P7505_P_DCLTN_MODE = 2'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
SEARCH_ITEMS = [
    (R_SEARCH, 'SEARCH_XRAY_CNTNR', None, 'NATIVE_POPUP_LOV', 'الحاويات المصورة بالأشعة', None, True, 4,
     dict(lov='SPSS7505_XRAY_CONTAINERS',
          src='VC.CNTNR_MRK.KEY-NEXT-ITEM / VC.SHOW_XRAY_CNTNR (PU CALL_LOV_XRAY_CNTNR: LOV form LOV_XRAY_CNTNRS; the '
              'mark typed in Forms = the search of the Popup LOV - spec D2)')),
    (R_SEARCH, 'SEARCH_MANIFEST', None, 'NATIVE_POPUP_LOV', 'المانفيست', None, True, 3,
     dict(lov='SPSS7505_MANIFESTS',
          src='VC.MFST_NBR3 + MFST_DT3 in enter-query (VC.SHOW_VSL_MNFST: LOV form LOV_VSSL_MFSTS; R = ROWID of the '
              'manifest)')),
    (R_SEARCH, 'SEARCH_CNTNR_SEQ', None, 'NATIVE_POPUP_LOV', 'م.الحاوية', None, False, 2,
     dict(lov='SPSS7505_CONTAINERS', cascade='P7505_SEARCH_MANIFEST',
          src='VC.CNTNR_SEQ2 in enter-query (VC.SHOW_CNTNR_LOV: LOV form LOV_VSSL_CNTNRS; KEY-NEXT-ITEM queries VC)')),
]

VC_ITEMS = [
    (R_VC, 'MFST_NBR3', 'MFST_NBR', 'NATIVE_DISPLAY_ONLY', 'المانفيست', 'NUMBER', True, 2,
     dict(src='VC.MFST_NBR3 (VSSL_CNTNRS.MFST_NBR)')),
    (R_VC, 'MFST_DT3', 'MFST_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ المانفيست', 'DATE', False, 2,
     dict(mask=HIJRI, src='VC.MFST_DT3 (VSSL_CNTNRS.MFST_DT, Hijri)')),
    (R_VC, 'CNTNR_SEQ2', 'CNTNR_SEQ', 'NATIVE_DISPLAY_ONLY', 'م.الحاوية', 'NUMBER', False, 2,
     dict(src='VC.CNTNR_SEQ2 (VSSL_CNTNRS.CNTNR_SEQ)')),
    (R_VC, 'CNTNR_MRK', 'CNTNR_MRK', 'NATIVE_DISPLAY_ONLY', 'رقم الحاوية', 'VARCHAR2', False, 3,
     dict(src='VC.CNTNR_MRK (VSSL_CNTNRS.CNTNR_MRK)')),
    (R_VC, 'L_CNTT_CNTNR_TYPE', None, 'NATIVE_TEXT_FIELD', 'نوع الحاوية', None, True, 4,
     dict(src='VC.L_CNTT_CNTNR_TYPE (non-database, CNTNR_TYPES - VC POST-QUERY)')),
    (R_VC, 'CNTNR_STATUS', None, 'NATIVE_TEXT_FIELD', 'نتيجة الفحص', None, False, 4,
     dict(src='VC.CNTNR_STATUS (non-database, PU GET_CNTNR_STATUS - VC POST-QUERY)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_VC, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_CNTNRS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_VC, 'P_DCLTN_MODE', None, None, 'Y', None, ':PARAMETER.P_DCLTN_MODE (SC_PORT_SETTING of the module: 5855 = 1, '
                                                 '6655 = 2; process MODULE NAME)'),
    (R_VC, 'P_MOSAFANEH', None, None, 'Y', '0', ':PARAMETER.P_MOSAFANEH (Initial Value 0; module 10717 has no '
                                                'SC_PORT_SETTING row - spec D6)'),
    (R_VC, 'P_DCLTN_ISN', None, None, 'Y', None, ':PARAMETER.P_DCLTN_ISN of the caller'),
    (R_VC, 'P_STATS_ISN', None, None, 'Y', None, ':PARAMETER.P_STATS_ISN of the caller'),
    (R_VC, 'P_MFST_PORT_CD', None, None, 'Y', None, ':PARAMETER.P_MFST_PORT_CD of the caller'),
    (R_VC, 'P_MFST_TYPE', None, None, 'Y', None, ':PARAMETER.P_MFST_TYPE of the caller'),
    (R_VC, 'P_MFST_NBR', None, None, 'Y', None, ':PARAMETER.P_MFST_NBR of the caller'),
    (R_VC, 'P_MFST_DT', None, None, 'Y', None, ':PARAMETER.P_MFST_DT of the caller (Hijri text)'),
    (R_VC, 'P_CNTNR_SEQ', None, None, 'Y', None, ':PARAMETER.P_CNTNR_SEQ of the caller'),
    (R_VC, 'SEARCH_MFST_TYPE', None, None, 'Y', None, 'manifest type of the search lists (2 export, else 1)'),
    (R_VC, 'PAGE_MESSAGE', None, None, 'Y', None, 'information texts of the page load (shown in PAGE_MESSAGE)'),
    (R_VC, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION)'),
    (R_VC, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of a function'),
    (R_VC, 'CALL_URL', None, None, 'N', None, 'URL of a function (FOS SPSS7505.CALL_FUNCTION; none here)'),
    (R_VC, 'CALL_TARGET', None, None, 'N', None, 'how to run the function'),
    (R_VC, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_VC, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_VC, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT'),
]

PERSISTENT_HIDDEN = {'P_DCLTN_MODE', 'P_MOSAFANEH', 'P_DCLTN_ISN', 'P_STATS_ISN', 'SEARCH_MFST_TYPE', 'PAGE_MESSAGE'}

CONTAINER = ['  FROM vssl_cntnrs vc, vssl_bl_items vbi',
             ' WHERE vc.ROWID = CHARTOROWID(:P0_PAGE_PK)',
             '   AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr',
             '   AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq']

VBI_SQL = '\n'.join([
    '-- block VBI: BL items of the container (relation CGFK$VBI_VC_FK); POST-QUERY CGFK$QRY_VBI_VBI_VB_FK.',
    'SELECT ROWIDTOCHAR(vbi.ROWID) AS row_id, vbi.bl_seq AS bl_seq2, vb.bl_nbr AS l_vb_bl_nbr,',
    '       ctry.crty_arbc_name AS l_ctry_crty_arbc_name, fp.port_eng_name AS l_fp_port_eng_name, vbi.item_seq AS item_seq2,',
    '       vbi.item_gds_desc',
    '  FROM vssl_cntnrs vc, vssl_bl_items vbi, vssl_bls vb, foriegn_ports fp, countries ctry'] + CONTAINER[1:] + [
    '   AND vb.port_cd (+) = vbi.port_cd AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vb.mfst_dt (+) = vbi.mfst_dt AND vb.bl_seq (+) = vbi.bl_seq',
    '   AND fp.port_cd (+) = vb.frgn_port_cd AND fp.ctry_cd (+) = vb.ctry_cd AND fp.port_type_cd (+) = vb.frgn_port_type_cd',
    '   AND ctry.ctry_cd (+) = fp.ctry_cd'])

SDI_SQL = '\n'.join([
    '-- block SEA_DLVY_ITEMS: delivery orders of the BL items of the container (relation CGFK$SDI_VBI_FK, every item',
    '-- of the container - spec D4); POST-QUERY CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD + status before a suspension.',
    '-- Block ORDER BY PRCSD_ITEM_SEQ (report column sorting).',
    'SELECT ROWIDTOCHAR(sdi.ROWID) AS row_id, sdi.do_nbr AS do_nbr2, FORMS_APX.HIJRI_TEXT(sdi.do_iss_dt) AS do_iss_dt2,',
    '       sdo.dcltn_isn AS sdo_dcltn_isn, imp.arbc_impr_name AS l_imp_arbc_impr_name, d.dcltn_nbr,',
    '       FORMS_APX.HIJRI_TEXT(d.dcltn_dt) AS dcltn_dt,',
    '       SPSS7505.DECLARATION_STATUS_DESC(P_PORT_CD => sdo.port_cd, P_DCLTN_ISN => sdo.dcltn_isn,',
    '                                        P_DCLTN_TYPE_CD => d.dcltn_type_cd) AS l_dcltn_st_dcltn_sta_desc,',
    '       sdi.prcsd_item_seq',
    '  FROM vssl_cntnrs vc, vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations d, importers imp'] + CONTAINER[1:] + [
    '   AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr',
    '   AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq',
    '   AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr',
    '   AND sdo.do_iss_dt = sdi.do_iss_dt',
    '   AND d.port_cd (+) = sdo.port_cd AND d.dcltn_isn (+) = sdo.dcltn_isn',
    '   AND imp.port_cd (+) = d.port_cd AND imp.impr_nbr (+) = d.agent_nbr',
    ' ORDER BY sdi.prcsd_item_seq'])

EVBI_SQL = '\n'.join([
    '-- block E_VSSL_BL_ITEMS: export BL items of the container (relation CGFK$VBI_VC_FK2);',
    '-- POST-QUERY CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V (declaration of the BL, its status, discharge port / country).',
    'SELECT ROWIDTOCHAR(vbi.ROWID) AS row_id, d.dcltn_nbr AS l_dcltn_dcltn_nbr,',
    '       FORMS_APX.HIJRI_TEXT(d.dcltn_dt) AS l_dcltn_dcltn_dt, ds.dcltn_sta_desc AS l_dcltn_st_dcltn_sta_desc,',
    '       vbi.bl_seq, vb.bl_nbr, vbi.item_seq, vbi.item_gds_desc,',
    '       fp.port_arbc_name AS l_fp_port_arbc_name, ctry.crty_arbc_name AS l_ctry_crty_arbc_name',
    '  FROM vssl_cntnrs vc, vssl_bl_items vbi, vssl_bls vb, declarations d, dcltn_status ds, foriegn_ports fp,',
    '       countries ctry'] + CONTAINER[1:] + [
    '   AND vb.port_cd (+) = vbi.port_cd AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vb.mfst_dt (+) = vbi.mfst_dt AND vb.bl_seq (+) = vbi.bl_seq',
    '   AND d.port_cd (+) = vb.port_cd AND d.dcltn_isn (+) = vb.dcltn_isn',
    '   AND ds.dcltn_sta_cd (+) = d.dcltn_sta_cd AND ds.dcltn_type_cd (+) = d.dcltn_type_cd',
    '   AND fp.port_cd (+) = vb.frgn_port_cd AND fp.ctry_cd (+) = vb.ctry_cd AND fp.port_type_cd (+) = vb.frgn_port_type_cd',
    '   AND ctry.ctry_cd (+) = fp.ctry_cd'])

DI_SQL = '\n'.join([
    '-- block DCLTN_ITEMS: items of the declarations of the container (PRE-QUERY: DCLTN_ISN of the current',
    '-- SEA_DLVY_ITEMS / E_VSSL_BL_ITEMS row; here every declaration of the container - spec D4);',
    '-- POST-QUERY CGFK country / measure unit; DUTY_TYPE list item -> CG_REF_CODES DUTY_TYPE.',
    'SELECT ROWIDTOCHAR(di.ROWID) AS row_id, d.dcltn_nbr, di.item_seq, di.item_desc,',
    '       ctry.crty_arbc_name AS l_ctry_crty_arbc_name, di.inv_qty, mu.msr_arbc_name AS l_mu_msr_arbc_name,',
    '       rc.rv_meaning AS duty_type, di.cif_cost, di.final_tariff_cd',
    '  FROM dcltn_items di, declarations d, countries ctry, measure_units mu, cg_ref_codes rc',
    ' WHERE (di.port_cd, di.dcltn_isn) IN',
    '       (SELECT sdo.port_cd, sdo.dcltn_isn',
    '          FROM vssl_cntnrs vc, vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo',
    '         WHERE vc.ROWID = CHARTOROWID(:P0_PAGE_PK) AND NVL(:P7505_P_DCLTN_MODE, 1) <> 2',
    '           AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr',
    '           AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq',
    '           AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr',
    '           AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq',
    '           AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr',
    '           AND sdo.do_iss_dt = sdi.do_iss_dt',
    '        UNION',
    '        SELECT vb.port_cd, vb.dcltn_isn',
    '          FROM vssl_cntnrs vc, vssl_bl_items vbi, vssl_bls vb',
    '         WHERE vc.ROWID = CHARTOROWID(:P0_PAGE_PK) AND :P7505_P_DCLTN_MODE = 2',
    '           AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr',
    '           AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq',
    '           AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr',
    '           AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq)',
    '   AND d.port_cd (+) = di.port_cd AND d.dcltn_isn (+) = di.dcltn_isn',
    '   AND ctry.ctry_cd (+) = di.ctry_cd AND mu.msr_unit (+) = di.inv_msr_unit',
    "   AND rc.rv_domain (+) = 'DUTY_TYPE' AND rc.rv_low_value (+) = TO_CHAR(di.duty_type)"])

XRAY_SQL = '\n'.join([
    '-- block XRAY_IMG_BLK: X-ray images of the container (relation CGFK$CINSPS_VCNTS_FK); POST-QUERY SHOW_IMAGE reads',
    '-- the file XRAY_IMAGE_PATH into the image item - the path is shown; the scan id opens SPSS7506 (SHOW_PIC).',
    "SELECT TRANSLATE(ROWIDTOCHAR(x.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    "       TO_CHAR(x.entry_date_time, :GREGORIAN_DATE_FORMAT) AS entry_date_time,",
    '       x.xray_scan_id, x.xray_image_file_name, x.xray_image_path',
    '  FROM vssl_cntnrs vc, xray_cntnr_inspcts x',
    ' WHERE vc.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND x.port_cd = vc.port_cd AND x.mfst_type = vc.mfst_type AND x.mfst_nbr = vc.mfst_nbr',
    '   AND x.mfst_dt = vc.mfst_dt AND x.cntnr_seq = vc.cntnr_seq'])

T, PK = 'text', 'pk'
GRIDS = [
    dict(key='7505:plug:VBI', block='VBI', title='أصناف بوليصة الشحن', seq=10, parent=R_TAB1, uid='750500000210',
         sql=VBI_SQL, items='', empty='لا توجد أصناف على الحاوية',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('BL_SEQ2', 'م. البوليصة', 'NUMBER', T),
               ('L_VB_BL_NBR', 'رقم البوليصة', 'VARCHAR2', T), ('L_CTRY_CRTY_ARBC_NAME', 'بلد الشحن', 'VARCHAR2', T),
               ('L_FP_PORT_ENG_NAME', 'ميناء الشحن', 'VARCHAR2', T), ('ITEM_SEQ2', 'م صنف', 'NUMBER', T),
               ('ITEM_GDS_DESC', 'وصف البضاعة حسب الشحن', 'VARCHAR2', T)],
         src='SPSS7505.VBI (VSSL_BL_ITEMS of the container, query only, tab page 1)'),
    dict(key='7505:plug:SEA_DLVY_ITEMS', block='SEA_DLVY_ITEMS', title='أصناف اذن التسليم', seq=20, parent=R_TAB1,
         uid='750500000310', sql=SDI_SQL, items='', empty='لا توجد أذونات تسليم',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('DO_NBR2', 'اذن التسليم', 'NUMBER', T),
               ('DO_ISS_DT2', 'تاريخه', 'VARCHAR2', T), ('SDO_DCLTN_ISN', 'مبدئي البيان', 'NUMBER', T),
               ('L_IMP_ARBC_IMPR_NAME', 'المستورد', 'VARCHAR2', T), ('DCLTN_NBR', 'رقم البيــان', 'NUMBER', T),
               ('DCLTN_DT', 'تاريخه', 'VARCHAR2', T), ('L_DCLTN_ST_DCLTN_STA_DESC', 'حــالة البيان', 'VARCHAR2', T),
               ('PRCSD_ITEM_SEQ', 'مسلسل الصنف على اذن التسليم', 'NUMBER', T)],
         src='SPSS7505.SEA_DLVY_ITEMS (delivery orders of the items, query only, tab page 1)'),
    dict(key='7505:plug:E_VSSL_BL_ITEMS', block='E_VSSL_BL_ITEMS', title='أصناف الصادر', seq=10, parent=R_TAB2,
         uid='750500000410', sql=EVBI_SQL, items='', empty='لا توجد أصناف صادر',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('L_DCLTN_DCLTN_NBR', 'البيان', 'NUMBER', T),
               ('L_DCLTN_DCLTN_DT', 'تاريخه', 'VARCHAR2', T), ('L_DCLTN_ST_DCLTN_STA_DESC', 'الحالة', 'VARCHAR2', T),
               ('BL_SEQ', 'م.بوليصة', 'NUMBER', T), ('BL_NBR', 'رقم بوليصة', 'VARCHAR2', T),
               ('ITEM_SEQ', 'م.صنف', 'NUMBER', T), ('ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2', T),
               ('L_FP_PORT_ARBC_NAME', 'جمرك التفريغ', 'VARCHAR2', T), ('L_CTRY_CRTY_ARBC_NAME', 'بلد التفريغ', 'VARCHAR2', T)],
         src='SPSS7505.E_VSSL_BL_ITEMS (export BL items of the container, query only, tab page 2)'),
    dict(key='7505:plug:DCLTN_ITEMS', block='DCLTN_ITEMS', title='أصناف البيان', seq=40, parent=None, uid='750500000510',
         sql=DI_SQL, items='P7505_P_DCLTN_MODE', empty='لا توجد أصناف بيان', display=RECORD,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('DCLTN_NBR', 'رقم البيان', 'NUMBER', T),
               ('ITEM_SEQ', 'م.صنـف', 'NUMBER', T), ('ITEM_DESC', 'وصـف البضاعـة في البيان', 'VARCHAR2', T),
               ('L_CTRY_CRTY_ARBC_NAME', 'بــــلد المنشأ', 'VARCHAR2', T), ('INV_QTY', 'الكميـــة', 'NUMBER', T),
               ('L_MU_MSR_ARBC_NAME', 'وحدة', 'VARCHAR2', T), ('DUTY_TYPE', 'نوع الرسـوم', 'VARCHAR2', T),
               ('CIF_COST', 'القيمة سيف', 'NUMBER', T), ('FINAL_TARIFF_CD', 'بند التعرفة', 'VARCHAR2', T)],
         src='SPSS7505.DCLTN_ITEMS (items of the declarations of the container, query only, canvas CG$PAGE_1)'),
    dict(key='7505:plug:XRAY_IMG_BLK', block='XRAY_IMG_BLK', title='صـــــورة الأشعـــــة', seq=50, parent=None,
         uid='750500000610', sql=XRAY_SQL, items='', empty='لا توجد صور أشعة للحاوية', display=RECORD,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('ENTRY_DATE_TIME', 'وقت الفحص', 'VARCHAR2', T),
               ('XRAY_SCAN_ID', 'رقم تعريف الصورة (تكبير الصورة)', 'VARCHAR2', 'link'), ('XRAY_IMAGE_FILE_NAME', 'اسم ملف الصورة', 'VARCHAR2', T),
               ('XRAY_IMAGE_PATH', 'مسار الصورة', 'VARCHAR2', T)],
         link='f?p=&APP_ID.:7506:&SESSION.::&DEBUG.:RP,7506:P7506_XRAY_ROW_ID:&ROW_ID.',
         src='SPSS7505.XRAY_IMG_BLK (XRAY_CNTNR_INSPCTS of the container, query only, canvas CG$PAGE_1; button SHOW_PIC '
             'CALL_FORM SPSS7506 = link of XRAY_SCAN_ID to the modal dialog 7506)'),
]

FORM_INIT = "'INIT'"
SEARCH_REQ = ":REQUEST = 'EXECUTE_QUERY'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 5, 'PAGE MESSAGE', ':P7505_PAGE_MESSAGE := NULL;', None,
     'messages of this page load only', None, None),
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS7505.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of VSSL_CNTNRS)', None, None),
    ('BEFORE_HEADER', 15, 'PARAMETERS',
     ":P7505_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P7505_MODULE_ID, FORM_NAME => 'SPSS7505');\n"
     ":P7505_SEARCH_MFST_TYPE := CASE WHEN :P7505_P_DCLTN_MODE = 2 THEN 2 ELSE 1 END;", None,
     'f345 module id of the Page Functions list; manifest type of the search lists (CNTNR_SEQ2.KEY-NEXT-ITEM)',
     None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS ENTRY',
     'SPSS7505.PARAMETERS_ENTRY(P_MFST_PORT_CD => :P7505_P_MFST_PORT_CD, P_MFST_TYPE => :P7505_P_MFST_TYPE, '
     'P_MFST_NBR => :P7505_P_MFST_NBR, P_MFST_DT => :P7505_P_MFST_DT, P_CNTNR_SEQ => :P7505_P_CNTNR_SEQ, '
     'P_MOSAFANEH => :P7505_P_MOSAFANEH, P_PAGE_PK => :P0_PAGE_PK, P_MESSAGE => :P7505_PAGE_MESSAGE);',
     ':P7505_P_MFST_PORT_CD IS NOT NULL AND :P7505_P_MFST_TYPE IS NOT NULL AND :P7505_P_MFST_NBR IS NOT NULL '
     'AND :P7505_P_MFST_DT IS NOT NULL AND :P7505_P_CNTNR_SEQ IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE (caller parameters -> VC.PRE-QUERY + EXECUTE_QUERY)', None, None),
    ('BEFORE_HEADER', 25, 'WHEN-NEW-FORM-INSTANCE',
     'SPSS7505.WHEN_NEW_FORM_INSTANCE(P_DCLTN_ISN => :P7505_P_DCLTN_ISN, P_STATS_ISN => :P7505_P_STATS_ISN, '
     'P_DCLTN_MODE => :P7505_P_DCLTN_MODE, P_CURR_PORT_CD => :P_CURR_PORT_CD, P_MESSAGE => :P7505_PAGE_MESSAGE);',
     ':P0_PAGE_PK IS NULL AND (:P7505_P_DCLTN_ISN IS NOT NULL OR :P7505_P_STATS_ISN IS NOT NULL)',
     'FORM.WHEN-NEW-FORM-INSTANCE (X-ray images of the declaration of the caller -> CALL_LOV_XRAY_CNTNR - spec D3)',
     None, None),
    ('BEFORE_HEADER', 40, 'P0_PAGE_PK', ':P7505_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 45, 'Initialize form VC', FORM_INIT, None, 'block VC fetch (query only)', None, R_VC),
    ('BEFORE_HEADER', 50, 'VC POST-QUERY',
     'SPSS7505.VC_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_DCLTN_ISN => :P7505_P_DCLTN_ISN, '
     'P_L_CNTT_CNTNR_TYPE => :P7505_L_CNTT_CNTNR_TYPE, P_CNTNR_STATUS => :P7505_CNTNR_STATUS, '
     'P_MESSAGE => :P7505_PAGE_MESSAGE);',
     ':P7505_ROW_ID IS NOT NULL', 'VC.POST-QUERY (container type, result of the last inspection)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P7505_MODULE_ID, P_HERO_TITLE => :P7505_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 10, 'CNTNR_SEQ2 KEY-NEXT-ITEM',
     'SPSS7505.CNTNR_SEQ2_KEY_NEXT_ITEM(P_SEARCH_XRAY_CNTNR => :P7505_SEARCH_XRAY_CNTNR, '
     'P_SEARCH_MANIFEST => :P7505_SEARCH_MANIFEST, P_SEARCH_CNTNR_SEQ => :P7505_SEARCH_CNTNR_SEQ, '
     'P_MOSAFANEH => :P7505_P_MOSAFANEH, P_PAGE_PK => :P0_PAGE_PK, P_MESSAGE => :P7505_PAGE_MESSAGE);',
     SEARCH_REQ, 'VC.CNTNR_SEQ2.KEY-NEXT-ITEM / PU CALL_LOV_XRAY_CNTNR (EXECUTE_QUERY of VC)', None, None),
]

VALIDATIONS = [   # name, item, code, condition, source
    ('CNTNR_SEQ2 VALIDATION', 'SEARCH_CNTNR_SEQ',
     'RETURN SPSS7505.CNTNR_SEQ2_VALIDATION(P_SEARCH_XRAY_CNTNR => :P7505_SEARCH_XRAY_CNTNR, '
     'P_SEARCH_MANIFEST => :P7505_SEARCH_MANIFEST, P_SEARCH_CNTNR_SEQ => :P7505_SEARCH_CNTNR_SEQ);', SEARCH_REQ,
     'VC.CNTNR_SEQ2.KEY-NEXT-ITEM (manifest + container, or a container of the X-ray list)'),
]

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

I = lambda *names: [PI + n for n in names]

FUNCTIONS = ['SPSS7505F1', 'SPSS7505F2']

FUN_ARGS = 'P_PAGE_PK => :P0_PAGE_PK, P_MODULE_ID => :P7505_MODULE_ID'

CONFIRM_JS = ("if ($v('P7505_CONFIRM_TEXT')) { apex.message.confirm($v('P7505_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = "var u = $v('P7505_CALL_URL'); if (u) { apex.navigation.redirect(u); }"

SEARCH_JS = "apex.page.submit({request: 'EXECUTE_QUERY', showWait: true});"

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('SEARCH_XRAY_CNTNR WHEN-LIST-CHANGED', 'change', ('ITEM', 'P7505_SEARCH_XRAY_CNTNR'), ('NOT_NULL', None), False,
     [dict(action='JS', code=SEARCH_JS)],
     'PU CALL_LOV_XRAY_CNTNR (a chosen container is queried at once: GO_BLOCK VC + EXECUTE_QUERY)'),
    ('SEARCH_CNTNR_SEQ KEY-NEXT-ITEM', 'change', ('ITEM', 'P7505_SEARCH_CNTNR_SEQ'), ('NOT_NULL', None), False,
     [dict(action='JS', code=SEARCH_JS)],
     'VC.CNTNR_SEQ2.KEY-NEXT-ITEM / SHOW_CNTNR_LOV (manifest + container: EXECUTE_QUERY of VC)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P7505_FUNCTION_CODE := '%s';\nSPSS7505.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, "
          "P_CONFIRM_TEXT => :P7505_CONFIRM_TEXT);" % (code, code, FUN_ARGS),
          I('MODULE_ID'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS + PU EXEC_FUNS' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS7505.CALL_FUNCTION(FUNCTION_CODE => :P7505_FUNCTION_CODE, %s, '
          'P_CALL_URL => :P7505_CALL_URL, P_CALL_TARGET => :P7505_CALL_TARGET);' % FUN_ARGS,
          I('FUNCTION_CODE', 'MODULE_ID'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of the chosen function (CALL_SPSS7505F1 / F2 - reports not converted, spec D8)'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck
gen_common.load(globals(), 'search')   # search page <page>01 (user request 2026-12-17)

SEARCH_SPEC = dict(   # search page 750501 (user request 2026-12-17): containers of the manifests the page searches
    title='الحاويات', block='VSSL_CNTNRS_SEARCH',
    sql='\n'.join([
        '-- containers of the port of the user (99 = every port) on manifests of the type of the module (P_DCLTN_MODE 2 =',
        '-- export manifests 2, else import 1, as SEARCH_MFST_TYPE). One optional search text; no ORDER BY, no sorting.',
        'SELECT x.*',
        "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vc.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
        '               vc.cntnr_mrk, vc.mfst_nbr, FORMS_APX.HIJRI_TEXT(vc.mfst_dt) AS mfst_dt, vc.cntnr_seq',
        '          FROM vssl_cntnrs vc',
        '         WHERE vc.port_cd = NVL(:P750501_P_PORT_CD, vc.port_cd)',
        '           AND vc.mfst_type = :P750501_P_MFST_TYPE) x',
        " WHERE (:P750501_SEARCH IS NULL OR INSTR(UPPER(x.cntnr_mrk || '|' || x.mfst_nbr || '|' || x.mfst_dt || '|' ||",
        "                   x.cntnr_seq), UPPER(TRIM(:P750501_SEARCH))) > 0)"]),
    cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2', 'link'),
          ('MFST_NBR', 'المانفيست', 'NUMBER', 'text'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'),
          ('CNTNR_SEQ', 'م.الحاوية', 'NUMBER', 'text')],
    parameters=[('P_PORT_CD', 'CASE WHEN NVL(:P_CURR_PORT_CD, 99) <> 99 THEN :P_CURR_PORT_CD END'),
                ('P_MFST_TYPE', 'CASE WHEN :P7505_P_DCLTN_MODE = 2 THEN 2 ELSE 1 END')],
    link='f?p=&APP_ID.:7505:&SESSION.::&DEBUG.::P0_PAGE_PK:&ROW_ID.',
    source='VSSL_CNTNRS of the port of the user, manifest type of the module')

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS7505/f345_spss7505.sql
-- Generated by: Claude Code (scripts/gen_apex_spss7505.py, step 04) from
--               analysis/SPSS7505/SPSS7505_apex_page_spec.md, %s, form SPSS7505 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: Static region SEARCH_BLK (Popup LOVs),
--               query-only native Form region VC on VSSL_CNTNRS (key ROWID) + Tabs Container CG_M_TAB_1 (Forms tab
--               canvas) with read-only grids, Region Display Selector DCLTN_ITEMS / XRAY_IMG_BLK; side-menu functions
--               (custom events); one-line calls into package SPSS7505 (version 001), FORMS_APX and LOV_APX (033).
-- Contents    : component export INTO application 203530: shared LOVs %s, page 7505 (main; no search page).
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
''' % (DATE, TITLE, ', '.join(l[0] for l in LOVS))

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
        ('p_page_comment', src('SPSS7505.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1 + tab canvas CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS7505.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-image" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الفحص</div><div class="cg-hero-t">&P7505_HERO_TITLE.</div>'
            '<div class="cg-hero-d">استعراض بيانات الحاوية وصور الفحص بالأشعة</div></div></div></div>')
    nid('7505:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7505:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VC_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS7505.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_MSG, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_MSG)), ('p_plug_name', q('رسالة')), ('p_region_name', q('PAGE_MESSAGE')),
        ('p_region_css_classes', q('cg-card')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '6'), ('p_plug_source', q('<div class="cg-hero-d">&P7505_PAGE_MESSAGE.</div>')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P7505_PAGE_MESSAGE')),
        ('p_plug_comment', src('SPSS7505 information texts of the page load (package constants, no user text) / spec D3'))]))
    A(static_region(R_SEARCH, 'البحث عن الحاوية', 'SEARCH_BLK', 8, None,
                    'SPSS7505.VC enter-query (MFST_NBR3 / MFST_DT3 / CNTNR_SEQ2 / CNTNR_MRK + buttons SHOW_*) / spec 3'))
    A(button(PG, '7505:btn:EXECUTE_QUERY', R_SEARCH, 40, 'EXECUTE_QUERY', 'بحث', 'fa-search', 'cg-b-search', 'SUBMIT',
             'SPSS7505 VC.CNTNR_SEQ2.KEY-NEXT-ITEM (EXECUTE_QUERY of VC) / spec 3'))
    A(form_region(R_VC, 'بيانات الحاوية', 'VC', 10, 'VSSL_CNTNRS', '',
                  'SPSS7505.VC (master, single record, base table VSSL_CNTNRS, query only; key mode ROWID) / spec 3'))
    A(tabs_region(PG, R_TABS, 'التفاصيل', 'CG_M_TAB_1', 20, None,
                  'SPSS7505 tab canvas CG$M_TAB_1 (2 tab pages) -> Tabs Container (Static ID without $) / spec 2', RECORD))
    A(static_region(R_TAB1, 'الوارد', 'CG_M_TAB_1_PAGE_1', 10, R_TABS,
                    'SPSS7505 tab page CG$M_TAB_1_PAGE_1 (blocks VBI + SEA_DLVY_ITEMS; PRE-FORM: shown unless '
                    'P_DCLTN_MODE = 2) / spec 3', condition=IMPORT_))
    A(static_region(R_TAB2, 'الصادر', 'CG_M_TAB_1_PAGE_2', 20, R_TABS,
                    'SPSS7505 tab page CG$M_TAB_1_PAGE_2 (block E_VSSL_BL_ITEMS; PRE-FORM: P_DCLTN_MODE = 2) / spec 3',
                    condition=EXPORT_))
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('بيانات البيان وصور الأشعة')), ('p_region_name', q('VC_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '35'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS7505 blocks DCLTN_ITEMS / XRAY_IMG_BLK of canvas CG$PAGE_1 (outside the tab canvas) '
                               '-> Region Display Selector with Show All (template Tabs Container) / spec 2'))]))
    UNCERTAIN.add('Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD / 02 Y / 03 N, template Tabs '
                  'Container (as SPSS6100)')
    for g in GRIDS:
        out = list_grid(PG, g, g['parent'], g.get('link'))
        if not g['parent']:
            out[0] = out[0].replace(",p_plug_template=>", ",p_include_in_reg_disp_sel_yn=>'Y'\n,p_plug_template=>", 1)
        P_.extend(out)
    UNCERTAIN.add('Tabs Container CG_M_TAB_1 (REGION_TABS) with static tab children in the slot SUB_REGIONS and '
                  'read-only grids inside the tabs')
    nid('7505:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('7505:branch:STAY')), ('p_branch_name', q('SPSS7505 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:7505:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the queried container (P0_PAGE_PK kept) / spec 12'))]))
    seq = items(P_, SEARCH_ITEMS, 0, False)
    seq = items(P_, VC_ITEMS, seq, True)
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
        key = '7505:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS7505 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS7505 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_07505', '\n'.join(P_))

def gen():
    out = [header()]
    W = out.append
    out.extend(shared_components())
    W(main_page())
    W(search_page_for(SEARCH_SPEC))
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
