"""Static syntax check of the SQL / PL/SQL sources of an APEX 21.2 export, without a database (user request
2026-12-16, after page 761001 failed with a missing comma in its select list).

check(text, known_items=None) -> list of problems. Applied in every generator self-check (gen_common) and to every
page by build_full_app.py. It finds unbalanced parentheses / quotes / comments, a missing comma between select items,
comma before FROM / WHERE / ), double comma, dangling or doubled AND / OR, empty WHERE, doubled keyword, BEGIN / END,
IF / END IF and LOOP / END LOOP mismatch, and (with known_items) binds :P<page>_X of page items that do not exist.
It does not know tables, columns or types: those still need the database."""
import bisect
import re

SQL_ATTRS = {'p_plug_source', 'p_lov_query', 'p_lov', 'p_source', 'p_validation', 'p_validation2',
             'p_process_sql_clob', 'p_attribute_01', 'p_attribute_02', 'p_attribute_03', 'p_query_column',
             'p_plug_query_no_data_found', 'p_condition_expression1', 'p_condition_expression2',
             'p_item_default', 'p_list_query', 'p_static_lov_query', 'p_query_table', 'p_sql_query',
             'p_function_body', 'p_plsql_code', 'p_execution_condition'}

STR0 = r"'(?:[^']|'')*'"
STR = r"(?:unistr\(" + STR0 + r"\)|" + STR0 + r")"
VAL = re.compile(r"^,?(p_[a-z0-9_]+)=>(wwv_flow_string\.join\(wwv_flow_t_varchar2\(((?:\s*" + STR +
                 r"\s*,?)*)\)\)|" + STR + r"(?:\s*\|\|\s*(?:" + STR + r"|wwv_flow\.LF|chr\(10\)))*)", re.M | re.S)

def unq(s):
    if s.startswith('unistr('):
        v = s[8:-2].replace("''", "'")
        return re.sub(r'\\([0-9A-Fa-f]{4})', lambda m: chr(int(m.group(1), 16)), v).replace('\\\\', '\\')
    return s[1:-1].replace("''", "'")

def value(raw):
    if raw.startswith('wwv_flow_string.join'):
        return '\n'.join(unq(m) for m in re.findall(STR, raw, re.S))
    parts = re.findall(STR + r"|wwv_flow\.LF|chr\(10\)", raw, re.S)
    return ''.join(unq(p) if p[0] in "'u" else '\n' for p in parts)


def strip(code):
    """remove comments and string literals (keep placeholders), q'[..]' too"""
    out, i, n = [], 0, len(code)
    while i < n:
        c = code[i]
        if code.startswith('--', i):
            j = code.find('\n', i); i = n if j < 0 else j; continue
        if code.startswith('/*', i):
            j = code.find('*/', i + 2)
            if j < 0: return None, 'unclosed /* comment'
            i = j + 2; out.append(' '); continue
        if c in 'qQ' and i + 2 < n and code[i + 1] == "'" and (i == 0 or not (code[i-1].isalnum() or code[i-1] == '_')):
            o = code[i + 2]; cl = {'[': ']', '(': ')', '{': '}', '<': '>'}.get(o, o)
            j = code.find(cl + "'", i + 3)
            if j < 0: return None, "unclosed q'' literal"
            out.append("'s'"); i = j + 2; continue
        if c == "'":
            j = i + 1
            while True:
                k = code.find("'", j)
                if k < 0: return None, 'unclosed string literal'
                if k + 1 < n and code[k + 1] == "'": j = k + 2; continue
                break
            out.append("'s'"); i = k + 1; continue
        if c == '"':
            k = code.find('"', i + 1)
            if k < 0: return None, 'unclosed "identifier"'
            out.append('QID'); i = k + 1; continue
        out.append(c); i += 1
    return ''.join(out), None

KW = set('''SELECT FROM WHERE AND OR NOT IN IS NULL LIKE BETWEEN EXISTS CASE WHEN THEN ELSE END AS ON JOIN LEFT RIGHT
FULL OUTER INNER CROSS GROUP BY ORDER HAVING UNION ALL INTERSECT MINUS DISTINCT UNIQUE OVER PARTITION KEEP DENSE_RANK
FIRST LAST WITHIN CONNECT START WITH PRIOR NOCYCLE ASC DESC NULLS ESCAPE DATE TIMESTAMP INTERVAL FETCH ROWS ONLY OFFSET
FOR UPDATE OF NOWAIT SET VALUES INTO INSERT DELETE MERGE USING MATCHED LEVEL ROWNUM SOME ANY'''.split())

