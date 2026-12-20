# -*- coding: utf-8 -*-
"""
shared_package.py - the PL/SQL of the application processes that our build scripts add to f345 lives in ONE package
PER APPLICATION: SPSS 203530 -> LIB_APX_USR.SPSS_APP, IMPR 202530 -> LIB_APX_USR.IMPR_APP (user requests 2026-12-20: "move any
PL/SQL in shared components to a new package SPSS", then "anything of SPSS to package SPSS, of IMPR to package IMPR", renamed SPSS_APP / IMPR_APP).

How it works (called by build_full_app.py on the merged export of one application):
  1. the processes of PROCESSES are read back from the export (each script still writes its PL/SQL, so the scripts stay
     the single source: page_updated.py, form_version.py, date_formats.py, user_parameters.py, module_name.py,
     functions_drawer.py);
  2. each one becomes a procedure of the application's package: every bind :X becomes a parameter (IN when the code
     only reads it, IN OUT when it assigns it), qualified with the procedure name. Parameter names follow the project
     rule: page item P<page>_X -> P_X, application / built-in items keep their name (APP_ID, P_CURR_PORT_CD);
  3. the process keeps only the call, e.g. SPSS_APP.MODULE_NAME(APP_PAGE_ID => :APP_PAGE_ID, ...);
  4. the code is saved in registry/shared_package/<app>.json and plsql/<PKG>/<pkg>_spec.sql + _body.sql are written.

The packages are generated: never edit them by hand, change the script that writes the process and rebuild.
Recompile the package after every build that changes it (dates, versions, functions map), before importing the
application. Since 2026-12-20 (user request) the three processes of f345 itself (After Auth, SCREEN ENTRY RESET,
SET_THEME_STYLE) are in the package too; the authorizations of f345 stay inline. Shared LOVs already call LOV_APX.
"""
import datetime
import glob
import json
import os
import re

PACKAGES = {'203530': 'SPSS_APP', '202530': 'IMPR_APP'}   # application id -> its package (user requests 2026-12-20)
PACKAGE = None                                    # the package of the application being built
OWNER = 'LIB_APX_USR'
PROCESSES = ['PAGE LAST UPDATE', 'FORM VERSION', 'DATE FORMATS', 'USER PARAMETERS', 'MODULE NAME',
             'MODULE PARAMETERS', 'ADJ_FUNS',
             # the f345 processes too (user request 2026-12-20 "add 3 process also in related package")
             'After Auth', 'SET_THEME_STYLE']   # SCREEN ENTRY RESET removed 2026-12-20 (user request)
GRANTEES = ['LIB_USR', 'SECURITY_DEFAULT', 'SECURITY_PROD', 'CUSTOMS']
FORMAT = 2   # layout of the generated files (2: version block of CONSTANTs, 2026-12-20); raise it to rewrite them
SAME_APP_ITEMS = {'APP_ID', 'APP_PAGE_ID', 'APP_USER', 'APP_SESSION'}


def q(s):
    """PL/SQL literal of an export line; non-ASCII text as unistr (as App Builder exports it)"""
    s = s.replace("'", "''")
    if all(ord(c) < 128 for c in s):
        return "'%s'" % s
    return "unistr('%s')" % ''.join(c if ord(c) < 128 and c != '\\' else '\\%04X' % ord(c) for c in s)


def _unq(line):
    line = line.strip()
    if line.startswith('unistr('):
        body = line[len('unistr('):-1][1:-1].replace("''", "'")
        return re.sub(r'\\([0-9A-F]{4})', lambda m: chr(int(m.group(1), 16)), body)
    return line[1:-1].replace("''", "'")


def _split_lines(joined):
    """the quoted lines of wwv_flow_t_varchar2(...): split on the commas between literals, not inside them"""
    out, i, n = [], 0, len(joined)
    while i < n:
        while i < n and joined[i] in ' ,\n':
            i += 1
        if i >= n:
            break
        start = i
        if joined.startswith('unistr(', i):
            i += len('unistr(')
        i += 1                                   # opening quote
        while True:
            if joined[i] == "'" and i + 1 < n and joined[i + 1] == "'":
                i += 2
                continue
            if joined[i] == "'":
                i += 1
                break
            i += 1
        if joined.startswith('unistr(', start):
            i += 1                               # closing parenthesis
        out.append(joined[start:i])
    return out


