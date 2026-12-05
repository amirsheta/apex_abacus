# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS4140 traceability (step 03): every Forms object of forms/SPSS/SPSS4140_fmb.xml -> APEX component.
Writes registry/SPSS4140_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS4140/step03/trace.md
(section 14 of analysis/SPSS4140/SPSS4140_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS4140/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS4140_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P, S = 4140, None
K = 'SPSS4140.'
SAVE_I, SAVE_C = 'BA_STRG_REQ_ITEMS - Save Interactive Grid Data', 'BA_STRG_CNTNRS - Save Interactive Grid Data'
FUN = 'custom-event DAs "<CODE> EXECUTE-FUNCTION" + process EXECUTE-FUNCTION'
N = None

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'BA_STRG_REQS'): ('REGION', 'BA_STRG_REQS (Form on BA_STRG_REQS, key ROWID, fetch only)', P, N, 'MAPPED',
                                'master, single record, query only; PRE-QUERY = caller parameters'),
    ('BLOCK', 'BA_STRG_REQ_ITEMS'): ('REGION', 'BA_STRG_REQ_ITEMS (editable IG i:d in Tabs Container CG$M_TAB_1)', P,
                                     K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED', 'tab page CG$M_TAB_1_PAGE_1; custom DML'),
    ('BLOCK', 'BA_STRG_CNTNRS'): ('REGION', 'BA_STRG_CNTNRS (editable IG i:u:d in Tabs Container CG$M_TAB_1)', P,
                                  K + 'BA_STRG_CNTNRS_SAVE_ROW', 'MAPPED', 'tab page CG$M_TAB_1_PAGE_2'),
    ('BLOCK', 'CG$CTRL'): (N, N, N, N, 'DROPPED', 'Designer canvas control block'),
    ('BLOCK', 'TITLE'): ('REGION', 'BA_STRG_REQS_HERO', P, N, 'MAPPED', 'OLB title bar -> f345 hero (P0_MODULE_NAME)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, N, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, N, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (N, N, N, N, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS ENTRY / PARAMETERS / HEADER TITLE', P,
                                                 K + 'PARAMETERS_ENTRY', 'MAPPED', 'EXECUTE_QUERY with the parameters'),
    ('TRIGGER', 'FORM.PRE-FORM'): ('COMPUTATION', 'P4140_HIJRI_DATE_FORMAT', P, N, 'MAPPED', 'INIT_FORM / date format; NIB frame dropped'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', 'page 0 DELETE refused on the header'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', SAVE_I + ' / ' + SAVE_C, P, N, 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'FORM.WHEN-TAB-PAGE-CHANGED'): ('REGION', 'CG$M_TAB_1 (Tabs Container)', P, N, 'MAPPED', 'APEX tabs'),
    ('TRIGGER', 'TOOLBAR.SAVE.WHEN-BUTTON-PRESSED'): ('PROCESS', SAVE_I + ' / ' + SAVE_C, P, N, 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'BA_STRG_REQS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', 'port name'),
    ('TRIGGER', 'BA_STRG_REQS.PRE-QUERY'): ('PROCESS', 'PARAMETERS ENTRY', P, K + 'PARAMETERS_ENTRY', 'MAPPED',
                                            'parameters (the :GLOBAL fallback of the LOV form is dropped, spec D2)'),
    ('TRIGGER', 'BA_STRG_REQS.WHEN-CREATE-RECORD'): ('PROCESS', 'PRE-INSERT', P, K + 'PRE_INSERT', 'MAPPED',
                                                    'a new request cannot be saved here (page 0 CREATE refused, spec D1)'),
    ('TRIGGER', 'BA_STRG_REQS.PRE-RECORD'): (N, N, N, N, 'DROPPED', 'L_SDP_PORT_NAME disabled: readonly item'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM'): (N, N, N, N, 'DROPPED', 'request opened by SPSS4120 (spec D2)'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL'): (N, N, N, N, 'DROPPED',
                                                          'LOV form LOV_BA_STRG_REQS: request opened by SPSS4120 (spec D2)'),
    ('TRIGGER', 'BA_STRG_REQS.REQ_NBR_LOV_BUT.WHEN-BUTTON-PRESSED'): (N, N, N, N, 'DROPPED', 'spec D2'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM'): (N, N, N, N, 'DROPPED',
                                                                'item never entered (Insert / Update Allowed = false)'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM'): (N, N, N, N, 'DROPPED', 'spec D2'),
    ('TRIGGER', 'BA_STRG_REQS.GOODS_ORIGIN_CD.WHEN-VALIDATE-ITEM'): (N, N, N, N, 'DROPPED',
                                                                    'tab pages CG$TAB_PAGE_1..4 not in this form; item not entrable (spec D3)'),
    # ---- BA_STRG_REQ_ITEMS
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.ON-INSERT'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED',
                                                 'ATTCH_BL_ITEMS (whole BL / origin 2: one item), activity 18-4-11 (spec D5)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.ON-DELETE'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED',
                                                 'BL status 33 -> 18-317, DETACH_BL_ITEMS (whole BL), activity 18-4-12 (spec D5)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.PRE-INSERT'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED',
                                                  'sequence of each attached item'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.PRE-DELETE'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED',
                                                  ':GLOBAL.BL_SEQ of the deleted row'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.POST-UPDATE'): (N, N, N, N, 'DROPPED', 'existing rows are not updated (spec D5)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.KEY-DELREC'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED', 'grid row delete'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE'): ('CONDITION', 'grid columns read only + MFST_TYPE default', P,
                                                               K + 'BA_STRG_REQ_ITEMS_IS_READ_ONLY / BL_ITEM_SEQ_IS_READ_ONLY',
                                                               'MAPPED', 'REQ_STA_CD 4 / 6; origin 2 -> type 6 (P4140_DEFAULT_MFST_TYPE)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.WHEN-NEW-BLOCK-INSTANCE'): (N, N, N, N, 'DROPPED',
                                                              're-query after an attach: the page reloads after SAVE'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.POST-QUERY'): ('REGION', 'BA_STRG_REQ_ITEMS query (outer joins VSSL_*, types, alternate container)',
                                                  P, N, 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.PRE-QUERY'): (N, N, N, N, 'DROPPED', 'query by example on non-base items (IG search)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL'): (N, N, N, N, 'DROPPED', 'LOV form LOV_BA_STRG_ITEMS (spec D4)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM'): (N, N, N, N, 'DROPPED', 'spec D4'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT.WHEN-BUTTON-PRESSED'): (N, N, N, N, 'DROPPED', 'spec D4'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM'): (N, N, N, N, 'DROPPED',
                                                                       'key assigned on insert (display only); SRI_PK message'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.MFST_TYPE.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BA_STRG_REQ_ITEMS MFST_TYPE VALIDATION', P,
                                                                    K + 'MFST_TYPE_VALIDATION', 'MAPPED', 'spec D10'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.MFST_NBR2.KEY-LISTVAL'): ('LOV', 'SPSS4140_MANIFEST_NUMBERS (Popup LOV + Additional Outputs)', N,
                                                            'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED', 'LOV form LOV_VSSL_MFSTS'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.MFST_NBR_LOV.WHEN-BUTTON-PRESSED'): ('LOV', 'SPSS4140_MANIFEST_NUMBERS', N,
                                                                       'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED', 'Popup LOV button'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BA_STRG_REQ_ITEMS MFST_NBR2 VALIDATION', P,
                                                                    K + 'MFST_NBR2_VALIDATION', 'MAPPED', 'REQ_MFST_NUM 18-260'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.MFST_DT2.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BA_STRG_REQ_ITEMS MFST_DT2 REQUIRED', P, N,
                                                                   'MAPPED', 'set by the Popup LOV (readonly)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.ARRVL_DT.WHEN-VALIDATE-ITEM'): (N, N, N, N, 'DROPPED', 'display value set by the Popup LOV'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL'): ('LOV', 'LOV_STORAGE_REQUEST_BLS (Popup LOV + Additional Outputs)', N,
                                                          'LOV_APX.LOV_STORAGE_REQUEST_BLS', 'MAPPED', 'LOV form LOV_VSSL_BLS (spec D6)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.BL_SEQ_BTN.WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_STORAGE_REQUEST_BLS', N,
                                                                     'LOV_APX.LOV_STORAGE_REQUEST_BLS', 'MAPPED', 'Popup LOV button'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', 'DA "BA_STRG_REQ_ITEMS BL_SEQ2 WHEN-VALIDATE-ITEM" + validation "BA_STRG_REQ_ITEMS BL_SEQ2 VALIDATION"', P,
        K + 'BL_SEQ2_WHEN_VALIDATE_ITEM / BL_SEQ2_VALIDATION', 'MAPPED', 'IS_BL_VALID + DISP_BL_DATA'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL'): ('LOV', 'SPSS4140_BL_ITEMS (Popup LOV)', N,
                                                              'LOV_APX.LOV_MANIFEST_BL_ITEMS', 'MAPPED', 'LOV form LOV_VSSL_BL_ITEMS (spec D7)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.BL_ITEMS_SEQ_BUT.WHEN-BUTTON-PRESSED'): ('LOV', 'SPSS4140_BL_ITEMS', N,
                                                                           'LOV_APX.LOV_MANIFEST_BL_ITEMS', 'MAPPED', 'Popup LOV button'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', 'DA "BA_STRG_REQ_ITEMS BL_ITEM_SEQ WHEN-VALIDATE-ITEM" + validation "BA_STRG_REQ_ITEMS BL_ITEM_SEQ VALIDATION"',
        P, K + 'BL_ITEM_SEQ_VALIDATE_ITEM / BL_ITEM_SEQ_VALIDATION', 'MAPPED', 'origin 2 item checks (spec D7)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.KEY-LISTVAL'): ('ITEM', 'P4140_NEW_CNTNR_SEQ (Popup LOV LOV_BA_ALTERNATE_CNTNRS)',
                                                                     P, 'LOV_APX.LOV_BA_ALTERNATE_CNTNRS', 'MAPPED', 'spec D8'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM'): ('PROCESS', 'EXECUTE-FUNCTION', P, K + 'EXEC_FUNS',
                                                                            'MAPPED', 'MV_ITEM_TO_NEW_CNTNR weight check 18-198 (spec D9)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ2.WHEN-BUTTON-PRESSED'): ('ITEM', 'P4140_NEW_CNTNR_SEQ', P, N, 'MAPPED',
                                                                              'Popup LOV button'),
    # ---- BA_STRG_CNTNRS
    ('TRIGGER', 'BA_STRG_CNTNRS.ON-INSERT'): ('PROCESS', SAVE_C, P, K + 'BA_STRG_CNTNRS_SAVE_ROW', 'MAPPED',
                                              'only while ADD_NEW_CNTNR is allowed; status 3'),
    ('TRIGGER', 'BA_STRG_CNTNRS.PRE-INSERT'): ('PROCESS', SAVE_C, P, K + 'BA_STRG_CNTNRS_SAVE_ROW', 'MAPPED', 'STRD_CNTNR_SEQ'),
    ('TRIGGER', 'BA_STRG_CNTNRS.KEY-DELREC'): ('PROCESS', SAVE_C, P, K + 'BA_STRG_CNTNRS_SAVE_ROW', 'MAPPED', 'grid row delete (status 3)'),
    ('TRIGGER', 'BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE'): ('CONDITION', 'grid columns read only per row', P,
                                                            K + 'BA_STRG_CNTNRS_IS_READ_ONLY', 'MAPPED', 'REQ_STA_CD 4 / 6, STRD_CNTNR_STA <> 3'),
    ('TRIGGER', 'BA_STRG_CNTNRS.WHEN-NEW-BLOCK-INSTANCE'): (N, N, N, N, 'DROPPED', 'ADJ_FUNS refresh (spec D8)'),
    ('TRIGGER', 'BA_STRG_CNTNRS.POST-QUERY'): ('REGION', 'BA_STRG_CNTNRS query (outer joins CNTNR_TYPES, VSSL_CNTNRS)', P, N, 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_CNTNRS.PRE-QUERY'): (N, N, N, N, 'DROPPED', 'query by example on a non-base item (IG search)'),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL'): (N, N, N, N, 'DROPPED', 're-query of one container (spec D4)'),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-NEXT-ITEM'): (N, N, N, N, 'DROPPED', 'spec D4'),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNT_LOV_BUT.WHEN-BUTTON-PRESSED'): (N, N, N, N, 'DROPPED', 'spec D4'),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM'): (N, N, N, N, 'DROPPED',
                                                                     'key assigned by PRE-INSERT (display only); BSC_PK message'),
    ('TRIGGER', 'BA_STRG_CNTNRS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM'): (N, N, N, N, 'DROPPED', 'display only'),
    ('TRIGGER', 'BA_STRG_CNTNRS.VC_CNTNR_RMRKS.WHEN-VALIDATE-ITEM'): (N, N, N, N, 'DROPPED', 'display only (MAKE_FIELD_ENTRABLE FALSE)'),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BA_STRG_CNTNRS STRD_CNTNR_MRK VALIDATION', P,
                                                                     K + 'STRD_CNTNR_MRK_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', 'DA "BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM" + validation', P,
        K + 'CNTNR_TYPE_CD_VALIDATE_ITEM / STRD_CNTNR_TYPE_CD_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL'): ('LOV', 'LOV_CNTNR_TYPES (Popup LOV column)', N,
                                                                  'LOV_APX.LOV_CNTNR_TYPES', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_CNTNRS.CNTNR_TYPE_LOV_BUT.WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_CNTNR_TYPES', N, 'LOV_APX.LOV_CNTNR_TYPES',
                                                                          'MAPPED', 'Popup LOV button'),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM'): (
        'VALIDATION', 'BA_STRG_CNTNRS STRD_CNTNR_TARE_WGT VALIDATION', P, K + 'STRD_CNTNR_TARE_WGT_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM'): (
        'VALIDATION', 'BA_STRG_CNTNRS STRD_CNTNR_GDS_WGT VALIDATION', P, K + 'STRD_CNTNR_GDS_WGT_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.ON-ERROR'): ('TEXT_MESSAGE', 'SRI_VBI_FK, SRI_TS_FK, SRI_REPRQ_FK, SRI_PT_FK_02291, '
                                                'SRI_CHNG_BSC_FK (+ reused SRI_SGT_FK_02291, SRI_BSC_FK_02291, SRI_BASR_FK_02291, '
                                                'RRI_SRI_FK, OTI_SRI_FK)', N, N, 'MAPPED', 'FORMS_APX.apex_error_handler'),
    ('TRIGGER', 'BA_STRG_CNTNRS.ON-ERROR'): ('TEXT_MESSAGE', 'BSC_VC_FK, BSC_TS_FK_02291 (+ reused BSC_CT_FK_02291, '
                                             'BSC_BASR_FK_02291, SRI_BSC_FK)', N, N, 'MAPPED', 'FORMS_APX.apex_error_handler'),
    ('PROGRAM_UNIT', 'CGTE$CHECK_CONSTRAINT_VIO'): ('TEXT_MESSAGE', 'SRI_PK_00001 (+ reused BSC_PK)', N, N, 'MAPPED', 'ORA-00001 texts'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS, LOV_BA_DIRECTION_TYPES, '
                                                      'LOV_MFST_TYPES', N, 'LOV_APX.REFERENCE_CODES', 'MAPPED', 'reused'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQS_BASR_SDP'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_CNTNRS_BSC_VC'): ('REGION', 'BA_STRG_CNTNRS query', P, N, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_CNTNRS_BSC_CT'): ('REGION', 'BA_STRG_CNTNRS query', P, N, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_STRG_CNTNRS_BSC_CT'): ('DYNAMIC_ACTION', 'BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM',
                                                         P, K + 'CNTNR_TYPE_CD_VALIDATE_ITEM', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEMS_SRI'): ('REGION', 'BA_STRG_REQ_ITEMS query', P, N, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEMS_2'): ('REGION', 'BA_STRG_REQ_ITEMS query', P, N, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEMS_3'): ('REGION', 'BA_STRG_REQ_ITEMS query', P, N, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEMS_4'): ('REGION', 'BA_STRG_REQ_ITEMS query', P, N, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEMS_5'): ('REGION', 'BA_STRG_REQ_ITEMS query', P, N, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEMS_6'): ('REGION', 'BA_STRG_REQ_ITEMS query', P, N, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'ATTCH_BL_ITEMS'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW (attach_bl_items)', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'DETACH_BL_ITEMS'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW (detach_bl_items)', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'UPDT_BL_STATUS'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW (updt_bl_status)', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'IS_BL_VALID'): ('VALIDATION', 'BA_STRG_REQ_ITEMS BL_SEQ2 VALIDATION', P, K + 'BL_SEQ2_VALIDATION (bl_error)',
                                      'MAPPED', ''),
    ('PROGRAM_UNIT', 'DISP_BL_DATA'): ('DYNAMIC_ACTION', 'BA_STRG_REQ_ITEMS BL_SEQ2 WHEN-VALIDATE-ITEM', P,
                                       K + 'BL_SEQ2_WHEN_VALIDATE_ITEM', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'REQ_MFST_NUM'): ('VALIDATION', 'BA_STRG_REQ_ITEMS MFST_NBR2 VALIDATION', P, K + 'MFST_NBR2_VALIDATION',
                                       'MAPPED', '18-260'),
    ('PROGRAM_UNIT', 'SHOW_VSSL_MNFST_LOV'): ('LOV', 'SPSS4140_MANIFEST_NUMBERS', N, 'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'MNFST_LOV'): ('LOV', 'SPSS4140_MANIFEST_NUMBERS', N, 'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'SHOW_BA_CNTNR_LOV'): ('ITEM', 'P4140_NEW_CNTNR_SEQ', P, 'LOV_APX.LOV_BA_ALTERNATE_CNTNRS', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'SHOW_NEW_CNTNR_LOV'): ('ITEM', 'P4140_NEW_CNTNR_SEQ', P, 'LOV_APX.LOV_BA_ALTERNATE_CNTNRS', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'GET_NEXT_ITEM_SEQ'): ('PROCESS', SAVE_I, P, K + 'next_item_seq (private)', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'GET_NEXT_CNTNR_SEQ'): ('PROCESS', SAVE_C, P, K + 'next_cntnr_seq (private)', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CNTNR_UNPACK'): ('PROCESS', 'EXECUTE-FUNCTION', P, K + 'EXEC_FUNS', 'MAPPED', 'function CNTNR_UNPACK'),
    ('PROGRAM_UNIT', 'MOVE_ALL_CNTNR_ITEMS'): ('PROCESS', 'EXECUTE-FUNCTION', P, K + 'EXEC_FUNS', 'MAPPED',
                                               'function MV_ALL_ITEMS_TO_NEW_CNTNR'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): ('DYNAMIC_ACTION', FUN, P, K + 'CHECK_FUNCTION / EXEC_FUNS', 'MAPPED', '4 functions'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): ('DYNAMIC_ACTION', FUN, P, K + 'CHECK_FUNCTION', 'MAPPED', 'run-time checks (spec D8)'),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('DYNAMIC_ACTION', FUN, P, N, 'MAPPED', 'TMPLT dispatch -> page 0 FUNCS custom events'),
    ('PROGRAM_UNIT', 'SET_BLOCK_ITEMS'): ('CONDITION', 'grid column read-only conditions', P, N, 'MAPPED', ''),
    ('PROGRAM_UNIT', 'INIT_FORM'): (N, N, N, N, 'DROPPED', 'navigation / not-entrable header items / :GLOBAL reset'),
    ('PROGRAM_UNIT', 'INIT_REQ_REC'): (N, N, N, N, 'DROPPED', 'never called'),
    ('PROGRAM_UNIT', 'ENABLE_REQ_NBR'): (N, N, N, N, 'DROPPED', 'request re-query helper (spec D2)'),
}
LOVROW = {
    'CGFK$BA_STRG_CNTNRS_STRD_CNTNR': ('LOV', 'LOV_CNTNR_TYPES', N, 'LOV_APX.LOV_CNTNR_TYPES', 'MAPPED'),
    'CGFK$BA_STRG_REQ_ITEMS_MFST_TY': ('LOV', 'SPSS4140_MANIFEST_NUMBERS / LOV_STORAGE_REQUEST_BLS / SPSS4140_BL_ITEMS', N,
                                       'LOV_APX', 'MAPPED'),
    'CGFK$BA_STRG_REQ_ITEMS_NEW_STR': ('LOV', 'LOV_BA_ALTERNATE_CNTNRS', N, 'LOV_APX.LOV_BA_ALTERNATE_CNTNRS', 'MAPPED'),
}
LOVMAP = {'CGFK$BA_STRG_CNTNRS_STRD_CNTNR': 'Popup LOV grid column',
          'CGFK$BA_STRG_REQ_ITEMS_MFST_TY': 'replaced by the Popup LOVs of MFST_NBR2 / BL_SEQ2 / BL_ITEM_SEQ',
          'CGFK$BA_STRG_REQ_ITEMS_NEW_STR': 'Popup LOV page item P4140_NEW_CNTNR_SEQ (function DAs)'}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT',
           'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV',
           'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'BA_STRG_REQS.%s' % n: 'P4140_%s' % n for n in (
    'PORT_CD', 'L_SDP_PORT_NAME', 'REQ_STA_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT', 'OWNER_NAME', 'GOODS_ORIGIN_CD',
    'STRG_DIRECTION_CD', 'STRG_REQ_RMRKS', 'DCLTN_STATS_ISN')}
