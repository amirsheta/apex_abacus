# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS4200 traceability (step 03): every Forms object of forms/SPSS/SPSS4200_fmb.xml -> APEX component.
Writes registry/SPSS4200_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS4200/step03/trace.md
(section 14 of analysis/SPSS4200/SPSS4200_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS4200/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS4200_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P, S = 4200, 420001
K = 'SPSS4200.'
SAVE_R = 'BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data'
SAVE_I = 'BA_STRG_REQ_ITEM2 SAVE_ROW'
FUN = 'custom-event DAs "<CODE> EXECUTE-FUNCTION" + process EXECUTE-FUNCTION'
N = None

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'BA_REPKG_REQS'): ('REGION', 'BA_REPKG_REQS (Form on BA_REPKG_REQS, key ROWID, i:u:d)', P, N, 'MAPPED',
                                 'master, single record'),
    ('BLOCK', 'BA_STRG_REQ_ITEM2'): ('REGION', 'BA_STRG_REQ_ITEM2 (Form on BA_STRG_REQ_ITEMS, fetch only, Region Display Selector)',
                                     P, K + 'BA_STRG_REQ_ITEM2_SAVE_ROW', 'MAPPED', 'item chosen by STRD_ITEM_SEQ (spec D3)'),
    ('BLOCK', 'BA_RPKG_RSLTD_ITEMS'): ('REGION', 'BA_RPKG_RSLTD_ITEMS (editable IG i:u:d, Region Display Selector)', P,
                                       K + 'BA_RPKG_RSLTD_ITEMS_SAVE_ROW', 'MAPPED', '3 rows; balances moved by the row save (D2)'),
    ('BLOCK', 'TITLE'): ('REGION', 'BA_REPKG_REQS_HERO', P, N, 'MAPPED', 'OLB title bar -> f345 hero (P0_MODULE_NAME)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, N, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, N, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (N, N, N, N, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS / ADJ_FUNS / HEADER TITLE', P, K + 'ADJ_FUNS', 'MAPPED',
                                                 'module id, side-menu allow-list'),
    ('TRIGGER', 'FORM.PRE-FORM'): ('COMPUTATION', 'P4200_HIJRI_DATE_FORMAT', P, N, 'MAPPED', 'date format; NIB frame dropped'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'BA_REPKG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', 'page 0 DELETE'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', 'Process form / ' + SAVE_R, P, N, 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): ('PROCESS', 'EXECUTE-QUERY', P, K + 'PRE_QUERY', 'MAPPED', 'REPKG_REQ_NBR typed on a new record'),
    ('TRIGGER', 'FORM.KEY-ENTQRY'): ('PAGE', 'page 420001 (search)', S, N, 'MAPPED', 'page 0 SEARCH'),
    # ---- BA_REPKG_REQS
    ('TRIGGER', 'BA_REPKG_REQS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', 'port name, storage request values'),
    ('TRIGGER', 'BA_REPKG_REQS.PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY', P, K + 'PRE_QUERY', 'MAPPED', 'newest request of the number'),
    ('TRIGGER', 'BA_REPKG_REQS.KEY-DELREC'): ('PROCESS', 'BA_REPKG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED',
                                              'CGRI$CHK_BA_REPKG_REQS (attached items)'),
    ('TRIGGER', 'BA_REPKG_REQS.POST-INSERT'): ('PROCESS', 'P0_PAGE_PK', P, K + 'REQUEST_PAGE_PK', 'MAPPED',
                                               'the record stays current; item attach after the first save (spec D5)'),
    ('TRIGGER', 'BA_REPKG_REQS.PRE-DELETE'): ('PROCESS', 'BA_REPKG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', 'activity 18-10-3'),
    ('TRIGGER', 'BA_REPKG_REQS.PRE-INSERT'): ('PROCESS', 'BA_REPKG_REQS PRE-INSERT', P, K + 'PRE_INSERT', 'MAPPED',
                                              'fiscal-year number, activity 18-10-1 (spec D7)'),
    ('TRIGGER', 'BA_REPKG_REQS.PRE-UPDATE'): ('PROCESS', 'BA_REPKG_REQS PRE-UPDATE', P, K + 'PRE_UPDATE', 'MAPPED', 'activity 18-10-2'),
    ('TRIGGER', 'BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE'): ('PROCESS', 'WHEN-CREATE-RECORD + read-only conditions', P,
                                                           K + 'WHEN_CREATE_RECORD / BA_REPKG_REQS_IS_READ_ONLY', 'MAPPED',
                                                           'port of the user (spec D11), SET_REPKG_ORDER_STATUS, exit items'),
    ('TRIGGER', 'BA_REPKG_REQS.PORT_CD.KEY-LISTVAL'): ('LOV', 'LOV_SD_PORTS (Popup LOV + Additional Output)', N,
                                                      'LOV_APX.LOV_SD_PORTS', 'MAPPED', ''),
    ('TRIGGER', 'BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'PORT_CD VALIDATION', P, K + 'PORT_CD_VALIDATION',
                                                             'MAPPED', '18-200; name = Additional Output'),
    ('TRIGGER', 'BA_REPKG_REQS.REPKG_REQ_NBR.KEY-LISTVAL'): ('PAGE', 'page 420001 (LOV form LOV_BA_REPKG_REQS)', S, N, 'MAPPED', 'spec D4'),
    ('TRIGGER', 'BA_REPKG_REQS.REPKG_LOV_BUT.WHEN-BUTTON-PRESSED'): ('PAGE', 'page 420001 (page 0 SEARCH)', S, N, 'MAPPED', 'spec D4'),
    ('TRIGGER', 'BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', 'DA "REPKG_REQ_NBR WHEN-VALIDATE-ITEM" + validation "REPKG_REQ_NBR VALIDATION"', P,
        K + 'REPKG_REQ_NBR_VALIDATE_ITEM / REPKG_REQ_NBR_VALIDATION', 'MAPPED', '18-285; 1 -> EXECUTE_QUERY; more -> search'),
    ('TRIGGER', 'BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', 'DA "REPKG_REQ_DT WHEN-VALIDATE-ITEM" + validation "REPKG_REQ_DT VALIDATION"', P,
        K + 'REPKG_REQ_DT_VALIDATION', 'MAPPED', 'Hijri, 18-290, 18-300'),
    ('TRIGGER', 'BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE'): ('PROCESS', 'WHEN-CREATE-RECORD / EXECUTE-QUERY', P,
                                                                      K + 'WHEN_CREATE_RECORD', 'MAPPED', 'today; query of the typed number'),
    ('TRIGGER', 'BA_REPKG_REQS.PRESENT_TO_CUSTOMS.WHEN-BUTTON-PRESSED'): (N, N, N, N, 'DROPPED', 'hidden button = function TRNFR2REVIEW (spec D1)'),
    ('TRIGGER', 'BA_REPKG_REQS.REJECT.WHEN-BUTTON-PRESSED'): (N, N, N, N, 'DROPPED', 'hidden button = function REJECT_REQ (spec D1)'),
    ('TRIGGER', 'BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED'): (N, N, N, N, 'DROPPED', 'hidden button = function ACCEPT_REQ (spec D1)'),
    ('TRIGGER', 'BA_REPKG_REQS.CORRECT.WHEN-BUTTON-PRESSED'): (N, N, N, N, 'DROPPED', 'hidden button = function CRRCT_REQ (spec D1)'),
    ('TRIGGER', 'BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS.WHEN-BUTTON-PRESSED'): (N, N, N, N, 'DROPPED', 'hidden button = function DEL_ALL (spec D1)'),
    ('TRIGGER', 'BA_REPKG_REQS.STRG_REQ_NBR.KEY-LISTVAL'): ('LOV', 'SPSS4200_STORAGE_REQUESTS (Popup LOV + Additional Outputs)', N,
                                                           'LOV_APX.LOV_BA_STRG_REQS', 'MAPPED', 'LOV form LOV_BA_STRG_REQS, status 4'),
    ('TRIGGER', 'BA_REPKG_REQS.STRG_LOV_BUT.WHEN-BUTTON-PRESSED'): ('LOV', 'SPSS4200_STORAGE_REQUESTS', N,
                                                                   'LOV_APX.LOV_BA_STRG_REQS', 'MAPPED', 'Popup LOV button'),
    ('TRIGGER', 'BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', 'DA "STRG_REQ_NBR WHEN-VALIDATE-ITEM" + validation "STRG_REQ_NBR VALIDATION"', P,
        K + 'STRG_REQ_NBR_VALIDATION', 'MAPPED', '18-305 / 18-310 / 18-300 / transhipment'),
    ('TRIGGER', 'BA_REPKG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'STRG_REQ_NBR VALIDATION', P,
                                                                 K + 'STRG_REQ_NBR_VALIDATION', 'MAPPED', 'date set by the Popup LOV'),
    # ---- BA_STRG_REQ_ITEM2
    ('TRIGGER', 'BA_STRG_REQ_ITEM2.POST-QUERY'): ('PROCESS', 'BA_STRG_REQ_ITEM2 POST-QUERY / SAVE_ROW', P,
                                                  K + 'BA_STRG_REQ_ITEM2_POST_QUERY / BA_STRG_REQ_ITEM2_SAVE_ROW', 'MAPPED',
                                                  'type name; 18-340; attach (spec D10)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEM2.PRE-QUERY'): ('PROCESS', 'BA_STRG_REQ_ITEM2 PRE-QUERY', P, K + 'BA_STRG_REQ_ITEM2_PRE_QUERY',
                                                 'MAPPED', 'chosen item or the first attached one'),
    ('TRIGGER', 'BA_STRG_REQ_ITEM2.PRE-UPDATE'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEM2_SAVE_ROW', 'MAPPED',
                                                  'detach an item without results'),
    ('TRIGGER', 'BA_STRG_REQ_ITEM2.WHEN-NEW-RECORD-INSTANCE'): (N, N, N, N, 'DROPPED', 'ENABLE_STRD_ITEM: item chosen by the Popup LOV'),
    ('TRIGGER', 'BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.KEY-LISTVAL'): ('LOV', 'SPSS4200_STORAGE_ITEMS (Popup LOV)', N,
                                                                'LOV_APX.LOV_BA_STRG_ITEMS', 'MAPPED', 'LOV form LOV_BA_STRG_ITEMS'),
    ('TRIGGER', 'BA_STRG_REQ_ITEM2.STRD_ITEM_LOV.WHEN-BUTTON-PRESSED'): ('LOV', 'SPSS4200_STORAGE_ITEMS', N,
                                                                        'LOV_APX.LOV_BA_STRG_ITEMS', 'MAPPED', 'Popup LOV button'),
    ('TRIGGER', 'BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM'): ('DYNAMIC_ACTION', 'STRD_ITEM_SEQ WHEN-VALIDATE-ITEM', P,
                                                                       K + 'STRD_ITEM_SEQ_VALIDATION', 'MAPPED', '18-345 + submit ITEM_QUERY'),
    ('TRIGGER', 'BA_STRG_REQ_ITEM2.GDS_DESC.WHEN-NEW-ITEM-INSTANCE'): ('DYNAMIC_ACTION', 'STRD_ITEM_SEQ WHEN-VALIDATE-ITEM', P, N,
                                                                      'MAPPED', 'EXECUTE_QUERY of the item = submit ITEM_QUERY (D3)'),
    # ---- BA_RPKG_RSLTD_ITEMS
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.POST-QUERY'): ('REGION', 'BA_RPKG_RSLTD_ITEMS query (outer join PKG_TYPES)', P, N, 'MAPPED', ''),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.PRE-INSERT'): ('PROCESS', SAVE_R, P, K + 'BA_RPKG_RSLTD_ITEMS_SAVE_ROW', 'MAPPED',
                                                    'sequence, result balances'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.KEY-DELREC'): ('PROCESS', SAVE_R + ' / ' + SAVE_I, P, K + 'BA_RPKG_RSLTD_ITEMS_SAVE_ROW', 'MAPPED',
                                                    'grid row delete, item detached without results (D10)'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.KEY-CLRBLK'): (N, N, N, N, 'DROPPED', 'grid Reset / page reload'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.KEY-CLRREC'): (N, N, N, N, 'DROPPED', 'grid Reset / page reload'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.WHEN-NEW-BLOCK-INSTANCE'): ('CONDITION', 'grid columns read only', P,
                                                                K + 'BA_RPKG_RSLTD_ITEMS_READ_ONLY', 'MAPPED', '18-7, transhipment BL (D12)'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE'): ('CONDITION', 'grid columns read only per row + default', P,
                                                                 K + 'BA_RPKG_RSLTD_ITEMS_READ_ONLY', 'MAPPED',
                                                                 'EDI_STA_CD 4, exit items; RSLTD_ITEM_DESC default P4200_GDS_DESC'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.WHEN-REMOVE-RECORD'): ('PROCESS', SAVE_R, P, K + 'BA_RPKG_RSLTD_ITEMS_SAVE_ROW', 'MAPPED',
                                                            'balances back (D2)'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.WHEN-VALIDATE-RECORD'): ('PROCESS', SAVE_R, P, K + 'BA_RPKG_RSLTD_ITEMS_SAVE_ROW', 'MAPPED',
                                                              'balance arithmetic (D2)'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.RPKG_QTY.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', 'DA "BA_RPKG_RSLTD_ITEMS RPKG_QTY WHEN-VALIDATE-ITEM" + validation "BA_RPKG_RSLTD_ITEMS RPKG_QTY VALIDATION"',
        P, K + 'RPKG_QTY_WHEN_VALIDATE_ITEM / RPKG_QTY_VALIDATION', 'MAPPED', '18-315 / 18-320'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.KEY-LISTVAL'): ('LOV', 'LOV_PKG_TYPES (grid Popup LOV + Additional Output)', N,
                                                                'LOV_APX.LOV_PKG_TYPES', 'MAPPED', ''),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD2.WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_PKG_TYPES', N, 'LOV_APX.LOV_PKG_TYPES',
                                                                         'MAPPED', 'Popup LOV button'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BA_RPKG_RSLTD_ITEMS PKG_TYPE_CD VALIDATION', P,
                                                                       K + 'PKG_TYPE_CD_VALIDATION', 'MAPPED', '18-325'),
    ('TRIGGER', 'BA_RPKG_RSLTD_ITEMS.RPKG_WGT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BA_RPKG_RSLTD_ITEMS RPKG_WGT VALIDATION', P,
                                                                    K + 'RPKG_WGT_VALIDATION', 'MAPPED', '18-330 / 18-335 / 18-6'),
    # ---- program units
    ('PROGRAM_UNIT', 'CGTE$CHECK_CONSTRAINT_VIO'): (N, N, N, N, 'DROPPED', 'generic constraint texts -> FORMS_APX error handler'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_REQUEST_STATUS; GOODS_ORIGIN / STRG_DIRECTION meanings', N,
                                                      'LOV_APX.REFERENCE_CODES', 'MAPPED', 'list items'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_REPKG_REQS_REPRQ_S'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', 'port name'),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_REPKG_REQS_REPRQ_S'): ('VALIDATION', 'PORT_CD VALIDATION', P, K + 'PORT_CD_VALIDATION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_REPKG_REQS_REPRQ_B'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', 'storage request values'),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_REPKG_REQS_REPRQ_B'): ('VALIDATION', 'STRG_REQ_NBR VALIDATION', P, K + 'STRG_REQ_NBR_VALIDATION',
                                                         'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEM2_SRI'): ('PROCESS', 'BA_STRG_REQ_ITEM2 POST-QUERY', P,
                                                         K + 'BA_STRG_REQ_ITEM2_POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R'): ('REGION', 'BA_RPKG_RSLTD_ITEMS query', P, N, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_RPKG_RSLTD_ITEMS_R'): ('VALIDATION', 'BA_RPKG_RSLTD_ITEMS PKG_TYPE_CD VALIDATION', P,
                                                         K + 'PKG_TYPE_CD_VALIDATION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGRI$CHK_BA_REPKG_REQS'): ('PROCESS', 'BA_REPKG_REQS PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGRI$CHK_BA_RPKG_RSLTD_ITEMS'): ('PROCESS', SAVE_R, P, K + 'BA_RPKG_RSLTD_ITEMS_SAVE_ROW', 'MAPPED', 'OTI_RRI_FK'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): ('DYNAMIC_ACTION', FUN, P, K + 'CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS', 'MAPPED', '8 functions'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): ('PROCESS', 'ADJ_FUNS', P, K + 'ADJ_FUNS', 'MAPPED', 'allow-list + run-time check'),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('DYNAMIC_ACTION', FUN, P, N, 'MAPPED', 'TMPLT dispatch -> page 0 FUNCS custom events'),
    ('PROGRAM_UNIT', 'ACCEPT_REQ'): ('PROCESS', 'EXECUTE-FUNCTION', P, K + 'EXEC_FUNS', 'MAPPED', 'remaining balances booked (D8)'),
    ('PROGRAM_UNIT', 'DEL_ALL_ITEMS_PROC'): ('PROCESS', 'EXECUTE-FUNCTION', P, K + 'EXEC_FUNS', 'MAPPED', 'DEL_ALL (D9)'),
    ('PROGRAM_UNIT', 'SET_REPKG_ORDER_STATUS'): ('CONDITION', 'read-only conditions', P,
                                                 K + 'BA_REPKG_REQS_IS_READ_ONLY / BA_RPKG_RSLTD_ITEMS_READ_ONLY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'MAKE_ITEMS_REQUIRED'): ('VALIDATION', 'REQUIRED validations', P, N, 'MAPPED', ''),
    ('PROGRAM_UNIT', 'ENABLE_STRG_REQ'): ('CONDITION', 'P4200_STRG_REQ_NBR read only on a queried request', P, N, 'MAPPED', ''),
    ('PROGRAM_UNIT', 'ENABLE_REPKG_REQ'): ('CONDITION', 'P4200_REPKG_REQ_NBR / DT read only on a queried request', P, N, 'MAPPED', ''),
    ('PROGRAM_UNIT', 'ENABLE_STRD_ITEM'): (N, N, N, N, 'DROPPED', 'item always chosen by the Popup LOV'),
    ('PROGRAM_UNIT', 'CALL_STRG_REQ_NBR_LOV'): ('LOV', 'SPSS4200_STORAGE_REQUESTS', N, 'LOV_APX.LOV_BA_STRG_REQS', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CALL_REPKG_REQ_NBR_LOV'): ('PAGE', 'page 420001', S, N, 'MAPPED', 'search page'),
    ('PROGRAM_UNIT', 'CALL_STRD_ITEM_LOV'): ('LOV', 'SPSS4200_STORAGE_ITEMS', N, 'LOV_APX.LOV_BA_STRG_ITEMS', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'SHOW_BUTTONS'): (N, N, N, N, 'DROPPED', 'never called; buttons hidden (D1)'),
}
for _n in ('CGFK$CHK_BA_STRG_REQ_ITEM2_SRI', 'CGFK$CHK_BA_STRG_REQ_ITEM2_2', 'CGFK$CHK_BA_STRG_REQ_ITEM2_3',
           'CGFK$CHK_BA_STRG_REQ_ITEM2_4', 'CGFK$CHK_BA_STRG_REQ_ITEM2_5', 'CGFK$CHK_BA_STRG_REQ_ITEM2_6',
           'CGFK$CHK_BA_RPKG_RSLTD_ITEM2', 'CGUV$CHK_REPRQ_PK', 'CGUV$CHK_SRI_PK', 'CGUV$CHK_RRI_PK'):
    MAP[('PROGRAM_UNIT', _n)] = (N, N, N, N, 'DROPPED', 'key / FK check of a column never entered here (keys set by the server)')
MAP[('PROGRAM_UNIT', 'CGSP$DERIVE_BA_RPKG_RSLTD_ITEM')] = ('PROCESS', SAVE_R, P, K + 'BA_RPKG_RSLTD_ITEMS_SAVE_ROW', 'MAPPED',
                                                           'RSLTD_ITEM_SEQ')
MAP[('PROGRAM_UNIT', 'PRINT_REPORT')] = ('DYNAMIC_ACTION', FUN, P, K + 'CALL_FUNCTION', 'MAPPED', 'PRINT_REQ ARD link (D6)')
LOVROW = {
    'CGFK$BA_REPKG_REQS_PORT_CD': ('LOV', 'LOV_SD_PORTS', N, 'LOV_APX.LOV_SD_PORTS', 'MAPPED'),
    'CGFK$BA_RPKG_RSLTD_ITEMS_PKG_T': ('LOV', 'LOV_PKG_TYPES', N, 'LOV_APX.LOV_PKG_TYPES', 'MAPPED'),
}
LOVMAP = {'CGFK$BA_REPKG_REQS_PORT_CD': 'Popup LOV page item P4200_PORT_CD',
          'CGFK$BA_RPKG_RSLTD_ITEMS_PKG_T': 'Popup LOV grid column PKG_TYPE_CD'}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'TERMINATE_FUN', 'CHECK_TIMEOUT',
           'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV',
           'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'BA_REPKG_REQS.%s' % n: 'P4200_%s' % n for n in (
    'PORT_CD', 'L_SDP_PORT_NAME', 'REQ_STA_CD', 'REPKG_REQ_NBR', 'REPKG_REQ_DT', 'STRG_REQ_NBR', 'STRG_REQ_DT', 'OWNER_NAME',
    'REPKG_RMRKS')}
