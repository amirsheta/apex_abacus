# -*- coding: utf-8 -*-
"""
date_formats.py - one date format for the whole application, not one per page (user request 2026-12-10).

Forms: a Hijri date (CIC_OLB CGSO$HDATE*, mask MI-MM-RRRR: scripts/hijri_items.is_hijri) and a Gregorian date
(CGSO$GDATE*, mask DD-MM-RRRR, any other Date / Datetime item).

APEX: three application items, set by the application process DATE FORMATS (On New Instance, seq 1: once, when the session starts; user 2026-12-20)
from the FORMS_APX functions that read the APEX Application Settings of the same name (FORMS_APX 008):

    HIJRI_DATE_FORMAT           default YYYY-MM-MI              Hijri dates
    GREGORIAN_DATE_FORMAT       default DD-MM-YYYY              Gregorian dates
    GREGORIAN_DATETIME_FORMAT   default DD-MM-YYYY HH24:MI:SS   Gregorian dates with time

  - a Hijri DATE item / grid column: format mask &HIJRI_DATE_FORMAT. (the page item P<page>_HIJRI_DATE_FORMAT and its
    computation, one per page, are removed);
  - a Gregorian DATE item / grid column: &GREGORIAN_DATE_FORMAT., or &GREGORIAN_DATETIME_FORMAT. when the Forms mask has
    a time (HH) or the value keeps its time (KEEP_TIME: LST_TRAN_DT set from SYSDATE, OPERATION_YARD_OUT);
  - a date shown as text: the region SQL uses TO_CHAR(<date>, :GREGORIAN_DATE_FORMAT) / :GREGORIAN_DATETIME_FORMAT
    (generators) and the packages convert with FORMS_APX.GREGORIAN_*_FORMAT, so page and package always agree.

  patch(ref)    f345 text + the application items and the application process (build_full_app.py)
  fix(body)     one page export with the common masks (build_full_app.py, every page)
  check(body)   a literal Gregorian / per-page Hijri mask left, a TO_CHAR with a literal Gregorian mask in the SQL
"""
import glob, os, re
import xml.etree.ElementTree as ET
import forms_digest
import hijri_items
import query_only as qo
from functions_drawer import q

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ITEMS = [('HIJRI_DATE_FORMAT', '900020000060'), ('GREGORIAN_DATE_FORMAT', '900020000070'),
         ('GREGORIAN_DATETIME_FORMAT', '900020000080')]          # f345 numbering, kind 20 = application item
PROCESS_ID = '900021000050'                                    # kind 21 = application process
HIJRI, DATE, DATETIME = '&HIJRI_DATE_FORMAT.', '&GREGORIAN_DATE_FORMAT.', '&GREGORIAN_DATETIME_FORMAT.'
# Gregorian items whose Forms mask has no time but whose value carries one that the page / package keeps
# (LST_TRAN_DT = SYSDATE, converted by IMPR1110 / IMPR1130 with the date + time format; OPERATION_YARD_OUT of SPSS2120)
KEEP_TIME = {'LST_TRAN_DT', 'OPERATION_YARD_OUT'}
PAGE_HIJRI = re.compile(r"&P\d+_HIJRI_DATE_FORMAT\.")
_forms = {}


def patch(ref):
    if "p_process_name=>'DATE FORMATS'" in ref:
        raise SystemExit('f345.sql already has DATE FORMATS')
    items = '\n'.join(
        ['prompt --application/shared_components/logic/application_items/date_formats', 'begin'] +
        ['wwv_flow_api.create_flow_item(\n p_id=>wwv_flow_api.id(%s)\n,p_name=>%s\n,p_protection_level=>\'I\'\n'
         ',p_item_comment=>%s\n);' % (i, q(n), q('Source: FORMS_APX.%s (common date format, scripts/date_formats.py)' % n))
         for n, i in ITEMS] + ['end;', '/'])
    lines = ['IF :HIJRI_DATE_FORMAT IS NULL OR :GREGORIAN_DATE_FORMAT IS NULL OR :GREGORIAN_DATETIME_FORMAT IS NULL THEN',
             '    :HIJRI_DATE_FORMAT         := FORMS_APX.HIJRI_DATE_FORMAT;',
             '    :GREGORIAN_DATE_FORMAT     := FORMS_APX.GREGORIAN_DATE_FORMAT;',
             '    :GREGORIAN_DATETIME_FORMAT := FORMS_APX.GREGORIAN_DATETIME_FORMAT;',
             'END IF;']
    process = '\n'.join([
        'prompt --application/shared_components/logic/application_processes/date_formats',
        'begin',
        'wwv_flow_api.create_flow_process(',
        ' p_id=>wwv_flow_api.id(%s)' % PROCESS_ID,
        ',p_process_sequence=>1',
        ",p_process_point=>'ON_NEW_INSTANCE'",   # once, when the session starts (user request 2026-12-20)
        ",p_process_type=>'NATIVE_PLSQL'",
        ",p_process_name=>'DATE FORMATS'",
        ',p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(',
        ',\n'.join(q(line) for line in lines) + '))',
        ",p_process_clob_language=>'PLSQL'",
        ',p_process_comment=>%s' % q('Common date formats of the application (user request 2026-12-10): format masks '
                                    '&HIJRI_DATE_FORMAT. / &GREGORIAN_DATE_FORMAT. / &GREGORIAN_DATETIME_FORMAT. '
                                    '(scripts/date_formats.py)'),
        ');',
        'end;',
        '/'])
    for marker, block in [('prompt --application/shared_components/logic/application_items/', items),
                          ('prompt --application/shared_components/logic/application_processes/', process)]:
        i = ref.find(marker)
        if i < 0:
            raise SystemExit('f345.sql: %s not found' % marker)
        ref = ref[:i] + block + '\n' + ref[i:]
    return ref


