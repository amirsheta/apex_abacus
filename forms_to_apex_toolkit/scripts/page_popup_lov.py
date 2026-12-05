# -*- coding: utf-8 -*-
"""
page_popup_lov.py - Additional Outputs of a Popup LOV page item (user request 2026-12-05, IMPR report pages).

A Forms item filled from a list (KEY-LISTVAL / LOV form) and a WHEN-VALIDATE-ITEM that reads the name of the chosen
code (SELECT PORT_NAME INTO :P_PORT_NAME ...) becomes ONE Popup LOV: the name and the other values of the chosen row
are its Additional Outputs (p_attribute_10 = LOV_COLUMN:PAGE_ITEM,...), no second lookup in the WHEN-VALIDATE-ITEM
member, which keeps only the Forms check (user decisions 2026-12-02 / 2026-12-05). The page-item twin of
scripts/ig_popup_lov.py.

A target must take the value: a Display Only item becomes a Text Field with readonly tabindex="-1" (settable, not
typeable - CLAUDE.md 4c.3b, the conversion of scripts/readonly_text.py).

APEX 21.2: choosing a row sets the item (its change DA runs, synchronous actions first) and then the outputs; a
NATIVE_CLEAR of the targets as the first action of the change DA therefore empties them when the value is removed and
never wipes the values of a pick.

  outputs(body)   [(LOV column, target item)] of one create_page_item body
  fix(text)       export text with every Display Only output target converted (generators call it before writing)
  check(text)     problems: target missing / not settable, LOV column not defined in the LOV, a FOS of a change DA
                  of the LOV item that still returns an output target (the second lookup)
"""
import glob, os, re
import readonly_text

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

ITEM = re.compile(r'(wwv_flow_api\.create_page_item\()(.*?)(\n\);)', re.S)
PAGE = re.compile(r'(?=^prompt --application/pages/page_\d+)', re.M)


def _value(body, attr):
    m = re.search(r"\n,?%s=>'((?:[^']|'')*)'" % attr, body)
    return m.group(1) if m else None


def outputs(body):
    if _value(body, 'p_display_as') != 'NATIVE_POPUP_LOV' or not _value(body, 'p_attribute_10'):
        return []
    return [tuple(pair.split(':', 1)) for pair in _value(body, 'p_attribute_10').split(',')]


def _targets(page_text):
    return {t for b in ITEM.findall(page_text) for _, t in outputs(b[1])}


def _fix_page(page_text):
    targets = _targets(page_text)

    def one(m):
        body = m.group(2)
        if _value(body, 'p_name') in targets and _value(body, 'p_display_as') == 'NATIVE_DISPLAY_ONLY':
            body = readonly_text._convert(body)
        return m.group(1) + body + m.group(3)
    return ITEM.sub(one, page_text) if targets else page_text


def fix(text):
    return ''.join(_fix_page(p) for p in PAGE.split(text))


def lov_columns(text):
    """{LOV name: [column, ...]} of the shared LOVs defined in text"""
    out = {}
    for chunk in re.split(r'(?=wwv_flow_api\.create_list_of_values\()', text):
        m = re.match(r"wwv_flow_api\.create_list_of_values\(.*?\n,p_lov_name=>'(\w+)'", chunk, re.S)
        if m:
            out[m.group(1)] = re.findall(r"\n,p_query_column_name=>'(\w+)'", chunk)
    return out


def exported_lovs():
    """{LOV name: [column, ...]} of every component export apex/<FORM>/f*_*.sql (shared LOVs of other forms)"""
    out = {}
    for f in sorted(glob.glob(os.path.join(ROOT, 'apex', '*', 'f*_*.sql'))):
        out.update(lov_columns(open(f, encoding='utf-8').read()))
    return out


def check(text, known_lovs=None):
    problems = []
    lovs = dict(exported_lovs() if known_lovs is None else known_lovs, **lov_columns(text))
    for page in PAGE.split(text):
        items = {_value(b[1], 'p_name'): b[1] for b in ITEM.findall(page)}
        for name, body in items.items():
            pairs = outputs(body)
            if not pairs:
                continue
            lov = _value(body, 'p_named_lov')
            for column, target in pairs:
                if target not in items:
                    problems.append('%s: Additional Output target %s is not a page item' % (name, target))
                elif _value(items[target], 'p_display_as') == 'NATIVE_DISPLAY_ONLY':
                    problems.append('%s: Additional Output target %s is Display Only (page_popup_lov.fix)' % (name, target))
                elif _value(items[target], 'p_display_as') == 'NATIVE_HIDDEN' and _value(items[target], 'p_attribute_01') == 'Y':
                    problems.append('%s: Additional Output target %s is Hidden + Value Protected' % (name, target))
                if lov in lovs and column not in lovs[lov]:
                    problems.append('%s: Additional Output column %s is not a column of %s' % (name, column, lov))
            # the second lookup: a server-code action of a change DA of this item still returns a target
            targets = {t for _, t in pairs}
            for ev in re.findall(r'wwv_flow_api\.create_page_da_event\((.*?)\n\);', page, re.S):
                if _value(ev, 'p_triggering_element') != name:
                    continue
                ev_id = re.search(r"\n[ ,]?p_id=>([^\n]+)", "\n" + ev).group(1)
                for act in re.findall(r'wwv_flow_api\.create_page_da_action\((.*?)\n\);', page, re.S):
                    if re.search(r"\n,p_event_id=>%s\n" % re.escape(ev_id), act) and 'EXECUTE_PLSQL_CODE' in act:
                        ret = set((_value(act, 'p_attribute_03') or '').split(',')) | \
                              set((_value(act, 'p_attribute_04') or '').split(','))
                        if ret & targets:
                            problems.append('%s: a change DA still returns %s (second lookup; use the Additional '
                                            'Outputs)' % (name, ', '.join(sorted(ret & targets))))
    return problems
