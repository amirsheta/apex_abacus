# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS1900 traceability: every Forms object of forms/SPSS/SPSS1900_fmb.xml -> APEX target or rationale.
Writes registry/SPSS1900_registry.sql and work/SPSS1900/step03/trace.md (section 14 of the page spec).
Cloned from work/SPSS1800/step03/build_trace.py (code table) with the NIB frame entries of SPSS1700.
Unclassified business triggers stop the script.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS1900/step03/build_trace.py
"""
import os, collections
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
XML = os.path.join(ROOT, 'forms', 'SPSS', 'SPSS1900_fmb.xml')
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(XML).getroot().find(NS + 'FormModule')
PG, PS = 1900, 190001
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
rows = []

def add(t, name, comp=None, comp_name=None, page=None, member=None, status='MAPPED', notes=''):
    rows.append((t, name, comp, comp_name, page, member, status, notes))

# ---------------------------------------------------------------- blocks
B, C = 'STRG_FEES_SETTINGS', 'SC_PORTS'
BLOCKS = {
    'TITLE': ('REGION', 'STRG_FEES_SETTINGS_HERO', PG, None, 'MAPPED', 'OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE)'),
    'EDI_MSG': (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19)'),
    'LSIDE': ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side function menu -> page 0 FUNCS, f345 list Page Functions'),
    'TOOLBAR': ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    C: ('REGION', 'SC_PORTS (search criteria of page 190001) + item P1900_PORT_CD', PS, None, 'MAPPED',
        'control block: its PORT_CD is the port filter of the block WHERE clause (page 190001) and the port of the record '
        '(PRE-INSERT / PRE-UPDATE := SC_PORTS.PORT_CD -> one item on the column PORT_CD of page 1900)'),
    B: ('REGION', 'STRG_FEES_SETTINGS (Form, key ROWID, i:u:d)', PG, None, 'MAPPED',
        '10 records of the chosen port in Forms -> one record per page + search page 190001 (decision 1); '
        'ORDER BY SETTING_NAME, START_DATE in the search grid after the port'),
}
for b in fm.findall(NS + 'Block'):
    add('BLOCK', b.get('Name'), *BLOCKS[b.get('Name')])

# ---------------------------------------------------------------- items
ITEMS = {
    C + '.PORT_CD': ('PAGE_ITEM', 'P1900_PORT_CD + P190001_PORT_CD', PG, None, 'MAPPED',
                     'Popup LOV LOV_SD_PORTS: the port of the record (column PORT_CD) / the port filter of the search page'),
    C + '.BUTT': (None, None, None, None, 'DROPPED', 'LOV button -> the Popup LOV button of P1900_PORT_CD'),
    C + '.PORT_NAME': ('PAGE_ITEM', 'P1900_PORT_NAME', PG, 'SPSS1900.PORT_CD_WHEN_VALIDATE_ITEM', 'MAPPED',
                       'non-database Display Only; search grid column PORT_NAME'),
    B + '.PORT_CD': ('PAGE_ITEM', 'P1900_PORT_CD', PG, None, 'MAPPED', 'not displayed in Forms; = SC_PORTS.PORT_CD (one item)'),
    B + '.STRG_FEE_STNG_ISN': ('PAGE_ITEM', 'P1900_STRG_FEE_STNG_ISN', PG, 'SPSS1900.PRE_INSERT', 'MAPPED',
                               'Hidden column, filled by PRE-INSERT'),
}
for b in fm.findall(NS + 'Block'):
    bn = b.get('Name')
    for it in b.findall(NS + 'Item'):
        n = it.get('Name')
        full = '%s.%s' % (bn, n)
        if bn in FRAME:
            add('ITEM', full, None, None, None, None, 'DROPPED', 'OLB frame item -> f345 page template / page 0 toolbar / FUNCS')
        elif full in ITEMS:
            add('ITEM', full, *ITEMS[full])
        else:
            add('ITEM', full, 'PAGE_ITEM', 'P1900_' + n, PG, None, 'MAPPED', 'spec section 4')

# ---------------------------------------------------------------- triggers
LOV_GUARD = 'Designer "may the LOV be shown" check of an item without LOV'
CAL = 'Designer calendar (intrface.Disp_Calendar / Disp_date_con) -> Date Picker item'
BUSINESS = {
    ('FORM', 'KEY-ENTQRY'): ('PAGE', 'SPSS1900_SEARCH', PS, None, 'MAPPED', 'NIB.KEY_ENTQRY -> page 0 SEARCH'),
    ('FORM', 'KEY-EXEQRY'): ('PAGE', 'SPSS1900_SEARCH', PS, None, 'MAPPED', 'NIB.KEY_EXEQRY -> search grid'),
    ('FORM', 'KEY-DELREC'): ('PROCESS', 'Process form - DELETE', PG, None, 'MAPPED',
                             'NIB.KEY_DELREC (confirmation + delete) -> page 0 DELETE (f345 Confirm); no delete check in the form'),
    ('FORM', 'KEY-F5'): ('PROCESS', 'Process form', PG, None, 'MAPPED', 'NIB.KEY_F5 (commit) -> page 0 CREATE / SAVE'),
    ('FORM', 'KEY-CLRFRM'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'clear_form + CG$WHEN_NEW_FORM_INSTANCE (lists: shared LOVs)'),
    ('FORM', 'KEY-CLRBLK'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'NIB.KEY_CLRBLK'),
    ('FORM', 'KEY-EXIT'): ('BUTTON', 'BACK (page 0 toolbar)', 0, None, 'MAPPED', 'NIB.KEY_EXIT'),
    ('FORM', 'KEY-F9'): ('REGION', 'FUNCS (page 0)', 0, None, 'MAPPED', 'functions menu (no function of this form)'),
    ('FORM', 'WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS / HEADER TITLE', PG, None, 'MAPPED',
                                         'NIB frame + CG$WHEN_NEW_FORM_INSTANCE (list SETTING_DATATYPE -> shared LOV)'),
    ('FORM', 'PRE-FORM'): (None, None, None, None, 'DROPPED', 'NIB.PRE_FORM, NLS date format, help globals'),
    (C, 'KEY-HELP'): (None, None, None, None, 'DROPPED', 'Designer help file (empty CG$HP_HFILE)'),
    (C + '.PORT_CD', 'KEY-LISTVAL'): ('LOV', 'LOV_SD_PORTS (Popup LOV of P1900_PORT_CD / P190001_PORT_CD)', PG, None, 'MAPPED',
                                      'LOV guard + PU CALL_SD_PORTS_LOV'),
    (C + '.PORT_CD', 'KEY-NEXT-ITEM'): ('DA', 'PORT_CD KEY-NEXT-ITEM (page 190001, refresh the grid)', PS, None, 'MAPPED',
                                        'GO_ITEM SETTING_NAME -> WHEN-NEW-BLOCK-INSTANCE EXECUTE_QUERY of the port'),
    (C + '.PORT_CD', 'WHEN-VALIDATE-ITEM'): ('DA', 'PORT_CD WHEN-VALIDATE-ITEM + Before Header process of the same name', PG,
                                             'SPSS1900.PORT_CD_WHEN_VALIDATE_ITEM', 'MAPPED', 'port name of SD_PORTS'),
    (C + '.BUTT', 'WHEN-BUTTON-PRESSED'): (None, None, None, None, 'DROPPED', 'GO_ITEM + LIST_VALUES -> Popup LOV button'),
    (C + '.PORT_NAME', 'KEY-LISTVAL'): (None, None, None, None, 'DROPPED', LOV_GUARD + ' (non-database name)'),
    (B, 'PRE-INSERT'): ('PROCESS', 'PRE-INSERT', PG, 'SPSS1900.PRE_INSERT', 'MAPPED',
                        'GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, STRG_FEE_STNG_SEQ); PORT_CD := SC_PORTS.PORT_CD = the item itself'),
    (B, 'PRE-UPDATE'): ('PROCESS', 'PRE-UPDATE', PG, 'SPSS1900.PRE_UPDATE', 'MAPPED', 'START_DATE < SYSDATE refused'),
    (B, 'WHEN-NEW-BLOCK-INSTANCE'): ('PAGE', 'SPSS1900_SEARCH (grid refresh)', PS, None, 'MAPPED', 'EXECUTE_QUERY of the chosen port'),
    (B, 'KEY-DUPREC'): (None, None, None, None, 'DROPPED', 'Duplicate Record keeping the ISN: no Duplicate Record in APEX'),
    (B, 'ON-ERROR'): ('MESSAGE', 'SFS_PK, OCO_4790756', None, None, 'MAPPED',
                      'constraint texts -> Text Messages (FORMS_APX.apex_error_handler); other errors keep the database text'),
    (B, 'KEY-HELP'): (None, None, None, None, 'DROPPED', 'Designer help file (empty CG$HP_HFILE)'),
    (B + '.SETTING_NAME', 'KEY-LISTVAL'): (None, None, None, None, 'DROPPED', LOV_GUARD),
    (B + '.SETTING_NAME', 'WHEN-VALIDATE-ITEM'): ('DA', 'SETTING_NAME WHEN-VALIDATE-ITEM + validation SETTING_NAME VALIDATION', PG,
                                                  'SPSS1900.SETTING_NAME_VALIDATE_ITEM / SETTING_NAME_VALIDATION', 'MAPPED',
                                                  'English characters, UPPER, CGUV$CHK_OCO_4790756 warning (FORMS_APX.MESSAGE)'),
    (B + '.SETTING_DESCRIPTION', 'KEY-LISTVAL'): (None, None, None, None, 'DROPPED', LOV_GUARD),
    (B + '.START_DATE', 'WHEN-VALIDATE-ITEM'): ('DA', 'START_DATE WHEN-VALIDATE-ITEM (+ validation END_DATE VALIDATION)', PG,
                                                'SPSS1900.START_DATE_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                'end date before the start date, CGUV$CHK_OCO_4790756 warning; year check commented out in Forms'),
    (B + '.START_DATE', 'KEY-LISTVAL'): (None, None, None, None, 'DROPPED', CAL),
    (B + '.START_DATE', 'KEY-F4'): (None, None, None, None, 'DROPPED', CAL + ' (Hijri / Gregorian converter)'),
    (B + '.END_DATE', 'WHEN-VALIDATE-ITEM'): ('DA', 'END_DATE WHEN-VALIDATE-ITEM + validation END_DATE VALIDATION', PG,
                                              'SPSS1900.END_DATE_VALIDATION', 'MAPPED', 'end date before the start date'),
    (B + '.END_DATE', 'KEY-LISTVAL'): (None, None, None, None, 'DROPPED', CAL),
    (B + '.END_DATE', 'KEY-F4'): (None, None, None, None, 'DROPPED', CAL + ' (Hijri / Gregorian converter)'),
    (B + '.SETTING_DATATYPE', 'WHEN-LIST-CHANGED'): ('DA', 'SETTING_DATATYPE WHEN-LIST-CHANGED (native Clear)', PG, None, 'MAPPED',
                                                     ':SETTING_VALUE := NULL'),
    (B + '.SETTING_VALUE', 'KEY-LISTVAL'): (None, None, None, None, 'DROPPED', LOV_GUARD),
    (B + '.SETTING_VALUE', 'WHEN-VALIDATE-ITEM'): ('DA', 'SETTING_VALUE WHEN-VALIDATE-ITEM + validation SETTING_VALUE VALIDATION', PG,
                                                   'SPSS1900.SETTING_VALUE_VALIDATE_ITEM / SETTING_VALUE_VALIDATION', 'MAPPED',
                                                   'digits (type 2) / date ddmmyyyy -> dd-mm-yyyy (type 3), STR_DB.RemoveRepeat'),
}
used = set()
for owner_el, owner in [(fm, 'FORM')] + [(b, b.get('Name')) for b in fm.findall(NS + 'Block')]:
    for t in owner_el.findall(NS + 'Trigger'):
        tn = t.get('Name')
        key = (owner, tn)
        if key in BUSINESS:
            add('TRIGGER', '%s.%s' % key, *BUSINESS[key]); used.add(key)
        elif owner in FRAME:
            add('TRIGGER', '%s.%s' % key, None, None, None, None, 'DROPPED', 'OLB frame block trigger (toolbar keys)')
        elif owner == 'FORM':
            add('TRIGGER', '%s.%s' % key, None, None, None, None, 'DROPPED',
                'screen frame (NIB): toolbar / record keys / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS)')
        else:
            raise SystemExit('unclassified block trigger %s %s' % key)
    if owner_el is fm:
        continue
    for it in owner_el.findall(NS + 'Item'):
        for t in it.findall(NS + 'Trigger'):
            full = '%s.%s' % (owner, it.get('Name'))
            tn = t.get('Name')
            if (full, tn) in BUSINESS:
                add('TRIGGER', '%s.%s' % (full, tn), *BUSINESS[(full, tn)]); used.add((full, tn))
            elif owner in FRAME:
                add('TRIGGER', '%s.%s' % (full, tn), None, None, None, None, 'DROPPED', 'OLB frame item trigger (mouse / toolbar)')
            else:
                raise SystemExit('unclassified trigger %s %s' % (full, tn))
if set(BUSINESS) - used:
    raise SystemExit('BUSINESS entries without a trigger: %s' % sorted(set(BUSINESS) - used))

# ---------------------------------------------------------------- program units
PUS = {
    'EXECUTE_FUNCTION': ('REGION', 'FUNCS (page 0)', 0, None, 'MAPPED', 'f345 Page Functions (no function of this form)'),
    'MOUSE_CLICK': ('REGION', 'FUNCS (page 0)', 0, None, 'MAPPED', 'function list click'),
    'EXEC_FUNS': (None, None, None, None, 'DROPPED', 'body NULL;'),
    'ADJ_FUNS': (None, None, None, None, 'DROPPED', 'body NULL;'),
    'CG$WHEN_NEW_FORM_INSTANCE': (None, None, None, None, 'DROPPED', 'lists -> shared LOVs'),
    'CGDV$POPULATE_DYNAMIC_LISTS': ('LOV', 'LOV_FIELD_DATATYPE', PG, None, 'MAPPED',
                                    'CG_REF_CODES FIELD_DATATYPE (SETTING_DATATYPE; LOV_APX.REFERENCE_CODES)'),
    'CGTE$CHECK_CONSTRAINT_VIO': ('MESSAGE', 'SFS_PK, OCO_4790756', None, None, 'MAPPED',
                                  'ORA-00001 texts (MSGGETTEXT 6, CIC_AMSG); ORA-2290 / -20xxx keep the database text'),
    'CGUI$GET_NEXT_STRG_FEE_STNG_SE': ('PACKAGE', 'SPSS1900.PRE_INSERT', None, 'SPSS1900.PRE_INSERT', 'MAPPED',
                                       'the same GNRL.GET_SEQUENCE_VALUE call (never reached after the first statement)'),
    'CGUV$CHK_OCO_4790756': ('PACKAGE', 'private setting_exists / warn_setting_exists', None,
                             'SPSS1900.SETTING_NAME_VALIDATE_ITEM, START_DATE_WHEN_VALIDATE_ITEM', 'MAPPED',
                             'name / port / start date of a new record; the queried-record branch never finds a row'),
    'CALL_SD_PORTS_LOV': ('LOV', 'LOV_SD_PORTS', PG, None, 'MAPPED',
                          'CALL_FORM LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME) -> Popup LOV (LOV_APX.LOV_SD_PORTS) + FOS port name'),
}
for pu in fm.findall(NS + 'ProgramUnit'):
    n = pu.get('Name')
    add('PROGRAM_UNIT', n, *PUS.get(n, (None, None, None, None, 'DROPPED',
                                        'NIB frame unit (timers, window caption, print, EDI messages, parameter list)')))

# ---------------------------------------------------------------- record groups, alerts, parameters, canvases, windows, libraries
add('RECORD_GROUP', 'CGDV$DLRG (runtime, 1 list)', 'LOV', 'LOV_FIELD_DATATYPE', PG, None, 'MAPPED', 'CG_REF_CODES FIELD_DATATYPE')
for a in fm.findall(NS + 'Alert'):
    n = a.get('Name')
    if n in ('CFG_ERROR', 'CFG_INFORMATION'):
        add('ALERT', n, 'APP_ITEM', 'page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE)', None, None, 'MAPPED',
            'STR.DispAlert ERROR / INFORMATION')
    elif n in ('USR_CONFIRM', 'USR_WARNING_B'):
        add('ALERT', n, 'DA', 'page 0 DELETE Confirm (f345)', 0, None, 'MAPPED', 'NIB.KEY_DELREC confirmation')
    else:
        add('ALERT', n, None, None, None, None, 'DROPPED', 'OLB alert not used by the business code')
for p in fm.findall(NS + 'ModuleParameter'):
    n = p.get('Name')
    if n == 'P_MODULE_ID':
        add('PARAMETER', n, 'PAGE_ITEM', 'P1900_MODULE_ID', PG, None, 'MAPPED', 'FORMS_APX.GET_MODULE_ID')
    elif n == 'P_CURR_PORT_CD':
        add('PARAMETER', n, 'APP_ITEM', 'P_CURR_PORT_CD', None, 'SPSS1900.PRE_INSERT', 'MAPPED',
            'f345 application item; sequence port of PRE-INSERT')
    elif n == 'P_USER_ID':
        add('PARAMETER', n, 'APP_ITEM', 'SSO_APP_USER', None, None, 'MAPPED', 'f345 application item (frame only)')
    else:
        add('PARAMETER', n, None, None, None, None, 'DROPPED', 'used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers)')
for c in fm.findall(NS + 'Canvas'):
    n = c.get('Name')
    add('CANVAS', n, *(('PAGE', 'SPSS1900', PG, None, 'MAPPED', 'regions STRG_FEES_SETTINGS (+ SC_PORTS on page 190001)')
                       if n == 'CG$PAGE_1' else (None, None, None, None, 'DROPPED', 'OLB frame canvas')))
for w in fm.findall(NS + 'Window'):
    add('WINDOW', w.get('Name'), 'PAGE', 'SPSS1900', PG, None, 'MAPPED', 'one page')
for l in fm.findall(NS + 'AttachedLibrary'):
    n = l.get('Name')
    if n == 'CIC_LIB':
        add('LIBRARY', n, 'PACKAGE', 'FORMS_APX', None, None, 'MAPPED',
            'STR.DispAlert -> FORMS_APX texts, NIB / TMPLT -> page 0 toolbar / FUNCS, intrface calendars -> Date Picker')
    elif n == 'CIC_AMSG':
        add('LIBRARY', n, 'MESSAGE', 'SFS_PK, OCO_4790756 / warning text', None, None, 'MAPPED',
            'Des$Form_errors.MSGGETTEXT 6 -> Arabic mess_list text (scripts/cic_amsg.py)')
    else:
        add('LIBRARY', n, None, None, None, None, 'DROPPED', 'frame / client library (windows, timers, help, DLLs)')
for g in ('PORT_CD', 'PORT_NAME'):
    add('GLOBAL', g, None, None, None, None, 'DROPPED', 'return values of the LOV form LOV_SD_PORTS -> Popup LOV + FOS port name')
add('GLOBAL', 'CG$TEMP_0', None, None, None, None, 'DROPPED', 'KEY-DUPREC ISN copy')
for g in ('CURRENT_VER', 'CG$HP_HFILE', 'CG$HP_HPATH', 'EXIT', 'G_TIME_OUT', 'ITEM_NAME', 'SYSTEM_OBJ', 'TIMER'):
    add('GLOBAL', g, None, None, None, None, 'DROPPED', 'versions / help / frame / timers')
add('EXTERNAL', 'GNRL.GET_SEQUENCE_VALUE', 'PACKAGE', 'SPSS1900.PRE_INSERT', None, 'SPSS1900.PRE_INSERT', 'MAPPED',
    'DB package, MISSING SOURCE, called unchanged')
add('EXTERNAL', 'STR_DB.RemoveRepeat', 'PACKAGE', 'SPSS1900.SETTING_VALUE_VALIDATE_ITEM', None,
    'SPSS1900.SETTING_VALUE_VALIDATE_ITEM', 'MAPPED', 'DB package, MISSING SOURCE, called unchanged')
add('EXTERNAL', 'LOV form LOV_SD_PORTS', 'LOV', 'LOV_SD_PORTS', PG, None, 'MAPPED', 'LOV_APX.LOV_SD_PORTS (as IMPR1110)')
add('EXTERNAL', 'block STRG_FEES_SETTINGS 10 records', 'PAGE', 'SPSS1900 + SPSS1900_SEARCH', PG, None, 'MAPPED',
    'one record per page, the rows of a port on the search page (user decision 2026-11-29)')

# ---------------------------------------------------------------- write
cnt = collections.Counter(r[6] for r in rows)
def s(v):
    return 'NULL' if v is None else str(v) if isinstance(v, int) else "'%s'" % str(v).replace("'", "''")
out = ['''-- =============================================================================
-- SPSS1900 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object
--           (traceability matrix, analysis/SPSS1900/SPSS1900_apex_page_spec.md section 14)
-- Form    : SPSS1900.fmb (متغيرات رسوم الأرضيات)
-- Author  : Claude Code
-- Date    : 2026-11-29
-- Version : 1.0 (step 03, package SPSS1900 version 001)
-- Generated by work/SPSS1900/step03/build_trace.py - %d objects: %s.
-- app_id 203530 = the SPSS application built from f345 (analysis/SPSS/SPSS_application_plan.md).
-- Re-runnable: deletes the form's rows first. NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS1900';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS1900';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS1900', 'SPSS', 'SPSS', 203530, 1900, 1900, 'SPSS1900',
     'SPSS1900', 'MEDIUM', 'DESIGN', NULL, NULL,
     'متغيرات رسوم الأرضيات (STRG_FEES_SETTINGS by port) - pages 1900, 190001; package SPSS1900 001 not compiled; business logic: item checks, value format, sequence, update date rule');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS1900', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN''' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items())))]
for r in rows:
    out.append('    m(%s);' % ', '.join(s(v) for v in r))
out.append('END;\n/\n\nCOMMIT;\n')
open(os.path.join(ROOT, 'registry', 'SPSS1900_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
md = ['| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
for i, r in enumerate(rows, 1):
    md.append('| %d | %s |' % (i, ' | '.join(('`%s`' % r[1]) if j == 1 else ('-' if v is None else str(v).replace('|', '\\|'))
                                             for j, v in enumerate(r))))
open(os.path.join(ROOT, 'work', 'SPSS1900', 'step03', 'trace.md'), 'w', encoding='utf-8').write(
    '%d objects: %s.\n\n' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items()))) + '\n'.join(md) + '\n')
print(len(rows), dict(cnt))
