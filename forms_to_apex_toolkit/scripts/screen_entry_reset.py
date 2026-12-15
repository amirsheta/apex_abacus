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

OLD = ("'begin',\n"
       "unistr('    -- \\0623\\0648\\0644 \\062F\\062E\\0648\\0644 \\0644\\0644\\0634\\0627\\0634\\0629")
NEW = ("'    l_mode varchar2(30);',\n"
       "'begin',\n"
       "'    -- a modal dialog (search page, list dialog of a function) belongs to the page that opened it: the open record',\n"
       "'    -- of the caller (P0_PAGE_PK), the parameters in the dialog URL and G_LAST_PAGE stay (scripts/screen_entry_reset.py)',\n"
       "'    select max(p.page_mode) into l_mode',\n"
       "'      from apex_application_pages p',\n"
       "'     where p.application_id = :APP_ID',\n"
       "'       and p.page_id        = :APP_PAGE_ID;',\n"
       "'    if upper(l_mode) like ''%DIALOG%'' then',\n"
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
    return [] if "'    if upper(l_mode) like ''%DIALOG%'' then'," in text[i:text.index('\n);\n', i)] else \
        ['SCREEN ENTRY RESET resets on modal dialogs (scripts/screen_entry_reset.py not applied)'] + \
        ([] if "CALLER_PARAMETERS" in text[i:text.index('\n);\n', i)] else
         ['SCREEN ENTRY RESET clears the caller parameters of request CALLER_PARAMETERS (screen_entry_reset.py)'])