PROC_RE = r"(,p_process_name=>'%s'\n,p_process_sql_clob=>wwv_flow_string\.join\(wwv_flow_t_varchar2\(\n)(.*?)(\)\)\n)"


def read_process(out, name):
    m = re.search(PROC_RE % re.escape(name), out, re.S)
    if not m:
        raise SystemExit('shared_package: application process %s not found' % name)
    return '\n'.join(_unq(l) for l in _split_lines(m.group(2)))


def _tokens(text):
    """(kind, text) with kind S = string literal, C = comment, X = code"""
    i, n, buf = 0, len(text), []
    while i < n:
        if text.startswith('--', i):
            j = text.find('\n', i)
            j = n if j < 0 else j
            buf.append(('C', text[i:j])); i = j
        elif text.startswith('/*', i):
            j = text.find('*/', i + 2)
            j = n if j < 0 else j + 2
            buf.append(('C', text[i:j])); i = j
        elif text[i] == "'":
            j = i + 1
            while j < n:
                if text[j] == "'" and j + 1 < n and text[j + 1] == "'":
                    j += 2
                elif text[j] == "'":
                    j += 1
                    break
                else:
                    j += 1
            buf.append(('S', text[i:j])); i = j
        else:
            j = i
            while j < n and text[j] != "'" and not text.startswith('--', j) and not text.startswith('/*', j):
                j += 1
            buf.append(('X', text[i:j])); i = j
    return buf


BIND = re.compile(r'(?<![\w$#:]):([A-Za-z][A-Za-z0-9_$#]*)')


def param_name(bind):
    m = re.match(r'^P\d+_(.+)$', bind)
    return 'P_' + m.group(1) if m else bind


def binds_of(text):
    """{bind: 'IN' | 'IN OUT'} in order of appearance"""
    code = ''.join(t for k, t in _tokens(text) if k == 'X')
    found = {}
    # targets of SELECT / FETCH ... INTO <binds> FROM | ; are assigned too (After Auth: SELECT ... INTO :P_CURR_PORT_CD)
    into = [(m.start(1), m.end(1)) for m in re.finditer(r'(?is)\bINTO\b(.*?)(?=\bFROM\b|;)', code)]
    for m in BIND.finditer(code):
        b = m.group(1).upper()
        found.setdefault(b, 'IN')
        if re.match(r'\s*:=', code[m.end():]) or any(a <= m.start() < z for a, z in into):
            found[b] = 'IN OUT'
    return found


NUMBER_BINDS = {'APP_ID', 'APP_PAGE_ID'}   # APEX numbers: compared with number literals (CASE ... WHEN 7504)


def _type(bind):
    return 'NUMBER' if bind in NUMBER_BINDS else 'VARCHAR2'


def proc_binds(text):
    """binds of the process (one application per package: no APP_ID dispatch)"""
    return binds_of(text)


def _ascii_literal(s):
    """a string literal with non-ASCII text as UNISTR('\\XXXX'), as the export had it: the package file compiles the
    same whatever NLS_LANG the client uses (After Auth DOCNAME, user request 2026-12-20)"""
    if all(ord(c) < 128 for c in s):
        return s
    body = s[1:-1]
    return "UNISTR('%s')" % ''.join(c if ord(c) < 128 and c != '\\' else '\\%04X' % ord(c) for c in body)


def to_procedure(text, proc, binds):
    """the process text as the body of PROCEDURE <proc> (every bind -> <proc>.<parameter>)"""
    code = ''.join(BIND.sub(lambda m: '%s.%s' % (proc, param_name(m.group(1).upper())), t) if k == 'X'
                   else _ascii_literal(t) if k == 'S' else t
                   for k, t in _tokens(text))
    stripped = code.strip()
    params = ',\n'.join('        %-26s %-6s %s' % (param_name(b), binds[b], _type(b)) for b in binds)
    head = '    PROCEDURE %s%s\n    IS\n' % (proc, ' (\n%s)' % params if params else '')
    if re.match(r'(?is)^declare\b', stripped):
        body = re.sub(r'(?is)^declare\b', '', stripped, 1)
        body = re.sub(r'(?is)\bend\s*;\s*$', 'END %s;' % proc, body.rstrip(), 1)
        return head + _indent(body.strip('\n'), 4).replace('    begin\n', '    begin\n', 1) + '\n'
    return head + '    BEGIN\n' + _indent(stripped, 8) + '\n    END %s;\n' % proc