ITEM_MAP['BA_REPKG_REQS.GOODS_ORIGIN_CD'] = 'P4200_GOODS_ORIGIN (meaning)'
ITEM_MAP['BA_REPKG_REQS.STRG_DIRECTION_CD'] = 'P4200_STRG_DIRECTION (meaning)'
ITEM_MAP['BA_REPKG_REQS.REPKG_LOV_BUT'] = 'page 0 SEARCH (page 420001)'
ITEM_MAP['BA_REPKG_REQS.STRG_LOV_BUT'] = 'Popup LOV button of P4200_STRG_REQ_NBR'
ITEM_MAP.update({'BA_STRG_REQ_ITEM2.%s' % n: 'P4200_%s' % n for n in (
    'STRD_ITEM_SEQ', 'GDS_DESC', 'ACTL_QTY', 'PKG_TYPE_CD', 'PT_PKG_TYPE_DESC', 'ACTL_WGT', 'PKGS_QTY_BALC', 'PKGS_WGT_BALC')})
ITEM_MAP['BA_STRG_REQ_ITEM2.STRD_ITEM_LOV'] = 'Popup LOV button of P4200_STRD_ITEM_SEQ'
for n in ('REPKG_REQ_NBR', 'REPKG_REQ_DT'):
    ITEM_MAP['BA_STRG_REQ_ITEM2.%s' % n] = 'BA_STRG_REQ_ITEM2_SAVE_ROW (attach / detach)'
