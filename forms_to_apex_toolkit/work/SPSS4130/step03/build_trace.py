# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS4130 traceability (step 03): every Forms object of forms/SPSS/SPSS4130_fmb.xml -> APEX component.
Writes registry/SPSS4130_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS4130/step03/trace.md
(section 14 of analysis/SPSS4130/SPSS4130_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS4130/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS4130_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P, S = 4130, None
K = 'SPSS4130.'
SAVE_C, SAVE_I = 'BA_STRG_CNTNRS - Save Interactive Grid Data', 'BA_STRG_REQ_ITEMS - Save Interactive Grid Data'
D_ITEMS = 'DA "BA_STRG_REQ_ITEMS %s WHEN-VALIDATE-ITEM" + validation "BA_STRG_REQ_ITEMS %s VALIDATION"'

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'BA_STRG_REQS'): ('REGION', 'BA_STRG_REQS (Form on BA_STRG_REQS, key ROWID, fetch only)', P, None, 'MAPPED',
                                'master, single record, query only; PRE-QUERY = caller parameters'),
    ('BLOCK', 'BA_STRG_CNTNRS'): ('REGION', 'BA_STRG_CNTNRS (editable IG i:d in Tabs Container CG$M_TAB_1)', P,
                                  K + 'BA_STRG_CNTNRS_SAVE_ROW', 'MAPPED', 'tab page CG$M_TAB_1_PAGE_1'),
    ('BLOCK', 'BA_STRG_REQ_ITEMS'): ('REGION', 'BA_STRG_REQ_ITEMS (editable IG i:u:d in Tabs Container CG$M_TAB_1)', P,
                                     K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED', 'tab page CG$M_TAB_1_PAGE_2'),
    ('BLOCK', 'CG$CTRL'): (None, None, None, None, 'DROPPED', 'Designer canvas control block'),
    ('BLOCK', 'TITLE'): ('REGION', 'BA_STRG_REQS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS ENTRY / PARAMETERS / HEADER TITLE', P,
                                                 K + 'PARAMETERS_ENTRY', 'MAPPED', 'EXECUTE_QUERY with the parameters'),
    ('TRIGGER', 'FORM.PRE-FORM'): ('COMPUTATION', 'P4130_HIJRI_DATE_FORMAT', P, None, 'MAPPED',
                                   'INIT_FORM / date format; NIB frame dropped'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', 'page 0 DELETE refused on the header'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', SAVE_C + ' / ' + SAVE_I, P, None, 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'FORM.WHEN-TAB-PAGE-CHANGED'): ('REGION', 'CG$M_TAB_1 (Tabs Container)', P, None, 'MAPPED', 'APEX tabs'),
    ('TRIGGER', 'TOOLBAR.SAVE.WHEN-BUTTON-PRESSED'): ('PROCESS', SAVE_C + ' / ' + SAVE_I, P, None, 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'BA_STRG_REQS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', 'port name'),
    ('TRIGGER', 'BA_STRG_REQS.PRE-QUERY'): ('PROCESS', 'PARAMETERS ENTRY', P, K + 'PARAMETERS_ENTRY', 'MAPPED',
                                            'parameters (the :GLOBAL fallback of the LOV form is dropped, spec D2)'),
    ('TRIGGER', 'BA_STRG_REQS.WHEN-CREATE-RECORD'): ('PROCESS', 'PRE-INSERT', P, K + 'PRE_INSERT', 'MAPPED',
                                                    'a new request cannot be saved here (page 0 CREATE refused, spec D1)'),
    ('TRIGGER', 'BA_STRG_REQS.PRE-RECORD'): (None, None, None, None, 'DROPPED', 'L_SDP_PORT_NAME disabled: readonly item'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM'): (None, None, None, None, 'DROPPED',
                                                            'request opened by SPSS4120 (spec D2)'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL'): (None, None, None, None, 'DROPPED',
                                                          'LOV form LOV_BA_STRG_REQS: request opened by SPSS4120 (spec D2)'),
    ('TRIGGER', 'BA_STRG_REQS.REQ_NBR_LOV_BUT.WHEN-BUTTON-PRESSED'): (None, None, None, None, 'DROPPED', 'spec D2'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                'item never entered (Insert / Update Allowed = false)'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM'): (None, None, None, None, 'DROPPED', 'spec D2'),
    ('TRIGGER', 'BA_STRG_REQS.GOODS_ORIGIN_CD.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                    'tab pages CG$TAB_PAGE_1..4 not in this form; item not entrable (spec D3)'),
    ('TRIGGER', 'BA_STRG_CNTNRS.PRE-INSERT'): ('PROCESS', SAVE_C, P, K + 'BA_STRG_CNTNRS_SAVE_ROW', 'MAPPED', 'STRD_CNTNR_SEQ'),
    ('TRIGGER', 'BA_STRG_CNTNRS.KEY-DELREC'): ('PROCESS', SAVE_C, P, K + 'BA_STRG_CNTNRS_SAVE_ROW', 'MAPPED', 'grid row delete'),
    ('TRIGGER', 'BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE'): ('CONDITION', 'grid columns read only', P,
                                                            K + 'BA_STRG_CNTNRS_IS_READ_ONLY', 'MAPPED', 'REQ_STA_CD 4 / 6'),
    ('TRIGGER', 'BA_STRG_CNTNRS.POST-QUERY'): ('REGION', 'BA_STRG_CNTNRS query (outer join CNTNR_TYPES)', P, None, 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_CNTNRS.PRE-QUERY'): (None, None, None, None, 'DROPPED', 'query by example on a non-base item (IG search)'),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                     'key assigned by PRE-INSERT (display only); BSC_PK message'),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BA_STRG_CNTNRS STRD_CNTNR_MRK VALIDATION', P,
                                                                     K + 'STRD_CNTNR_MRK_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', 'DA "BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM" + validation', P,
        K + 'CNTNR_TYPE_CD_VALIDATE_ITEM / STRD_CNTNR_TYPE_CD_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL'): ('LOV', 'LOV_CNTNR_TYPES (Popup LOV column)', None,
                                                                  'LOV_APX.LOV_CNTNR_TYPES', 'MAPPED', 'LOV form LOV_CNTNR_TYPES'),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM'): (
        'VALIDATION', 'BA_STRG_CNTNRS STRD_CNTNR_TARE_WGT VALIDATION', P, K + 'STRD_CNTNR_TARE_WGT_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM'): (
        'VALIDATION', 'BA_STRG_CNTNRS STRD_CNTNR_GDS_WGT VALIDATION', P, K + 'STRD_CNTNR_GDS_WGT_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.PRE-INSERT'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED',
                                                  'sequence, balances, activity 18-9-1'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.PRE-UPDATE'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED', 'activity 18-9-2'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.PRE-DELETE'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED', 'activity 18-9-3'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.KEY-DELREC'): ('PROCESS', SAVE_I, P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED', 'grid row delete'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE'): ('CONDITION', 'grid columns read only', P,
                                                               K + 'BA_STRG_REQ_ITEMS_IS_READ_ONLY', 'MAPPED', 'REQ_STA_CD 4 / 6'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.POST-QUERY'): ('REGION', 'BA_STRG_REQ_ITEMS query (outer joins)', P, None, 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.PRE-QUERY'): (None, None, None, None, 'DROPPED', 'query by example on non-base items (IG search)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL'): (None, None, None, None, 'DROPPED',
                                                               'LOV form LOV_BA_STRG_ITEMS re-query of one item (spec D4)'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM'): (None, None, None, None, 'DROPPED', 'spec D4'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                       'key assigned by PRE-INSERT (display only); SRI_PK message'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', D_ITEMS % ('GDS_TYPE_CD', 'GDS_TYPE_CD'), P,
        K + 'GDS_TYPE_CD_WHEN_VALIDATE_ITEM / GDS_TYPE_CD_VALIDATION / STRD_ITEM_MARK_VALIDATION', 'MAPPED', 'MARK_REQ lock at SAVE'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.GDS_TYPE_CD.KEY-LISTVAL'): ('LOV', 'LOV_SEA_GOODS_TYPES (Popup LOV column)', None,
                                                              'LOV_APX.LOV_SEA_GOODS_TYPES', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', D_ITEMS % ('PKG_TYPE_CD', 'PKG_TYPE_CD'), P,
        K + 'PKG_TYPE_CD_WHEN_VALIDATE_ITEM / PKG_TYPE_CD_VALIDATION', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.PKG_TYPE_CD.KEY-LISTVAL'): ('LOV', 'LOV_PKG_TYPES (Popup LOV column)', None,
                                                              'LOV_APX.LOV_PKG_TYPES', 'MAPPED', ''),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM'): (
        'DYNAMIC_ACTION', 'DA "BA_STRG_REQ_ITEMS STRD_CNTNR_SEQ WHEN-VALIDATE-ITEM"', P, K + 'STRD_CNTNR_SEQ_VALIDATE_ITEM',
        'MAPPED', 'warning only in Forms; FK SRI_BSC_FK at SAVE'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                         'display-only item (Insert / Update Allowed = false)'),
    ('TRIGGER', 'BA_STRG_CNTNRS.ON-ERROR'): ('TEXT_MESSAGE', 'BSC_CT_FK_02291, BSC_BASR_FK_02291, SRI_BSC_FK', None, None,
                                             'MAPPED', 'FORMS_APX.apex_error_handler'),
    ('TRIGGER', 'BA_STRG_REQ_ITEMS.ON-ERROR'): ('TEXT_MESSAGE', 'SRI_SGT_FK_02291, SRI_PT_FK, SRI_BSC_FK_02291, SRI_BASR_FK_02291, '
                                                'RRI_SRI_FK, OTI_SRI_FK', None, None, 'MAPPED', 'FORMS_APX.apex_error_handler'),
    ('PROGRAM_UNIT', 'CGTE$CHECK_CONSTRAINT_VIO'): ('TEXT_MESSAGE', 'BSC_PK, SRI_PK', None, None, 'MAPPED', 'ORA-00001 texts'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS, LOV_BA_DIRECTION_TYPES', None,
                                                      'LOV_APX.REFERENCE_CODES', 'MAPPED', 'reused (SPSS4120)'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQS_BASR_SDP'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_CNTNRS_BSC_CT'): ('REGION', 'BA_STRG_CNTNRS query', P, None, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_STRG_CNTNRS_BSC_CT'): ('DYNAMIC_ACTION', 'BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM',
                                                         P, K + 'CNTNR_TYPE_CD_VALIDATE_ITEM', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEMS_SRI'): ('REGION', 'BA_STRG_REQ_ITEMS query', P, None, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_STRG_REQ_ITEMS_SRI'): ('DYNAMIC_ACTION', 'BA_STRG_REQ_ITEMS GDS_TYPE_CD WHEN-VALIDATE-ITEM', P,
                                                         K + 'GDS_TYPE_CD_WHEN_VALIDATE_ITEM', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEMS_2'): ('REGION', 'BA_STRG_REQ_ITEMS query', P, None, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_STRG_REQ_ITEMS_3'): ('DYNAMIC_ACTION', 'BA_STRG_REQ_ITEMS PKG_TYPE_CD WHEN-VALIDATE-ITEM', P,
                                                       K + 'PKG_TYPE_CD_WHEN_VALIDATE_ITEM', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQ_ITEMS_3'): ('REGION', 'BA_STRG_REQ_ITEMS query', P, None, 'MAPPED', 'outer join'),
    ('PROGRAM_UNIT', 'CGFK$CHK_BA_STRG_REQ_ITEMS_4'): ('DYNAMIC_ACTION', 'BA_STRG_REQ_ITEMS STRD_CNTNR_SEQ WHEN-VALIDATE-ITEM', P,
                                                       K + 'STRD_CNTNR_SEQ_VALIDATE_ITEM', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'GET_NEXT_ITEM_SEQ'): (None, None, None, None, 'DROPPED', 'never called (PRE-INSERT computes the sequence)'),
    ('PROGRAM_UNIT', 'GET_NEXT_CNTNR_SEQ'): (None, None, None, None, 'DROPPED', 'never called (PRE-INSERT computes the sequence)'),
    ('PROGRAM_UNIT', 'INIT_FORM'): (None, None, None, None, 'DROPPED', 'navigation / not-entrable header items / :GLOBAL reset'),
    ('PROGRAM_UNIT', 'INIT_REQ_REC'): (None, None, None, None, 'DROPPED', 'never called'),
    ('PROGRAM_UNIT', 'ENABLE_REQ_NBR'): (None, None, None, None, 'DROPPED', 'request re-query helper (spec D2)'),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED',
                                           'TMPLT dispatch; EXEC_FUNS is NULL: no function of its own'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL (every module function stays enabled)'),
}
LOVROW = {
    'CGFK$BA_STRG_REQ_ITEMS_STRD_CN': ('LOV', 'LOV_BA_STRG_CNTNRS', None, 'LOV_APX.LOV_BA_STRG_CNTNRS', 'MAPPED'),
    'CGFK$BA_STRG_REQ_ITEMS_PKG_TYP': ('LOV', 'LOV_PKG_TYPES', None, 'LOV_APX.LOV_PKG_TYPES', 'MAPPED'),
    'CGFK$BA_STRG_REQ_ITEMS_GDS_TYP': ('LOV', 'LOV_SEA_GOODS_TYPES', None, 'LOV_APX.LOV_SEA_GOODS_TYPES', 'MAPPED'),
    'CGFK$BA_STRG_CNTNRS_STRD_CNTNR': ('LOV', 'LOV_CNTNR_TYPES', None, 'LOV_APX.LOV_CNTNR_TYPES', 'MAPPED'),
}
LOVMAP = {n: 'Popup LOV grid column' for n in LOVROW}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT',
           'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV',
           'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'BA_STRG_REQS.%s' % n: 'P4130_%s' % n for n in (
    'PORT_CD', 'L_SDP_PORT_NAME', 'REQ_STA_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT', 'OWNER_NAME', 'GOODS_ORIGIN_CD',
    'STRG_DIRECTION_CD', 'STRG_REQ_RMRKS')}
