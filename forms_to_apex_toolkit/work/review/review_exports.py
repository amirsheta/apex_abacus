"""review_exports.py - read-only review of every component export in apex/*/f345_*.sql (2026-11-26).
Runs the project checkers and cross-checks package calls against plsql/<FORM>/*_spec.sql. Writes nothing but stdout."""
import glob, os, re, sys, collections
ROOT = os.getcwd(); sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import items_to_submit, client_condition, search_page, lov_apx, item_icons, functions_drawer, forms_apx_helpers, number_only, parameter_names
fx = forms_apx_helpers.forms_apx_members(ROOT)
def unq(t):
    t = re.sub(r"unistr\('((?:[^']|'')*)'\)", lambda m: "'" + re.sub(r'\\([0-9A-F]{4})', lambda x: chr(int(x.group(1), 16)), m.group(1)) + "'", t)
    return t.replace("''", "'")
def blocks(t, api):
    return [b[:b.find('\n);')] for b in t.split('wwv_flow_api.%s(' % api)[1:]]
def attr(b, n):
    m = re.search(r"\n,%s=>(.*)" % n, b); return m.group(1) if m else None
def sigs_of(form):
    out = {}
    for f in glob.glob('plsql/%s/*_spec.sql' % form) + glob.glob('plsql/%s/*spec*.sql' % form):
        s = re.sub(r'--[^\n]*', '', open(f, encoding='utf-8', errors='replace').read())
        pkg = re.search(r'PACKAGE\s+(?:LIB_APX_USR\.)?(\w+)', s, re.I)
        pk = pkg.group(1).upper() if pkg else form
        for m in re.finditer(r'(?:PROCEDURE|FUNCTION)\s+([A-Z0-9_$#]+)\s*(\((.*?)\))?\s*(?:RETURN\s+[\w.%]+\s*)?;', s, re.S | re.I):
            out.setdefault(pk, {}).setdefault(m.group(1).upper(), []).append(
                {x.upper() for x in re.findall(r'\b([A-Z][A-Z0-9_$]*)\s+(?:IN|OUT)\b', m.group(3) or '', re.I)})
    return out
