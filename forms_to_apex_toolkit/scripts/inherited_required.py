# -*- coding: utf-8 -*-
"""
inherited_required.py - Forms Required (also inherited from CIC_OLB) = Required in APEX (user request 2026-12-10).

Every Forms item is a subclass of a CIC_OLB object (ParentName CGSO$..., ParentFilename cic_olb.olb,
forms/COMMON/olb). A property not written on the item is inherited from that object: CGSO$NUMBER_MD / CHAR_MD /
POP_MD give Required = true, CGSO$*_DO give Enabled = false. forms_digest.prop() resolves the inheritance.

A Forms item that is Required (own or inherited, not a button) becomes in the region that saves its block:
  - Form region page item   p_is_required=>true + field template Required label (LABEL_REQ)
  - Interactive Grid column p_is_required=>true
An item with its own validation '<ITEM> REQUIRED' (FORMS_APX.REQUIRED_VALIDATION) and the Required label is already
required. Left out: Forms non-database items (display copies), readonly / locked items, hidden / display-only / readonly / query-only items and grid columns (the value is set by the page, as
the Forms trigger set it), primary keys, regions that save nothing.

The region is tied to its Forms block by the region comment "Source: <FORM>.<BLOCK>" (scripts/query_only.py).

  fix(text)       the component text with the items / columns set to Required (build_full_app.py, every page)
  changes(text)   (form, block, name) of what fix would change
  check(text)     the ones still not Required
  upper(text)     (form, block, name) Text Fields whose Forms item is Case Restriction = Upper (own or inherited):
                  fix sets Text Case = Upper (p_attribute_03 UPPER; 2026-12-10)
  disabled(text)  (form, block, name) editable on the page but Enabled = false in Forms (own or inherited, CGSO$*_DO)
                  with no SET_ITEM_PROPERTY enabling it and no LOCK DA: fix gives them readonly tabindex="-1"
                  style="pointer-events:none" (still submitted, CLAUDE.md 3a) and removes a read-only condition (a
                  condition written by the conversion does not open an item that Forms never enables; 2026-12-10)
"""
import glob, os, re
import xml.etree.ElementTree as ET
import forms_digest
import query_only as qo

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LABEL_REQ, LABEL_OPT = '11621984380233869750', '11621983529556869749'   # gen_common/head.py (f345 numbering)
NOT_ENTERED = ('NATIVE_HIDDEN', 'NATIVE_DISPLAY_ONLY')
_forms = {}


def _props(form):
    """{block: {item: (required, enabled, code_enables)}} of the Forms items (inherited properties resolved)"""
    if form not in _forms:
        out = {}
        x = glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form)) or \
            glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form.lower()))
        if x:
            text = open(x[0], encoding='utf-8', errors='replace').read().upper()
            for b in ET.parse(x[0]).getroot().iter(forms_digest.NS + 'Block'):
                for it in b.findall(forms_digest.NS + 'Item'):
                    typ = forms_digest.prop(it, 'ItemType') or 'Text Item'
                    if typ in ('Push Button', 'Button'):
                        continue
                    n = it.get('Name')
                    enables = bool(re.search(r"SET_ITEM_PROPERTY\s*\(\s*'(%s\.)?%s'\s*,\s*(ENABLED|INSERT_ALLOWED|"
                                             r"UPDATE_ALLOWED|NAVIGABLE)" % (b.get('Name'), n), text))
                    database = forms_digest.prop(it, 'DatabaseItem') != 'false'   # display copy / name: never required
                    out.setdefault(b.get('Name'), {})[n] = (database and forms_digest.prop(it, 'Required') == 'true',
                                                            forms_digest.prop(it, 'Enabled') != 'false', enables,
                                                            forms_digest.prop(it, 'CaseRestriction') == 'Upper')
        _forms[form] = out
    return _forms[form]