ITEM_MAP.update({'BA_STRG_CNTNRS.%s' % n: 'grid column %s' % n for n in (
    'STRD_CNTNR_SEQ', 'STRD_CNTNR_MRK', 'STRD_CNTNR_TYPE_CD', 'STRD_CNTNR_TYPE', 'STRD_CNTNR_TARE_WGT', 'STRD_CNTNR_GDS_WGT',
    'STRD_SEAL_NBR', 'STRD_CNTNR_RMRKS')})
ITEM_MAP.update({'BA_STRG_REQ_ITEMS.%s' % n: 'grid column %s' % n for n in (
    'STRD_ITEM_SEQ', 'GDS_TYPE_CD', 'STRG_GDS_TYPE_DESC', 'GDS_DESC', 'STRD_ITEM_MARK', 'PKG_TYPE_CD', 'STRG_PKG_TYPE_DESC',
    'ACTL_QTY', 'ACTL_WGT', 'STRD_CNTNR_SEQ', 'L_BSC_CNTNR_MRK', 'L_SGT_MARK_REQ', 'STRD_ITEM_RMRKS')})
ITEM_MAP['BA_STRG_REQ_ITEMS.PKGS_QTY_BALC'] = 'BA_STRG_REQ_ITEMS_SAVE_ROW (PRE-INSERT = ACTL_QTY)'
ITEM_MAP['BA_STRG_REQ_ITEMS.PKGS_WGT_BALC'] = 'BA_STRG_REQ_ITEMS_SAVE_ROW (PRE-INSERT = ACTL_WGT)'
for b in ('BA_STRG_CNTNRS', 'BA_STRG_REQ_ITEMS'):
    for n in ('PORT_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT'):
        ITEM_MAP['%s.%s' % (b, n)] = 'grid query join on BA_STRG_REQS (P0_PAGE_PK); copied by the row save'
PARAMS = {'P_PORT_CD': ('ITEM', 'P4130_P_PORT_CD'), 'P_REQ_NBR': ('ITEM', 'P4130_P_REQ_NBR'),
          'P_REQ_DT': ('ITEM', 'P4130_P_REQ_DT'), 'P_MODULE_ID': ('ITEM', 'P4130_MODULE_ID'),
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
             '-- SPSS4130 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS4130/SPSS4130_apex_page_spec.md section 14)',
             '-- Form    : SPSS4130.fmb (حاويات وأصناف طلب التخزين بمنطقة الإيداع)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-02', '-- Version : 1.0 (step 03, package SPSS4130 version 001)',
             '-- Generated by work/SPSS4130/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS4130';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS4130';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS4130', 'SPSS', 'SPSS', 203530, 4130, 4130, 'SPSS4130',",
             "     'SPSS4130', 'MEDIUM', 'DESIGN', NULL, NULL,",
             "     'حاويات وأصناف طلب التخزين (BA_STRG_REQS query only + BA_STRG_CNTNRS i:d + BA_STRG_REQ_ITEMS i:u:d) - page 4130; package SPSS4130 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS4130', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS4130_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS4130_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS4130', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
