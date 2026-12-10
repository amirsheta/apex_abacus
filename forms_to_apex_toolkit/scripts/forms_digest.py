"""forms_digest.py - compact text digest of a frmf2xml form for the conversion session (2026-12-05).

Usage: python3 scripts/forms_digest.py forms/SPSS/SPSS4300_fmb.xml [work/SPSS4300/digest.txt]

Read the digest instead of the XML: blocks, items, LOVs / record groups, alerts, parameters, canvases, and the code of
every business trigger / program unit, with
  - comments, blank lines and the padding of Designer comments removed;
  - item properties not set on the item are inherited from its CIC_OLB parent (forms/COMMON/olb);
  - the template blocks / units of the CIC_OLB toolbar (TITLE, LSIDE, EDI_MSG, TOOLBAR, CHECK_TIMEOUT, EDI_* ...) left out;
  - the standard Designer KEY-LISTVAL guard (V_DISP_LOV) cut;
  - identical code bodies written once ("= SAME AS <first>").
Only the source XML is authoritative: open it (grep) when the digest marks something as cut or truncated.
"""
import sys, re, html, hashlib, os
import xml.etree.ElementTree as ET

NS = '{http://xmlns.oracle.com/Forms}'
TEMPLATE_BLOCKS = {'TITLE', 'LSIDE', 'EDI_MSG', 'TOOLBAR'}
TEMPLATE_UNITS = {'CHECK_TIMEOUT', 'MOUSE_CLICK', 'TOGGEL_WND', 'CHECK_EDI_MSG_LOV', 'CHECK_EDI_MSG_TIMER',
                  'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV', 'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG', 'WHEN_TIMER_EXPIRED_MSG',
                  'DEV_VERSIONS', 'CGBS$TOGGLE', 'CGBS$SET_QUERY_MODE', 'CGBS$MESSAGE_QUERY_MODE', 'SHOW_BUTTONS',
                  'CG$SPSS_GLOBALS',
                  # TMPLT side-menu units, byte-identical in every SPSS form (checked 4200 / 4300 / 5100): the APEX
                  # pattern is CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS of the last generator
                  'EXECUTE_FUNCTION', 'PRINT_REPORT', 'TERMINATE_FUN'}
SKIP_TRIGGERS = {'KEY-HELP'}
TOKEN = re.compile(r"'(?:[^']|'')*'|--[^\n]*|/\*.*?(?:\*/|\Z)", re.S)
LOV_GUARD = re.compile(r'DECLARE\s+V_DISP_LOV\s+BOOLEAN.*?IF\s+NOT\s+V_DISP_LOV\s+THEN\s+RAISE\s+FORM_TRIGGER_FAILURE;\s*END\s+IF;\s*END;',
                       re.S | re.I)


def U(s):
    return html.unescape(html.unescape(s or '')).replace('\r', '')


NULL_SAFE = re.compile(r'\(\s*([\w.:$#]+)\s*=\s*([\w.:$#]+)\s+OR\s*\(\s*\1\s+IS\s+NULL\s+AND\s+\2\s+IS\s+NULL\s*\)\s*\)', re.I)
EXISTS_FETCH = re.compile(r'OPEN\s+(\w+);\s*FETCH\s+\1\s+INTO\s+CG\$DUMMY;\s*IF\s+\1%NOTFOUND\s+THEN\s*CLOSE\s+\1;\s*'
                          r'RAISE\s+NO_DATA_FOUND;\s*END\s+IF;\s*CLOSE\s+\1;', re.I)
FOUND_FETCH = re.compile(r'OPEN\s+(\w+);\s*FETCH\s+\1\s+INTO\s+CG\$DUMMY;\s*IF\s+\1%FOUND\s+THEN\s*CLOSE\s+\1;\s*'
                         r'RAISE\s+(\w+);\s*END\s+IF;\s*CLOSE\s+\1;', re.I)


DEFAULT_WHERE = re.compile(r'BEGIN\s*DECLARE\s*block_id\s+Block\s*:=\s*find_block.*?'
                           r'set_block_property\(block_id,\s*DEFAULT_WHERE,\s*def_where\);.*?END;\s*END;', re.S | re.I)
CONSTRAINT = re.compile(r"constraint_name\s*=\s*'(\w+)'\)\s*THEN\s*Des\$Form_errors\.PUSH\((.*?),\s*'E'", re.S | re.I)