allids = collections.defaultdict(list); lovs = collections.defaultdict(list); msgs = collections.defaultdict(list); pages = collections.defaultdict(list)
report = collections.OrderedDict()
for path in sorted(glob.glob('apex/*/f345_*.sql')):
    form = os.path.basename(os.path.dirname(path)); t = open(path, encoding='utf-8', errors='replace').read(); P = []
    for name, fn in [('items_to_submit', items_to_submit.check), ('client_condition', client_condition.check), ('search_page', search_page.check),
                     ('lov_apx', lov_apx.check), ('item_icons', item_icons.check), ('functions_drawer', functions_drawer.check_form_page)]:
        try:
            for p in fn(t): P.append('%s: %s' % (name, p))
        except Exception as e:
            P.append('%s: checker failed %s' % (name, e))
    for i in re.findall(r"[ ,]p_id=>wwv_flow_api\.id\((\d+)\)", t): allids[i].append(form)
    for n in re.findall(r"p_lov_name=>'([^']+)'", t): lovs[n].append(form)
    for n in re.findall(r"create_message\(\n p_id=>[^\n]*\n,p_name=>'([^']+)'", t): msgs[n].append(form)
    for n in re.findall(r"wwv_flow_api\.create_page\(\n p_id=>(\d+)", t): pages[n].append(form)
    plain = unq('\n'.join(l for l in t.splitlines() if not l.startswith('--') and not re.match(r'^[ ,]p_\w*comment=>', l)))
    # display-only items: FOS-returned and sent (SSP violation) / Form column not sent but returned by FOS (not saved)
    ret = set()
    for b in blocks(t, 'create_page_da_action'):
        if 'FOS.EXECUTE_PLSQL_CODE' in b:
            r = attr(b, 'p_attribute_03'); ret |= set((r or "''").strip("'").split(','))
    for b in blocks(t, 'create_page_item'):
        n = re.search(r"p_name=>'(\w+)'", b).group(1)
        if "p_display_as=>'NATIVE_DISPLAY_ONLY'" in b and n in ret:
            sent = "p_attribute_01=>'Y'" in b
            col = "REGION_SOURCE_COLUMN" in b
            if sent: P.append('SSP: Display Only %s is sent (checksum) but a FOS action changes it -> session state protection violation' % n)
            elif col: P.append('NOT SAVED: Display Only %s is a Form column, filled by FOS, not sent -> empty at submit' % n)
    # required validations on display-only not sent
    di = {re.search(r"p_name=>'(\w+)'", b).group(1): b for b in blocks(t, 'create_page_item')}
    for b in blocks(t, 'create_page_validation'):
        code = unq(attr(b, 'p_validation') or '')
        for it in re.findall(r':(P\d+_\w+)', code):
            ib = di.get(it)
            if ib and "NATIVE_DISPLAY_ONLY" in ib and "p_attribute_01=>'Y'" not in ib and it in ret:
                P.append('VALIDATION %s reads Display Only %s (FOS-set, not sent)' % (re.search(r"p_validation_name=>(.*)", b).group(1), it))
    # package calls vs specs
    for pk_form in set(re.findall(r"\b(IMPR\d{4}|SUPPORT_ENTRY|[A-Z0-9_]+_ARD)\.([A-Z0-9_$#]+)\(", plain)):
        pass
    called = re.findall(r"\b(IMPR\d{4}(?:_ARD)?|SUPPORT_ENTRY)\.([A-Z0-9_$#]+)\b", plain)
    specs = {}
    for pkg, mem in set(called):
        fdir = pkg.replace('_ARD', '')
        if fdir not in specs: specs[fdir] = sigs_of(fdir)
        s = specs[fdir].get(pkg)
        if s is None: P.append('PACKAGE %s: no spec found under plsql/%s' % (pkg, fdir)); continue
        if mem not in s: P.append('CALL %s.%s: member not in the spec' % (pkg, mem))
    for m in re.finditer(r"\b(IMPR\d{4}(?:_ARD)?|SUPPORT_ENTRY)\.([A-Z0-9_$#]+)\(", plain):
        pkg, mem = m.groups(); i = m.end(); d = 1; j = i
        while d and j < len(plain):
            d += {'(': 1, ')': -1}.get(plain[j], 0); j += 1
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', plain[i:j - 1])))
        s = specs.get(pkg.replace('_ARD', ''), {}).get(pkg, {}).get(mem)
        if s and given and not any(given == x for x in s): P.append('CALL %s.%s: named parameters %s do not match the spec' % (pkg, mem, sorted(given ^ s[0])))
    for name in set(re.findall(r'FORMS_APX\.([A-Z0-9_$]+)', plain)):
        if name not in fx: P.append('FORMS_APX.%s not in forms_apx.sql' % name)
    # number fields without number_only
    for b in blocks(t, 'create_page_item'):
        if "p_display_as=>'NATIVE_NUMBER_FIELD'" in b and number_only.CLASS not in b:
            P.append('number field without number_only: ' + re.search(r"p_name=>'(\w+)'", b).group(1))
    if t.count('\nbegin\n') != t.count('\nend;\n/'): P.append('begin/end not balanced')
    js = t.count("p_action=>'NATIVE_JAVASCRIPT_CODE'")
    if js: P.append('INFO: %d Execute JavaScript Code action(s)' % js)
    report[form] = sorted(set(P))
for k, v in allids.items():
    if len(set(v)) > 1: report.setdefault('_CROSS', []).append('duplicate id %s in %s' % (k, sorted(set(v))))
for k, v in lovs.items():
    if len(v) > 1: report.setdefault('_CROSS', []).append('LOV %s created by %s' % (k, v))
for k, v in msgs.items():
    if len(v) > 1: report.setdefault('_CROSS', []).append('Text Message %s created by %s' % (k, v))
for k, v in pages.items():
    if len(v) > 1: report.setdefault('_CROSS', []).append('page %s created by %s' % (k, v))
for f, ps in report.items():
    print('==', f, len(ps)); [print('   -', p) for p in ps[:40]]