ITEM_MAP.update({'BA_RPKG_RSLTD_ITEMS.%s' % n: 'grid column %s' % n for n in (
    'RSLTD_ITEM_SEQ', 'RSLTD_ITEM_DESC', 'RPKG_QTY', 'RSLTD_QTY', 'PKG_TYPE_CD', 'L_PT_PKG_TYPE_DESC', 'RPKG_WGT', 'RSLTD_WGT')})
ITEM_MAP['BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD2'] = 'Popup LOV button of PKG_TYPE_CD'
for n in ('RSLTD_QTY_BALC', 'RSLTD_WGT_BALC'):
    ITEM_MAP['BA_RPKG_RSLTD_ITEMS.%s' % n] = 'BA_RPKG_RSLTD_ITEMS_SAVE_ROW (= the result values on insert)'
for n in ('PORT_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT', 'STRD_ITEM_SEQ'):
    ITEM_MAP['BA_RPKG_RSLTD_ITEMS.%s' % n] = 'grid query join on the item (P4200_ITEM_ROW_ID); copied by the row save'
PARAMS = {'P_MODULE_ID': ('ITEM', 'P4200_MODULE_ID'), 'P_JOB_ID': ('APPLICATION_ITEM', 'P_JOB_ID'),
          'P_USER_TYPE': ('APPLICATION_ITEM', 'V_USR_TYPE'), 'P_PORT_TYPE': ('APPLICATION_ITEM', 'P_PORT_TYPE'),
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
             '-- SPSS4200 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS4200/SPSS4200_apex_page_spec.md section 14)',
             '-- Form    : SPSS4200.fmb (طلبات إعادة التغليف في منطقة الإيداع)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-05', '-- Version : 1.0 (step 03, package SPSS4200 version 001)',
             '-- Generated by work/SPSS4200/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS4200';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS4200';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS4200', 'SPSS', 'SPSS', 203530, 4200, 420001, 'SPSS4200',",
             "     'SPSS4200', 'HIGH', 'DESIGN', NULL, NULL,",
             "     'طلبات إعادة التغليف (BA_REPKG_REQS i:u:d + BA_STRG_REQ_ITEM2 fetch only + BA_RPKG_RSLTD_ITEMS i:u:d + 8 functions) - pages 4200 / 420001; package SPSS4200 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS4200', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS4200_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS4200_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS4200', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
