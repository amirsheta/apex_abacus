# -*- coding: utf-8 -*-
"""
search_page.py - a search page <main page>01 (name <FORM>_SEARCH) shows every row when the dialog opens and the
search text only narrows them (user requests 2026-11-26).

The search IG SQL has no WHERE :P<page>01_SEARCH IS NOT NULL gate; the text filter is optional
(:P<page>01_SEARCH IS NULL OR INSTR(...)). The search text keeps its session state (Per Session): without a reset the
next opening of the dialog would show only the rows of the old text, and page 0 opens the dialog with
apex_page.get_url(p_page => <page>01) without clearing the cache (f345 P0_SEARCH_URL, not changed: f345 shared
component). So every search page gets the Before Header process
  CLEAR SEARCH  -  Clear Session State, Clear Cache for Current Page (NATIVE_SESSION_STATE / CLEAR_CACHE_CURRENT_PAGE,
                   the same call as the f345 login page 9999 "Clear Page(s) Cache")
which empties P<page>01_SEARCH each time the dialog is rendered. An IG refresh (AJAX) does not render the page, so
the text typed for a search is kept while the user pages through the result.

Buttons (user request 2026-12-20): SEARCH stands right after the search criteria of its row and is stretched over its
own grid columns (t-Button--stretch); CLEAR is placed apart, at the end of the row (grid columns 11-12, the left end
in RTL), or at the end of a new row when the criteria leave less than 4 columns. Both get t-Button--padTop so they line
up with the input under its label (field template Optional - Above). Layout only: Template Options + Layout, no CSS.

fix(text)   -> export with the process added to every <FORM>_SEARCH page block that has none, and the SEARCH / CLEAR
               buttons laid out as above (idempotent).
check(text) -> list of problems (empty = OK): a search page without the process, with the IS NOT NULL gate, or
               without the optional filter :P<page>01_SEARCH IS NULL OR.
"""
import re

NAME = 'CLEAR SEARCH'
_PAGE = re.compile(r"(prompt --application/pages/page_(\d+)\nbegin\n)(.*?)(\nend;\n/\n)", re.S)


def _is_search(body):
    m = re.search(r"wwv_flow_api\.create_page\(.*?\n,p_name=>'([^']+)'", body, re.S)
    return bool(m) and m.group(1).upper().endswith('_SEARCH')


def _process(page):
    return '\n'.join([
        'wwv_flow_api.create_page_process(',
        ' p_id=>wwv_flow_api.id(%s07999990)' % page,
        ',p_process_sequence=>10',
        ",p_process_point=>'BEFORE_HEADER'",
        ",p_process_type=>'NATIVE_SESSION_STATE'",
        ",p_process_name=>'%s'" % NAME,
        ",p_attribute_01=>'CLEAR_CACHE_CURRENT_PAGE'",
        ",p_error_display_location=>'INLINE_IN_NOTIFICATION'",
        ",p_process_comment=>'Source: Forms Enter-Query (empty criteria on entry); clears P%s_SEARCH on every opening of "
        "the dialog, so it shows every row (user requests 2026-11-26, "
        "scripts/search_page.py)'" % page,
        ');'])


_BUTTON = re.compile(r"wwv_flow_api\.create_page_button\(\n.*?\n\);", re.S)
_ITEM = re.compile(r"wwv_flow_api\.create_page_item\((.*?)\n\);", re.S)
_OPTIONS = '#DEFAULT#:t-Button--iconLeft:t-Button--padTop'


def _button(body, name):
    for m in _BUTTON.finditer(body):
        if "p_button_name=>'%s'" % name in m.group(0):
            return m.group(0)
    return None


def _row_used(body, plug):
    """grid columns taken by the last row of visible items of the criteria region"""
    used = 0
    for m in _ITEM.finditer(body):
        b = m.group(1)
        if "'NATIVE_HIDDEN'" in b or 'p_item_plug_id=>wwv_flow_api.id(%s)' % plug not in b:
            continue
        span = re.search(r"p_colspan=>(\d+)", b)
        span = int(span.group(1)) if span else 12
        used = span if "p_begin_on_new_line=>'NO'" not in b else used + span
    return used


def _layout(btn, options, grid):
    btn = re.sub(r"\n,p_grid_[a-z_]+=>[^\n]*", '', btn)
    btn = re.sub(r",p_button_template_options=>'[^']*'", ",p_button_template_options=>'%s'" % options, btn)
    return btn.replace(",p_button_position=>'BODY'",
                       ",p_button_position=>'BODY'\n" + '\n'.join(',p_grid_%s=>%s' % kv for kv in grid))


