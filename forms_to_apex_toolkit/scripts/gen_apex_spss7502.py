# -*- coding: utf-8 -*-
"""
gen_apex_spss7502.py - step 04: APEX 21.2 component export of SPSS7502 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS7502 (review and record the manual inspection result of the containers of one declaration, مراجعة وتسجيل
نتيجة المعاينة اليدوية لحاويات بيان محدد; modules 5549 / 5550 import, 6651 / 6652 export by SC_PORT_SETTING
P_OPRTN_MODE 5 / 6 and P_DCLTN_MODE): the declaration DCLTN is found by its key (port + initial number, or type + number
[+ date]); the tab canvas CG$M_TAB_1 shows the delivery orders + delivery items (import) or the BLs + BL items (export);
the chosen container shows its inspection history VC_INSPCTS and the new inspection record of the mode.
Layout: page 7502 = hero + query-only Form region DCLTN (its key items are the search, as Forms enter-query) + a real
Tabs Container CG_M_TAB_1 (Forms tab canvas, CLAUDE.md 3g / 3e) with read-only grids + read-only grid VC_INSPCTS +
Static region of the new inspection. No search page (the declaration key is the search, as Forms).
Cloned from scripts/gen_apex_spss7501.py (shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS7502/SPSS7502_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS7502/f345_spss7502.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS7502/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss7502.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-09', '20261209000000'
FORM = 'SPSS7502'
PG = 7502
PI = 'P7502_'
SHARED_BASE = 87502                # SPSS forms: 8 + form number
TITLE = 'مراجعة وتسجيل نتيجة المعاينة اليدوية لحاويات بيان محدد'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = []          # no SQL shared LOV of its own: PORTS_LOV = LOV_SD_PORTS (reused), the other Forms LOVs are lookups

STATIC_LOVS = [    # Forms list items; values from the XML
    ('LOV_MANUAL_INSPECTION_RESULTS', [('دخلت الحاوية للفحص', '0'), ('سليمة-يمكن فسحها', '1'), ('اشتباه-فحص يدوي', '2'),
                                       ('سليمة-سحب عينات', '3'), ('لم يتم الفحص-تعاد للأشعة', '4'),
                                       ('حجز الحاوية ومنع فسحها', '5')],
     'VC_INSPCTS.INSPCT_RESULT_CD (PU RSTRCT_LIST_VALUES, modes 5 / 6: results 0 - 5)'),
    ('LOV_INSPECTION_STATUS', [('ساري', '1'), ('ملغي', '2')], 'VC_INSPCTS.INSPCT_STA_CD (list item)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_INSPECTION_ACTIONS']   # SUPPORT_ENTRY / SPSS7501 exports

MESSAGES = []      # VSSL_CNTNR_INSPCTS is inserted by SPSS7502.VC_INSPCTS_INSERT; DCLTN is query only

# ----------------------------------------------------------------------------- page 7502
R_DCLTN, R_TABS = '7502:plug:DCLTN', '7502:plug:CG_M_TAB_1'
R_TAB1, R_TAB2 = '7502:plug:CG_M_TAB_1_PAGE_1', '7502:plug:CG_M_TAB_1_PAGE_2'
R_CNTNR, R_NEW, R_MSG = '7502:plug:CONTAINER', '7502:plug:VC_INSPCTS_NEW', '7502:plug:PAGE_MESSAGE'

HIJRI = '&P7502_HIJRI_DATE_FORMAT.'
IMPORT_ = 'NVL(:P7502_P_DCLTN_MODE, 1) <> 2'
EXPORT_ = ':P7502_P_DCLTN_MODE = 2'
CNTNR = ':P0_PAGE_PK IS NOT NULL AND :P7502_CNTNR_PK IS NOT NULL'
ALLOWED = ":P7502_INSPECTION_ALLOWED = 'Y'"
NO_RESULT = ":P7502_RESULT_ENTERABLE <> 'Y'"
ALWAYS = '1 = 1'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
DCLTN_ITEMS = [
    (R_DCLTN, 'PORT_CD4', 'PORT_CD', 'NATIVE_POPUP_LOV', 'رمز الجمرك', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P7502_L_SDP_PORT_NAME',
          default='&P_CURR_PORT_CD.', read_only=RECORD,
          src='DCLTN.PORT_CD4 (column PORT_CD; WHEN-CREATE-RECORD := P_CURR_PORT_CD; KEY-LISTVAL / PORT_CD42 PORTS_LOV '
              '= Popup LOV; WHEN-VALIDATE-ITEM 18-200)')),
    (R_DCLTN, 'L_SDP_PORT_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم الجمرك', None, False, 3,
     dict(src='DCLTN.L_SDP_PORT_NAME (non-database, SD_PORTS - POST-QUERY / Additional Output of PORT_CD4)')),
    (R_DCLTN, 'DCLTN_ISN2', 'DCLTN_ISN', 'NATIVE_NUMBER_FIELD', 'الرقم المبدئي', 'NUMBER', False, 2,
     dict(maxlen=11, read_only=RECORD, src='DCLTN.DCLTN_ISN2 (column DCLTN_ISN; WHEN-VALIDATE-ITEM -> EXECUTE_QUERY)')),
    (R_DCLTN, 'DCLTN_TYPE_CD', 'DCLTN_TYPE_CD', 'NATIVE_NUMBER_FIELD', 'نوع البيان', 'NUMBER', False, 1,
     dict(maxlen=3, default='1', read_only=RECORD,
          src='DCLTN.DCLTN_TYPE_CD (Initial Value 1, export mode 3; WHEN-VALIDATE-ITEM 3 / 4 in export mode)')),
    (R_DCLTN, 'L_DCLTNT_TYPE_NAME', None, 'NATIVE_TEXT_FIELD', 'اسم النوع', None, False, 2,
     dict(src='DCLTN.L_DCLTNT_TYPE_NAME (non-database, DCLTN_TYPES - POST-QUERY CGFK$QRY_DCLTN_DCLTN_STATUS_FK)')),
    (R_DCLTN, 'DCLTN_NBR', 'DCLTN_NBR', 'NATIVE_NUMBER_FIELD', 'رقم البيان', 'NUMBER', True, 2,
     dict(maxlen=11, read_only=RECORD, src='DCLTN.DCLTN_NBR (Required in Forms; WHEN-VALIDATE-ITEM -> the declaration)')),
    (R_DCLTN, 'DCLTN_DT', 'DCLTN_DT', 'NATIVE_TEXT_FIELD', 'تاريخ البيان', 'DATE', False, 2,
     dict(mask=HIJRI, hijri=True, maxlen=10, read_only=RECORD,
          src='DCLTN.DCLTN_DT (Hijri; narrows several declarations of the number - PU DECLTN_LOV, spec D2)')),
    (R_DCLTN, 'DCLTN_STA_CD', None, 'NATIVE_TEXT_FIELD', 'حالة البيان', None, False, 1,
     dict(src='DCLTN.DCLTN_STA_CD (POST-QUERY := GET_ORG_DCLTN_STATUS, the status before a suspension)')),
    (R_DCLTN, 'L_DCLTN_STA_DESC', None, 'NATIVE_TEXT_FIELD', 'وصف الحالة', None, False, 2,
     dict(src='DCLTN.L_DCLTN_ST_DCLTN_STA_DESC (item name shortened, > 30 bytes; non-database, DCLTN_STATUS - POST-QUERY)')),
    (R_DCLTN, 'DCLTN_IMPR_NBR', 'IMPR_NBR', 'NATIVE_TEXT_FIELD', 'المســـتورد', 'NUMBER', True, 2,
     dict(src='DCLTN.DCLTN_IMPR_NBR (column IMPR_NBR, query only)')),
    (R_DCLTN, 'L_IMP_ARBC_IMPR_NAME', None, 'NATIVE_TEXT_FIELD', 'الشركة الوسيطة', None, False, 6,
     dict(src='DCLTN.L_IMP_ARBC_IMPR_NAME (non-database, IMPORTERS of AGENT_NBR - CGFK$QRY_DCLTN_DCLTN_AGNT_IMPR)')),
]

CNTNR_ITEMS = [
    (R_CNTNR, 'CNTNR_MRK', None, 'NATIVE_TEXT_FIELD', 'رقم الحاوية', None, True, 3,
     dict(persistent=True, src='SEA_DLVY_ITEMS.CNTNR_MRK / E_VSLL_BL_ITEMS.L_VCNTS_CNTNR_MRK of the current record')),
    (R_CNTNR, 'CNTNR_SEQ', None, 'NATIVE_TEXT_FIELD', 'م.حاوية', None, False, 1,
     dict(persistent=True, src='SEA_DLVY_ITEMS.CNTNR_SEQ / E_VSLL_BL_ITEMS.CNTNR_SEQ of the current record')),
    (R_CNTNR, 'L_CNTT_CNTNR_TYPE', None, 'NATIVE_TEXT_FIELD', 'نوع الحاوية', None, False, 3,
     dict(persistent=True, src='L_CNTT_CNTNR_TYPE (CNTNR_TYPES) of the current record')),
]

NEW_ITEMS = [
    (R_NEW, 'INSPCT_ACTN_SEQ', None, 'NATIVE_TEXT_FIELD', 'مسلسل', None, True, 1,
     dict(persistent=True, src='VC_INSPCTS.INSPCT_ACTN_SEQ (Required, next sequence - PRE-INSERT)')),
    (R_NEW, 'INSPCT_ACTN_CD', None, 'NATIVE_SELECT_LIST', 'العملية', None, False, 3,
     dict(lov='LOV_INSPECTION_ACTIONS', lov_null='NO', persistent=True, read_only=ALWAYS,
          src='VC_INSPCTS.INSPCT_ACTN_CD (list item; mode 5 = 2, mode 6 = 4 - WHEN-CREATE-RECORD; not entrable)')),
    (R_NEW, 'INSPCT_RESULT_CD', None, 'NATIVE_SELECT_LIST', 'النتيجة', None, False, 3,
     dict(lov='LOV_MANUAL_INSPECTION_RESULTS', lov_null='NO', persistent=True, read_only=NO_RESULT,
          src='VC_INSPCTS.INSPCT_RESULT_CD (list item; Initial 2; RSTRCT_LIST_VALUES; WHEN-VALIDATE-ITEM 1 / 3 / 4 / 5)')),
    (R_NEW, 'INSPCT_STA_CD', None, 'NATIVE_SELECT_LIST', 'الحالة', None, False, 2,
     dict(default='1', lov='LOV_INSPECTION_STATUS', lov_null='NO', persistent=True, read_only=ALWAYS,
          src='VC_INSPCTS.INSPCT_STA_CD (list item; 1 - WHEN-CREATE-RECORD)')),
    (R_NEW, 'INSPCT_USER_ID', None, 'NATIVE_TEXT_FIELD', 'الموظف', None, False, 2,
     dict(persistent=True, src='VC_INSPCTS.USER_ID (Required; := P_USER_ID - WHEN-CREATE-RECORD; saved from SSO_APP_USER)')),
    (R_NEW, 'INSPCT_RMRKS', None, 'NATIVE_TEXTAREA', 'ملاحظات', None, True, 12,
     dict(maxlen=2000, persistent=True, src='VC_INSPCTS.INSPCT_RMRKS')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_DCLTN, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'DECLARATIONS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_DCLTN, 'P_OPRTN_MODE', None, None, 'Y', None, ':PARAMETER.P_OPRTN_MODE (SC_PORT_SETTING of the module; process MODULE NAME)'),
    (R_DCLTN, 'P_WORK_MODE', None, None, 'Y', None, ':PARAMETER.P_WORK_MODE (SC_PORT_SETTING; not read by the form)'),
    (R_DCLTN, 'P_DCLTN_MODE', None, None, 'Y', None, ':PARAMETER.P_DCLTN_MODE (SC_PORT_SETTING; 1 = import, 2 = export)'),
    (R_DCLTN, 'P_DCLTN_ISN', None, None, 'Y', None, ':PARAMETER.P_DCLTN_ISN of the caller (Per Request)'),
    (R_DCLTN, 'CNTNR_PK', None, None, 'Y', None, 'the chosen container (ROWID of VSSL_CNTNRS; link column of the item grids)'),
    (R_DCLTN, 'INSPECTION_ALLOWED', None, None, 'Y', 'N', 'a new VC_INSPCTS record is allowed (WHEN-CREATE-RECORD)'),
    (R_DCLTN, 'RESULT_ENTERABLE', None, None, 'Y', 'N', 'INSPCT_RESULT_CD entrable (WHEN-CREATE-RECORD)'),
    (R_DCLTN, 'PAGE_MESSAGE', None, None, 'Y', None, 'STR.DISPALERT texts of the page load (shown in PAGE_MESSAGE)'),
    (R_DCLTN, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of the save'),
    (R_DCLTN, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_DCLTN, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_DCLTN, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT'),
]

PERSISTENT_HIDDEN = {'P_OPRTN_MODE', 'P_WORK_MODE', 'P_DCLTN_MODE', 'CNTNR_PK', 'INSPECTION_ALLOWED',
                     'RESULT_ENTERABLE', 'PAGE_MESSAGE'}

DECLARATION = ' WHERE d.ROWID = CHARTOROWID(:P0_PAGE_PK)'
URL_ROWID = "TRANSLATE(ROWIDTOCHAR(vc.ROWID), '+/', '-_')"   # URL-safe: a '+' in f?p arrives as a space

def last_result(alias):
    """SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS POST-QUERY: the result of the last action (CNTNR_RESULT_COLOR -> text, spec D7)"""
    return '\n'.join([
        "       CASE (SELECT ci.inspct_result_cd FROM vssl_cntnr_inspcts ci",
        "              WHERE ci.port_cd = %s.port_cd AND ci.mfst_type = %s.mfst_type AND ci.mfst_nbr = %s.mfst_nbr" % (alias, alias, alias),
        "                AND ci.mfst_dt = %s.mfst_dt AND ci.cntnr_seq = %s.cntnr_seq" % (alias, alias),
        "                AND ci.inspct_actn_seq = (SELECT MAX(c2.inspct_actn_seq) FROM vssl_cntnr_inspcts c2",
        "                                           WHERE c2.port_cd = ci.port_cd AND c2.mfst_type = ci.mfst_type",
        "                                             AND c2.mfst_nbr = ci.mfst_nbr AND c2.mfst_dt = ci.mfst_dt",
        "                                             AND c2.cntnr_seq = ci.cntnr_seq))",
        "            WHEN 0 THEN 'دخلت الحاوية للفحص' WHEN 1 THEN 'سليمة-يمكن فسحها' WHEN 2 THEN 'اشتباه-فحص يدوي'",
        "            WHEN 3 THEN 'سليمة-سحب عينات' WHEN 4 THEN 'لم يتم الفحص-تعاد للأشعة' WHEN 5 THEN 'حجز الحاوية ومنع فسحها'",
        "            WHEN 6 THEN 'مطابقة' WHEN 7 THEN 'أشعة و فحص من الباب' WHEN 8 THEN 'أشعة و فحص يدوي'",
        "            WHEN 9 THEN 'تحال للفحص بالأشعة' WHEN 10 THEN 'استثناء من الفحص بالأشعة'",
        "            WHEN 11 THEN 'ألغاء فحص-أسباب فنية' WHEN 12 THEN 'غير جاهزة للفحص'",
        "            WHEN 13 THEN 'لا يمكن فحصها بالوسائل الحية' END AS last_inspct_result,"])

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
    '-- block SEA_DLVY_ITEMS: items of every delivery order of the declaration (relation CGFK$SDI_SDO_FK, spec D3);',
    '-- POST-QUERY CGFK$QRY_SEA_DLVY_ITEMS_SDI_VB + the last inspection result. Block ORDER BY PRCSD_ITEM_SEQ.',
    'SELECT ROWIDTOCHAR(sdi.ROWID) AS row_id, %s AS cntnr_pk,' % URL_ROWID,
    "       CASE WHEN vc.ROWID IS NOT NULL THEN 'فحص' END AS choose_cntnr, sdi.prcsd_item_seq, sdi.do_nbr AS do_nbr2,",
    '       sdi.bl_seq, vb.bl_nbr AS l_vb_bl_nbr, vbi.item_gds_desc, vbi.cntnr_seq, vc.cntnr_mrk,',
    '       ct.cntnr_type AS l_cntt_cntnr_type,',
    last_result('vc'),
    '       sdi.dlvrd_qty',
    '  FROM declarations d, sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_bls vb, vssl_cntnrs vc,',
    '       cntnr_types ct',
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
    ' ORDER BY sdi.prcsd_item_seq'])

EVB_SQL = '\n'.join([
    '-- block E_VSSL_BLS: export BLs of the declaration (relation CGFK$VB_DCLTN_FK); POST-QUERY CGFK$QRY_E_VSSL_BLS_VB_FP_FK.',
    'SELECT ROWIDTOCHAR(vb.ROWID) AS row_id, vb.bl_seq, vb.mfst_nbr, FORMS_APX.HIJRI_TEXT(vb.mfst_dt) AS mfst_dt,',
    '       fp.port_arbc_name AS l_fp_port_arbc_name, ctry.crty_arbc_name AS l_ctry_crty_arbc_name',
    '  FROM declarations d, vssl_bls vb, foriegn_ports fp, countries ctry',
    DECLARATION,
    '   AND vb.port_cd = d.port_cd AND vb.dcltn_isn = d.dcltn_isn',
    '   AND fp.port_cd (+) = vb.frgn_port_cd AND fp.ctry_cd (+) = vb.ctry_cd AND fp.port_type_cd (+) = vb.frgn_port_type_cd',
    '   AND ctry.ctry_cd (+) = fp.ctry_cd'])

EVBI_SQL = '\n'.join([
    '-- block E_VSLL_BL_ITEMS: items of every export BL of the declaration (relation CGFK$VBI_VB_FK, spec D3); POST-QUERY',
    '-- CGFK$QRY_E_VSLL_BL_ITEMS_VBI_V + the last inspection result.',
    'SELECT ROWIDTOCHAR(vbi.ROWID) AS row_id, %s AS cntnr_pk,' % URL_ROWID,
    "       CASE WHEN vc.ROWID IS NOT NULL THEN 'فحص' END AS choose_cntnr, vbi.bl_seq, vbi.item_seq, vbi.item_gds_desc,",
    '       vbi.cntnr_seq, vc.cntnr_mrk AS l_vcnts_cntnr_mrk, ct.cntnr_type AS l_cntt_cntnr_type,',
    last_result('vc').rstrip(','),
    '  FROM declarations d, vssl_bls vb, vssl_bl_items vbi, vssl_cntnrs vc, cntnr_types ct',
    DECLARATION,
    '   AND vb.port_cd = d.port_cd AND vb.dcltn_isn = d.dcltn_isn',
    '   AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr',
    '   AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq',
    '   AND vc.port_cd (+) = vbi.port_cd AND vc.mfst_type (+) = vbi.mfst_type AND vc.mfst_nbr (+) = vbi.mfst_nbr',
    '   AND vc.mfst_dt (+) = vbi.mfst_dt AND vc.cntnr_seq (+) = vbi.cntnr_seq',
    '   AND ct.cntnr_type_cd (+) = vc.cntnr_type_cd'])

VCI_SQL = '\n'.join([
    '-- block VC_INSPCTS: inspection history of the chosen container (PRE-QUERY = the current item record);',
    '-- block ORDER BY INSPCT_ACTN_SEQ DESC (report sorting); POST-QUERY SET_COLOR -> the result text (spec D7).',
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
    "       vci.inspct_rmrks, CASE vci.inspct_sta_cd WHEN 1 THEN 'ساري' WHEN 2 THEN 'ملغي' END AS inspct_sta, vci.user_id",
    '  FROM vssl_cntnrs vc, vssl_cntnr_inspcts vci',
    ' WHERE vc.ROWID = CHARTOROWID(:P7502_CNTNR_PK)',
    '   AND vci.port_cd = vc.port_cd AND vci.mfst_type = vc.mfst_type AND vci.mfst_nbr = vc.mfst_nbr',
    '   AND vci.mfst_dt = vc.mfst_dt AND vci.cntnr_seq = vc.cntnr_seq',
    ' ORDER BY vci.inspct_actn_seq DESC'])

CHOOSE_URL = 'f?p=&APP_ID.:7502:&SESSION.::&DEBUG.::P7502_CNTNR_PK:&CNTNR_PK.'

T, PK, H, L = 'text', 'pk', 'hidden', 'link'
GRIDS = [
    dict(key='7502:plug:SDO', block='SDO', title='أذونات التسليم', seq=10, parent=R_TAB1, uid='750200000210', sql=SDO_SQL,
         items='', empty='لا توجد أذونات تسليم على البيان',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('SDO_SHPG_AGNT_NBR', 'الوكيل', 'NUMBER', T),
               ('L_SHAG_AGNT_ARBC_NAME', 'اسم وكيل الشحن', 'VARCHAR2', T), ('DO_NBR', 'اذن التسليم', 'NUMBER', T),
               ('DO_ISS_DT', 'تاريخ الأذن', 'VARCHAR2', T), ('MFST_NBR', 'المانفيست', 'NUMBER', T),
               ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', T), ('L_VM_UNLD_DT', 'تاريخ التفريغ', 'VARCHAR2', T)],
         src='SPSS7502.SDO (SEA_DLVY_ORDERS of the declaration, query only, tab page 1)'),
    dict(key='7502:plug:SEA_DLVY_ITEMS', block='SEA_DLVY_ITEMS', title='أصناف أذونات التسليم', seq=20, parent=R_TAB1,
         uid='750200000310', sql=SDI_SQL, items='', empty='لا توجد أصناف', link=CHOOSE_URL,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('CNTNR_PK', None, 'VARCHAR2', H), ('CHOOSE_CNTNR', 'الفحص', 'VARCHAR2', L),
               ('PRCSD_ITEM_SEQ', 'مسلسل الصنف', 'NUMBER', T), ('DO_NBR2', 'اذن التسليم', 'NUMBER', T),
               ('BL_SEQ', 'م.بوليصة', 'NUMBER', T), ('L_VB_BL_NBR', 'رقم البوليصة', 'VARCHAR2', T),
               ('ITEM_GDS_DESC', 'وصف البضاعة', 'VARCHAR2', T), ('CNTNR_SEQ', 'م.حاوية', 'NUMBER', T),
               ('CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2', T), ('L_CNTT_CNTNR_TYPE', 'نوع الحاوية', 'VARCHAR2', T),
               ('LAST_INSPCT_RESULT', 'آخر نتيجة', 'VARCHAR2', T), ('DLVRD_QTY', 'الكمية المسلمة', 'NUMBER', T)],
         src='SPSS7502.SEA_DLVY_ITEMS (delivery items of the declaration, query only, tab page 1; link column = the '
             'current record whose container VC_INSPCTS shows)'),
    dict(key='7502:plug:E_VSSL_BLS', block='E_VSSL_BLS', title='بوالص الصادر', seq=10, parent=R_TAB2, uid='750200000410',
         sql=EVB_SQL, items='', empty='لا توجد بوالص على البيان',
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('BL_SEQ', 'م.بوليصة', 'NUMBER', T), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', T),
               ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', T), ('L_FP_PORT_ARBC_NAME', 'جمرك التفريغ', 'VARCHAR2', T),
               ('L_CTRY_CRTY_ARBC_NAME', 'بلد التفريغ', 'VARCHAR2', T)],
         src='SPSS7502.E_VSSL_BLS (VSSL_BLS of the export declaration, query only, tab page 2)'),
    dict(key='7502:plug:E_VSLL_BL_ITEMS', block='E_VSLL_BL_ITEMS', title='أصناف بوالص الصادر', seq=20, parent=R_TAB2,
         uid='750200000510', sql=EVBI_SQL, items='', empty='لا توجد أصناف', link=CHOOSE_URL,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('CNTNR_PK', None, 'VARCHAR2', H), ('CHOOSE_CNTNR', 'الفحص', 'VARCHAR2', L),
               ('BL_SEQ', 'م.بوليصة', 'NUMBER', T), ('ITEM_SEQ', 'م.صنف', 'NUMBER', T),
               ('ITEM_GDS_DESC', 'وصف الصنف', 'VARCHAR2', T), ('CNTNR_SEQ', 'م.حاوية', 'NUMBER', T),
               ('L_VCNTS_CNTNR_MRK', 'رقم الحاوية', 'VARCHAR2', T), ('L_CNTT_CNTNR_TYPE', 'نوع حاوية', 'VARCHAR2', T),
               ('LAST_INSPCT_RESULT', 'أخر نتيجة', 'VARCHAR2', T)],
         src='SPSS7502.E_VSLL_BL_ITEMS (VSSL_BL_ITEMS of the export BLs, query only, tab page 2; link column = the '
             'current record whose container VC_INSPCTS shows)'),
    dict(key='7502:plug:VC_INSPCTS', block='VC_INSPCTS', title='عمليات الفحص على الحاوية', seq=40, parent=None,
         uid='750200000610', sql=VCI_SQL, items='P7502_CNTNR_PK', empty='لا توجد عمليات فحص على الحاوية', display=CNTNR,
         cols=[('ROW_ID', None, 'VARCHAR2', PK), ('INSPCT_ACTN_SEQ', 'مسلسل', 'NUMBER', T),
               ('INSPCT_ACTN_DATE', 'التاريخ', 'VARCHAR2', T), ('INSPCT_ACTN_TIME', 'الوقت', 'VARCHAR2', T),
               ('INSPCT_ACTN', 'العملية', 'VARCHAR2', T), ('INSPCT_RESULT', 'النتيجة', 'VARCHAR2', T),
               ('INSPCT_RMRKS', 'ملاحظات', 'VARCHAR2', T), ('INSPCT_STA', 'الحالة', 'VARCHAR2', T),
               ('USER_ID', 'الموظف', 'VARCHAR2', T)],
         src='SPSS7502.VC_INSPCTS (VSSL_CNTNR_INSPCTS of the chosen container: the saved records, query only; the new '
             'record is the region VC_INSPCTS_NEW)'),
]

FORM_INIT = "'INIT'"
SEARCH_REQ = ":REQUEST = 'EXECUTE_QUERY'"
SAVE_REQ = ":REQUEST = 'SAVE_INSPECTION'"
MODES = 'P_OPRTN_MODE => :P7502_P_OPRTN_MODE, P_DCLTN_MODE => :P7502_P_DCLTN_MODE'

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 5, 'PAGE MESSAGE', ':P7502_PAGE_MESSAGE := NULL;', None,
     'messages of this page load only', None, None),
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS7502.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of DECLARATIONS)', None, None),
    ('BEFORE_HEADER', 15, 'PARAMETERS',
     ":P7502_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P7502_MODULE_ID, FORM_NAME => 'SPSS7502');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 18, 'PARAMETERS ENTRY',
     'SPSS7502.PARAMETERS_ENTRY(P_DCLTN_ISN => :P7502_P_DCLTN_ISN, P_CURR_PORT_CD => :P_CURR_PORT_CD, '
     'P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7502_CNTNR_PK);',
     ':P7502_P_DCLTN_ISN IS NOT NULL',
     'FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_DCLTN_ISN of the caller -> EXECUTE_QUERY)', None, None),
    ('BEFORE_HEADER', 20, 'CNTNR_PK CHECK',
     'SPSS7502.CNTNR_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK, P_DCLTN_MODE => :P7502_P_DCLTN_MODE, P_CNTNR_PK => :P7502_CNTNR_PK);',
     None, 'the chosen container belongs to the declaration shown', None, None),
    ('BEFORE_HEADER', 40, 'P0_PAGE_PK', ':P7502_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 45, 'Initialize form DCLTN', FORM_INIT, None, 'block DCLTN fetch (query only)', None, R_DCLTN),
    ('BEFORE_HEADER', 47, 'DCLTN_TYPE_CD DEFAULT', ':P7502_DCLTN_TYPE_CD := 3;', ':P0_PAGE_PK IS NULL AND ' + EXPORT_,
     'FORM.WHEN-NEW-FORM-INSTANCE (export mode: DCLTN_TYPE_CD := 3)', None, None),
    ('BEFORE_HEADER', 50, 'DCLTN POST-QUERY',
     'SPSS7502.DCLTN_POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_L_SDP_PORT_NAME => :P7502_L_SDP_PORT_NAME, '
     'P_DCLTN_STA_CD => :P7502_DCLTN_STA_CD, P_L_DCLTNT_TYPE_NAME => :P7502_L_DCLTNT_TYPE_NAME, '
     'P_L_DCLTN_STA_DESC => :P7502_L_DCLTN_STA_DESC, '
     'P_L_IMP_ARBC_IMPR_NAME => :P7502_L_IMP_ARBC_IMPR_NAME, P_MESSAGE => :P7502_PAGE_MESSAGE);',
     RECORD, 'DCLTN.POST-QUERY (port name, original status, type / status names, agent name)', None, None),
    ('BEFORE_HEADER', 60, 'CONTAINER POST-QUERY',
     'SPSS7502.CONTAINER_POST_QUERY(P_CNTNR_PK => :P7502_CNTNR_PK, P_CNTNR_MRK => :P7502_CNTNR_MRK, '
     'P_CNTNR_SEQ => :P7502_CNTNR_SEQ, P_L_CNTT_CNTNR_TYPE => :P7502_L_CNTT_CNTNR_TYPE);',
     CNTNR, 'SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS WHEN-NEW-RECORD-INSTANCE (the container of VC_INSPCTS)', None, None),
    ('BEFORE_HEADER', 70, 'VC_INSPCTS WHEN-CREATE-RECORD',
     'SPSS7502.VC_INSPCTS_WHEN_CREATE_RECORD(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7502_CNTNR_PK, %s, '
     'SSO_APP_USER => :SSO_APP_USER, P_INSPCT_ACTN_SEQ => :P7502_INSPCT_ACTN_SEQ, '
     'P_INSPCT_ACTN_CD => :P7502_INSPCT_ACTN_CD, P_INSPCT_RESULT_CD => :P7502_INSPCT_RESULT_CD, '
     'P_INSPCT_STA_CD => :P7502_INSPCT_STA_CD, P_INSPCT_USER_ID => :P7502_INSPCT_USER_ID, '
     'P_INSPECTION_ALLOWED => :P7502_INSPECTION_ALLOWED, P_RESULT_ENTERABLE => :P7502_RESULT_ENTERABLE, '
     'P_MESSAGE => :P7502_PAGE_MESSAGE);' % MODES,
     CNTNR, 'VC_INSPCTS.WHEN-CREATE-RECORD (the new record of the mode + the stage checks - spec D6)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P7502_MODULE_ID, P_HERO_TITLE => :P7502_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 10, 'DCLTN EXECUTE-QUERY',
     'SPSS7502.DCLTN_EXECUTE_QUERY(P_PORT_CD4 => :P7502_PORT_CD4, P_DCLTN_ISN2 => :P7502_DCLTN_ISN2, '
     'P_DCLTN_TYPE_CD => :P7502_DCLTN_TYPE_CD, P_DCLTN_NBR => :P7502_DCLTN_NBR, P_DCLTN_DT => :P7502_DCLTN_DT, '
     'P_DCLTN_MODE => :P7502_P_DCLTN_MODE, P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7502_CNTNR_PK);',
     SEARCH_REQ, 'DCLTN_ISN2 / DCLTN_NBR WHEN-VALIDATE-ITEM + EXECUTE_QUERY of DCLTN (the declaration of the key)',
     None, None),
    ('AFTER_SUBMIT', 20, 'VC_INSPCTS PRE-INSERT',
     'SPSS7502.VC_INSPCTS_PRE_INSERT(P_PAGE_PK => :P0_PAGE_PK, P_CNTNR_PK => :P7502_CNTNR_PK, %s, '
     'P_INSPCT_RESULT_CD => :P7502_INSPCT_RESULT_CD, P_INSPCT_RMRKS => :P7502_INSPCT_RMRKS, '
     'P_INSPCT_ACTN_SEQ => :P7502_INSPCT_ACTN_SEQ, %s);' % (MODES, USERS),
     SAVE_REQ + ' AND ' + CNTNR + ' AND ' + ALLOWED,
     'VC_INSPCTS.PRE-INSERT (stage checks again, ACTIVITY, next sequence, X-ray setEWSResult)', None, None),
    ('AFTER_SUBMIT', 30, 'VC_INSPCTS INSERT',
     'SPSS7502.VC_INSPCTS_INSERT(P_CNTNR_PK => :P7502_CNTNR_PK, P_INSPCT_ACTN_SEQ => :P7502_INSPCT_ACTN_SEQ, '
     'P_INSPCT_ACTN_CD => :P7502_INSPCT_ACTN_CD, P_INSPCT_RESULT_CD => :P7502_INSPCT_RESULT_CD, '
     'P_INSPCT_RMRKS => :P7502_INSPCT_RMRKS, P_INSPCT_STA_CD => :P7502_INSPCT_STA_CD, SSO_APP_USER => :SSO_APP_USER, '
     'P_MESSAGE => :P7502_FUNCTION_MESSAGE);',
     SAVE_REQ + ' AND ' + CNTNR + ' AND ' + ALLOWED,
     'block VC_INSPCTS insert (COMMIT of the new record)', '&P7502_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 40, 'INSPECTION CLEAR', ':P7502_INSPCT_RMRKS := NULL;',
     SAVE_REQ, 'the new record is saved: the next WHEN-CREATE-RECORD starts empty', None, None),
]

VALIDATIONS = [   # name, item, code, condition, source
    ('PORT_CD4 VALIDATION', 'PORT_CD4', 'RETURN SPSS7502.PORT_CD4_VALIDATION(P_PORT_CD4 => :P7502_PORT_CD4);', SEARCH_REQ,
     'DCLTN.PORT_CD4.WHEN-VALIDATE-ITEM (SD_PORTS, 18-200)'),
    ('DCLTN_TYPE_CD VALIDATION', 'DCLTN_TYPE_CD',
     'RETURN SPSS7502.DCLTN_TYPE_CD_VALIDATION(P_DCLTN_MODE => :P7502_P_DCLTN_MODE, P_DCLTN_TYPE_CD => :P7502_DCLTN_TYPE_CD);',
     SEARCH_REQ, 'DCLTN.DCLTN_TYPE_CD.WHEN-VALIDATE-ITEM (export mode: 3 / 4)'),
    ('DCLTN_DT VALIDATION', 'DCLTN_DT', 'RETURN SPSS7502.DCLTN_DT_VALIDATION(P_DCLTN_DT => :P7502_DCLTN_DT);', SEARCH_REQ,
     'DCLTN.DCLTN_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('INSPCT_RESULT_CD VALIDATION', 'INSPCT_RESULT_CD',
     'RETURN SPSS7502.INSPCT_RESULT_CD_VALIDATION(P_INSPCT_RESULT_CD => :P7502_INSPCT_RESULT_CD);', SAVE_REQ,
     'VC_INSPCTS.INSPCT_RESULT_CD.WHEN-VALIDATE-ITEM (results 1 / 3 / 4 / 5)'),
]

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = ['DSP_CNTNR_XRAY_IMG']

SAVE_CONFIRM = 'يجب التأكد من جميع البيانات التي أدخلتها حيث لن يمكنك التراجع..هل تريد الاستمرار؟'   # VC_INSPCTS.PRE-INSERT

SAVE_JS = ("apex.message.confirm('%s', function (ok) { if (ok) { apex.page.submit({request: 'SAVE_INSPECTION', "
           "showWait: true}); } });" % SAVE_CONFIRM)

ENTER_JS = "apex.page.submit({request: 'EXECUTE_QUERY', showWait: true});"

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('DCLTN KEY-ENTER', 'keyup', ('ITEM', 'P7502_DCLTN_ISN2,P7502_DCLTN_NBR,P7502_DCLTN_DT'),
     ('JAVASCRIPT_EXPRESSION', 'this.browserEvent.which === 13'), False, [dict(action='JS', code=ENTER_JS)],
     'DCLTN.DCLTN_ISN2 / DCLTN_NBR / DCLTN_DT WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY after the key is entered)'),
    ('PORT_CD4 WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7502_PORT_CD4'), ('NOT_NULL', None), False,
     [chk('SPSS7502.PORT_CD4_VALIDATION(P_PORT_CD4 => :P7502_PORT_CD4)', I('PORT_CD4'))],
     'DCLTN.PORT_CD4.WHEN-VALIDATE-ITEM (18-200; the name is the Additional Output of the Popup LOV)'),
    ('DCLTN_TYPE_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7502_DCLTN_TYPE_CD'), ('NOT_NULL', None), False,
     [chk('SPSS7502.DCLTN_TYPE_CD_VALIDATION(P_DCLTN_MODE => :P7502_P_DCLTN_MODE, P_DCLTN_TYPE_CD => :P7502_DCLTN_TYPE_CD)',
          I('P_DCLTN_MODE', 'DCLTN_TYPE_CD'))],
     'DCLTN.DCLTN_TYPE_CD.WHEN-VALIDATE-ITEM (export mode: 3 / 4)'),
    ('INSPCT_RESULT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P7502_INSPCT_RESULT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS7502.INSPCT_RESULT_CD_VALIDATION(P_INSPCT_RESULT_CD => :P7502_INSPCT_RESULT_CD)', I('INSPCT_RESULT_CD'))],
     'VC_INSPCTS.INSPCT_RESULT_CD.WHEN-VALIDATE-ITEM (results 1 / 3 / 4 / 5; SET_COLOR - spec D7)'),
    ('SAVE_INSPECTION WHEN-BUTTON-PRESSED', 'click', ('BUTTON', '7502:btn:SAVE_INSPECTION'), None, False,
     [dict(action='JS', code=SAVE_JS)],
     'TOOLBAR.SAVE of VC_INSPCTS: the confirm of PRE-INSERT (asked twice by Forms - spec D4)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos("SPSS7502.CHECK_FUNCTION(FUNCTION_CODE => '%s', P_CNTNR_PK => :P7502_CNTNR_PK);" % code, I('CNTNR_PK'))],
     'TMPLT EXECUTE_FUNCTION (%s): PU EXEC_FUNS (the called form is not converted - spec D8)' % code)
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
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS7502/f345_spss7502.sql
-- Generated by: Claude Code (scripts/gen_apex_spss7502.py, step 04) from
--               analysis/SPSS7502/SPSS7502_apex_page_spec.md, %s, form SPSS7502 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: query-only native Form region DCLTN on
--               DECLARATIONS (key ROWID, its key items are the search) + Tabs Container CG_M_TAB_1 (Forms tab canvas)
--               with read-only grids, read-only grid VC_INSPCTS, Static region of the new inspection; one-line calls
--               into package SPSS7502 (version 001) and FORMS_APX; LOV_APX unchanged.
-- Contents    : component export INTO application 203530: static LOVs %s, page 7502 (main; no search page).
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
        ('p_page_comment', src('SPSS7502.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1 + tab canvas CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS7502.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-search" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">الفحص</div><div class="cg-hero-t">&P7502_HERO_TITLE.</div>'
            '<div class="cg-hero-d">تسجيل نتيجة المعاينة اليدوية لحاويات بيان جمركي</div></div></div></div>')
    nid('7502:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('7502:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('DCLTN_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS7502.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_MSG, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_MSG)), ('p_plug_name', q('رسالة')), ('p_region_name', q('PAGE_MESSAGE')),
        ('p_region_css_classes', q('cg-card')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '6'), ('p_plug_source', q('<div class="cg-hero-d">&P7502_PAGE_MESSAGE.</div>')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P7502_PAGE_MESSAGE')),
        ('p_plug_comment', src('SPSS7502 STR.DISPALERT of the page load (text escaped by the package) / spec 3'))]))
    A(form_region(R_DCLTN, 'البيـــــــــــــان الجمركي', 'DCLTN', 10, 'DECLARATIONS', '',
                  'SPSS7502.DCLTN (master, single record, base table DECLARATIONS, query only; key mode ROWID; the key '
                  'items are the search) / spec 3'))
    A(button(PG, '7502:btn:EXECUTE_QUERY', R_DCLTN, 40, 'EXECUTE_QUERY', 'بحث', 'fa-search', 'cg-b-search', 'SUBMIT',
             'SPSS7502 DCLTN EXECUTE_QUERY (DCLTN_ISN2 / DCLTN_NBR WHEN-VALIDATE-ITEM) / spec 3',
             condition=':P0_PAGE_PK IS NULL'))
    A(tabs_region(PG, R_TABS, 'التفاصيل', 'CG_M_TAB_1', 20, None,
                  'SPSS7502 tab canvas CG$M_TAB_1 (2 tab pages, one shown by P_DCLTN_MODE - PRE-FORM) -> Tabs Container '
                  '(Static ID without $) / spec 2', RECORD))
    A(static_region(R_TAB1, 'الوارد', 'CG_M_TAB_1_PAGE_1', 10, R_TABS,
                    'SPSS7502 tab page CG$M_TAB_1_PAGE_1 (blocks SDO + SEA_DLVY_ITEMS; import mode) / spec 3', condition=IMPORT_))
    A(static_region(R_TAB2, 'الصادر', 'CG_M_TAB_1_PAGE_2', 20, R_TABS,
                    'SPSS7502 tab page CG$M_TAB_1_PAGE_2 (blocks E_VSSL_BLS + E_VSLL_BL_ITEMS; export mode) / spec 3',
                    condition=EXPORT_))
    A(static_region(R_CNTNR, 'الحاوية المختارة', 'CONTAINER', 30, None,
                    'SPSS7502 current record of SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS (the container of VC_INSPCTS) / spec 3',
                    condition=CNTNR))
    UNCERTAIN.add('Tabs Container CG_M_TAB_1 (REGION_TABS) with static tab children in the slot SUB_REGIONS and '
                  'read-only grids inside the tabs')
    for g in GRIDS:
        P_.extend(list_grid(PG, g, g['parent'], g.get('link')))
    A(static_region(R_NEW, 'عملية فحص جديدة', 'VC_INSPCTS_NEW', 60, None,
                    'SPSS7502.VC_INSPCTS new record (block VC_INSPCTS insert only; the operation of the mode) / spec 3',
                    condition=CNTNR + ' AND ' + ALLOWED))
    A(button(PG, '7502:btn:SAVE_INSPECTION', R_NEW, 90, 'SAVE_INSPECTION', 'حفظ عملية الفحص', 'fa-save', 'cg-b-save',
             'DEFINED_BY_DA', 'SPSS7502 TOOLBAR.SAVE of block VC_INSPCTS (COMMIT_FORM of the new record) / spec 3'))
    nid('7502:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('7502:branch:STAY')), ('p_branch_name', q('SPSS7502 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:7502:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the declaration after EXECUTE_QUERY / COMMIT (P0_PAGE_PK kept) / spec 3'))]))
    seq = items(P_, DCLTN_ITEMS, 0, True)
    seq = items(P_, CNTNR_ITEMS, seq, False)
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
        key = '7502:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS7502 ' + s + ' / spec 4', ptype='NATIVE_FORM_INIT', region=region))
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS7502 ' + s + ' / spec 4', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_07502', '\n'.join(P_))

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
