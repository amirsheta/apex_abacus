# -*- coding: utf-8 -*-
"""
query_only.py - a Forms item with Database Item = No is Query Only = Yes in APEX (user request 2026-12-03).

A Forms control item (DatabaseItem="false": a POST-QUERY name, a display copy, a button text, a computed value) is not
written by the Forms block. In APEX the same value is a column of the region query; with Query Only = No the Form
region / Interactive Grid DML would try to INSERT / UPDATE it (ORA-00904 when the column is not in the table, or a
column the Forms never wrote). Every such item gets Query Only = Yes:

  - Interactive Grid column  (create_region_column, p_source_type DB_COLUMN)    p_is_query_only=>true
  - Form region page item    (create_page_item, p_source_type REGION_SOURCE_COLUMN)  p_is_query_only=>true

The region of the column / item is tied to its Forms block by the region comment "Source: <FORM>.<BLOCK>"
(every generator writes it). Matching is per block: the same name can be a database item in another block.
The column is matched by its source column (IG p_source_expression / item p_source), then by its name without P<page>_.

  fix(text)     the export text with those columns / items set to Query Only (build_full_app.py, every page)
  check(text)   the ones still not Query Only
  changes(text) (page, region block, name) of what fix would change

Exception (user instruction 2026-12-03, SPSS2110): the target column of an Additional Output of a grid Popup LOV must
take the value of the chosen row, so it stays Query Only = No (scripts/ig_popup_lov.py makes it a settable readonly Text
Field and refuses it in a grid that saves to its table).
"""
import glob, os, re
import xml.etree.ElementTree as ET
import forms_digest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CALL = re.compile(r'(wwv_flow_api\.(create_page_plug|create_interactive_grid|create_region_column|create_page_item)\()'
                  r'(.*?)(\n\);)', re.S)
SOURCE = re.compile(r"Source: ([A-Z]+\d+)\.(\w+)")
_forms = {}


def _non_database(form):
    """{block: {item}} of the Forms items with DatabaseItem="false" (empty when the XML is not in forms/)"""
    return _items(form)[0]


def _database(form):
    """{block: {item}} of the Forms database items"""
    return _items(form)[1]


def _items(form):
    if form not in _forms:
        out, db = {}, {}
        x = glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form))
        if x:
            for b in ET.parse(x[0]).getroot().iter():
                if b.tag.split('}')[-1] == 'Block':
                    for it in b:
                        if it.tag.split('}')[-1] == 'Item':
                            (out if forms_digest.prop(it, 'DatabaseItem') == 'false' else db).setdefault(b.get('Name'), set()).add(
                                it.get('Name'))
        _forms[form] = out, db
    return _forms[form]


def _value(body, attr):
    m = re.search(r"\n,?%s=>'([^']*)'" % attr, body)
    return m.group(1) if m else None


def _editable_regions(text):
    """ids of the regions that save rows: Form region / Interactive Grid with Editable = Yes (create_interactive_grid
    has no region id: it belongs to the create_page_plug just before it)"""
    out, last = set(), None
    for m in CALL.finditer(text):
        body = m.group(3)
        if m.group(2) == 'create_page_plug':
            last = re.search(r"p_id=>wwv_flow_api\.id\((\d+)\)", body).group(1)
            if '\n,p_is_editable=>true' in body:
                out.add(last)
        elif m.group(2) == 'create_interactive_grid' and '\n,p_is_editable=>true' in body and last:
            out.add(last)
    return out


def _region_blocks(text):
    """{region id: (form, block)} from the region comments"""
    out = {}
    for m in CALL.finditer(text):
        if m.group(2) != 'create_page_plug':
            continue
        rid = re.search(r"p_id=>wwv_flow_api\.id\((\d+)\)", m.group(3))
        com = re.search(r"\n,p_plug_comment=>(.*)", m.group(3))
        if rid and com:
            comment = com.group(1)
            if comment.startswith('unistr('):     # \XXXX escapes: only the ASCII part is needed
                comment = re.sub(r'\\[0-9A-Fa-f]{4}', ' ', comment)
            s = SOURCE.search(comment)
            if s:
                words = set(re.findall(r'\w+', comment))
                named = set(b for b in _database(s.group(1)) if b in words) | {s.group(2)}
                out[rid.group(1)] = (s.group(1), s.group(2), named)
    return out