ITEM_MAP.update({'BA_STRG_REQ_ITEMS.%s' % n: 'grid column %s' % n for n in (
    'STRD_ITEM_SEQ', 'MFST_TYPE', 'MFST_NBR2', 'MFST_DT2', 'VYG_NBR', 'VSSL_ARBC_NAME', 'ARRVL_DT', 'BL_SEQ2', 'BL_NBR',
    'BL_TOT_ITEMS', 'BL_TOT_KG_WGT', 'BL_ITEM_SEQ', 'VBI_GDS_TYPE_CD', 'VSSL_GDS_TYPE_DESC', 'ITEM_GDS_DESC', 'ITEM_MARK',
    'VBI_PKG_TYPE_CD', 'VSSL_PKG_TYPE_DESC', 'VBI_ACTL_QTY', 'VBI_ACTL_WGT', 'VBI_CNTNR_SEQ', 'CNTNR_MRK',
    'NEW_STRD_CNTNR_SEQ', 'L_BSC_CNTNR_MRK', 'STRD_ITEM_STA', 'STRD_CNTNR_SEQ')})
ITEM_MAP.update({'BA_STRG_CNTNRS.%s' % n: 'grid column %s' % n for n in (
    'STRD_CNTNR_SEQ', 'VSSL_MFST_NBR', 'VSSL_MFST_DT', 'VSSL_CNTNR_SEQ', 'STRD_CNTNR_MRK', 'STRD_CNTNR_TYPE_CD',
    'VSSL_CNTNR_TYPE', 'STRD_CNTNR_TARE_WGT', 'STRD_CNTNR_GDS_WGT', 'VC_CNTNR_RMRKS', 'STRD_CNTNR_RMRKS', 'STRD_CNTNR_STA')})
