# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS1700 traceability: every Forms object of forms/SPSS/SPSS1700_fmb.xml -> APEX target or rationale.
Writes registry/SPSS1700_registry.sql and work/SPSS1700/step03/trace.md (section 14 of the page spec).
Cloned from work/SPSS1100/step03/build_trace.py. Unclassified business triggers stop the script.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1700/step03/build_trace.py
"""
import os, collections
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
XML = os.path.join(ROOT, 'forms', 'SPSS', 'SPSS1700_fmb.xml')
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(XML).getroot().find(NS + 'FormModule')
PG, PS = 1700, 170001
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
rows = []

def add(t, name, comp=None, comp_name=None, page=None, member=None, status='MAPPED', notes=''):
    rows.append((t, name, comp, comp_name, page, member, status, notes))

# ---------------------------------------------------------------- blocks
BLOCKS = {
    'TITLE': ('REGION', 'OIL_BUYERS_HERO', PG, None, 'MAPPED', 'OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE)'),
    'EDI_MSG': (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19)'),
    'LSIDE': ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side function menu -> page 0 FUNCS, f345 list Page Functions'),
    'TOOLBAR': ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    'OIL_BUYERS': ('REGION', 'OIL_BUYERS (Form, key ROWID, i:u:d)', PG, None, 'MAPPED',
                   'single record, no WHERE clause, no ORDER BY; delete via page 0 DELETE'),
}
for b in fm.findall(NS + 'Block'):
    add('BLOCK', b.get('Name'), *BLOCKS[b.get('Name')])

# ---------------------------------------------------------------- items
ITEM_DROP = {
    'OIL_BUYERS.PORT_CD2': 'LOV button of PORT_CD: the item is never enterable',
    'OIL_BUYERS.CTRY_CD22': 'LOV button of CTRY_CD2 -> Popup LOV button of P1700_CTRY_CD2',
}
for b in fm.findall(NS + 'Block'):
    bn = b.get('Name')
    for it in b.findall(NS + 'Item'):
        n = it.get('Name')
        full = '%s.%s' % (bn, n)
        if bn in FRAME:
            add('ITEM', full, None, None, None, None, 'DROPPED', 'OLB frame item -> f345 page template / page 0 toolbar / FUNCS')
        elif full in ITEM_DROP:
            add('ITEM', full, None, None, None, None, 'DROPPED', ITEM_DROP[full])
        else:
            add('ITEM', full, 'PAGE_ITEM', 'P1700_' + n, PG, None, 'MAPPED',
                'spec section 4' + (' (column CTRY_CD)' if n == 'CTRY_CD2' else ''))

# ---------------------------------------------------------------- triggers
B = 'OIL_BUYERS'
BUSINESS = {
    ('FORM', 'KEY-ENTQRY'): ('PAGE', 'SPSS1700_SEARCH', PS, None, 'MAPPED', 'NIB.KEY_ENTQRY -> page 0 SEARCH'),
    ('FORM', 'KEY-EXEQRY'): ('PAGE', 'SPSS1700_SEARCH', PS, None, 'MAPPED', 'NIB.KEY_EXEQRY -> search grid'),
    ('FORM', 'KEY-DELREC'): ('PROCESS', 'Process form - DELETE', PG, None, 'MAPPED',
                             'NIB.KEY_DELREC; the block trigger OIL_BUYERS.KEY-DELREC runs instead'),
    ('FORM', 'KEY-F5'): ('PROCESS', 'Process form', PG, None, 'MAPPED', 'NIB.KEY_F5 (commit) -> page 0 CREATE / SAVE'),
    ('FORM', 'KEY-CLRBLK'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'NIB.KEY_CLRBLK'),
    ('FORM', 'KEY-EXIT'): ('BUTTON', 'BACK (page 0 toolbar)', 0, None, 'MAPPED', 'NIB.KEY_EXIT'),
    ('FORM', 'KEY-F9'): ('REGION', 'FUNCS (page 0)', 0, None, 'MAPPED', 'functions menu (no function of this form)'),
    ('FORM', 'WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS / HEADER TITLE', PG, None, 'MAPPED',
                                         'NIB frame; globals it clears are unused'),
    ('FORM', 'PRE-FORM'): (None, None, None, None, 'DROPPED', 'NIB.PRE_FORM, version globals, NLS date format, help globals'),
    (B, 'PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY', PG, 'SPSS1700.PRE_QUERY', 'MAPPED', 'globals of BUYER_NBR -> request EXECUTE_QUERY'),
    (B, 'POST-QUERY'): ('PROCESS', 'POST-QUERY', PG, 'SPSS1700.POST_QUERY', 'MAPPED', 'Before Header after Initialize form'),
    (B, 'PRE-INSERT'): ('PROCESS', 'PRE-INSERT', PG, 'SPSS1700.PRE_INSERT', 'MAPPED',
                        'BUYER_EXT_NBR unique (18-417), GNRL.GET_SEQUENCE_VALUE SEA_OIL_BUYER_NBR, STD_NAME, activity 1'),
    (B, 'PRE-UPDATE'): ('PROCESS', 'PRE-UPDATE', PG, 'SPSS1700.PRE_UPDATE', 'MAPPED',
                        'changed BUYER_EXT_NBR unique (18-417), activity 2'),
    (B, 'PRE-DELETE'): ('PROCESS', 'PRE-DELETE', PG, 'SPSS1700.PRE_DELETE', 'MAPPED', 'activity 3'),
    (B, 'KEY-DELREC'): ('PROCESS', 'PRE-DELETE + Process form - DELETE', PG, 'SPSS1700.PRE_DELETE', 'MAPPED',
                        'CGRI$CHK_OIL_BUYERS -> bill of lading check; TMPLT.KEY_DELETE_RECORD confirm -> page 0 DELETE Confirm'),
    (B, 'WHEN-CREATE-RECORD'): ('PROCESS', 'WHEN-CREATE-RECORD', PG, 'SPSS1700.WHEN_CREATE_RECORD', 'MAPPED',
                                'PORT_CD, PORT_NAME; PORT_CD disabled -> readonly item'),
    (B, 'ON-ERROR'): ('MESSAGE', 'OBYR_PK, OBYR_SDP_FK, OBYR_CTRY_FK, VB_OBYR_FK', None, None, 'MAPPED',
                      'constraint texts -> Text Messages (FORMS_APX.apex_error_handler); ORA-01031 texts dropped'),
    (B, 'KEY-HELP'): (None, None, None, None, 'DROPPED', 'Designer help file (empty CG$HP_HFILE)'),
    (B + '.BUYER_NBR', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BUYER_NBR VALIDATION + DA BUYER_NBR WHEN-VALIDATE-ITEM', PG,
                                               'SPSS1700.BUYER_NBR_VALIDATION', 'MAPPED', 'message 18-20, then EXECUTE_QUERY'),
    (B + '.BUYER_ARBC_NAME', 'WHEN-NEW-ITEM-INSTANCE'): ('BRANCH', 'SPSS1700 - stay in the form', PG, None, 'MAPPED',
                                                         'EXEC_QUERY_NOW -> CLEAR_BLOCK + EXECUTE_QUERY = page reload with P0_PAGE_PK'),
    (B + '.PORT_CD', 'WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'CGFK check of a never-entered item'),
    (B + '.CTRY_CD2', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'CTRY_CD2 VALIDATION + DA CTRY_CD2 WHEN-VALIDATE-ITEM', PG,
                                              'SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM', 'MAPPED',
                                              'active country 1-80, CRTY_ARBC_NAME; empty code clears the name (CGSF$CLRLU)'),
    (B + '.CTRY_CD2', 'KEY-LISTVAL'): ('LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED', 'PU LOV_CTR (CALL_FORM LOV_CTR) -> Popup LOV'),
    (B + '.CTRY_CD22', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_COUNTRIES (Popup LOV button)', PG, None, 'MAPPED', 'GO_ITEM + LIST_VALUES'),
    (B + '.PORT_CD', 'KEY-LISTVAL'): (None, None, None, None, 'DROPPED', 'LOV of an item that is never enterable'),
    (B + '.PORT_CD2', 'WHEN-BUTTON-PRESSED'): (None, None, None, None, 'DROPPED', 'LOV button of a non-enterable item'),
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
                'screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS)')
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
    'EXEC_FUNS': (None, None, None, None, 'DROPPED', 'body NULL;'),
    'ADJ_FUNS': (None, None, None, None, 'DROPPED', 'body NULL;'),
    'LOV_CTR': ('LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED',
                'CALL_FORM LOV_CTR (STATUS = 1) -> Popup LOV (LOV_APX.LOV_COUNTRIES); EXEC_QUERY_NOW := 1 dropped'),
    'CGTE$CHECK_CONSTRAINT_VIO': ('MESSAGE', 'OBYR_PK', None, None, 'MAPPED', 'ORA-00001 text; SDP_PK / CTRY_PK are other tables'),
    'CGFK$QRY_OIL_BUYERS_OBYR_SDP_F': ('PACKAGE', 'SPSS1700.POST_QUERY', None, 'SPSS1700.POST_QUERY', 'MAPPED',
                                       'port name (private port_name)'),
    'CGFK$QRY_OIL_BUYERS_OBYR_CTRY_': ('PACKAGE', 'SPSS1700.POST_QUERY', None, 'SPSS1700.POST_QUERY', 'MAPPED',
                                       'country name (private country_name)'),
    'CGFK$CHK_OIL_BUYERS_OBYR_SDP_F': (None, None, None, None, 'DROPPED', 'PORT_CD is never entered'),
    'CGFK$CHK_OIL_BUYERS_OBYR_CTRY_': ('PACKAGE', 'SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM', None,
                                       'SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM', 'MAPPED',
                                       'covered by the active-country check (private country_name)'),
    'CGSF$CLRLU_OIL_BUYERS_OBYR_CTR': ('PACKAGE', 'SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM', None,
                                       'SPSS1700.CTRY_CD2_WHEN_VALIDATE_ITEM', 'MAPPED', 'empty code -> empty name'),
    'CGRI$CHK_OIL_BUYERS': ('PACKAGE', 'SPSS1700.PRE_DELETE', None, 'SPSS1700.PRE_DELETE', 'MAPPED',
                            'VSSL_BLS check (private bill_of_lading_exists), message MSGGETTEXT 5 (CIC_AMSG mess_list 5, Arabic)'),
}
for pu in fm.findall(NS + 'ProgramUnit'):
    n = pu.get('Name')
    add('PROGRAM_UNIT', n, *PUS.get(n, (None, None, None, None, 'DROPPED',
                                        'NIB wrapper not called by active code (timers, EDI ticker, window, print)')))

# ---------------------------------------------------------------- LOVs, record groups, alerts, parameters, canvases, windows, libraries
for l in fm.findall(NS + 'LOV'):
    n = l.get('Name')
    if n == 'CGFK$OIL_BUYERS_CTRY_CD2':
        add('LOV', n, 'LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED', 'KEY-LISTVAL calls LOV_CTR instead; same list (active countries)')
    else:
        add('LOV', n, None, None, None, None, 'DROPPED', 'LOV of PORT_CD, never shown (item not enterable)')
for rg in fm.findall(NS + 'RecordGroup'):
    n = rg.get('Name')
    add('RECORD_GROUP', n, *(('LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED', 'COUNTRIES') if 'CTRY' in n
                             else (None, None, None, None, 'DROPPED', 'record group of the PORT_CD LOV')))
add('LOV_FORM', 'LOV_CTR', 'LOV', 'LOV_COUNTRIES (LOV_APX.LOV_COUNTRIES, SPSS1100 export)', PG, None, 'MAPPED', 'CTRY_CD2, STATUS = 1')
for a in fm.findall(NS + 'Alert'):
    n = a.get('Name')
    if n in ('CFG_ERROR', 'CFG_INFORMATION'):
        add('ALERT', n, 'APP_ITEM', 'page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE)', None, None, 'MAPPED',
            'STR.DispArbMsg / DispAlert ERROR / INFORMATION')
    elif n in ('USR_CONFIRM', 'USR_WARNING_B'):
        add('ALERT', n, 'DA', 'page 0 DELETE Confirm (f345)', 0, None, 'MAPPED', 'TMPLT.KEY_DELETE_RECORD STR.DispAlert WARNING / CONFIRM')
    else:
        add('ALERT', n, None, None, None, None, 'DROPPED', 'OLB alert not used by the business code')
for p in fm.findall(NS + 'ModuleParameter'):
    n = p.get('Name')
    if n == 'P_MODULE_ID':
        add('PARAMETER', n, 'PAGE_ITEM', 'P1700_MODULE_ID', PG, None, 'MAPPED', 'FORMS_APX.GET_MODULE_ID')
    elif n in ('P_CURR_PORT_CD', 'P_USER_ID', 'P_WS_ID'):
        add('PARAMETER', n, 'APP_ITEM', {'P_CURR_PORT_CD': 'P_CURR_PORT_CD', 'P_USER_ID': 'SSO_APP_USER',
                                         'P_WS_ID': 'P_GLOBAL_V_WS_ID'}[n], None, None, 'MAPPED', 'f345 application item')
    else:
        add('PARAMETER', n, None, None, None, None, 'DROPPED', 'used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers)')
for c in fm.findall(NS + 'Canvas'):
    n = c.get('Name')
    add('CANVAS', n, *(('PAGE', 'SPSS1700', PG, None, 'MAPPED', 'region OIL_BUYERS') if n == 'CG$PAGE_1'
                       else (None, None, None, None, 'DROPPED', 'OLB frame canvas')))
for w in fm.findall(NS + 'Window'):
    add('WINDOW', w.get('Name'), 'PAGE', 'SPSS1700', PG, None, 'MAPPED', 'one page')
for l in fm.findall(NS + 'AttachedLibrary'):
    n = l.get('Name')
    if n == 'CIC_LIB':
        add('LIBRARY', n, 'PACKAGE', 'FORMS_APX / ACTIVITY_DB', None, None, 'MAPPED',
            'STR -> FORMS_APX, ACTIVITY -> ACTIVITY_DB, TMPLT.KEY_DELETE_RECORD -> page 0 DELETE, TMPLT -> FUNCS')
    elif n == 'CIC_AMSG':
        add('LIBRARY', n, 'MESSAGE', 'OBYR_PK, VB_OBYR_FK / PRE_DELETE text', None, None, 'MAPPED',
            'Des$Form_errors.MSGGETTEXT 5 / 6 -> Arabic mess_list texts (scripts/cic_amsg.py)')
    else:
        add('LIBRARY', n, None, None, None, None, 'DROPPED', 'frame / client library (windows, timers, help, DLLs)')
for g in ('PORT_CD', 'BUYER_NBR', 'EXEC_QUERY_NOW'):
    add('GLOBAL', g, 'PROCESS', 'EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK)', PG, 'SPSS1700.PRE_QUERY', 'MAPPED', 'query key')
for g in ('CTRY_CD', 'CRTY_ARBC_NAME'):
    add('GLOBAL', g, None, None, None, None, 'DROPPED', 'return values of the LOV form LOV_CTR -> Popup LOV')
for g in ('CURRENT_VER', 'CG$HP_HFILE', 'CG$HP_HPATH', 'EXIT', 'G_TIME_OUT', 'SYSTEM_OBJ', 'TIMER'):
    add('GLOBAL', g, None, None, None, None, 'DROPPED', 'versions / help / frame / timers')
add('EXTERNAL', 'GNRL.GET_SEQUENCE_VALUE', 'PACKAGE', 'SPSS1700.PRE_INSERT', None, 'SPSS1700.PRE_INSERT',
    'MAPPED', 'called unchanged (MISSING SOURCE)')
add('EXTERNAL', 'block OIL_BUYERS without WHERE clause', 'PAGE', 'SPSS1700_SEARCH (every port)', PS, None, 'TODO',
    'data scope to confirm (inventory 15 #2)')

# ---------------------------------------------------------------- write
cnt = collections.Counter(r[6] for r in rows)
def s(v):
    return 'NULL' if v is None else str(v) if isinstance(v, int) else "'%s'" % str(v).replace("'", "''")
out = ['''-- =============================================================================
-- SPSS1700 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object
--           (traceability matrix, analysis/SPSS1700/SPSS1700_apex_page_spec.md section 14)
-- Form    : SPSS1700.fmb (بيانات مشتري البترول, window Oil Buyers)
-- Author  : Claude Code
-- Date    : 2026-11-29
-- Version : 1.0 (step 03, package SPSS1700 version 001)
-- Generated by work/SPSS1700/step03/build_trace.py - %d objects: %s.
-- app_id 203530 = the SPSS application built from f345 (analysis/SPSS/SPSS_application_plan.md).
-- Re-runnable: deletes the form's rows first. NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS1700';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS1700';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS1700', 'SPSS', 'SPSS', 203530, 1700, 1700, 'SPSS1700',
     'SPSS1700', 'COMPLEX', 'DESIGN', NULL, NULL,
     'بيانات مشتري البترول (OIL_BUYERS) - pages 1700, 170001; package SPSS1700 001 not compiled; GNRL missing source; business logic simple');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS1700', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN''' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items())))]
for r in rows:
    out.append('    m(%s);' % ', '.join(s(v) for v in r))
out.append('END;\n/\n\nCOMMIT;\n')
open(os.path.join(ROOT, 'registry', 'SPSS1700_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
md = ['| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
for i, r in enumerate(rows, 1):
    md.append('| %d | %s |' % (i, ' | '.join(('`%s`' % r[1]) if j == 1 else ('-' if v is None else str(v).replace('|', '\\|'))
                                             for j, v in enumerate(r))))
open(os.path.join(ROOT, 'work', 'SPSS1700', 'step03', 'trace.md'), 'w', encoding='utf-8').write(
    '%d objects: %s.\n\n' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items()))) + '\n'.join(md) + '\n')
print(len(rows), dict(cnt))