def _indent(text, n):
    return '\n'.join((' ' * n + l) if l.strip() else '' for l in text.split('\n'))


def signature(proc, binds, end=';'):
    params = ',\n'.join('        %-26s %-6s %s' % (param_name(b), binds[b], _type(b)) for b in binds)
    return '    PROCEDURE %s%s%s' % (proc, ' (\n%s)' % params if params else '', end)


def call_text(proc, binds):
    args = ', '.join('%s => :%s' % (param_name(b), b) for b in binds)
    return '%s.%s%s;' % (PACKAGE, proc, '(%s)' % args if args else '')


def member_name(proc, binds):
    """procedure name; SET_<NAME> when a parameter has the procedure's own name (PAGE_LAST_UPDATE, FORM_VERSION): inside
    PROCEDURE X a parameter X hides the procedure, so X.X is PLS-00487 invalid reference to variable"""
    return 'SET_' + proc if proc in {param_name(b) for b in binds} else proc


def proc_name(process):
    return re.sub(r'\W+', '_', process.strip()).upper()


def patch(out, app_id, root):
    """export with each process reduced to its package call; writes the registry and the package files"""
    global PACKAGE
    if str(app_id) not in PACKAGES:
        raise SystemExit('shared_package: application %s has no package in PACKAGES' % app_id)
    PACKAGE = PACKAGES[str(app_id)]
    codes = {}
    for name in PROCESSES:
        text = read_process(out, name)
        proc = proc_name(name)
        binds = proc_binds(text)
        names = [param_name(b) for b in binds]
        if len(set(names)) != len(names):
            raise SystemExit('shared_package: %s: two binds give the same parameter name %s' % (name, names))
        codes[proc] = text
        m = re.search(PROC_RE % re.escape(name), out, re.S)
        out = out[:m.start(2)] + q(call_text(member_name(proc, binds), binds)) + out[m.end(2):]
    reg_dir = os.path.join(root, 'registry', 'shared_package')
    os.makedirs(reg_dir, exist_ok=True)
    with open(os.path.join(reg_dir, '%s.json' % app_id), 'w', encoding='utf-8') as f:
        json.dump(codes, f, ensure_ascii=False, indent=1, sort_keys=True)
    write_package(root, str(app_id))
    return out


