# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS2140 traceability (step 03): every Forms object of forms/SPSS/SPSS2140_fmb.xml -> APEX component.
Writes registry/SPSS2140_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS2140/step03/trace.md
(section 14 of analysis/SPSS2140/SPSS2140_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2140/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS2140_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P = 2140

# (type, name) -> (apex type, apex name, page, member, status, notes)
SAVE = ('PROCESS', 'CNTNR_SEALS - Save Interactive Grid Data', P, 'SPSS2140.CNTNR_SEALS_SAVE_ROW', 'MAPPED')
MAP = {
    ('BLOCK', 'CONTROLS'): ('REGION', 'CONTROLS (Static Content)', P, None, 'MAPPED',
                            'control block: the container (port, manifest type / number / date, container sequence)'),
    ('BLOCK', 'CNTNR_SEALS'): ('REGION', 'CNTNR_SEALS (editable IG, i:u:d)', P, 'SPSS2140.CNTNR_SEALS_SAVE_ROW', 'MAPPED',
                               '5 rows; WHERE on the CONTROLS items (deviation D1: Forms had none)'),
    ('BLOCK', 'TITLE'): ('REGION', 'CONTROLS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS is NULL)'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'WHEN-NEW-FORM-INSTANCE', P, 'SPSS2140.PARAMETERS_ENTRY', 'MAPPED',
                                                 'CONTROLS := caller parameters (application items, used once); NIB / CG$ = f345 + LOVs'),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): ('DA', 'CONTROLS KEY-EXEQRY', P, None, 'MAPPED', 'NIB.KEY_EXEQRY -> refresh of the grid on a CONTROLS change'),
    ('TRIGGER', 'FORM.KEY-F5'): SAVE + ('page 0 CREATE / SAVE (COMMIT)',),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('IG_ACTION', 'CNTNR_SEALS row action Delete', P, 'SPSS2140.CNTNR_SEALS_SAVE_ROW', 'MAPPED',
                                     'NIB.KEY_DELREC -> grid row delete, saved with CREATE / SAVE'),
    ('TRIGGER', 'FORM.KEY-CLRFRM'): ('BUTTON', 'CLEAR (page 0)', 0, None, 'MAPPED', 'clear_form + CG$WHEN_NEW_FORM_INSTANCE -> f345 CLEAR'),
    ('TRIGGER', 'FORM.KEY-F9'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'side menu (ADJ_FUNS is NULL)'),
    ('TRIGGER', 'CNTNR_SEALS.SEAL_NO_DISP.WHEN-VALIDATE-ITEM'): ('PROCESS', 'CNTNR_SEALS - Save Interactive Grid Data', P,
                                                                'SPSS2140.CNTNR_SEALS_SAVE_ROW (seal_no_disp_validate_item)', 'MAPPED',
                                                                'keys of a new row + SEAL_NO := SEAL_NO_DISP (keys from CONTROLS, deviation D2)'),
    ('TRIGGER', 'CNTNR_SEALS.MFST_DT.WHEN-VALIDATE-ITEM'): ('DA', 'MFST_DT WHEN-VALIDATE-ITEM / validation MFST_DT VALIDATION', P,
                                                           None, 'MAPPED', 'Hijri check moved to the header item P2140_MFST_DT'),
    ('TRIGGER', 'CNTNR_SEALS.ON-ERROR'): ('TEXT_MESSAGE', 'CNTNR_SEALS_FK, CNTNR_SEAL_USR_FK', None, 'FORMS_APX.apex_error_handler',
                                          'MAPPED', 'ORA-02291 texts; other errors -> APEX error'),
    ('PROGRAM_UNIT', 'CGTE$CHECK_CONSTRAINT_VIO'): ('TEXT_MESSAGE', 'CNTNR_SEALS_PK', None, 'FORMS_APX.apex_error_handler', 'MAPPED',
                                                   'ORA-00001 text; ORA-20xxx -> APEX error'),
    ('PROGRAM_UNIT', 'CG$WHEN_NEW_FORM_INSTANCE'): ('LOV', 'LOV_MFST_TYPES, LOV_CNTNR_SEALS_BY', None, 'LOV_APX.REFERENCE_CODES',
                                                   'MAPPED', 'CGDV$POPULATE_DYNAMIC_LISTS'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_MFST_TYPES (reused), LOV_CNTNR_SEALS_BY', None,
                                                     'LOV_APX.REFERENCE_CODES', 'MAPPED',
                                                     'CG_REF_CODES MFST_TYPES / CNTNR_SEALS_BY; CNTNR_SEALS.MFST_TYPE list is a hidden item'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL - no function'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL'),
}
DROP_PU = ('PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT', 'MOUSE_CLICK', 'TOGGEL_WND', 'EXECUTE_FUNCTION',
           'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV', 'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG',
           'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'CONTROLS.%s' % n: 'P2140_%s' % n for n in ('PORT_CD', 'PORT_NAME', 'MFST_NBR', 'MFST_DT', 'MFST_TYPE', 'CNTNR_SEQ')}
ITEM_MAP.update({'CNTNR_SEALS.%s' % n: 'CNTNR_SEALS column %s' % n for n in ('SEAL_NO_DISP', 'STATUS', 'SEAL_BY', 'NOTE')})
ITEM_MAP['CNTNR_SEALS.SEAL_NO'] = 'CNTNR_SEALS column SEAL_NO_DISP (query x.seal_no AS seal_no_disp)'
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
                out.append(('ITEM', n, 'ITEM' if n.startswith('CONTROLS') else 'IG_COLUMN', ITEM_MAP[n], P, None, 'MAPPED', ''))
            else:
                out.append(('ITEM', n, None, None, None, None, 'DROPPED',
                            'not displayed (Visible = false): key of the container, set from CONTROLS on insert (CNTNR_SEALS_SAVE_ROW)'))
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
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer LOV of a hidden item / not used'))
    for al in fm.findall(NS + 'Alert'):
        out.append(('ALERT', al.get('Name'), None, None, None, None, 'DROPPED', 'OLB alert -> FORMS_APX messages'))
    for p in fm.findall(NS + 'ModuleParameter'):
        n = p.get('Name')
        if n in ('P_PORT_CD', 'P_MFST_NBR', 'P_MFST_DT', 'P_MFST_TYPE', 'P_CNTNR_SEQ', 'P_CURR_PORT_CD'):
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
             '-- SPSS2140 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS2140/SPSS2140_apex_page_spec.md section 14)',
             '-- Form    : SPSS2140.fmb (رصاص الحاوية)',
             '-- Author  : Claude Code', '-- Date    : 2026-11-30', '-- Version : 1.0 (step 03, package SPSS2140 version 001)',
             '-- Generated by work/SPSS2140/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS2140';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS2140';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS2140', 'SPSS', 'SPSS', 203530, 2140, 2140, 'SPSS2140',",
             "     'SPSS2140', 'SIMPLE', 'DESIGN', NULL, NULL,",
             "     'رصاص الحاوية (CONTROLS + CNTNR_SEALS) - page 2140; package SPSS2140 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS2140', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS2140_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS2140_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS2140', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
