# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS3120 traceability (step 03): every Forms object of forms/SPSS/SPSS3120_fmb.xml -> APEX component.
Writes registry/SPSS3120_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS3120/step03/trace.md
(section 14 of analysis/SPSS3120/SPSS3120_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS3120/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS3120_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P, S = 3120, 312001
FUN = 'FUNCS (page 0 drawer) + DA "<code> EXECUTE-FUNCTION" / "FUNCTION CONFIRMED" + process EXECUTE-FUNCTION'

# (type, name) -> (apex type, apex name, page, member, status, notes)
D = 9014
FUN = 'FUNCS (page 0 drawer) + DA "<code> EXECUTE-FUNCTION" / "FUNCTION CONFIRMED"'
MAP = {
    ('BLOCK', 'VSSL_BL_ITEMS'): ('REGION', 'VSSL_BL_ITEMS (Form on VSSL_BL_ITEMS, key ROWID, fetch only)', P, None, 'MAPPED',
                                 'single record never saved: the typed keys choose the BL item (EXECUTE_QUERY -> P0_PAGE_PK)'),
    ('BLOCK', 'BL_ITEM_ENTRIES'): ('REGION', 'BL_ITEM_ENTRIES (editable IG, i:u:d, PL/SQL row save)', P,
                                   'SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW', 'MAPPED', 'detail of the open item (CGFK$BIN_VBI_FK)'),
    ('BLOCK', 'TITLE'): ('REGION', 'VSSL_BL_ITEMS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('RELATION', 'CGFK$BIN_VBI_FK'): ('REGION', 'BL_ITEM_ENTRIES query (vssl_bl_items ROWID = P0_PAGE_PK)', P, None, 'MAPPED',
                                      'master-detail: grid rows of the open item, keys from the item in SAVE_ROW'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'WHEN-NEW-FORM-INSTANCE + WHEN-CREATE-RECORD', P,
                                                 'SPSS3120.WHEN_NEW_FORM_INSTANCE / WHEN_CREATE_RECORD', 'MAPPED',
                                                 'MFST_TYPE list 2 / 6 (LOV_EXPORT_MFST_TYPES), port, ENTRY_LOC_CD list by P_CLASS_CD (D3)'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'KEY-DELREC', P, 'SPSS3120.KEY_DELREC', 'MAPPED',
                                     'page 0 DELETE refused on the item; entries deleted in the grid'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', 'BL_ITEM_ENTRIES - Save Interactive Grid Data', P, 'SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW',
                                 'MAPPED', 'page 0 SAVE (NIB.KEY_F5 COMMIT)'),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): ('PROCESS', 'EXECUTE-QUERY', P, 'SPSS3120.PRE_QUERY', 'MAPPED', 'NIB.KEY_EXEQRY'),
    ('TRIGGER', 'FORM.KEY-CLRBLK'): ('BUTTON', 'P0 CLEAR', 0, None, 'MAPPED', 'f345 page 0 CLEAR (clear cache of 3120)'),
    ('TRIGGER', 'FORM.KEY-CLRFRM'): ('BUTTON', 'P0 CLEAR', 0, None, 'MAPPED', 'f345 page 0 CLEAR'),
    ('TRIGGER', 'FORM.KEY-F9'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'side menu'),
    ('TRIGGER', 'FORM.ON-POPULATE-DETAILS'): ('REGION', 'BL_ITEM_ENTRIES query', P, None, 'MAPPED', 'grid query of the open item'),
    ('TRIGGER', 'FORM.ON-CLEAR-DETAILS'): ('REGION', 'BL_ITEM_ENTRIES query', P, None, 'MAPPED', 'page reload'),
    ('TRIGGER', 'TOOLBAR.SAVE.WHEN-BUTTON-PRESSED'): ('PROCESS', 'BL_ITEM_ENTRIES - Save Interactive Grid Data', P,
                                                      'SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW', 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'VSSL_BL_ITEMS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, 'SPSS3120.POST_QUERY', 'MAPPED',
                                              'declaration + CGFK$QRY_* names'),
    ('TRIGGER', 'VSSL_BL_ITEMS.PRE-QUERY'): (None, None, None, None, 'DROPPED', 'QBE sub-queries (no Enter-Query mode)'),
    ('TRIGGER', 'VSSL_BL_ITEMS.POST-RECORD'): (None, None, None, None, 'DROPPED', 'QUERY_STATUS: the item is never saved (fetch only)'),
    ('TRIGGER', 'VSSL_BL_ITEMS.WHEN-CREATE-RECORD'): ('PROCESS', 'WHEN-CREATE-RECORD', P, 'SPSS3120.WHEN_CREATE_RECORD', 'MAPPED',
                                                      'port + name; PORT_CD readonly'),
    ('TRIGGER', 'VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE'): ('PROCESS', 'WHEN-NEW-RECORD-INSTANCE', P,
                                                            'SPSS3120.WHEN_NEW_RECORD_INSTANCE', 'MAPPED',
                                                            'DSP_QTYS + 18-218 / 995 / 996 / 997 -> grid locked'),
    ('TRIGGER', 'VSSL_BL_ITEMS.ON-ERROR'): (None, None, None, None, 'DROPPED', 'FRM / server texts -> APEX error handling'),
    ('TRIGGER', 'VSSL_BL_ITEMS.PORT_CD.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                              'Designer FK check (W) of a non-entrable item'),
    ('TRIGGER', 'VSSL_BL_ITEMS.MFST_TYPE.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'Designer FK check (W message)'),
    ('TRIGGER', 'VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'MFST_NBR VALIDATION + DA MFST_NBR WHEN-VALIDATE-ITEM', P,
                                                              'SPSS3120.MFST_NBR_VALIDATION / MFST_NBR_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                              '18-570 at EXECUTE_QUERY; no DA: the Popup LOV P3120_MFST_NBR has no manual entry (chosen row = date / vessel outputs)'),
    ('TRIGGER', 'VSSL_BL_ITEMS.MFST_NBR.KEY-LISTVAL'): ('LOV', 'Popup LOV P3120_MFST_NBR', P, 'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED',
         'CALL_MFSTS_LOV; Designer guard dropped'),
    ('TRIGGER', 'VSSL_BL_ITEMS.MF_LOV_BUT.WHEN-BUTTON-PRESSED'): ('LOV', 'Popup LOV P3120_MFST_NBR', P, 'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED',
         'go_item + List_values = the Popup LOV button'),
    ('TRIGGER', 'VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BL_SEQ VALIDATION + DA BL_SEQ WHEN-VALIDATE-ITEM', P,
                                                            'SPSS3120.BL_SEQ_VALIDATION / BL_SEQ_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                            'DISP_BL_DATA 18-440; first item -> Submit EXECUTE_QUERY'),
    ('TRIGGER', 'VSSL_BL_ITEMS.BL_SEQ.KEY-LISTVAL'): ('LOV', 'Popup LOV P3120_BL_SEQ', P, 'LOV_APX.LOV_MANIFEST_BLS', 'MAPPED',
         'CALL_MFST_BLS_LOV; Designer guard dropped'),
    ('TRIGGER', 'VSSL_BL_ITEMS.BL_LOV_BUT.WHEN-BUTTON-PRESSED'): ('LOV', 'Popup LOV P3120_BL_SEQ', P, 'LOV_APX.LOV_MANIFEST_BLS', 'MAPPED',
         'go_item + List_values = the Popup LOV button'),
    ('TRIGGER', 'VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'ITEM_SEQ VALIDATION + DA ITEM_SEQ WHEN-VALIDATE-ITEM', P,
                                                              'SPSS3120.ITEM_SEQ_VALIDATION / ITEM_SEQ_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                              '18-218 / 995 / 996 / 997 + DISP_ITEM_DATA 18-440; Submit EXECUTE_QUERY'),
    ('TRIGGER', 'VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL'): ('LOV', 'Popup LOV P3120_ITEM_SEQ', P, 'LOV_APX.LOV_MANIFEST_BL_ITEMS', 'MAPPED',
         'CALL_BL_ITEMS_LOV; Designer guard dropped'),
    ('TRIGGER', 'VSSL_BL_ITEMS.BLI_LOV_BUT.WHEN-BUTTON-PRESSED'): ('LOV', 'Popup LOV P3120_ITEM_SEQ', P, 'LOV_APX.LOV_MANIFEST_BL_ITEMS', 'MAPPED',
         'go_item + List_values = the Popup LOV button'),
    ('TRIGGER', 'VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'Hijri check of a readonly item'),
    ('TRIGGER', 'VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'Hijri check of a display item'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.ON-ERROR'): ('MESSAGE', 'BIN_VBI_FK, BIN_PK', None, None, 'MAPPED',
                                              'Text Messages (FORMS_APX.apex_error_handler); FRM-40508/9/10 rights = f345 privileges'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.PRE-INSERT'): ('PROCESS', 'BL_ITEM_ENTRIES - Save Interactive Grid Data', P,
                                                'SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW', 'MAPPED', 'ENTRY_DT, ENTRY_SEQ, activity 18-24-1'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.PRE-UPDATE'): ('PROCESS', 'BL_ITEM_ENTRIES - Save Interactive Grid Data', P,
                                                'SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW', 'MAPPED', 'activity 18-24-2'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.PRE-DELETE'): ('PROCESS', 'BL_ITEM_ENTRIES - Save Interactive Grid Data', P,
                                                'SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW', 'MAPPED', 'activity 18-24-3'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.POST-INSERT'): ('PROCESS', 'BL_ITEM_ENTRIES POST-INSERT', P, 'SPSS3120.BL_ITEM_ENTRIES_POST_INSERT',
                                                 'MAPPED', 'SADR_INI DECINI + X-ray notice (D5)'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.POST-UPDATE'): (None, None, None, None, 'DROPPED', 'DSP_QTYS: totals shown again after the branch'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.POST-DELETE'): (None, None, None, None, 'DROPPED', 'DSP_QTYS: totals shown again after the branch'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.WHEN-CREATE-RECORD'): ('COLUMN', 'ENTRY_LOC_CD / ENTRY_TYPE_CD defaults + Read Only conditions', P,
                                                        None, 'MAPPED', 'class 19 / no container'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE'): ('PROCESS', 'WHEN-NEW-RECORD-INSTANCE + validation BL_ITEM_ENTRIES LOCKED',
                                                              P, 'SPSS3120.WHEN_NEW_RECORD_INSTANCE', 'MAPPED',
                                                              '24HOURSEXP, status 17 / EDI 2 -> grid locked + alert'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD'): ('VALIDATION', 'BL_ITEM_ENTRIES WHEN-VALIDATE-RECORD', P,
                                                          'SPSS3120.BL_ENTRIES_VALIDATE_RECORD', 'MAPPED', 'grid row'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.ENTRY_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'ENTRY_DT is set by the save'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.ENTRY_TYPE_CD.WHEN-VALIDATE-ITEM'): ('DA', 'BL_ITEM_ENTRIES ENTRY_TYPE_CD WHEN-VALIDATE-ITEM', P,
                                                                     'SPSS3120.ENTRY_TYPE_CD_VALIDATE_ITEM', 'MAPPED',
                                                                     'native Execute Server-side Code on the column'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BL_ITEM_ENTRIES ENTRD_QTY VALIDATION + column DA', P,
                                                                 'SPSS3120.ENTRD_QTY_VALIDATION / ENTRD_QTY_WHEN_VALIDATE_ITEM',
                                                                 'MAPPED', '18-211 / 212'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-NEW-ITEM-INSTANCE'): ('VALIDATION', 'BL_ITEM_ENTRIES ENTRD_QTY VALIDATION', P,
                                                                     'SPSS3120.ENTRD_QTY_VALIDATION', 'MAPPED',
                                                                     ':GLOBAL.LAST_QTY = stored value of the row'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BL_ITEM_ENTRIES ENTRD_WT VALIDATION + column DA', P,
                                                                'SPSS3120.ENTRD_WT_VALIDATION / ENTRD_WT_WHEN_VALIDATE_ITEM',
                                                                'MAPPED', '18-213 / 214'),
    ('TRIGGER', 'BL_ITEM_ENTRIES.ENTRD_WT.WHEN-NEW-ITEM-INSTANCE'): ('VALIDATION', 'BL_ITEM_ENTRIES ENTRD_WT VALIDATION', P,
                                                                    'SPSS3120.ENTRD_WT_VALIDATION', 'MAPPED',
                                                                    ':GLOBAL.LAST_WT = stored value of the row'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): ('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS3120.EXEC_FUNS / CALL_FUNCTION', 'MAPPED', FUN),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('DA', 'FUNCTION CONFIRMED', P, 'SPSS3120.CALL_FUNCTION', 'MAPPED', 'TMPLT dispatch'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): (None, None, None, None, 'DROPPED', 'NULL (every function enabled)'),
    ('PROGRAM_UNIT', 'ENTR_ALL_BL_ITEMS'): ('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS3120.EXEC_FUNS', 'MAPPED', 'D4, D6'),
    ('PROGRAM_UNIT', 'CALL_ENTRD_ITEMS_LOV'): ('PAGE', 'LOV_BL_ENTRD_ITEMS (9014)', D, 'SPSS3120.CALL_FUNCTION', 'MAPPED',
                                               'DSP_ITEM_ENTRS / DSP_DT_ENTRS / DSP_BL_ENTRS'),
    ('PROGRAM_UNIT', 'CALL_MFSTS_LOV'): ('LOV', 'LOV_MANIFEST_NUMBERS (Popup LOV P3120_MFST_NBR + Additional Outputs, cascading MFST_TYPE)', P, 'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED',
         'LOV form -> Popup LOV; :GLOBAL values = Additional Outputs of the chosen row (no second lookup)'),
    ('PROGRAM_UNIT', 'CALL_MFST_BLS_LOV'): ('LOV', 'LOV_MANIFEST_BLS (Popup LOV P3120_BL_SEQ)', P, 'LOV_APX.LOV_MANIFEST_BLS', 'MAPPED',
         'LOV form -> Popup LOV; :GLOBAL values = Additional Outputs of the chosen row (no second lookup)'),
    ('PROGRAM_UNIT', 'CALL_BL_ITEMS_LOV'): ('LOV', 'LOV_MANIFEST_BL_ITEMS (Popup LOV P3120_ITEM_SEQ)', P, 'LOV_APX.LOV_MANIFEST_BL_ITEMS', 'MAPPED',
         'LOV form -> Popup LOV; :GLOBAL values = Additional Outputs of the chosen row (no second lookup)'),
    ('PROGRAM_UNIT', 'DSP_QTYS'): ('PROCESS', 'WHEN-NEW-RECORD-INSTANCE', P, 'SPSS3120.WHEN_NEW_RECORD_INSTANCE', 'MAPPED', 'totals'),
    ('PROGRAM_UNIT', 'DISP_ITEM_DATA'): ('PROCESS', 'POST-QUERY / ITEM_SEQ VALIDATION', P, 'SPSS3120.POST_QUERY / ITEM_SEQ_VALIDATION',
                                         'MAPPED', 'the item is fetched by the Form region'),
    ('PROGRAM_UNIT', 'DISP_BL_DATA'): ('PROCESS', 'POST-QUERY / BL_SEQ WHEN-VALIDATE-ITEM', P,
                                       'SPSS3120.POST_QUERY / BL_SEQ_WHEN_VALIDATE_ITEM', 'MAPPED', 'BL + declaration + first item'),
    ('PROGRAM_UNIT', 'SADR_INI'): ('PROCESS', 'BL_ITEM_ENTRIES POST-INSERT', P, 'SPSS3120.BL_ITEM_ENTRIES_POST_INSERT (sadr_ini)',
                                   'MAPPED', 'DECINI; FORMS_DDL COMMIT dropped (D5)'),
    ('PROGRAM_UNIT', 'CHK_DCLTN_ATTCH'): (None, None, None, None, 'DROPPED', 'called only from commented code'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_EXPORT_MFST_TYPES, LOV_BL_ITEM_ENTRY_LOC, LOV_ENTRY_TYPES', None,
                                                      'LOV_APX.REFERENCE_CODES', 'MAPPED', 'CG_REF_CODES MFST_TYPES / BL_ITEM_ENTRY_LOC / ENTRY_TYPES'),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_'): ('PROCESS', 'POST-QUERY', P, 'SPSS3120.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_'): ('PROCESS', 'POST-QUERY', P, 'SPSS3120.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT'): ('PROCESS', 'POST-QUERY', P, 'SPSS3120.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_'): ('PROCESS', 'POST-QUERY', P, 'SPSS3120.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGTE$CHECK_CONSTRAINT_VIO'): ('MESSAGE', 'BIN_PK', None, None, 'MAPPED', 'ORA-00001 text (apex_error_handler)'),
    ('PROGRAM_UNIT', 'CG$SPSS3120_GLOBALS'): (None, None, None, None, 'DROPPED', 'Designer DEFAULT_WHERE holder (no QBE)'),
}
for code in ('DSP_ITEM_ENTRS', 'DSP_DT_ENTRS', 'DSP_BL_ENTRS', 'ENTR_ALL_BL_ITEMS'):
    MAP[('FUNCTION', code)] = ('DA', '%s EXECUTE-FUNCTION' % code, P, 'SPSS3120.CHECK_FUNCTION / CALL_FUNCTION', 'MAPPED',
                               'side-menu function (PU EXEC_FUNS)')
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'CGBS$TOGGLE', 'CGBS$SET_QUERY_MODE', 'CGBS$MESSAGE_QUERY_MODE', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT',
           'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV',
           'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'VSSL_BL_ITEMS.%s' % n: 'P3120_%s' % n for n in (
    'L_VM_SHIP_CD', 'L_VB_BL_STG_CD', 'L_SGT_MARK_REQ', 'PORT_CD', 'L_SDP_PORT_NAME', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT',
    'L_SHP_VSSL_ARBC_NAME', 'BL_SEQ', 'L_VB_BL_NBR', 'L_DCLTN_DCLTN_NBR', 'L_DCLTN_DCLTN_DT', 'L_DCLTN_DCLTN_STA_CD',
    'ITEM_SEQ', 'ITEM_GDS_DESC', 'L_VB_STATS_DCLTN_ISN', 'L_VB_DCLTN_ISN', 'GDS_TYPE_CD', 'L_SGT_GDS_TYPE_DESC', 'ITEM_MARK',
    'CNTNR_SEQ', 'L_VC_CNTNR_MRK', 'L_CNTT_CNTNR_TYPE', 'L_VC_CNTNR_TYPE_CD', 'ACTL_QTY', 'L_PT_PKG_TYPE_DESC', 'ACTL_WGT',
    'TOT_ENTRD_QTY', 'REST_QTY', 'TOT_ENTRD_WT', 'REST_WT', 'PKG_TYPE_CD', 'PRINT_CNT', 'L_DCLTN_EDI_STA_CD')}
ITEM_MAP['VSSL_BL_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC'] = 'P3120_L_DCLTN_ST_STA_DESC'
for n in ('MF_LOV_BUT', 'BL_LOV_BUT', 'BLI_LOV_BUT', 'PORT_CD2'):
    ITEM_MAP['VSSL_BL_ITEMS.' + n] = ('the Popup LOV button of P3120_%s' % {'MF_LOV_BUT': 'MFST_NBR', 'BL_LOV_BUT': 'BL_SEQ',
                                      'BLI_LOV_BUT': 'ITEM_SEQ'}[n]) if n != 'PORT_CD2' else None
ITEM_MAP.update({'BL_ITEM_ENTRIES.%s' % n: 'grid column %s' % n for n in (
    'ENTRY_DT', 'ENTRY_LOC_CD', 'ENTRY_TYPE_CD', 'ENTRD_QTY', 'ENTRD_WT', 'ENTRY_RMRKS')})
ITEM_MAP.update({'BL_ITEM_ENTRIES.%s' % n: 'BL_ITEM_ENTRIES_SAVE_ROW (key from the open item)' for n in (
    'ENTRY_SEQ', 'BL_SEQ', 'PORT_CD', 'MFST_NBR', 'MFST_DT', 'MFST_TYPE', 'ITEM_SEQ')})
ITEM_MAP = {k: v for k, v in ITEM_MAP.items() if v}
PARAMS = {'P_CURR_PORT_CD': ('APP_ITEM', 'P_CURR_PORT_CD'), 'P_CLASS_CD': ('APP_ITEM', 'P_CLASS_CD'),
          'P_MODULE_ID': ('ITEM', 'P3120_MODULE_ID')}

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
    for b in fm.iter(NS + 'Block'):
        for rel in b.findall(NS + 'Relation'):
            out.append(('RELATION', rel.get('Name')) + MAP[('RELATION', rel.get('Name'))])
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
                        'Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB'))
    for code in ('DSP_ITEM_ENTRS', 'DSP_DT_ENTRS', 'DSP_BL_ENTRS', 'ENTR_ALL_BL_ITEMS'):
        out.append(('FUNCTION', code) + MAP[('FUNCTION', code)])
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
             '-- SPSS3120 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS3120/SPSS3120_apex_page_spec.md section 14)',
             '-- Form    : SPSS3120.fmb (إدخال أصناف بوالص الصادر)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-01', '-- Version : 1.0 (step 03, package SPSS3120 version 001)',
             '-- Generated by work/SPSS3120/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS3120';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS3120';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS3120', 'SPSS', 'SPSS', 203530, 3120, 312001, 'SPSS3120',",
             "     'SPSS3120', 'MEDIUM', 'DESIGN', NULL, NULL,",
             "     'إدخال أصناف بوالص الصادر (VSSL_BL_ITEMS + BL_ITEM_ENTRIES) - pages 3120, 312001, 9014; package SPSS3120 002 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS3120', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS3120_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS3120_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS3120', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