ITEM_MAP['BA_STRG_REQ_ITEMS.MFST_NBR_LOV'] = 'Popup LOV button of MFST_NBR2'
ITEM_MAP['BA_STRG_REQ_ITEMS.BL_SEQ_BTN'] = 'Popup LOV button of BL_SEQ2'
ITEM_MAP['BA_STRG_REQ_ITEMS.BL_ITEMS_SEQ_BUT'] = 'Popup LOV button of BL_ITEM_SEQ'
ITEM_MAP['BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ2'] = 'P4140_NEW_CNTNR_SEQ (Popup LOV)'
ITEM_MAP['BA_STRG_CNTNRS.CNTNR_TYPE_LOV_BUT'] = 'Popup LOV button of STRD_CNTNR_TYPE_CD'
ITEM_MAP['BA_STRG_REQ_ITEMS.PKGS_WGT_BALC'] = 'BA_STRG_REQ_ITEMS_SAVE_ROW (delete rule)'
ITEM_MAP['BA_STRG_REQ_ITEMS.PKGS_QTY_BALC'] = 'BA_STRG_REQ_ITEMS_SAVE_ROW (attach = ACTL_QTY)'
for b in ('BA_STRG_CNTNRS', 'BA_STRG_REQ_ITEMS'):
    for n in ('PORT_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT'):
        ITEM_MAP['%s.%s' % (b, n)] = 'grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save'
