# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS3130 traceability (step 03): every Forms object of forms/SPSS/SPSS3130_fmb.xml -> APEX component.
Writes registry/SPSS3130_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS3130/step03/trace.md
(section 14 of analysis/SPSS3130/SPSS3130_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS3130/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS3130_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P = 3130

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'VSSL_MFSTS'): ('REGION', 'VSSL_MFSTS (Form, key ROWID, query only)', P, None, 'MAPPED',
                              'header, WHERE NVL(:PARAMETER.P_MFST_*), ORDER BY MFST_DT DESC, MFST_NBR DESC; no DML'),
    ('BLOCK', 'VSSL_BLS'): ('REGION', 'VSSL_BLS (editable IG, u)', P, 'SPSS3130.VSSL_BLS_SAVE_ROW', 'MAPPED',
                            '4 rows, ORDER BY BL_SEQ (column sort), CGBS$ detail of VSSL_MFSTS; read only when P_QUERY_ONLY = 1'),
    ('BLOCK', 'BL_ITEMS'): ('REGION', 'BL_ITEMS (read-only IG)', P, None, 'MAPPED',
                            'VSSL_BL_ITEMS of the selected BL (P3130_BL_SEQ), ORDER BY ITEM_SEQ (column sort)'),
    ('BLOCK', 'ENTRS_SUM'): ('REGION', 'ENTRS_SUM (read-only IG)', P, None, 'MAPPED',
                             'BL_ITEM_ENTRS_SUM_VW of the selected item (P3130_ITEM_SEQ), no ORDER BY'),
    ('BLOCK', 'TITLE'): ('REGION', 'VSSL_MFSTS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS ENTRY / WHEN-CREATE-RECORD', P,
                                                 'SPSS3130.PARAMETERS_ENTRY / WHEN_CREATE_RECORD', 'MAPPED',
                                                 'caller parameters -> EXECUTE_QUERY; MFST_TYPE 2 (block WHERE, D1); NIB frame code = f345'),
    ('TRIGGER', 'FORM.PRE-FORM'): ('ITEM', 'P3130_P_QUERY_ONLY / P3130_P_BL_SEQ', P, 'SPSS3130.IS_QUERY_ONLY', 'MAPPED',
                                   'P_QUERY_ONLY = 1: grid columns read only, BLs limited to P_BL_SEQ, no functions; date '
                                   'format / help globals = f345'),
    ('TRIGGER', 'FORM.KEY-F9'): ('REGION', 'FUNCS (page 0 drawer)', 0, 'SPSS3130.ADJ_FUNS', 'MAPPED', 'side menu + ADJ_FUNS'),
    ('TRIGGER', 'FORM.ON-POPULATE-DETAILS'): ('DA', 'VSSL_BLS / BL_ITEMS SELECTION CHANGE', P, None, 'MAPPED',
                                                'CGBS$.QUERY_DETAILS -> refresh BL_ITEMS / ENTRS_SUM'),
    ('TRIGGER', 'FORM.ON-CLEAR-DETAILS'): ('DA', 'VSSL_BLS SELECTION CHANGE', P, None, 'MAPPED', 'CGBS$.CLEAR_MASTER_DETAIL'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'PRE-DELETE', P, 'SPSS3130.PRE_DELETE', 'MAPPED', 'page 0 DELETE refused (query only)'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', 'VSSL_BLS - Save Interactive Grid Data', P, 'SPSS3130.VSSL_BLS_SAVE_ROW', 'MAPPED', 'page 0 SAVE'),
    ('TRIGGER', 'TOOLBAR.SAVE.WHEN-BUTTON-PRESSED'): ('PROCESS', 'VSSL_BLS - Save Interactive Grid Data', P,
                                                      'SPSS3130.VSSL_BLS_SAVE_ROW', 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'VSSL_MFSTS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, 'SPSS3130.POST_QUERY', 'MAPPED', 'ship / agent / port names'),
    ('TRIGGER', 'VSSL_MFSTS.PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY', P, 'SPSS3130.PRE_QUERY', 'MAPPED',
                                          'EXEC_QRY_NOW globals; MFST_TYPE := 2; CGFK$DEFAULT_WHERE QBE of names -> search text of 313001'),
    ('TRIGGER', 'VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE'): ('PROCESS', 'WHEN-CREATE-RECORD', P, 'SPSS3130.WHEN_CREATE_RECORD', 'MAPPED',
                                                         'PORT_CD := P_CURR_PORT_CD + PORT_NAME'),
    ('TRIGGER', 'VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'PORT_CD VALIDATION + DA PORT_CD WHEN-VALIDATE-ITEM', P,
                                                          'SPSS3130.PORT_CD_VALIDATION / PORT_CD_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                          '18-200; CGUV$ / ship checks of a new manifest not converted (query only)'),
    ('TRIGGER', 'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM'): ('DA', 'MFST_NBR KEY-NEXT-ITEM (change of MFST_DT)', P, None,
                                                       'MAPPED', 'Popup LOV without manual entry (a typed number opens the searched list); the chosen manifest -> Submit EXECUTE_QUERY (003: MFST_NBR_WHEN_VALIDATE_ITEM not called)'),
    ('TRIGGER', 'VSSL_MFSTS.MFST_NBR.KEY-LISTVAL'): ('LOV', 'Popup LOV P3130_MFST_NBR + DA MFST_NBR KEY-NEXT-ITEM', P,
                                                     'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED',
                                                     'CALL_MFSTS_LOV; :GLOBAL.MFST_DT = Additional Output -> EXECUTE_QUERY'),
    ('TRIGGER', 'VSSL_MFSTS.VSSL_BLS_LOV_BUT.WHEN-BUTTON-PRESSED'): ('LOV', 'Popup LOV P3130_MFST_NBR', P,
                                                                     'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED',
                                                                     'button of the Popup LOV'),
    ('TRIGGER', 'VSSL_MFSTS.MFST_NBR.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                           'CGUV$CHK_VM_UK warning of a new manifest (query-only header)'),
    ('TRIGGER', 'VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                          'Hijri check + CGUV$ of an entered date: MFST_DT is display only'),
    ('TRIGGER', 'VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'item not entrable'),
    ('TRIGGER', 'VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'item not entrable'),
    ('TRIGGER', 'ENTRS_SUM.ENTRY_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                          'Hijri check of a typed date: block ENTRS_SUM is query only'),
    ('TRIGGER', 'VSSL_BLS.POST-QUERY'): ('REGION', 'VSSL_BLS grid SQL (outer join BL_OWNERS)', P, None, 'MAPPED', 'OWNER_NAME'),
    ('TRIGGER', 'BL_ITEMS.POST-QUERY'): ('REGION', 'BL_ITEMS grid SQL (outer join VSSL_CNTNRS, CNTNR_TYPES)', P, None, 'MAPPED',
                                         'container mark / type, unit from PKG_TYPES'),
    ('TRIGGER', 'BL_ITEMS.PRE-QUERY'): ('REGION', 'BL_ITEMS grid search', P, None, 'MAPPED', 'QBE on CNTNR_MRK / PKG_TYPE_DESC -> IG search'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): ('DA', '<code> EXECUTE-FUNCTION', P, 'SPSS3130.CALL_FUNCTION', 'MAPPED',
                                    'CD5 -> 9007, CD10 -> 9009, CD20 -> 9010, TRNFR_TO_LEFT -> Submit SAVE; P_QUERY_ONLY = 1 refused'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): ('PROCESS', 'ADJ_FUNS', P, 'SPSS3130.ADJ_FUNS', 'MAPPED', 'P3130_ADJ_FUNS + BL check in CALL_FUNCTION'),
    ('PROGRAM_UNIT', 'CALL_MFSTS_LOV'): ('LOV', 'SPSS3130_MANIFEST_NUMBERS (Popup LOV P3130_MFST_NBR + Additional Output); '
                                        'page 0 SEARCH 313001', P, 'LOV_APX.LOV_MANIFEST_NUMBERS', 'MAPPED',
                                        'LOV form LOV_VSSL_MFSTS; R = number, cascading parent PORT_CD'),
    ('PROGRAM_UNIT', 'CALL_BL_CNTNRS_LOV'): ('PAGE', 'LOV_BL_CNTNRS (9007, SPSS2120)', 9007, 'SPSS3130.CALL_FUNCTION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CALL_BL_ITEMS_LOV'): ('PAGE', 'LOV_VSSL_BL_ITEMS (9009, SPSS2130)', 9009, 'SPSS3130.CALL_FUNCTION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CALL_BL_DLVRY_LOV'): ('PAGE', 'LOV_BL_DLVRY (9010, SPSS2130)', 9010, 'SPSS3130.CALL_FUNCTION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('REGION', 'FUNCS (page 0 drawer)', 0, 'SPSS3130.CALL_FUNCTION', 'MAPPED', 'TMPLT dispatch'),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_MFSTS_VM_SHP_FK'): ('PROCESS', 'POST-QUERY', P, 'SPSS3130.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK'): ('PROCESS', 'POST-QUERY', P, 'SPSS3130.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_MFSTS_VM_SDP_FK'): ('PROCESS', 'POST-QUERY', P, 'SPSS3130.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$CHK_VSSL_MFSTS_VM_SDP_FK'): ('VALIDATION', 'PORT_CD VALIDATION', P, 'SPSS3130.PORT_CD_VALIDATION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BLS_VB_BO_FK'): ('REGION', 'VSSL_BLS grid SQL', P, None, 'MAPPED', 'outer join BL_OWNERS'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BL_ITEMS_VBI_VC_FK'): ('REGION', 'BL_ITEMS grid SQL', P, None, 'MAPPED', 'outer join VSSL_CNTNRS'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BL_ITEMS_VBI_PT_FK'): ('REGION', 'BL_ITEMS grid SQL', P, None, 'MAPPED', 'outer join PKG_TYPES'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_MFST_TYPES, LOV_MFST_STATUS, LOV_BL_STATUS', None, None, 'MAPPED',
                                                      'CG_REF_CODES lists (existing 203530 LOVs)'),
}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'CG$SPSS3130_GLOBALS', 'CGBS$TOGGLE', 'CGBS$SET_QUERY_MODE', 'CGBS$MESSAGE_QUERY_MODE',
           'CGTE$CHECK_CONSTRAINT_VIO', 'CGFK$CHK_VSSL_MFSTS_VM_SHP_FK', 'CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK', 'CGUV$CHK_VM_UK',
           'CGUV$CHK_VM_ARVL_UK', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT', 'MOUSE_CLICK', 'TOGGEL_WND',
           'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV', 'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG',
           'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {   # block.item -> APEX name
    'VSSL_MFSTS.%s' % n: 'P3130_%s' % n for n in ('PORT_CD', 'PORT_NAME', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'MFST_STG_CD',
                                                  'SHIP_CD2', 'VSSL_ARBC_NAME2', 'SHPG_AGNT_NBR2', 'AGNT_ARBC_NAME', 'VYG_NBR',
                                                  'ARRVL_DT', 'UNLD_DT')}
ITEM_MAP.update({'VSSL_BLS.%s' % n: 'VSSL_BLS column %s' % n for n in (
    'BL_SEQ', 'BL_NBR', 'OWNER_NBR2', 'OWNER_NAME', 'BL_SHPMT_GNRL_DESC', 'BL_TOT_ITEMS', 'BL_CNTNRS_QTY', 'BL_STA_CD')})
ITEM_MAP.update({'BL_ITEMS.%s' % n: 'BL_ITEMS column %s' % n for n in (
    'ITEM_SEQ', 'ITEM_MARK', 'ACTL_QTY', 'L_PT_PKG_TYPE_DESC', 'ACTL_WGT', 'CNTNR_SEQ', 'L_VC_CNTNR_MRK', 'L_CNTT_CNTNR_TYPE')})
ITEM_MAP.update({'ENTRS_SUM.%s' % n: 'ENTRS_SUM column %s' % n for n in ('ENTRY_DT', 'QTY_SUM', 'WT_SUM')})
U = lambda s: html.unescape(html.unescape(s or ''))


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
                out.append(('ITEM', n, 'ITEM' if n.startswith('VSSL_MFSTS') else 'IG_COLUMN', ITEM_MAP[n], P, None, 'MAPPED', ''))
            else:
                out.append(('ITEM', n, None, None, None, None, 'DROPPED',
                            'not displayed (Visible = false) / LOV button of a hidden item / key copied from the master'))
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
                        'frame / Designer runtime unit (f345, FORMS_APX, page 0)' if n in DROP_PU else 'not used'))
    for lv in fm.findall(NS + 'LOV'):
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'LOV of a hidden item'))
    for al in fm.findall(NS + 'Alert'):
        out.append(('ALERT', al.get('Name'), None, None, None, None, 'DROPPED', 'OLB alert -> FORMS_APX messages'))
    for p in fm.findall(NS + 'ModuleParameter'):
        n = p.get('Name')
        if n in ('P_MFST_PORT_CD', 'P_MFST_NBR', 'P_MFST_DT', 'P_CURR_PORT_CD'):
            out.append(('PARAMETER', n, 'APP_ITEM', n, None, None, 'MAPPED', 'application item of 203530'))
        elif n in ('P_QUERY_ONLY', 'P_BL_SEQ'):
            out.append(('PARAMETER', n, 'ITEM', 'P3130_' + n, P, None, 'MAPPED', 'page item set by the caller URL (FORM.PRE-FORM)'))
        elif n == 'P_MFST_TYPE':
            out.append(('PARAMETER', n, None, None, None, None, 'DROPPED', 'default 2, block WHERE MFST_TYPE = 2 (D1)'))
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
        why = ('constraint texts -> FORMS_APX.apex_error_handler (VB_* Text Messages of SPSS2120)' if 'ON-ERROR' in name else
               'Forms keyboard / LOV guard / help / frame (NIB) -> f345 page 0 and APEX built-ins')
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
             '-- SPSS3130 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS3130/SPSS3130_apex_page_spec.md section 14)',
             '-- Form    : SPSS3130.fmb (البوالص المفتوحة والمتروكة - الصادر - function SPSS6100)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-01', '-- Version : 1.0 (step 03, package SPSS3130 version 001)',
             '-- Generated by work/SPSS3130/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS3130';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS3130';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS3130', 'SPSS', 'SPSS', 203530, 3130, 3130, 'SPSS3130',",
             "     'SPSS3130', 'MEDIUM', 'DESIGN', NULL, NULL,",
             "     'البوالص المفتوحة والمتروكة - الصادر (VSSL_MFSTS + VSSL_BLS + BL_ITEMS + ENTRS_SUM) - pages 3130, 313001 "
             "(9007, 9009, 9010 reused); package SPSS3130 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS3130', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS3130_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS3130_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS3130', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
