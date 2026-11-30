# -*- coding: utf-8 -*-
"""
ig_column_action.py - a DA action that submits or returns Interactive Grid columns is the native
"Execute Server-side Code", not the FOS plug-in (user report 2026-11-30: "item to return not found").

The FOS plug-in "Execute PL/SQL Code" (f345, version 21.2.0) only knows page items: it looks every Items to Return
name up in APEX_APPLICATION_PAGE_ITEMS and raises "Item <name> not found!", and its Items to Submit are sent as page
items only (a column arrives NULL). The native action NATIVE_EXECUTE_PLSQL_CODE submits and returns the columns of
the current row when the DA is on a column (Forms POST-CHANGE / WHEN-VALIDATE-ITEM of a multi-record block).

fix(text)   -> export in which every PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE action whose Items to Submit
               (p_attribute_02) or Items to Return (p_attribute_03) name a column of a grid of the same page is a
               native action: p_attribute_01 code, 02 Items to Submit, 03 Items to Return, 04 Suppress Change
               Event (Y when the FOS option suppressChangeEvent was set), 05 'PLSQL'. The error text comes from the
               application error handler (FORMS_APX.apex_error_handler) as for a page process.
check(text) -> list of problems (empty = OK): a FOS action that names a grid column.
"""
import re

_PAGE = re.compile(r'(?=^prompt --application/pages/page_\d+)', re.M)
_ACTION = re.compile(r"wwv_flow_api\.create_page_da_action\(\n(?:[^\n]*\n)*?\);\n")
_COLUMN = re.compile(r"wwv_flow_api\.create_region_column\(\n p_id=>[^\n]*\n,p_name=>'(\w+)'")
FOS = "\n,p_action=>'PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE'\n"


def _attribute(block, n):
    m = re.search(r"\n,p_attribute_%02d=>('(?:[^']|'')*'|[^\n]*)\n" % n, block)
    return m.group(1) if m else None


def _names(value):
    return [] if value is None else [x.strip() for x in value.strip("'").split(',') if x.strip()]


def _columns_used(block, columns):
    return [n for k in (2, 3) for n in _names(_attribute(block, k)) if n in columns]


def _native(block):
    if 'wwv_flow_string.join' in block:
        raise ValueError('ig_column_action: multi-line code in a grid-column action, write it in one line')
    lines = block.split('\n')
    head = [l for l in lines if not re.match(r",p_(attribute_\d\d|action|wait_for_result)=>", l) and l != ');' and l]
    options = _attribute(block, 15) or ''
    out = head + [",p_action=>'NATIVE_EXECUTE_PLSQL_CODE'"]
    for n in (1, 2, 3):
        v = _attribute(block, n)
        if v is not None:
            out.append(',p_attribute_%02d=>%s' % (n, v))
    out += [",p_attribute_04=>'%s'" % ('Y' if 'suppressChangeEvent' in options else 'N'),
            ",p_attribute_05=>'PLSQL'",
            ",p_wait_for_result=>'Y'",
            ');', '']
    return '\n'.join(out)


def _pages(text):
    parts = _PAGE.split(text)
    return parts[0], parts[1:]


def fix(text):
    head, pages = _pages(text)
    out = [head]
    for pg in pages:
        columns = set(_COLUMN.findall(pg))
        out.append(_ACTION.sub(lambda m: _native(m.group(0)) if FOS in m.group(0) and _columns_used(m.group(0), columns)
                               else m.group(0), pg) if columns else pg)
    return ''.join(out)


def check(text):
    problems = []
    for pg in _pages(text)[1]:
        columns = set(_COLUMN.findall(pg))
        for m in _ACTION.finditer(pg):
            used = _columns_used(m.group(0), columns) if FOS in m.group(0) else []
            if used:
                problems.append('FOS Execute PL/SQL Code with grid columns %s (Item not found: ig_column_action.fix)'
                                % ','.join(used))
    return problems
