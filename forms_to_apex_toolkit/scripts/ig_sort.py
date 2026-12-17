# -*- coding: utf-8 -*-
"""
ig_sort.py - an Interactive Grid source query has no ORDER BY: the order is the column sorting of the default report
(user request 2026-11-30: APEX "ORDER BY clause is not supported, use column sorting instead").

The Forms block ORDER BY (and any ORDER BY a generator wrote at the end of an IG query) becomes, on the PRIMARY report
view of that grid, create_ig_report_column p_sort_order=>n / p_sort_direction=>'ASC'|'DESC' / p_sort_nulls=>'LAST'
(the attributes f345 itself exports, apex/Reference/f345.sql).

Each ORDER BY term must be a column of the grid: <alias>.<column> or <column>, optionally ASC / DESC. A computed key
(TO_DATE(...), a date shown as text) needs its own grid column (display only, hidden in the report, sortable) in the
generator: fix() stops with an error rather than drop an order it cannot express.

Search pages (<FORM>_SEARCH, <main page>01) are not sorted at all (user request 2026-11-30: the sort made opening the
dialog slow): their ORDER BY is dropped and no column sorting is added. Rows come in database order.

fix(text)   -> export with the trailing ORDER BY of every NATIVE_IG query moved to the report column sorting, or
               dropped on a search page (idempotent: a query without ORDER BY is left as it is).
check(text) -> list of problems (empty = OK): an IG query that still has an ORDER BY; a search page with column
               sorting.
"""
import re

_PAGE = re.compile(r"(prompt --application/pages/page_(\d+)\nbegin\n)(.*?)(\nend;\n/\n)", re.S)
_PLUG = re.compile(r"wwv_flow_api\.create_page_plug\(\n.*?\n\);\n", re.S)
# the last line of the query: ' ORDER BY ...'))  (a wwv_flow_string.join element, quotes doubled)
_ORDER = re.compile(r",\n'\s*ORDER\s+BY\s+((?:[^']|'')*)'\)\)\n(?=,p_plug_source_type=>'NATIVE_IG')", re.I)
_TERM = re.compile(r"^(?:[A-Za-z_][A-Za-z0-9_$#]*\.)?([A-Za-z_][A-Za-z0-9_$#]*)(?:\s+(ASC|DESC))?(?:\s+NULLS\s+(FIRST|LAST))?$",
                   re.I)


def _terms(order_by, where):
    terms = []
    for t in [s.strip() for s in order_by.replace("''", "'").split(',')]:
        m = _TERM.match(t)
        if not m:
            raise SystemExit('ig_sort: %s: ORDER BY term %r is not a grid column; add a sort column in the generator' % (where, t))
        terms.append((m.group(1).upper(), (m.group(2) or 'ASC').upper(), (m.group(3) or 'LAST').upper()))
    return terms


# heading of a hidden sort key made Display Only: shown in Actions > Columns, never the column name (2026-12-17)
HEADING = u'\u0645\u0633\u0644\u0633\u0644'   # مسلسل


def _sortable(body, column_id, name):
    """A Hidden-type column cannot be sorted in an IG: the sort key becomes Display Only, sortable (Sort / Group By
    enabled), and stays hidden in the report (p_is_visible=>false). Key, value and DML are unchanged."""
    m = re.search(r"wwv_flow_api\.create_region_column\(\n p_id=>%s\n.*?\n\);\n" % re.escape(column_id), body, re.S)
    rc = m.group(0)
    if "p_item_type=>'NATIVE_HIDDEN'" not in rc:
        if ',p_enable_sort_group=>false' in rc:
            raise SystemExit('ig_sort: column %s is the sort key but sorting is disabled' % name)
        return body
    new = rc.replace(",p_item_type=>'NATIVE_HIDDEN'\n",
                     ",p_item_type=>'NATIVE_DISPLAY_ONLY'\n,p_heading=>'%s'\n,p_heading_alignment=>'CENTER'\n" % HEADING)
    new = re.sub(r"(,p_display_sequence=>\d+\n),p_attribute_01=>'[YN]'\n",
                 r"\1,p_value_alignment=>'CENTER'\n,p_attribute_02=>'VALUE'\n,p_attribute_05=>'PLAIN'\n", new)
    new = new.replace(',p_enable_sort_group=>false\n', ',p_enable_sort_group=>true\n,p_enable_control_break=>false\n'
                                                       ',p_enable_hide=>true\n')
    if "p_attribute_02=>'VALUE'" not in new or ',p_enable_sort_group=>true' not in new:
        raise SystemExit('ig_sort: hidden column %s: unexpected attributes' % name)
    return body.replace(rc, new, 1)


