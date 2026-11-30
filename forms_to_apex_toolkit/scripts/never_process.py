# -*- coding: utf-8 -*-
"""
never_process.py - no disabled page process (user request 2026-11-30).

The generators copied from AGR1100 the Before Header process 'New' (NULL;, condition Never): f345 session setup that
the application already does. A process that never runs is removed from every page.

fix(text)   -> export without any create_page_process whose condition is NEVER (with the comment line above it).
check(text) -> list of problems (empty = OK): a page process with condition NEVER.
"""
import re

_PROC = re.compile(r"(?:--[^\n]*\n)?wwv_flow_api\.create_page_process\(\n(?:[^\n]*\n)*?\);\n")


def _never(block):
    return "\n,p_process_when_type=>'NEVER'\n" in block


def fix(text):
    return _PROC.sub(lambda m: '' if _never(m.group(0)) else m.group(0), text)


def check(text):
    return ['page process %s with condition Never (never_process.fix)'
            % re.search(r"p_process_name=>'([^']*)'", m.group(0)).group(1)
            for m in _PROC.finditer(text) if _never(m.group(0))]
