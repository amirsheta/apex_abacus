# -*- coding: utf-8 -*-
"""
tabs_container.py - the child regions of a Tabs Container are in its slot "Tabs" (user request 2026-11-30).

The f345 region template Tabs Container (11621923018393869712, theme 42) has two slots: "Region Body" (placeholder
BODY, the default of a child region) and "Tabs" (placeholder SUB_REGIONS). Only a region in "Tabs" becomes a tab;
the real 21.2 export f202604 writes it as ,p_plug_display_point=>'SUB_REGIONS' after p_plug_display_sequence.

fix(text)   -> export in which every create_page_plug whose p_parent_plug_id is a Tabs Container region has
               p_plug_display_point=>'SUB_REGIONS'.
check(text) -> list of problems (empty = OK): a child region of a Tabs Container in another slot.
"""
import re

TABS_CONTAINER = '11621923018393869712'
_PLUG = re.compile(r"wwv_flow_api\.create_page_plug\(\n(?:[^\n]*\n)*?\);\n")
_ID = re.compile(r"^ p_id=>wwv_flow_api\.id\((\d+)\)$", re.M)
_PARENT = re.compile(r"^,p_parent_plug_id=>wwv_flow_api\.id\((\d+)\)$", re.M)
_POINT = re.compile(r"^,p_plug_display_point=>'[^']*'\n", re.M)
_SEQUENCE = re.compile(r"^,p_plug_display_sequence=>[^\n]*\n", re.M)


def _tabs(text):
    return {_ID.search(m.group(0)).group(1) for m in _PLUG.finditer(text)
            if "\n,p_plug_template=>wwv_flow_api.id(%s)\n" % TABS_CONTAINER in m.group(0)}


def _child(block, tabs):
    m = _PARENT.search(block)
    return m is not None and m.group(1) in tabs


def fix(text):
    tabs = _tabs(text)

    def one(m):
        b = m.group(0)
        if not _child(b, tabs) or "\n,p_plug_display_point=>'SUB_REGIONS'\n" in b:
            return b
        b = _POINT.sub('', b)
        s = _SEQUENCE.search(b)
        if s is None:
            raise ValueError('tabs_container: child region without p_plug_display_sequence')
        return b[:s.end()] + ",p_plug_display_point=>'SUB_REGIONS'\n" + b[s.end():]
    return _PLUG.sub(one, text)


def check(text):
    tabs = _tabs(text)
    return ['region %s: child of a Tabs Container outside the slot Tabs (tabs_container.fix)'
            % re.search(r"p_plug_name=>([^\n]*)", m.group(0)).group(1)
            for m in _PLUG.finditer(text)
            if _child(m.group(0), tabs) and "\n,p_plug_display_point=>'SUB_REGIONS'\n" not in m.group(0)]
