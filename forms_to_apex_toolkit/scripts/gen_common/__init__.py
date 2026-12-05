"""Shared code of the SPSS page generators (2026-12-05).

A generator defines its form constants (FORM, PG, PI, SHARED_BASE, TITLE, DATE / STAMP), then
    gen_common.load(globals(), 'head')   # ROOT, check modules, PKG / OUT / exports, f345 template ids, constants
defines its form data (LOVS, MESSAGES, items, columns, PROCESSES, DAS ...), then
    gen_common.load(globals(), 'body')   # wwv_flow_api writers, shared_components, selfcheck
and keeps only its page builders (header, main_page, search page, gen).

The parts are executed in the generator's own namespace (not imported), so the functions read the generator's
globals exactly as before the split. Change a part only with a byte-compare of every generator that loads it.
"""
import os

_DIR = os.path.dirname(os.path.abspath(__file__))


def load(namespace, part):
    path = os.path.join(_DIR, part + '.py')
    with open(path, encoding='utf-8') as f:
        exec(compile(f.read(), path, 'exec'), namespace)