def _forms_item(kind, body, regions, editable, last, any_region=False):
    """(form, block, item name, required, enabled, enables) of an entered column / item of a saving region, else None"""
    if kind == 'create_region_column':
        if qo._value(body, 'p_source_type') != 'DB_COLUMN':
            return None
        rid = re.search(r"\n,p_region_id=>wwv_flow_api\.id\((\d+)\)", body)
        rid = rid.group(1) if rid else last
        names = [qo._value(body, 'p_source_expression'), qo._value(body, 'p_name')]
        shown = qo._value(body, 'p_item_type')
        if shown in ('NATIVE_HIDDEN', 'NATIVE_DISPLAY_ONLY', 'NATIVE_ROW_SELECTOR', 'NATIVE_ROW_ACTION'):
            return None
    else:
        # a column item by its Form region; a non-database item (no source) by the region it is shown in
        rid = re.search(r"\n,p_item_source_plug_id=>wwv_flow_api\.id\((\d+)\)", body) or \
            re.search(r"\n,p_item_plug_id=>wwv_flow_api\.id\((\d+)\)", body)
        rid = rid.group(1) if rid else None
        names = [qo._value(body, 'p_source'), re.sub(r'^P\d+_', '', qo._value(body, 'p_name') or '')]
        if qo._value(body, 'p_display_as') in NOT_ENTERED:
            return None
        if re.search(r"\n,p_read_only_when_type=>'ALWAYS'", body) or "readonly" in (qo._value(body, 'p_tag_attributes') or ''):
            return None
    if re.search(r"readonly|apex_disabled", body):     # readonly Text Field / locked: the page sets the value
        return None
    if not rid or rid not in regions or rid not in editable and not any_region:
        return None
    if re.search(r"\n,p_is_primary_key=>true", body) and not any_region:
        return None
    form, block, named = regions[rid]
    props = _props(form)
    for b in [block] + sorted(named - {block}):
        for n in names:
            if n and n.upper() in props.get(b, {}):
                return (form, b, n.upper()) + props[b][n.upper()]
    return None


def _walk(text, edit, want):
    regions, editable = qo._region_blocks(text), qo._editable_regions(text)
    validated = set(re.findall(r"p_validation_name=>'(?:\w+ )?(\w+) REQUIRED'", text))   # own REQUIRED validation
    locked = set()   # items locked by a DA (scripts/lock_items.py LOCK_JS)
    for a in re.finditer(r"wwv_flow_api\.create_page_da_action\((.*?)\n\);", text, re.S):
        if 'apex_disabled' in a.group(1):
            el = qo._value(a.group(1), 'p_affected_elements')
            locked |= set(x.strip() for x in (el or '').split(','))
    found, last = [], [None]

    def one(m):
        body = m.group(3)
        if m.group(2) == 'create_page_plug':
            last[0] = re.search(r"p_id=>wwv_flow_api\.id\((\d+)\)", body).group(1)
            return m.group(0)
        if m.group(2) not in ('create_region_column', 'create_page_item'):
            return m.group(0)
        t = _forms_item(m.group(2), body, regions, editable, last[0], want == 'upper')   # Upper: search fields too
        if not t:
            return m.group(0)
        form, block, name, required, enabled, enables, upper = t
        if want == 'required' and required and enabled or want == 'required' and required and enables:
            short = re.sub(r'^P\d+_', '', qo._value(body, 'p_name') or '')
            if short in validated and LABEL_OPT not in body:
                pass
            elif '\n,p_is_required=>true' not in body or (m.group(2) == 'create_page_item' and LABEL_OPT in body):
                found.append((form, block, qo._value(body, 'p_name')))
                if edit:
                    body = re.sub(r"\n,p_is_required=>false", "", body)
                    if '\n,p_is_required=>true' not in body:
                        body = re.sub(r"(\n,p_name=>'[^']*')", r"\1\n,p_is_required=>true", body, count=1)
                    body = body.replace(LABEL_OPT, LABEL_REQ)
        elif want == 'upper' and upper and qo._value(body, m.group(2) == 'create_page_item' and 'p_display_as' or 'p_item_type') == 'NATIVE_TEXT_FIELD' \
                and "p_attribute_03=>'UPPER'" not in body:
            # Forms Case Restriction = Upper (own or inherited, CGSO$CHAR_EN_CAP / CHAR_EN_UP / CHAR_CNTNR_MRK) = Text Case Upper
            found.append((form, block, qo._value(body, 'p_name')))
            if edit:
                body = re.sub(r"\n,p_attribute_03=>'[^']*'", "", body)
                body = re.sub(r"(\n,p_attribute_02=>'[^']*')", r"\1\n,p_attribute_03=>'UPPER'", body, count=1)
        elif want == 'disabled' and not enabled and not enables and qo._value(body, 'p_name') not in locked:
            # a read-only condition does not make a Forms Enabled = false item enterable (SPSS2110 MFST_DT, 2026-12-10):
            # nothing in Forms enables it, so it is locked and the condition removed (a read-only item is not submitted)
            found.append((form, block, qo._value(body, 'p_name')))
            if edit:
                body = _lock(m.group(2), body)
        return m.group(1) + body + m.group(4)
    out = qo.CALL.sub(one, text)
    return out, found


