# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS4120 traceability (step 03): every Forms object of forms/SPSS/SPSS4120_fmb.xml -> APEX component.
Writes registry/SPSS4120_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS4120/step03/trace.md
(section 14 of analysis/SPSS4120/SPSS4120_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS4120/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS4120_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P, S = 4120, 412001
FUN = 'FUNCS (page 0 drawer) + DA "<code> EXECUTE-FUNCTION" / "FUNCTION CONFIRMED" + process EXECUTE-FUNCTION'
K = 'SPSS4120.'

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'BA_STRG_REQS'): ('REGION', 'BA_STRG_REQS (Form on BA_STRG_REQS, key ROWID, i:u:d)', P, None, 'MAPPED',
                                'master, single record; query only for REQ_STA_CD 4 / 6'),
    ('BLOCK', 'BA_OWNERSHIPS'): ('REGION', 'BA_OWNERSHIPS (Form on BA_OWNERSHIPS, key ROWID, fetch only, tab CG$M_TAB_1)', P,
                                 K + 'BA_OWNERSHIPS_SAVE_ROW', 'MAPPED', 'newest ownership; saved by SAVE_ROW with the request'),
    ('BLOCK', 'EXT_TRNFR_SHPMTS'): ('REGION', 'EXT_TRNFR_SHPMTS (Form on EXT_TRNFR_SHPMTS, key ROWID, fetch only, tab CG$M_TAB_1)',
                                    P, K + 'EXT_TRNFR_SHPMTS_SAVE_ROW', 'MAPPED', 'tab shown for GOODS_ORIGIN_CD 3'),
    ('BLOCK', 'CG$CTRL'): (None, None, None, None, 'DROPPED', 'Designer canvas control block'),
    ('BLOCK', 'TITLE'): ('REGION', 'BA_STRG_REQS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.KEY-F9'): ('REGION', 'FUNCS (page 0 drawer)', 0, K + 'ADJ_FUNS', 'MAPPED', 'side menu + ADJ_FUNS'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'BA_STRG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', 'page 0 DELETE'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', 'Process form / *_SAVE_ROW', P, None, 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): ('PROCESS', 'EXECUTE-QUERY', P, K + 'PRE_QUERY', 'MAPPED', 'NIB.KEY_EXEQRY'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS / HEADER TITLE', P, None, 'MAPPED',
                                                 'NIB frame + CG$WHEN_NEW_FORM_INSTANCE (lists = shared LOVs)'),
    ('TRIGGER', 'FORM.PRE-FORM'): ('PROCESS', 'BA_STRG_REQS WHEN-CREATE-RECORD / Read Only conditions', P, None, 'MAPPED',
                                   'PU INIT_FORM (REQ_STA_CD never entrable, :GLOBAL resets)'),
    ('TRIGGER', 'BA_STRG_REQS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', 'port name'),
    ('TRIGGER', 'BA_STRG_REQS.PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY', P, K + 'PRE_QUERY', 'MAPPED', ':GLOBAL key -> query'),
    ('TRIGGER', 'BA_STRG_REQS.PRE-INSERT'): ('PROCESS', 'BA_STRG_REQS PRE-INSERT', P, K + 'PRE_INSERT', 'MAPPED',
                                             'number in the fiscal year, owner copy, 18-8-1'),
    ('TRIGGER', 'BA_STRG_REQS.PRE-UPDATE'): ('PROCESS', 'BA_STRG_REQS PRE-UPDATE', P, K + 'PRE_UPDATE', 'MAPPED', '18-8-2'),
    ('TRIGGER', 'BA_STRG_REQS.PRE-DELETE'): ('PROCESS', 'BA_STRG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', '18-8-3'),
    ('TRIGGER', 'BA_STRG_REQS.KEY-DELREC'): ('PROCESS', 'BA_STRG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED',
                                             'TMPLT.KEY_DELETE_RECORD -> page 0 DELETE (confirm on page 0)'),
    ('TRIGGER', 'BA_STRG_REQS.WHEN-NEW-RECORD-INSTANCE'): (
        'PROCESS', 'WHEN-CREATE-RECORD + Read Only conditions + DA GOODS_ORIGIN_CD POST-CHANGE', P,
        K + 'WHEN_CREATE_RECORD / BA_STRG_REQS_IS_READ_ONLY / BA_OWNERSHIPS_IS_READ_ONLY', 'MAPPED',
        'INIT_REQ_REC, tab page 2, block operations by REQ_STA_CD'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM'): (
        'DA', 'STRG_REQ_NBR WHEN-VALIDATE-ITEM + validation STRG_REQ_NBR VALIDATION', P,
        K + 'STRG_REQ_NBR_VALIDATION / STRG_REQ_NBR_VALIDATE_ITEM', 'MAPPED', '18-225; 1 -> EXECUTE_QUERY; > 1 -> 412001'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL'): ('PAGE', 'SPSS4120_SEARCH (412001)', S, None, 'MAPPED',
                                                          'LOV form LOV_BA_STRG_REQS'),
    ('TRIGGER', 'BA_STRG_REQS.REQ_NBR_LOV_BUT.WHEN-BUTTON-PRESSED'): ('PAGE', 'SPSS4120_SEARCH (412001)', S, None, 'MAPPED',
                                                                     'page 0 SEARCH'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'STRG_REQ_DT VALIDATION + DA', P,
                                                                'FORMS_APX.HIJRI_DATE_ERROR', 'MAPPED', 'Hijri date'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM'): (None, None, None, None, 'DROPPED',
                                                           ':GLOBAL.Execute_Query_Now is always 0 in this form'),
    ('TRIGGER', 'BA_STRG_REQS.GOODS_ORIGIN_CD.POST-CHANGE'): ('DA', 'GOODS_ORIGIN_CD POST-CHANGE', P, None, 'MAPPED',
                                                             'tab page 2 visible for 3 (one-line JavaScript)'),
    ('TRIGGER', 'BA_OWNERSHIPS.POST-QUERY'): ('PROCESS', 'BA_OWNERSHIPS POST-QUERY', P, K + 'BA_OWNERSHIPS_POST_QUERY', 'MAPPED',
                                              'names; hidden importer look-up items dropped'),
    ('TRIGGER', 'BA_OWNERSHIPS.PRE-QUERY'): ('PROCESS', 'BA_OWNERSHIPS PRE-QUERY', P, K + 'BA_OWNERSHIPS_PRE_QUERY', 'MAPPED',
                                             'Designer FK criteria of non-table items not needed (no query mode)'),
    ('TRIGGER', 'BA_OWNERSHIPS.PRE-INSERT'): ('PROCESS', 'BA_OWNERSHIPS SAVE_ROW', P, K + 'BA_OWNERSHIPS_SAVE_ROW', 'MAPPED',
                                              'OWN_SEQ, OWNER_STD_NAME, 18-8-4'),
    ('TRIGGER', 'BA_OWNERSHIPS.PRE-UPDATE'): ('PROCESS', 'BA_STRG_REQS PRE-UPDATE', P, K + 'PRE_UPDATE', 'MAPPED',
                                              'owner / purpose copy into the request'),
    ('TRIGGER', 'BA_OWNERSHIPS.KEY-DELREC'): ('PROCESS', 'BA_STRG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED',
                                              'ownership deleted with the request (D3)'),
    ('TRIGGER', 'BA_OWNERSHIPS.WHEN-CREATE-RECORD'): ('PROCESS', 'BA_OWNERSHIPS WHEN-CREATE-RECORD', P,
                                                      K + 'BA_OWNERSHIPS_CREATE_RECORD / BA_OWNERSHIPS_IS_READ_ONLY', 'MAPPED',
                                                      'INIT_OWNER_REC'),
    ('TRIGGER', 'BA_OWNERSHIPS.WHEN-NEW-RECORD-INSTANCE'): ('ITEM', 'Read Only conditions of the ownership items', P,
                                                            K + 'BA_OWNERSHIPS_IS_READ_ONLY', 'MAPPED', 'INIT_OWNER_REC'),
    ('TRIGGER', 'BA_OWNERSHIPS.OWN_SEQ.KEY-NEXT-ITEM'): (None, None, None, None, 'DROPPED', 're-query of the shown ownership'),
    ('TRIGGER', 'BA_OWNERSHIPS.DIRECTION_CD.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'DIRECTION_CD VALIDATION + DA', P,
                                                                  K + 'DIRECTION_CD_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_OWNERSHIPS.OWN_DT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'OWN_DT VALIDATION + DA', P,
                                                            'FORMS_APX.HIJRI_DATE_ERROR', 'MAPPED', ''),
    ('TRIGGER', 'BA_OWNERSHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'NTLY_CTRY_CD VALIDATION + DAs', P,
                                                                  K + 'NTLY_CTRY_CD_VALIDATION / NTLY_CTRY_CD_VALIDATE_ITEM',
                                                                  'MAPPED', '18-204; IMPR_NBR lock'),
    ('TRIGGER', 'BA_OWNERSHIPS.NTLY_CTRY_CD.KEY-LISTVAL'): ('ITEM', 'P4120_NTLY_CTRY_CD (Popup LOV LOV_COUNTRIES)', P, None,
                                                           'MAPPED', 'CALL_CTRY_LOV'),
    ('TRIGGER', 'BA_OWNERSHIPS.IMPR_NBR.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'IMPR_NBR VALIDATION + DAs', P,
                                                              K + 'IMPR_NBR_VALIDATION / IMPR_NBR_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                              '18-220; OWNER_NAME lock / required'),
    ('TRIGGER', 'BA_OWNERSHIPS.IMPR_NBR.KEY-LISTVAL'): ('ITEM', 'P4120_IMPR_NBR (Popup LOV LOV_IMPR)', P, None, 'MAPPED',
                                                       'LOV form LOV_IMPR'),
    ('TRIGGER', 'BA_OWNERSHIPS.BUS_ID_TYPE_CD.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BUS_ID_TYPE_CD VALIDATION + DA', P,
                                                                    K + 'BUS_ID_TYPE_CD_VALIDATION / _VALIDATE_ITEM', 'MAPPED', ''),
    ('TRIGGER', 'BA_OWNERSHIPS.BUS_ID_TYPE_CD.KEY-LISTVAL'): ('ITEM', 'P4120_BUS_ID_TYPE_CD (Popup LOV LOV_BUS_ID_TYPES)', P,
                                                             'LOV_APX.LOV_BUS_ID_TYPES', 'MAPPED', 'LOV form LOV_BUS_ID'),
    ('TRIGGER', 'BA_OWNERSHIPS.BLUID_CD.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BLUID_CD VALIDATION + DA', P,
                                                              K + 'BLUID_CD_VALIDATION / BLUID_CD_WHEN_VALIDATE_ITEM', 'MAPPED', ''),
    ('TRIGGER', 'BA_OWNERSHIPS.BLUID_CD.KEY-LISTVAL'): ('ITEM', 'P4120_BLUID_CD (Popup LOV LOV_BA_BUILDING)', P,
                                                       'LOV_APX.LOV_BA_BUILDING', 'MAPPED', 'LOV form LOV_BA_BUILDING'),
    ('TRIGGER', 'BA_OWNERSHIPS.WHSE_CD2.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'WHSE_CD2 VALIDATION + DA', P,
                                                              K + 'WHSE_CD2_VALIDATION / WHSE_CD2_WHEN_VALIDATE_ITEM', 'MAPPED', ''),
    ('TRIGGER', 'BA_OWNERSHIPS.WHSE_CD2.KEY-LISTVAL'): ('ITEM', 'P4120_WHSE_CD2 (Popup LOV LOV_BA_WHOUSE)', P,
                                                       'LOV_APX.LOV_BA_WHOUSE', 'MAPPED', 'LOV form LOV_BA_WHOUSE'),
    ('TRIGGER', 'BA_OWNERSHIPS.OWN_TRNFR_REF_DT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'OWN_TRNFR_REF_DT VALIDATION + DA', P,
                                                                      'FORMS_APX.HIJRI_DATE_ERROR', 'MAPPED', ''),
    ('TRIGGER', 'BA_OWNERSHIPS.STRG_REQ_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                 'hidden key copied from the request'),
    ('TRIGGER', 'EXT_TRNFR_SHPMTS.POST-QUERY'): ('PROCESS', 'EXT_TRNFR_SHPMTS POST-QUERY', P, K + 'EXT_TRNFR_SHPMTS_POST_QUERY',
                                                 'MAPPED', 'source port name'),
    ('TRIGGER', 'EXT_TRNFR_SHPMTS.PRE-QUERY'): ('PROCESS', 'EXT_TRNFR_SHPMTS PRE-QUERY', P, K + 'EXT_TRNFR_SHPMTS_PRE_QUERY',
                                                'MAPPED', 'relation key'),
    ('TRIGGER', 'EXT_TRNFR_SHPMTS.PRE-INSERT'): ('PROCESS', 'EXT_TRNFR_SHPMTS SAVE_ROW', P, K + 'EXT_TRNFR_SHPMTS_SAVE_ROW',
                                                 'MAPPED', 'SHPMT_SEQ (CGSP derive), destination port'),
    ('TRIGGER', 'EXT_TRNFR_SHPMTS.KEY-DELREC'): ('PROCESS', 'BA_STRG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED',
                                                 'CGRI$CHK_EXT_TRNFR_SHPMTS; deleted with the request (D3)'),
    ('TRIGGER', 'EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD.WHEN-VALIDATE-ITEM'): (
        'VALIDATION', 'SRCE_SAUDI_PORT_CD VALIDATION + DA', P, K + 'SRCE_SAUDI_PORT_CD_VALIDATION / SRCE_SAUDI_PORT_VALIDATE_ITEM',
        'MAPPED', ''),
    ('TRIGGER', 'EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD.KEY-LISTVAL'): ('ITEM', 'P4120_SRCE_SAUDI_PORT_CD (Popup LOV LOV_SD_PORTS)',
                                                                    P, None, 'MAPPED', 'LOV form PORTS_LOV (D1)'),
    ('TRIGGER', 'EXT_TRNFR_SHPMTS.ORIGINAL_MFST_DT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'ORIGINAL_MFST_DT VALIDATION + DA', P,
                                                                         'FORMS_APX.HIJRI_DATE_ERROR', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): ('PROCESS', 'EXECUTE-FUNCTION', P, K + 'EXEC_FUNS / CALL_FUNCTION', 'MAPPED', FUN),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('DA', 'FUNCTION CONFIRMED', P, K + 'CALL_FUNCTION', 'MAPPED', 'TMPLT dispatch'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): ('PROCESS', 'ADJ_FUNS', P, K + 'ADJ_FUNS', 'MAPPED', 'allow-list P4120_ADJ_FUNS'),
    ('PROGRAM_UNIT', 'OPEN_IN_ITEMS'): ('DA', 'FUNCTION CONFIRMED', P, K + 'CALL_FUNCTION', 'MAPPED',
                                        'P_PORT_CD, P_REQ_NBR, P_REQ_DT of the module'),
    ('PROGRAM_UNIT', 'INIT_FORM'): ('ITEM', 'Read Only conditions', P, None, 'MAPPED', 'REQ_STA_CD Display Only'),
    ('PROGRAM_UNIT', 'CALL_CTRY_LOV'): ('LOV', 'LOV_COUNTRIES', None, 'LOV_APX.LOV_COUNTRIES', 'MAPPED', 'reused (SPSS1100)'),
    ('PROGRAM_UNIT', 'INIT_REQ_REC'): ('PROCESS', 'WHEN-CREATE-RECORD', P, K + 'WHEN_CREATE_RECORD', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'ENABLE_REQ_NBR'): ('ITEM', 'Read Only conditions', P, None, 'MAPPED', 'not called in the form'),
    ('PROGRAM_UNIT', 'ENABLE_BUTTONS'): ('ITEM', 'Read Only conditions', P, K + 'BA_OWNERSHIPS_IS_READ_ONLY', 'MAPPED',
                                         'LOV buttons = Popup LOV items'),
    ('PROGRAM_UNIT', 'SHOW_STG_REQ_LOV'): ('PAGE', 'SPSS4120_SEARCH (412001)', S, None, 'MAPPED', 'LOV form LOV_BA_STRG_REQS'),
    ('PROGRAM_UNIT', 'INIT_OWNER_REC'): ('PROCESS', 'BA_OWNERSHIPS WHEN-CREATE-RECORD', P,
                                         K + 'BA_OWNERSHIPS_CREATE_RECORD / BA_OWNERSHIPS_IS_READ_ONLY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS, LOV_BA_DIRECTION_TYPES, '
                                                      'LOV_EXT_SHPMT_TRNFR_REASONS', None, 'LOV_APX.REFERENCE_CODES',
                                                      'MAPPED', 'CG_REF_CODES lists'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQS_BASR_SDP'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_OWNERSHIPS_BOW_CTR'): ('PROCESS', 'BA_OWNERSHIPS POST-QUERY', P, K + 'BA_OWNERSHIPS_POST_QUERY',
                                                         'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_OWNERSHIPS_BOW_BW_'): ('PROCESS', 'BA_OWNERSHIPS POST-QUERY', P, K + 'BA_OWNERSHIPS_POST_QUERY',
                                                         'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_OWNERSHIPS_BOW_BIT'): ('PROCESS', 'BA_OWNERSHIPS POST-QUERY', P, K + 'BA_OWNERSHIPS_POST_QUERY',
                                                         'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_OWNERSHIPS_BOW_CTR'): ('VALIDATION', 'NTLY_CTRY_CD VALIDATION', P, K + 'NTLY_CTRY_CD_VALIDATION',
                                                         'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_OWNERSHIPS_BOW_IMP'): ('VALIDATION', 'IMPR_NBR VALIDATION', P, K + 'IMPR_NBR_VALIDATION',
                                                         'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_OWNERSHIPS_BOW_BIT'): ('VALIDATION', 'BUS_ID_TYPE_CD VALIDATION', P,
                                                         K + 'BUS_ID_TYPE_CD_VALIDATION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_OWNERSHIPS_BOW_BW_'): ('VALIDATION', 'WHSE_CD2 VALIDATION', P, K + 'WHSE_CD2_VALIDATION',
                                                         'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_EXT_TRNFR_SHPMTS_TS_S'): ('PROCESS', 'EXT_TRNFR_SHPMTS POST-QUERY', P,
                                                         K + 'EXT_TRNFR_SHPMTS_POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$CHK_EXT_TRNFR_SHPMTS_TS_S'): ('VALIDATION', 'SRCE_SAUDI_PORT_CD VALIDATION', P,
                                                         K + 'SRCE_SAUDI_PORT_CD_VALIDATION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGSP$DERIVE_EXT_TRNFR_SHPMTS_S'): ('PROCESS', 'EXT_TRNFR_SHPMTS SAVE_ROW', P,
                                                         K + 'EXT_TRNFR_SHPMTS_SAVE_ROW', 'MAPPED', 'SHPMT_SEQ = MAX + 1'),
    ('PROGRAM_UNIT', 'CGRI$CHK_BA_STRG_REQS'): ('PROCESS', 'BA_STRG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGRI$CHK_EXT_TRNFR_SHPMTS'): ('PROCESS', 'BA_STRG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGSF$CLRLU_BA_OWNERSHIPS_BOW_C'): ('DA', 'NTLY_CTRY_CD WHEN-VALIDATE-ITEM', P,
                                                         K + 'NTLY_CTRY_CD_VALIDATE_ITEM', 'MAPPED', 'name cleared'),
    ('PROGRAM_UNIT', 'CGSF$CLRLU_BA_OWNERSHIPS_BOW_B'): ('DA', 'BUS_ID_TYPE_CD WHEN-VALIDATE-ITEM', P,
                                                         K + 'BUS_ID_TYPE_CD_VALIDATE_ITEM', 'MAPPED', 'name cleared'),
}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'CGTE$CHECK_CONSTRAINT_VIO', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT',
           'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV',
           'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'BA_STRG_REQS.%s' % n: 'P4120_%s' % n for n in (
    'PORT_CD', 'L_SDP_PORT_NAME', 'REQ_STA_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT', 'GOODS_ORIGIN_CD', 'STRG_REQ_RMRKS',
    'TOT_CNTNRS_QTY', 'STRG_DIRECTION_CD', 'OWNER_NAME')}
