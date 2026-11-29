# -*- coding: utf-8 -*-
"""
lock_items.py - lock / unlock items without disabling them (user decision 2026-11-26).

No DA action Disable / Enable on items: a disabled field is not sent on submit, so its column is saved as NULL and
REQUIRED fails (Forms keeps the value of an item with ENABLED = false). An item is LOCKED instead: class
apex_disabled (f345 shows it with the read-only look) and tabindex="-1" (no keyboard focus) on the item, and
pointer-events:none on its field container (no click on the field, its LOV button or its date picker). The item
stays enabled, so its value is submitted; no "enable before submit" DA is needed.

Every DA action NATIVE_DISABLE / NATIVE_ENABLE on items becomes an Execute JavaScript Code action (one line,
CLAUDE.md 4c) on the same affected items:
  LOCK_JS    lock the affected items          UNLOCK_JS  unlock them
  fix(text)  converts the actions of one export (every generator calls it before writing)
  check(text) problems: an item Disable / Enable action is left
"""
import re

LOCK_JS = ('$(this.affectedElements).addClass("apex_disabled").attr("tabindex", "-1")'
           '.closest(".t-Form-fieldContainer").css("pointer-events", "none");')
UNLOCK_JS = ('$(this.affectedElements).removeClass("apex_disabled").removeAttr("tabindex")'
             '.closest(".t-Form-fieldContainer").css("pointer-events", "");')
ACTION = re.compile(r'(wwv_flow_api\.create_page_da_action\()(.*?)(\n\);)', re.S)


def _convert(body):
    m = re.search(r"\n,p_action=>'NATIVE_(DISABLE|ENABLE)'", body)
    if not m or "\n,p_affected_elements_type=>'ITEM'" not in body:
        return body
    js = LOCK_JS if m.group(1) == 'DISABLE' else UNLOCK_JS
    body = body.replace(m.group(0), "\n,p_action=>'NATIVE_JAVASCRIPT_CODE'")
    if re.search(r"\n,p_attribute_01=>", body):
        raise SystemExit('lock_items: Disable / Enable action with p_attribute_01: ' + body[:200])
    lines = body.split('\n')
    i = max(k for k, l in enumerate(lines) if l.startswith(',p_affected_elements=>'))
    lines.insert(i + 1, ",p_attribute_01=>'%s'" % js.replace("'", "''"))
    return '\n'.join(lines)


def fix(text):
    return ACTION.sub(lambda m: m.group(1) + _convert(m.group(2)) + m.group(3), text)


def check(text):
    problems = []
    for b in re.findall(r'wwv_flow_api\.create_page_da_action\((.*?)\n\);', text, re.S):
        if re.search(r"\n,p_action=>'NATIVE_(DISABLE|ENABLE)'", b) and "\n,p_affected_elements_type=>'ITEM'" in b:
            problems.append('DA action %s on items %s: disabled items are not submitted, use lock_items (class '
                            'apex_disabled + tabindex)' % (re.search(r"p_action=>'(\w+)'", b).group(1),
                                                            re.search(r"p_affected_elements=>'([^']*)'", b).group(1)))
    if "\n,p_name=>'ENABLE BEFORE SUBMIT'" in text:
        problems.append('DA ENABLE BEFORE SUBMIT is not needed any more (lock_items)')
    return problems