PARAMS = {'P_PORT_CD': ('ITEM', 'P4140_P_PORT_CD'), 'P_REQ_NBR': ('ITEM', 'P4140_P_REQ_NBR'),
          'P_REQ_DT': ('ITEM', 'P4140_P_REQ_DT'), 'P_MODULE_ID': ('ITEM', 'P4140_MODULE_ID'),
          'P_CURR_PORT_CD': ('APPLICATION_ITEM', 'P_CURR_PORT_CD'), 'P_USER_ID': ('APPLICATION_ITEM', 'SSO_APP_USER'),
          'P_WS_ID': ('APPLICATION_ITEM', 'P_GLOBAL_V_WS_ID')}


def rows():
    out = []
    for b in fm.findall(NS + 'Block'):
        bn = b.get('Name')
        out.append(('BLOCK', bn) + MAP.get(('BLOCK', bn), (None, None, None, None, 'DROPPED', '')))
        for it in b.findall(NS + 'Item'):
            n = '%s.%s' % (bn, it.get('Name'))
            if bn in FRAME:
                out.append(('ITEM', n, None, None, None, None, 'DROPPED', 'OLB frame item -> f345 page template / page 0'))
            elif n in ITEM_MAP:
                out.append(('ITEM', n, 'ITEM', ITEM_MAP[n], P, None, 'MAPPED', ''))
            else:
                out.append(('ITEM', n, None, None, None, None, 'DROPPED', 'not displayed (Visible = false) and not used'))
        for tr in b.findall(NS + 'Trigger'):
            out.append(trig('%s.%s' % (bn, tr.get('Name')), bn))
        for it in b.findall(NS + 'Item'):
            for tr in it.findall(NS + 'Trigger'):
                out.append(trig('%s.%s.%s' % (bn, it.get('Name'), tr.get('Name')), bn))
    for tr in fm.findall(NS + 'Trigger'):
        out.append(trig('FORM.' + tr.get('Name'), 'FORM'))
    for pu in fm.findall(NS + 'ProgramUnit'):
        n = pu.get('Name')
        m = MAP.get(('PROGRAM_UNIT', n))
        if m:
            out.append(('PROGRAM_UNIT', n) + m)
        else:
            out.append(('PROGRAM_UNIT', n, None, None, None, None, 'DROPPED',
                        'frame / Designer runtime unit (f345, FORMS_APX, page 0)' if n in DROP_PU else
                        'Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container)'
                        if n.startswith(('CGLY$', 'CGBS$', 'CG$')) else
                        'Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB'))
    for lv in fm.findall(NS + 'LOV'):
        out.append(('LOV', lv.get('Name')) + LOVROW.get(lv.get('Name'), (None, None, None, None, 'DROPPED')) + (LOVMAP.get(lv.get('Name'), 'Designer LOV never shown (KEY-LISTVAL guard only)'),))
    for al in fm.findall(NS + 'Alert'):
        out.append(('ALERT', al.get('Name'), None, None, None, None, 'DROPPED', 'OLB alert -> FORMS_APX messages / apex.message.confirm'))
    for p in fm.findall(NS + 'ModuleParameter'):
        n = p.get('Name')
        if n in PARAMS:
            out.append(('PARAMETER', n, PARAMS[n][0], PARAMS[n][1], P if PARAMS[n][0] == 'ITEM' else None, None, 'MAPPED',
                        'f345 session state'))
        else:
            out.append(('PARAMETER', n, None, None, None, None, 'DROPPED', 'frame parameter (f345 session state)'))
    return out


