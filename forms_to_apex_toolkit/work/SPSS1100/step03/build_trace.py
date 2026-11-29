# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS1100 traceability: every Forms object of forms/SPSS/SPSS1100_fmb.xml -> APEX target or rationale.
Writes registry/SPSS1100_registry.sql and work/SPSS1100/step03/trace.md (section 14 of the page spec).
Cloned from work/IMPR1210/step03/build_trace.py. Unclassified business triggers stop the script.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1100/step03/build_trace.py
"""
import os, collections
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
XML = os.path.join(ROOT, 'forms', 'SPSS', 'SPSS1100_fmb.xml')
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(XML).getroot().find(NS + 'FormModule')
PG, PS = 1100, 110001
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
rows = []

def add(t, name, comp=None, comp_name=None, page=None, member=None, status='MAPPED', notes=''):
    rows.append((t, name, comp, comp_name, page, member, status, notes))

# ---------------------------------------------------------------- blocks
BLOCKS = {
    'TITLE': ('REGION', 'SHIPS_HERO', PG, None, 'MAPPED', 'OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE)'),
    'EDI_MSG': (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19)'),
    'LSIDE': ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side function menu -> page 0 FUNCS, f345 list Page Functions'),
    'TOOLBAR': ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    'SHIPS': ('REGION', 'SHIPS (Form, key ROWID, i:u:d)', PG, None, 'MAPPED',
              'single record, no WHERE clause, ORDER BY SHIP_CD; update rule SHIPS_IS_READ_ONLY; delete via page 0 DELETE'),
}
for b in fm.findall(NS + 'Block'):
    add('BLOCK', b.get('Name'), *BLOCKS[b.get('Name')])

# ---------------------------------------------------------------- items
ITEM_DROP = {
    'SHIPS.PORT_CD2': 'LOV button of PORT_CD: the item is never enterable',
    'SHIPS.NTLY_CTRY_CD2': 'LOV button of NTLY_CTRY_CD -> Popup LOV button of P1100_NTLY_CTRY_CD',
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
            add('ITEM', full, 'PAGE_ITEM', 'P1100_' + n, PG, None, 'MAPPED', 'spec section 4')

# ---------------------------------------------------------------- triggers
B = 'SHIPS'
UK = 'CGUV$CHK_SHP_UK never finds a row (inventory 14 #3): dropped; DB constraint SHP_UK -> Text Message'
BUSINESS = {
    ('FORM', 'KEY-ENTQRY'): ('PAGE', 'SPSS1100_SEARCH', PS, None, 'MAPPED', 'NIB.KEY_ENTQRY -> page 0 SEARCH'),
    ('FORM', 'KEY-EXEQRY'): ('PAGE', 'SPSS1100_SEARCH', PS, None, 'MAPPED', 'NIB.KEY_EXEQRY -> search grid'),
    ('FORM', 'KEY-DELREC'): ('PROCESS', 'Process form - DELETE', PG, None, 'MAPPED',
                             'NIB.KEY_DELREC; the block trigger SHIPS.KEY-DELREC runs instead'),
    ('FORM', 'KEY-F5'): ('PROCESS', 'Process form', PG, None, 'MAPPED', 'NIB.KEY_F5 (commit) -> page 0 CREATE / SAVE'),
    ('FORM', 'KEY-CLRFRM'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'clear_form + CG$WHEN_NEW_FORM_INSTANCE (lists: shared LOVs)'),
    ('FORM', 'KEY-CLRBLK'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'NIB.KEY_CLRBLK'),
    ('FORM', 'KEY-EXIT'): ('BUTTON', 'BACK (page 0 toolbar)', 0, None, 'MAPPED', 'NIB.KEY_EXIT'),
    ('FORM', 'KEY-F9'): ('REGION', 'FUNCS (page 0)', 0, None, 'MAPPED', 'functions menu (no function of this form)'),
    ('FORM', 'WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS / HEADER TITLE', PG, None, 'MAPPED',
                                         'NIB frame + CG$WHEN_NEW_FORM_INSTANCE (lists); globals it clears are unused'),
    ('FORM', 'PRE-FORM'): (None, None, None, None, 'DROPPED', 'NIB.PRE_FORM, version globals, NLS date format, help globals'),
    (B, 'PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY', PG, 'SPSS1100.PRE_QUERY', 'MAPPED', 'globals of SHIP_CD -> request EXECUTE_QUERY'),
    (B, 'POST-QUERY'): ('PROCESS', 'POST-QUERY', PG, 'SPSS1100.POST_QUERY', 'MAPPED', 'Before Header after Initialize form'),
    (B, 'PRE-INSERT'): ('PROCESS', 'PRE-INSERT', PG, 'SPSS1100.PRE_INSERT', 'MAPPED',
                        'CHECK_IMO, VSSL_STD_NAME, GNRL.GET_SEQUENCE_VALUE SEA_SHIP_CD, activity 1'),
    (B, 'PRE-UPDATE'): ('PROCESS', 'PRE-UPDATE', PG, 'SPSS1100.PRE_UPDATE', 'MAPPED',
                        'manifest rule, P_SHPG_AGNT_NBR, activity 2, CHECK_IMO'),
    (B, 'PRE-DELETE'): ('PROCESS', 'PRE-DELETE', PG, 'SPSS1100.PRE_DELETE', 'MAPPED', 'activity 3'),
    (B, 'KEY-DELREC'): ('PROCESS', 'PRE-DELETE + Process form - DELETE', PG, 'SPSS1100.PRE_DELETE', 'MAPPED',
                        'TMPLT.KEY_DELETE_RECORD confirm -> page 0 DELETE Confirm; CGRI$CHK_SHIPS -> manifest check'),
    (B, 'WHEN-CREATE-RECORD'): ('PROCESS', 'WHEN-CREATE-RECORD', PG, 'SPSS1100.WHEN_CREATE_RECORD', 'MAPPED',
                                'PORT_CD, PORT_NAME; PORT_CD disabled -> readonly item'),
    (B, 'WHEN-NEW-RECORD-INSTANCE'): ('PAGE_ITEM', 'Read Only condition SHIPS_IS_READ_ONLY', PG, 'SPSS1100.SHIPS_IS_READ_ONLY',
                                      'MAPPED', 'UPDATE_ALLOWED false when a vessel manifest exists (+ PRE_UPDATE check)'),
    (B, 'ON-ERROR'): ('MESSAGE', 'SHP_PK, SHP_UK, SHP_SDP_FK, SHP_CTRY_FK, VM_SHP_FK', None, None, 'MAPPED',
                      'constraint texts -> Text Messages (FORMS_APX.apex_error_handler); ORA-01031 texts dropped'),
    (B, 'KEY-HELP'): (None, None, None, None, 'DROPPED', 'Designer help file (empty CG$HP_HFILE)'),
    (B + '.SHIP_CD', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'SHIP_CD VALIDATION + DA SHIP_CD WHEN-VALIDATE-ITEM', PG,
                                             'SPSS1100.SHIP_CD_VALIDATION', 'MAPPED', 'message 18-43, then EXECUTE_QUERY'),
    (B + '.SHIP_STATUS', 'WHEN-NEW-ITEM-INSTANCE'): ('BRANCH', 'SPSS1100 - stay in the form', PG, None, 'MAPPED',
                                                     'EXEC_QUERY_NOW -> CLEAR_BLOCK + EXECUTE_QUERY = page reload with P0_PAGE_PK'),
    (B + '.SHIP_STATUS', 'WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', UK),
    (B + '.SHIP_TYPE_CD', 'WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', UK),
    (B + '.PORT_CD', 'WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                             'CGFK check of a never-entered item + ' + UK),
    (B + '.NTLY_CTRY_CD', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'NTLY_CTRY_CD VALIDATION + DA NTLY_CTRY_CD WHEN-VALIDATE-ITEM', PG,
                                                  'SPSS1100.NTLY_CTRY_CD_VALIDATE_ITEM', 'MAPPED',
                                                  'active country 1-80, CRTY_ARBC_NAME; CGUV part dropped (inventory 14 #3)'),
    (B + '.NTLY_CTRY_CD', 'KEY-LISTVAL'): ('LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED', 'PU LOV_CTR (CALL_FORM LOV_CTR) -> Popup LOV'),
    (B + '.NTLY_CTRY_CD2', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_COUNTRIES (Popup LOV button)', PG, None, 'MAPPED', 'GO_ITEM + LIST_VALUES'),
    (B + '.IMO_CD', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'IMO_CD VALIDATION + DA IMO_CD WHEN-VALIDATE-ITEM', PG,
                                            'SPSS1100.IMO_CD_VALIDATION', 'MAPPED', '7 digits'),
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
    'CHECK_IMO': ('PACKAGE', 'SPSS1100.CHECK_IMO', None, 'SPSS1100.CHECK_IMO', 'MAPPED', 'called by PRE_INSERT / PRE_UPDATE'),
    'LOV_CTR': ('LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED',
                'CALL_FORM LOV_CTR (STATUS = 1) -> Popup LOV (LOV_APX.LOV_COUNTRIES); EXEC_QUERY_NOW := 1 dropped'),
    'CG$WHEN_NEW_FORM_INSTANCE': (None, None, None, None, 'DROPPED', 'lists -> shared LOVs'),
    'CGDV$POPULATE_DYNAMIC_LISTS': ('LOV', 'LOV_REC_STATUS, LOV_SHIP_TYPE', PG, None, 'MAPPED',
                                    'CG_REF_CODES REC_STATUS (SHIP_STATUS), SHIP_TYPE (SHIP_TYPE_CD)'),
    'CGTE$CHECK_CONSTRAINT_VIO': ('MESSAGE', 'SHP_PK, SHP_UK', None, None, 'MAPPED', 'ORA-00001 texts; SDP_PK / CTRY_PK are other tables'),
    'CGFK$QRY_SHIPS_SHP_SDP_FK': ('PACKAGE', 'SPSS1100.POST_QUERY', None, 'SPSS1100.POST_QUERY', 'MAPPED', 'port name (private port_name)'),
    'CGFK$QRY_SHIPS_SHP_CTRY_FK': ('PACKAGE', 'SPSS1100.POST_QUERY', None, 'SPSS1100.POST_QUERY', 'MAPPED',
                                   'country name (private country_name)'),
    'CGFK$CHK_SHIPS_SHP_SDP_FK': (None, None, None, None, 'DROPPED', 'PORT_CD is never entered'),
    'CGFK$CHK_SHIPS_SHP_CTRY_FK': ('PACKAGE', 'SPSS1100.NTLY_CTRY_CD_VALIDATE_ITEM', None, 'SPSS1100.NTLY_CTRY_CD_VALIDATE_ITEM',
                                   'MAPPED', 'covered by the active-country check (private country_name)'),
    'CGUV$CHK_SHP_UK': (None, None, None, None, 'DROPPED', UK),
    'CGRI$CHK_SHIPS': ('PACKAGE', 'SPSS1100.PRE_DELETE', None, 'SPSS1100.PRE_DELETE', 'MAPPED',
                       'manifest check (private manifest_exists), message MSGGETTEXT 5 (CIC_AMSG mess_list 5, Arabic)'),
}
for pu in fm.findall(NS + 'ProgramUnit'):
    n = pu.get('Name')
    add('PROGRAM_UNIT', n, *PUS.get(n, (None, None, None, None, 'DROPPED',
                                        'NIB wrapper not called by active code (timers, EDI ticker, window, print)')))

# ---------------------------------------------------------------- LOVs, record groups, alerts, parameters, canvases, windows, libraries
for l in fm.findall(NS + 'LOV'):
    n = l.get('Name')
    if n == 'CGFK$SHIPS_NTLY_CTRY_CD':
        add('LOV', n, 'LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED', 'KEY-LISTVAL calls LOV_CTR instead; same list (active countries)')
    else:
        add('LOV', n, None, None, None, None, 'DROPPED', 'LOV of PORT_CD, never shown (item not enterable)')
for rg in fm.findall(NS + 'RecordGroup'):
    n = rg.get('Name')
    add('RECORD_GROUP', n, *(('LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED', 'COUNTRIES') if 'CTRY' in n
                             else (None, None, None, None, 'DROPPED', 'record group of the PORT_CD LOV')))
add('RECORD_GROUP', 'CGDV$DLRG (runtime, 2 lists)', 'LOV', 'LOV_REC_STATUS, LOV_SHIP_TYPE', PG, None, 'MAPPED',
    'CG_REF_CODES REC_STATUS / SHIP_TYPE')
add('LOV_FORM', 'LOV_CTR', 'LOV', 'LOV_COUNTRIES (LOV_APX.LOV_COUNTRIES)', PG, None, 'MAPPED', 'NTLY_CTRY_CD, STATUS = 1')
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
        add('PARAMETER', n, 'PAGE_ITEM', 'P1100_MODULE_ID', PG, None, 'MAPPED', 'FORMS_APX.GET_MODULE_ID')
    elif n == 'P_SHPG_AGNT_NBR':
        add('PARAMETER', n, 'PAGE_ITEM', 'P1100_P_SHPG_AGNT_NBR', PG, 'SPSS1100.PRE_UPDATE', 'MAPPED',
            'no update when set (URL; no caller passes it, inventory 15 #3)')
    elif n in ('P_CURR_PORT_CD', 'P_USER_ID', 'P_WS_ID'):
        add('PARAMETER', n, 'APP_ITEM', {'P_CURR_PORT_CD': 'P_CURR_PORT_CD', 'P_USER_ID': 'SSO_APP_USER',
                                         'P_WS_ID': 'P_GLOBAL_V_WS_ID'}[n], None, None, 'MAPPED', 'f345 application item')
    else:
        add('PARAMETER', n, None, None, None, None, 'DROPPED', 'used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers)')
for c in fm.findall(NS + 'Canvas'):
    n = c.get('Name')
    add('CANVAS', n, *(('PAGE', 'SPSS1100', PG, None, 'MAPPED', 'region SHIPS') if n == 'CG$PAGE_1'
                       else (None, None, None, None, 'DROPPED', 'OLB frame canvas')))
for w in fm.findall(NS + 'Window'):
    add('WINDOW', w.get('Name'), 'PAGE', 'SPSS1100', PG, None, 'MAPPED', 'one page')
for l in fm.findall(NS + 'AttachedLibrary'):
    n = l.get('Name')
    if n == 'CIC_LIB':
        add('LIBRARY', n, 'PACKAGE', 'FORMS_APX / ACTIVITY_DB / STR_DB', None, None, 'MAPPED',
            'STR -> FORMS_APX / STR_DB.STRFORMAT, ACTIVITY -> ACTIVITY_DB, TMPLT.KEY_DELETE_RECORD -> page 0 DELETE, TMPLT -> FUNCS')
    else:
        add('LIBRARY', n, None, None, None, None, 'DROPPED', 'frame / client library (windows, timers, help, DLLs)')
for g in ('PORT_CD', 'SHIP_CD', 'EXEC_QUERY_NOW'):
    add('GLOBAL', g, 'PROCESS', 'EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK)', PG, 'SPSS1100.PRE_QUERY', 'MAPPED', 'query key')
for g in ('CTRY_CD', 'CRTY_ARBC_NAME'):
    add('GLOBAL', g, None, None, None, None, 'DROPPED', 'return values of the LOV form LOV_CTR -> Popup LOV')
for g in ('CURRENT_VER', 'CG$HP_HFILE', 'CG$HP_HPATH', 'EXIT', 'G_TIME_OUT', 'ITEM_NAME', 'SYSTEM_OBJ', 'TIMER'):
    add('GLOBAL', g, None, None, None, None, 'DROPPED', 'versions / help / frame / timers')
add('EXTERNAL', 'GNRL.GET_SEQUENCE_VALUE', 'PACKAGE', 'SPSS1100.PRE_INSERT', None, 'SPSS1100.PRE_INSERT',
    'MAPPED', 'called unchanged (MISSING SOURCE)')
add('EXTERNAL', 'STR_DB.STRFORMAT', 'PACKAGE', 'SPSS1100.PRE_INSERT', None, 'SPSS1100.PRE_INSERT',
    'MAPPED', 'STR.StrFormat(x) = STR_DB.StrFormat(x, 0), called unchanged (MISSING SOURCE)')
add('EXTERNAL', 'block SHIPS without WHERE clause', 'PAGE', 'SPSS1100_SEARCH (every port)', PS, None, 'TODO',
    'data scope to confirm (inventory 15 #2)')
add('EXTERNAL', 'P_SHPG_AGNT_NBR message', 'PROCESS', 'PRE-UPDATE', PG, 'SPSS1100.PRE_UPDATE', 'TODO',
    'APEX text for a refused update, to confirm (inventory 15 #3 / #4)')

# ---------------------------------------------------------------- write
cnt = collections.Counter(r[6] for r in rows)
def s(v):
    return 'NULL' if v is None else str(v) if isinstance(v, int) else "'%s'" % str(v).replace("'", "''")
out = ['''-- =============================================================================
-- SPSS1100 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object
--           (traceability matrix, analysis/SPSS1100/SPSS1100_apex_page_spec.md section 14)
-- Form    : SPSS1100.fmb (صيانة بيانات البواخر)
-- Author  : Claude Code
-- Date    : 2026-11-29
-- Version : 1.0 (step 03, package SPSS1100 version 002)
-- Generated by work/SPSS1100/step03/build_trace.py - %d objects: %s.
-- app_id 203530 = the SPSS application built from f345 (analysis/SPSS/SPSS_application_plan.md).
-- Re-runnable: deletes the form's rows first. NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS1100';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS1100';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS1100', 'SPSS', 'SPSS', 203530, 1100, 1100, 'SPSS1100',
     'SPSS1100', 'COMPLEX', 'DESIGN', NULL, NULL,
     'صيانة بيانات البواخر (SHIPS) - pages 1100, 110001; package SPSS1100 002 not compiled; GNRL / STR_DB missing source; business logic simple-medium');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS1100', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN''' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items())))]
for r in rows:
    out.append('    m(%s);' % ', '.join(s(v) for v in r))
out.append('END;\n/\n\nCOMMIT;\n')
open(os.path.join(ROOT, 'registry', 'SPSS1100_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
md = ['| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
for i, r in enumerate(rows, 1):
    md.append('| %d | %s |' % (i, ' | '.join(('`%s`' % r[1]) if j == 1 else ('-' if v is None else str(v).replace('|', '\\|'))
                                             for j, v in enumerate(r))))
open(os.path.join(ROOT, 'work', 'SPSS1100', 'step03', 'trace.md'), 'w', encoding='utf-8').write(
    '%d objects: %s.\n\n' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items()))) + '\n'.join(md) + '\n')
print(len(rows), dict(cnt))
