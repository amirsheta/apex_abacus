# -*- coding: utf-8 -*-
"""
ig_popup_lov.py - the standard of a Popup LOV column in an Interactive Grid (user instructions 2026-12-03, SPSS2110).

A Forms LOV form that fills a key also returns the other values of the chosen row (:GLOBAL.X): in APEX they are the
Additional Outputs of the Popup LOV (p_attribute_10 = LOV_COLUMN:TARGET,...), no second lookup (user decision
2026-12-02). In an Interactive Grid this works only when

  1. the target is found: every grid column has a Static ID equal to its name (p_static_id) - the user: "you have
     always to set static id same name" (all grid columns, not only targets; not the APEX$ROW_* columns);
  2. the target can take the value: a Display Only or Query Only column cannot - the user: "change query items display
     item to allow set values inside". A Display Only target becomes a Text Field with the Custom Attributes
     readonly tabindex="-1" (settable, not typeable: the grid form of CLAUDE.md 4c.3b); every target is Query Only = No.
     A target the user edits (a column DA that defaults an editable column) keeps its type.

Rule 3h (scripts/query_only.py: Forms Database Item = No -> Query Only = Yes) skips these targets (output_targets()).
A target that is not Query Only is safe only when the grid saves through PL/SQL code (NATIVE_IG_DML p_attribute_01
PLSQL_CODE, every SPSS / IMPR grid): a grid that saves to its table would try to write the column (ORA-00904), and
check() refuses it.

  output_targets(text)  {(region id, column name)} set in the row: Additional Outputs of the grid Popup LOV columns and
                        the Items to Return of the server-code actions of a DA on a column of that grid
  fix(text)             export text with 1. and 2. applied (build_full_app.py, every page; generators may call it too)
  check(text)           list of problems (empty = OK)
"""
import re

PAGE = re.compile(r'(?=^prompt --application/pages/page_\d+)', re.M)
CALL = re.compile(r'(wwv_flow_api\.(create_page_plug|create_region_column|create_page_process|create_page_da_event|'
                  r'create_page_da_action)\()(.*?)(\n\);)', re.S)
READONLY = 'readonly tabindex="-1"'
# a server-code action of a column DA, before (FOS) or after (native) scripts/ig_column_action.py converted it, so the
# result does not depend on the order of the fixes in a generator (SPSS4130 agent report 2026-12-03)
SERVER_CODE = ('NATIVE_EXECUTE_PLSQL_CODE', 'PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE')


def _value(body, attr):
    m = re.search(r"\n,?%s=>('(?:[^']|'')*'|[^\n]*)" % attr, body)
    if not m:
        return None
    v = m.group(1)
    return v[1:-1].replace("''", "'") if v.startswith("'") else v


def _id(body, attr='p_id'):
    m = re.search(r"\n?,?%s=>wwv_flow_api\.id\((\d+)\)" % attr, body)
    return m.group(1) if m else None


def _columns(page):
    """[(region id, body)] of the region columns of one page: a column has p_region_id, else it follows its region"""
    out, last = [], None
    for m in CALL.finditer(page):
        if m.group(2) == 'create_page_plug':
            last = _id(m.group(3))
        elif m.group(2) == 'create_region_column':
            out.append((_id(m.group(3), 'p_region_id') or last, m.group(3)))
    return out


def _targets_of_page(page):
    """columns that receive a value in the row: Additional Output targets of the grid Popup LOVs, and the Items to
    Return (p_attribute_03) of the server-code actions of a DA on a column of the same grid (Forms POST-CHANGE /
    WHEN-VALIDATE-ITEM filling other items of the record, e.g. SPSS2110 MFST_FRAMES ACTL_RGSTRD_BLS)"""
    out = set()
    columns = set()
    for rid, body in _columns(page):
        columns.add((rid, _value(body, 'p_name')))
        if _value(body, 'p_item_type') == 'NATIVE_POPUP_LOV' and _value(body, 'p_attribute_10'):
            for pair in _value(body, 'p_attribute_10').split(','):
                if ':' in pair:
                    out.add((rid, pair.split(':', 1)[1].strip()))
    events = {}
    for m in CALL.finditer(page):
        b = m.group(3)
        if m.group(2) == 'create_page_da_event' and _value(b, 'p_triggering_element_type') == 'COLUMN':
            events[_id(b)] = _id(b, 'p_triggering_region_id')
        elif m.group(2) == 'create_page_da_action' and _id(b, 'p_event_id') in events and \
                _value(b, 'p_action') in SERVER_CODE and _value(b, 'p_attribute_03'):
            rid = events[_id(b, 'p_event_id')]
            for n in _value(b, 'p_attribute_03').split(','):
                if (rid, n.strip()) in columns:
                    out.add((rid, n.strip()))
    return out


