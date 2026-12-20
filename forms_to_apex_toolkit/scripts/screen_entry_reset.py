# -*- coding: utf-8 -*-
"""
screen_entry_reset.py - the f345 application process SCREEN ENTRY RESET skips modal dialogs (user report 2026-12-03:
"in page SPSS3120 why is P0_PAGE_PK null").

f345 (Before Header, every page): when G_LAST_PAGE is not the page itself or its search page (<page>01), P0_PAGE_PK
and every item of the page are cleared; then G_LAST_PAGE := APP_PAGE_ID. A modal dialog opened by a form (the list
dialogs 9002-9014 of the functions, 212002-5, 221002-4 ...) is not of the caller's family, so opening it
  1. cleared P0_PAGE_PK of the caller (back on the form, the next submit / reload showed an empty record) and
  2. cleared the dialog's own parameters passed in its URL (the list showed no rows),
and G_LAST_PAGE := <dialog> made the caller reset itself on its next render.

Now a modal dialog belongs to the page that opened it: no reset, G_LAST_PAGE unchanged. A dialog still opens clean:
its URL clears its own cache (page_url / apex_page.get_url p_clear_cache => <dialog page>). The KEEP processes of
9001 / 212002 / 212003 stay harmless. apex/Reference/f345.sql itself stays unchanged (patched in build_full_app.py).
"""

import re

OLD = ("'begin',\n"
       "unistr('    -- \\0623\\0648\\0644 \\062F\\062E\\0648\\0644 \\0644\\0644\\0634\\0627\\0634\\0629")
NEW = ("'begin',\n"
       "'    -- a modal dialog (search page, list dialog of a function) belongs to the page that opened it: the open record',\n"
       "'    -- of the caller (P0_PAGE_PK), the parameters in the dialog URL and G_LAST_PAGE stay (scripts/screen_entry_reset.py)',\n"
       "'    -- the dialog pages are listed by the build (fill_dialog_pages): no APEX_APPLICATION_PAGES query on every page',\n"
       "'    if :APP_PAGE_ID in (/*DIALOG_PAGES*/) then',\n"
       "'        return;',\n"
       "'    end if;',\n"
       "unistr('    -- \\0623\\0648\\0644 \\062F\\062E\\0648\\0644 \\0644\\0644\\0634\\0627\\0634\\0629")
NAME = ",p_process_name=>'SCREEN ENTRY RESET'\n"
CALLER_OLD = "'                     and i.item_name     <> ''P'' || :APP_PAGE_ID || ''_MODULE_ID'')',\n"
CALLER_NEW = ("'                     and i.item_name     <> ''P'' || :APP_PAGE_ID || ''_MODULE_ID''',\n"
              "'                     -- a form opened by another form keeps the caller parameters of its URL; P0_PAGE_PK',\n"
              "'                     -- is still cleared (the key of the caller belongs to another table)',\n"
              "'                     and nvl(:REQUEST, ''-'') <> ''CALLER_PARAMETERS'')',\n")


def patch(ref):
    i = ref.index(NAME)
    j = ref.index('\n);\n', i)
    block = ref[i:j]
    if block.count(OLD) != 1:
        raise SystemExit('screen_entry_reset: SCREEN ENTRY RESET body of f345.sql not as expected')
    block = block.replace(OLD, NEW)
    # a form opened by another form with its caller parameters in the URL (Forms CALL_FORM + parameter list, request
    # CALLER_PARAMETERS) keeps them: the reset would empty them before the page's PARAMETERS ENTRY reads them
    # (user request 2026-12-14, SPSS7501 function DSP_CNTNR_XRAY_IMG -> SPSS7505)
    if block.count(CALLER_OLD) != 1:
        raise SystemExit('screen_entry_reset: SCREEN ENTRY RESET condition of f345.sql not as expected')
    block = block.replace(CALLER_OLD, CALLER_NEW)
    return ref[:i] + block + ref[j:]


def check(text):
    i = text.index(NAME)
    block = text[i:text.index('\n);\n', i)]
    errors = []
    if '/*DIALOG_PAGES*/' not in block and not re.search(r"'    if :APP_PAGE_ID in \([0-9, ]+\) then'", block):
        errors.append('SCREEN ENTRY RESET resets on modal dialogs (scripts/screen_entry_reset.py not applied)')
    if 'CALLER_PARAMETERS' not in block:
        errors.append('SCREEN ENTRY RESET clears the caller parameters of request CALLER_PARAMETERS (screen_entry_reset.py)')
    return errors


def fill_dialog_pages(out):
    """the merged export: /*DIALOG_PAGES*/ -> the ids of every modal page (p_page_mode MODAL), fixed at build time"""
    ids = []
    for m in re.finditer(r"create_page\(\n p_id=>(\d+)\n(.*?)\n\);", out, re.S):
        if "\n,p_page_mode=>'MODAL'" in m.group(2):
            ids.append(int(m.group(1)))
    if out.count('/*DIALOG_PAGES*/') != 1:
        raise SystemExit('screen_entry_reset: /*DIALOG_PAGES*/ not found exactly once in SCREEN ENTRY RESET')
    ids = sorted(set(ids)) or [-1]
    lines = []                                   # one export line per 12 ids (export lines stay short)
    for k in range(0, len(ids), 12):
        lines.append(', '.join(str(x) for x in ids[k:k + 12]))
    old = "'    if :APP_PAGE_ID in (/*DIALOG_PAGES*/) then',\n"
    if len(lines) == 1:
        new = "'    if :APP_PAGE_ID in (%s) then',\n" % lines[0]
    else:
        new = ("'    if :APP_PAGE_ID in (%s,',\n" % lines[0]
               + ''.join("'                        %s,',\n" % l for l in lines[1:-1])
               + "'                        %s) then',\n" % lines[-1])
    if old not in out:
        raise SystemExit('screen_entry_reset: the dialog test line is not as expected')
    return out.replace(old, new, 1), len(set(ids) - {-1})
