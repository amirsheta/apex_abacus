# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS4121 traceability (step 03): every Forms object of forms/SPSS/SPSS4121_fmb.xml -> APEX component.
Writes registry/SPSS4121_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS4121/step03/trace.md
(section 14 of analysis/SPSS4121/SPSS4121_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS4121/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS4121_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P, S = 4121, None
FUN = 'FUNCS (page 0 drawer) + DA "<code> EXECUTE-FUNCTION" / "FUNCTION CONFIRMED" + process EXECUTE-FUNCTION'
K = 'SPSS4121.'

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'BA_STRG_REQS'): ('REGION', 'BA_STRG_REQS (Form on BA_STRG_REQS, key ROWID, fetch only)', P, None, 'MAPPED',
                                'master, single record, query only; WHERE = caller parameters'),
    ('BLOCK', 'BA_STRG_REQ_ITEMS'): ('REGION', 'BA_STRG_REQ_ITEMS (editable IG, update only)', P,
                                     K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED', 'ACTL_QTY / PKGS_QTY_BALC / ACTL_WGT / PKGS_WGT_BALC'),
    ('BLOCK', 'CG$CTRL'): (None, None, None, None, 'DROPPED', 'Designer canvas control block'),
    ('BLOCK', 'TITLE'): ('REGION', 'BA_STRG_REQS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'PARAMETERS ENTRY / PARAMETERS / HEADER TITLE', P,
                                                 K + 'PARAMETERS_ENTRY', 'MAPPED', 'EXECUTE_QUERY with the parameters; GO_BLOCK items'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'PRE-DELETE', P, K + 'PRE_DELETE', 'MAPPED', 'page 0 DELETE refused'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', 'BA_STRG_REQ_ITEMS - Save Interactive Grid Data', P, K + 'BA_STRG_REQ_ITEMS_SAVE_ROW',
                                 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'TOOLBAR.SAVE.WHEN-BUTTON-PRESSED'): ('PROCESS', 'BA_STRG_REQ_ITEMS - Save Interactive Grid Data', P,
                                                      K + 'BA_STRG_REQ_ITEMS_SAVE_ROW', 'MAPPED', 'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'BA_STRG_REQS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', 'port name'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM'): (None, None, None, None, 'DROPPED',
                                                            'query-only block fixed to the caller request (spec D2)'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL'): (None, None, None, None, 'DROPPED',
                                                          'LOV form LOV_BA_STRG_REQS: query fixed to the caller request (spec D2)'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                'item never entered (Insert / Update Allowed = false)'),
    ('TRIGGER', 'BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM'): (None, None, None, None, 'DROPPED',
                                                           'query-only block fixed to the caller request (spec D2)'),
    ('TRIGGER', 'BA_STRG_REQS.GOODS_ORIGIN_CD.POST-CHANGE'): (None, None, None, None, 'DROPPED', 'body commented out (NULL)'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS', None,
                                                      'LOV_APX.REFERENCE_CODES', 'MAPPED', 'reused (SPSS4120); STRG_DIRECTION_CD hidden'),
    ('PROGRAM_UNIT', 'CGFK$QRY_BA_STRG_REQS_BASR_SDP'): ('PROCESS', 'POST-QUERY', P, K + 'POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED',
                                           'TMPLT dispatch; EXEC_FUNS is NULL: no function of its own'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL (every module function stays enabled)'),
    ('PROGRAM_UNIT', 'SHOW_STG_REQ_LOV'): (None, None, None, None, 'DROPPED', 'not called; LOV form LOV_BA_STRG_REQS (spec D2)'),
}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'CGTE$CHECK_CONSTRAINT_VIO', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT',
           'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV',
           'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'BA_STRG_REQS.%s' % n: 'P4121_%s' % n for n in (
    'PORT_CD', 'L_SDP_PORT_NAME', 'REQ_STA_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT', 'GOODS_ORIGIN_CD', 'STRG_REQ_RMRKS')}
ITEM_MAP.update({'BA_STRG_REQ_ITEMS.%s' % n: 'grid column %s' % n for n in (
    'STRD_ITEM_SEQ', 'ACTL_QTY', 'PKGS_QTY_BALC', 'ACTL_WGT', 'PKGS_WGT_BALC')})
for n in ('PORT_CD', 'STRG_REQ_NBR', 'STRG_REQ_DT'):
    ITEM_MAP['BA_STRG_REQ_ITEMS.' + n] = 'grid query join on BA_STRG_REQS (P0_PAGE_PK)'
PARAMS = {'P_PORT_CD': ('ITEM', 'P4121_P_PORT_CD'), 'P_STRG_REQ_NBR': ('ITEM', 'P4121_P_STRG_REQ_NBR'),
          'P_STRG_REQ_DT': ('ITEM', 'P4121_P_STRG_REQ_DT'), 'P_MODULE_ID': ('ITEM', 'P4121_MODULE_ID')}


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
                out.append(('ITEM', n, 'ITEM', ITEM_MAP[n], P, None, 'MAPPED', ''))
            else:
                out.append(('ITEM', n, None, None, None, None, 'DROPPED', 'not displayed (Visible = false) and not used'))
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
                        'frame / Designer runtime unit (f345, FORMS_APX, page 0)' if n in DROP_PU else
                        'Designer canvas / block-synchronisation / globals unit (APEX regions, Tabs Container)'
                        if n.startswith(('CGLY$', 'CGBS$', 'CG$')) else
                        'Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB'))
    for lv in fm.findall(NS + 'LOV'):
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer LOV never shown (KEY-LISTVAL guard only)'))
    for al in fm.findall(NS + 'Alert'):
        out.append(('ALERT', al.get('Name'), None, None, None, None, 'DROPPED', 'OLB alert -> FORMS_APX messages / apex.message.confirm'))
    for p in fm.findall(NS + 'ModuleParameter'):
        n = p.get('Name')
        if n in PARAMS:
            out.append(('PARAMETER', n, PARAMS[n][0], PARAMS[n][1], P if PARAMS[n][0] == 'ITEM' else None, None, 'MAPPED',
                        'f345 session state'))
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
        why = ('FRM / server texts -> APEX error handling' if 'ON-ERROR' in name else
               'Forms keyboard / LOV guard / calendar / help / frame (NIB) -> f345 page 0 and APEX built-ins')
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
             '-- SPSS4121 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS4121/SPSS4121_apex_page_spec.md section 14)',
             '-- Form    : SPSS4121.fmb (الكميات والأوزان الفعلية لأصناف طلب التخزين)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-02', '-- Version : 1.0 (step 03, package SPSS4121 version 001)',
             '-- Generated by work/SPSS4121/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS4121';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS4121';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS4121', 'SPSS', 'SPSS', 203530, 4121, 4121, 'SPSS4121',",
             "     'SPSS4121', 'LOW', 'DESIGN', NULL, NULL,",
             "     'أصناف طلب التخزين (BA_STRG_REQS query only + BA_STRG_REQ_ITEMS update only) - page 4121; package SPSS4121 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS4121', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS4121_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS4121_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS4121', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
