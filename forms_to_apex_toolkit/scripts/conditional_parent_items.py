"""No server-side condition on a page item that other components depend on (user rule 2026-12-09, SPSS8110 D2).

A page item with a Server-side Condition (p_display_when / p_display_when_type) that evaluates false is not
rendered. A Popup LOV / Select List / region that names it as a cascading parent, in Items to Submit or in its
LOV_APX call (P_X_ITEM => 'P<page>_X') then gets no value from the page: the list shows no rows (SPSS8110: port
hidden outside head office -> no manifest).

Standard: such an item is always rendered; it is hidden by a page-load DA (NATIVE_HIDE, client condition) so it keeps
its value and is submitted. check(text) returns the problems; used by gen_common selfcheck and build_full_app.
"""
import re

ITEM = re.compile(r"wwv_flow_api\.create_page_item\((.*?)\n\);", re.S)


def conditional_items(text):
    out = set()
    for m in ITEM.finditer(text):
        body = m.group(1)
        name = re.search(r"p_name=>'([^']+)'", body)
        if name and re.search(r"\n,p_display_when(?:_type)?=>", body):
            out.add(name.group(1))
    return out


def dependent_lists(text):
    names = set()
    for attr in ('p_lov_cascade_parent_items', 'p_ajax_items_to_submit'):
        for v in re.findall(r",%s=>'([^']*)'" % attr, text):
            names.update(x.strip() for x in v.split(',') if x.strip())
    for v in re.findall(r"_ITEM => ''([A-Z0-9_]+)''", text):
        names.add(v)
    return names


def check(text):
    bad = sorted(conditional_items(text) & dependent_lists(text))
    return ['item %s has a server-side condition but other components depend on it (cascade / Items to Submit / '
            'LOV_APX item): render it always and hide it with a page-load DA (conditional_parent_items.py)' % n
            for n in bad]
