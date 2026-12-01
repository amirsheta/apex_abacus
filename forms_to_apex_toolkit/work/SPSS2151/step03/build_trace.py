# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS2151 traceability (step 03): every Forms object of forms/SPSS/SPSS2151_fmb.xml -> APEX component.
Writes registry/SPSS2151_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS2151/step03/trace.md
(section 14 of analysis/SPSS2151/SPSS2151_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2151/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS2151_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P = 2151

# (type, name) -> (apex type, apex name, page, member, status, notes)
GRID = ('REGION', 'CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters)', P, None, 'MAPPED')
MAP = {
    ('BLOCK', 'CNTNRS_MOVMENTS'): ('REGION', 'CNTNRS_MOVMENTS (read-only IG, Requires Filter)', P, None, 'MAPPED',
                                   '10 rows, query only (Insert / Update / Delete Allowed = false); ORDER BY = report sorting'),
    ('BLOCK', 'TITLE'): ('REGION', 'CNTNRS_MOVMENTS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS is NULL)'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS / HEADER TITLE', P, None, 'MAPPED',
                                                 'NIB / CG$WHEN_NEW_FORM_INSTANCE: lists (LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES); no query on entry'),
    ('TRIGGER', 'FORM.KEY-ENTQRY'): GRID + ('ENTER_QUERY -> grid search / filters',),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): GRID + ('EXECUTE_QUERY -> grid search / filters (Requires Filter, D1)',),
    ('TRIGGER', 'FORM.KEY-CLRFRM'): ('BUTTON', 'CLEAR (page 0)', 0, None, 'MAPPED', 'clear_form -> f345 CLEAR'),
    ('TRIGGER', 'FORM.KEY-CLRBLK'): ('BUTTON', 'CLEAR (page 0)', 0, None, 'MAPPED', 'clear_block -> f345 CLEAR / grid RESET'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'PRE-DELETE', P, 'SPSS2151.PRE_DELETE', 'MAPPED', 'Delete Allowed = false'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', 'PRE-INSERT / PRE-UPDATE', P, 'SPSS2151.PRE_INSERT, SPSS2151.PRE_UPDATE', 'MAPPED',
                                 'COMMIT of a query-only block -> page 0 CREATE / SAVE refused'),
    ('TRIGGER', 'FORM.KEY-F9'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'side menu (ADJ_FUNS is NULL)'),
    ('TRIGGER', 'CNTNRS_MOVMENTS.POST-QUERY'): ('IG_COLUMN', 'CNTNRS_MOVMENTS column DSP_PORT_NAME (LEFT JOIN SD_PORTS)', P, None,
                                                'MAPPED', 'port name of SD_PORTS'),
    ('TRIGGER', 'CNTNRS_MOVMENTS.ON-ERROR'): (None, None, None, 'FORMS_APX.apex_error_handler', 'DROPPED', 'query only block'),
    ('TRIGGER', 'CNTNRS_MOVMENTS.PORT_CD.KEY-LISTVAL'): GRID + ('CALL_PORTS_LOV in query mode -> column filter PORT_CD',),
    ('TRIGGER', 'CNTNRS_MOVMENTS.PORT_CD.KEY-NEXT-ITEM'): GRID + ('LOV on an empty port -> column filter PORT_CD',),
    ('TRIGGER', 'CNTNRS_MOVMENTS.BTN_PORTS_LOV.WHEN-BUTTON-PRESSED'): GRID + ('port LOV button -> column filter PORT_CD',),
    ('TRIGGER', 'CNTNRS_MOVMENTS.MOVING_TIME.KEY-LISTVAL'): GRID + ('INTRFACE.DISP_CALENDAR G -> date filter of MOVING_TIME',),
    ('TRIGGER', 'CNTNRS_MOVMENTS.MOVING_TIME.KEY-F4'): GRID + ('calendar -> date filter of MOVING_TIME',),
    ('TRIGGER', 'CNTNRS_MOVMENTS.MOVING_TIME.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                    'commented out in Forms (body NULL)'),
    ('PROGRAM_UNIT', 'CALL_PORTS_LOV'): GRID + ('general LOV form of the ports -> column filter PORT_CD',),
    ('PROGRAM_UNIT', 'CALL_GENERAL_LOV'): (None, None, None, None, 'DROPPED', 'general LOV form (CALL_FORM) -> grid filters'),
    ('PROGRAM_UNIT', 'CG$WHEN_NEW_FORM_INSTANCE'): ('LOV', 'LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES', None, 'LOV_APX.REFERENCE_CODES',
                                                   'MAPPED', 'CGDV$POPULATE_DYNAMIC_LISTS'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES', None, 'LOV_APX.REFERENCE_CODES',
                                                     'MAPPED', 'CG_REF_CODES CNTNR_LOC / CNTNR_RESOURCES'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL - no function'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL'),
}
DROP_PU = ('KEY_CONTROL', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT', 'MOUSE_CLICK', 'TOGGEL_WND', 'EXECUTE_FUNCTION',
           'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV', 'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG',
           'WHEN_TIMER_EXPIRED_MSG', 'CGTE$CHECK_CONSTRAINT_VIO')
ITEM_MAP = {'CNTNRS_MOVMENTS.%s' % n: 'CNTNRS_MOVMENTS column %s' % n for n in (
    'PORT_CD', 'DSP_PORT_NAME', 'CNTNR_MOV_ISN', 'CNTNR_MRK', 'CNTNR_TYPE_CD', 'MOVING_TIME')}
ITEM_MAP['CNTNRS_MOVMENTS.CNTNR_LOC'] = 'CNTNRS_MOVMENTS column CNTNR_LOC (Select List LOV_CNTNR_LOC)'
ITEM_MAP['CNTNRS_MOVMENTS.RESOURCE_REC'] = 'CNTNRS_MOVMENTS column RESOURCE_REC (Select List LOV_CNTNR_RESOURCES)'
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
                out.append(('ITEM', n, 'IG_COLUMN', ITEM_MAP[n], P, None, 'MAPPED', ''))
            else:
                out.append(('ITEM', n, None, None, None, None, 'DROPPED',
                            'LOV button -> grid column filter'))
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
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer LOV CGFK$ (type codes) -> column filter CNTNR_TYPE_CD'))
    for al in fm.findall(NS + 'Alert'):
        out.append(('ALERT', al.get('Name'), None, None, None, None, 'DROPPED', 'OLB alert -> FORMS_APX messages'))
    for p in fm.findall(NS + 'ModuleParameter'):
        n = p.get('Name')
        if n in ():   # P_CURR_PORT_CD is read by frame units only
            out.append(('PARAMETER', n, 'APP_ITEM', n, None, None, 'MAPPED', 'application item of 203530'))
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
        why = ('constraint texts -> FORMS_APX.apex_error_handler' if 'ON-ERROR' in name else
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
             '-- SPSS2151 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS2151/SPSS2151_apex_page_spec.md section 14)',
             '-- Form    : SPSS2151.fmb (حركة الحاويات)',
             '-- Author  : Claude Code', '-- Date    : 2026-11-30', '-- Version : 1.0 (step 03, package SPSS2151 version 001)',
             '-- Generated by work/SPSS2151/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS2151';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS2151';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS2151', 'SPSS', 'SPSS', 203530, 2151, 2151, 'SPSS2151',",
             "     'SPSS2151', 'SIMPLE', 'DESIGN', NULL, NULL,",
             "     'حركة الحاويات (CNTNRS_MOVMENTS, query only) - page 2151; package SPSS2151 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS2151', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS2151_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS2151_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS2151', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
