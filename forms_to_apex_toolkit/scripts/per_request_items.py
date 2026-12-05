"""per_request_items.py - Per Request page items read by Before Header processes (2026-12-05).

A page item with p_is_persistent 'N' (Storage: Per Request) is empty after the branch that redirects to the page after
SAVE / a function. A Before Header process that reads it then works on NULL (SPSS4140: P0_PAGE_PK set NULL from the
caller parameters -> empty page; SPSS4200: the chosen storage item lost -> always the first item).

A read is accepted when
  - the process condition names the item (it runs only when the item has a value: caller parameters), or
  - an earlier Before Header process / Form Initialization sets it (assignment target, OUT parameter, region item), or
  - the item is a standard per-request item (MODULE_ID, HERO_TITLE, HIJRI_DATE_FORMAT - handled by the app processes).
Parameter modes come from plsql/<FORM>/<form>_spec.sql (OUT / IN OUT = set, IN = read); unknown packages count as read.

check(text, root) -> list of problem strings; python3 scripts/per_request_items.py [export.sql ...] prints them.
"""
import os, re, sys, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EXEMPT = re.compile(r'_(MODULE_ID|HERO_TITLE|HIJRI_DATE_FORMAT)$')
_spec_cache = {}


def _val(call, name):
    m = re.search(r",p_%s=>(?:unistr\()?'((?:[^']|'')*)'" % name, call)
    if m:
        return m.group(1).replace("''", "'")
    m = re.search(r",p_%s=>wwv_flow_string\.join\(wwv_flow_t_varchar2\((.*?)\)\)\n" % name, call, re.S)
    if m:
        return '\n'.join(s.replace("''", "'") for s in re.findall(r"'((?:[^']|'')*)'", m.group(1)))
    m = re.search(r",p_%s=>(\w+)" % name, call)
    return m.group(1) if m else None


def _modes(package, root):
    """{MEMBER: {PARAM: 'IN' | 'OUT' | 'IN OUT'}} of plsql/<PKG>/<pkg>_spec.sql"""
    if package in _spec_cache:
        return _spec_cache[package]
    out = {}
    path = os.path.join(root, 'plsql', package, package.lower() + '_spec.sql')
    if os.path.exists(path):
        spec = re.sub(r'--[^\n]*', '', open(path, encoding='utf-8').read())
        for m in re.finditer(r'\b(?:PROCEDURE|FUNCTION)\s+(\w+)\s*\((.*?)\)\s*(?:RETURN\s+\w+\s*)?;', spec, re.S | re.I):
            ps = {}
            for p in m.group(2).split(','):
                pm = re.match(r'\s*([\w$]+)\s+(IN\s+OUT|OUT|IN)?\b', p, re.I)
                if pm:
                    ps[pm.group(1).upper()] = re.sub(r'\s+', ' ', (pm.group(2) or 'IN').upper())
            out[m.group(1).upper()] = ps
    _spec_cache[package] = out
    return out


def _reads_sets(code, page, root):
    """page items the code reads / sets"""
    items = r':(P%s_\w+)' % page
    sets = set(re.findall(r'(?m)^\s*' + items + r'\s*:=', code))
    reads = set()
    for m in re.finditer(r'(\w+)\.(\w+)\s*\(', code):          # PKG.MEMBER( NAME => :ITEM, ... )
        depth, i = 1, m.end()
        while i < len(code) and depth:
            depth += {'(': 1, ')': -1}.get(code[i], 0)
            i += 1
        modes = _modes(m.group(1).upper(), root).get(m.group(2).upper(), {})
        for pm in re.finditer(r'(\w+)\s*=>\s*' + items, code[m.end():i]):
            (sets if modes.get(pm.group(1).upper()) in ('OUT', 'IN OUT') else reads).add(pm.group(2))
    for m in re.finditer(items, code):
        name = m.group(1)
        if name not in sets and name not in reads:
            after = code[m.end():m.end() + 4]
            if not re.match(r'\s*:=', after):
                reads.add(name)
    return reads, sets


def check(text, root=ROOT):
    problems = []
    for pm in re.finditer(r"prompt --application/pages/page_(\d+)\n(.*?)(?=prompt --application/(?:pages/page_|end_environment))",
                          text, re.S):
        page, body = str(int(pm.group(1))), pm.group(2)
        items, region_items = {}, {}
        for c in re.findall(r'wwv_flow_api\.create_page_item\((.*?)\n\);', body, re.S):
            name = _val(c, 'name')
            items[name] = _val(c, 'is_persistent')
            region = re.search(r',p_item_source_plug_id=>wwv_flow_api\.id\(([\d.]+)\)', c)
            if region:
                region_items.setdefault(region.group(1), set()).add(name)
        procs = []
        for c in re.findall(r'wwv_flow_api\.create_page_process\((.*?)\n\);', body, re.S):
            if _val(c, 'process_point') != 'BEFORE_HEADER':
                continue
            region = re.search(r',p_region_id=>wwv_flow_api\.id\(([\d.]+)\)', c)
            procs.append((int(_val(c, 'process_sequence') or 0), _val(c, 'process_name'), _val(c, 'process_type'),
                          _val(c, 'process_sql_clob') or '', _val(c, 'process_when') or '',
                          region.group(1) if region else None))
        known = set()
        for seq, name, ptype, code, cond, region in sorted(procs):
            if ptype == 'NATIVE_FORM_INIT':
                known |= region_items.get(region, set())
                continue
            reads, sets = _reads_sets(code, page, root)
            for item in sorted(reads):
                if (items.get(item) == 'N' and item not in known and not EXEMPT.search(item)
                        and not re.search(r':%s\b' % item, cond)):
                    problems.append('page %s process "%s": reads the Per Request item %s, empty after the redirect '
                                    '(condition on it, set it earlier, or make it Per Session)' % (page, name, item))
            known |= sets
    return problems


if __name__ == '__main__':
    files = sys.argv[1:] or sorted(glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql')))
    for f in files:
        for p in check(open(f, encoding='utf-8').read()):
            print('%s: %s' % (os.path.relpath(f, ROOT), p))
