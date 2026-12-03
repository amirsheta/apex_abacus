# -*- coding: utf-8 -*-
"""
region_display_selector.py - user rule 2026-12-02: a page with MORE THAN ONE detail block shows the details in a
Region Display Selector; only when the Forms XML has a tab canvas are they the tabs of a Tabs Container (CLAUDE.md 4c.3g).

Region Display Selector as the real 21.2 export f202604 (page DCLN2150), with "Show All" and the template Tabs Container
(user request 2026-12-02):
    create_page_plug(p_region_css_classes => 'cg-rds', p_plug_template => Tabs Container (11621923018393869712),
                     p_plug_source_type => 'NATIVE_DISPLAY_SELECTOR', p_attribute_01 => 'STANDARD' (Mode),
                     p_attribute_02 => 'Y' (Include Show All), p_attribute_03 => 'N' (Remember Last Selection))
    every detail region: p_include_in_reg_disp_sel_yn => 'Y'

check(text) -> list of problems, per page of a component export:
  data regions = NATIVE_FORM / NATIVE_IG / NATIVE_IR / NATIVE_SQL_REPORT plugs without a parent (a child of a Tabs
  Container has p_parent_plug_id and is exempt); the first one is the master block, the others are the details.
  2+ details -> the page needs a NATIVE_DISPLAY_SELECTOR region (Show All Y, template Tabs Container) and each detail
  p_include_in_reg_disp_sel_yn 'Y'.
"""
import re

DATA_TYPES = ('NATIVE_FORM', 'NATIVE_IG', 'NATIVE_IR', 'NATIVE_SQL_REPORT')
TABS_CONTAINER = '11621923018393869712'


def _plugs(page_text):
    out = []
    for chunk in page_text.split('wwv_flow_api.create_page_plug(')[1:]:
        c = chunk[:chunk.find('\n);')]
        m = re.search(r"p_plug_source_type=>'(\w+)'", c)
        name = re.search(r"p_region_name=>'([^']*)'", c)
        out.append(dict(type=m.group(1) if m else None, parent='p_parent_plug_id' in c, text=c,
                        rds="p_include_in_reg_disp_sel_yn=>'Y'" in c, name=name.group(1) if name else '?'))
    return out


def check(text):
    problems = []
    for page in re.split(r'\nprompt --application/pages/', text)[1:]:
        pid = page.split('\n', 1)[0]
        plugs = _plugs(page)
        data = [p for p in plugs if p['type'] in DATA_TYPES and not p['parent']]
        details = data[1:]
        if len(details) < 2:
            continue
        rds = [p for p in plugs if p['type'] == 'NATIVE_DISPLAY_SELECTOR']
        if not rds:
            problems.append('%s: %d detail regions without a Region Display Selector (user rule 2026-12-02)'
                            % (pid, len(details)))
        for p in rds:
            if "p_attribute_02=>'Y'" not in p['text']:
                problems.append('%s: Region Display Selector %s without Show All (p_attribute_02 Y)' % (pid, p['name']))
            if 'wwv_flow_api.id(%s)' % TABS_CONTAINER not in p['text']:
                problems.append('%s: Region Display Selector %s not on the template Tabs Container' % (pid, p['name']))
        for p in details:
            if not p['rds']:
                problems.append('%s: detail region %s not in the Region Display Selector '
                                '(p_include_in_reg_disp_sel_yn)' % (pid, p['name']))
    return problems