ITEM_MAP['BA_STRG_REQS.REQ_NBR_LOV_BUT'] = 'page 0 SEARCH (page 412001)'
ITEM_MAP.update({'BA_OWNERSHIPS.%s' % n: 'P4120_%s' % n for n in (
    'OWN_SEQ', 'DIRECTION_CD', 'OWN_DT', 'NTLY_CTRY_CD', 'L_CTRY_CRTY_ARBC_NAME', 'IMPR_NBR', 'BUS_ID_TYPE_CD',
    'L_BIT_BUS_ID_TYPE_NAME', 'ID_NBR', 'ID_SUB', 'OWNER_ADDRESS', 'OWNER_TEL', 'BLUID_CD', 'BLDG_NAME', 'WHSE_CD2',
    'WHSE_NAME', 'OWN_TRNFR_REF_NBR', 'OWN_TRNFR_REF_DT', 'OWN_TRNFR_RMRKS')})
ITEM_MAP['BA_OWNERSHIPS.OWNER_NAME'] = 'P4120_OWNERSHIPS_OWNER_NAME'
for n, it in (('NTLY_CTRY_CD2', 'NTLY_CTRY_CD'), ('IMPR_NBR2', 'IMPR_NBR'), ('BUS_ID_TYPE_CD2', 'BUS_ID_TYPE_CD'),
              ('BLUID_CD2', 'BLUID_CD'), ('WHSE_CD22', 'WHSE_CD2'), ('OWN_SEQ2', 'OWN_SEQ')):
    ITEM_MAP['BA_OWNERSHIPS.' + n] = 'P4120_%s (LOV button -> Popup LOV)' % it