def trig(name, block):
    m = MAP.get(('TRIGGER', name))
    if m:
        return ('TRIGGER', name) + m
    if block in FRAME:
        return ('TRIGGER', name, None, None, None, None, 'DROPPED', 'OLB frame trigger -> f345 page 0 / template')
    if name.endswith(('KEY-LISTVAL', 'KEY-F4', 'KEY-HELP', 'ON-ERROR', 'WHEN-BUTTON-PRESSED')) or name.startswith('FORM.'):
        why = ('FRM / server texts -> APEX error handling' if 'ON-ERROR' in name else
               'Forms keyboard / LOV guard / calendar / help / frame (NIB) -> f345 page 0 and APEX built-ins')
        return ('TRIGGER', name, None, None, None, None, 'DROPPED', why)
    return ('TRIGGER', name, None, None, None, None, 'DROPPED', 'no business logic')


def sql_lit(v):
    return 'NULL' if v is None else ("'" + str(v).replace("'", "''") + "'")


def main():
    r = rows()
    stats = {}
    for x in r:
        stats[x[6]] = stats.get(x[6], 0) + 1
    lines = ['-- =============================================================================',
             '-- SPSS4140 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS4140/SPSS4140_apex_page_spec.md section 14)',
             '-- Form    : SPSS4140.fmb (أصناف وحاويات طلب التخزين الواردة من الساحة الجمركية)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-05', '-- Version : 1.0 (step 03, package SPSS4140 version 001)',
             '-- Generated by work/SPSS4140/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS4140';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS4140';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS4140', 'SPSS', 'SPSS', 203530, 4140, 4140, 'SPSS4140',",
             "     'SPSS4140', 'HIGH', 'DESIGN', NULL, NULL,",
             "     'أصناف وحاويات طلب التخزين (BA_STRG_REQS query only + BA_STRG_REQ_ITEMS i:d + BA_STRG_CNTNRS i:u:d + 4 functions) - page 4140; package SPSS4140 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS4140', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS4140_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS4140_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS4140', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