def output_targets(text):
    out = set()
    for page in PAGE.split(text):
        out |= _targets_of_page(page)
    return out


def _settable(body):
    """a column set in the row must take the value: Display Only -> readonly Text Field (not typeable, as before);
    Query Only -> No. A column the user edits (Text Field, Popup LOV, Select List) keeps its type and stays typeable."""
    display = _value(body, 'p_item_type') == 'NATIVE_DISPLAY_ONLY'
    if display:
        body = body.replace("\n,p_item_type=>'NATIVE_DISPLAY_ONLY'", "\n,p_item_type=>'NATIVE_TEXT_FIELD'")
        body = re.sub(r"\n,p_attribute_0[1-5]=>'[^']*'", '', body)
        body = body.replace("\n,p_item_type=>'NATIVE_TEXT_FIELD'",
                            "\n,p_item_type=>'NATIVE_TEXT_FIELD'" + ''.join(
                                "\n,p_attribute_%s=>'%s'" % kv for kv in (('01', 'N'), ('02', 'N'), ('04', 'TEXT'),
                                                                          ('05', 'BOTH'))), 1)
    body = body.replace('\n,p_is_query_only=>true', '\n,p_is_query_only=>false')
    if display and 'p_item_attributes=>' not in body:
        body = body.replace("\n,p_item_type=>'NATIVE_TEXT_FIELD'",
                            "\n,p_item_type=>'NATIVE_TEXT_FIELD'\n,p_item_attributes=>'%s'" % READONLY, 1)
    return body


def _fix_page(page):
    targets = _targets_of_page(page)
    last = [None]

    def one(m):
        body = m.group(3)
        if m.group(2) == 'create_page_plug':
            last[0] = _id(body)
        elif m.group(2) == 'create_region_column':
            name = _value(body, 'p_name')
            if name and not name.startswith('APEX$') and 'p_static_id=>' not in body:
                body = re.sub(r"(\n,p_name=>'[^']*')", r"\1\n,p_static_id=>'%s'" % name, body, count=1)
            if ((_id(body, 'p_region_id') or last[0]), name) in targets:
                body = _settable(body)
        return m.group(1) + body + m.group(4)
    return CALL.sub(one, page)


def fix(text):
    return ''.join(_fix_page(p) for p in PAGE.split(text))


def check(text):
    problems = []
    for page in PAGE.split(text):
        head = re.match(r'prompt --application/pages/page_(\d+)', page)
        pg = head.group(1) if head else '?'
        cols = _columns(page)
        names = {(rid, _value(b, 'p_name')): b for rid, b in cols}
        table_dml = set()
        for m in CALL.finditer(page):
            if m.group(2) == 'create_page_process' and _value(m.group(3), 'p_process_type') == 'NATIVE_IG_DML':
                if _value(m.group(3), 'p_attribute_01') != 'PLSQL_CODE':
                    table_dml.add(_id(m.group(3), 'p_region_id'))
        for rid, b in cols:
            n = _value(b, 'p_name')
            if n and not n.startswith('APEX$') and _value(b, 'p_static_id') != n:
                problems.append('page %s column %s: Static ID is not the column name' % (pg, n))
        for rid, n in sorted(_targets_of_page(page)):
            b = names.get((rid, n))
            if b is None:
                problems.append('page %s: Additional Output target %s is not a column of the grid' % (pg, n))
                continue
            if _value(b, 'p_item_type') == 'NATIVE_DISPLAY_ONLY' or '\n,p_is_query_only=>true' in b:
                problems.append('page %s column %s: column set in the row (Additional Output / column DA) is Display '
                                'Only or Query Only: it cannot take the value' % (pg, n))
            if rid in table_dml:
                problems.append('page %s column %s: column set in the row, in a grid that saves to its table '
                                '(not Query Only -> ORA-00904); save through PL/SQL code' % (pg, n))
    return problems


if __name__ == '__main__':
    import sys
    for f in sys.argv[1:]:
        t = open(f, encoding='utf-8', errors='replace').read()
        p = check(fix(t))
        print(f, 'targets', len(output_targets(t)), 'problems after fix:', p or 'none')