# Two-row layout (user request 2026-12-21), pilot pages first; the other search pages follow once the user accepts it:
#   row 1:  search text (column automatic, span 6), alone
#   row 2:  SEARCH (new row, column + span automatic, stretched) | CLEAR (column 12)
CENTERED = {'510001'}


def _centered(body, page, search, clear):
    item = None
    for m in _ITEM.finditer(body):
        b = m.group(1)
        if "p_name=>'P%s_SEARCH'" % page in b:
            item = m.group(0)
        elif "'NATIVE_HIDDEN'" not in b and 'p_item_plug_id' in b:
            return None                   # other visible criteria: keep the row layout
    if not item:
        return None
    body = body.replace(item, re.sub(r"\n,p_grid_column=>\d+", '', item))
    body = body.replace(search, _layout(search, '#DEFAULT#:t-Button--iconLeft:t-Button--stretch', [('new_row', "'Y'")]))
    return body.replace(clear, _layout(clear, '#DEFAULT#:t-Button--iconLeft',
                                       [('new_row', "'N'"), ('new_column', "'Y'"), ('column', '12')]))


def _buttons(body, page=None):
    search, clear = _button(body, 'SEARCH'), _button(body, 'CLEAR')
    if not search or not clear or "p_button_position=>'BODY'" not in search + clear:
        return body
    if page in CENTERED:
        centered = _centered(body, page, search, clear)
        if centered:
            return centered
    plug = re.search(r"p_button_plug_id=>wwv_flow_api\.id\(([^)]+)\)", search).group(1)
    room = 12 - _row_used(body, plug)
    if room >= 4:                     # criteria | SEARCH (2, stretched) | ... | CLEAR (columns 11-12)
        s_grid = [('new_row', "'N'"), ('new_column', "'Y'"), ('column_span', '2')]
        c_grid = [('new_row', "'N'"), ('new_column', "'Y'"), ('column', '11'), ('column_span', '2')]
    elif room >= 2:                   # SEARCH fills the rest of the row, CLEAR at the end of the next row
        s_grid = [('new_row', "'N'"), ('new_column', "'Y'"), ('column_span', str(room))]
        c_grid = [('new_row', "'Y'"), ('column', '11'), ('column_span', '2')]
    else:                             # no room: SEARCH starts a new row, CLEAR at its end
        s_grid = [('new_row', "'Y'"), ('column_span', '2')]
        c_grid = [('new_row', "'N'"), ('new_column', "'Y'"), ('column', '11'), ('column_span', '2')]
    body = body.replace(search, _layout(search, _OPTIONS + ':t-Button--stretch', s_grid))
    return body.replace(clear, _layout(clear, _OPTIONS, c_grid))


def fix(text):
    def add(m):
        head, page, body, tail = m.groups()
        if not _is_search(body):
            return m.group(0)
        body = _buttons(body, page)
        if "p_process_name=>'%s'" % NAME not in body:
            body = body + '\n' + _process(page)
        return head + body + tail
    return _PAGE.sub(add, text)


def check(text):
    problems = []
    for m in _PAGE.finditer(text):
        page, body = m.group(2), m.group(3)
        if not _is_search(body):
            continue
        if "p_process_name=>'%s'" % NAME not in body:
            problems.append('search page %s without process %s (search_page.fix)' % (page, NAME))
        if ':P%s_SEARCH IS NOT NULL' % page in body:
            problems.append('search page %s: IG SQL with :P%s_SEARCH IS NOT NULL (no rows on opening)' % (page, page))
        if ':P%s_SEARCH IS NULL OR' % page not in body:
            problems.append('search page %s: search text filter not optional (:P%s_SEARCH IS NULL OR ...)' % (page, page))
        search, clear = _button(body, 'SEARCH'), _button(body, 'CLEAR')
        if search and 't-Button--stretch' not in search:
            problems.append('search page %s: button SEARCH not stretched (search_page.fix)' % page)
        if clear and page in CENTERED and 'p_grid_column=>12' not in clear:
            problems.append('search page %s: button CLEAR not in column 12 (search_page.fix)' % page)
        if clear and page not in CENTERED and 'p_grid_column=>11' not in clear:
            problems.append('search page %s: button CLEAR not at the end of the row (search_page.fix)' % page)
    return problems
