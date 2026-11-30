# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS2150 traceability (step 03): every Forms object of forms/SPSS/SPSS2150_fmb.xml -> APEX component.
Writes registry/SPSS2150_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS2150/step03/trace.md
(section 14 of analysis/SPSS2150/SPSS2150_apex_page_spec.md).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2150/step03/build_trace.py
"""
import os, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS2150_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR')
P = 2150

# (type, name) -> (apex type, apex name, page, member, status, notes)
SAVE = ('PROCESS', 'Process form', P, None, 'MAPPED')
MAP = {
    ('BLOCK', 'CNTNR_CLOSING'): ('REGION', 'CNTNR_CLOSING (Form region, update only)', P, None, 'MAPPED',
                                 'single record, key ROWID = P0_PAGE_PK; Insert / Delete Allowed = false'),
    ('BLOCK', 'CNTNR_CLOSING_DOC'): ('REGION', 'CNTNR_CLOSING_DOC (read-only IG)', P, None, 'MAPPED',
                                     '5 rows; Designer JOIN CONDITION PORT_CD / CNTNR_CLOSING_ISN'),
    ('BLOCK', 'TITLE'): ('REGION', 'CNTNR_CLOSING_HERO', P, None, 'MAPPED', 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS is NULL)'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'Initialize form / HEADER TITLE', P, None, 'MAPPED',
                                                 'NIB / CG$WHEN_NEW_FORM_INSTANCE: lists (LOV_CLOSING_REQ_STAT), query on entry -> search page (D1)'),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): ('PROCESS', 'EXECUTE-QUERY', P, 'SPSS2150.PRE_QUERY', 'MAPPED', 'typed key -> query'),
    ('TRIGGER', 'FORM.KEY-ENTQRY'): ('PAGE', '215001 SPSS2150_SEARCH', 215001, None, 'MAPPED', 'ENTER_QUERY -> page 0 SEARCH'),
    ('TRIGGER', 'FORM.KEY-F5'): SAVE + ('page 0 SAVE (COMMIT)',),
    ('TRIGGER', 'FORM.KEY-CLRFRM'): ('BUTTON', 'CLEAR (page 0)', 0, None, 'MAPPED', 'clear_form -> f345 CLEAR'),
    ('TRIGGER', 'FORM.KEY-DELREC'): ('PROCESS', 'PRE-DELETE', P, 'SPSS2150.PRE_DELETE', 'MAPPED', 'Delete Allowed = false'),
    ('TRIGGER', 'FORM.KEY-F9'): ('REGION', 'FUNCS (page 0 drawer)', 0, None, 'MAPPED', 'side menu (ADJ_FUNS is NULL)'),
    ('TRIGGER', 'CNTNR_CLOSING.POST-QUERY'): ('PROCESS', 'POST-QUERY', P, 'SPSS2150.POST_QUERY', 'MAPPED',
                                             'PORT_NAME, REP_NAME, last open manifest of the container'),
    ('TRIGGER', 'CNTNR_CLOSING.PRE-INSERT'): ('PROCESS', 'PRE-INSERT', P, 'SPSS2150.PRE_INSERT', 'MAPPED',
                                             'Insert Allowed = false: the UPD_VSSL_CNTNRS call is unreachable; CREATE refused'),
    ('TRIGGER', 'CNTNR_CLOSING.PRE-RECORD'): ('ITEM_READ_ONLY', 'P2150_CLOSING_REQ_STAT / REQ_REASON / REQ_REJECT_REASON', P,
                                             'SPSS2150.*_IS_READ_ONLY + DA CLOSING_REQ_STAT WHEN-LIST-CHANGED (page load)',
                                             'MAPPED', 'DO_RECORD_UN_UPDATABLE + DIS_ENA_REJECT_REASON'),
    ('TRIGGER', 'CNTNR_CLOSING.PRE-UPDATE'): ('PROCESS', 'PRE-UPDATE / SEND_TO_TABADUL', P,
                                             'SPSS2150.PRE_UPDATE, SPSS2150.SEND_TO_TABADUL', 'MAPPED',
                                             'Tabadul after Process form (deviation D2), no FORMS_DDL commit (D3)'),
    ('TRIGGER', 'CNTNR_CLOSING.ON-ERROR'): (None, None, None, 'FORMS_APX.apex_error_handler', 'DROPPED',
                                           'FK texts = server message; ORA-01031 texts -> APEX error'),
    ('TRIGGER', 'CNTNR_CLOSING_DOC.ON-ERROR'): (None, None, None, 'FORMS_APX.apex_error_handler', 'DROPPED', 'query only block'),
    ('TRIGGER', 'CNTNR_CLOSING.PORT_CD.WHEN-VALIDATE-ITEM'): ('DA', 'PORT_CD WHEN-VALIDATE-ITEM', P,
                                                             'SPSS2150.PORT_CD_WHEN_VALIDATE_ITEM', 'MAPPED', 'PORT_NAME of a typed key'),
    ('TRIGGER', 'CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-NEXT-ITEM'): ('DA', 'CNTNR_CLOSING_ISN WHEN-VALIDATE-ITEM', P,
                                                                  'SPSS2150.CLOSING_ISN_VALIDATE_ITEM', 'MAPPED',
                                                                  'typed number -> EXECUTE_QUERY / search page'),
    ('TRIGGER', 'CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-LISTVAL'): ('PAGE', '215001 SPSS2150_SEARCH', 215001, None, 'MAPPED',
                                                                'CALL_ISN_LOV -> page 0 SEARCH'),
    ('TRIGGER', 'CNTNR_CLOSING.ISN_LOV_BTN.WHEN-BUTTON-PRESSED'): ('PAGE', '215001 SPSS2150_SEARCH', 215001, None, 'MAPPED',
                                                                   'page 0 SEARCH'),
    ('TRIGGER', 'CNTNR_CLOSING.CNTNR_CLOSING_DT.WHEN-VALIDATE-ITEM'): ('DA', 'CNTNR_CLOSING_DT WHEN-VALIDATE-ITEM / validation '
                                                                      'CNTNR_CLOSING_DT VALIDATION', P,
                                                                      'SPSS2150.CNTNR_CLOSING_DT_VALIDATION', 'MAPPED', 'Hijri check'),
    ('TRIGGER', 'CNTNR_CLOSING.CLOSING_REQ_STAT.WHEN-LIST-CHANGED'): ('DA', 'CLOSING_REQ_STAT WHEN-LIST-CHANGED', P, None,
                                                                     'MAPPED', 'DIS_ENA_REJECT_REASON: lock / unlock REQ_REJECT_REASON'),
    ('TRIGGER', 'CNTNR_CLOSING_DOC.SHOW_DOC_BTN.WHEN-BUTTON-PRESSED'): ('IG_COLUMN', 'CNTNR_CLOSING_DOC column SHOW_DOC_BTN (link)',
                                                                       P, 'SPSS2150.DOCUMENT_URL', 'MAPPED',
                                                                       'OPEN_FROM_DOS -> file: URL (open question O1)'),
    ('TRIGGER', 'CNTNR_CLOSING.REP_NBR.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                             'only for a record not queried (no insert): unreachable; REP_NAME by POST-QUERY'),
    ('TRIGGER', 'CNTNR_CLOSING.MFST_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED', 'display-only non-database item'),
    ('PROGRAM_UNIT', 'UPD_VSSL_CNTNRS'): ('PROCESS', 'PRE-UPDATE', P, 'SPSS2150.PRE_UPDATE (upd_vssl_cntnrs)', 'MAPPED',
                                         'reject reason rule, container close, movements DM-364B'),
    ('PROGRAM_UNIT', 'SEND_TO_TABADUL'): ('PROCESS', 'SEND_TO_TABADUL', P, 'SPSS2150.SEND_TO_TABADUL', 'MAPPED',
                                         'SEA_SHPMT.CNTNR_CLOSE_RESPONSE + FORMS_APX.MESSAGE'),
    ('PROGRAM_UNIT', 'DO_RECORD_UN_UPDATABLE'): ('ITEM_READ_ONLY', 'P2150_CLOSING_REQ_STAT / REQ_REASON / REQ_REJECT_REASON', P,
                                                'SPSS2150.CLOSING_REQ_STAT_IS_READ_ONLY / REQ_REASON_IS_READ_ONLY / '
                                                'REQ_REJECT_REASON_IS_READ_ONLY', 'MAPPED', 'stored status <> 1 -> read only'),
    ('PROGRAM_UNIT', 'DIS_ENA_REJECT_REASON'): ('DA', 'CLOSING_REQ_STAT WHEN-LIST-CHANGED + validation REQ_REJECT_REASON VALIDATION',
                                               P, 'SPSS2150.REQ_REJECT_REASON_VALIDATION', 'MAPPED', 'status 3: open + required'),
    ('PROGRAM_UNIT', 'OPEN_FROM_DOS'): ('FUNCTION', 'SPSS2150.DOCUMENT_URL', P, 'SPSS2150.DOCUMENT_URL', 'MAPPED',
                                       'HOST start -> file: URL link (O1)'),
    ('PROGRAM_UNIT', 'CALL_ISN_LOV'): ('PAGE', '215001 SPSS2150_SEARCH', 215001, None, 'MAPPED', 'LOV of the requests'),
    ('PROGRAM_UNIT', 'CALL_PORTS_LOV'): (None, None, None, None, 'DROPPED', 'PORT_CD not updatable; port typed as query key'),
    ('PROGRAM_UNIT', 'CALL_REP_LOV'): (None, None, None, None, 'DROPPED', 'REP_NBR not insertable / updatable'),
    ('PROGRAM_UNIT', 'CALL_GENERAL_LOV'): (None, None, None, None, 'DROPPED', 'general LOV form -> search page 215001'),
    ('PROGRAM_UNIT', 'CALL_STATS_VHCL_LOV'): (None, None, None, None, 'DROPPED', 'never called'),
    ('PROGRAM_UNIT', 'CALL_DCLTN_VHCL_LOV'): (None, None, None, None, 'DROPPED', 'never called'),
    ('PROGRAM_UNIT', 'CG$WHEN_NEW_FORM_INSTANCE'): ('LOV', 'LOV_CLOSING_REQ_STAT', None, 'LOV_APX.REFERENCE_CODES', 'MAPPED',
                                                   'CGDV$POPULATE_DYNAMIC_LISTS'),
    ('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS'): ('LOV', 'LOV_CLOSING_REQ_STAT', None, 'LOV_APX.REFERENCE_CODES', 'MAPPED',
                                                     'CG_REF_CODES CLOSING_REQ_STAT'),
    ('PROGRAM_UNIT', 'SET_VERSION'): (None, None, None, None, 'DROPPED', ':GLOBAL.current_ver (Forms version check)'),
    ('PROGRAM_UNIT', 'EXEC_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL - no function'),
    ('PROGRAM_UNIT', 'ADJ_FUNS'): (None, None, None, None, 'DROPPED', 'body NULL'),
}
DROP_PU = ('PRINT_REPORT', 'TERMINATE_FUN', 'CHECK_TIMEOUT', 'MOUSE_CLICK', 'TOGGEL_WND', 'EXECUTE_FUNCTION',
           'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV', 'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG',
           'WHEN_TIMER_EXPIRED_MSG', 'CGTE$CHECK_CONSTRAINT_VIO', 'CGBS$TOGGLE', 'CGBS$SET_QUERY_MODE', 'CGBS$MESSAGE_QUERY_MODE')
ITEM_MAP = {'CNTNR_CLOSING.%s' % n: 'P2150_%s' % n for n in (
    'PORT_CD', 'PORT_NAME', 'CNTNR_CLOSING_ISN', 'CNTNR_CLOSING_DT', 'CNTNR_MRK', 'CLOSING_REQ_STAT', 'REP_NBR', 'REP_NAME',
    'MFST_NBR', 'MFST_DT', 'MFST_TYPE', 'REQ_REASON', 'REQ_REJECT_REASON')}
ITEM_MAP.update({'CNTNR_CLOSING_DOC.%s' % n: 'CNTNR_CLOSING_DOC column %s' % n for n in ('DOC_SEQ', 'SHOW_DOC_BTN')})
ITEM_MAP['CNTNR_CLOSING_DOC.DOC_PATH'] = 'CNTNR_CLOSING_DOC column DOC_URL (SPSS2150.DOCUMENT_URL of DOC_PATH)'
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
                out.append(('ITEM', n, 'IG_COLUMN' if n.startswith('CNTNR_CLOSING_DOC') else 'ITEM', ITEM_MAP[n], P, None, 'MAPPED', ''))
            else:
                out.append(('ITEM', n, None, None, None, None, 'DROPPED',
                            'LOV button -> page 0 SEARCH / no LOV (item not updatable), hidden join key, or UPD_REASON_FLAG (not needed)'))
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
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer LOV CGFK$ not used (KEY-LISTVAL calls CALL_PORTS_LOV)'))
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
             '-- SPSS2150 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS2150/SPSS2150_apex_page_spec.md section 14)',
             '-- Form    : SPSS2150.fmb (طلبات إغلاق الحاويات)',
             '-- Author  : Claude Code', '-- Date    : 2026-11-30', '-- Version : 1.0 (step 03, package SPSS2150 version 001)',
             '-- Generated by work/SPSS2150/step03/build_trace.py - %d objects: %s.' % (
                 len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))),
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS2150';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS2150';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS2150', 'SPSS', 'SPSS', 203530, 2150, 215001, 'SPSS2150',",
             "     'SPSS2150', 'MEDIUM', 'DESIGN', NULL, NULL,",
             "     'طلبات إغلاق الحاويات (CNTNR_CLOSING + CNTNR_CLOSING_DOC) - pages 2150 / 215001; package SPSS2150 001 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS2150', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS2150_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue   # frame rows only in the registry
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS2150_registry.sql).'
              % (len(r), ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))))
    open(os.path.join(ROOT, 'work', 'SPSS2150', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
