# -*- coding: utf-8 -*-
"""
static_ids.py - no '$' in a Static ID (user report 2026-12-03 on SPSS2110: "tabs not work").

Generators named regions after the Forms canvases (CG$TAB_1, CG$M_TAB_1, CG$TAB_PAGE_n). A region template writes the
Static ID into the HTML id (f345 Tabs Container: id="#REGION_STATIC_ID#"), and the APEX widgets select elements by id;
'$' is not valid in a jQuery id selector, so the Tabs Container did not switch tabs. The real 21.2 export f202604 uses
D2210_TABS / D2210_TP1. The Forms name stays in the region comment; the Static ID replaces '$' by '_'
(CG$M_TAB_1 -> CG_M_TAB_1), confirmed working on SPSS2110 by the user.

  fix(text)    region (p_region_name) and column (p_static_id) Static IDs with '$' -> '_'
  check(text)  list of problems (empty = OK)
"""
import re

_ID = re.compile(r"(\n,p_(?:region_name|static_id)=>')([^']*\$[^']*)(')")


def fix(text):
    return _ID.sub(lambda m: m.group(1) + m.group(2).replace('$', '_') + m.group(3), text)


def check(text):
    return ["Static ID %s has '$' (not valid in an HTML / jQuery id; static_ids.fix)" % m.group(2) for m in _ID.finditer(text)]
