#!/usr/bin/env python3
"""Forms -> APEX parity report: every visible Forms item must exist on the APEX page with the same properties.

Usage
  python3 -I scripts/forms_parity.py <FORM> [<page export>]
      e.g. python3 -I scripts/forms_parity.py SPSS7501            (export default: apex/<FORM>/f345_<form>.sql)

Reads forms/<SYSTEM>/<FORM>_fmb.xml with the CIC_OLB inheritance of forms_digest.prop() and compares every item that
is on a canvas and visible (Push Buttons listed apart) with the page items / grid columns of the export:
  MISSING      no page item P<page>_<ITEM> / P<page>_<BLOCK>_<ITEM> / P<page>_<suffix> and no grid column <ITEM>
  not locked   Forms Enabled = false, or Insert Allowed = Update Allowed = false, and the APEX item is typeable
               (no readonly in p_tag_attributes, not Display Only)  - CLAUDE.md 3a / 3b / 3l
  Upper lost   Forms Case Restriction Upper and the Text Field has no p_attribute_03 UPPER          - CLAUDE.md 3l
  maxlen       Forms Maximum Length differs from p_cMaxlength
  label        Forms Prompt differs from the APEX label / heading (all candidates checked)
Report only (exit 0): a difference may be on purpose (a rule, a user decision); explain it in the page spec.
Added 2026-12-13 after the SPSS7501 review (items of the Forms canvas missing on the page, display items typeable).
"""
import codecs
import glob
import os
import re
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import forms_digest as fd   # noqa: E402

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
PROPS = ['ItemType', 'CanvasName', 'Prompt', 'MaximumLength', 'Required', 'Enabled', 'Visible', 'InsertAllowed',
         'UpdateAllowed', 'CaseRestriction']


def unistr(value):
    if value is None:
        return None
    m = re.match(r"unistr\('(.*)'\)$", value)
    if m:
        return codecs.decode(m.group(1).replace('\\', '\\u'), 'unicode_escape') if '\\' in m.group(1) else m.group(1)
    return value.strip("'")


def attribute(block, name):
    m = re.search(r"%s=>(unistr\('[^']*'\)|'[^']*'|[^\n,]+)" % name, block)
    return unistr(m.group(1)) if m else None


def apex_components(text):
    items, columns = {}, {}
    for m in re.finditer(r"create_page_item\((.*?)\n\);", text, re.S):
        b = m.group(1)
        name = attribute(b, 'p_name')
        items[name] = dict(label=attribute(b, 'p_prompt'), type=attribute(b, 'p_display_as'),
                           maxlen=attribute(b, 'p_cMaxlength'),
                           locked='readonly' in (attribute(b, 'p_tag_attributes') or ''),
                           upper="p_attribute_03=>'UPPER'" in b)
    for m in re.finditer(r"create_region_column\((.*?)\n\);", text, re.S):
        b = m.group(1)
        columns.setdefault(attribute(b, 'p_name'), []).append(dict(label=attribute(b, 'p_heading')))
    return items, columns


def forms_items(xml_path):
    fm = ET.parse(xml_path).getroot().find(fd.NS + 'FormModule')
    for block in fm.findall(fd.NS + 'Block'):
        for it in block.findall(fd.NS + 'Item'):
            v = {p: fd.prop(it, p) for p in PROPS}
            if v['CanvasName'] and v['Visible'] != 'false':
                yield block.get('Name'), it.get('Name'), {k: fd.U(x) if x else x for k, x in v.items()}


def report(form, export=None):
    xml = (glob.glob(os.path.join(ROOT, 'forms', '*', form.upper() + '_fmb.xml')) or [None])[0]
    if not xml:
        sys.exit('no XML forms/*/%s_fmb.xml' % form.upper())
    export = export or os.path.join(ROOT, 'apex', form.upper(), 'f345_%s.sql' % form.lower())
    text = open(export, encoding='utf-8').read()
    page = re.search(r'create_page\(\s*p_id=>(\d+)', text).group(1)
    items, columns = apex_components(text)
    lines = []
    for block, name, f in forms_items(xml):
        full = '%s.%s' % (block, name)
        if f['ItemType'] == 'Push Button':
            lines.append('%-42s BUTTON (label %s): page button, Popup LOV or region - say which in the spec' % (full, f['Prompt']))
            continue
        prefix = 'P%s_' % page
        found = [items[k] for k in items if k in (prefix + name, prefix + block + '_' + name)
                 or (k.startswith(prefix) and k.endswith('_' + name) and k not in (prefix + name,))]
        cols = columns.get(name, [])
        if not found and not cols:
            lines.append('%-42s MISSING (prompt %s, Enabled %s, Required %s)' % (full, f['Prompt'], f['Enabled'], f['Required']))
            continue
        diffs = []
        for a in found:
            if (f['Enabled'] == 'false' or (f['InsertAllowed'] == 'false' and f['UpdateAllowed'] == 'false')) \
                    and not a['locked'] and a['type'] not in ('NATIVE_DISPLAY_ONLY', 'NATIVE_HIDDEN'):
                diffs.append('not locked')
            if f['CaseRestriction'] == 'Upper' and a['type'] == 'NATIVE_TEXT_FIELD' and not a['upper']:
                diffs.append('Upper lost')
            if f['MaximumLength'] and a['maxlen'] and a['maxlen'] != f['MaximumLength']:
                diffs.append('maxlen %s -> %s' % (f['MaximumLength'], a['maxlen']))
        labels = [x['label'] for x in found + cols]
        if f['Prompt'] and all((x or '').strip() != f['Prompt'].strip() for x in labels):
            diffs.append('label %r -> %s' % (f['Prompt'], labels))
        lines.append('%-42s %s' % (full, '; '.join(diffs) or 'ok'))
    print('\n'.join(lines))
    bad = [x for x in lines if not x.endswith(' ok') and ' BUTTON ' not in x]
    print('\n%d visible Forms items, %d to explain' % (len(lines), len(bad)))


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    report(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None)
