# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS2400 traceability (step 03): every Forms object of forms/SPSS/SPSS2400_fmb.xml -> APEX component.
Writes registry/SPSS2400_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS2400/step03/trace.md
(section 14 of analysis/SPSS2400/SPSS2400_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2400/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS2400_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P, S = 2400, 240001
FUN = 'FUNCS (page 0 drawer) + DA "<code> EXECUTE-FUNCTION" / "FUNCTION CONFIRMED" + process EXECUTE-FUNCTION'

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'VSSL_BLS'): ('REGION', 'VSSL_BLS (Form on VSSL_BLS, key ROWID, query only)', P, None, 'MAPPED',
                            'BL header; Update / Delete Allowed = false; typed key PORT_CD2 + MFST_NBR + BL_SEQ'),
    ('BLOCK', 'SEA_BL_ACTN_RPTS'): ('REGION', 'SEA_BL_ACTN_RPTS (Form on SEA_BL_ACTN_RPTS, key ROWID, i:u:d)', P, None, 'MAPPED',
                                    '1 record; shown for a penalty BL (PRE-BLOCK); key from SEA_BL_ACTNS 10 / 11'),
    ('BLOCK', 'TITLE'): ('REGION', 'VSSL_BLS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'WHEN-NEW-FORM-INSTANCE', P, 'SPSS2400.WHEN_NEW_FORM_INSTANCE',
                                                 'MAPPED', 'caller parameters P_MFST_* / P_BL_SEQ -> BL; globals not needed'),
    ('TRIGGER', 'FORM.KEY-F9'): ('REGION', 'FUNCS (page 0 drawer)', 0, 'SPSS2400.ADJ_FUNS', 'MAPPED', 'side menu + ADJ_FUNS'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'SEA_BL_ACTN_RPTS PRE-DELETE', P, 'SPSS2400.SEA_BL_ACTN_RPTS_PRE_DELETE',
                                     'MAPPED', 'page 0 DELETE (NIB.KEY_DELREC)'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', 'Process form', P, None, 'MAPPED', 'page 0 SAVE (NIB.KEY_F5 COMMIT)'),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): ('PROCESS', 'EXECUTE-QUERY', P, 'SPSS2400.PRE_QUERY', 'MAPPED', 'NIB.KEY_EXEQRY'),
    ('TRIGGER', 'VSSL_BLS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, 'SPSS2400.POST_QUERY', 'MAPPED', 'port, agent, owner names'),
    ('TRIGGER', 'VSSL_BLS.PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY', P, 'SPSS2400.PRE_QUERY', 'MAPPED',
                                        ':GLOBAL key -> query criteria'),
    ('TRIGGER', 'VSSL_BLS.KEY-CLRBLK'): ('BUTTON', 'P0 CLEAR', 0, None, 'MAPPED', 'f345 page 0 CLEAR (clear cache of 2400)'),
    ('TRIGGER', 'VSSL_BLS.WHEN-NEW-RECORD-INSTANCE'): (
        'PROCESS', 'WHEN-CREATE-RECORD + SEA_BL_ACTN_RPTS PRE-QUERY + ADJ_FUNS', P,
        'SPSS2400.WHEN_CREATE_RECORD / SEA_BL_ACTN_RPTS_PRE_QUERY / ADJ_FUNS', 'MAPPED',
        'default port, report of a penalty BL, payment fields locked (Read Only conditions)'),
    ('TRIGGER', 'VSSL_BLS.PORT_CD2.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'PORT_CD2 VALIDATION + DA PORT_CD2 WHEN-VALIDATE-ITEM', P,
                                                         'SPSS2400.PORT_CD2_VALIDATION / PORT_CD2_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                         '18-200 + PORT_NAME; CGFK$CHK_* look-ups of a queried BL dropped'),
    ('TRIGGER', 'VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'MFST_NBR VALIDATION + DA MFST_NBR WHEN-VALIDATE-ITEM', P,
                                                         'SPSS2400.MFST_NBR_VALIDATION / MFST_NBR_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                         '18-205; one manifest -> MFST_DT; several -> search 240001 (D1)'),
    ('TRIGGER', 'VSSL_BLS.MFST_NBR.KEY-LISTVAL'): ('PAGE', 'SPSS2400_SEARCH (240001)', S, None, 'MAPPED', 'CALL_MFST_LOV (D1)'),
    ('TRIGGER', 'VSSL_BLS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED'): ('PAGE', 'SPSS2400_SEARCH (240001)', S, None, 'MAPPED', 'page 0 SEARCH'),
    ('TRIGGER', 'VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BL_SEQ VALIDATION + DA BL_SEQ WHEN-VALIDATE-ITEM', P,
                                                       'SPSS2400.BL_SEQ_VALIDATION / BL_SEQ_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                       '18-210; Submit EXECUTE_QUERY'),
    ('TRIGGER', 'VSSL_BLS.BL_SEQ.KEY-LISTVAL'): ('PAGE', 'SPSS2400_SEARCH (240001)', S, None, 'MAPPED', 'CALL_BLS_LOV'),
    ('TRIGGER', 'VSSL_BLS.BL_LOV_BUT.WHEN-BUTTON-PRESSED'): ('PAGE', 'SPSS2400_SEARCH (240001)', S, None, 'MAPPED', 'page 0 SEARCH'),
    ('TRIGGER', 'VSSL_BLS.MFST_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'Hijri check of a non-entrable item'),
    ('TRIGGER', 'VSSL_BLS.MFST_NBR.WHEN-NEW-ITEM-INSTANCE'): (None, None, None, None, 'DROPPED',
                                                              'Make_Field_Entrable BL_SHPMT_GNRL_DESC FALSE (never entrable)'),
    ('TRIGGER', 'VSSL_BLS.BL_SEQ.WHEN-NEW-ITEM-INSTANCE'): (None, None, None, None, 'DROPPED', 'same as MFST_NBR.WHEN-NEW-ITEM-INSTANCE'),
    ('TRIGGER', 'VSSL_BLS.BL_SHPMT_GNRL_DESC.WHEN-NEW-ITEM-INSTANCE'): (
        'DA', 'BL_SEQ WHEN-VALIDATE-ITEM (Submit EXECUTE_QUERY)', P, None, 'MAPPED', ':GLOBAL.EXEC_QUERY_NOW -> EXECUTE_QUERY'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.PRE-QUERY'): ('PROCESS', 'SEA_BL_ACTN_RPTS PRE-QUERY', P,
                                                'SPSS2400.SEA_BL_ACTN_RPTS_PRE_QUERY', 'MAPPED', 'report key from SEA_BL_ACTNS (D2)'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.POST-QUERY'): ('PROCESS', 'SEA_BL_ACTN_RPTS POST-QUERY', P,
                                                 'SPSS2400.SEA_BL_ACTN_RPTS_POST_QUERY', 'MAPPED',
                                                 'bank / branch names; query only when RPT_STA <> 1 -> SEA_BL_ACTN_RPTS_IS_READ_ONLY'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE'): ('PROCESS', 'SEA_BL_ACTN_RPTS WHEN-NEW-RECORD-INSTANCE', P,
                                                               'SPSS2400.SEA_BL_ACTN_RPTS_NEW_RECORD', 'MAPPED',
                                                               'defaults of a new report + RPT_TYPE_DESC'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.PRE-BLOCK'): ('REGION', 'SEA_BL_ACTN_RPTS display condition (PNLTY_STA <> 0)', P,
                                                'SPSS2400.SEA_BL_ACTN_RPTS_PRE_INSERT', 'MAPPED', 'no report for a normal BL'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.PRE-INSERT'): ('PROCESS', 'SEA_BL_ACTN_RPTS PRE-INSERT', P,
                                                 'SPSS2400.SEA_BL_ACTN_RPTS_PRE_INSERT', 'MAPPED', 'sequence + activities'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.POST-INSERT'): ('PROCESS', 'SEA_BL_ACTN_RPTS POST-INSERT', P,
                                                  'SPSS2400.SEA_BL_ACTN_RPTS_POST_INSERT', 'MAPPED', 'SEA_BL_ACTNS 10 / 11'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.PRE-UPDATE'): ('PROCESS', 'SEA_BL_ACTN_RPTS PRE-UPDATE', P,
                                                 'SPSS2400.SEA_BL_ACTN_RPTS_PRE_UPDATE', 'MAPPED', 'payment checks, RPT_STA 3'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.POST-UPDATE'): ('PROCESS', 'ADJ_FUNS (Before Header after the branch)', P,
                                                  'SPSS2400.ADJ_FUNS', 'MAPPED', 'field locks = Read Only conditions'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.PRE-DELETE'): ('PROCESS', 'SEA_BL_ACTN_RPTS PRE-DELETE', P,
                                                 'SPSS2400.SEA_BL_ACTN_RPTS_PRE_DELETE', 'MAPPED', 'SEA_BL_ACTNS + activities'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.KEY-DELREC'): ('PROCESS', 'SEA_BL_ACTN_RPTS PRE-DELETE', P,
                                                 'SPSS2400.SEA_BL_ACTN_RPTS_PRE_DELETE', 'MAPPED',
                                                 'Delete Allowed (RPT_STA 1); CGRI$ check satisfied after PRE-DELETE'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.KEY-CLRBLK'): ('BUTTON', 'P0 CLEAR', 0, None, 'MAPPED', 'f345 page 0 CLEAR'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.ON-ERROR'): ('MESSAGE', 'SBAR_SRT_FK_02291, SBAR_SDP_FK, SBAR_BR_FK, SBA_SBAR_FK', None, None,
                                               'MAPPED', 'Text Messages (FORMS_APX.apex_error_handler)'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.RPT_DT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'RPT_DT VALIDATION + DA RPT_DT WHEN-VALIDATE-ITEM', P,
                                                               'SPSS2400.RPT_DT_VALIDATION', 'MAPPED', 'Hijri, 18-175'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.PNLTY_FEES.WHEN-VALIDATE-ITEM'): (
        'VALIDATION', 'PNLTY_FEES VALIDATION + DA PNLTY_FEES WHEN-VALIDATE-ITEM', P, 'SPSS2400.PNLTY_FEES_VALIDATION', 'MAPPED', '18-1'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'REV_DT VALIDATION + DA REV_DT WHEN-VALIDATE-ITEM', P,
                                                               'SPSS2400.REV_DT_VALIDATION', 'MAPPED', 'Hijri, 18-180, 18-185'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.RCPT_TYPE.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                   'CGFK$CHK receipt look-up of a non-displayed item (W message)'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.RCPT_NBR.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'NULL'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL'): ('ITEM', 'P2400_NEW_BANK_LOV_BUT (Popup LOV LOV_COLL_DURTNS)', P,
                                                          'SPSS2400.NEW_BANK_LOV_BUT_PRESSED', 'MAPPED', 'CALL_BANK_LOV (D4)'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.BANK_CD.WHEN-VALIDATE-ITEM'): ('ITEM', 'P2400_NEW_BANK_LOV_BUT (Popup LOV LOV_COLL_DURTNS)', P,
                                                                'SPSS2400.NEW_BANK_LOV_BUT_PRESSED', 'MAPPED',
                                                                'bank without branch -> CALL_BANK_LOV; BANK_CD chosen by the LOV only (D4)'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.BANK_CD.WHEN-NEW-ITEM-INSTANCE'): ('ITEM', 'P2400_NEW_BANK_LOV_BUT (Popup LOV)', P, None, 'MAPPED',
                                                                    'CALL_BANK_LOV when not valid (D4)'),
    ('TRIGGER', 'SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED'): (
        'DA', 'NEW_BANK_LOV_BUT WHEN-BUTTON-PRESSED', P, 'SPSS2400.NEW_BANK_LOV_BUT_PRESSED', 'MAPPED', 'CALL_BANK_LOV'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): ('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS2400.EXEC_FUNS / CALL_FUNCTION', 'MAPPED', FUN),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('DA', 'FUNCTION CONFIRMED', P, 'SPSS2400.CALL_FUNCTION', 'MAPPED', 'TMPLT dispatch'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): ('PROCESS', 'ADJ_FUNS', P, 'SPSS2400.ADJ_FUNS', 'MAPPED', 'allow-list P2400_ADJ_FUNS'),
    ('PROGRAM_UNIT', 'UPDT_CNTNR_STA_CD'): ('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS2400.EXEC_FUNS (updt_cntnr_sta_cd)', 'MAPPED',
                                            'APPLY_FULL_SHORT'),
    ('PROGRAM_UNIT', 'CLR_BLK'): (None, None, None, None, 'DROPPED', 'CANCEL_PNLTY: nothing saved to clear'),
    ('PROGRAM_UNIT', 'CALL_MFST_LOV'): ('PAGE', 'SPSS2400_SEARCH (240001)', S, None, 'MAPPED', 'LOV form LOV_VSSL_MFSTS (D1)'),
    ('PROGRAM_UNIT', 'CALL_BLS_LOV'): ('PAGE', 'SPSS2400_SEARCH (240001)', S, None, 'MAPPED', 'LOV form LOV_VSSL_BLS'),
    ('PROGRAM_UNIT', 'CALL_BANK_LOV'): ('LOV', 'LOV_COLL_DURTNS', None, 'LOV_APX.LOV_COLL_DURTNS', 'MAPPED', 'LOV form LOV_COLL_DURTNS'),
    ('PROGRAM_UNIT', 'ENABLE_PAYMENT_FIELDS'): ('ITEM', 'Read Only conditions RCPT_NBR / REV_DT / NEW_BANK_LOV_BUT', P, None,
                                                'MAPPED', 'P2400_PAYMENT_UPDATE'),
    ('PROGRAM_UNIT', 'ENABLE_NON_PAYMENT_FIELDS'): ('ITEM', 'Read Only conditions RPT_NOTE / PNLTY_FEES', P,
                                                    'SPSS2400.SEA_BL_ACTN_RPTS_IS_READ_ONLY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_MFST_TYPES, LOV_BL_STATUS, LOV_BL_STAGES, LOV_PNLTY_STATUS, '
                                                      'LOV_RESPONSIBLE_COMMET, LOV_RPT_STA', None, 'LOV_APX.REFERENCE_CODES',
                                                      'MAPPED', 'SHPMT_TYPE / BL_TYPES / RCPT_TYPE lists of hidden items not needed'),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BLS_VB_VM_FK'): ('PROCESS', 'POST-QUERY', P, 'SPSS2400.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BLS_VB_SHAG_FK'): ('PROCESS', 'POST-QUERY', P, 'SPSS2400.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BLS_VB_BO_FK'): ('PROCESS', 'POST-QUERY', P, 'SPSS2400.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR'): ('PROCESS', 'SEA_BL_ACTN_RPTS POST-QUERY', P,
                                                          'SPSS2400.SEA_BL_ACTN_RPTS_POST_QUERY', 'MAPPED', ''),
}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'CGTE$CHECK_CONSTRAINT_VIO', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT',
           'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV',
           'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'VSSL_BLS.%s' % n: 'P2400_%s' % n for n in (
    'PORT_CD2', 'PORT_NAME', 'MFST_NBR', 'MFST_DT', 'MFST_TYPE', 'BL_SEQ', 'BL_NBR', 'BL_SHPMT_GNRL_DESC', 'SHPG_AGNT_NBR2',
    'AGNT_ARBC_NAME', 'OWNER_NBR2', 'OWNER_NAME', 'BL_STA_CD', 'BL_STG_CD', 'PNLTY_STA')}
ITEM_MAP['VSSL_BLS.MFST_LOV_BUT'] = 'page 0 SEARCH (page 240001)'
ITEM_MAP['VSSL_BLS.BL_LOV_BUT'] = 'page 0 SEARCH (page 240001)'
ITEM_MAP.update({'SEA_BL_ACTN_RPTS.%s' % n: 'P2400_%s' % n for n in (
    'RPT_NBR', 'RPT_DT', 'L_SRT_RPT_TYPE_DESC', 'RPT_TYPE_CD', 'RESPONS_COMMTE_CD', 'RPT_NOTE', 'PNLTY_FEES', 'RPT_STA',
    'RCPT_NBR', 'REV_DT', 'RCPT_TYPE', 'PORT_CD', 'BANK_CD', 'NEW_BANK_LOV_BUT', 'BANK_NAME', 'BANK_BRNCH_CD',
    'L_BBC_BANK_BRNCH_NAME')})
ITEM_MAP['SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT'] = 'P2400_NEW_BANK_LOV_BUT (Popup LOV LOV_COLL_DURTNS)'
PARAMS = {'P_CURR_PORT_CD': ('APP_ITEM', 'P_CURR_PORT_CD'), 'P_PORT_TYPE': ('APP_ITEM', 'P_PORT_TYPE'),
          'P_JOB_ID': ('APP_ITEM', 'V_JOB_ID'), 'P_MODULE_ID': ('ITEM', 'P2400_MODULE_ID')}
PARAMS.update({x: ('ITEM', 'P2400_' + x) for x in ('P_MFST_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT', 'P_BL_SEQ')})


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
                        'Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB'))
    for lv in fm.findall(NS + 'LOV'):
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer LOV never shown (KEY-LISTVAL guard only)'))
    for al in fm.findall(NS + 'Alert'):
        out.append(('ALERT', al.get('Name'), None, None, None, None, 'DROPPED', 'OLB alert -> FORMS_APX messages / apex.message.confirm'))
    for p in fm.findall(NS + 'ModuleParameter'):
        n = p.get('Name')
        if n in PARAMS:
            out.append(('PARAMETER', n, PARAMS[n][0], PARAMS[n][1], P if PARAMS[n][0] == 'ITEM' else None, None, 'MAPPED',
                        'caller parameter (page_url P2400_P_*)' if n.startswith('P_MFST') or n == 'P_BL_SEQ' else 'f345 session state'))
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
             '-- SPSS2400 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS2400/SPSS2400_apex_page_spec.md section 14)',
             '-- Form    : SPSS2400.fmb (محاضر الزيادة والنقص للبوالص الواردة)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-01', '-- Version : 1.0 (step 03, package SPSS2400 version 001)',
             '-- Generated by work/SPSS2400/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS2400';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS2400';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS2400', 'SPSS', 'SPSS', 203530, 2400, 240001, 'SPSS2400',",
             "     'SPSS2400', 'MEDIUM', 'DESIGN', NULL, NULL,",
             "     'محاضر الزيادة والنقص (VSSL_BLS + SEA_BL_ACTN_RPTS) - pages 2400, 240001; package SPSS2400 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS2400', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS2400_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS2400_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS2400', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
