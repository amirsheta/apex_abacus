"""Rule 3n (user request 2026-12-13, SPSS7501 P7501_CLEARED_CNTNRS): the items of one row of a region never exceed the
12 columns of the APEX grid. APEX refuses to render an item placed past column 12 ("Component ... cannot be rendered as
the grid settings for this component are invalid"). A row starts at an item with Start New Row = Yes; the Column Span of
the visible items of the row (hidden items take no column) must add up to 12 or less.

check(text) -> list of problems (applied to every page by build_full_app.py, and in every generator self-check)."""
import re

_ITEM = re.compile(r'wwv_flow_api\.create_page_item\((.*?)\n\);', re.S)


def check(text):
    problems, rows = [], {}
    for m in _ITEM.finditer(text):
        b = m.group(1)
        name = re.search(r"p_name=>'([^']+)'", b)
        if not name or "'NATIVE_HIDDEN'" in b:
            continue
        plug = re.search(r"p_item_plug_id=>wwv_flow_api\.id\(([^)]+)\)", b)
        span = re.search(r"p_colspan=>(\d+)", b)
        rows.setdefault(plug.group(1) if plug else '-', []).append(
            (name.group(1), "p_begin_on_new_line=>'NO'" not in b, int(span.group(1)) if span else 0))
    for items in rows.values():
        total = 0
        for name, new_row, span in items:
            total = span if new_row else total + span
            if total > 12:
                problems.append('%s: its row needs %d grid columns, more than 12 (start a new row or reduce Column Span; '
                                'rule 3n)' % (name, total))
    return problems
