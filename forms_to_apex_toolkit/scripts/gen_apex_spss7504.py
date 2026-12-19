# -*- coding: utf-8 -*-
"""
gen_apex_spss7504.py - step 04: APEX 21.2 component export of SPSS7504 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS7504 (choose the containers of a declaration that are inspected by X-ray, اختيار الحاويات المطلوب فحصها
بالأشعة; modules 5872 supervisor, 5932 group head = P_OPRTN_MODE 2, 6653 export = P_DCLTN_MODE 2): the declaration
DCLTN is found by its key; the tab canvas CG$M_TAB_1 shows the delivery orders + items (import) or the BLs + BL items
(export) with the X-ray / manual / live-means marks of every container; the current container shows its inspection
history VC_INSPCTS; the side-menu functions (PU EXEC_FUNS) select / cancel / change the inspection of the containers.
Layout: page 7504 = hero + query-only Form region DCLTN (key items = search, counts, handling company) + real Tabs
Container CG_M_TAB_1 (Forms tab canvas) with read-only grids + region CONTAINER (current record: X-ray tick, remarks)
+ read-only grid VC_INSPCTS + read-only grid DCLTN_ITEMS (spread table). No search page (the key is the search).
Cloned from scripts/gen_apex_spss7502.py (shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS7504/SPSS7504_apex_page_spec.md. The design data is in this file: change it here and re-run.

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss7504.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS7504'
PG = 7504
PI = 'P7504_'
SHARED_BASE = 87504                # SPSS forms: 8 + form number
TITLE = 'اختيار الحاويات المطلوب فحصها بالأشعة'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = []          # PORTS_LOV = LOV_SD_PORTS, LOV_PORT_DSC_AREA = LOV_PORT_CONTRACTORS (both reused)
STATIC_LOVS = []
REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_PORT_CONTRACTORS']   # SUPPORT_ENTRY / SPSS2110 exports
MESSAGES = []      # no DML on a region: every write is a package member

# ----------------------------------------------------------------------------- page 7504
R_DCLTN, R_TABS = '7504:plug:DCLTN', '7504:plug:CG_M_TAB_1'
R_TAB1, R_TAB2 = '7504:plug:CG_M_TAB_1_PAGE_1', '7504:plug:CG_M_TAB_1_PAGE_2'
R_CNTNR, R_MSG = '7504:plug:CONTAINER', '7504:plug:PAGE_MESSAGE'
R_RDS = '7504:plug:DETAILS'

HIJRI = '&P7504_HIJRI_DATE_FORMAT.'
IMPORT_ = 'NVL(:P7504_P_DCLTN_MODE, 1) <> 2'
EXPORT_ = ':P7504_P_DCLTN_MODE = 2'
CNTNR = ':P0_PAGE_PK IS NOT NULL AND :P7504_CNTNR_PK IS NOT NULL'
ALWAYS = '1 = 1'
COLLECTION = 'COLLECTION_XRAY_SELECTION'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
DCLTN_ITEMS = [
    (R_DCLTN, 'PORT_CD4', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P7504_L_SDP_PORT_NAME',
          default='&P_CURR_PORT_CD.', read_only=RECORD,
          src='DCLTN.PORT_CD4 (column PORT_CD; WHEN-CREATE-RECORD := P_CURR_PORT_CD; KEY-LISTVAL / PORT_CD42 PORTS_LOV '
              '= Popup LOV; WHEN-VALIDATE-ITEM 18-200)')),
    (R_DCLTN, 'L_SDP_PORT_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم الجمرك', None, False, 3,
     dict(src='DCLTN.L_SDP_PORT_NAME (non-database, SD_PORTS - POST-QUERY / Additional Output of PORT_CD4)')),
    (R_DCLTN, 'DCLTN_ISN2', 'DCLTN_ISN', 'NATIVE_NUMBER_FIELD', 'الرقم المبدئي', 'NUMBER', False, 2,
     dict(maxlen=11, read_only=RECORD, src='DCLTN.DCLTN_ISN2 (column DCLTN_ISN; WHEN-VALIDATE-ITEM -> EXECUTE_QUERY)')),
    (R_DCLTN, 'DCLTN_TYPE_CD', 'DCLTN_TYPE_CD', 'NATIVE_NUMBER_FIELD', 'نوع البيان', 'NUMBER', False, 1,
     dict(maxlen=3, default='1', read_only=RECORD,
          src='DCLTN.DCLTN_TYPE_CD (WHEN-NEW-FORM-INSTANCE := 1, export mode 3; DCLTN_NBR WHEN-NEW-ITEM-INSTANCE)')),
    (R_DCLTN, 'L_DCLTNT_TYPE_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم النوع', None, False, 2,
     dict(src='DCLTN.L_DCLTNT_TYPE_NAME (non-database, DCLTN_TYPES - POST-QUERY CGFK$QRY_DCLTN_DCLTN_STATUS_FK)')),
    (R_DCLTN, 'DCLTN_NBR', 'DCLTN_NBR', 'NATIVE_NUMBER_FIELD', 'رقم البيان', 'NUMBER', True, 2,
     dict(maxlen=11, read_only=RECORD, src='DCLTN.DCLTN_NBR (Required in Forms; WHEN-VALIDATE-ITEM -> the declaration)')),
    (R_DCLTN, 'DCLTN_DT', 'DCLTN_DT', 'NATIVE_TEXT_FIELD', 'تاريخ البيان', 'DATE', False, 2,
     dict(mask=HIJRI, hijri=True, maxlen=10, read_only=RECORD,
          src='DCLTN.DCLTN_DT (Hijri; narrows several declarations of the number - PU DECLTN_LOV, spec D2)')),
    (R_DCLTN, 'NEW_DCLTN_STA_CD', None, 'NATIVE_TEXT_FIELD', 'حالة البيان', None, False, 1,
     dict(src='DCLTN.NEW_DCLTN_STA_CD (non-database; POST-QUERY := GET_ORG_DCLTN_STATUS)')),
    (R_DCLTN, 'NEW_DCLTN_STA_DESC', None, 'NATIVE_TEXT_FIELD', 'وصف الحالة', None, False, 2,
     dict(src='DCLTN.NEW_DCLTN_STA_DESC (non-database; POST-QUERY := GET_DCLTN_STATUS_DESC)')),
    (R_DCLTN, 'DCLTN_IMPR_NBR', 'IMPR_NBR', 'NATIVE_TEXT_FIELD', 'مستورد/مصدر', 'NUMBER', True, 2,
     dict(src='DCLTN.DCLTN_IMPR_NBR (column IMPR_NBR, query only)')),
    (R_DCLTN, 'L_IMP_ARBC_IMPR_NAME', None, 'NATIVE_TEXT_FIELD', 'الشركة الوسيطة', None, False, 4,
     dict(src='DCLTN.L_IMP_ARBC_IMPR_NAME (non-database, IMPORTERS of AGENT_NBR - CGFK$QRY_DCLTN_DCLTN_AGNT_IMPR)')),
    (R_DCLTN, 'PORT_CNTRCTR_CD', None, 'NATIVE_POPUP_LOV', 'شركة المناولة', 'NUMBER', False, 2,
     dict(lov='LOV_PORT_CONTRACTORS', manual=True, outputs='PORT_CNTRCTR_ANAME:P7504_PORT_CNTRCTR_ANAME',
          src='DCLTN.PORT_CNTRCTR_CD (non-database; POST-QUERY SEA_DLVY_ORDERS; KEY-LISTVAL / CNTRCTR_BUT '
              'LOV_PORT_DSC_AREA.fmx = Popup LOV, spec D3; WHEN-VALIDATE-ITEM)')),
    (R_DCLTN, 'PORT_CNTRCTR_ANAME', None, 'NATIVE_TEXT_FIELD', 'اسم شركة المناولة', None, False, 2,
     dict(src='DCLTN.PORT_CNTRCTR_ANAME (non-database, PORT_CONTRACTORS - Additional Output of PORT_CNTRCTR_CD)')),
    (R_DCLTN, 'CNTNR_COUNT', None, 'NATIVE_TEXT_FIELD', 'حاويات الفحص', None, True, 2,
     dict(src='DCLTN.CNTNR_COUNT (non-database; PU SHOW_DCLTN_CNTNRS_COUNT: containers ticked for X-ray)')),
    (R_DCLTN, 'CNTNR_COUNT2', None, 'NATIVE_TEXT_FIELD', 'حاويات التفريغ', None, False, 2,
     dict(src='DCLTN.CNTNR_COUNT2 (non-database; total - X-ray; SET_ITEM_PROPERTY PROMPT_TEXT -> CNTNR_COUNT2_LABEL)')),
    (R_DCLTN, 'CNTNR_COUNT2_LABEL', None, 'NATIVE_TEXT_FIELD', 'نوع الحاويات الأخرى', None, False, 2,
     dict(src='DCLTN.CNTNR_COUNT2 prompt (باب - أشعة / تفريغ - أشعة / تفريغ فقط)')),
    (R_DCLTN, 'TOT_CNTNR_COUNT', None, 'NATIVE_TEXT_FIELD', 'إجمالي حاويات', None, False, 2,
     dict(src='DCLTN.TOT_CNTNR_COUNT (non-database; containers of the declaration)')),
]

CNTNR_ITEMS = [
    (R_CNTNR, 'CNTNR_MRK', None, 'NATIVE_TEXT_FIELD', 'رقم الحاوية', None, True, 3,
     dict(persistent=True, src='SEA_DLVY_ITEMS.CNTNR_MRK / E_VSLL_BL_ITEMS.L_VCNTS_CNTNR_MRK of the current record')),
    (R_CNTNR, 'CNTNR_SEQ', None, 'NATIVE_TEXT_FIELD', 'م.حاوية', None, False, 1,
     dict(persistent=True, src='SEA_DLVY_ITEMS.CNTNR_SEQ / E_VSLL_BL_ITEMS.CNTNR_SEQ of the current record')),
    (R_CNTNR, 'L_CNTT_CNTNR_TYPE', None, 'NATIVE_TEXT_FIELD', 'نوع الحاوية', None, False, 2,
     dict(persistent=True, src='L_CNTT_CNTNR_TYPE (CNTNR_TYPES) of the current record')),
    (R_CNTNR, 'CNTNR_SELECT_CHK', None, 'NATIVE_TEXT_FIELD', 'اشعه', None, False, 1,
     dict(persistent=True, src='SEA_DLVY_ITEMS.CNTNR_SELECT_CHK / E_VSLL_BL_ITEMS.EXP_CNTNR_SELECT_CHK (check box; Y = '
                               'ticked, pending until SAVE - spec D1)')),
    (R_CNTNR, 'HAND', None, 'NATIVE_TEXT_FIELD', 'يدوي', None, False, 1,
     dict(persistent=True, src='SEA_DLVY_ITEMS.HAND / E_VSLL_BL_ITEMS.EXP_HAND (check box, query only)')),
    (R_CNTNR, 'ISD', None, 'NATIVE_TEXT_FIELD', 'وسائل', None, False, 1,
     dict(persistent=True, src='SEA_DLVY_ITEMS.ISD / E_VSLL_BL_ITEMS.EXP_ISD (check box, query only)')),
    (R_CNTNR, 'INSPCT_RMRKS', None, 'NATIVE_TEXTAREA', 'ملاحظات', None, True, 12,
     dict(maxlen=200, src='VC_INSPCTS.INSPCT_RMRKS (WHEN-VALIDATE-ITEM: UPDATE of every row of the container; saved by SAVE)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_DCLTN, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'DECLARATIONS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_DCLTN, 'P_OPRTN_MODE', None, None, 'Y', None, ':PARAMETER.P_OPRTN_MODE (SC_PORT_SETTING; 2 = group head)'),
    (R_DCLTN, 'P_DCLTN_MODE', None, None, 'Y', None, ':PARAMETER.P_DCLTN_MODE (SC_PORT_SETTING; 2 = export)'),
    (R_DCLTN, 'P_DCLTN_ISN', None, None, 'Y', None, ':PARAMETER.P_DCLTN_ISN of the caller (Per Request)'),
    (R_DCLTN, 'DSCHRG_AREA_CD', None, None, 'Y', None, 'DCLTN.DSCHRG_AREA_CD (non-database; POST-QUERY SEA_DLVY_ORDERS)'),
    (R_DCLTN, 'CNTNR_PK', None, None, 'Y', None, 'the current container (ROWID of VSSL_CNTNRS; link column of the item grids)'),
    (R_DCLTN, 'SELECT_ALLOWED', None, None, 'Y', 'N', 'CNTNR_SELECT_CHK UPDATE_ALLOWED of the current record'),
    (R_DCLTN, 'LOCAL_INSPECTION_DATE', None, None, 'Y', None, ':PARAMETER.P_LCL_NSP_BY_DCLN_DT (grid SQL bind)'),
    (R_DCLTN, 'PAGE_MESSAGE', None, None, 'Y', None, 'STR.DISPALERT / FLASH_ALERT texts of the page load'),
    (R_DCLTN, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_DCLTN, 'CONFIRM_TEXT', None, None, 'N', None, 'STR.DISPALERT CONFIRM text of the function (EXEC_FUNS)'),
    (R_DCLTN, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of SAVE / a function'),
    (R_DCLTN, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_DCLTN, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_DCLTN, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT'),
]

PERSISTENT_HIDDEN = {'P_OPRTN_MODE', 'P_DCLTN_MODE', 'CNTNR_PK', 'SELECT_ALLOWED', 'PAGE_MESSAGE', 'DSCHRG_AREA_CD',
                     'LOCAL_INSPECTION_DATE'}

DECLARATION = ' WHERE d.ROWID = CHARTOROWID(:P0_PAGE_PK)'
URL_ROWID = "TRANSLATE(ROWIDTOCHAR(vc.ROWID), '+/', '-_')"   # URL-safe: a '+' in f?p arrives as a space

def marks(alias, export):
    """X-ray tick (collection, pending), HAND / ISD (POST-QUERY of the item block) of the container of the row"""
    by_dcltn = ("(d.dcltn_dt < TO_DATE(:P7504_LOCAL_INSPECTION_DATE, 'YYYY-MM-DD HH24:MI:SS') "
                "OR ci.dcltn_isn = d.dcltn_isn OR ci.dcltn_isn IS NULL)")
    cond = '1 = 1' if export else by_dcltn
    key = ('ci.port_cd = {a}.port_cd AND ci.mfst_type = {a}.mfst_type AND ci.mfst_nbr = {a}.mfst_nbr '
           'AND ci.mfst_dt = {a}.mfst_dt AND ci.cntnr_seq = {a}.cntnr_seq').format(a=alias)
    pair = '((ci.inspct_actn_cd = 1 AND ci.inspct_result_cd = 2) OR (ci.inspct_actn_cd = 5 AND ci.inspct_result_cd = 8))'
    return '\n'.join([
        "       (SELECT CASE MAX(ac.c002) WHEN 'Y' THEN 'نعم' ELSE 'لا' END FROM apex_collections ac",
        "         WHERE ac.collection_name = '%s' AND ac.c001 = ROWIDTOCHAR(%s.ROWID)) AS cntnr_select_chk," % (COLLECTION, alias),
        "       CASE WHEN EXISTS (SELECT 1 FROM vssl_cntnr_inspcts ci WHERE %s" % key,
        "                            AND %s AND ci.isd_flag = 1 AND %s) THEN 'نعم' ELSE 'لا' END AS isd," % (pair, cond),
        "       CASE WHEN EXISTS (SELECT 1 FROM vssl_cntnr_inspcts ci WHERE %s" % key,
        "                            AND %s AND (ci.isd_flag IS NULL%s) AND %s) THEN 'نعم' ELSE 'لا' END AS hand,"
        % (pair, '' if export else ' OR ci.isd_flag = 1', cond)])

SDO_SQL = '\n'.join([
    '-- block SDO: delivery orders of the declaration (relation CGFK$SDO_DCLTN_FK); POST-QUERY CGFK$QRY_SDO_SDO_VM_FK /',
    '-- CGFK$QRY_SDO_SDO_SHAG_FK (unload date, agent name).',
    'SELECT ROWIDTOCHAR(sdo.ROWID) AS row_id, sdo.shpg_agnt_nbr AS sdo_shpg_agnt_nbr, sa.agnt_arbc_name AS l_shag_agnt_arbc_name,',
    '       sdo.do_nbr, FORMS_APX.HIJRI_TEXT(sdo.do_iss_dt) AS do_iss_dt, sdo.mfst_nbr,',
    '       FORMS_APX.HIJRI_TEXT(sdo.mfst_dt) AS mfst_dt, FORMS_APX.HIJRI_TEXT(vm.unld_dt) AS l_vm_unld_dt',
    '  FROM declarations d, sea_dlvy_orders sdo, shpg_agnts sa, vssl_mfsts vm',
    DECLARATION,
    '   AND sdo.port_cd = d.port_cd AND sdo.dcltn_isn = d.dcltn_isn',
    '   AND sa.shpg_agnt_nbr (+) = sdo.shpg_agnt_nbr',
    '   AND vm.port_cd (+) = sdo.mfst_port_cd AND vm.mfst_type (+) = sdo.mfst_type AND vm.mfst_nbr (+) = sdo.mfst_nbr',
    '   AND vm.mfst_dt (+) = sdo.mfst_dt'])

SDI_SQL = '\n'.join([
    '-- block SEA_DLVY_ITEMS: items of every delivery order of the declaration; POST-QUERY CGFK$QRY_SEA_DLVY_ITEMS_SDI_VB',
    '-- (BL, container, shipping country / port) + the marks; block ORDER BY PRCSD_ITEM_SEQ = column sorting.',
    'SELECT ROWIDTOCHAR(sdi.ROWID) AS row_id, %s AS cntnr_pk,' % URL_ROWID,
    "       CASE WHEN vc.ROWID IS NOT NULL THEN 'اختيار' END AS choose_cntnr, sdi.prcsd_item_seq, vc.cntnr_mrk,",
    '       sdi.bl_seq, vbi.item_gds_desc, ct.cntnr_type AS l_cntt_cntnr_type,',
    marks('vc', False),
    '       ctry.crty_arbc_name AS l_ctry_crty_arbc_name, fp.port_arbc_name AS l_fp_port_arbc_name',
    '  FROM declarations d, sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_bls vb, vssl_cntnrs vc,',
    '       cntnr_types ct, foriegn_ports fp, countries ctry',
    DECLARATION,
    '   AND sdo.port_cd = d.port_cd AND sdo.dcltn_isn = d.dcltn_isn',
    '   AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr AND sdi.do_nbr = sdo.do_nbr',
    '   AND sdi.do_iss_dt = sdo.do_iss_dt',
    '   AND vbi.port_cd (+) = sdi.mfst_port_cd AND vbi.mfst_type (+) = sdi.mfst_type AND vbi.mfst_nbr (+) = sdi.mfst_nbr',
    '   AND vbi.mfst_dt (+) = sdi.mfst_dt AND vbi.bl_seq (+) = sdi.bl_seq AND vbi.item_seq (+) = sdi.item_seq',
    '   AND vb.port_cd (+) = vbi.port_cd AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vb.mfst_dt (+) = vbi.mfst_dt AND vb.bl_seq (+) = vbi.bl_seq',
    '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq',
    '   AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd',
    '   AND fp.port_cd (+) = vb.frgn_port_cd AND fp.ctry_cd (+) = vb.ctry_cd AND fp.port_type_cd (+) = vb.frgn_port_type_cd',
    '   AND ctry.ctry_cd (+) = fp.ctry_cd',
    ' ORDER BY sdi.prcsd_item_seq'])

EVB_SQL = '\n'.join([
    '-- block E_VSSL_BLS: export BLs of the declaration; POST-QUERY CGFK$QRY_E_VSSL_BLS_VB_FP_FK.',
    'SELECT ROWIDTOCHAR(vb.ROWID) AS row_id, vb.mfst_nbr, FORMS_APX.HIJRI_TEXT(vb.mfst_dt) AS mfst_dt, vb.bl_seq,',
    '       vb.bl_nbr, fp.port_arbc_name AS l_fp_port_arbc_name, ctry.crty_arbc_name AS l_ctry_crty_arbc_name',
    '  FROM declarations d, vssl_bls vb, foriegn_ports fp, countries ctry',
    DECLARATION,
    '   AND vb.port_cd = d.port_cd AND vb.dcltn_isn = d.dcltn_isn',
    '   AND fp.port_cd (+) = vb.frgn_port_cd AND fp.ctry_cd (+) = vb.ctry_cd AND fp.port_type_cd (+) = vb.frgn_port_type_cd',
    '   AND ctry.ctry_cd (+) = fp.ctry_cd'])

EVBI_SQL = '\n'.join([
    '-- block E_VSLL_BL_ITEMS: items of every export BL of the declaration; POST-QUERY CGFK$QRY_E_VSLL_BL_ITEMS_VBI_V',
    '-- + the marks (EXP_CNTNR_SELECT_CHK / EXP_HAND / EXP_ISD).',
    'SELECT ROWIDTOCHAR(vbi.ROWID) AS row_id, %s AS cntnr_pk,' % URL_ROWID,
    "       CASE WHEN vc.ROWID IS NOT NULL THEN 'اختيار' END AS choose_cntnr, vbi.bl_seq, vbi.item_seq, vbi.item_gds_desc,",
    '       vbi.actl_qty, vbi.actl_wgt, vbi.cntnr_seq, vc.cntnr_mrk AS l_vcnts_cntnr_mrk, ct.cntnr_type AS l_cntt_cntnr_type,',
    marks('vc', True).rstrip(','),
    '  FROM declarations d, vssl_bls vb, vssl_bl_items vbi, vssl_cntnrs vc, cntnr_types ct',
    DECLARATION,
    '   AND vb.port_cd = d.port_cd AND vb.dcltn_isn = d.dcltn_isn',
    '   AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr',
    '   AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq',
    '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq',
    '   AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd'])

VCI_SQL = '\n'.join([
    '-- block VC_INSPCTS: inspection history of the current container (PRE-QUERY = the current item record);',
    '-- block ORDER BY INSPCT_ACTN_SEQ DESC (report sorting).',
    'SELECT ROWIDTOCHAR(vci.ROWID) AS row_id, vci.inspct_actn_seq, FORMS_APX.HIJRI_TEXT(vci.inspct_actn_date) AS inspct_actn_date,',
    "       TO_CHAR(vci.inspct_actn_time, 'HH24:MI') AS inspct_actn_time,",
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
    "       vci.inspct_rmrks, CASE vci.inspct_sta_cd WHEN 1 THEN 'ساري' WHEN 2 THEN 'ملغي' END AS inspct_sta, vci.user_id,",
    '       (SELECT MAX(rm.risk_msg) FROM vssl_cntnrs_risk_msgs rm WHERE rm.port_cd = vc.port_cd AND rm.mfst_type = vc.mfst_type',
    '           AND rm.mfst_nbr = vc.mfst_nbr AND rm.mfst_dt = vc.mfst_dt AND rm.cntnr_seq = vc.cntnr_seq) AS risk_msg',
    '  FROM vssl_cntnrs vc, vssl_cntnr_inspcts vci',
    ' WHERE vc.ROWID = CHARTOROWID(:P7504_CNTNR_PK)',
    '   AND vci.port_cd = vc.port_cd AND vci.mfst_type = vc.mfst_type AND vci.mfst_nbr = vc.mfst_nbr',
    '   AND vci.mfst_dt = vc.mfst_dt AND vci.cntnr_seq = vc.cntnr_seq',
    ' ORDER BY vci.inspct_actn_seq DESC'])

DI_SQL = '\n'.join([
    '-- block DCLTN_ITEMS (spread table CG$SPREAD_TABLE_1): items of the declaration; POST-QUERY',
    '-- CGFK$QRY_DCLTN_ITEMS_DCLTN_IT_ / _2 (unit and origin country names).',
    'SELECT ROWIDTOCHAR(di.ROWID) AS row_id, di.item_seq, di.item_desc, ctry.crty_arbc_name AS l_ctry_crty_arbc_name,',
    '       di.inv_qty, mu.msr_arbc_name AS l_mu_msr_arbc_name, di.final_tariff_cd, di.cif_cost',
    '  FROM declarations d, dcltn_items di, countries ctry, measure_units mu',
    DECLARATION,
    '   AND di.port_cd = d.port_cd AND di.dcltn_isn = d.dcltn_isn',
    '   AND ctry.ctry_cd (+) = di.ctry_cd AND mu.msr_unit (+) = di.inv_msr_unit'])

CHOOSE_URL = 'f?p=&APP_ID.:7504:&SESSION.::&DEBUG.::P7504_CNTNR_PK:&CNTNR_PK.'

T, PK, H, L = 'text', 'pk', 'hidden', 'link'
MARK_COLS = [('CNTNR_SELECT_CHK', 'اشعه', 'VARCHAR2', T), ('HAND', 'يدوي', 'VARCHAR2', T), ('ISD', 'وسائل', 'VARCHAR2', T)]
GRIDS = [
    dict(key='7504:plug:SDO', block='SDO', title='أذونات التسليم', seq=10, parent=R_TAB1, uid='750400000210', sql=SDO_SQL,
         items='', empty='لا توجد أذونات تسليم على البيان',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('SDO_SHPG_AGNT_NBR', 'الوكيل', 'NUMBER', T),
               ('L_SHAG_AGNT_ARBC_NAME', 'اسم وكيل الشحن', 'VARCHAR2', T), ('DO_NBR', 'اذن التسليم', 'NUMBER', T),
               ('DO_ISS_DT', 'تاريخ الأذن', 'VARCHAR2', T), ('MFST_NBR', 'المانفيست', 'NUMBER', T),
               ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', T), ('L_VM_UNLD_DT', 'تاريخ التفريغ', 'VARCHAR2', T)],
         src='SPSS7504.SDO (SEA_DLVY_ORDERS of the declaration, query only, tab page 1)'),
    dict(key='7504:plug:SEA_DLVY_ITEMS', block='SEA_DLVY_ITEMS', title='الحاويات', seq=20, parent=R_TAB1,
         uid='750400000310', sql=SDI_SQL, items='P7504_LOCAL_INSPECTION_DATE', empty='لا توجد أصناف', link=CHOOSE_URL,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('CNTNR_PK', None, 'VARCHAR2', H), ('CHOOSE_CNTNR', 'الحاوية', 'VARCHAR2', L),
               ('PRCSD_ITEM_SEQ', 'م.', 'NUMBER', T), ('CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2', T),
               ('BL_SEQ', 'م.بوليصة', 'NUMBER', T), ('ITEM_GDS_DESC', 'وصف البضاعة', 'VARCHAR2', T),
               ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2', T)] + MARK_COLS +
              [('L_CTRY_CRTY_ARBC_NAME', 'بلد الشحن', 'VARCHAR2', T), ('L_FP_PORT_ARBC_NAME', 'ميناء الشحن', 'VARCHAR2', T)],
         src='SPSS7504.SEA_DLVY_ITEMS (delivery items, tab page 1; check boxes CNTNR_SELECT_CHK / HAND / ISD shown as '
             'text; link column = the current record)'),
    dict(key='7504:plug:E_VSSL_BLS', block='E_VSSL_BLS', title='بوالص الصادر', seq=10, parent=R_TAB2, uid='750400000410',
         sql=EVB_SQL, items='', empty='لا توجد بوالص على البيان',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('MFST_NBR', 'رقم مانفيست', 'NUMBER', T),
               ('MFST_DT', 'تاريخ مانفيست', 'VARCHAR2', T), ('BL_SEQ', 'م.بوليصة', 'NUMBER', T),
               ('BL_NBR', 'بوليصة', 'VARCHAR2', T), ('L_FP_PORT_ARBC_NAME', 'جمرك التفريغ', 'VARCHAR2', T),
               ('L_CTRY_CRTY_ARBC_NAME', 'دولة التفريغ', 'VARCHAR2', T)],
         src='SPSS7504.E_VSSL_BLS (VSSL_BLS of the export declaration, query only, tab page 2)'),
    dict(key='7504:plug:E_VSLL_BL_ITEMS', block='E_VSLL_BL_ITEMS', title='الحاويات', seq=20, parent=R_TAB2,
         uid='750400000510', sql=EVBI_SQL, items='', empty='لا توجد أصناف', link=CHOOSE_URL,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('CNTNR_PK', None, 'VARCHAR2', H), ('CHOOSE_CNTNR', 'الحاوية', 'VARCHAR2', L),
               ('BL_SEQ', 'م.بوليصة', 'NUMBER', T), ('ITEM_SEQ', 'م.صنف', 'NUMBER', T),
               ('ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2', T), ('ACTL_QTY', 'الكمية', 'NUMBER', T),
               ('ACTL_WGT', 'الوزن', 'NUMBER', T), ('CNTNR_SEQ', 'م.حاوية', 'NUMBER', T),
               ('L_VCNTS_CNTNR_MRK', 'رقم حاوية', 'VARCHAR2', T), ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2', T)]
              + MARK_COLS,
         src='SPSS7504.E_VSLL_BL_ITEMS (VSSL_BL_ITEMS of the export BLs, tab page 2; check boxes EXP_CNTNR_SELECT_CHK / '
             'EXP_HAND / EXP_ISD shown as text; link column = the current record)'),
    dict(key='7504:plug:VC_INSPCTS', block='VC_INSPCTS', title='عمليات الفحص على الحاوية', seq=40, parent=None,
         uid='750400000610', sql=VCI_SQL, items='P7504_CNTNR_PK', empty='لا توجد عمليات فحص على الحاوية', display=CNTNR,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('INSPCT_ACTN_SEQ', 'مسلسل', 'NUMBER', T),
               ('INSPCT_ACTN_DATE', 'التاريخ', 'VARCHAR2', T), ('INSPCT_ACTN_TIME', 'الوقت', 'VARCHAR2', T),
               ('INSPCT_ACTN', 'العملية', 'VARCHAR2', T), ('INSPCT_RESULT', 'النتيجة', 'VARCHAR2', T),
               ('INSPCT_RMRKS', 'ملاحظات', 'VARCHAR2', T), ('INSPCT_STA', 'الحالة', 'VARCHAR2', T),
               ('USER_ID', 'الموظف', 'VARCHAR2', T), ('RISK_MSG', 'رسالة تحذيرية', 'VARCHAR2', T)],
         src='SPSS7504.VC_INSPCTS (VSSL_CNTNR_INSPCTS of the current container, query only; POST-QUERY risk message '
             'FLASH_ALERT = column RISK_MSG)'),
    dict(key='7504:plug:DCLTN_ITEMS', block='DCLTN_ITEMS', title='أصناف البيان', seq=50, parent=None,
         uid='750400000710', sql=DI_SQL, items='', empty='لا توجد أصناف على البيان', display=RECORD,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('ITEM_SEQ', 'م.صنف', 'NUMBER', T),
               ('ITEM_DESC', 'بيان الاستيراد', 'VARCHAR2', T), ('L_CTRY_CRTY_ARBC_NAME', 'المنشأ', 'VARCHAR2', T),
               ('INV_QTY', 'الكمية', 'NUMBER', T), ('L_MU_MSR_ARBC_NAME', 'وحدة', 'VARCHAR2', T),
               ('FINAL_TARIFF_CD', 'بند التعرفة', 'VARCHAR2', T), ('CIF_COST', 'القيمة سيف', 'NUMBER', T)],
         src='SPSS7504.DCLTN_ITEMS (spread table canvas CG$SPREAD_TABLE_1, query only)'),
]

FORM_INIT = "'INIT'"
SEARCH_REQ = ":REQUEST = 'EXECUTE_QUERY'"
SAVE_REQ = ":REQUEST = 'SAVE'"
TOGGLE_REQ = ":REQUEST = 'TOGGLE_XRAY'"
FUNCTION_REQ = ":REQUEST = 'EXECUTE_FUNCTION'"
APP_USER_ARGS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 5, 'PAGE MESSAGE', ':P7504_PAGE_MESSAGE := NULL;', None,
     'messages of this page load only', None, None),
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS7504.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of DECLARATIONS)', None, None),
    ('BEFORE_HEADER', 15, 'PARAMETERS',
     ":P7504_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P7504_MODULE_ID, FORM_NAME => 'SPSS7504');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 18, 'PARAMETERS ENTRY',
     'SPSS7504.PARAMETERS_ENTRY(P_DCLTN_ISN => :P7504_P_DCLTN_ISN, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
     'P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7504_CNTNR_PK);',
     ':P7504_P_DCLTN_ISN IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_DCLTN_ISN of the caller -> EXECUTE_QUERY)', None, None),
    ('BEFORE_HEADER', 19, 'LOCAL INSPECTION DATE',
     ':P7504_LOCAL_INSPECTION_DATE := SPSS7504.LOCAL_INSPECTION_DATE_TEXT;', None,
     'FORM.WHEN-NEW-FORM-INSTANCE :PARAMETER.P_LCL_NSP_BY_DCLN_DT', None, None),
    ('BEFORE_HEADER', 20, 'SELECTION INITIALIZE',
     'SPSS7504.SELECTION_INITIALIZE(P_PAGE_PK => :P0_PAGE_PK, P_OPRTN_MODE => :P7504_P_OPRTN_MODE, '
     'SSO_APP_USER => :SSO_APP_USER);', None,
     'DCLTN.WHEN-NEW-RECORD-INSTANCE AUTO_SELECT_ALL_CNTNR + item block POST-QUERY (pending ticks, spec D1)', None, None),
    ('BEFORE_HEADER', 25, 'CNTNR_PK CHECK',
     'SPSS7504.CNTNR_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7504_CNTNR_PK);',
     None, 'the current container belongs to the declaration shown', None, None),
    ('BEFORE_HEADER', 40, 'P0_PAGE_PK', ':P7504_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 45, 'Initialize form DCLTN', FORM_INIT, None, 'block DCLTN fetch (query only)', None, R_DCLTN),
    ('BEFORE_HEADER', 47, 'DCLTN_TYPE_CD DEFAULT', ':P7504_DCLTN_TYPE_CD := 3;', ':P0_PAGE_PK IS NULL AND ' + EXPORT_,
     'FORM.WHEN-NEW-FORM-INSTANCE (export mode: DCLTN_TYPE_CD := 3)', None, None),
    ('BEFORE_HEADER', 50, 'DCLTN POST-QUERY',
     'SPSS7504.DCLTN_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_USER_TYPE => :V_USR_TYPE, '
     'P_L_SDP_PORT_NAME => :P7504_L_SDP_PORT_NAME, P_NEW_DCLTN_STA_CD => :P7504_NEW_DCLTN_STA_CD, '
     'P_NEW_DCLTN_STA_DESC => :P7504_NEW_DCLTN_STA_DESC, P_L_DCLTNT_TYPE_NAME => :P7504_L_DCLTNT_TYPE_NAME, '
     'P_L_IMP_ARBC_IMPR_NAME => :P7504_L_IMP_ARBC_IMPR_NAME, P_PORT_CNTRCTR_CD => :P7504_PORT_CNTRCTR_CD, '
     'P_PORT_CNTRCTR_ANAME => :P7504_PORT_CNTRCTR_ANAME, P_DSCHRG_AREA_CD => :P7504_DSCHRG_AREA_CD, '
     'P_MESSAGE => :P7504_PAGE_MESSAGE);',
     RECORD, 'DCLTN.POST-QUERY (port name, original status, type, agent, handling company, SAS alerts)', None, None),
    ('BEFORE_HEADER', 55, 'SHOW DCLTN CNTNRS COUNT',
     'SPSS7504.SHOW_DCLTN_CNTNRS_COUNT(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_COUNT => :P7504_CNTNR_COUNT, '
     'P_CNTNR_COUNT2 => :P7504_CNTNR_COUNT2, P_TOT_CNTNR_COUNT => :P7504_TOT_CNTNR_COUNT, '
     'P_CNTNR_COUNT2_LABEL => :P7504_CNTNR_COUNT2_LABEL);',
     RECORD, 'DCLTN.WHEN-NEW-RECORD-INSTANCE SHOW_DCLTN_CNTNRS_COUNT / E_SHOW_DCLTN_CNTNRS_COUNT', None, None),
    ('BEFORE_HEADER', 60, 'CONTAINER POST-QUERY',
     'SPSS7504.CONTAINER_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7504_CNTNR_PK, '
     'P_CNTNR_MRK => :P7504_CNTNR_MRK, P_CNTNR_SEQ => :P7504_CNTNR_SEQ, P_L_CNTT_CNTNR_TYPE => :P7504_L_CNTT_CNTNR_TYPE, '
     'P_CNTNR_SELECT_CHK => :P7504_CNTNR_SELECT_CHK, P_SELECT_ALLOWED => :P7504_SELECT_ALLOWED, '
     'P_HAND => :P7504_HAND, P_ISD => :P7504_ISD);',
     CNTNR, 'SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS POST-QUERY + WHEN-NEW-RECORD-INSTANCE of the current record', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P7504_MODULE_ID, P_HERO_TITLE => :P7504_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 10, 'DCLTN EXECUTE-QUERY',
     'SPSS7504.DCLTN_EXECUTE_QUERY(P_PORT_CD4 => :P7504_PORT_CD4, P_DCLTN_ISN2 => :P7504_DCLTN_ISN2, '
     'P_DCLTN_TYPE_CD => :P7504_DCLTN_TYPE_CD, P_DCLTN_NBR => :P7504_DCLTN_NBR, P_DCLTN_DT => :P7504_DCLTN_DT, '
     'P_DCLTN_MODE => :P7504_P_DCLTN_MODE, P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7504_CNTNR_PK);',
     SEARCH_REQ, 'DCLTN_ISN2 / DCLTN_NBR WHEN-VALIDATE-ITEM + EXECUTE_QUERY of DCLTN + POST-QUERY mode check', None, None),
    ('AFTER_SUBMIT', 20, 'CNTNR_SELECT_CHK WHEN-CHECKBOX-CHANGED',
     'SPSS7504.CNTNR_SELECT_CHK_CHANGED(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7504_CNTNR_PK, '
     'P_OPRTN_MODE => :P7504_P_OPRTN_MODE, SSO_APP_USER => :SSO_APP_USER);',
     TOGGLE_REQ + ' AND ' + CNTNR,
     'CNTNR_SELECT_CHK WHEN-MOUSE-CLICK + WHEN-CHECKBOX-CHANGED (pending tick until SAVE, spec D1)', None, None),
    ('AFTER_SUBMIT', 30, 'SAVE SELECTION',
     'SPSS7504.SAVE_SELECTION(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7504_CNTNR_PK, '
     'P_INSPCT_RMRKS => :P7504_INSPCT_RMRKS, P_OPRTN_MODE => :P7504_P_OPRTN_MODE, %s, '
     'P_FUNCTION_MESSAGE => :P7504_FUNCTION_MESSAGE);' % APP_USER_ARGS,
     SAVE_REQ + ' AND ' + RECORD, 'TOOLBAR.SAVE: COMMIT of the X-ray choice (SELECT_CNTNR) + remarks; 1-170',
     '&P7504_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 40, 'EXECUTE-FUNCTION',
     'SPSS7504.EXEC_FUNS(FUNCTION_CODE => :P7504_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7504_CNTNR_PK, '
     'P_OPRTN_MODE => :P7504_P_OPRTN_MODE, P_PORT_CNTRCTR_CD => :P7504_PORT_CNTRCTR_CD, '
     'P_DSCHRG_AREA_CD => :P7504_DSCHRG_AREA_CD, %s, P_FUNCTION_MESSAGE => :P7504_FUNCTION_MESSAGE);' % APP_USER_ARGS,
     FUNCTION_REQ + ' AND ' + RECORD, 'PU EXEC_FUNS (TMPLT EXECUTE_FUNCTION of the Page Functions list)',
     '&P7504_FUNCTION_MESSAGE.', None),
]

VALIDATIONS = [   # name, item, code, condition, source
    ('PORT_CD4 VALIDATION', 'PORT_CD4', 'RETURN SPSS7504.PORT_CD4_VALIDATION(P_PORT_CD4 => :P7504_PORT_CD4);', SEARCH_REQ,
     'DCLTN.PORT_CD4.WHEN-VALIDATE-ITEM (SD_PORTS, 18-200)'),
    ('DCLTN_DT VALIDATION', 'DCLTN_DT', 'RETURN SPSS7504.DCLTN_DT_VALIDATION(P_DCLTN_DT => :P7504_DCLTN_DT);', SEARCH_REQ,
     'DCLTN.DCLTN_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('PORT_CNTRCTR_CD VALIDATION', 'PORT_CNTRCTR_CD',
     'RETURN SPSS7504.PORT_CNTRCTR_CD_VALIDATION(P_PORT_CNTRCTR_CD => :P7504_PORT_CNTRCTR_CD);', FUNCTION_REQ,
     'DCLTN.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (PORT_CONTRACTORS)'),
]

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = ['PRINT_DEC_CNTNRS', 'SELECT_ALL_CNTNRS', 'CANCEL_ALL_CNTNRS', 'XRAY_AFTER_MANUAL', 'CANCEL_XRAY_AFTER_MANUAL',
             'XRAY_AFTER_DOOR', 'CANCEL_XRAY_AFTER_DOOR', 'TRNFR_DCLTN_TO_BANK1', 'TRNFR_DCLTN_TO_BANK2', 'UPDT_PORT_CONTR',
             'MANUAL_AFTER_DXRAY', 'ISD_AFTER_DXRAY', 'CHANGE_2_XRAY_MANUAL', 'CHANGE_2_XRAY_ISD', 'CANCEL_MANUAL_ISD',
             'DISP_MANUAL_RESONS', 'CHNG_MANUAL_RESONS', 'DISPLAY_BL_ROUTES']

SUBMIT_FUN = "apex.page.submit({request: 'EXECUTE_FUNCTION', showWait: true});"
CONFIRM_JS = ("var t = $v('P7504_CONFIRM_TEXT'); if (t) { apex.message.confirm(t, function (ok) { if (ok) { %s } }); } "
              "else { %s }" % (SUBMIT_FUN, SUBMIT_FUN))
ENTER_JS = "apex.page.submit({request: 'EXECUTE_QUERY', showWait: true});"

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('DCLTN KEY-ENTER', 'keyup', ('ITEM', 'P7504_DCLTN_ISN2,P7504_DCLTN_NBR,P7504_DCLTN_DT'),
     ('JAVASCRIPT_EXPRESSION', 'this.browserEvent.which === 13'), False, [dict(action='JS', code=ENTER_JS)],
     'DCLTN.DCLTN_ISN2 / DCLTN_NBR / DCLTN_DT WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY after the key is entered)'),
    ('PORT_CD4 WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7504_PORT_CD4'), ('NOT_NULL', None), False,
     [chk('SPSS7504.PORT_CD4_VALIDATION(P_PORT_CD4 => :P7504_PORT_CD4)', I('PORT_CD4'))],
     'DCLTN.PORT_CD4.WHEN-VALIDATE-ITEM (18-200; the name is the Additional Output of the Popup LOV)'),
    ('PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7504_PORT_CNTRCTR_CD'), ('NOT_NULL', None), False,
     [chk('SPSS7504.PORT_CNTRCTR_CD_VALIDATION(P_PORT_CNTRCTR_CD => :P7504_PORT_CNTRCTR_CD)', I('PORT_CNTRCTR_CD'))],
     'DCLTN.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (the name is the Additional Output of the Popup LOV)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P7504_FUNCTION_CODE := '%s';\nSPSS7504.CHECK_FUNCTION(FUNCTION_CODE => '%s', P_PAGE_PK => :P0_PAGE_PK, "
          "P_CNTNR_PK => :P7504_CNTNR_PK, P_OPRTN_MODE => :P7504_P_OPRTN_MODE, P_DCLTN_MODE => :P7504_P_DCLTN_MODE, "
          "P_PORT_CNTRCTR_CD => :P7504_PORT_CNTRCTR_CD, P_CONFIRM_TEXT => :P7504_CONFIRM_TEXT);" % (code, code),
          I('CNTNR_PK', 'P_OPRTN_MODE', 'P_DCLTN_MODE', 'PORT_CNTRCTR_CD'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules + the confirm alert of PU EXEC_FUNS, then the submit' % code)
    for code in FUNCTIONS]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck
gen_common.load(globals(), 'search')   # search page <page>01 (user request 2026-12-17)

def static_lovs():
    """static shared LOVs (Forms list items), as gen_apex_spss7501.py"""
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
def rds_child(text):
    """the first create_page_plug of text gets p_include_in_reg_disp_sel_yn Y (as gen_apex_spss6100.py)"""
    t = re.sub(r"(,p_plug_display_sequence=>\d+\n)", r"\1,p_include_in_reg_disp_sel_yn=>'Y'\n", text, count=1)
    assert "p_include_in_reg_disp_sel_yn=>'Y'" in t, 'RDS flag'
    return t

def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS7504/f345_spss7504.sql
-- Generated by: Claude Code (scripts/gen_apex_spss7504.py, step 04) from
--               analysis/SPSS7504/SPSS7504_apex_page_spec.md, %s, form SPSS7504 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: query-only native Form region DCLTN on
--               DECLARATIONS (key ROWID, its key items are the search) + Tabs Container CG_M_TAB_1 (Forms tab canvas)
--               with read-only grids (X-ray / manual / live-means marks), region CONTAINER (tick + remarks), read-only grids VC_INSPCTS and DCLTN_ITEMS; one-line calls
--               into package SPSS7504 (version 001) and FORMS_APX; LOV_APX unchanged.
-- Contents    : component export INTO application 203530: static LOVs %s, page 7504 (main; no search page).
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
''' % (DATE, TITLE, ', '.join(l[0] for l in STATIC_LOVS), ', '.join(REUSED_LOVS))

def items(P_, rows, seq, form_region):
    for region, name, col, kind, label, dt, newline, span, x in rows:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        P_.append(page_item(PG, R_DCLTN if form_region else region, seq, it, form_region=form_region))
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
        ('p_page_comment', src('SPSS7504.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1 + tab canvas CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS7504.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-search" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الفحص</div><div class="cg-hero-t">&P7504_HERO_TITLE.</div>'
            '<div class="cg-hero-d">اختيار حاويات البيان للفحص بالأشعة ومتابعة المعاينة</div></div></div></div>')
    nid('7504:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7504:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('DCLTN_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS7504.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_MSG, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_MSG)), ('p_plug_name', q('رسالة')), ('p_region_name', q('PAGE_MESSAGE')),
        ('p_region_css_classes', q('cg-card')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '6'), ('p_plug_source', q('<div class="cg-hero-d">&P7504_PAGE_MESSAGE.</div>')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P7504_PAGE_MESSAGE')),
        ('p_plug_comment', src('SPSS7504 STR.DISPALERT of the page load (text escaped by the package) / spec 3'))]))
    A(form_region(R_DCLTN, 'البيـــــــــــــان الجمركي', 'DCLTN', 10, 'DECLARATIONS', '',
                  'SPSS7504.DCLTN (master, single record, base table DECLARATIONS, query only; key mode ROWID; the key '
                  'items are the search) / spec 3'))
    A(button(PG, '7504:btn:EXECUTE_QUERY', R_DCLTN, 40, 'EXECUTE_QUERY', 'بحث', 'fa-search', 'cg-b-search', 'SUBMIT',
             'SPSS7504 DCLTN EXECUTE_QUERY (DCLTN_ISN2 / DCLTN_NBR WHEN-VALIDATE-ITEM) / spec 3',
             condition=':P0_PAGE_PK IS NULL'))
    A(tabs_region(PG, R_TABS, 'التفاصيل', 'CG_M_TAB_1', 20, None,
                  'SPSS7504 tab canvas CG$M_TAB_1 (2 tab pages, one shown by P_DCLTN_MODE - PRE-FORM) -> Tabs Container '
                  '(Static ID without $) / spec 2', RECORD))
    A(static_region(R_TAB1, 'الوارد', 'CG_M_TAB_1_PAGE_1', 10, R_TABS,
                    'SPSS7504 tab page CG$M_TAB_1_PAGE_1 (blocks SDO + SEA_DLVY_ITEMS; import mode) / spec 3', condition=IMPORT_))
    A(static_region(R_TAB2, 'الصادر', 'CG_M_TAB_1_PAGE_2', 20, R_TABS,
                    'SPSS7504 tab page CG$M_TAB_1_PAGE_2 (blocks E_VSSL_BLS + E_VSLL_BL_ITEMS; export mode) / spec 3',
                    condition=EXPORT_))
    A(static_region(R_CNTNR, 'الحاوية المختارة', 'CONTAINER', 30, None,
                    'SPSS7504 current record of SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS (the container of VC_INSPCTS) / spec 3',
                    condition=CNTNR))
    A(button(PG, '7504:btn:TOGGLE_XRAY', R_CNTNR, 80, 'TOGGLE_XRAY', 'اختيار / إلغاء الأشعة', 'fa-check-square-o', 'cg-b-save', 'SUBMIT',
             'SPSS7504 CNTNR_SELECT_CHK WHEN-CHECKBOX-CHANGED (pending tick, spec D1) / spec 3',
             condition=":P7504_SELECT_ALLOWED = 'Y'"))
    UNCERTAIN.add('Tabs Container CG_M_TAB_1 (REGION_TABS) with static tab children in the slot SUB_REGIONS and '
                  'read-only grids inside the tabs')
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('التفاصيل')), ('p_region_name', q('DCLTN_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '35'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS7504 detail blocks VC_INSPCTS / DCLTN_ITEMS outside the tab canvas -> Region Display '
                               'Selector with Show All (template Tabs Container) / spec 2'))]))
    for g in GRIDS:
        gg = list_grid(PG, g, g['parent'], g.get('link'))
        if g['parent'] is None:
            gg[0] = rds_child(gg[0])
        P_.extend(gg)
    nid('7504:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('7504:branch:STAY')), ('p_branch_name', q('SPSS7504 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:7504:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the declaration after EXECUTE_QUERY / COMMIT (P0_PAGE_PK kept) / spec 3'))]))
    seq = items(P_, DCLTN_ITEMS, 0, True)
    seq = items(P_, CNTNR_ITEMS, seq, False)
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
        key = '7504:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS7504 ' + s + ' / spec 4', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS7504 ' + s + ' / spec 4', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_07504', '\n'.join(P_))

def gen():
    out = [header()]
    W = out.append
    out.extend(static_lovs())
    out.extend(shared_components())
    W(main_page())
    W(search_page_for(declaration_search('1 = 1', note='every type, as DCLTN_EXECUTE_QUERY of the port')))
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