def _target(kind, body, regions, editable, last_region=None):
    """(form, block, name) when this column / item is a Forms non-database item, else None.
    A region that saves rows: only the items of its own block (the same name can be a database item of another
    block). A read-only region (search page, list, query-only grid) saves nothing and often shows columns of another
    block (the search page of a master shows the POST-QUERY names of the master): any non-database item of the form."""
    if kind == 'create_region_column':
        if _value(body, 'p_source_type') != 'DB_COLUMN':
            return None
        # an IG column has p_region_id only when the export does not follow its region (else: the region above)
        rid = re.search(r"\n,p_region_id=>wwv_flow_api\.id\((\d+)\)", body)
        rid = rid.group(1) if rid else last_region
        names = [_value(body, 'p_source_expression'), _value(body, 'p_name')]
    else:
        if _value(body, 'p_source_type') != 'REGION_SOURCE_COLUMN':
            return None
        rid = re.search(r"\n,p_item_source_plug_id=>wwv_flow_api\.id\((\d+)\)", body)
        rid = rid.group(1) if rid else None
        name = _value(body, 'p_name') or ''
        names = [_value(body, 'p_source'), re.sub(r'^P\d+_', '', name)]
    if not rid or rid not in regions:
        return None
    if re.search(r"\n,p_is_primary_key=>true", body):
        return None
    form, block, named = regions[rid]
    nd = _non_database(form)
    if rid in editable:
        # a merged item (control-block item = database item of another block of the same region, SPSS1900
        # SC_PORTS.PORT_CD = STRG_FEES_SETTINGS.PORT_CD) is saved: not Query Only
        saved = set().union(*[_database(form).get(b, set()) for b in named])
        items = nd.get(block, set()) - saved
    else:
        items = set().union(*nd.values()) if nd else set()
    for n in names:
        if n and n.upper() in items:
            return form, block, _value(body, 'p_name')
    return None


def _set(body):
    if re.search(r"\n,p_is_query_only=>(true|false)", body):
        return re.sub(r"\n,p_is_query_only=>false", "\n,p_is_query_only=>true", body)
    # page item without the attribute: after p_source_type
    return re.sub(r"(\n,p_source_type=>'REGION_SOURCE_COLUMN')", r"\1\n,p_is_query_only=>true", body, count=1)


def _walk(text, edit):
    import ig_popup_lov                       # the Additional Output targets of grid Popup LOVs stay settable
    regions, editable = _region_blocks(text), _editable_regions(text)
    targets = ig_popup_lov.output_targets(text)
    found, last = [], [None]

    def one(m):
        body = m.group(3)
        if m.group(2) == 'create_page_plug':
            last[0] = re.search(r"p_id=>wwv_flow_api\.id\((\d+)\)", body).group(1)
        elif m.group(2) in ('create_region_column', 'create_page_item') and "p_is_query_only=>true" not in body:
            t = _target(m.group(2), body, regions, editable, last[0])
            rid = re.search(r"\n,p_region_id=>wwv_flow_api\.id\((\d+)\)", body)
            if t and m.group(2) == 'create_region_column' and ((rid.group(1) if rid else last[0]), _value(body, 'p_name')) in targets:
                t = None
            if t:
                found.append(t)
                if edit:
                    body = _set(body)
        return m.group(1) + body + m.group(4)
    out = CALL.sub(one, text)
    return out, found


def fix(text):
    return _walk(text, True)[0]


def changes(text):
    return _walk(text, False)[1]


def check(text):
    return ['%s.%s %s: Forms Database Item = No but not Query Only (query_only.fix)' % t for t in changes(text)]