def default_where(m):
    items = re.findall(r"NAME_IN\('([\w.$]+)'\)", m.group(0))
    return '[Designer CGFK$DEFAULT_WHERE: query-by-lookup items %s]' % ', '.join(items)


def constraint_messages(code):
    """CGTE$CHECK_CONSTRAINT_VIO -> one line per constraint (ORA-00001 / 02290 / 02291 / 02292 branches)"""
    out, err = [], None
    for m in re.finditer(r"P_SERVER_ERR\s*=\s*(\d+)|" + CONSTRAINT.pattern, code, re.S | re.I):
        if m.group(1):
            err = m.group(1)
        else:
            out.append('  ORA-%05d %s: %s' % (int(err or 0), m.group(2), re.sub(r'\s+', ' ', m.group(3))))
    return 'CGTE$CHECK_CONSTRAINT_VIO constraint messages:\n' + '\n'.join(out)


def clean(code):
    code = TOKEN.sub(lambda m: m.group(0) if m.group(0).startswith("'") else '', U(code))
    code = LOV_GUARD.sub('-- [Designer KEY-LISTVAL guard cut]', code)
    code = DEFAULT_WHERE.sub(default_where, code)
    code = NULL_SAFE.sub(r'\1 <=> \2', code)     # Designer null-safe equality, written as <=>
    code = EXISTS_FETCH.sub(r'[fetch \1: NO_DATA_FOUND when no row]', code)
    code = FOUND_FETCH.sub(r'[fetch \1: RAISE \2 when a row exists]', code)
    out = []
    for l in code.split('\n'):
        l = re.sub(r'[ \t]+', ' ', l).strip()
        if not l:
            continue
        # continuation lines (leading , AND OR ) or a previous line ending in , ( ) join the previous line
        if out and (re.match(r'(,|\)|AND\b|OR\b|\|\|)', l, re.I) or re.search(r'[,(]$', out[-1])):
            out[-1] += ' ' + l
        else:
            out.append(l)
    return '\n'.join(out)


def flags(e, names):
    return ''.join(c for n, c in names if e.get(n) == 'true') or '-'


OLB_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'forms', 'COMMON', 'olb')
_OLB = {}


def olb_items(filename):
    """items of a subclass library (cic_olb.olb -> forms/COMMON/olb/CIC_OLB_OLB.xml), by name"""
    key = (filename or '').lower()
    if key not in _OLB:
        path = os.path.join(OLB_DIR, os.path.splitext(os.path.basename(key))[0].upper() + '_OLB.xml')
        _OLB[key] = {}
        if os.path.exists(path):
            for e in ET.parse(path).getroot().iter(NS + 'Item'):
                _OLB[key].setdefault(e.get('Name'), e)
    return _OLB[key]


def prop(it, name, depth=0):
    """property of an item, inherited from its subclass parent (CIC_OLB CGSO$...) when not set on the item"""
    v = it.get(name)
    if v is not None or depth > 5 or not it.get('ParentName'):
        return v
    parent = olb_items(it.get('ParentFilename')).get(it.get('ParentName'))
    return prop(parent, name, depth + 1) if parent is not None else None


