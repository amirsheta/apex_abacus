# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS1800 traceability: every Forms object of forms/SPSS/SPSS1800_fmb.xml -> APEX target or rationale.
Writes registry/SPSS1800_registry.sql and work/SPSS1800/step03/trace.md (section 14 of the page spec).
Cloned from work/SPSS1400/step03/build_trace.py. Unclassified business triggers stop the script.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1800/step03/build_trace.py
"""
import os, collections
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
XML = os.path.join(ROOT, 'forms', 'SPSS', 'SPSS1800_fmb.xml')
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(XML).getroot().find(NS + 'FormModule')
PG, PS = 1800, 180001
FRAME = ('TITLE', 'LSIDE', 'TOOLBAR')
rows = []

def add(t, name, comp=None, comp_name=None, page=None, member=None, status='MAPPED', notes=''):
    rows.append((t, name, comp, comp_name, page, member, status, notes))

# ---------------------------------------------------------------- blocks
BLOCKS = {
    'TITLE': ('REGION', 'SEA_RPT_TYPES_HERO', PG, None, 'MAPPED', 'OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE)'),
    'LSIDE': ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side function menu -> page 0 FUNCS, f345 list Page Functions'),
    'TOOLBAR': ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    'SEA_RPT_TYPES': ('REGION', 'SEA_RPT_TYPES (Form, key ROWID, i:u:d)', PG, None, 'MAPPED',
                        '15 records shown in Forms -> one record per page + search page 180001 (decision 1); no ORDER BY in Forms, the search grid orders by RPT_TYPE_CD'),
}
for b in fm.findall(NS + 'Block'):
    add('BLOCK', b.get('Name'), *BLOCKS[b.get('Name')])

# ---------------------------------------------------------------- items
for b in fm.findall(NS + 'Block'):
    bn = b.get('Name')
    for it in b.findall(NS + 'Item'):
        n = it.get('Name')
        full = '%s.%s' % (bn, n)
        if bn in FRAME:
            add('ITEM', full, None, None, None, None, 'DROPPED', 'OLB frame item -> f345 page template / page 0 toolbar / FUNCS')
        else:
            add('ITEM', full, 'PAGE_ITEM', 'P1800_' + n, PG, None, 'MAPPED', 'spec section 4')

# ---------------------------------------------------------------- triggers
B = 'SEA_RPT_TYPES'
BUSINESS = {
    ('FORM', 'KEY-ENTQRY'): ('PAGE', 'SPSS1800_SEARCH', PS, None, 'MAPPED', 'Enter-Query -> page 0 SEARCH'),
    ('FORM', 'KEY-EXEQRY'): ('PAGE', 'SPSS1800_SEARCH', PS, None, 'MAPPED', 'Execute-Query -> search grid'),
    ('FORM', 'KEY-DELREC'): ('BUTTON', 'DELETE (page 0 toolbar, Confirm)', 0, None, 'MAPPED',
                             'STR.DispAlert confirm + DELETE_RECORD + COMMIT; the block trigger SEA_RPT_TYPES.KEY-DELREC runs instead'),
    ('FORM', 'KEY-F5'): ('PROCESS', 'Process form', PG, None, 'MAPPED', 'commit -> page 0 CREATE / SAVE'),
    ('FORM', 'KEY-CLRFRM'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'clear_form + CG$WHEN_NEW_FORM_INSTANCE (lists: shared LOVs)'),
    ('FORM', 'KEY-CLRBLK'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'clear block'),
    ('FORM', 'KEY-EXIT'): ('BUTTON', 'BACK (page 0 toolbar)', 0, None, 'MAPPED', 'exit form'),
    ('FORM', 'KEY-F9'): ('REGION', 'FUNCS (page 0)', 0, None, 'MAPPED', 'functions menu (no function of this form)'),
    ('FORM', 'WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS / HEADER TITLE', PG, None, 'MAPPED',
                                         'frame (windows, toolbar, timers) + CG$WHEN_NEW_FORM_INSTANCE (lists -> shared LOVs)'),
    ('FORM', 'PRE-FORM'): ('PAGE', 'SPSS1800 (application privileges)', PG, None, 'MAPPED',
                           'KEY_CONTROL.FOUND_KEY role rights -> f345 privileges (spec 13); window title, NLS date format, help globals dropped'),
    (B, 'KEY-DELREC'): ('PROCESS', 'PRE-DELETE + Process form - DELETE', PG, 'SPSS1800.PRE_DELETE', 'MAPPED',
                        'CGRI$CHK_SEA_RPT_TYPES (SEA_BL_ACTN_RPTS) then DELETE_RECORD; confirmation = page 0 DELETE'),
    (B, 'ON-ERROR'): ('MESSAGE', 'SRT_PK, SBAR_SRT_FK', None, None, 'MAPPED',
                      'constraint texts -> Text Messages (FORMS_APX error handler); other errors keep the database text'),
    (B, 'KEY-HELP'): (None, None, None, None, 'DROPPED', 'Designer help file (empty CG$HP_HFILE)'),
    (B + '.RPT_TYPE_CD', 'WHEN-VALIDATE-ITEM'): ('DA', 'RPT_TYPE_CD WHEN-VALIDATE-ITEM + validation RPT_TYPE_CD VALIDATION', PG,
                                                 'SPSS1800.RPT_TYPE_CD_VALIDATION', 'MAPPED',
                                                 'CGUV$CHK_SRT_PK key check, MSGGETTEXT 6 (CIC_AMSG); FOS CHECK_ERROR on Change, validation on CREATE'),
}
for owner_el, owner in [(fm, 'FORM')] + [(b, b.get('Name')) for b in fm.findall(NS + 'Block')]:
    for t in owner_el.findall(NS + 'Trigger'):
        tn = t.get('Name')
        key = (owner, tn)
        if key in BUSINESS:
            add('TRIGGER', '%s.%s' % key, *BUSINESS[key])
        elif owner in FRAME:
            add('TRIGGER', '%s.%s' % key, None, None, None, None, 'DROPPED', 'OLB frame block trigger (toolbar keys)')
        elif tn == 'KEY-HELP':
            add('TRIGGER', '%s.%s' % key, None, None, None, None, 'DROPPED', 'Designer help file (empty CG$HP_HFILE)')
        elif owner == 'FORM':
            add('TRIGGER', '%s.%s' % key, None, None, None, None, 'DROPPED',
                'screen frame: toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS)')
        else:
            raise SystemExit('unclassified block trigger %s %s' % key)
    if owner_el is fm:
        continue
    for it in owner_el.findall(NS + 'Item'):
        for t in it.findall(NS + 'Trigger'):
            full = '%s.%s' % (owner, it.get('Name'))
            tn = t.get('Name')
            if (full, tn) in BUSINESS:
                add('TRIGGER', '%s.%s' % (full, tn), *BUSINESS[(full, tn)])
            elif owner in FRAME:
                add('TRIGGER', '%s.%s' % (full, tn), None, None, None, None, 'DROPPED', 'OLB frame item trigger (mouse / toolbar)')
            elif tn == 'KEY-LISTVAL':
                add('TRIGGER', '%s.%s' % (full, tn), None, None, None, None, 'DROPPED',
                    'Designer "may the LOV be shown" check of an item without LOV')
            else:
                raise SystemExit('unclassified trigger %s %s' % (full, tn))

# ---------------------------------------------------------------- program units
PUS = {
    'EXECUTE_FUNCTION': ('REGION', 'FUNCS (page 0)', 0, None, 'MAPPED', 'f345 Page Functions (no function of this form)'),
    'MOUSE_CLICK': ('REGION', 'FUNCS (page 0)', 0, None, 'MAPPED', 'function list click'),
    'KEY_CONTROL': ('PAGE', 'SPSS1800 (application privileges)', PG, None, 'MAPPED',
                    'SC_SYSOBJ_ROLE_PRIVS insert / update / delete of module 1143 -> f345 privileges, no authorization scheme (spec 13)'),
    'EXEC_FUNS': (None, None, None, None, 'DROPPED', 'body NULL;'),
    'ADJ_FUNS': (None, None, None, None, 'DROPPED', 'body NULL;'),
    'CG$WHEN_NEW_FORM_INSTANCE': (None, None, None, None, 'DROPPED', 'lists -> shared LOVs'),
    'CGDV$POPULATE_DYNAMIC_LISTS': ('LOV', 'LOV_REC_STATUS', PG, None, 'MAPPED',
                                    'CG_REF_CODES REC_STATUS (RPT_STATUS, LOV of SPSS1100)'),
    'CGTE$CHECK_CONSTRAINT_VIO': ('MESSAGE', 'SRT_PK', None, None, 'MAPPED', 'ORA-00001 text; ORA-2290 / -20xxx keep the database text'),
    'CGRI$CHK_SEA_RPT_TYPES': ('PACKAGE', 'SPSS1800.PRE_DELETE', None, 'SPSS1800.PRE_DELETE', 'MAPPED',
                                 'one child check (private bill_reports_exist, SEA_BL_ACTN_RPTS), message MSGGETTEXT 5 (CIC_AMSG)'),
    'CGUV$CHK_SRT_PK': ('PACKAGE', 'SPSS1800.RPT_TYPE_CD_VALIDATION', None, 'SPSS1800.RPT_TYPE_CD_VALIDATION', 'MAPPED',
                        'SELECT 1 FROM SEA_RPT_TYPES WHERE RPT_TYPE_CD = ... (called by RPT_TYPE_CD.WHEN-VALIDATE-ITEM)'),
}
for pu in fm.findall(NS + 'ProgramUnit'):
    n = pu.get('Name')
    add('PROGRAM_UNIT', n, *PUS.get(n, (None, None, None, None, 'DROPPED',
                                        'frame unit (timers, window caption, print, parameter list)')))

# ---------------------------------------------------------------- record groups, alerts, parameters, canvases, windows, libraries
add('RECORD_GROUP', 'CGDV$DLRG (runtime, 1 list)', 'LOV', 'LOV_REC_STATUS', PG, None, 'MAPPED',
    'CG_REF_CODES REC_STATUS')
for a in fm.findall(NS + 'Alert'):
    n = a.get('Name')
    if n in ('CFG_ERROR', 'CFG_INFORMATION'):
        add('ALERT', n, 'APP_ITEM', 'page messages (FORMS_APX.FORM_TRIGGER_FAILURE / Text Messages)', None, None, 'MAPPED',
            'ON-ERROR / ON-MESSAGE alerts')
    elif n in ('USR_CONFIRM', 'USR_WARNING_B'):
        add('ALERT', n, 'DA', 'page 0 DELETE Confirm (f345)', 0, None, 'MAPPED', 'STR.DispAlert WARNING / CONFIRM')
    else:
        add('ALERT', n, None, None, None, None, 'DROPPED', 'OLB alert not used by the business code')
for p in fm.findall(NS + 'ModuleParameter'):
    n = p.get('Name')
    if n == 'P_MODULE_ID':
        add('PARAMETER', n, 'PAGE_ITEM', 'P1800_MODULE_ID', PG, None, 'MAPPED', 'FORMS_APX.GET_MODULE_ID (Forms default 1143)')
    elif n in ('P_CURR_PORT_CD', 'P_USER_ID', 'P_GROUP_CD'):
        add('PARAMETER', n, 'APP_ITEM', {'P_CURR_PORT_CD': 'P_CURR_PORT_CD', 'P_USER_ID': 'SSO_APP_USER',
                                         'P_GROUP_CD': 'f345 session (privileges)'}[n], None, None, 'MAPPED',
            'f345 application item; used only by KEY_CONTROL (role rights)')
    else:
        add('PARAMETER', n, None, None, None, None, 'DROPPED', 'used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, timers)')
for c in fm.findall(NS + 'Canvas'):
    n = c.get('Name')
    add('CANVAS', n, *(('PAGE', 'SPSS1800', PG, None, 'MAPPED', 'region SEA_RPT_TYPES') if n == 'CG$PAGE_1'
                       else (None, None, None, None, 'DROPPED', 'OLB frame canvas')))
for w in fm.findall(NS + 'Window'):
    add('WINDOW', w.get('Name'), 'PAGE', 'SPSS1800', PG, None, 'MAPPED', 'one page')
for l in fm.findall(NS + 'AttachedLibrary'):
    n = l.get('Name')
    if n == 'CIC_LIB':
        add('LIBRARY', n, 'PACKAGE', 'FORMS_APX', None, None, 'MAPPED',
            'STR.DispAlert -> page 0 Confirm / FORMS_APX, TMPLT -> FUNCS, HIJDATE -> f345 page template')
    else:
        add('LIBRARY', n, None, None, None, None, 'DROPPED', 'frame / client library (windows, timers, help, DLLs)')
for g in ('V_INSERT', 'V_UPDATE', 'V_DELETE'):
    add('GLOBAL', g, 'PAGE', 'SPSS1800 (application privileges)', PG, None, 'MAPPED', 'KEY_CONTROL role rights (spec 13)')
for g in ('CG$HP_HFILE', 'CG$HP_HPATH', 'EXIT', 'G_TIME_OUT', 'SYSTEM_OBJ'):
    add('GLOBAL', g, None, None, None, None, 'DROPPED', 'help / frame / timers / function list')
add('EXTERNAL', 'block SEA_RPT_TYPES 15 records', 'PAGE', 'SPSS1800 + SPSS1800_SEARCH', PG, None, 'MAPPED',
    'one record per page, all rows on the search page (user decision 2026-11-29)')

# ---------------------------------------------------------------- write
cnt = collections.Counter(r[6] for r in rows)
def s(v):
    return 'NULL' if v is None else str(v) if isinstance(v, int) else "'%s'" % str(v).replace("'", "''")
out = ['''-- =============================================================================
-- SPSS1800 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object
--           (traceability matrix, analysis/SPSS1800/SPSS1800_apex_page_spec.md section 14)
-- Form    : SPSS1800.fmb (صيانة أنواع المحاضر والتقارير)
-- Author  : Claude Code
-- Date    : 2026-11-29
-- Version : 1.0 (step 03, package SPSS1800 version 001)
-- Generated by work/SPSS1800/step03/build_trace.py - %d objects: %s.
-- app_id 203530 = the SPSS application built from f345 (analysis/SPSS/SPSS_application_plan.md).
-- Re-runnable: deletes the form's rows first. NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS1800';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS1800';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS1800', 'SPSS', 'SPSS', 203530, 1800, 1800, 'SPSS1800',
     'SPSS1800', 'SIMPLE', 'DESIGN', NULL, NULL,
     'صيانة أنواع المحاضر والتقارير (SEA_RPT_TYPES) - pages 1800, 180001; package SPSS1800 001 not compiled; business logic: key check + delete check');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS1800', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN''' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items())))]
for r in rows:
    out.append('    m(%s);' % ', '.join(s(v) for v in r))
out.append('END;\n/\n\nCOMMIT;\n')
open(os.path.join(ROOT, 'registry', 'SPSS1800_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
md = ['| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
for i, r in enumerate(rows, 1):
    md.append('| %d | %s |' % (i, ' | '.join(('`%s`' % r[1]) if j == 1 else ('-' if v is None else str(v).replace('|', '\\|'))
                                             for j, v in enumerate(r))))
open(os.path.join(ROOT, 'work', 'SPSS1800', 'step03', 'trace.md'), 'w', encoding='utf-8').write(
    '%d objects: %s.\n\n' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items()))) + '\n'.join(md) + '\n')
print(len(rows), dict(cnt))
