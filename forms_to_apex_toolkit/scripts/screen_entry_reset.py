# -*- coding: utf-8 -*-
"""
screen_entry_reset.py - the f345 application process SCREEN ENTRY RESET is removed (user request 2026-12-20:
"remove process screen entry reset").

History: f345 (Before Header, every page) cleared P0_PAGE_PK and every item of the page when G_LAST_PAGE was not the
page itself or its search page (<page>01), then set G_LAST_PAGE := APP_PAGE_ID. Patched 2026-12-03 to skip modal
dialogs and 2026-12-14 to keep request CALLER_PARAMETERS. Now the process is not in the export at all (no condition
Never: a disabled component is not kept, see never_process.py).

The application item G_LAST_PAGE stays: the page processes "G_LAST_PAGE KEEP" (9001, 111002, 112502, 2120, 2210 ...)
and SUPPORT_ENTRY still write it; without the reset nobody reads it.

  remove(ref)   f345 text without the SCREEN ENTRY RESET process block (build_full_app.py)
  check(text)   error when the process is still in the export
"""

NAME = ",p_process_name=>'SCREEN ENTRY RESET'\n"
PROMPT = 'prompt --application/shared_components/logic/application_processes/screen_entry_reset\n'


def remove(ref):
    if ref.count(PROMPT) != 1 or ref.count(NAME) != 1:
        raise SystemExit('screen_entry_reset: SCREEN ENTRY RESET block of f345.sql not as expected')
    i = ref.index(PROMPT)
    end = '\nend;\n/\n'
    j = ref.index(end, i) + len(end)
    if NAME not in ref[i:j] or ref[i:j].count('create_flow_process(') != 1:
        raise SystemExit('screen_entry_reset: SCREEN ENTRY RESET block of f345.sql not as expected')
    return ref[:i] + ref[j:]


def check(text):
    if NAME in text or PROMPT in text:
        return ['SCREEN ENTRY RESET is still in the export (removed 2026-12-20, scripts/screen_entry_reset.py)']
    return []