def main(xml_path, out_path=None):
    fm = ET.parse(xml_path).getroot().find(NS + 'FormModule')
    out = []
    w = out.append
    seen = {}

    def code_block(title, text):
        if title.split('.')[-1] in SKIP_TRIGGERS:
            return
        body = clean(text)
        if title == 'PU CGTE$CHECK_CONSTRAINT_VIO':
            body = constraint_messages(body)
        if not body:
            return
        h = hashlib.md5(re.sub(r'\s+', ' ', body).encode()).hexdigest()
        if h in seen:
            w('## %s = SAME AS %s' % (title, seen[h]))
            return
        seen[h] = title
        w('## ' + title)
        w(body)

    w('# DIGEST %s (scripts/forms_digest.py; source = the XML)' % fm.get('Name'))
    params = [p.get('Name') + ('=' + U(p.get('ParameterInitializeValue')) if p.get('ParameterInitializeValue') else '')
              for p in fm.findall(NS + 'ModuleParameter')]
    w('PARAMETERS: ' + ', '.join(params))
    w('CANVASES: ' + ', '.join('%s%s' % (c.get('Name'), '(tab:' + ','.join(t.get('Name') for t in c.findall(NS + 'TabPage')) + ')'
                                if c.findall(NS + 'TabPage') else '') for c in fm.findall(NS + 'Canvas')))
    w('\n# BLOCKS  (flags I/U/D/Q = insert / update / delete / query allowed; items: type db req flags canvas lov)')
    for b in fm.findall(NS + 'Block'):
        if b.get('Name') in TEMPLATE_BLOCKS:
            continue
        w('BLOCK %s src=%s rows=%s %s where=%s order=%s' % (
            b.get('Name'), b.get('QueryDataSourceName') or b.get('DMLDataName') or '(control)',
            b.get('RecordsDisplayCount') or '1',
            ''.join(c for n, c in (('InsertAllowed', 'I'), ('UpdateAllowed', 'U'), ('DeleteAllowed', 'D'), ('QueryAllowed', 'Q'))
                    if b.get(n) != 'false'),
            U(b.get('WhereClause')).replace('\n', ' ') or '-', U(b.get('OrderByClause')).replace('\n', ' ') or '-'))
        for it in b.findall(NS + 'Item'):
            typ = prop(it, 'ItemType') or 'Text Item'
            if typ in ('Button', 'Push Button') and not it.findall(NS + 'Trigger'):
                continue
            w('  %s | %s%s | db=%s req=%s %s | %s/%s | lov=%s | %s%s' % (
                it.get('Name'), typ, '(' + (prop(it, 'DataType') or '') + (prop(it, 'MaximumLength') or '') + ')' if typ == 'Text Item' else '',
                'N' if prop(it, 'DatabaseItem') == 'false' else 'Y', 'Y' if prop(it, 'Required') == 'true' else 'N',
                ''.join(c for n, c in (('InsertAllowed', 'i'), ('UpdateAllowed', 'u'), ('QueryAllowed', 'q')) if prop(it, n) != 'false')
                + ('' if prop(it, 'Enabled') != 'false' else '!e'),
                it.get('CanvasName') or '-', it.get('TabPageName') or '-', it.get('LovName') or '-',
                U(it.get('Prompt') or it.get('Label') or ''), ' init=' + U(it.get('InitializeValue')) if it.get('InitializeValue') else ''))
            for el in it.findall(NS + 'ListItemElement'):
                w('      list %s = %s' % (U(el.get('Value')), U(el.get('Name'))))
    w('\n# LOVS / RECORD GROUPS')
    for l in fm.findall(NS + 'LOV'):
        w('LOV %s rg=%s cols=%s' % (l.get('Name'), l.get('RecordGroupName'), ','.join(
            '%s->%s' % (m.get('Name'), m.get('ReturnItem') or '') for m in l.findall(NS + 'LOVColumnMapping'))))
    for r in fm.findall(NS + 'RecordGroup'):
        w('RG %s: %s' % (r.get('Name'), re.sub(r'\s+', ' ', U(r.get('RecordGroupQuery')))))
    w('\n# ALERTS')
    for a in fm.findall(NS + 'Alert'):
        if not a.get('Name', '').startswith('CG$'):
            w('ALERT %s [%s/%s]: %s' % (a.get('Name'), a.get('Button1Label') or '', a.get('Button2Label') or '', U(a.get('AlertMessage'))))
    w('\n# CODE  (FORM triggers, block / item triggers, program units)')
    for t in fm.findall(NS + 'Trigger'):
        code_block('FORM.' + t.get('Name'), t.get('TriggerText'))
    for b in fm.findall(NS + 'Block'):
        if b.get('Name') in TEMPLATE_BLOCKS:
            continue
        for t in b.findall(NS + 'Trigger'):
            code_block('%s.%s' % (b.get('Name'), t.get('Name')), t.get('TriggerText'))
        for it in b.findall(NS + 'Item'):
            for t in it.findall(NS + 'Trigger'):
                code_block('%s.%s.%s' % (b.get('Name'), it.get('Name'), t.get('Name')), t.get('TriggerText'))
    for p in fm.findall(NS + 'ProgramUnit'):
        if p.get('Name') in TEMPLATE_UNITS:
            w('## PU %s = template unit, cut' % p.get('Name'))
            continue
        code_block('PU ' + p.get('Name'), p.get('ProgramUnitText'))
    text = '\n'.join(out) + '\n'
    if out_path:
        os.makedirs(os.path.dirname(out_path) or '.', exist_ok=True)
        open(out_path, 'w', encoding='utf-8').write(text)
        print('written %s: %d bytes, %d lines (XML %d bytes)' % (out_path, len(text.encode()), text.count('\n'),
                                                                  os.path.getsize(xml_path)))
    else:
        sys.stdout.write(text)


if __name__ == '__main__':
    main(*sys.argv[1:3])
