# -*- coding: utf-8 -*-
"""
subclass_icons.py - the Post Text icon of a page item follows the CIC_OLB subclass of its Forms item
(user request 2026-12-15).

Every Forms item is a subclass of a CIC_OLB object (ParentName CGSO$..., scripts/inherited_required.py). The icon
of the item (Post Text <span class="cg-ic fa fa-..."></span>, scripts/item_icons.py) is chosen from that subclass
family; the _MD (mandatory) / _MR (multi-record) / _DO (display only) / _CT suffixes do not change the icon.
An item without a Forms item (search fields, page 0, caller parameters) or whose subclass has no rule keeps the
icon item_icons.py gives from its name.

  icon_of(parent)   fa icon of a CGSO$ subclass, or None
  fix(text)         component text with the item icons set from the subclass (build_full_app.py, every page)
  changes(text)     (page item, old icon, new icon) of what fix changes
"""
import glob, os, re
import xml.etree.ElementTree as ET
import forms_digest
import query_only as qo

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# (icon, subclass prefixes after CGSO$): the first matching prefix wins
RULES = [
    ('fa-at', ['EMAIL']),
    ('fa-key', ['PSW']),
    ('fa-moon-o', ['HDATE']),                      # Hijri date
    ('fa-clock-o', ['DATETIME']),                  # date + time
    ('fa-calendar', ['GDATE', 'DATE']),            # Gregorian date
    ('fa-cube', ['CHAR_CNTNR_MRK']),               # container mark
    ('fa-sticky-note-o', ['CHAR_ARB_MLINE', 'CHAR_EN_DO_MLINE', 'CHAR_MLINE']),   # multi-line text
    ('fa-list', ['LOV', 'POP', 'CHAR_ARB_LOV']),   # list of values / pop list
    ('fa-caret-square-o-down', ['COMBO']),         # combo box
    ('fa-barcode', ['NUM_CD']),                    # numeric code
    ('fa-hashtag', ['NUMBER']),
    ('fa-language', ['CHAR_ARB']),                 # Arabic text
    ('fa-font', ['CHAR_EN', 'CHAR_ENG', 'CHAR']),  # English / free text
]
ICON = re.compile(r'<span class="cg-ic fa (fa-[\w-]+)" aria-hidden="true"></span>')
_parents = {}


def icon_of(parent):
    p = (parent or '').upper().replace('CGSO$', '')
    for ic, keys in RULES:
        if any(p == k or p.startswith(k + '_') for k in keys):
            return ic
    return None


def _items(form):
    """{block: {item: ParentName}} of a form"""
    if form not in _parents:
        out = {}
        x = glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form)) or \
            glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form.lower()))
        if x:
            for b in ET.parse(x[0]).getroot().iter(forms_digest.NS + 'Block'):
                for it in b.findall(forms_digest.NS + 'Item'):
                    if it.get('ParentName'):
                        out.setdefault(b.get('Name'), {})[it.get('Name').upper()] = it.get('ParentName')
        _parents[form] = out
    return _parents[form]


def _parent(body, regions):
    rid = re.search(r"\n,p_item_source_plug_id=>wwv_flow_api\.id\((\d+)\)", body) or \
        re.search(r"\n,p_item_plug_id=>wwv_flow_api\.id\((\d+)\)", body)
    rid = rid.group(1) if rid else None
    names = [n.upper() for n in (qo._value(body, 'p_source'), re.sub(r'^P\d+_', '', qo._value(body, 'p_name') or '')) if n]
    # the item's own region block first, then the other blocks of that form, then any form of the page
    tries = []
    if rid in regions:
        form, block, named = regions[rid]
        tries.append((form, [block] + sorted(named - {block})))
    for form in sorted(set(r[0] for r in regions.values())):
        tries.append((form, sorted(_items(form))))
    for form, blocks in tries:
        items = _items(form)
        for b in blocks:
            for n in names:
                if n in items.get(b, {}):
                    return items[b][n]
    return None


def _page(text, found):
    regions = qo._region_blocks(text)
    if not regions:
        return text

    def one(m):
        if m.group(2) != 'create_page_item':
            return m.group(0)
        body = m.group(3)
        old = ICON.search(body)
        if not old:
            return m.group(0)
        new = icon_of(_parent(body, regions))
        if not new or new == old.group(1):
            return m.group(0)
        found.append((qo._value(body, 'p_name'), old.group(1), new))
        body = body.replace(old.group(0), old.group(0).replace(old.group(1), new), 1)
        return m.group(1) + body + m.group(4)
    return qo.CALL.sub(one, text)


def _run(text):
    found = []
    parts = re.split(r'(?m)^(?=prompt --application/pages/page_)', text)
    return ''.join(_page(x, found) for x in parts), found


def fix(text):
    return _run(text)[0]


def changes(text):
    return _run(text)[1]


if __name__ == '__main__':
    import sys
    t = open(sys.argv[1], encoding='utf-8').read()
    for c in changes(t):
        print('%s: %s -> %s' % c)
