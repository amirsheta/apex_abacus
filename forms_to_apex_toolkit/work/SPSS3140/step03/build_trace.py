# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS3140 traceability (step 03): every Forms object of forms/SPSS/SPSS3140_fmb.xml -> APEX component.
Writes registry/SPSS3140_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS3140/step03/trace.md
(section 14 of analysis/SPSS3140/SPSS3140_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS3140/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS3140_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P = 3140

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'SEARCH_BLK'): ('REGION', 'SEARCH_BLK (static region)', P, None, 'MAPPED', 'control block: SEARCH_CNTNR'),
    ('BLOCK', 'VC'): ('REGION', 'VC (Form VSSL_CNTNRS, key ROWID, query only)', P, 'SPSS3140.PRE_QUERY', 'MAPPED',
                      'WHERE CNTNR_MRK LIKE :SEARCH_CNTNR, MFST_TYPE IN (2, 6), CNTNR_STA_CD 0, ORDER BY MFST_DT DESC (first '
                      'record; the others on page 314001)'),
    ('BLOCK', 'VBI'): ('REGION', 'VBI (read-only IG)', P, None, 'MAPPED',
                       'VSSL_BL_ITEMS of the container; selected row = current record (P3140_BL_SEQ2 / ITEM_SEQ2)'),
    ('BLOCK', 'BL_ITEM_ENT'): ('REGION', 'BL_ITEM_ENT (static region)', P, None, 'MAPPED',
                               'non-database control block of EXEC_FUNS ALLOW_CNTNR_ENTRY'),
    ('BLOCK', 'TITLE'): ('REGION', 'VC_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'WHEN-NEW-FORM-INSTANCE', P, 'SPSS3140.WHEN_NEW_FORM_INSTANCE',
                                                 'MAPPED', 'ENTRY_DT / ENTRY_TYPE_CD defaults; hidden exit items = DA '
                                                 'ENTRY_LOC_CD WHEN-LIST-CHANGED on load; NIB frame code = f345'),
    ('TRIGGER', 'FORM.KEY-F9'): ('REGION', 'FUNCS (page 0 drawer)', 0, 'SPSS3140.ADJ_FUNS', 'MAPPED', 'side menu + ADJ_FUNS'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'PRE-DELETE', P, 'SPSS3140.PRE_DELETE', 'MAPPED', 'page 0 DELETE refused'),
    ('TRIGGER', 'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM'): ('DA', 'SEARCH_CNTNR KEY-NEXT-ITEM + process EXECUTE-QUERY + '
                                                          'SEARCH_CNTNR KEY-NEXT-ITEM', P,
                                                          'SPSS3140.PRE_QUERY / SEARCH_CNTNR_KEY_NEXT_ITEM', 'MAPPED',
                                                          'Submit EXECUTE_QUERY; JOIN_EXP_DEC_DATA statistical declaration (D2)'),
    ('TRIGGER', 'VC.POST-QUERY'): ('PROCESS', 'POST-QUERY + DA POST-QUERY MESSAGE', P, 'SPSS3140.POST_QUERY', 'MAPPED',
                                   'type meaning, already-out alert, yard times, container type'),
    ('TRIGGER', 'VC.PRE-QUERY'): ('PAGE', 'SPSS3140_SEARCH (314001)', 314001, None, 'MAPPED',
                                  'CGFK$DEFAULT_WHERE QBE on CNTNR_TYPE -> search text of 314001'),
    ('TRIGGER', 'VC.MFST_TYPE3.POST-CHANGE'): ('PROCESS', 'POST-QUERY', P, 'SPSS3140.POST_QUERY', 'MAPPED',
                                               'CG_REF_CODES MFST_TYPES meaning'),
    ('TRIGGER', 'VC.MFST_DT3.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'Hijri check of a query-only item'),
    ('TRIGGER', 'VBI.POST-QUERY'): ('REGION', 'VBI grid SQL (outer joins VSSL_BLS, DECLARATIONS, IMPORTERS)', P, None, 'MAPPED',
                                    'CGFK$QRY_VBI_VBI_VB_FK'),
    ('TRIGGER', 'VBI.PRE-QUERY'): ('REGION', 'VBI grid search', P, None, 'MAPPED', 'QBE on BL_NBR -> IG search'),
    ('TRIGGER', 'VBI.DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'Hijri check of a query-only item'),
    ('TRIGGER', 'BL_ITEM_ENT.PRE-INSERT'): (None, None, None, None, 'DROPPED',
                                            'non-database control block: never fires in Forms (dead code)'),
    ('TRIGGER', 'BL_ITEM_ENT.POST-INSERT'): (None, None, None, None, 'DROPPED',
                                             'non-database control block: never fires in Forms (SADR_INI is run by EXEC_FUNS)'),
    ('TRIGGER', 'BL_ITEM_ENT.POST-UPDATE'): (None, None, None, None, 'DROPPED', 'non-database control block: never fires'),
    ('TRIGGER', 'BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'ENTRY_DT VALIDATION + DA ENTRY_DT WHEN-VALIDATE-ITEM',
                                                             P, 'SPSS3140.ENTRY_DT_VALIDATION', 'MAPPED', 'HIJDATE.VALID_HIJ_DATE'),
    ('TRIGGER', 'BL_ITEM_ENT.ENTRY_LOC_CD.WHEN-LIST-CHANGED'): ('DA', 'ENTRY_LOC_CD WHEN-LIST-CHANGED', P, None, 'MAPPED',
                                                               '4: show the exit request items, else hide + clear'),
    ('TRIGGER', 'BL_ITEM_ENT.EXIT_REQ_NBR.KEY-LISTVAL'): ('DA', 'EXIT_REQ_NBR WHEN-VALIDATE-ITEM (Popup LOV P3140_EXIT_REQ_NBR_PK)', P,
                                                          'SPSS3140.EXIT_REQ_NBR_VALIDATE_ITEM', 'MAPPED',
                                                          'CALL_OUT_REQ_NBR_LOV; :GLOBAL.OUT_REQ_NBR / OUT_REQ_DT = Additional Outputs'),
    ('TRIGGER', 'BL_ITEM_ENT.BTN_LOV.WHEN-BUTTON-PRESSED'): ('ITEM', 'P3140_EXIT_REQ_NBR_PK (Popup LOV button)', P, None, 'MAPPED',
                                                             'GO_ITEM + LIST_VALUES'),
    ('TRIGGER', 'BL_ITEM_ENT.OPERATION_YARD_IN.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'NULL (code commented out)'),
    ('TRIGGER', 'BL_ITEM_ENT.OPERATION_YARD_OUT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'NULL (code commented out)'),
    ('TRIGGER', 'BL_ITEM_ENT.EXIT_REQ_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'item not entrable'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): ('PROCESS', 'EXECUTE-FUNCTION (+ DA <code> EXECUTE-FUNCTION)', P, 'SPSS3140.EXEC_FUNS', 'MAPPED',
                                    'ALLOW_CNTNR_ENTRY / DELET_CONTNR_ENTRY'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): ('PROCESS', 'ADJ_FUNS', P, 'SPSS3140.ADJ_FUNS', 'MAPPED', 'NULL in Forms: every function enabled'),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('REGION', 'FUNCS (page 0 drawer)', 0, 'SPSS3140.EXEC_FUNS', 'MAPPED', 'TMPLT dispatch'),
    ('PROGRAM_UNIT', 'DO_INSERT_IN_BL_IT_ENTRY'): ('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS3140.EXEC_FUNS (do_insert_in_bl_it_entry)',
                                                   'MAPPED', 'private member'),
    ('PROGRAM_UNIT', 'DEL_BL_IT_ENTRY'): ('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS3140.EXEC_FUNS (del_bl_it_entry)', 'MAPPED',
                                          'private member; every item of the container (D5)'),
    ('PROGRAM_UNIT', 'CHECK_BEFORE_INSERT'): ('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS3140.EXEC_FUNS (check_before_insert)',
                                              'MAPPED', 'private member (+ check_delivery_order)'),
    ('PROGRAM_UNIT', 'SADR_INI'): ('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS3140.EXEC_FUNS (sadr_ini)', 'MAPPED',
                                   'private member (as SPSS3120)'),
    ('PROGRAM_UNIT', 'CALL_OUT_REQ_NBR_LOV'): ('LOV', 'LOV_BA_OUT_REQS (Popup LOV P3140_EXIT_REQ_NBR_PK + Additional Outputs)', P,
                                               'SPSS3140.EXIT_REQ_NBR_VALIDATE_ITEM', 'MAPPED',
                                               'LOV form LOV_BA_OUT_REQS; R = number-Hijri date (UI-LOV-003); then the items Popup LOV opens'),
    ('PROGRAM_UNIT', 'CALL_OUT_ITEMS_LOV'): ('LOV', 'LOV_BA_OUT_ITEMS (Popup LOV P3140_OUT_ITEM_SEQ)', P, None, 'MAPPED',
                                             'LOV form LOV_BA_OUT_ITEMS (MISSING SOURCE, D4)'),
    ('PROGRAM_UNIT', 'CGFK$QRY_VC_VC_CT_FK'): ('PROCESS', 'POST-QUERY', P, 'SPSS3140.POST_QUERY', 'MAPPED', 'container type'),
    ('PROGRAM_UNIT', 'CGFK$QRY_VBI_VBI_VB_FK'): ('REGION', 'VBI grid SQL', P, None, 'MAPPED', 'BL / declaration / importer'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_BL_ITEM_ENTRY_LOC (SPSS3120)', None, None, 'MAPPED',
                                                      'CG_REF_CODES BL_ITEM_ENTRY_LOC; ENTRY_TYPES = hidden ENTRY_TYPE_CD 1'),
}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'CG$SPSS3140_PROD_GLOBALS', 'CGBS$TOGGLE', 'CGBS$SET_QUERY_MODE', 'CGBS$MESSAGE_QUERY_MODE',
           'CGTE$CHECK_CONSTRAINT_VIO', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT', 'MOUSE_CLICK', 'TOGGEL_WND',
           'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV', 'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG',
           'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'SEARCH_BLK.SEARCH_CNTNR': 'P3140_SEARCH_CNTNR'}
ITEM_MAP.update({'VC.%s' % n: 'P3140_%s' % n for n in ('MFST_NBR3', 'MFST_DT3', 'MFST_TYPE3', 'MEAN_MFST_TYPE3', 'CNTNR_SEQ2',
                                                        'CNTNR_MRK', 'PORT_CD3', 'L_CNTT_CNTNR_TYPE', 'CNTNR_TYPE_CD')})
ITEM_MAP.update({'VBI.%s' % n: 'VBI column %s' % n for n in (
    'ITEM_SEQ2', 'BL_SEQ2', 'L_VB_BL_NBR', 'ITEM_GDS_DESC', 'DCLTN_DCLTN_NBR', 'DCLTN_DCLTN_DT', 'IMP2_ARBC_IMPR_NAME',
    'DCLTN_AGENT_NBR')})
ITEM_MAP.update({'BL_ITEM_ENT.%s' % n: 'P3140_%s' % n for n in (
    'ENTRY_DT', 'ENTRY_LOC_CD', 'ENTRY_TYPE_CD', 'ENTRY_RMRKS', 'OPERATION_YARD_IN', 'OPERATION_YARD_OUT', 'EXIT_REQ_NBR',
    'EXIT_REQ_DT', 'OUT_ITEM_SEQ')})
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
                out.append(('ITEM', n, 'IG_COLUMN' if n.startswith('VBI.') else 'ITEM', ITEM_MAP[n], P, None, 'MAPPED', ''))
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
        if n == 'P_CURR_PORT_CD':
            out.append(('PARAMETER', n, 'APP_ITEM', n, None, None, 'MAPPED', 'application item of f345'))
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
        why = ('query-only blocks: FRM / privilege texts -> FORMS_APX.apex_error_handler' if 'ON-ERROR' in name else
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
             '-- SPSS3140 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS3140/SPSS3140_apex_page_spec.md section 14)',
             '-- Form    : SPSS3140.fmb (دخول الحاويات - الصادر)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-02', '-- Version : 1.0 (step 03, package SPSS3140 version 001)',
             '-- Generated by work/SPSS3140/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS3140';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS3140';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS3140', 'SPSS', 'SPSS', 203530, 3140, 3140, 'SPSS3140',",
             "     'SPSS3140', 'MEDIUM', 'DESIGN', NULL, NULL,",
             "     'دخول الحاويات - الصادر (SEARCH_BLK + VC + VBI + BL_ITEM_ENT) - pages 3140, 314001; "
             "package SPSS3140 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS3140', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS3140_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS3140_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS3140', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
