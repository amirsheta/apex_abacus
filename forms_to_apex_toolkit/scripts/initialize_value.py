# -*- coding: utf-8 -*-
"""
initialize_value.py - a Forms item with an Initial Value (InitializeValue) keeps it in APEX (user request 2026-12-14).

check(text, form) -> warnings: an item of an insertable Forms block (block and item InsertAllowed not false) whose
InitializeValue is not on its page item (p_item_default) or grid column (p_default_expression) of the component export.
Values set by a page item (p_default_type ITEM) or by a process are accepted only through ACCEPTED below.
Run by build_full_app.py as a warning; scripts/initialize_value.py <component export> prints the same list.
"""
import glob, os, re, sys
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# (form, block, item): reason - a deliberate difference from the Forms Initial Value
ACCEPTED = {
    ('SPSS3142', 'CNTNRS_IN_OUT_REQUEST', 'CNTNR_REQ_TYPE'): 'request type locked to 2 (user 2026-12-02)',
    ('SPSS3120', 'BL_ITEM_ENTRIES', 'ENTRY_DT'): 'display column, date set by the package on insert',
    ('SPSS6100', 'SEA_BL_ACTNS', 'ACTN_DT'): 'date set by the package on insert',
    ('SPSS6200', 'SEA_BL_ACTNS', 'ACTN_DT'): 'date set by the package on insert',
    ('SPSS7501', 'VC_INSPCTS', 'INSPCT_ACTN_SEQ'): 'next sequence set on create / PRE-INSERT (Forms WHEN-CREATE-RECORD overrides 1)',
    ('SPSS7502', 'VC_INSPCTS', 'INSPCT_ACTN_SEQ'): 'next sequence set on create / PRE-INSERT (Forms WHEN-CREATE-RECORD overrides 1)',
    ('SPSS7504', 'VC_INSPCTS', 'INSPCT_ACTN_SEQ'): 'read-only history grid, sequence set by the package',
    ('SPSS7502', 'VC_INSPCTS', 'INSPCT_ACTN_CD'): 'set by mode on create (Forms WHEN-CREATE-RECORD: mode 5 = 2, mode 6 = 4)',
    ('SPSS7502', 'VC_INSPCTS', 'INSPCT_RESULT_CD'): 'set on create (Forms WHEN-CREATE-RECORD, Initial 2 in the page spec)',
}
_cache = {}


def _forms_values(form):
    if form not in _cache:
        out = []
        x = glob.glob(os.path.join(ROOT, 'forms', '*', '%s_fmb.xml' % form))
        if x:
            for b in ET.parse(x[0]).getroot().iter():
                if not b.tag.endswith('Block') or b.get('InsertAllowed') == 'false' or not b.get('QueryDataSourceName'):
                    continue
                for it in b:
                    if it.tag.endswith('Item') and it.get('InitializeValue') and it.get('InsertAllowed') != 'false':
                        out.append((b.get('Name'), it.get('Name'), it.get('InitializeValue')))
        _cache[form] = out
    return _cache[form]


def _defaults(text):
    d = {}
    for kind, pat, val in (('item', r'create_page_item\((.*?)\n\);', r"p_item_default=>'((?:[^']|'')*)'"),
                           ('col', r'create_region_column\((.*?)\n\);', r"p_default_expression=>'((?:[^']|'')*)'")):
        for m in re.finditer(pat, text, re.S):
            n = re.search(r"p_name=>'([^']+)'", m.group(1))
            v = re.search(val, m.group(1))
            if n:
                name = re.sub(r'^P\d+_', '', n.group(1))
                d.setdefault(name, []).append(v.group(1) if v else None)
    return d


def check(text, form):
    d, out = _defaults(text), []
    for blk, item, iv in _forms_values(form):
        if (form, blk, item) in ACCEPTED or item not in d:
            continue
        if not any(v is not None for v in d[item]):
            out.append('%s.%s: Forms Initial Value %s not on the page (initialize_value.py)' % (blk, item, iv))
    return out


if __name__ == '__main__':
    for p in sys.argv[1:]:
        f = re.search(r'f\d+_(\w+)\.sql$', os.path.basename(p)).group(1).upper()
        for w in check(open(p, encoding='utf-8').read(), f):
            print('%s: %s' % (f, w))