def select_lists(s):
    """yield top-level select lists (text between SELECT and its FROM at the same depth)"""
    for m in re.finditer(r'\bSELECT\b', s, re.I):
        depth, i, start = 0, m.end(), m.end()
        while i < len(s):
            ch = s[i]
            if ch == '(': depth += 1
            elif ch == ')':
                if depth == 0: break
                depth -= 1
            elif depth == 0 and re.match(r'\b(FROM|INTO|BULK)\b', s[i:i+5], re.I) and not s[i-1:i].isalnum() and s[i-1:i] != '_':
                yield s[start:i]; break
            i += 1

def flatten(s):
    out, d = [], 0
    for ch in s:
        if ch == '(': d += 1; out.append('(' if d == 1 else '')
        elif ch == ')': d -= 1; out.append(')' if d == 0 else '')
        elif d == 0: out.append(ch)
    return ''.join(out)

def check_select_list(lst):
    errs = []
    for item in flatten(lst).split(','):
        toks = re.findall(r"[A-Za-z_][A-Za-z0-9_$#]*(?:\.[A-Za-z_*][A-Za-z0-9_$#]*)*|:[A-Za-z0-9_$#]+|'s'|\(\)|\d+(?:\.\d+)?|\*|\|\||[^\sA-Za-z0-9_]", item)
        words, run = [], 0
        for t in toks:
            word = re.match(r"[A-Za-z_]|:|'s'|\(\)|\d", t) and t.upper() not in KW
            if t.upper() in ('AS',): run = 1 if run else 0; words = []; continue  # AS alias counts as one
            if word:
                run += 1
                if run >= 3: errs.append('missing comma near: ' + ' '.join(toks[max(0, toks.index(t)-2):toks.index(t)+1])); break
            else:
                run = 0
        if not item.strip(): errs.append('empty select item (double / trailing comma)')
    return errs

def check_code(code, kind):
    s, err = strip(code)
    if err: return [err]
    errs = []
    d = 0
    for ch in s:
        d += ch == '('; d -= ch == ')'
        if d < 0: errs.append('unbalanced parentheses: extra )'); break
    if d > 0: errs.append('unbalanced parentheses: %d ( not closed' % d)
    pats = [(r',\s*(FROM|WHERE|GROUP|ORDER|HAVING|UNION|MINUS)\b', 'comma before keyword'), (r',\s*\)', 'comma before )'),
            (r'\(\s*,', 'comma after ('), (r',\s*,', 'double comma'), (r'\bSELECT\s*,', 'comma after SELECT'),
            (r'\b(WHERE|AND|OR)\s+(AND|OR)\b', 'doubled AND/OR'), (r'\b(AND|OR)\s*(\)|$|\bORDER\b|\bGROUP\b|;)', 'dangling AND/OR'),
            (r'\bWHERE\s*(\)|$|;)', 'empty WHERE'), (r'\b(FROM|WHERE|SELECT|AND|THEN|ELSE)\s+\1\b', 'doubled keyword'),
            (r'(?<![<>!:=])=\s*=', '= ='), (r'\bIS\s+NOT\s*$', 'dangling IS NOT'), (r';\s*;', 'empty statement ;;')]
    for p, msg in pats:
        m = re.search(p, s, re.I | re.M)
        if m: errs.append('%s: ...%s...' % (msg, s[max(0, m.start()-40):m.end()+10].replace('\n', ' ')))
    for lst in select_lists(s):
        errs += check_select_list(lst)
    if kind == 'plsql':
        up = re.sub(r'\bEND\s+(IF|LOOP|CASE)\b', lambda m: 'END_' + m.group(1), s.upper())
        b = len(re.findall(r'\bBEGIN\b', up)) + len(re.findall(r'\bCASE\b', up)) - len(re.findall(r'\bEND_CASE\b', up)) * 0
        e = len(re.findall(r'\bEND\b', up))
        cases = len(re.findall(r'\bCASE\b', up))
        if len(re.findall(r'\bBEGIN\b', up)) + cases - len(re.findall(r'\bEND_CASE\b', up)) != e + len(re.findall(r'\bEND_CASE\b', up)) * 0 \
           and len(re.findall(r'\bBEGIN\b', up)) + cases != e + len(re.findall(r'\bEND_CASE\b', up)):
            errs.append('BEGIN/CASE vs END count mismatch (%d BEGIN, %d CASE, %d END, %d END CASE)' % (
                len(re.findall(r'\bBEGIN\b', up)), cases, e, len(re.findall(r'\bEND_CASE\b', up))))
        if len(re.findall(r'\bIF\b', up)) - len(re.findall(r'\bEND_IF\b', up)) * 2 != 0 and \
           len(re.findall(r'(?<!END_)\bIF\b', up)) != len(re.findall(r'\bEND_IF\b', up)):
            errs.append('IF vs END IF count mismatch (%d IF, %d END IF)' % (len(re.findall(r'(?<!END_)\bIF\b', up)), len(re.findall(r'\bEND_IF\b', up))))
        if len(re.findall(r'(?<!END_)\bLOOP\b', up)) != len(re.findall(r'\bEND_LOOP\b', up)):
            errs.append('LOOP vs END LOOP count mismatch')
        m = re.search(r'[A-Za-z0-9_)\']\s*\n\s*(END|ELSE|ELSIF|EXCEPTION)\b', s)
        if m and not re.search(r'\b(THEN|ELSE|LOOP|BEGIN|IS|AS|DECLARE)\s*$', s[:m.start()+1].rstrip()[-12:], re.I):
            errs.append('possible missing ; before %s: ...%s' % (m.group(1), s[max(0, m.start()-50):m.end()].replace('\n', ' ')))
    return errs

