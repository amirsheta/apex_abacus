# -*- coding: utf-8 -*-
"""
hijri_items.py - a Forms Hijri date is a Hijri date in APEX (user request 2026-12-10, SPSS6510 ENTRY_DT).

A Forms item is a Hijri date when its CIC_OLB parent is CGSO$HDATE* (CGSO$HDATE_ARB, CGSO$HDATE_ARB_DO; inheritance as
forms_digest.prop) or its format mask is a Hijri mask: the day is MI (MI-MM-RRRR, MI-MM-YYYY, YYYY-MM-MI) without HH.
In APEX the value is Hijri text (FORMS_APX.HIJRI_TEXT in the query, FORMS_APX.HIJRI_TEXT_TO_DATE on save, the
<ITEM>_VALIDATION with FORMS_APX.HIJRI_DATE_ERROR), never a Gregorian Date Picker. An item / grid column the user
enters is a Text Field with class hijri-date-default (the f345 Hijri calendar, page 0 focusin handler on
input.hijri-date-default, grid cells too) and the placeholder of FORMS_APX.HIJRI_DATE_FORMAT; a readonly / locked /
Display Only item only shows the text.

The format masks of all date items (Hijri and Gregorian) are the common application formats: scripts/date_formats.py.

  fix(text)     the export with those Text Fields given the class + placeholder and the date masks (build_full_app.py)
  check(text)   problems: an entered Hijri item without the class, or a Hijri item shown as a Date Picker
"""
import glob, os, re
import xml.etree.ElementTree as ET
import forms_digest
import query_only as qo

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CLASS = 'hijri-date-default'
# gen_common/head.py HIJRI_PLACEHOLDER 'placeholder="سنة-شهر-يوم"' as the exports write it
PLACEHOLDER = r"unistr('placeholder=\"\0633\0646\0629-\0634\0647\0631-\064A\0648\0645\"')"
PLACEHOLDER = PLACEHOLDER.replace('\\"', '"')
_forms = {}


def is_hijri(item):
    mask = (forms_digest.prop(item, 'FormatMask') or '').upper()
    return 'HDATE' in (item.get('ParentName') or '').upper() or ('MI' in mask and 'HH' not in mask)


def _hijri(form):
    """{block: {item}} of the Forms Hijri date items"""
    if form not in _forms:
        out = {}
        x = glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form)) or \
            glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form.lower()))
        if x:
            for b in ET.parse(x[0]).getroot().iter(forms_digest.NS + 'Block'):
                for it in b.findall(forms_digest.NS + 'Item'):
                    if is_hijri(it):
                        out.setdefault(b.get('Name'), set()).add(it.get('Name'))
        _forms[form] = out
    return _forms[form]


_greg = {}


def _gregorian(form):
    """{block: {item: APEX mask}} of the Forms Gregorian date items (Date / Datetime, not Hijri) with a format mask"""
    if form not in _greg:
        out = {}
        x = glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form)) or \
            glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form.lower()))
        if x:
            for b in ET.parse(x[0]).getroot().iter(forms_digest.NS + 'Block'):
                for it in b.findall(forms_digest.NS + 'Item'):
                    mask = forms_digest.prop(it, 'FormatMask')
                    if mask and (forms_digest.prop(it, 'DataType') or '').lower().startswith('date') and not is_hijri(it):
                        out.setdefault(b.get('Name'), {})[it.get('Name')] = apex_mask(mask)
        _greg[form] = out
    return _greg[form]


def apex_mask(mask):
    """Forms mask as APEX shows it: upper case, RRRR / RR shown as YYYY / YY"""
    return mask.upper().replace('RRRR', 'YYYY')


