# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS3142 traceability (step 03): every Forms object of forms/SPSS/SPSS3142_fmb.xml -> APEX component.
Writes registry/SPSS3142_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS3142/step03/trace.md
(section 14 of analysis/SPSS3142/SPSS3142_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS3142/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS3142_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P = 3142

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'CNTNRS_IN_OUT_REQUEST'): ('REGION', 'CNTNRS_IN_OUT_REQUEST (Form, key ROWID, i:u)', P, None, 'MAPPED',
                                         'WHERE CNTNR_REQ_TYPE = 2 AND PORT_CD = P_CURR_PORT_CD (P0_PAGE_PK CHECK, search page 314201); Delete Allowed = false'),
    ('BLOCK', 'TITLE'): ('REGION', 'CNTNRS_IN_OUT_REQUEST_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS empty)'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.KEY-ENTQRY'): ('PAGE', 'SPSS3142_SEARCH', 314201, None, 'MAPPED', 'Enter-Query -> page 0 SEARCH opens 314201'),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): ('PAGE', 'SPSS3142_SEARCH', 314201, None, 'MAPPED', 'Execute-Query -> search page / link'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'PRE-DELETE', P, 'SPSS3142.PRE_DELETE', 'MAPPED', 'Delete Allowed = false: page 0 DELETE refused'),
    ('TRIGGER', 'FORM.KEY-F5'): ('BUTTON', 'P0 SAVE / CREATE', 0, None, 'MAPPED', 'commit -> page 0 SAVE / CREATE + Process form'),
    ('TRIGGER', 'FORM.KEY-CLRFRM'): ('BUTTON', 'P0 CLEAR', 0, None, 'MAPPED', 'clear form -> page 0 CLEAR'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS / HEADER TITLE', P, None, 'MAPPED',
                                                 'frame setup -> f345; CG$WHEN_NEW_FORM_INSTANCE -> shared LOVs'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.ON-ERROR'): ('TEXT_MESSAGE', 'COCUSTOMS_REP_FK, COCUSTOMS_CNTT_FK', None, None, 'MAPPED',
                                                    'FK texts MSGGETTEXT 13 -> SPSS3141 Text Messages, reused (FORMS_APX.apex_error_handler)'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.PRE-INSERT'): ('PROCESS', 'PRE-INSERT', P, 'SPSS3142.PRE_INSERT', 'MAPPED',
                                                      'ISN = GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, CNTNR_IN_OUT_REQ_SEQ)'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.KEY-DUPREC'): (None, None, None, None, 'DROPPED', 'no Duplicate Record in APEX'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, 'SPSS3142.POST_QUERY', 'MAPPED',
                                                      'port / representative / container type names'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.PRE-RECORD'): ('ITEM', 'P3142_REQ_STATUS Read Only', P, 'SPSS3142.REQ_STATUS_IS_READ_ONLY',
                                                      'MAPPED', 'block not updatable once approved / rejected; PRE_UPDATE refuses too'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.PRE-UPDATE'): ('PROCESS', 'PRE-UPDATE', P, 'SPSS3142.PRE_UPDATE', 'MAPPED',
                                                      'INS_CNTNRS_MOVMENTS when the status changes'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.PORT_CD.KEY-LISTVAL'): ('DA', 'PORT_CD KEY-LISTVAL', P, 'SPSS3142.CALL_PORTS_LOV', 'MAPPED',
                                                               'Popup LOV LOV_SD_PORTS + FOS name; VALIDATION PORT_CD (D1)'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.REP_NBR.KEY-LISTVAL'): ('DA', 'REP_NBR KEY-LISTVAL', P, 'SPSS3142.CALL_REP_LOV', 'MAPPED',
                                                               'Popup LOV LOV_REPS + FOS name'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-LISTVAL'): ('DA', 'CNTNER_TYPE_CD KEY-LISTVAL', P,
                                                                      'SPSS3142.CALL_CNTNR_TYPE_LOV', 'MAPPED',
                                                                      'Popup LOV LOV_CNTNR_TYPES (active types, D2) + FOS name'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.REQ_DATE.KEY-LISTVAL'): ('ITEM', 'P3142_REQ_DATE (Date Picker)', P, None, 'MAPPED', 'calendar'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.REQ_DATE.KEY-F4'): ('ITEM', 'P3142_REQ_DATE (Date Picker)', P, None, 'MAPPED', 'calendar'),
    ('TRIGGER', 'CNTNRS_IN_OUT_REQUEST.REQ_DATE.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'body commented out (NULL;)'),
    ('PROGRAM_UNIT', 'INS_CNTNRS_MOVMENTS'): ('PACKAGE', 'SPSS3142.INS_CNTNRS_MOVMENTS', None, 'SPSS3142.INS_CNTNRS_MOVMENTS',
                                             'MAPPED', 'called by PRE_UPDATE (exit request: movement 3 -> 9)'),
    ('PROGRAM_UNIT', 'CGUI$GET_NEXT_CNTNR_IN_OUT_REQ'): ('PACKAGE', 'SPSS3142.PRE_INSERT', None, 'SPSS3142.PRE_INSERT', 'MAPPED', 'sequence'),
    ('PROGRAM_UNIT', 'CGTE$CHECK_CONSTRAINT_VIO'): ('TEXT_MESSAGE', 'COCUSTOMS_PK', None, None, 'MAPPED', 'MSGGETTEXT 6 -> SPSS3141 Text Message, reused'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_CNTNR_REQ_TYPE, LOV_IN_OUT_CNTNR_STAT', None, None, 'MAPPED',
                                                      'LOV_APX.REFERENCE_CODES (SPSS3141 LOVs, reused)'),
    ('PROGRAM_UNIT', 'CALL_PORTS_LOV'): ('PACKAGE', 'SPSS3142.CALL_PORTS_LOV + LOV_SD_PORTS', P, 'SPSS3142.CALL_PORTS_LOV', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CALL_REP_LOV'): ('PACKAGE', 'SPSS3142.CALL_REP_LOV + LOV_REPS', P, 'SPSS3142.CALL_REP_LOV', 'MAPPED', 'LOV_APX.LOV_REPS (SPSS3141 LOV, port P_CURR_PORT_CD, D5)'),
    ('PROGRAM_UNIT', 'CALL_CNTNR_TYPE_LOV'): ('PACKAGE', 'SPSS3142.CALL_CNTNR_TYPE_LOV + LOV_CNTNR_TYPES', P,
                                             'SPSS3142.CALL_CNTNR_TYPE_LOV', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CALL_GENERAL_LOV'): ('LOV', 'Popup LOV (APEX built-in)', P, None, 'MAPPED', 'generic LOV form -> Popup LOV dialogs'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): (None, None, None, None, 'DROPPED', 'empty in Forms (NULL;)'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): (None, None, None, None, 'DROPPED', 'empty in Forms (NULL;)'),
}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'KEY_CONTROL', 'PRINT_REPORT', 'EXECUTE_FUNCTION', 'TERMINATE_FUN', 'CHECK_TIMEOUT',
           'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV',
           'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'CNTNRS_IN_OUT_REQUEST.%s' % n: 'P3142_%s' % n for n in (
    'PORT_CD', 'DSP_PORT_NAME', 'CNTNR_IN_OUT_REQ_ISN', 'REP_NBR', 'DSP_REP_NAME', 'CNTNR_MRK', 'CNTNER_TYPE_CD',
    'DSP_CNTNR_TYPE_NAME', 'CNTNR_REQ_TYPE', 'REQ_DATE', 'REQ_STATUS')}
for b in ('BTN_PORT_LOV', 'BTN_REP_LOV', 'BTN_CNTNR_TYPE_LOV'):
    MAP[('ITEM', 'CNTNRS_IN_OUT_REQUEST.' + b)] = ('ITEM', 'Popup LOV button', P, None, 'MAPPED', 'LOV button -> Popup LOV icon')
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
            elif ('ITEM', n) in MAP:
                out.append(('ITEM', n) + MAP[('ITEM', n)])
            elif n in ITEM_MAP:
                out.append(('ITEM', n, 'ITEM', ITEM_MAP[n], P, None, 'MAPPED', ''))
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
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer CGFK LOV -> Popup LOV / shared LOV'))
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
             '-- SPSS3142 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS3142/SPSS3142_apex_page_spec.md section 14)',
             '-- Form    : SPSS3142.fmb, module SPSS3142_CNTRL (طلبات إخراج الحاويات من الجمرك)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-02', '-- Version : 1.0 (step 03, package SPSS3142 version 001)',
             '-- Generated by work/SPSS3142/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS3142';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS3142';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS3142', 'SPSS', 'SPSS', 203530, 3142, 3142, 'SPSS3142',",
             "     'SPSS3142', 'LOW', 'DESIGN', NULL, NULL,",
             "     'طلبات إخراج الحاويات من الجمرك (CNTNRS_IN_OUT_REQUEST) - pages 3142, 314201; "
             "package SPSS3142 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS3142', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS3142_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS3142_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS3142', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
