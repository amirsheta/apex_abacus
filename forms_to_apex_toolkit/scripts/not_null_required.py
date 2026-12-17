#!/usr/bin/env python3
"""Compare APEX item / IG column Required with NOT NULL table columns.

Reads plsql/Shared/not_nullable_columns.md (export of ALL_TAB_COLUMNS
NULLABLE = 'N') and an APEX export (default apex/f203530_full.sql).
For every editable region whose source is a table (p_query_table or the
first FROM of the region SQL), each item / grid column bound to a column:

  MISSING  column NOT NULL, item editable, not Required   -> fix candidate
  HIDDEN   column NOT NULL, item hidden / readonly / query only, not
           Required (value must come from default, trigger, process)
  EXTRA    item Required, column nullable (Forms rule, only info)

Usage: not_null_required.py [export.sql] [--page N] [--all]
       (--all also prints HIDDEN and EXTRA lines)
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
NN_FILE = ROOT / 'plsql/Shared/not_nullable_columns.md'


def load_not_null():
    nn = defaultdict(set)
    for line in NN_FILE.read_text(encoding='utf-8').splitlines():
        p = line.strip('|').split('|')
        if len(p) >= 6 and p[5] == 'N' and p[0] != '|OWNER':
            nn[p[1].upper()].add(p[2].upper())
    return nn


CALL = re.compile(r'wwv_flow_api\.(create_page|create_page_plug|create_interactive_grid'
                  r'|create_page_item|create_region_column)\((.*?)\n\);', re.S)


def attr(body, name):
    m = re.search(r'\n?,?\s*' + name + r"=>(.*)", body)
    if not m:
        return None
    v = m.group(1).strip()
    idm = re.match(r'wwv_flow_api\.id\((\d+)\)', v)
    if idm:
        return idm.group(1)
    return v.strip("'")


def region_sql(body):
    # p_plug_source may be split over many lines: join string pieces
    m = re.search(r",p_plug_source=>(.*?)\n,p_", body, re.S)
    if not m:
        return ''
    return ' '.join(re.findall(r"'((?:[^']|'')*)'", m.group(1))).upper()


def first_from(sql):
    m = re.search(r'\bFROM\s+([A-Z0-9_$#."]+)', sql)
    if not m:
        return None
    return m.group(1).replace('"', '').split('.')[-1]


def main():
    args = sys.argv[1:]
    show_all = '--all' in args
    page_only = None
    if '--page' in args:
        page_only = args[args.index('--page') + 1]
    files = [a for a in args if a.endswith('.sql')] or [str(ROOT / 'apex/f203530_full.sql')]
    nn = load_not_null()
    counts = defaultdict(int)
    for f in files:
        text = Path(f).read_text(encoding='utf-8', errors='replace')
        page = None
        regions = {}          # id -> dict(table, editable, ops, page, name)
        last_plug = None
        items = []
        for kind, body in CALL.findall(text):
            if kind == 'create_page':
                page = attr(body, 'p_id')
            elif kind == 'create_page_plug':
                rid = attr(body, 'p_id')
                table = attr(body, 'p_query_table')
                if not table:
                    table = first_from(region_sql(body))
                ops = attr(body, 'p_edit_operations') or ''
                regions[rid] = dict(table=(table or '').upper(), page=page,
                                    name=attr(body, 'p_plug_name') or '',
                                    editable=attr(body, 'p_is_editable') == 'true',
                                    ops=ops)
                last_plug = rid
            elif kind == 'create_interactive_grid':
                rid = attr(body, 'p_region_id') or last_plug
                if rid in regions and attr(body, 'p_is_editable') == 'true':
                    regions[rid]['editable'] = True
                    regions[rid]['ops'] = attr(body, 'p_edit_operations') or 'i:u:d'
            elif kind == 'create_page_item':
                rid = attr(body, 'p_item_source_plug_id')
                if rid and attr(body, 'p_source_type') in ('REGION_SOURCE_COLUMN', 'DB_COLUMN'):
                    items.append((rid, attr(body, 'p_name'), attr(body, 'p_source'), body, 'item'))
            elif kind == 'create_region_column':
                if attr(body, 'p_source_type') == 'DB_COLUMN':
                    items.append((attr(body, 'p_region_id'), attr(body, 'p_name'),
                                  attr(body, 'p_source_expression'), body, 'col'))
        for rid, name, col, body, kind in items:
            reg = regions.get(rid)
            if not reg or not reg['table'] or not col:
                continue
            if page_only and reg['page'] != page_only:
                continue
            if not reg['editable'] or not ({'i', 'u'} & set(reg['ops'].split(':'))):
                continue
            col = col.upper()
            if col in ('ROWID', 'ROW_ID') or reg['table'] not in nn:
                continue
            required = attr(body, 'p_is_required') in ('true', 'Y')
            disp = (attr(body, 'p_display_as') or attr(body, 'p_item_type') or '')
            hidden = ('HIDDEN' in disp or 'DISPLAY_ONLY' in disp
                      or attr(body, 'p_is_query_only') == 'true'
                      or 'readonly' in body.lower() or 'apex_disabled' in body)
            notnull = col in nn[reg['table']]
            where = f"page {reg['page']} | {reg['name']} ({reg['table']}) | {name} -> {col}"
            if notnull and not required:
                tag = 'HIDDEN' if hidden else 'MISSING'
            elif required and not notnull:
                tag = 'EXTRA'
            else:
                continue
            counts[tag] += 1
            if tag == 'MISSING' or show_all:
                print(f'{tag:8}{where}')
    print('summary:', dict(counts))
    return 1 if counts['MISSING'] else 0


if __name__ == '__main__':
    sys.exit(main())
