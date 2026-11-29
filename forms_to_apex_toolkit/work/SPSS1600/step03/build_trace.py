# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS1600 traceability: every Forms object of forms/SPSS/SPSS1600_fmb.xml -> APEX target or rationale.
Writes registry/SPSS1600_registry.sql and work/SPSS1600/step03/trace.md (section 14 of the page spec).
Cloned from work/SPSS1100/step03/build_trace.py. Unclassified business triggers stop the script.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1600/step03/build_trace.py
"""
import os, collections
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
XML = os.path.join(ROOT, 'forms', 'SPSS', 'SPSS1600_fmb.xml')
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(XML).getroot().find(NS + 'FormModule')
PG, PS = 1600, 160001
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
rows = []

def add(t, name, comp=None, comp_name=None, page=None, member=None, status='MAPPED', notes=''):
    rows.append((t, name, comp, comp_name, page, member, status, notes))

# ---------------------------------------------------------------- blocks
BLOCKS = {
    'TITLE': ('REGION', 'BA_BUILDINGS_HERO', PG, None, 'MAPPED', 'OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE)'),
    'EDI_MSG': (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19)'),
    'LSIDE': ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side function menu -> page 0 FUNCS, f345 list Page Functions'),
    'TOOLBAR': ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    'BA_BUILDINGS': ('REGION', 'BA_BUILDINGS (Form, key ROWID, i:u:d)', PG, None, 'MAPPED',
                     'master, single record, no WHERE clause, ORDER BY BLDG_CD; delete via page 0 DELETE'),
    'BA_WAREHOUSES': ('REGION', 'BA_WAREHOUSES (editable IG, i:u:d)', PG, 'SPSS1600.BA_WAREHOUSES_SAVE_ROW', 'MAPPED',
                      'detail (5 rows), WHERE PORT_CD / BLDG_CD of the master, ORDER BY WHSE_CD; shown once the building is stored'),
}
for b in fm.findall(NS + 'Block'):
    add('BLOCK', b.get('Name'), *BLOCKS[b.get('Name')])
    for r in b.findall(NS + 'Relation'):
        add('RELATION', '%s.%s' % (b.get('Name'), r.get('Name')), 'REGION', 'BA_WAREHOUSES grid SQL WHERE + column defaults',
            PG, None, 'MAPPED', 'BW.BLDG_CD = BB.BLDG_CD AND BW.PORT_CD = BB.PORT_CD; Prevent Masterless Operations -> grid shown '
            'only when P0_PAGE_PK is set; master delete refused while warehouses exist (PRE_DELETE)')

# ---------------------------------------------------------------- items
ITEM_DROP = {
    'BA_BUILDINGS.PORT_CD2': 'LOV button of PORT_CD: the item is never enterable',
    'BA_WAREHOUSES.LOV_BUT': 'LOV button of IMPR_NBR -> Popup LOV button of the grid column IMPR_NBR',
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
        elif bn == 'BA_WAREHOUSES':
            add('ITEM', full, 'IG_COLUMN', n, PG, None, 'MAPPED', 'spec section 4.2')
        else:
            add('ITEM', full, 'PAGE_ITEM', 'P1600_' + n, PG, None, 'MAPPED', 'spec section 4.1')
add('ITEM', 'P1600_BLDG_EXISTS (new)', 'PAGE_ITEM', 'P1600_BLDG_EXISTS', PG, 'SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM', 'MAPPED',
    ':GLOBAL.Exec_Query_Now + COUNT(*) of BLDG_NAME.WHEN-NEW-ITEM-INSTANCE (Y = existing building)')

# ---------------------------------------------------------------- triggers
B, D = 'BA_BUILDINGS', 'BA_WAREHOUSES'
BUSINESS = {
    ('FORM', 'KEY-ENTQRY'): ('PAGE', 'SPSS1600_SEARCH', PS, None, 'MAPPED', 'NIB.KEY_ENTQRY -> page 0 SEARCH'),
    ('FORM', 'KEY-EXEQRY'): ('PAGE', 'SPSS1600_SEARCH', PS, None, 'MAPPED', 'NIB.KEY_EXEQRY -> search grid'),
    ('FORM', 'KEY-DELREC'): ('PROCESS', 'Process form - DELETE', PG, None, 'MAPPED',
                             'NIB.KEY_DELREC; the block triggers KEY-DELREC run instead'),
    ('FORM', 'KEY-F5'): ('PROCESS', 'Process form + BA_WAREHOUSES - Save Interactive Grid Data', PG, None, 'MAPPED',
                         'NIB.KEY_F5 (commit) -> page 0 CREATE / SAVE'),
    ('FORM', 'KEY-CLRFRM'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'clear_form'),
    ('FORM', 'KEY-CLRBLK'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'NIB.KEY_CLRBLK'),
    ('FORM', 'KEY-EXIT'): ('BUTTON', 'BACK (page 0 toolbar)', 0, None, 'MAPPED', 'NIB.KEY_EXIT'),
    ('FORM', 'KEY-F9'): ('REGION', 'FUNCS (page 0)', 0, None, 'MAPPED', 'functions menu (no function of this form)'),
    ('FORM', 'WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS / HEADER TITLE', PG, None, 'MAPPED',
                                         'NIB frame, EDI timers, CGBS2$ coordination; Exec_Query_Now / PORT_CD / BLDG_CD reset '
                                         '-> request EXECUTE_QUERY'),
    ('FORM', 'PRE-FORM'): (None, None, None, None, 'DROPPED', 'NIB.PRE_FORM, version globals, NLS date format, help globals'),
    ('FORM', 'ON-CLEAR-DETAILS'): ('REGION', 'BA_WAREHOUSES (grid SQL on the master items)', PG, None, 'MAPPED',
                                   'relation coordination (CGBS$ / Forms default)'),
    ('FORM', 'ON-POPULATE-DETAILS'): ('REGION', 'BA_WAREHOUSES (grid SQL on the master items)', PG, None, 'MAPPED',
                                      'relation coordination: the grid queries the building\'s warehouses'),
    ('FORM', 'WHEN-NEW-BLOCK-INSTANCE'): (None, None, None, None, 'DROPPED', 'CGBS$ block coordination (query mode A)'),
    (B, 'PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY', PG, 'SPSS1600.PRE_QUERY', 'MAPPED',
                       'globals of BLDG_CD -> request EXECUTE_QUERY; L_SDP_PORT_NAME criteria -> search page text'),
    (B, 'POST-QUERY'): ('PROCESS', 'POST-QUERY', PG, 'SPSS1600.POST_QUERY', 'MAPPED', 'Before Header after Initialize form'),
    (B, 'PRE-INSERT'): ('PROCESS', 'PRE-INSERT', PG, 'SPSS1600.PRE_INSERT', 'MAPPED', 'activity (18, 17, 1)'),
    (B, 'PRE-UPDATE'): ('PROCESS', 'PRE-UPDATE', PG, 'SPSS1600.PRE_UPDATE', 'MAPPED', 'activity (18, 17, 2) for a changed building'),
    (B, 'PRE-DELETE'): ('PROCESS', 'PRE-DELETE', PG, 'SPSS1600.PRE_DELETE', 'MAPPED', 'activity (18, 17, 3)'),
    (B, 'KEY-DELREC'): ('PROCESS', 'PRE-DELETE + Process form - DELETE', PG, 'SPSS1600.PRE_DELETE', 'MAPPED',
                        'CGRI$CHK_BA_BUILDINGS -> warehouses check; TMPLT.KEY_DELETE_RECORD confirm -> page 0 DELETE Confirm'),
    (B, 'WHEN-CREATE-RECORD'): ('PROCESS', 'WHEN-CREATE-RECORD', PG, 'SPSS1600.WHEN_CREATE_RECORD', 'MAPPED',
                                'PORT_CD, L_SDP_PORT_NAME; PORT_CD disabled -> readonly item'),
    (B, 'ON-ERROR'): ('MESSAGE', 'BB_PK, BW_BB_FK', None, None, 'MAPPED',
                      'constraint texts -> Text Messages (FORMS_APX.apex_error_handler); ORA-01031 texts dropped'),
    (D, 'PRE-QUERY'): (None, None, None, None, 'DROPPED', 'CGFK$DEFAULT_WHERE: query by owner name -> IG search field'),
    (D, 'POST-QUERY'): ('REGION', 'BA_WAREHOUSES (outer join IMPORTERS)', PG, None, 'MAPPED',
                        'L_IMP_ARBC_IMPR_NAME2; message 18-220 for a missing importer dropped (FK BW_IMP_FK keeps it valid)'),
    (D, 'PRE-INSERT'): ('PROCESS', 'BA_WAREHOUSES - Save Interactive Grid Data', PG, 'SPSS1600.BA_WAREHOUSES_PRE_INSERT', 'MAPPED',
                        'activity (18, 18, 1), WHSE_NBR = MAX + 1 (CGSP$DERIVE_SEQ)'),
    (D, 'PRE-UPDATE'): ('PROCESS', 'BA_WAREHOUSES - Save Interactive Grid Data', PG, 'SPSS1600.BA_WAREHOUSES_PRE_UPDATE', 'MAPPED',
                        'activity (18, 18, 2)'),
    (D, 'PRE-DELETE'): ('PROCESS', 'BA_WAREHOUSES - Save Interactive Grid Data', PG, 'SPSS1600.BA_WAREHOUSES_PRE_DELETE', 'MAPPED',
                        'activity (18, 18, 3)'),
    (D, 'KEY-DELREC'): ('PROCESS', 'BA_WAREHOUSES - Save Interactive Grid Data', PG, 'SPSS1600.BA_WAREHOUSES_PRE_DELETE', 'MAPPED',
                        'CGRI$CHK_BA_WAREHOUSES (ownerships); TMPLT.KEY_DELETE_RECORD -> IG row Delete + SAVE'),
    (D, 'ON-ERROR'): ('MESSAGE', 'BW_PK, BW_BW_UK_UK, BW_IMP_FK, BOW_BW_FK', None, None, 'MAPPED',
                      'constraint texts -> Text Messages; FRM-41105 / 41106 (masterless) -> grid only with a stored building'),
    (B + '.BLDG_CD', 'WHEN-VALIDATE-ITEM'): ('DA', 'BLDG_CD WHEN-VALIDATE-ITEM', PG, 'SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM', 'MAPPED',
                                             'existing building -> Submit EXECUTE_QUERY'),
    (B + '.BLDG_NAME', 'WHEN-NEW-ITEM-INSTANCE'): ('BRANCH', 'SPSS1600 - stay in the form', PG, 'SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM',
                                                   'MAPPED', 'COUNT(*) + CLEAR_BLOCK + EXECUTE_QUERY = page reload with P0_PAGE_PK'),
    (B + '.PORT_CD', 'WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'CGFK check of a never-entered item'),
    (B + '.PORT_CD', 'KEY-LISTVAL'): (None, None, None, None, 'DROPPED', 'LOV of an item that is never enterable'),
    (B + '.PORT_CD2', 'WHEN-BUTTON-PRESSED'): (None, None, None, None, 'DROPPED', 'LOV button of a non-enterable item'),
    (D + '.WHSE_CD', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BA_WAREHOUSES WHSE_CD VALIDATION + DA', PG, 'SPSS1600.WHSE_CD_VALIDATION',
                                             'MAPPED', 'CGUV$CHK_BW_PK (MSGGETTEXT 6)'),
    (D + '.IMPR_NBR', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'BA_WAREHOUSES IMPR_NBR VALIDATION + DA', PG,
                                              'SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM', 'MAPPED', 'importer of the port, owner name'),
    (D + '.IMPR_NBR', 'KEY-LISTVAL'): ('LOV', 'LOV_IMPR', PG, None, 'MAPPED', 'PU LOV_IMPR (CALL_FORM LOV_IMPR) -> Popup LOV column'),
    (D + '.IMPR_NBR', 'KEY-NEXT-ITEM'): (None, None, None, None, 'DROPPED', 'GO_ITEM to the owner name (navigation)'),
    (D + '.LOV_BUT', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_IMPR (Popup LOV button)', PG, None, 'MAPPED', 'PU LOV_IMPR'),
    (D + '.PORT_CD', 'WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                             'CGFK$WVI_CLR_DEPS_OVF: never runs (PORT_CD copied from the building)'),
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
    'LOV_IMPR': ('LOV', 'LOV_IMPR', PG, None, 'MAPPED', 'CALL_FORM LOV_IMPR -> Popup LOV (LOV_APX.IMPORTERS)'),
    'CG$WHEN_NEW_FORM_INSTANCE': (None, None, None, None, 'DROPPED', 'CGBS$ block synchronisation start-up'),
    'CG$SPSS1600_GLOBALS': (None, None, None, None, 'DROPPED', 'saved DEFAULT_WHERE of the blocks (QBE) -> region SQL'),
    'CGBS$TOGGLE': (None, None, None, None, 'DROPPED', 'CGBS$ query mode (always A)'),
    'CGBS$SET_QUERY_MODE': (None, None, None, None, 'DROPPED', 'body NULL;'),
    'CGBS$MESSAGE_QUERY_MODE': (None, None, None, None, 'DROPPED', 'status-line message'),
    'CGTE$CHECK_CONSTRAINT_VIO': ('MESSAGE', 'BB_PK, BW_PK, BW_BW_UK_UK', None, None, 'MAPPED',
                                  'ORA-00001 texts; SDP_PK / IMP_PK / IMP_BUSID_UK are other tables'),
    'CGFK$QRY_BA_BUILDINGS_BB_SDP_F': ('PACKAGE', 'SPSS1600.POST_QUERY', None, 'SPSS1600.POST_QUERY', 'MAPPED', 'private port_name'),
    'CGFK$CHK_BA_BUILDINGS_BB_SDP_F': (None, None, None, None, 'DROPPED', 'PORT_CD is never entered'),
    'CGFK$QRY_BA_WAREHOUSES_BW_IMP_': ('REGION', 'BA_WAREHOUSES (outer join IMPORTERS)', PG, None, 'MAPPED', 'owner name'),
    'CGFK$CHK_BA_WAREHOUSES_BW_IMP_': ('PACKAGE', 'SPSS1600.IMPR_NBR_VALIDATION', None, 'SPSS1600.IMPR_NBR_VALIDATION', 'MAPPED',
                                       'private importer_name'),
    'CGSF$CLRLU_BA_WAREHOUSES_BW_IM': ('PACKAGE', 'SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM', None,
                                       'SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM', 'MAPPED', 'empty IMPR_NBR clears the name'),
    'CGFK$CHK_BA_WAREHOUSES_BW_BB_F': (None, None, None, None, 'DROPPED', 'never called; BLDG_CD comes from the master'),
    'CGUV$CHK_BW_PK': ('PACKAGE', 'SPSS1600.WHSE_CD_VALIDATION', None, 'SPSS1600.WHSE_CD_VALIDATION', 'MAPPED', 'PORT_CD, WHSE_CD'),
    'CGUV$CHK_BW_BW_UK_UK': (None, None, None, None, 'DROPPED', 'never called; Text Message BW_BW_UK_UK'),
    'CGSP$DERIVE_BA_WAREHOUSES_WHSE': ('PACKAGE', 'SPSS1600.BA_WAREHOUSES_PRE_INSERT', None, 'SPSS1600.BA_WAREHOUSES_PRE_INSERT',
                                       'MAPPED', 'WHSE_NBR = MAX + 1 in the building'),
    'CGRI$CHK_BA_BUILDINGS': ('PACKAGE', 'SPSS1600.PRE_DELETE', None, 'SPSS1600.PRE_DELETE', 'MAPPED',
                              'private warehouses_exist, MSGGETTEXT 5 (CIC_AMSG)'),
    'CGRI$CHK_BA_WAREHOUSES': ('PACKAGE', 'SPSS1600.BA_WAREHOUSES_PRE_DELETE', None, 'SPSS1600.BA_WAREHOUSES_PRE_DELETE', 'MAPPED',
                               'private ownerships_exist, MSGGETTEXT 5 (CIC_AMSG)'),
}
for pu in fm.findall(NS + 'ProgramUnit'):
    n = pu.get('Name')
    add('PROGRAM_UNIT', n, *PUS.get(n, (None, None, None, None, 'DROPPED',
                                        'NIB wrapper not called by business code (timers, EDI ticker, window, print, roles)')))

# ---------------------------------------------------------------- LOVs, record groups, alerts, parameters, canvases, windows, libraries
for l in fm.findall(NS + 'LOV'):
    add('LOV', l.get('Name'), None, None, None, None, 'DROPPED', 'LOV of PORT_CD, never shown (item not enterable)')
for rg in fm.findall(NS + 'RecordGroup'):
    add('RECORD_GROUP', rg.get('Name'), None, None, None, None, 'DROPPED', 'record group of the PORT_CD LOV')
add('LOV_FORM', 'LOV_IMPR', 'LOV', 'LOV_IMPR (LOV_APX.IMPORTERS)', PG, None, 'MAPPED', 'IMPR_NBR; importers of the user\'s port')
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
        add('PARAMETER', n, 'PAGE_ITEM', 'P1600_MODULE_ID', PG, None, 'MAPPED', 'FORMS_APX.GET_MODULE_ID')
    elif n in ('P_CURR_PORT_CD', 'P_USER_ID', 'P_WS_ID'):
        add('PARAMETER', n, 'APP_ITEM', {'P_CURR_PORT_CD': 'P_CURR_PORT_CD', 'P_USER_ID': 'SSO_APP_USER',
                                         'P_WS_ID': 'P_GLOBAL_V_WS_ID'}[n], None, None, 'MAPPED', 'f345 application item')
    else:
        add('PARAMETER', n, None, None, None, None, 'DROPPED', 'used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers)')
for c in fm.findall(NS + 'Canvas'):
    n = c.get('Name')
    add('CANVAS', n, *(('PAGE', 'SPSS1600', PG, None, 'MAPPED', 'regions BA_BUILDINGS, BA_WAREHOUSES') if n == 'CG$PAGE_1'
                       else (None, None, None, None, 'DROPPED', 'OLB frame canvas')))
for w in fm.findall(NS + 'Window'):
    add('WINDOW', w.get('Name'), 'PAGE', 'SPSS1600', PG, None, 'MAPPED', 'one page')
for l in fm.findall(NS + 'AttachedLibrary'):
    n = l.get('Name')
    if n == 'CIC_LIB':
        add('LIBRARY', n, 'PACKAGE', 'FORMS_APX / ACTIVITY_DB', None, None, 'MAPPED',
            'STR -> FORMS_APX, ACTIVITY -> ACTIVITY_DB, TMPLT.KEY_DELETE_RECORD -> page 0 DELETE, TMPLT -> FUNCS')
    elif n == 'CIC_AMSG':
        add('LIBRARY', n, 'MESSAGE', 'texts in SPSS1600 constants / Text Messages', None, None, 'MAPPED',
            'Des$Form_errors.MSGGETTEXT -> CIC_AMSG mess_list (scripts/cic_amsg.py)')
    else:
        add('LIBRARY', n, None, None, None, None, 'DROPPED', 'frame / client library (windows, timers, help, DLLs)')
for gl in ('PORT_CD', 'BLDG_CD', 'EXEC_QUERY_NOW'):
    add('GLOBAL', gl, 'PROCESS', 'EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK)', PG, 'SPSS1600.PRE_QUERY', 'MAPPED', 'query key')
for gl in ('IMPR_NBR', 'IMPR_NAME'):
    add('GLOBAL', gl, None, None, None, None, 'DROPPED', 'return values of the LOV form LOV_IMPR -> Popup LOV')
add('GLOBAL', 'SHIP_CD', None, None, None, None, 'DROPPED', 'written by BLDG_NAME.WHEN-NEW-ITEM-INSTANCE, never read (copy of SPSS1100)')
for gl in ('CG$HP_HFILE', 'CG$HP_HPATH', 'CG$QUERY_MODE', 'EXIT', 'G_TIME_OUT', 'ITEM_NAME', 'SYSTEM_OBJ', 'TIMER',
           'V_INSERT', 'V_UPDATE', 'V_DELETE'):
    add('GLOBAL', gl, None, None, None, None, 'DROPPED', 'help / frame / timers / role rights (KEY_CONTROL)')
add('EXTERNAL', 'block BA_BUILDINGS without WHERE clause', 'PAGE', 'SPSS1600_SEARCH (every port)', PS, None, 'TODO',
    'data scope to confirm (inventory 15 #1)')
add('EXTERNAL', 'LOV_IMPR port', 'LOV', 'LOV_IMPR (P_CURR_PORT_CD)', PG, None, 'TODO',
    'LOV form lists importers of every port; FK BW_IMP_FK needs the building\'s port (inventory 15 #2)')

# ---------------------------------------------------------------- write
cnt = collections.Counter(r[6] for r in rows)
def s(v):
    return 'NULL' if v is None else str(v) if isinstance(v, int) else "'%s'" % str(v).replace("'", "''")
out = ['''-- =============================================================================
-- SPSS1600 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object
--           (traceability matrix, analysis/SPSS1600/SPSS1600_apex_page_spec.md section 14)
-- Form    : SPSS1600.fmb (صيانة بيانات مباني ومستودعات منطقة الإيداع)
-- Author  : Claude Code
-- Date    : 2026-11-29
-- Version : 1.0 (step 03, package SPSS1600 version 001)
-- Generated by work/SPSS1600/step03/build_trace.py - %d objects: %s.
-- app_id 203530 = the SPSS application built from f345 (analysis/SPSS/SPSS_application_plan.md).
-- Re-runnable: deletes the form's rows first. NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS1600';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS1600';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS1600', 'SPSS', 'SPSS', 203530, 1600, 1600, 'SPSS1600',
     'SPSS1600', 'COMPLEX', 'DESIGN', NULL, NULL,
     'صيانة بيانات مباني ومستودعات منطقة الإيداع (BA_BUILDINGS + BA_WAREHOUSES) - pages 1600, 160001; package SPSS1600 001 not compiled; business logic simple-medium');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS1600', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN''' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items())))]
for r in rows:
    out.append('    m(%s);' % ', '.join(s(v) for v in r))
out.append('END;\n/\n\nCOMMIT;\n')
open(os.path.join(ROOT, 'registry', 'SPSS1600_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
md = ['| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
for i, r in enumerate(rows, 1):
    md.append('| %d | %s |' % (i, ' | '.join(('`%s`' % r[1]) if j == 1 else ('-' if v is None else str(v).replace('|', '\\|'))
                                             for j, v in enumerate(r))))
open(os.path.join(ROOT, 'work', 'SPSS1600', 'step03', 'trace.md'), 'w', encoding='utf-8').write(
    '%d objects: %s.\n\n' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items()))) + '\n'.join(md) + '\n')
print(len(rows), dict(cnt))