def _masks(text, edit):
    """DATE page items / grid columns of a Gregorian Forms date: p_format_mask = the Forms mask"""
    regions, found, last = qo._region_blocks(text), [], [None]

    def one(m):
        body = m.group(3)
        if m.group(2) == 'create_page_plug':
            last[0] = re.search(r"p_id=>wwv_flow_api\.id\((\d+)\)", body).group(1)
            return m.group(0)
        if m.group(2) == 'create_page_item':
            rid = re.search(r"\n,p_item_plug_id=>wwv_flow_api\.id\((\d+)\)", body)
            rid = rid.group(1) if rid else None
            name, dt = re.sub(r'^P\d+_', '', qo._value(body, 'p_name') or ''), qo._value(body, 'p_source_data_type')
        elif m.group(2) == 'create_region_column':
            rid = re.search(r"\n,p_region_id=>wwv_flow_api\.id\((\d+)\)", body)
            rid = rid.group(1) if rid else last[0]
            name, dt = qo._value(body, 'p_name') or '', qo._value(body, 'p_data_type')
        else:
            return m.group(0)
        if dt not in ('DATE', 'TIMESTAMP') or rid not in regions:
            return m.group(0)
        form, block, named = regions[rid]
        g = _gregorian(form)
        want = next((g[b][name] for b in [block] + sorted(named - {block}) if name in g.get(b, {})), None)
        old = qo._value(body, 'p_format_mask')
        if not want or old == want or 'HIJRI_DATE_FORMAT' in (old or ''):   # a Hijri column (Forms shows it Gregorian)
            return m.group(0)
        found.append((form, qo._value(body, 'p_name'), 'date mask %s, Forms %s' % (old, want)))
        if edit:
            body = body.replace("\n,p_format_mask=>'%s'" % old, "\n,p_format_mask=>'%s'" % want, 1) if old is not None \
                else re.sub(r"(\n,p_name=>'[^']*')", r"\1\n,p_format_mask=>'%s'" % want, body, count=1)
        return m.group(1) + body + m.group(4)
    return qo.CALL.sub(one, text), found


def _walk(text, edit):
    regions, found, last = qo._region_blocks(text), [], [None]

    def one(m):
        body = m.group(3)
        if m.group(2) == 'create_page_plug':
            last[0] = re.search(r"p_id=>wwv_flow_api\.id\((\d+)\)", body).group(1)
            return m.group(0)
        if m.group(2) == 'create_page_item':
            rid = re.search(r"\n,p_item_plug_id=>wwv_flow_api\.id\((\d+)\)", body)
            rid = rid.group(1) if rid else None
            name, typ = re.sub(r'^P\d+_', '', qo._value(body, 'p_name') or ''), qo._value(body, 'p_display_as')
            css, attr = 'p_tag_css_classes', 'p_tag_attributes'
        elif m.group(2) == 'create_region_column':
            rid = re.search(r"\n,p_region_id=>wwv_flow_api\.id\((\d+)\)", body)
            rid = rid.group(1) if rid else last[0]
            name, typ = qo._value(body, 'p_name') or '', qo._value(body, 'p_item_type')
            css, attr = 'p_item_css_classes', 'p_item_attributes'
        else:
            return m.group(0)
        if rid not in regions:
            return m.group(0)
        form, block, named = regions[rid]
        h = _hijri(form)
        if not any(name in h.get(b, ()) for b in {block} | named):
            return m.group(0)
        if typ == 'NATIVE_DATE_PICKER':
            found.append((form, qo._value(body, 'p_name'), 'Date Picker (Gregorian): must be Hijri text'))
            return m.group(0)
        if typ != 'NATIVE_TEXT_FIELD' or re.search(r'readonly|apex_disabled', body) or CLASS in body:
            return m.group(0)
        found.append((form, qo._value(body, 'p_name'), 'entered Hijri date without class %s' % CLASS))
        if edit:
            old = qo._value(body, css)
            body = body.replace("\n,%s=>'%s'" % (css, old), "\n,%s=>'%s %s'" % (css, old, CLASS), 1) if old is not None \
                else re.sub(r"(\n,p_name=>'[^']*')", r"\1\n,%s=>'%s'" % (css, CLASS), body, count=1)
            old = qo._value(body, attr)
            if '\n,%s=>' % attr not in body:
                body = re.sub(r"(\n,p_name=>'[^']*')", lambda x: x.group(1) + "\n,%s=>%s" % (attr, PLACEHOLDER), body, count=1)
            elif old is not None and 'placeholder' not in old:
                body = body.replace("\n,%s=>'%s'" % (attr, old), "\n,%s=>'%s '||%s" % (attr, old, PLACEHOLDER), 1)
        return m.group(1) + body + m.group(4)
    return qo.CALL.sub(one, text), found


def fix(text):
    return _walk(text, True)[0]


def check(text):
    return ['%s %s: %s (hijri_items.fix)' % t for t in _walk(text, False)[1]]