LOCK_ATTRIBUTES = 'readonly tabindex="-1" style="pointer-events:none"'


def _lock(kind, body):
    """locked as lock_items.py (CLAUDE.md 3a / 3b): sent on submit, not typeable, no click (select list / LOV button)"""
    attr = 'p_item_attributes' if kind == 'create_region_column' else 'p_tag_attributes'
    body = re.sub(r"\n,p_read_only_when(?:2|_type)?=>(?:'(?:[^']|'')*'|[^\n]*)", "", body)
    old = qo._value(body, attr)
    if old is not None:
        return body.replace("\n,%s=>'%s'" % (attr, old), "\n,%s=>'%s'" % (attr, (old + ' ' + LOCK_ATTRIBUTES).strip()), 1)
    m = re.search(r"\n,%s=>([^\n]+)" % attr, body)
    if m:   # a unistr(...) / joined value (Hijri placeholder): append, never a second named argument (PLS-00703)
        return body[:m.end()] + "||' %s'" % LOCK_ATTRIBUTES.replace("'", "''") + body[m.end():]
    return re.sub(r"(\n,p_name=>'[^']*')", r"\1\n,%s=>'%s'" % (attr, LOCK_ATTRIBUTES), body, count=1)


VALIDATION = re.compile(r"wwv_flow_api\.create_page_validation\((.*?)\n\);", re.S)
PLAIN_CONDITION = re.compile(r"^(\s|AND|OR|IN|IS|NOT|NULL|=|\(|\)|,|'+|:REQUEST|:APEX\$ROW_STATUS|:P0_PAGE_PK|:P\d+_QUERY_ONLY|SAVE|CREATE|DELETE|C|U|N)*$")


def _validated(text):
    """{(block or None, item)} of the '<BLOCK> <ITEM> REQUIRED' / '<ITEM> REQUIRED' validations whose condition is only
    the save request / row status / current record (user request 2026-12-10): the item is Value Required = Yes too.
    :P<page>_QUERY_ONLY = 'N' is the page mode (Forms query-only call), not a business condition (SPSS5100, 2026-12-21).
    A business condition (<ITEM>_IS_REQUIRED, an item value) or a search request (EXECUTE_QUERY, ADD_BL) keeps only
    its validation: Value Required is checked on every submit."""
    out = set()
    for m in VALIDATION.finditer(text):
        name = qo._value(m.group(1), 'p_validation_name') or ''
        if not name.endswith(' REQUIRED'):
            continue
        cond = re.search(r"\n,p_validation_condition=>'(.*)'\n", m.group(1) + '\n')
        ctype = qo._value(m.group(1), 'p_validation_condition_type')
        if ctype not in (None, 'EXPRESSION', 'REQUEST_IN_CONDITION'):
            continue
        if ctype == 'EXPRESSION' and not (cond and PLAIN_CONDITION.match(cond.group(1))):
            continue
        if ctype == 'REQUEST_IN_CONDITION' and not (cond and set(cond.group(1).split(',')) <= {'SAVE', 'CREATE', 'DELETE'}):
            continue
        words = name[:-len(' REQUIRED')].split()
        out.add((words[0] if len(words) == 2 else None, words[-1]))
    return out


