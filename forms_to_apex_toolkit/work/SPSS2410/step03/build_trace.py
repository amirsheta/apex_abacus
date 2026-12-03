# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS2410 traceability (step 03): every Forms object of forms/SPSS/SPSS2410_fmb.xml -> APEX component.
Writes registry/SPSS2410_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS2410/step03/trace.md
(section 14 of analysis/SPSS2410/SPSS2410_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2410/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS2410_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P, S = 2410, 241001
FUN = 'FUNCS (page 0 drawer) + DA "<code> EXECUTE-FUNCTION" / "FUNCTION CONFIRMED" + process EXECUTE-FUNCTION'

# (type, name) -> (apex type, apex name, page, member, status, notes)
BL = 'VSSL_BL_ITEMS'
MAP = {
    ('BLOCK', 'VSSL_BL_ITEMS'): ('REGION', 'VSSL_BL_ITEMS (Form on VSSL_BL_ITEMS, key ROWID, fetch only)', P, None, 'MAPPED',
                                 'single record; saved by SPSS2410.SAVE_ROW (VARIANCE_STA_CD / QTY / WT)'),
    ('BLOCK', 'TITLE'): ('REGION', 'VSSL_BL_ITEMS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS NULL)'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): (None, None, None, None, 'DROPPED',
                                                 'NIB frame + CGDV lists (LOVs) + :GLOBAL.ITEM_SEQ := NULL (no global in APEX)'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'KEY-DELREC', P, 'SPSS2410.KEY_DELREC', 'MAPPED', 'page 0 DELETE (NIB.KEY_DELREC)'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', 'VSSL_BL_ITEMS UPDATE', P, 'SPSS2410.SAVE_ROW', 'MAPPED', 'page 0 SAVE (NIB.KEY_F5 COMMIT)'),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): ('PROCESS', 'EXECUTE-QUERY', P, 'SPSS2410.PRE_QUERY', 'MAPPED', 'NIB.KEY_EXEQRY'),
    ('TRIGGER', 'FORM.KEY-CLRBLK'): ('BUTTON', 'P0 CLEAR', 0, None, 'MAPPED', 'f345 page 0 CLEAR (clear cache of 2410, D4)'),
    ('TRIGGER', 'FORM.KEY-CLRFRM'): ('BUTTON', 'P0 CLEAR', 0, None, 'MAPPED', 'f345 page 0 CLEAR'),
    ('TRIGGER', 'TOOLBAR.SAVE.WHEN-BUTTON-PRESSED'): ('PROCESS', 'VSSL_BL_ITEMS UPDATE', P, 'SPSS2410.SAVE_ROW', 'MAPPED',
                                                      'page 0 SAVE (COMMIT)'),
    ('TRIGGER', 'VSSL_BL_ITEMS.PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY + CALLER PARAMETERS', P, 'SPSS2410.PRE_QUERY', 'MAPPED',
                                             'caller BL + :GLOBAL.ITEM_SEQ -> ROWID; QBE sub-queries not needed'),
    ('TRIGGER', 'VSSL_BL_ITEMS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, 'SPSS2410.POST_QUERY', 'MAPPED', 'CGFK$QRY_* names'),
    ('TRIGGER', 'VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE'): ('PROCESS', 'CALLER PARAMETERS + WHEN-NEW-RECORD-INSTANCE', P,
                                                            'SPSS2410.WHEN_NEW_RECORD_INSTANCE', 'MAPPED',
                                                            'keys from the parameters, names, variance items read only'),
    ('TRIGGER', 'VSSL_BL_ITEMS.WHEN-VALIDATE-RECORD'): ('VALIDATION', 'WHEN-VALIDATE-RECORD', P, 'SPSS2410.WHEN_VALIDATE_RECORD',
                                                        'MAPPED', '18-222 / 223 / 224 / 226 at SAVE'),
    ('TRIGGER', 'VSSL_BL_ITEMS.KEY-DELREC'): ('PROCESS', 'KEY-DELREC', P, 'SPSS2410.KEY_DELREC', 'MAPPED', 'CGRI$CHK_VSSL_BL_ITEMS'),
    ('TRIGGER', 'VSSL_BL_ITEMS.ON-DELETE'): ('PROCESS', 'ON-DELETE', P, 'SPSS2410.ON_DELETE', 'MAPPED', 'variance cleared (D2)'),
    ('TRIGGER', 'VSSL_BL_ITEMS.ON-ERROR'): (None, None, None, None, 'DROPPED',
                                            'FK / delete texts of columns this page never posts; FRM-40508/9/10 rights = f345 privileges'),
    ('TRIGGER', 'VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM'): ('VALIDATION', 'ITEM_SEQ VALIDATION + DA ITEM_SEQ WHEN-VALIDATE-ITEM', P,
                                                              'SPSS2410.ITEM_SEQ_VALIDATION / ITEM_SEQ_WHEN_VALIDATE_ITEM', 'MAPPED',
                                                              '18-219 (D3); Submit EXECUTE_QUERY'),
    ('TRIGGER', 'VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL'): ('LOV', 'Popup LOV P2410_ITEM_SEQ', P, 'LOV_APX.LOV_MANIFEST_BL_ITEMS',
                                                       'MAPPED', 'LOV form LOV_VSSL_BL_ITEMS (:GLOBAL.ITEM_SEQ only); '
                                                       'page 0 SEARCH = 241001'),
    ('TRIGGER', 'VSSL_BL_ITEMS.BLI_LOV_BUT.WHEN-BUTTON-PRESSED'): ('LOV', 'Popup LOV P2410_ITEM_SEQ', P,
                                                                  'LOV_APX.LOV_MANIFEST_BL_ITEMS', 'MAPPED',
                                                                  'button of the Popup LOV'),
    ('TRIGGER', 'VSSL_BL_ITEMS.VARIANCE_STA_CD.WHEN-VALIDATE-ITEM'): (
        'VALIDATION', 'VARIANCE_STA_CD VALIDATION + DA VARIANCE_STA_CD WHEN-VALIDATE-ITEM / LOCK', P,
        'SPSS2410.VARIANCE_STA_CD_VALIDATION / VARIANCE_STA_CD_VALIDATE_ITEM', 'MAPPED', '18-221; full variance copies ACTL_*'),
    ('TRIGGER', 'VSSL_BL_ITEMS.VARIANCE_STA_CD.WHEN-NEW-ITEM-INSTANCE'): ('DA', 'ITEM_SEQ WHEN-VALIDATE-ITEM (Submit EXECUTE_QUERY)',
                                                                         P, None, 'MAPPED', ':GLOBAL.ITEM_SEQ -> EXECUTE_QUERY'),
    ('TRIGGER', 'VSSL_BL_ITEMS.VARIANCE_QTY.WHEN-VALIDATE-ITEM'): ('DA', 'VARIANCE_QTY WHEN-VALIDATE-ITEM', P,
                                                                  'SPSS2410.VARIANCE_QTY_VALIDATION', 'MAPPED', '18-222 / 223'),
    ('TRIGGER', 'VSSL_BL_ITEMS.VARIANCE_WT.WHEN-VALIDATE-ITEM'): ('DA', 'VARIANCE_WT WHEN-VALIDATE-ITEM', P,
                                                                 'SPSS2410.VARIANCE_WT_VALIDATION', 'MAPPED', '18-224 / 226'),
    ('TRIGGER', 'VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'Hijri check of a display-only item'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): (None, None, None, None, 'DROPPED', 'NULL (no function)'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): (None, None, None, None, 'DROPPED', 'NULL (no function)'),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'TMPLT dispatch = f345 drawer'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_MFST_TYPES, LOV_BL_ITEM_VARIANCE_STATUS', None,
                                                      'LOV_APX.REFERENCE_CODES', 'MAPPED', 'CG_REF_CODES MFST_TYPES / BL_ITEM_VARIANCE_STATUS'),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_'): ('PROCESS', 'POST-QUERY', P, 'SPSS2410.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_'): ('PROCESS', 'POST-QUERY', P, 'SPSS2410.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT'): ('PROCESS', 'POST-QUERY', P, 'SPSS2410.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_'): ('PROCESS', 'POST-QUERY', P, 'SPSS2410.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGRI$CHK_VSSL_BL_ITEMS'): ('PROCESS', 'KEY-DELREC', P, 'SPSS2410.KEY_DELREC', 'MAPPED', '10 dependent tables'),
    ('PROGRAM_UNIT', 'CG$SPSS2410_GLOBALS'): (None, None, None, None, 'DROPPED', 'Designer DEFAULT_WHERE holder (no QBE)'),
}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'CGTE$CHECK_CONSTRAINT_VIO', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT',
           'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV',
           'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'VSSL_BL_ITEMS.%s' % n: 'P2410_%s' % n for n in (
    'L_VM_SHIP_CD', 'L_VB_BL_STG_CD', 'L_SGT_MARK_REQ', 'PORT_CD', 'L_SDP_PORT_NAME', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT',
    'L_SHP_VSSL_ARBC_NAME', 'BL_SEQ', 'L_VB_BL_NBR', 'ITEM_SEQ', 'ITEM_GDS_DESC', 'BL_PNLTY_STA', 'GDS_TYPE_CD',
    'L_SGT_GDS_TYPE_DESC', 'ITEM_MARK', 'CNTNR_SEQ', 'L_VC_CNTNR_MRK', 'L_CNTT_CNTNR_TYPE', 'L_VC_CNTNR_TYPE_CD', 'ACTL_QTY',
    'L_PT_PKG_TYPE_DESC', 'ACTL_WGT', 'VARIANCE_STA_CD', 'VARIANCE_QTY', 'VARIANCE_WT', 'PKG_TYPE_CD')}
ITEM_MAP['VSSL_BL_ITEMS.BLI_LOV_BUT'] = 'button of the Popup LOV P2410_ITEM_SEQ'
PARAMS = {'P_CURR_PORT_CD': ('APP_ITEM', 'P_CURR_PORT_CD'), 'P_MODULE_ID': ('ITEM', 'P2410_MODULE_ID')}
PARAMS.update({x: ('ITEM', 'P2410_' + x) for x in ('P_MFST_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT', 'P_BL_SEQ')})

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
                        'Designer FK check of an entered value (CGFK$CHK_* / CGUV$ / CGRI$): items not entrable or checked by the DB'))
    for lv in fm.findall(NS + 'LOV'):
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer LOV never shown (KEY-LISTVAL guard only)'))
    for al in fm.findall(NS + 'Alert'):
        out.append(('ALERT', al.get('Name'), None, None, None, None, 'DROPPED', 'OLB alert -> FORMS_APX messages / apex.message.confirm'))
    for p in fm.findall(NS + 'ModuleParameter'):
        n = p.get('Name')
        if n in PARAMS:
            out.append(('PARAMETER', n, PARAMS[n][0], PARAMS[n][1], P if PARAMS[n][0] == 'ITEM' else None, None, 'MAPPED',
                        'caller parameter (page_url P2410_P_*)' if n.startswith('P_MFST') or n == 'P_BL_SEQ' else 'f345 session state'))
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
             '-- SPSS2410 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS2410/SPSS2410_apex_page_spec.md section 14)',
             '-- Form    : SPSS2410.fmb (الزيادة والنقص في أصناف البوالص الواردة)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-01', '-- Version : 1.0 (step 03, package SPSS2410 version 001)',
             '-- Generated by work/SPSS2410/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS2410';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS2410';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS2410', 'SPSS', 'SPSS', 203530, 2410, 241001, 'SPSS2410',",
             "     'SPSS2410', 'LOW', 'DESIGN', NULL, NULL,",
             "     'الزيادة والنقص في أصناف البوالص (VSSL_BL_ITEMS) - pages 2410, 241001; package SPSS2410 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS2410', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS2410_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS2410_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS2410', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
