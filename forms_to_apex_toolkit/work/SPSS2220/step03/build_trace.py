# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS2220 traceability (step 03): every Forms object of forms/SPSS/SPSS2220_fmb.xml -> APEX component.
Writes registry/SPSS2220_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS2220/step03/trace.md
(section 14 of analysis/SPSS2220/SPSS2220_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2220/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS2220_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P = 2220

# (type, name) -> (apex type, apex name, page, member, status, notes)
MAP = {
    ('BLOCK', 'TRNF_LTRS'): ('REGION', 'TRNF_LTRS (Form on SHPMTS_TRNFR_LETRS, key ROWID, query only)', P, None, 'MAPPED',
                             'voyage header, ORDER BY VYG_DT DESC, VYG_NBR DESC -> search page 222001; no DML'),
    ('BLOCK', 'TRNFR_MFSTS'): ('REGION', 'TRNFR_MFSTS (read-only IG)', P, None, 'MAPPED',
                               '5 rows, ORDER BY VYG_MFST_NBR (column sort), CGBS$ detail of TRNF_LTRS, VSSL_MFST_TYPE = 1'),
    ('BLOCK', 'TRNFR_ITEMS'): ('REGION', 'TRNFR_ITEMS (read-only IG)', P, None, 'MAPPED',
                               'items of the selected manifest (P2220_TRNFR_MFSTS_ROW_ID), ORDER BY BL_SEQ (column sort)'),
    ('BLOCK', 'TITLE'): ('REGION', 'TRNF_LTRS_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS, list Page Functions'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'WHEN-CREATE-RECORD', P, 'SPSS2220.WHEN_CREATE_RECORD', 'MAPPED',
                                                 'globals reset (not needed in APEX); NIB frame code = f345'),
    ('TRIGGER', 'FORM.KEY-F9'): ('REGION', 'FUNCS (page 0 drawer)', 0, 'SPSS2220.ADJ_FUNS', 'MAPPED', 'side menu + ADJ_FUNS'),
    ('TRIGGER', 'FORM.ON-POPULATE-DETAILS'): ('DA', 'TRNFR_MFSTS SELECTION CHANGE', P, None, 'MAPPED', 'CGBS$.QUERY_DETAILS -> refresh TRNFR_ITEMS'),
    ('TRIGGER', 'FORM.ON-CLEAR-DETAILS'): ('DA', 'TRNFR_MFSTS SELECTION CHANGE', P, None, 'MAPPED', 'CGBS$.CLEAR_MASTER_DETAIL'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'PRE-DELETE', P, 'SPSS2220.PRE_DELETE', 'MAPPED', 'page 0 DELETE refused (query only)'),
    ('TRIGGER', 'FORM.KEY-F5'): ('PROCESS', 'PRE-UPDATE', P, 'SPSS2220.PRE_UPDATE', 'MAPPED', 'page 0 SAVE: nothing to save'),
    ('TRIGGER', 'TOOLBAR.SAVE.WHEN-BUTTON-PRESSED'): ('PROCESS', 'PRE-UPDATE', P, 'SPSS2220.PRE_UPDATE', 'MAPPED',
                                                      'page 0 SAVE (COMMIT: nothing to save)'),
    ('TRIGGER', 'TRNF_LTRS.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, 'SPSS2220.POST_QUERY', 'MAPPED', 'port name'),
    ('TRIGGER', 'TRNF_LTRS.PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY', P, 'SPSS2220.PRE_QUERY', 'MAPPED',
                                         'EXEC_QRY_NOW globals; CGFK$DEFAULT_WHERE QBE of PORT_NAME -> search text of 222001'),
    ('TRIGGER', 'TRNF_LTRS.L_STL_SRCE_PORT_CD.WHEN-VALIDATE-ITEM'): (
        'VALIDATION', 'L_STL_SRCE_PORT_CD VALIDATION + DA L_STL_SRCE_PORT_CD WHEN-VALIDATE-ITEM', P,
        'SPSS2220.L_STL_SRCE_PORT_CD_VALIDATION / SRCE_PORT_CD_VALIDATE_ITEM', 'MAPPED', '18-200 + PORT_NAME'),
    ('TRIGGER', 'TRNF_LTRS.L_STL_SRCE_PORT_CD.KEY-LISTVAL'): ('ITEM', 'P2220_L_STL_SRCE_PORT_CD (Popup LOV LOV_SD_PORTS)', P, None,
                                                              'MAPPED', 'CALL_PORT_LOV = PORTS_LOV'),
    ('TRIGGER', 'TRNF_LTRS.L_STL_SRCE_PORT_CD2.WHEN-BUTTON-PRESSED'): ('ITEM', 'P2220_L_STL_SRCE_PORT_CD (Popup LOV button)', P,
                                                                       None, 'MAPPED', 'do_key(LIST_VALUES)'),
    ('TRIGGER', 'TRNF_LTRS.L_STL_VYG_NBR.KEY-NEXT-ITEM'): ('DA', 'L_STL_VYG_NBR KEY-NEXT-ITEM', P,
                                                           'SPSS2220.L_STL_VYG_NBR_KEY_NEXT_ITEM', 'MAPPED',
                                                           '0 -> 18-550, 1 -> Submit EXECUTE_QUERY, > 1 -> search 222001'),
    ('TRIGGER', 'TRNF_LTRS.L_STL_VYG_NBR.KEY-LISTVAL'): ('PAGE', 'SPSS2220_SEARCH (222001)', 222001, None, 'MAPPED',
                                                         'CALL_VYG_LOV = page 0 SEARCH'),
    ('TRIGGER', 'TRNF_LTRS.VYG_NBR_LOV.WHEN-BUTTON-PRESSED'): ('PAGE', 'SPSS2220_SEARCH (222001)', 222001, None, 'MAPPED',
                                                              'page 0 SEARCH'),
    ('TRIGGER', 'TRNF_LTRS.L_STL_VYG_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'Hijri check of an entered date: item not entrable'),
    ('TRIGGER', 'TRNF_LTRS.L_STL_VYG_ARVL_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'item not entrable'),
    ('TRIGGER', 'TRNF_LTRS.L_STL_VYG_UNLD_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'item not entrable'),
    ('TRIGGER', 'TRNFR_MFSTS.POST-QUERY'): ('REGION', 'TRNFR_MFSTS grid SQL (outer join VSSL_MFSTS, SHIPS, SHPG_AGNTS)', P, None,
                                            'MAPPED', 'ship / agent names'),
    ('TRIGGER', 'TRNFR_MFSTS.PRE-QUERY'): ('REGION', 'TRNFR_MFSTS grid SQL (VSSL_MFST_TYPE = 1)', P, None, 'MAPPED',
                                           'QBE on SHPG_AGNT_NBR2 -> IG search'),
    ('TRIGGER', 'TRNFR_MFSTS.VYG_MFST_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'item not entrable'),
    ('TRIGGER', 'TRNFR_MFSTS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'item not entrable'),
    ('TRIGGER', 'TRNFR_ITEMS.POST-QUERY'): ('REGION', 'TRNFR_ITEMS grid SQL (outer join VSSL_BL_ITEMS, VSSL_CNTNRS, VSSL_BLS, BL_OWNERS)',
                                            P, None, 'MAPPED', 'DUPLICATE_TIMER (NIB) not converted'),
    ('TRIGGER', 'TRNFR_ITEMS.PRE-QUERY'): ('REGION', 'TRNFR_ITEMS grid search', P, None, 'MAPPED', 'QBE on ITEM_GDS_DESC -> IG search'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): ('DA', '<code> EXECUTE-FUNCTION', P, 'SPSS2220.CALL_FUNCTION', 'MAPPED',
                                    'CD5 -> 9007, CD10 -> 9009, CD20 -> 9010, TRNFR_TO_LEFT -> Submit SAVE'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): ('PROCESS', 'ADJ_FUNS', P, 'SPSS2220.ADJ_FUNS', 'MAPPED', 'P2220_ADJ_FUNS + BL / container check in CALL_FUNCTION'),
    ('PROGRAM_UNIT', 'CALL_VYG_LOV'): ('PAGE', 'SPSS2220_SEARCH (222001)', 222001, None, 'MAPPED', 'LOV form LOV_SEA_TRNFR_VYGS (block TRNFR_VYGS)'),
    ('PROGRAM_UNIT', 'CALL_PORT_LOV'): ('LOV', 'LOV_SD_PORTS', P, None, 'MAPPED', 'LOV form PORTS_LOV -> Popup LOV'),
    ('PROGRAM_UNIT', 'CALL_BL_CNTNRS_LOV'): ('PAGE', 'LOV_BL_CNTNRS (9007, SPSS2120)', 9007, 'SPSS2220.CALL_FUNCTION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CALL_BL_ITEMS_LOV'): ('PAGE', 'LOV_VSSL_BL_ITEMS (9009, SPSS2220)', 9009, 'SPSS2220.CALL_FUNCTION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CALL_BL_DLVRY_LOV'): ('PAGE', 'LOV_BL_DLVRY (9010, SPSS2220)', 9010, 'SPSS2220.CALL_FUNCTION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'EXECUTE_FUNCTION'): ('REGION', 'FUNCS (page 0 drawer)', 0, 'SPSS2220.CALL_FUNCTION', 'MAPPED', 'TMPLT dispatch'),
    ('PROGRAM_UNIT', 'CGFK$QRY_TRNF_LTRS_TV_SDP_FK'): ('PROCESS', 'POST-QUERY', P, 'SPSS2220.POST_QUERY', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$CHK_TRNF_LTRS_TV_SDP_FK'): ('VALIDATION', 'L_STL_SRCE_PORT_CD VALIDATION', P,
                                                       'SPSS2220.L_STL_SRCE_PORT_CD_VALIDATION', 'MAPPED', ''),
    ('PROGRAM_UNIT', 'CGFK$QRY_TRNFR_MFSTS_TVM_VM_FK'): ('REGION', 'TRNFR_MFSTS grid SQL', P, None, 'MAPPED', 'outer joins'),
    ('PROGRAM_UNIT', 'CGFK$QRY_TRNFR_ITEMS_STI_VBI_F'): ('REGION', 'TRNFR_ITEMS grid SQL', P, None, 'MAPPED', 'outer joins'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): (None, None, None, None, 'DROPPED',
                                                      'lists of hidden items VSSL_MFST_TYPE / VB_TYPE'),
}
DROP_PU = ('CG$WHEN_NEW_FORM_INSTANCE', 'CG$SPSS2220_GLOBALS', 'CGBS$TOGGLE', 'CGBS$SET_QUERY_MODE', 'CGBS$MESSAGE_QUERY_MODE',
           'CGTE$CHECK_CONSTRAINT_VIO', 'PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT', 'MOUSE_CLICK', 'TOGGEL_WND',
           'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV', 'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG',
           'WHEN_TIMER_EXPIRED_MSG')
ITEM_MAP = {'TRNF_LTRS.%s' % n: 'P2220_%s' % n for n in ('L_STL_SRCE_PORT_CD', 'PORT_NAME', 'L_STL_VYG_NBR', 'L_STL_VYG_DT',
                                                       'L_STL_VYG_ARVL_DT', 'L_STL_VYG_UNLD_DT')}
ITEM_MAP['TRNF_LTRS.L_STL_SRCE_PORT_CD2'] = 'P2220_L_STL_SRCE_PORT_CD (Popup LOV button)'
ITEM_MAP['TRNF_LTRS.VYG_NBR_LOV'] = 'page 0 SEARCH (page 222001)'
ITEM_MAP.update({'TRNFR_MFSTS.%s' % n: 'TRNFR_MFSTS column %s' % n for n in (
    'VYG_MFST_NBR', 'VYG_MFST_DT', 'VSSL_MFST_NBR', 'VSSL_MFST_DT', 'VSSL_ARBC_NAME2', 'VYG_NBR', 'SHPG_AGNT_NBR2',
    'AGNT_ARBC_NAME')})
ITEM_MAP.update({'TRNFR_ITEMS.%s' % n: 'TRNFR_ITEMS column %s' % n for n in (
    'BL_SEQ', 'BL_NBR', 'L_VC_CNTNR_MRK', 'L_VBI_ITEM_GDS_DESC', 'L_VBI_ITEM_MARK', 'OWNER_NAME', 'SHPG_AGNT_NBR')})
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
                out.append(('ITEM', n, 'ITEM' if n.startswith('TRNF_LTRS') else 'IG_COLUMN', ITEM_MAP[n], P, None, 'MAPPED', ''))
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
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer LOV: Popup LOV LOV_SD_PORTS / grids are query only'))
    for al in fm.findall(NS + 'Alert'):
        out.append(('ALERT', al.get('Name'), None, None, None, None, 'DROPPED', 'OLB alert -> FORMS_APX messages'))
    for p in fm.findall(NS + 'ModuleParameter'):
        n = p.get('Name')
        if n in ('P_CURR_PORT_CD',):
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
        why = ('constraint texts of DML (TV_SDP_FK ...) - no DML in this form' if 'ON-ERROR' in name else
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
             '-- SPSS2220 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS2220/SPSS2220_apex_page_spec.md section 14)',
             '-- Form    : SPSS2220.fmb (الاستعلام عن رحلات النقل - function SPSS6200)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-01', '-- Version : 1.0 (step 03, package SPSS2220 version 002)',
             '-- Generated by work/SPSS2220/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS2220';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS2220';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS2220', 'SPSS', 'SPSS', 203530, 2220, 222001, 'SPSS2220',",
             "     'SPSS2220', 'SIMPLE', 'DESIGN', NULL, NULL,",
             "     'الاستعلام عن رحلات النقل (TRNF_LTRS + TRNFR_MFSTS + TRNFR_ITEMS) - pages 2220, 222001 (9007, 9009, 9010 reused); "
             "package SPSS2220 002 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS2220', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS2220_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS2220_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS2220', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
