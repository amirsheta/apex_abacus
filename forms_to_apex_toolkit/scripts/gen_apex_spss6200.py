# -*- coding: utf-8 -*-
"""
gen_apex_spss6200.py - step 04: APEX 21.2 component export of SPSS6200 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).

Form SPSS6200 (maintenance of open and left bills of lading that came by a transfer voyage): the transfer letter
SHPMTS_TRNFR_LETRS (source port + voyage, destination = the user's port, query only), its transfer manifests
SHPMTS_TRNFR_MFSTS (query only), their BLs SHPMTS_TRNFR_ITEMS -> VSSL_BLS of the BL domain BLS_DOMAIN (only
BL_INCLUDE_FLAG is entrable: the BLs to act on), the action SEA_BL_ACTNS entered once for every ticked BL and its report
SEA_BL_ACTN_RPTS, plus the side-menu functions CD5_BL_CNTNRS, CD10_BL_ITEMS, CD15_BL_ACTNS, CD20_BL_DLVRY,
CD30_BL_CHK_ALL, TRNFR_TO_LEFT and CONFIRM_TRNFR_TO_LEFT. Layout: page 6200 = hero + fetch-only Form region TRNF_LTRS
+ Region Display Selector (user rule 2026-12-02) with the read-only grid TRNFR_MFSTS, the editable grid TRNFR_ITEMS
(ticks kept in the collection SPSS6200_SELECTED_BLS), the Static regions SEA_BL_ACTNS / SEA_BL_ACTN_RPTS (new action,
saved by SPSS6200.SAVE_ACTION) and the read-only grid of the actions taken. Search page 620001 = LOV form
LOV_SEA_TRNFR_VYGS (page 0 SEARCH); L_STL_VYG_NBR also keeps the Popup LOV.
Cloned from scripts/gen_apex_spss6100.py (shared code in scripts/gen_common/, gen_common.load).

Design: analysis/SPSS6200/SPSS6200_apex_page_spec.md. The design data is in this file: change it here and re-run.

Writes
  apex/SPSS6200/f345_spss6200.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (no per-page import file)
  work/SPSS6200/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss6200.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common     # shared writers and checks of the SPSS generators (scripts/gen_common/)

DATE, STAMP = '2026-12-08', '20261208000000'
FORM = 'SPSS6200'
PG, PG_SEARCH = 6200, 620001
PI = 'P6200_'
SHARED_BASE = 86200                # SPSS forms: 8 + form number
TITLE = 'صيانة البوالص المفتحة والمتروكة الواردة بخطابات التحويل'

gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT, f345 ids, shared constants

LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS6200_TRANSFER_VOYAGES', lov_apx.call('LOV_SEA_TRANSFER_VOYAGES', P_SOURCE_PORT_ITEM='P6200_L_STL_SRCE_PORT_CD',
                                               P_DEST_PORT_ITEM='P_CURR_PORT_CD'),
     [('D', 'رقم الرحلة', 'NUMBER'), ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2'), ('TRNF_LETR_NBR', 'رقم خطاب التحويل', 'VARCHAR2'),
      ('TRNF_LETR_DT', 'تاريخ الخطاب', 'VARCHAR2'), ('VYG_ARVL_DT', 'تاريخ الوصول', 'VARCHAR2'),
      ('VYG_UNLD_DT', 'تاريخ انتهاء التفريغ', 'VARCHAR2'), ('PORT_NAME', 'جمرك الوصول', 'VARCHAR2')],
     'TRNF_LTRS.L_STL_VYG_NBR.KEY-LISTVAL / VYG_NBR_LOV -> PU CALL_VYG_LOV (LOV form LOV_SEA_TRNFR_VYGS: P_SRC_PORT, '
     'P_VYG_NBR, P_DEST_PORT = :PARAMETER.P_CURR_PORT_CD; :GLOBAL.VYG_NBR / VYG_DT; bound to P6200_L_STL_SRCE_PORT_CD)'),
    ('SPSS6200_ACTION_TYPES', lov_apx.call('LOV_SEA_ACTION_TYPES', P_BL_DOMAIN_ITEM='P6200_BLS_DOMAIN'),
     [('D', 'وصف الاجراء', 'VARCHAR2'), ('ACTN_CD', 'رمز', 'NUMBER')],
     'SEA_BL_ACTNS.ACTN_CD.KEY-LISTVAL / ACTN_CD2 -> PU CALL_ACTN_TYPES_LOV (LOV form LOV_SEA_ACTN_TYPES: P_STATUS 1, '
     'P_BL_DOMAIN; :GLOBAL.ACTN_CD / ACTN_DESC; bound to P6200_BLS_DOMAIN - SPSS6100_ACTION_TYPES is bound to P6100_)'),
    ('SPSS6200_REPORT_TYPES', lov_apx.call('LOV_SEA_REPORT_TYPES', P_BL_DOMAIN_ITEM='P6200_BLS_DOMAIN'),
     [('D', 'نوع التقرير / المحضر', 'VARCHAR2'), ('RPT_TYPE_CD', 'رمز', 'NUMBER')],
     'SEA_BL_ACTN_RPTS.RPT_TYPE_CD.KEY-LISTVAL / RPT_TYPE_CD2 -> PU CALL_RPT_TYPES_LOV (LOV form LOV_SEA_RPT_TYPES: '
     'P_STATUS 1, P_BL_DOMAIN; :GLOBAL.RPT_TYPE_CD / RPT_TYPE_DESC; bound to P6200_BLS_DOMAIN)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_YES_NO', 'LOV_RESPONSIBLE_COMMET', 'LOV_LEFT_MAINT_DOMAIN']

MESSAGES = [  # ON-ERROR texts of the constraints of the tables written here (as SPSS6100: same text, same names)
    ('SBA_SBAR_FK', 'لا يوجد محضر بهذا الرقم', 'SEA_BL_ACTNS.ON-ERROR (ORA-02291)'),
    ('SBA_SBACT_FK', 'لا يوجد اجراء بهذا الرمز', 'SEA_BL_ACTNS.ON-ERROR (ORA-02291)'),
    ('SBAR_SRT_FK', 'لا يوجد تقرير أو محضر بهذا الرمز', 'SEA_BL_ACTN_RPTS.ON-ERROR (ORA-02291)'),
]

# ----------------------------------------------------------------------------- page 6200
R_LTR, R_RDS = '6200:plug:TRNF_LTRS', '6200:plug:DETAILS'
R_MFSTS, R_BLS, R_ACT, R_RPT, R_HIST = ('6200:plug:TRNFR_MFSTS', '6200:plug:TRNFR_ITEMS', '6200:plug:SEA_BL_ACTNS',
                                        '6200:plug:SEA_BL_ACTN_RPTS', '6200:plug:SEA_BL_ACTNS_HISTORY')

HIJRI = '&P6200_HIJRI_DATE_FORMAT.'
ACTIONS = 'SPSS6200.ACTIONS_ALLOWED(P_BLS_DOMAIN => :P6200_BLS_DOMAIN)'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
LETTER_ITEMS = [
    (R_LTR, 'L_STL_SRCE_PORT_CD', 'SRCE_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك اصدار', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P6200_PORT_NAME', read_only=RECORD,
          src='TRNF_LTRS.L_STL_SRCE_PORT_CD (column SRCE_PORT_CD, Required; KEY-LISTVAL / L_STL_SRCE_PORT_CD2 PORTS_LOV '
              '= Popup LOV; WHEN-VALIDATE-ITEM 18-200)')),
    (R_LTR, 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 3,
     dict(src='TRNF_LTRS.PORT_NAME (non-database; CGFK TV_SDP_FK = Additional Output of L_STL_SRCE_PORT_CD)')),
    (R_LTR, 'BLS_DOMAIN', None, 'NATIVE_SELECT_LIST', 'عرض بوالص', None, False, 4,
     dict(lov='LOV_LEFT_MAINT_DOMAIN', lov_null='NO', default='9',  # :GLOBAL.BLS_DOMAIN 9, not the Forms InitializeValue 1 (user 2026-12-14)
          persistent=True,
          src='TRNF_LTRS.BLS_DOMAIN (non-database list item LEFT_MAINT_DOMAIN, :GLOBAL.BLS_DOMAIN 9 at start; '
              'WHEN-VALIDATE-ITEM + QUERY_BLS_TIMER: the BLs of the domain again; Per Session)')),
    (R_LTR, 'L_STL_VYG_NBR', 'VYG_NBR', 'NATIVE_POPUP_LOV', 'رحلــــة النقل', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=11, lov='SPSS6200_TRANSFER_VOYAGES', cascade='P6200_L_STL_SRCE_PORT_CD',
          outputs='VYG_DT:P6200_L_STL_VYG_DT', read_only=RECORD,
          src='TRNF_LTRS.L_STL_VYG_NBR (column VYG_NBR, Required; KEY-LISTVAL / VYG_NBR_LOV LOV form LOV_SEA_TRNFR_VYGS '
              '= Popup LOV, the number repeats by date: no manual entry; KEY-NEXT-ITEM 18-550 + EXECUTE_QUERY)')),
    (R_LTR, 'L_STL_VYG_DT', 'VYG_DT', 'NATIVE_DISPLAY_ONLY', 'بتاريخ', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='TRNF_LTRS.L_STL_VYG_DT (column VYG_DT, Hijri; :GLOBAL.VYG_DT = Additional Output)')),
    (R_LTR, 'L_STL_VYG_ARVL_DT', 'VYG_ARVL_DT', 'NATIVE_DISPLAY_ONLY', 'الوصــــــــــول', 'DATE', False, 3,
     dict(mask=HIJRI, src='TRNF_LTRS.L_STL_VYG_ARVL_DT (column VYG_ARVL_DT, Hijri, query only)')),
    (R_LTR, 'L_STL_VYG_UNLD_DT', 'VYG_UNLD_DT', 'NATIVE_DISPLAY_ONLY', 'انتهاء التفريغ', 'DATE', False, 3,
     dict(mask=HIJRI, src='TRNF_LTRS.L_STL_VYG_UNLD_DT (column VYG_UNLD_DT, Hijri, query only; the days rule of '
                          'GET_SELECTED_BLS)')),
]

ACTION_ITEMS = [
    (R_ACT, 'ACTN_CD', None, 'NATIVE_POPUP_LOV', 'الأجـــــــــراء', None, True, 2,
     dict(req_label=True, maxlen=3, lov='SPSS6200_ACTION_TYPES', manual=True, cascade='P6200_BLS_DOMAIN',
          outputs='D:P6200_ACTN_DESC',
          src='SEA_BL_ACTNS.ACTN_CD (Required; KEY-LISTVAL / ACTN_CD2 LOV form LOV_SEA_ACTN_TYPES = Popup LOV, a unique '
              'code: manual entry; WHEN-VALIDATE-ITEM 18-600)')),
    (R_ACT, 'ACTN_DESC', None, 'NATIVE_TEXT_FIELD', 'وصف الاجراء', None, False, 4,
     dict(src='SEA_BL_ACTNS.ACTN_DESC (non-database, :GLOBAL.ACTN_DESC = Additional Output of ACTN_CD)')),
    (R_ACT, 'ACTN_RSN', None, 'NATIVE_TEXT_FIELD', 'سبب الأجراء', None, False, 6,
     dict(maxlen=100, src='SEA_BL_ACTNS.ACTN_RSN')),
    (R_ACT, 'ACTN_NOTE', None, 'NATIVE_TEXTAREA', 'ملاحظــــــــات', None, True, 12,
     dict(maxlen=300, src='SEA_BL_ACTNS.ACTN_NOTE')),
]

REPORT_ITEMS = [
    (R_RPT, 'RPT_TYPE_CD', None, 'NATIVE_POPUP_LOV', 'نوع المحضر', None, True, 2,
     dict(maxlen=4, lov='SPSS6200_REPORT_TYPES', manual=True, cascade='P6200_BLS_DOMAIN', outputs='D:P6200_RPT_TYPE_DESC',
          src='SEA_BL_ACTN_RPTS.RPT_TYPE_CD (Required when the action needs a report - SEA_BL_ACTNS.PRE-INSERT 18-595; '
              'KEY-LISTVAL / RPT_TYPE_CD2 LOV form LOV_SEA_RPT_TYPES = Popup LOV; WHEN-VALIDATE-ITEM 18-11 / 18-605)')),
    (R_RPT, 'RPT_TYPE_DESC', None, 'NATIVE_TEXT_FIELD', 'وصف المحضر', None, False, 4,
     dict(src='SEA_BL_ACTN_RPTS.RPT_TYPE_DESC (non-database, :GLOBAL.RPT_TYPE_DESC = Additional Output of RPT_TYPE_CD)')),
    (R_RPT, 'RPT_DT', None, 'NATIVE_TEXT_FIELD', 'تـــــــــاريخه', None, False, 2,
     dict(mask=HIJRI, hijri=True, maxlen=10,
          src='SEA_BL_ACTN_RPTS.RPT_DT (Required, Hijri; WHEN-NEW-ITEM-INSTANCE / PRE-INSERT: today)')),
    (R_RPT, 'RESPONS_COMMTE_CD', None, 'NATIVE_SELECT_LIST', 'جهة الاصدار', None, False, 4,
     dict(lov='LOV_RESPONSIBLE_COMMET', lov_null='NO', default='1',
          src='SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD (list item RESPONSIBLE_COMMET, Required, InitializeValue 1; set by the '
              'action / report type)')),
    (R_RPT, 'REF_NBR', None, 'NATIVE_TEXT_FIELD', 'رقــــم البيان', None, True, 3,
     dict(maxlen=15, src='SEA_BL_ACTN_RPTS.REF_NBR (prompt set by ACTN_CD / RPT_TYPE_CD - one label here, spec D7; '
                         'Required for the actions 4, 5, 6, 12 - SPSS6200.VALIDATE_RPT)')),
    (R_RPT, 'REF_DT', None, 'NATIVE_TEXT_FIELD', 'تـــــــــــاريخه', None, False, 3,
     dict(mask=HIJRI, hijri=True, maxlen=10, src='SEA_BL_ACTN_RPTS.REF_DT (Hijri; Required with REF_NBR)')),
    (R_RPT, 'RPT_NOTE', None, 'NATIVE_TEXTAREA', 'ملاحظــــــــات', None, True, 12,
     dict(maxlen=1000, src='SEA_BL_ACTN_RPTS.RPT_NOTE')),
]

MANIFEST_ITEMS = LETTER_ITEMS

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_LTR, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'SHPMTS_TRNFR_LETRS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_LTR, 'BL_ROW_ID', None, None, 'N', None,
     'the current TRNFR_ITEMS record (ROWID of the VSSL_BLS row selected in the grid; functions CD5 / CD10 / CD15 / CD20)'),
    (R_LTR, 'FUNCTION_CODE', None, None, 'N', None, 'function being executed (FOS CHECK_FUNCTION; process EXECUTE-FUNCTION)'),
    (R_LTR, 'CONFIRM_TEXT', None, None, 'N', None, 'confirm text of the function (none in PU EXEC_FUNS)'),
    (R_LTR, 'CALL_URL', None, None, 'N', None, 'URL of the list dialog of a function (FOS SPSS6200.CALL_FUNCTION)'),
    (R_LTR, 'CALL_TARGET', None, None, 'N', None, 'how to open P6200_CALL_URL (SUBMIT / DIALOG / NONE)'),
    (R_LTR, 'FUNCTION_MESSAGE', None, None, 'N', None, 'success message of EXEC_FUNS / SAVE_ACTION (Forms 18-159)'),
    (R_LTR, 'ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions allow-list (PU ADJ_FUNS: SPSS6200.ADJ_FUNS)'),
    (R_LTR, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_LTR, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_LTR, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]

PERSISTENT_HIDDEN = set()

VOYAGE_JOIN = '\n'.join([
    '  FROM shpmts_trnfr_letrs stl, shpmts_trnfr_mfsts stm',
    ' WHERE stl.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '   AND stm.srce_port_cd = stl.srce_port_cd AND stm.vyg_nbr = stl.vyg_nbr AND stm.vyg_dt = stl.vyg_dt'])

# read-only grid TRNFR_MFSTS of the voyage (relation CGFK$TVM_STL_FK); POST-QUERY CGFK TVM_VM_FK: ship, voyage, agent
MFSTS_SQL = '\n'.join([
    '-- block TRNFR_MFSTS (SHPMTS_TRNFR_MFSTS, 2 rows, query only) of the transfer voyage (relation CGFK$TVM_STL_FK).',
    '-- POST-QUERY (CGFK TVM_VM_FK): the vessel manifest (VSSL_MFSTS), its ship, voyage and shipping agent. No ORDER BY.',
    'SELECT ROWIDTOCHAR(stm.ROWID) AS row_id, stm.vyg_mfst_nbr, FORMS_APX.HIJRI_TEXT(stm.vyg_mfst_dt) AS vyg_mfst_dt,',
    '       stm.vssl_mfst_nbr, FORMS_APX.HIJRI_TEXT(stm.vssl_mfst_dt) AS vssl_mfst_dt, vm.ship_cd AS ship_cd2,',
    '       shp.vssl_arbc_name AS vssl_arbc_name2, vm.vyg_nbr, vm.shpg_agnt_nbr AS shpg_agnt_nbr2, shag.agnt_arbc_name',
    VOYAGE_JOIN.replace('  FROM shpmts_trnfr_letrs stl, shpmts_trnfr_mfsts stm',
                        '  FROM shpmts_trnfr_letrs stl, shpmts_trnfr_mfsts stm, vssl_mfsts vm, ships shp, shpg_agnts shag'),
    '   AND vm.port_cd (+) = stm.srce_port_cd AND vm.mfst_type (+) = stm.vssl_mfst_type',
    '   AND vm.mfst_nbr (+) = stm.vssl_mfst_nbr AND vm.mfst_dt (+) = stm.vssl_mfst_dt',
    '   AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd AND shag.shpg_agnt_nbr (+) = vm.shpg_agnt_nbr'])

MFSTS_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_MFST_NBR', 'مانفيست النقل', 'NUMBER', 'text'),
    ('VYG_MFST_DT', 'بتاريخ', 'VARCHAR2', 'text'), ('VSSL_MFST_NBR', 'مانفيست الباخرة', 'NUMBER', 'text'),
    ('VSSL_MFST_DT', 'بتاريخ', 'VARCHAR2', 'text'), ('SHIP_CD2', 'رمز', 'NUMBER', 'text'),
    ('VSSL_ARBC_NAME2', 'الباخــرة', 'VARCHAR2', 'text'), ('VYG_NBR', 'رحلة الباخرة', 'VARCHAR2', 'text'),
    ('SHPG_AGNT_NBR2', 'رقم', 'NUMBER', 'text'), ('AGNT_ARBC_NAME', 'الوكيل الملاحي', 'VARCHAR2', 'text')]

MFSTS_GRID = dict(key=R_MFSTS, block='TRNFR_MFSTS', title='مانفيستات النقل', seq=20, uid='620000000210',
                  empty='لا توجد مانفيستات نقل لهذه الرحلة', sql=MFSTS_SQL, items='P0_PAGE_PK', cols=MFSTS_COLUMNS,
                  display=RECORD,
                  src='SPSS6200.TRNFR_MFSTS (base table SHPMTS_TRNFR_MFSTS, 2 rows, detail of TRNF_LTRS, query only)')

# editable grid TRNFR_ITEMS: the BLs of every transfer manifest of the voyage (Forms: of the current TRNFR_MFSTS record,
# spec D2), one row per BL (PU REMOVE_DUPLICATES), BL domain filter of TRNFR_ITEMS.PRE-QUERY; BL_INCLUDE_FLAG = member
# of the collection SPSS6200_SELECTED_BLS (key = ROWID of VSSL_BLS)
BLS_SQL = '\n'.join([
    '-- block TRNFR_ITEMS (SHPMTS_TRNFR_ITEMS of the transfer manifests of the voyage, relation CGFK$STI_TVM_FK), one',
    '-- row per BL (PU REMOVE_DUPLICATES = DISTINCT), DEFAULT_WHERE of TRNFR_ITEMS.PRE-QUERY by P6200_BLS_DOMAIN;',
    '-- POST-QUERY CGFK STI_VBI_F: the BL (VSSL_BLS), its owner and status. BL_INCLUDE_FLAG 1 = ticked (collection',
    '-- SPSS6200_SELECTED_BLS), 2 = not. Block ORDER BY BL_SEQ (report column sorting).',
    'SELECT x.row_id,',
    "       CASE WHEN EXISTS (SELECT 1 FROM apex_collections ac WHERE ac.collection_name = 'SPSS6200_SELECTED_BLS'",
    '                            AND ac.c001 = x.row_id) THEN 1 ELSE 2 END AS bl_include_flag,',
    '       x.vyg_mfst_nbr, x.vssl_mfst_nbr, x.bl_seq, x.bl_nbr, x.bl_shpmt_gnrl_desc, x.vb_bl_cntnrs_qty, x.bl_tot_items,',
    '       x.owner_nbr2, x.owner_name, x.bl_sta_cd',
    '  FROM (SELECT DISTINCT ROWIDTOCHAR(vb.ROWID) AS row_id, sti.vyg_mfst_nbr, sti.vssl_mfst_nbr, vb.bl_seq, vb.bl_nbr,',
    '               vb.bl_shpmt_gnrl_desc, vb.bl_cntnrs_qty AS vb_bl_cntnrs_qty, vb.bl_tot_items,',
    '               vb.owner_nbr AS owner_nbr2, bo.owner_name, sta.rv_meaning AS bl_sta_cd',
    '          FROM shpmts_trnfr_letrs stl, shpmts_trnfr_mfsts stm, shpmts_trnfr_items sti, vssl_bls vb, bl_owners bo,',
    '               cg_ref_codes sta',
    '         WHERE stl.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '           AND stm.srce_port_cd = stl.srce_port_cd AND stm.vyg_nbr = stl.vyg_nbr AND stm.vyg_dt = stl.vyg_dt',
    '           AND sti.srce_port_cd = stm.srce_port_cd AND sti.vyg_mfst_nbr = stm.vyg_mfst_nbr',
    '           AND sti.vyg_mfst_dt = stm.vyg_mfst_dt',
    '           AND vb.port_cd = sti.srce_port_cd AND vb.mfst_type = sti.mfst_type AND vb.mfst_nbr = sti.vssl_mfst_nbr',
    '           AND vb.mfst_dt = sti.vssl_mfst_dt AND vb.bl_seq = sti.bl_seq',
    '           AND (:P6200_BLS_DOMAIN NOT IN (1, 2, 3, 4, 5, 6) OR (NVL(vb.edi_sta_cd, 1) <> 4 AND (',
    '                (:P6200_BLS_DOMAIN = 1 AND vb.bl_sta_cd IN (0, 21, 24)) OR (:P6200_BLS_DOMAIN = 2 AND vb.bl_sta_cd = 24)',
    '                OR (:P6200_BLS_DOMAIN = 3 AND vb.bl_sta_cd = 22) OR (:P6200_BLS_DOMAIN = 4 AND vb.bl_sta_cd = 23)',
    '                OR (:P6200_BLS_DOMAIN = 5 AND vb.bl_sta_cd = 9) OR (:P6200_BLS_DOMAIN = 6 AND vb.bl_sta_cd = 25))))',
    '           AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr',
    '           AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr',
    "           AND sta.rv_domain (+) = 'BL_STATUS' AND sta.rv_low_value (+) = TO_CHAR(vb.bl_sta_cd)) x",
    ' ORDER BY x.bl_seq'])

S_ = 'Source: SPSS6200.TRNFR_ITEMS.'
RO_FLAG = ':P6200_BLS_DOMAIN IN (6, 9)'

BLS_COLUMNS = [
    dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment=S_ + 'ROWID of VSSL_BLS (grid key)'),
    dict(name='BL_INCLUDE_FLAG', kind='SELECT', data_type='NUMBER', heading='اختيار', lov='LOV_YES_NO', read_only=RO_FLAG,
         comment=S_ + 'BL_INCLUDE_FLAG (non-database, the BLs PU GET_SELECTED_BLS acts on; Update Allowed = false for the '
                      'domains 6, 9 - BLS_DOMAIN.WHEN-VALIDATE-ITEM; values of LOV_YES_NO: 1 yes, 2 no - spec D3)'),
    dict(name='VYG_MFST_NBR', kind='DISPLAY', data_type='NUMBER', heading='مانفيست النقل',
         comment=S_ + 'VYG_MFST_NBR (relation key of TRNFR_MFSTS, shown because the grid lists every manifest - spec D2)'),
    dict(name='VSSL_MFST_NBR', kind='DISPLAY', data_type='NUMBER', heading='مانفيست الباخرة', comment=S_ + 'VSSL_MFST_NBR'),
    dict(name='BL_SEQ', kind='DISPLAY', data_type='NUMBER', heading='مسلسل', comment=S_ + 'BL_SEQ (query only)'),
    dict(name='BL_NBR', kind='DISPLAY', data_type='VARCHAR2', heading='رقم أصلي', comment=S_ + 'BL_NBR (non-database, POST-QUERY)'),
    dict(name='BL_SHPMT_GNRL_DESC', kind='DISPLAY', data_type='VARCHAR2', heading='وصف البضاعه',
         comment=S_ + 'BL_SHPMT_GNRL_DESC (non-database, POST-QUERY)'),
    dict(name='VB_BL_CNTNRS_QTY', kind='DISPLAY', data_type='NUMBER', heading='حاويات', comment=S_ + 'VB_BL_CNTNRS_QTY'),
    dict(name='BL_TOT_ITEMS', kind='DISPLAY', data_type='NUMBER', heading='أصناف', comment=S_ + 'BL_TOT_ITEMS'),
    dict(name='OWNER_NBR2', kind='DISPLAY', data_type='NUMBER', heading='المالك', comment=S_ + 'OWNER_NBR2'),
    dict(name='OWNER_NAME', kind='DISPLAY', data_type='VARCHAR2', heading='اسم مالك البوليصة', comment=S_ + 'OWNER_NAME'),
    dict(name='BL_STA_CD', kind='DISPLAY', data_type='VARCHAR2', heading='حالة البوليصة',
         comment=S_ + 'BL_STA_CD (list item BL_STATUS: the meaning is shown; set by the actions on the server)'),
]

BLS_SAVE = ('SPSS6200.TRNFR_ITEMS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
            'BL_INCLUDE_FLAG => :BL_INCLUDE_FLAG);')

GRID = dict(key=R_BLS, block='TRNFR_ITEMS', title='بوالص الرحلة', sql=BLS_SQL, cols=BLS_COLUMNS,
            ops='u', uid='620000000310', empty='لا توجد بوالص في هذا العرض', save=BLS_SAVE, seq=25,
            src='SPSS6200.TRNFR_ITEMS (base table SHPMTS_TRNFR_ITEMS, 4 rows, detail of TRNFR_MFSTS, update only: '
                'BL_INCLUDE_FLAG is the one entrable item; the statuses are written by SAVE_ACTION / EXEC_FUNS)')

HIST_SQL = '\n'.join([
    '-- block SEA_BL_ACTNS of every BL of the voyage - Forms shows those of the current BL (PRE-QUERY, spec D5).',
    '-- POST-QUERY: the action / report type names. No ORDER BY (block ORDER BY ACTN_DT DESC not kept).',
    'SELECT ROWIDTOCHAR(sba.ROWID) AS row_id, sba.mfst_nbr, sba.bl_seq, sba.actn_cd, sbact.actn_desc,',
    "       TO_CHAR(sba.actn_dt, :GREGORIAN_DATETIME_FORMAT) AS actn_dt, sba.actn_rsn, sba.actn_note, srt.rpt_type_desc,",
    '       sba.rpt_nbr, FORMS_APX.HIJRI_TEXT(sba.rpt_dt) AS rpt_dt, sba.actn_sta_cd',
    '  FROM sea_bl_actns sba, sea_bl_actn_types sbact, sea_rpt_types srt',
    ' WHERE EXISTS (SELECT 1 FROM shpmts_trnfr_letrs stl, shpmts_trnfr_mfsts stm, shpmts_trnfr_items sti',
    '                WHERE stl.ROWID = CHARTOROWID(:P0_PAGE_PK)',
    '                  AND stm.srce_port_cd = stl.srce_port_cd AND stm.vyg_nbr = stl.vyg_nbr AND stm.vyg_dt = stl.vyg_dt',
    '                  AND sti.srce_port_cd = stm.srce_port_cd AND sti.vyg_mfst_nbr = stm.vyg_mfst_nbr',
    '                  AND sti.vyg_mfst_dt = stm.vyg_mfst_dt',
    '                  AND sba.mfst_port_cd = sti.srce_port_cd AND sba.mfst_type = sti.mfst_type',
    '                  AND sba.mfst_nbr = sti.vssl_mfst_nbr AND sba.mfst_dt = sti.vssl_mfst_dt AND sba.bl_seq = sti.bl_seq)',
    '   AND sbact.actn_cd = sba.actn_cd AND srt.rpt_type_cd (+) = sba.rpt_type_cd'])

HIST_COLUMNS = [
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('MFST_NBR', 'مانفيست الباخرة', 'NUMBER', 'text'),
    ('BL_SEQ', 'مسلسل البوليصة', 'NUMBER', 'text'), ('ACTN_CD', 'رمز', 'NUMBER', 'text'),
    ('ACTN_DESC', 'الأجـــــــــراء', 'VARCHAR2', 'text'), ('ACTN_DT', 'تــــــــــــاريخه', 'VARCHAR2', 'text'),
    ('ACTN_RSN', 'سبب الأجراء', 'VARCHAR2', 'text'), ('ACTN_NOTE', 'ملاحظــــــــات', 'VARCHAR2', 'text'),
    ('RPT_TYPE_DESC', 'نوع المحضر', 'VARCHAR2', 'text'), ('RPT_NBR', 'رقم المحضر', 'NUMBER', 'text'),
    ('RPT_DT', 'تاريخ المحضر', 'VARCHAR2', 'text'), ('ACTN_STA_CD', 'حالة الإجراء', 'NUMBER', 'text')]

HIST_GRID = dict(key=R_HIST, block='SEA_BL_ACTNS_HISTORY', title='الإجراءات على بوالص الرحلة', seq=50,
                 uid='620000000510', empty='لا توجد إجراءات', sql=HIST_SQL, items='P0_PAGE_PK', cols=HIST_COLUMNS,
                 display=RECORD,
                 src='SPSS6200.SEA_BL_ACTNS (base table SEA_BL_ACTNS, the saved actions; delete of an action / update '
                     'of a report (SEA_BL_ACTN_RPTS KEY-DELREC, PRE-DELETE ACTIVITY 18-6-2) not converted - spec D5)')

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

SAVE_, EXECUTE_QUERY = ":REQUEST = 'SAVE'", ":REQUEST = 'EXECUTE_QUERY'"
SAVE_ACTION = SAVE_ + ' AND :P6200_ACTN_CD IS NOT NULL'

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK',
     'SPSS6200.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK, P_CURR_PORT_CD => :P_CURR_PORT_CD);', None,
     'f345 key (ROWID of SHPMTS_TRNFR_LETRS, block WHERE DEST_PORT_CD = NVL(P_CURR_PORT_CD, DEST_PORT_CD))', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P6200_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P6200_MODULE_ID, FORM_NAME => 'SPSS6200');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P6200_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form TRNF_LTRS', FORM_INIT, None, 'block TRNF_LTRS fetch', None, R_LTR),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS6200.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_PORT_NAME => :P6200_PORT_NAME);',
     ':P6200_ROW_ID IS NOT NULL', 'TRNF_LTRS.POST-QUERY (name of the source port)', None, None),
    ('BEFORE_HEADER', 70, 'SELECTED BLS RESET',
     'SPSS6200.SELECTED_BLS_RESET(P_PAGE_PK => :P0_PAGE_PK, P_BLS_DOMAIN => :P6200_BLS_DOMAIN);', None,
     'EXECUTE_QUERY of TRNFR_ITEMS (another voyage / domain: no BL is ticked)', None, None),
    ('BEFORE_HEADER', 100, 'ADJ_FUNS',
     ':P6200_ADJ_FUNS := SPSS6200.ADJ_FUNS(P_PAGE_PK => :P0_PAGE_PK, P_BL_ROW_ID => NULL, P_BLS_DOMAIN => :P6200_BLS_DOMAIN, '
     'P_JOB_ID => :P_JOB_ID, P_CLASS_CD => :P_CLASS_CD);',
     None, 'PU ADJ_FUNS (allow-list of the side menu; the current BL is tested by CHECK_FUNCTION)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P6200_MODULE_ID, P_HERO_TITLE => :P6200_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 2, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS6200.PRE_QUERY(P_L_STL_SRCE_PORT_CD => :P6200_L_STL_SRCE_PORT_CD, '
     'P_L_STL_VYG_NBR => :P6200_L_STL_VYG_NBR, P_L_STL_VYG_DT => :P6200_L_STL_VYG_DT, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     EXECUTE_QUERY, 'TRNF_LTRS.PRE-QUERY / L_STL_VYG_NBR.KEY-NEXT-ITEM (EXECUTE_QUERY of the chosen voyage)', None, None),
    ('AFTER_SUBMIT', 10, 'TRNFR_ITEMS - Save Interactive Grid Data', 'IG:' + R_BLS, RECORD,
     'block TRNFR_ITEMS: the ticked BLs (BL_INCLUDE_FLAG) kept for SAVE ACTION / EXEC_FUNS', None, None),
    ('AFTER_SUBMIT', 20, 'EXECUTE-FUNCTION',
     'SPSS6200.EXEC_FUNS(FUNCTION_CODE => :P6200_FUNCTION_CODE, P_PAGE_PK => :P0_PAGE_PK, P_BLS_DOMAIN => :P6200_BLS_DOMAIN, '
     'P_JOB_ID => :P_JOB_ID, P_CLASS_CD => :P_CLASS_CD, P_ACTN_CD => :P6200_ACTN_CD, P_ACTN_RSN => :P6200_ACTN_RSN, '
     'P_ACTN_NOTE => :P6200_ACTN_NOTE, %s, P_MESSAGE => :P6200_FUNCTION_MESSAGE);' % USERS,
     ":REQUEST = 'EXECUTE_FUNCTION'", 'PU EXEC_FUNS (CD30_BL_CHK_ALL, TRNFR_TO_LEFT, CONFIRM_TRNFR_TO_LEFT)',
     '&P6200_FUNCTION_MESSAGE.', None),
    ('AFTER_SUBMIT', 30, 'SAVE ACTION',
     'SPSS6200.SAVE_ACTION(P_PAGE_PK => :P0_PAGE_PK, P_BLS_DOMAIN => :P6200_BLS_DOMAIN, P_ACTN_CD => :P6200_ACTN_CD, '
     'P_ACTN_RSN => :P6200_ACTN_RSN, P_ACTN_NOTE => :P6200_ACTN_NOTE, P_RPT_TYPE_CD => :P6200_RPT_TYPE_CD, '
     'P_RPT_DT => :P6200_RPT_DT, P_REF_NBR => :P6200_REF_NBR, P_REF_DT => :P6200_REF_DT, '
     'P_RESPONS_COMMTE_CD => :P6200_RESPONS_COMMTE_CD, P_RPT_NOTE => :P6200_RPT_NOTE, %s, '
     'P_MESSAGE => :P6200_FUNCTION_MESSAGE);' % USERS,
     SAVE_ACTION, 'SEA_BL_ACTNS.ON-INSERT + SAVE_TIMER / ACTN_TIMER -> PU SAVE_ALL_SELECTED_BLS, SEA_BL_ACTN_RPTS.PRE-INSERT '
     '/ DML (TOOLBAR.SAVE COMMIT)', '&P6200_FUNCTION_MESSAGE.', None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P6200_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

VALIDATIONS = [   # name, item, code, condition, source
    required('L_STL_SRCE_PORT_CD', 'جمرك اصدار', EXECUTE_QUERY, 'TRNF_LTRS.L_STL_SRCE_PORT_CD (Required)'),
    ('L_STL_SRCE_PORT_CD VALIDATION', 'L_STL_SRCE_PORT_CD',
     'RETURN SPSS6200.L_STL_SRCE_PORT_CD_VALIDATION(P_L_STL_SRCE_PORT_CD => :P6200_L_STL_SRCE_PORT_CD);', EXECUTE_QUERY,
     'TRNF_LTRS.L_STL_SRCE_PORT_CD.WHEN-VALIDATE-ITEM (18-200)'),
    required('L_STL_VYG_NBR', 'رحلــــة النقل', EXECUTE_QUERY, 'TRNF_LTRS.L_STL_VYG_NBR (Required)'),
    ('L_STL_VYG_NBR VALIDATION', 'L_STL_VYG_NBR',
     'RETURN SPSS6200.L_STL_VYG_NBR_VALIDATION(P_L_STL_SRCE_PORT_CD => :P6200_L_STL_SRCE_PORT_CD, '
     'P_L_STL_VYG_NBR => :P6200_L_STL_VYG_NBR, P_L_STL_VYG_DT => :P6200_L_STL_VYG_DT, P_CURR_PORT_CD => :P_CURR_PORT_CD);',
     EXECUTE_QUERY, 'TRNF_LTRS.L_STL_VYG_NBR.KEY-NEXT-ITEM (18-550)'),
    ('ACTN_CD VALIDATION', 'ACTN_CD',
     'RETURN SPSS6200.ACTN_CD_VALIDATION(P_BLS_DOMAIN => :P6200_BLS_DOMAIN, P_ACTN_CD => :P6200_ACTN_CD);',
     SAVE_ACTION, 'SEA_BL_ACTNS.ACTN_CD.WHEN-VALIDATE-ITEM (18-600)'),
    ('RPT_TYPE_CD VALIDATION', 'RPT_TYPE_CD',
     'RETURN SPSS6200.RPT_TYPE_CD_VALIDATION(P_BLS_DOMAIN => :P6200_BLS_DOMAIN, P_ACTN_CD => :P6200_ACTN_CD, '
     'P_RPT_TYPE_CD => :P6200_RPT_TYPE_CD);',
     SAVE_ACTION, 'SEA_BL_ACTN_RPTS.RPT_TYPE_CD.WHEN-VALIDATE-ITEM (18-11 / 18-605)'),
    ('VALIDATE_RPT', 'RPT_TYPE_CD',
     'RETURN SPSS6200.VALIDATE_RPT(P_ACTN_CD => :P6200_ACTN_CD, P_RPT_TYPE_CD => :P6200_RPT_TYPE_CD, '
     'P_REF_NBR => :P6200_REF_NBR, P_REF_DT => :P6200_REF_DT);',
     SAVE_ACTION, 'SEA_BL_ACTNS.PRE-INSERT (18-595) + ACTN_CD REF_NBR Required + REF_NBR.WHEN-VALIDATE-ITEM'),
]

GRID_VALIDATIONS = []

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]


SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every letter while the search text is empty (search page rule).',
    '-- LOV form LOV_SEA_TRNFR_VYGS of L_STL_VYG_NBR.KEY-LISTVAL / VYG_NBR_LOV: P_SRC_PORT, P_VYG_NBR, P_DEST_PORT of',
    '-- PU CALL_VYG_LOV. No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(stl.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               stl.vyg_nbr, FORMS_APX.HIJRI_TEXT(stl.vyg_dt) AS vyg_dt, stl.trnf_letr_nbr, stl.letr_sub_nbr,',
    '               FORMS_APX.HIJRI_TEXT(stl.trnf_letr_dt) AS trnf_letr_dt, FORMS_APX.HIJRI_TEXT(stl.vyg_arvl_dt) AS vyg_arvl_dt,',
    '               FORMS_APX.HIJRI_TEXT(stl.vyg_unld_dt) AS vyg_unld_dt, sdp.port_name AS l_sdp_port_name',
    '          FROM shpmts_trnfr_letrs stl, sd_ports sdp',
    '         WHERE stl.srce_port_cd = NVL(:P620001_P_SRC_PORT, stl.srce_port_cd)',
    '           AND stl.dest_port_cd = NVL(:P_CURR_PORT_CD, stl.dest_port_cd)',
    '           AND (:P620001_P_VYG_NBR IS NULL OR stl.vyg_nbr = :P620001_P_VYG_NBR)',
    '           AND sdp.port_cd (+) = stl.dest_port_cd) x',
    " WHERE (:P620001_SEARCH IS NULL OR INSTR(UPPER(x.vyg_nbr || '|' || x.vyg_dt || '|' || x.trnf_letr_nbr || '|' ||",
    "                   x.letr_sub_nbr || '|' || x.trnf_letr_dt || '|' || x.vyg_arvl_dt || '|' || x.vyg_unld_dt || '|' ||",
    "                   x.l_sdp_port_name), UPPER(TRIM(:P620001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [   # LOV_SEA_TRNFR_VYGS items in canvas order
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_NBR', 'رقم الرحلة', 'NUMBER', 'link'),
    ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2', 'text'), ('TRNF_LETR_NBR', 'رقم خطاب التحويل', 'NUMBER', 'text'),
    ('LETR_SUB_NBR', '/', 'NUMBER', 'text'), ('TRNF_LETR_DT', 'تاريخ الخطاب', 'VARCHAR2', 'text'),
    ('VYG_ARVL_DT', 'تاريخ الوصول', 'VARCHAR2', 'text'), ('VYG_UNLD_DT', 'تاريخ انتهاء التفريغ', 'VARCHAR2', 'text'),
    ('L_SDP_PORT_NAME', 'جمرك الوصول', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_SRC_PORT', 'P_VYG_NBR']

SEARCH_PARAMETERS = ('-- L_STL_VYG_NBR.KEY-LISTVAL / CALL_VYG_LOV: Add_Parameter P_SRC_PORT / P_VYG_NBR (P_DEST_PORT = the\n'
                     '-- application item P_CURR_PORT_CD in the query)\n'
                     ':P620001_P_SRC_PORT := :P6200_L_STL_SRCE_PORT_CD;\n'
                     ':P620001_P_VYG_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P6200_L_STL_VYG_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

# codes of the side menu (PU ADJ_FUNS / EXEC_FUNS; TMPLT functions of SPSS6200 in SC_SYSTEM_OBJECTS)
FUNCTIONS = ['CD5_BL_CNTNRS', 'CD10_BL_ITEMS', 'CD15_BL_ACTNS', 'CD20_BL_DLVRY', 'CD30_BL_CHK_ALL', 'TRNFR_TO_LEFT',
             'CONFIRM_TRNFR_TO_LEFT']

FUN_ARGS = ('P_PAGE_PK => :P0_PAGE_PK, P_BL_ROW_ID => :P6200_BL_ROW_ID, P_BLS_DOMAIN => :P6200_BLS_DOMAIN, '
            'P_JOB_ID => :P_JOB_ID, P_CLASS_CD => :P_CLASS_CD')

CONFIRM_JS = ("if ($v('P6200_CONFIRM_TEXT')) { apex.message.confirm($v('P6200_CONFIRM_TEXT'), function (ok) { if (ok) { "
              "apex.event.trigger(document, 'FUNCTION_CONFIRMED'); } }); } else { apex.event.trigger(document, 'FUNCTION_CONFIRMED'); }")

DISPATCH_JS = ("var t = $v('P6200_CALL_TARGET'), u = $v('P6200_CALL_URL'); if (t === 'SUBMIT') { apex.page.submit({request: "
               "'EXECUTE_FUNCTION', showWait: true}); } else if (u) { apex.navigation.redirect(u); }")

SELECTED_ROW_ID = "this.data.selectedRecords.length ? this.data.model.getValue(this.data.selectedRecords[0], 'ROW_ID') : ''"

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('L_STL_SRCE_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6200_L_STL_SRCE_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6200.L_STL_SRCE_PORT_CD_VALIDATION(P_L_STL_SRCE_PORT_CD => :P6200_L_STL_SRCE_PORT_CD)',
          I('L_STL_SRCE_PORT_CD'))],
     'TRNF_LTRS.L_STL_SRCE_PORT_CD.WHEN-VALIDATE-ITEM (18-200; the name is the Additional Output of the Popup LOV)'),
    ('L_STL_VYG_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6200_L_STL_VYG_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS6200.L_STL_VYG_NBR_VALIDATION(P_L_STL_SRCE_PORT_CD => :P6200_L_STL_SRCE_PORT_CD, '
          'P_L_STL_VYG_NBR => :P6200_L_STL_VYG_NBR, P_L_STL_VYG_DT => :P6200_L_STL_VYG_DT, P_CURR_PORT_CD => :P_CURR_PORT_CD)',
          I('L_STL_SRCE_PORT_CD', 'L_STL_VYG_NBR', 'L_STL_VYG_DT')),
      dict(action='SUBMIT', request='EXECUTE_QUERY')],
     'TRNF_LTRS.L_STL_VYG_NBR.KEY-NEXT-ITEM / CALL_VYG_LOV (18-550, EXECUTE_QUERY of the voyage)'),
    ('BLS_DOMAIN WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6200_BLS_DOMAIN'), None, False,
     [dict(action='SUBMIT', request='BLS_DOMAIN')],
     'TRNF_LTRS.BLS_DOMAIN.WHEN-VALIDATE-ITEM (QUERY_BLS_TIMER: the BLs of the domain again)'),
    ('TRNFR_ITEMS SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_BLS), None, False,
     [dict(action='SET_VALUE', item='P6200_BL_ROW_ID', js=SELECTED_ROW_ID)],
     'TRNFR_ITEMS current record (:TRNFR_ITEMS keys of the BL list forms of PU EXEC_FUNS)'),
    ('ACTN_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6200_ACTN_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6200.ACTN_CD_VALIDATION(P_BLS_DOMAIN => :P6200_BLS_DOMAIN, P_ACTN_CD => :P6200_ACTN_CD)',
          I('BLS_DOMAIN', 'ACTN_CD')),
      fos('SPSS6200.ACTN_CD_VALIDATE_ITEM(P_ACTN_CD => :P6200_ACTN_CD, P_RPT_TYPE_CD => :P6200_RPT_TYPE_CD, '
          'P_RPT_TYPE_DESC => :P6200_RPT_TYPE_DESC, P_RESPONS_COMMTE_CD => :P6200_RESPONS_COMMTE_CD, P_RPT_DT => :P6200_RPT_DT);',
          I('ACTN_CD', 'RPT_TYPE_CD', 'RESPONS_COMMTE_CD', 'RPT_DT'),
          I('RPT_TYPE_CD', 'RPT_TYPE_DESC', 'RESPONS_COMMTE_CD', 'RPT_DT'))],
     'SEA_BL_ACTNS.ACTN_CD.WHEN-VALIDATE-ITEM (18-600; report type / committee / date of the action)'),
    ('RPT_TYPE_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6200_RPT_TYPE_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6200.RPT_TYPE_CD_VALIDATION(P_BLS_DOMAIN => :P6200_BLS_DOMAIN, P_ACTN_CD => :P6200_ACTN_CD, '
          'P_RPT_TYPE_CD => :P6200_RPT_TYPE_CD)', I('BLS_DOMAIN', 'ACTN_CD', 'RPT_TYPE_CD')),
      fos('SPSS6200.RPT_TYPE_CD_VALIDATE_ITEM(P_ACTN_CD => :P6200_ACTN_CD, P_RPT_TYPE_CD => :P6200_RPT_TYPE_CD, '
          'P_RESPONS_COMMTE_CD => :P6200_RESPONS_COMMTE_CD, P_RPT_DT => :P6200_RPT_DT);',
          I('ACTN_CD', 'RPT_TYPE_CD', 'RESPONS_COMMTE_CD', 'RPT_DT'), I('RESPONS_COMMTE_CD', 'RPT_DT'))],
     'SEA_BL_ACTN_RPTS.RPT_TYPE_CD.WHEN-VALIDATE-ITEM (18-11 / 18-605; committee, date today)'),
] + [
    ('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False,
     [fos(":P6200_FUNCTION_CODE := '%s';\nSPSS6200.CHECK_FUNCTION(FUNCTION_CODE => '%s', %s, "
          "P_CONFIRM_TEXT => :P6200_CONFIRM_TEXT);" % (code, code, FUN_ARGS),
          I('BL_ROW_ID', 'BLS_DOMAIN'), I('FUNCTION_CODE', 'CONFIRM_TEXT')),
      dict(action='JS', code=CONFIRM_JS)],
     'TMPLT EXECUTE_FUNCTION (%s): PU ADJ_FUNS rules' % code)
    for code in FUNCTIONS] + [
    ('FUNCTION CONFIRMED', 'custom:FUNCTION_CONFIRMED', ('DOCUMENT',), None, False,
     [fos('SPSS6200.CALL_FUNCTION(FUNCTION_CODE => :P6200_FUNCTION_CODE, %s, APP_ID => :APP_ID, '
          'P_CALL_URL => :P6200_CALL_URL, P_CALL_TARGET => :P6200_CALL_TARGET);' % FUN_ARGS,
          I('FUNCTION_CODE', 'BL_ROW_ID', 'BLS_DOMAIN'), I('CALL_URL', 'CALL_TARGET')),
      dict(action='JS', code=DISPATCH_JS)],
     'TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit) or the list dialog of the current BL'),
]

gen_common.load(globals(), 'body')   # q, page_item, da, process, grids, shared_components, selfcheck

def form_region_child(key, name, sid, seq, table, edit_ops, comment):
    """native Form region (as gen_apex_spss4300.form_region_child)"""
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)),
         ('p_query_type', q('TABLE')), ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
         ('p_is_editable', 'true' if edit_ops else 'false'), ('p_edit_operations', q(edit_ops)),
         ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
         ('p_plug_comment', src(comment))]
    return call('create_page_plug', p)

def rds_child(text):
    """the first create_page_plug of text gets p_include_in_reg_disp_sel_yn Y (detail of the Region Display Selector)"""
    t = re.sub(r"(,p_plug_display_sequence=>\d+\n)", r"\1,p_include_in_reg_disp_sel_yn=>'Y'\n", text, count=1)
    assert "p_include_in_reg_disp_sel_yn=>'Y'" in t, 'RDS flag'
    return t

# ============================================================================= generation
def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS6200/f345_spss6200.sql
-- Generated by: Claude Code (scripts/gen_apex_spss6200.py, step 04) from
--               analysis/SPSS6200/SPSS6200_apex_page_spec.md, %s, form SPSS6200 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: fetch-only native Form region on
--               SHPMTS_TRNFR_LETRS (key ROWID) + Region Display Selector with the read-only grid TRNFR_MFSTS, the
--               editable Interactive Grid TRNFR_ITEMS (PL/SQL row save), the Static regions SEA_BL_ACTNS /
--               SEA_BL_ACTN_RPTS and the read-only grid of the actions,
--               side-menu functions (custom events, EXECUTE_FUNCTION), one-line calls into package SPSS6200 (version
--               001), FORMS_APX and LOV_APX (030).
-- Contents    : component export INTO application 203530: LOVs %s,
--               Text Messages of the ON-ERROR constraints, pages 6200 (main), 620001 (search = LOV_SEA_TRNFR_VYGS).
--               Reuses the page group SPSS (SPSS1100), the LOVs %s, the Text Messages of SPSS6100
--               and the list dialogs 9007 / 9009 / 9010.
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

def items(P_, rows, seq, form_region):
    for region, name, col, kind, label, dt, newline, span, x in rows:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{a: v for a, v in x.items() if a != 'src'})
        P_.append(page_item(PG, region, seq, it, form_region=form_region))
    return seq

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS6200.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS6200.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-file-text-o" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">خطابات التحويل</div><div class="cg-hero-t">&P6200_HERO_TITLE.</div>'
            '<div class="cg-hero-d">إجراءات بوالص رحلات النقل المفتحة والمتروكة ومحاضرها</div></div></div></div>')
    nid('6200:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('6200:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TRNF_LTRS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS6200.TITLE (OLB) -> f345 hero / spec 3'))]))
    A(form_region_child(R_LTR, 'خطاب التحويل', 'TRNF_LTRS', 10, 'SHPMTS_TRNFR_LETRS', None,
                        'SPSS6200.TRNF_LTRS (master, single record, base table SHPMTS_TRNFR_LETRS, WHERE DEST_PORT_CD = '
                        'NVL(P_CURR_PORT_CD, DEST_PORT_CD), query only here; key mode ROWID) / spec 3'))
    nid(R_RDS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_RDS)), ('p_plug_name', q('التفاصيل')), ('p_region_name', q('TRNF_LTRS_DETAILS')),
        ('p_region_css_classes', q('cg-rds')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '15'),
        ('p_plug_source_type', q('NATIVE_DISPLAY_SELECTOR')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_attribute_01', q('STANDARD')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N')),
        ('p_plug_comment', src('SPSS6200 detail blocks TRNFR_MFSTS / TRNFR_ITEMS / SEA_BL_ACTNS / SEA_BL_ACTN_RPTS of canvas CG$PAGE_1 '
                               '(no tab canvas) -> Region Display Selector with Show All (template Tabs Container) / spec 2'))]))
    mg = list_grid(PG, MFSTS_GRID, None, None)
    mg[0] = rds_child(mg[0])
    P_.extend(mg)
    g = GRID
    nid(g['key'], 1)
    A(call('create_page_plug', [
        ('p_id', ref(g['key'])), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])),
        ('p_include_in_reg_disp_sel_yn', q('Y')), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_plug_comment', src(g['src'] + ' / spec 3'))]))
    P_.extend(grid_row_columns(g['key']))
    for i, c in enumerate(g['cols']):
        A(grid_column(g['key'], c, (i + 3) * 10))
    P_.extend(editable_grid(g['key'], g['uid'], g['ops'], [c['name'] for c in g['cols']],
                            [c['name'] for c in g['cols'] if c['kind'] == 'HIDDEN'], g['empty'], 7))
    cond = RECORD + ' AND ' + ACTIONS
    A(rds_child(static_region(R_ACT, 'إجراء على البوالص المختارة', 'SEA_BL_ACTNS', 30, None,
                              'SPSS6200.SEA_BL_ACTNS (base table SEA_BL_ACTNS, 1 row; ON-INSERT keeps the values and '
                              'SAVE_TIMER -> PU SAVE_ALL_SELECTED_BLS inserts one action per ticked BL: a non-table region saved by '
                              'SPSS6200.SAVE_ACTION; shown for the domains 1 - 5) / spec 3', condition=cond)))
    A(rds_child(static_region(R_RPT, 'المحضر', 'SEA_BL_ACTN_RPTS', 40, None,
                              'SPSS6200.SEA_BL_ACTN_RPTS (base table SEA_BL_ACTN_RPTS, 1 row, the report of the new '
                              'action; inserted by SPSS6200.SAVE_ACTION - PRE-INSERT number / ACTIVITY) / spec 3',
                              condition=cond)))
    hg = list_grid(PG, HIST_GRID, None, None)
    hg[0] = rds_child(hg[0])
    P_.extend(hg)
    UNCERTAIN.add('Region Display Selector: NATIVE_DISPLAY_SELECTOR p_attribute_01 STANDARD / 02 Y / 03 N, template Tabs '
                  'Container (as SPSS4300); p_include_in_reg_disp_sel_yn on the Static regions and the grids')
    UNCERTAIN.add('editable IG TRNFR_ITEMS with the non-database column BL_INCLUDE_FLAG (Query Only by query_only.py): '
                  'the PL/SQL code of NATIVE_IG_DML still binds :BL_INCLUDE_FLAG - check at import')
    nid('6200:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('6200:branch:STAY')), ('p_branch_name', q('SPSS6200 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:6200:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the voyage after EXECUTE_QUERY / COMMIT (P0_PAGE_PK kept) / spec 12'))]))
    seq = items(P_, LETTER_ITEMS, 0, True)
    seq = items(P_, ACTION_ITEMS + REPORT_ITEMS, seq, False)
    seq = 1000
    for region, name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(col == 'ROWID'), region=region, default=default, persistent=name in PERSISTENT_HIDDEN,
                  protect='S' if name == 'MODULE_ID' else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, region, seq, it, form_region=True))
    for n, (item, expr, s) in enumerate(COMPUTATIONS, 1):
        A(computation(PG, n, PI + item, expr, s))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    for n, (name, item, code, cond_, s) in enumerate(VALIDATIONS, 1):
        A(validation(PG, n, name, item, code, cond_, s))
    for point, seq_, name, code, cond_, s, success, region in PROCESSES:
        key = '6200:proc:%s:%s' % (point, name)
        if code == FORM_INIT:
            A(process(key, seq_, point, name, None, None, 'SPSS6200 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=region))
        elif code.startswith('IG:'):
            A(process(key, seq_, point, name, None, cond_, 'SPSS6200 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=code[3:],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(GRID['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=success))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as SPSS1600 / IMPR1140)')
        else:
            A(process(key, seq_, point, name, code, cond_, 'SPSS6200 ' + s + ' / spec 8', success=success))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    UNCERTAIN.add('CALL_FUNCTION: APEX_PAGE.GET_URL of the list dialogs 9007 / 9009 / 9010 (as SPSS2220)')
    return block('application/pages/page_06200', '\n'.join(P_))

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
        ('p_page_comment', src('SPSS6200 L_STL_VYG_NBR.KEY-LISTVAL / VYG_NBR_LOV / PU CALL_VYG_LOV -> LOV form '
                               'LOV_SEA_TRNFR_VYGS / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q('قائمة الرحلات')),
        ('p_region_name', q('TRNFR_VYGS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('LOV_SEA_TRNFR_VYGS query criteria (QBE) as one search text over all columns / spec 3'))]))
    g = dict(key='%d:plug:IG' % pg, block='TRNFR_VYGS', title='الرحلات', seq=20, uid='620001000201',
             empty='لا توجد نتائج', sql=SEARCH_SQL,
             items=','.join(['P620001_SEARCH'] + ['P620001_' + x for x in SEARCH_PARAMETER_NAMES]),
             cols=SEARCH_COLUMNS,
             src='LOV_SEA_TRNFR_VYGS.TRNFR_VYGS (letters of NVL(P_SRC_PORT), DEST_PORT_CD NVL(P_CURR_PORT_CD), optional voyage); one '
                 'search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, 'f?p=&APP_ID.:6200:&SESSION.::&DEBUG.:6200:P0_PAGE_PK:&ROW_ID.', search=True))
    A(page_item(pg, crit, 10, dict(
        name='P620001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: LOV_SEA_TRNFR_VYGS query criteria (QBE of VYG_NBR, VYG_DT, letter ...) as one text')))
    for i, x in enumerate(SEARCH_PARAMETER_NAMES, 2):
        A(page_item(pg, crit, i * 10, dict(name='P620001_' + x, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: LOV_SEA_TRNFR_VYGS :PARAMETER.%s (Add_Parameter of SPSS6200 '
                                                    'CALL_VYG_LOV; process PARAMETERS)' % x)))
    A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', SEARCH_PARAMETERS, None,
              'SPSS6200 L_STL_VYG_NBR.KEY-LISTVAL / CALL_VYG_LOV (Add_Parameter of the request; after CLEAR SEARCH) / spec 8'))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of LOV_SEA_TRNFR_VYGS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA', 'SPSS6200 %s / spec 3' % s))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'LOV_SEA_TRNFR_VYGS EXECUTE_QUERY / spec 3'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P620001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'LOV_SEA_TRNFR_VYGS KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P620001_SEARCH'))], refresh],
             'LOV_SEA_TRNFR_VYGS new search criteria / spec 3')]:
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
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS6200', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS6200', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