def _gregorian(form):
    """{block: {item: has time}} of the Forms Gregorian date items"""
    if form not in _forms:
        out = {}
        x = glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form)) or \
            glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form.lower()))
        if x:
            for b in ET.parse(x[0]).getroot().iter(forms_digest.NS + 'Block'):
                for it in b.findall(forms_digest.NS + 'Item'):
                    gdate = 'GDATE' in (it.get('ParentName') or '').upper()
                    if (gdate or (forms_digest.prop(it, 'DataType') or '').lower().startswith('date')) \
                            and not hijri_items.is_hijri(it):
                        out.setdefault(b.get('Name'), {})[it.get('Name')] = \
                            'HH' in (forms_digest.prop(it, 'FormatMask') or '').upper()
        _forms[form] = out
    return _forms[form]


def _masks(text, edit):
    regions, found, last = qo._region_blocks(text), [], [None]

    def one(m):
        body = m.group(3)
        if m.group(2) == 'create_page_plug':
            last[0] = re.search(r"p_id=>wwv_flow_api\.id\((\d+)\)", body).group(1)
            return m.group(0)
        if m.group(2) == 'create_page_item':
            # a Form item shown in a tab sub-region: p_item_plug_id = the tab page, the block is the source region
            rid = re.search(r"\n,p_item_source_plug_id=>wwv_flow_api\.id\((\d+)\)", body) \
                or re.search(r"\n,p_item_plug_id=>wwv_flow_api\.id\((\d+)\)", body)
            rid = rid.group(1) if rid else None
            name, dt = re.sub(r'^P\d+_', '', qo._value(body, 'p_name') or ''), qo._value(body, 'p_source_data_type')
        elif m.group(2) == 'create_region_column':
            rid = re.search(r"\n,p_region_id=>wwv_flow_api\.id\((\d+)\)", body)
            rid = rid.group(1) if rid else last[0]
            name, dt = qo._value(body, 'p_name') or '', qo._value(body, 'p_data_type')
        else:
            return m.group(0)
        old = qo._value(body, 'p_format_mask')
        if old and PAGE_HIJRI.search(old):                     # Hijri: the application item
            found.append((qo._value(body, 'p_name'), old, HIJRI))
            if edit:
                body = body.replace("\n,p_format_mask=>'%s'" % old, "\n,p_format_mask=>'%s'" % HIJRI, 1)
            return m.group(1) + body + m.group(4)
        # a non-database page item has no source data type (MFST_G_DT of SPSS2110): the Forms Date item decides
        if m.group(2) == 'create_page_item' and dt is None and not qo._value(body, 'p_source'):
            dt = 'DATE'
        if dt not in ('DATE', 'TIMESTAMP') or rid not in regions or (old and 'HIJRI_DATE_FORMAT' in old):
            return m.group(0)                                  # a Hijri column stays Hijri
        form, block, named = regions[rid]
        g = _gregorian(form)
        time = next((g[b][name] for b in [block] + sorted(named - {block}) if name in g.get(b, {})), None)
        if time is None:
            return m.group(0)
        want = DATETIME if time or name in KEEP_TIME else DATE
        if old == want:
            return m.group(0)
        found.append((qo._value(body, 'p_name'), old, want))
        if edit:
            body = body.replace("\n,p_format_mask=>'%s'" % old, "\n,p_format_mask=>'%s'" % want, 1) if old is not None \
                else re.sub(r"(\n,p_name=>'[^']*')", r"\1\n,p_format_mask=>'%s'" % want, body, count=1)
        return m.group(1) + body + m.group(4)
    return qo.CALL.sub(one, text), found


PER_PAGE = re.compile(r"wwv_flow_api\.create_page_(item|computation)\((?:(?!\n\);).)*?"
                      r"p_(?:name|computation_item)=>'P\d+_HIJRI_DATE_FORMAT'.*?\n\);\n", re.S)
LITERAL_TO_CHAR = re.compile(r"^'.*TO_CHAR\([^']*''((?:DD|YYYY)[-/][^']*)''\)", re.M | re.I)


def fix(body):
    body = PER_PAGE.sub('', body)                 # P<page>_HIJRI_DATE_FORMAT + computation: the application item
    return _masks(body, True)[0]


def check(body):
    out = ['%s: format mask %s, common %s (date_formats.fix)' % t for t in _masks(body, False)[1]]
    out += ['per-page item / computation P<page>_HIJRI_DATE_FORMAT left (date_formats.fix)'] if PER_PAGE.search(body) else []
    out += ['region SQL TO_CHAR with the literal Gregorian mask %s: use :GREGORIAN_DATE_FORMAT / '
            ':GREGORIAN_DATETIME_FORMAT (generator)' % m.group(1) for m in LITERAL_TO_CHAR.finditer(body)
            if 'MI-MM' not in m.group(1).upper() and 'YYYY-MM-MI' not in m.group(1).upper()]
    return out