def write_package(root, app_id):
    global PACKAGE
    PACKAGE = PACKAGES[app_id]
    apps = {app_id: json.load(open(os.path.join(root, 'registry', 'shared_package', '%s.json' % app_id), encoding='utf-8'))}
    low = PACKAGE.lower()
    spec_parts, body_parts, private = [], [], []
    for process in PROCESSES:
        base = proc_name(process)
        variants = {a: c[base] for a, c in apps.items() if base in c}
        all_binds = [proc_binds(t) for t in variants.values()]
        binds = all_binds[0]
        proc = member_name(base, binds)
        for b in all_binds[1:]:
            if list(b.items()) != list(binds.items()):
                raise SystemExit('shared_package: %s has other binds in another application: %s / %s'
                                 % (proc, list(binds.items()), list(b.items())))
        spec_parts.append('    -- Source: application process %s (APEX: the process calls this procedure)\n%s'
                          % (process if process != 'ADJ_FUNS' else 'ADJ_FUNS (On Demand)',
                             signature(proc, binds)))
        texts = set(variants.values())
        if len(texts) == 1:
            body_parts.append(to_procedure(texts.pop(), proc, binds))
            continue
        for a in sorted(variants):
            name = '%s_%s' % (proc, a)
            if len(name) > 30:
                raise SystemExit('shared_package: %s is longer than 30 bytes' % name)
            private.append(to_procedure(variants[a], name, binds))
        args = ', '.join('%s => %s.%s' % (param_name(b), proc, param_name(b)) for b in binds)
        disp = '\n'.join("            WHEN %s THEN %s_%s(%s);" % (a, proc, a, args) for a in sorted(variants))
        body_parts.append('%s\n    IS\n    BEGIN\n        CASE %s.APP_ID\n%s\n            ELSE RAISE_APPLICATION_ERROR('
                          "-20001, '%s.%s: application ' || %s.APP_ID || ' is not in this package (rebuild it)');\n"
                          '        END CASE;\n    END %s;\n'
                          % (signature(proc, binds, ''), proc, disp, PACKAGE, proc, proc, proc))
    today = datetime.date.today()
    pdir = os.path.join(root, 'plsql', PACKAGE)
    vfile = os.path.join(root, 'registry', 'shared_package', '%s.version' % PACKAGE)
    version = int(open(vfile).read().strip()) if os.path.exists(vfile) else 0
    content = ('\n'.join(spec_parts), '\n'.join(private), '\n'.join(body_parts), FORMAT)
    hfile = os.path.join(root, 'registry', 'shared_package', '%s.sha1' % PACKAGE)
    import hashlib
    digest = hashlib.sha1(repr(content).encode('utf-8')).hexdigest()
    old_digest = open(hfile).read().strip() if os.path.exists(hfile) else ''
    if digest == old_digest and os.path.exists(os.path.join(pdir, low + '_body.sql')):
        return                                           # same code: same version, files untouched
    # a changed package: keep the previous version under rollback/SPSS/v<nnn> (CLAUDE.md 6.2), raise the version
    if version and os.path.exists(os.path.join(pdir, low + '_body.sql')):
        rdir = os.path.join(root, 'rollback', PACKAGE, 'v%03d' % version)
        os.makedirs(rdir, exist_ok=True)
        for name in (low + '_spec.sql', low + '_body.sql'):
            with open(os.path.join(pdir, name), encoding='utf-8') as src, \
                    open(os.path.join(rdir, name), 'w', encoding='utf-8', newline='\n') as dst:
                dst.write(src.read())
    version += 1
    ver = '%03d' % version
    header = ('-- =============================================================================\n'
              '-- Package     : %s (PL/SQL of the build-script application processes of application %s)\n'
              '-- Author      : Claude Code (generated by scripts/shared_package.py, called by build_full_app.py,\n'
              '--               from registry/shared_package/<app>.json)\n'
              '-- Version     : %s (%s) - raised by the build whenever the generated code changes; the previous\n'
              '--               version is kept under rollback/%s/v<nnn>.\n'
              '--               DO NOT EDIT: change the script that writes the application process and rebuild.\n'
              '-- Purpose     : the application processes our build scripts add to f345 (user request 2026-12-20):\n'
              '--               %s. Each process only calls its procedure (f345 After Auth / SCREEN ENTRY RESET /\n'
              '--               SET_THEME_STYLE included, user request 2026-12-20).\n'
              '-- Parameters  : every bind of the process: IN when only read, IN OUT when assigned. Page item\n'
              '--               P<page>_X -> P_X, application / built-in items keep their name; qualified with the\n'
              '--               procedure name. Items whose name is built from the page (P<page>_MODULE_ID,\n'
              '--               P<page>_HERO_TITLE, module parameters) are read with V() and set with APEX_UTIL: the one\n'
              '--               exception to "no V()", as the processes did. Data of one application (page dates, form\n'
              '--               versions, the functions map) = private variant <PROCEDURE>_<APP_ID>, chosen by APP_ID.\n'
              '-- Owner       : %s; public synonym %s + EXECUTE grants at the end of the spec file.\n'
              '-- Rights      : AUTHID CURRENT_USER - the code runs as the APEX parsing schema (CUSTOMS), exactly as\n'
              '--               when it was inside the processes: same table names, same grants, and the APEX views\n'
              '--               (APEX_APPLICATION_PAGES / _PAGE_ITEMS / _ITEMS) show the rows of the workspace, which they\n'
              '--               would not for LIB_APX_USR (not a workspace schema). No new grants needed.\n'
              '-- Status      : NOT COMPILED.\n'
              '-- =============================================================================\n'
              'SET DEFINE OFF\n\n' % (PACKAGE, ', '.join(sorted(apps)), ver, today.isoformat(), PACKAGE,
                                    ', '.join(PROCESSES), OWNER, PACKAGE))
    # CONSTANT with static expressions only (no CHR, no function call): the package keeps no state, so the recompile
    # after a build does not raise ORA-04068 / ORA-04061 once on every pooled ORDS connection (review 2026-12-20)
    version_block = ("   V_PKG_VERSION       CONSTANT VARCHAR2 (100) := 'VERSION NO. IS:' || '%s';\n"
                     "   V_PKG_VERSION_QC    CONSTANT VARCHAR2 (100) := 'VERSION NO. IS:' || '%s';\n"
                     "   V_PKG_VERSION_DEV   CONSTANT VARCHAR2 (100) := 'VERSION NO. IS:' || '%s';\n"
                     '   FUNCTION PKG_VERSION\n      RETURN VARCHAR2;\n'
                     "   V_PACKAGE_NAME      CONSTANT VARCHAR2 (50) := '%s';\n"
                     "   V_LAST_MODIFY_DT    CONSTANT VARCHAR2 (10) := '%s';\n"
                     "   V_MODIFIED_BY       CONSTANT VARCHAR2 (50) := 'Claude Code';\n"
                     "   V_EOL               CONSTANT VARCHAR2 (1) := '\n';   -- a line feed literal: CHR (10) is not static\n"
                     '   V_INFO              CONSTANT VARCHAR2 (500)\n'
                     "      :=    'PACKAGE NAME :  '\n         || V_PACKAGE_NAME\n         || V_EOL\n"
                     '         || V_PKG_VERSION\n         || V_EOL\n'
                     "         || 'MODIFIED DATE : '\n         || V_LAST_MODIFY_DT\n         || V_EOL\n"
                     "         || 'MODIFIED BY : '\n         || V_MODIFIED_BY;\n"
                     % (ver, ver, ver, PACKAGE, today.strftime('%d-%m-%Y')))
    spec = (header + 'CREATE OR REPLACE PACKAGE %s.%s\n    AUTHID CURRENT_USER   -- runs as the APEX parsing schema, as the inline processes did\nAS\n%s\n%s\nEND %s;\n/\nSHOW ERRORS\n\n'
            % (OWNER, PACKAGE, version_block, '\n\n'.join(spec_parts), PACKAGE)
            + 'CREATE OR REPLACE PUBLIC SYNONYM %s FOR %s.%s;\n\n' % (PACKAGE, OWNER, PACKAGE)
            + ''.join('GRANT EXECUTE ON %s.%s TO %s;\n\n' % (OWNER, PACKAGE, g) for g in GRANTEES))
    body = (header + 'CREATE OR REPLACE PACKAGE BODY %s.%s AS\n\n' % (OWNER, PACKAGE)
            + ('    -- =========================================================================\n'
               '    -- per application variants (the code holds the data of the application pages)\n'
               '    -- =========================================================================\n'
               + '\n'.join(private) + '\n' if private else '')
            + '    -- =========================================================================\n'
              '    -- application processes\n'
              '    -- =========================================================================\n'
            + '\n'.join(body_parts)
            + '\n    -- =========================================================================\n'
              '    -- PACKAGE VERSION   (SELECT %s.PKG_VERSION FROM dual;)\n'
              '    -- =========================================================================\n'
              '    FUNCTION PKG_VERSION\n       RETURN VARCHAR2\n    IS\n    BEGIN\n       RETURN V_INFO;\n    END PKG_VERSION;\n'
              'END %s;\n/\nSHOW ERRORS\n' % (PACKAGE, PACKAGE))
    os.makedirs(pdir, exist_ok=True)
    for name, text in ((low + '_spec.sql', spec), (low + '_body.sql', body)):
        with open(os.path.join(pdir, name), 'w', encoding='utf-8', newline='\n') as f:
            f.write(text)
    with open(vfile, 'w') as f:
        f.write(str(version))
    with open(hfile, 'w') as f:
        f.write(digest)