for n in ('OWNER_STD_NAME', 'PORT_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT'):
    ITEM_MAP['BA_OWNERSHIPS.' + n] = 'SPSS4120.BA_OWNERSHIPS_SAVE_ROW (set from the request / STR.StrFormat)'
ITEM_MAP.update({'EXT_TRNFR_SHPMTS.%s' % n: 'P4120_%s' % n for n in (
    'SRCE_SAUDI_PORT_CD', 'SDP_PORT_NAME2', 'TRNFR_REASON_CD', 'ORGINAL_MFST_NBR', 'ORIGINAL_MFST_DT', 'ORGINAL_BL_NBR',
    'SHPMT_GNRL_DESCRPTN', 'REMARKS')})
ITEM_MAP['EXT_TRNFR_SHPMTS.OWNER_NAME'] = 'P4120_TRNFR_SHPMTS_OWNER_NAME'
ITEM_MAP['EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD2'] = 'P4120_SRCE_SAUDI_PORT_CD (LOV button -> Popup LOV)'
for n in ('SHPMT_STA_CD', 'SHPMT_SEQ', 'DEST_SAUDI_PORT_CD', 'BA_PORT_CD', 'BA_STRG_REQ_DT', 'BA_STRG_REQ_NBR'):
    ITEM_MAP['EXT_TRNFR_SHPMTS.' + n] = 'SPSS4120.EXT_TRNFR_SHPMTS_SAVE_ROW (set on insert)'
PARAMS = {'P_CURR_PORT_CD': ('APP_ITEM', 'P_CURR_PORT_CD'), 'P_MODULE_ID': ('ITEM', 'P4120_MODULE_ID')}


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
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer LOV never shown (KEY-LISTVAL guard only)'))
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
             '-- SPSS4120 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS4120/SPSS4120_apex_page_spec.md section 14)',
             '-- Form    : SPSS4120.fmb (طلبات التخزين في منطقة الإيداع)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-02', '-- Version : 1.0 (step 03, package SPSS4120 version 001)',
             '-- Generated by work/SPSS4120/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS4120';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS4120';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS4120', 'SPSS', 'SPSS', 203530, 4120, 412001, 'SPSS4120',",
             "     'SPSS4120', 'MEDIUM', 'DESIGN', NULL, NULL,",
             "     'طلبات التخزين (BA_STRG_REQS + BA_OWNERSHIPS + EXT_TRNFR_SHPMTS) - pages 4120, 412001; package SPSS4120 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS4120', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS4120_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS4120_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS4120', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