def _is_search(body):
    m = re.search(r"wwv_flow_api\.create_page\(.*?\n,p_name=>'([^']+)'", body, re.S)
    return bool(m) and m.group(1).upper().endswith('_SEARCH')


def _sort_region(page, body, plug, search=False):
    """body = page text from this IG plug to the next plug; returns it with the sorting moved (search page: dropped)."""
    m = _ORDER.search(plug)
    if not m:
        return None
    if search:   # search page: no ORDER BY and no column sorting, opening the dialog must stay fast (2026-11-30)
        return body.replace(plug, plug[:m.start()] + "))\n" + plug[m.end():], 1)
    where = 'page %s region %s' % (page, (re.search(r",p_region_name=>'([^']*)'", plug) or re.search(r"p_id=>([^\n]*)", plug)).group(1))
    terms = _terms(m.group(1), where)
    new_plug = plug[:m.start()] + "))\n" + plug[m.end():]
    # region column ids by name
    cols = dict((n.upper(), i) for i, n in re.findall(
        r"wwv_flow_api\.create_region_column\(\n p_id=>(wwv_flow_api\.id\(\d+\))\n,p_name=>'([^']+)'", body))
    # the PRIMARY report's view
    rep = re.search(r"wwv_flow_api\.create_ig_report\(\n p_id=>(wwv_flow_api\.id\(\d+\))\n(?:,[^\n]*\n)*?,p_type=>'PRIMARY'", body)
    if not rep:
        raise SystemExit('ig_sort: %s: no PRIMARY ig report' % where)
    view = re.search(r"wwv_flow_api\.create_ig_report_view\(\n p_id=>(wwv_flow_api\.id\(\d+\))\n,p_report_id=>%s\n"
                     % re.escape(rep.group(1)), body)
    if not view:
        raise SystemExit('ig_sort: %s: no view of the PRIMARY ig report' % where)
    for n, (col, direction, nulls) in enumerate(terms, 1):
        if col not in cols:
            raise SystemExit('ig_sort: %s: ORDER BY column %s is not a grid column; add it in the generator' % (where, col))
        body = _sortable(body, cols[col], col)
        rc = re.compile(r"(wwv_flow_api\.create_ig_report_column\(\n p_id=>[^\n]*\n,p_view_id=>%s\n(?:,[^\n]*\n)*?"
                        r",p_column_id=>%s\n(?:,[^\n]*\n)*?)(\);\n)" % (re.escape(view.group(1)), re.escape(cols[col])))
        r = rc.search(body)
        if not r:
            raise SystemExit('ig_sort: %s: no report column for %s' % (where, col))
        if ',p_sort_order=>' in r.group(1):
            raise SystemExit('ig_sort: %s: report column %s already sorted' % (where, col))
        body = body[:r.start()] + r.group(1) + (",p_sort_order=>%d\n,p_sort_direction=>'%s'\n,p_sort_nulls=>'%s'\n"
                                               % (n, direction, nulls)) + r.group(2) + body[r.end():]
    return body.replace(plug, new_plug, 1)


def fix(text):
    def page(m):
        head, pg, body, tail = m.groups()
        plugs = list(_PLUG.finditer(body))
        out, last = [], 0
        for i, p in enumerate(plugs):
            if "p_plug_source_type=>'NATIVE_IG'" not in p.group(0):
                continue
            end = plugs[i + 1].start() if i + 1 < len(plugs) else len(body)
            seg = _sort_region(pg, body[p.start():end], p.group(0), _is_search(body))
            if seg is not None:
                out.append(body[last:p.start()] + seg)
                last = end
        return head + ''.join(out) + body[last:] + tail
    return _PAGE.sub(page, text)


def check(text):
    problems = []
    for m in _PAGE.finditer(text):
        for p in _PLUG.finditer(m.group(3)):
            plug = p.group(0)
            if "p_plug_source_type=>'NATIVE_IG'" in plug:
                src = plug.split(',p_plug_source_type=>')[0]
                if re.search(r"\bORDER\s+BY\b", re.sub(r"'--[^\n]*", '', src), re.I):
                    problems.append('page %s: IG query with ORDER BY (use the report column sorting, scripts/ig_sort.py)'
                                    % m.group(2))
        if _is_search(m.group(3)) and ',p_sort_order=>' in m.group(3):
            problems.append('search page %s: IG column sorting (search pages are not sorted, scripts/ig_sort.py)' % m.group(2))
    return problems