def kind_of(attr, code, block):
    st = code.lstrip().upper()
    while st.startswith('--'):
        st = st.split('\n', 1)[1].lstrip() if '\n' in st else ''
    if re.match(r'(SELECT|WITH)\b', st): return 'sql'
    if re.match(r'(BEGIN|DECLARE)\b', st) or attr in ('p_process_sql_clob', 'p_function_body', 'p_plsql_code'): return 'plsql'
    if re.search(r"p_(source_type|query_type|validation_type|process_type|condition_type)=>'(PLSQL|FUNCTION|NATIVE_PLSQL|PLSQL_EXPRESSION)", block) and ';' in code:
        return 'plsql'
    return None



def check(text, known_items=None):
    comp_at = [(m.start(), m.group(1)) for m in re.finditer(r"wwv_flow_api\.(create_[a-z_]+)\(", text)]
    ck = [s for s, _ in comp_at]
    page_at = [(m.start(), m.group(1)) for m in re.finditer(r"wwv_flow_api\.create_page\(\s*p_id=>(\d+)", text)]
    pk = [s for s, _ in page_at]
    items = set(re.findall(r"p_name=>'(P\d+_[A-Z0-9_$#]+)'", text)) | set(known_items or ())
    problems = []
    for m in VAL.finditer(text):
        attr = m.group(1)
        if attr not in SQL_ATTRS:
            continue
        i = bisect.bisect_right(ck, m.start()) - 1
        block = text[comp_at[i][0]:comp_at[i][0] + 6000] if i >= 0 else ''
        if re.search(r"p_action=>'NATIVE_JAVASCRIPT_CODE'", block[:800]):
            continue
        code = value(m.group(2))
        k = kind_of(attr, code, block)
        if not k:
            continue
        errs = check_code(code, k)
        if known_items is not None:
            s, _ = strip(code)
            errs += ['bind :%s - no such page item' % b for b in sorted(set(re.findall(r':(P\d+_[A-Z0-9_$#]+)', (s or '').upper())))
                     if b not in items]
        if errs:
            j = bisect.bisect_right(pk, m.start()) - 1
            nm = re.search(r"p_(?:name|plug_name|region_name|process_name|validation_name|lov_name)=>'([^']*)'", block)
            where = 'page %s %s %s %s' % (page_at[j][1] if j >= 0 else 'shared', comp_at[i][1] if i >= 0 else '?',
                                         nm.group(1) if nm else '', attr)
            problems += ['%s: %s (sql_syntax)' % (where, e) for e in errs]
    return problems


if __name__ == '__main__':
    import sys
    known = None
    if len(sys.argv) > 2:
        known = set(re.findall(r"p_name=>'(P\d+_[A-Z0-9_$#]+)'", open(sys.argv[2], encoding='utf-8', errors='replace').read()))
    found = check(open(sys.argv[1], encoding='utf-8', errors='replace').read(), known)
    print('\n'.join(found) or 'no problems')