def _value_required(text, edit):
    """the items / grid columns of those validations: p_is_required + Required label (page by page: a validation
    names an item of its own page)"""
    parts = re.split(r'(?m)^(?=prompt --application/pages/page_)', text)
    done = [_value_required_page(x, edit) for x in parts]
    return ''.join(d[0] for d in done), [f for d in done for f in d[1]]


def _value_required_page(text, edit):
    wanted = _validated(text)
    if not wanted:
        return text, []
    regions, editable = qo._region_blocks(text), qo._editable_regions(text)
    found, last = [], [None]
    page = re.search(r"p_id=>(\d+)\n,p_user_interface_id", text)

    def one(m):
        body = m.group(3)
        if m.group(2) == 'create_page_plug':
            last[0] = re.search(r"p_id=>wwv_flow_api\.id\((\d+)\)", body).group(1)
            return m.group(0)
        if m.group(2) == 'create_page_item':
            name = re.sub(r'^P\d+_', '', qo._value(body, 'p_name') or '')
            rid = re.search(r"\n,p_item_plug_id=>wwv_flow_api\.id\((\d+)\)", body)
            if qo._value(body, 'p_display_as') in NOT_ENTERED:
                return m.group(0)
        elif m.group(2) == 'create_region_column':
            name = qo._value(body, 'p_name') or ''
            rid = re.search(r"\n,p_region_id=>wwv_flow_api\.id\((\d+)\)", body)
            if qo._value(body, 'p_item_type') in ('NATIVE_HIDDEN', 'NATIVE_DISPLAY_ONLY', 'NATIVE_ROW_SELECTOR'):
                return m.group(0)
        else:
            return m.group(0)
        rid = rid.group(1) if rid else last[0]
        block = regions.get(rid, (None, None, set()))[1]
        if m.group(2) == 'create_page_item':
            hit = (None, name) in wanted or (block and (block, name) in wanted)
        else:                       # a grid column: only a grid that saves rows, its block named by the validation
            hit = rid in editable and block and ((block, name) in wanted or (None, name) in wanted)
        if not hit:
            return m.group(0)
        if '\n,p_is_required=>true' in body and LABEL_OPT not in body:
            return m.group(0)
        found.append((block, name))
        if edit:
            body = re.sub(r"\n,p_is_required=>false", "", body)
            if '\n,p_is_required=>true' not in body:
                body = re.sub(r"(\n,p_name=>'[^']*')", r"\1\n,p_is_required=>true", body, count=1)
            body = body.replace(LABEL_OPT, LABEL_REQ)
        return m.group(1) + body + m.group(4)
    return qo.CALL.sub(one, text), found


def value_required(text):
    """(block, item) with a plain '<ITEM> REQUIRED' validation but Value Required = No"""
    return _value_required(text, False)[1]


def fix(text):
    """Required items / columns, then the Forms Enabled = false items locked, then Value Required = Yes for the items of a
    plain REQUIRED validation"""
    text = _walk(_walk(text, True, 'required')[0], True, 'disabled')[0]
    return _value_required(_walk(text, True, 'upper')[0], True)[0]


def changes(text):
    return _walk(text, False, 'required')[1]


def check(text):
    return ['%s.%s %s: Case Restriction Upper in Forms but Text Case not Upper (inherited_required.fix)' % t for t in upper(text)] + ['%s.%s: REQUIRED validation but Value Required = No (inherited_required.fix)' % t for t in value_required(text)] + ['%s.%s %s: Enabled = false in Forms but editable (inherited_required.fix)' % t for t in disabled(text)] + ['%s.%s %s: Required in Forms (own or inherited from CIC_OLB) but not Required (inherited_required.fix)' % t
            for t in changes(text)]


def upper(text):
    return _walk(text, False, 'upper')[1]


def disabled(text):
    return _walk(text, False, 'disabled')[1]
