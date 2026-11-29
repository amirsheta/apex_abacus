# -*- coding: utf-8 -*-
"""
readonly_text.py - database items are never Display Only (user request 2026-11-26).

A Display Only item is not sent on submit (Send On Page Submit = No), so the Form region DML, the processes and the
REQUIRED validations get NULL for its column ("data not sent to server and sent null"). Every Display Only item whose
source is a table column (REGION_SOURCE_COLUMN / DB_COLUMN) becomes a Text Field with the HTML attributes
readonly tabindex="-1" (the project pattern of IMPR1140, memory display-only-send-on-submit): the browser sends a
readonly field, the user cannot type in it or tab to it, and the f345 theme CSS shows input[readonly] as read-only.
Not APEX "Read Only = Always": APEX does not take such an item's posted value, so a value a FOS DA set is lost.

Exception: a Display Only item that shows an LOV meaning (Based On = LOV, p_attribute_02 'LOV') would show the code
as a Text Field. It stays Display Only with Send On Page Submit = Yes (p_attribute_01 'Y'): allowed only because no DA
writes it (the check below), otherwise the checksum raises a session state protection violation.

  fix(text)     the export text with those items converted (every generator calls it before writing)
  check(text)   problems of one export file
"""
import re
import item_icons

READONLY = 'readonly tabindex="-1"'
TEXT_ATTRIBUTES = ["p_attribute_01=>'N'", "p_attribute_02=>'N'", "p_attribute_04=>'TEXT'", "p_attribute_05=>'BOTH'"]
ITEM = re.compile(r'(wwv_flow_api\.create_page_item\()(.*?)(\n\);)', re.S)


def _database_display_only(body):
    return ("p_display_as=>'NATIVE_DISPLAY_ONLY'" in body
            and re.search(r"\n,p_source_type=>'(REGION_SOURCE_COLUMN|DB_COLUMN)'", body))


def _returned_items(text):
    out = set()
    for b in re.findall(r'wwv_flow_api\.create_page_da_action\((.*?)\n\);', text, re.S):
        if 'PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE' in b:
            m = re.search(r"\n,p_attribute_03=>'([^']*)'", b)
            if m:
                out.update(m.group(1).split(','))
        elif re.search(r"p_action=>'NATIVE_(SET_VALUE|CLEAR)'", b):
            m = re.search(r"\n,p_affected_elements=>'([^']*)'", b)
            if m:
                out.update(m.group(1).split(','))
    return out


def _convert(body):
    name = re.search(r"\n,p_name=>'(\w+)'", body).group(1)
    lines = body.split('\n')
    if "\n,p_attribute_02=>'LOV'" in body:                       # LOV meaning: Display Only, sent on submit
        return '\n'.join(",p_attribute_01=>'Y'" if l == ",p_attribute_01=>'N'" else l for l in lines)
    out, tag_done = [], False
    for l in lines:
        if l == ",p_display_as=>'NATIVE_DISPLAY_ONLY'":
            out.append(",p_display_as=>'NATIVE_TEXT_FIELD'")
            if '\n,p_cSize=>' not in body:
                out.append(',p_cSize=>30')
        elif re.match(r",p_attribute_0\d=>", l):
            continue                                              # display-only attributes: replaced below
        elif l.startswith(',p_tag_attributes=>'):
            value = l[len(',p_tag_attributes=>'):]
            if READONLY.replace('"', '') not in value.replace('"', ''):
                value = (value[:-1] + ' ' + READONLY.replace("'", "''") + "'") if value.endswith("'") and not value.startswith('unistr') \
                    else value + "||' %s'" % READONLY
            out.append(',p_tag_attributes=>' + value)
            tag_done = True
        elif l.startswith(',p_item_comment=>'):
            if not tag_done:
                out.append(",p_tag_attributes=>'%s'" % READONLY)
                tag_done = True
            icon = item_icons.post_text(name, 'NATIVE_TEXT_FIELD')
            if icon and ',p_post_element_text=>' not in body:
                out.append(",p_post_element_text=>'%s'" % icon)
            out += [',' + a for a in TEXT_ATTRIBUTES]
            out.append(l)
        else:
            out.append(l)
    if not tag_done:                                              # no p_item_comment line
        icon = item_icons.post_text(name, 'NATIVE_TEXT_FIELD')
        out += [",p_tag_attributes=>'%s'" % READONLY] + ([",p_post_element_text=>'%s'" % icon] if icon else []) \
            + [',' + a for a in TEXT_ATTRIBUTES]
    return '\n'.join(out)


def fix(text):
    return ITEM.sub(lambda m: m.group(1) + (_convert(m.group(2)) if _database_display_only(m.group(2)) else m.group(2))
                    + m.group(3), text)


def check(text):
    problems = []
    returned = _returned_items(text)
    for b in re.findall(r'wwv_flow_api\.create_page_item\((.*?)\n\);', text, re.S):
        if not _database_display_only(b):
            continue
        name = re.search(r"\n,p_name=>'(\w+)'", b).group(1)
        if "\n,p_attribute_02=>'LOV'" not in b:
            problems.append('%s: database item shown as Display Only (not sent on submit; readonly_text.fix)' % name)
        elif "\n,p_attribute_01=>'Y'" not in b:
            problems.append('%s: Display Only LOV item of a column without Send On Page Submit' % name)
        elif name in returned:
            problems.append('%s: Display Only + Send On Page Submit but a DA sets it (checksum violation)' % name)
    # a Hidden item with Value Protected = Yes that a DA sets on the client (FOS Items to Return, Set Value, Clear)
    # fails the checksum at the next submit: "session state protection violation" (IMPR1110 / IMPR1130
    # P_LETTER_NBR after function F1, user report 2026-11-26)
    for b in re.findall(r'wwv_flow_api\.create_page_item\((.*?)\n\);', text, re.S):
        if "\n,p_display_as=>'NATIVE_HIDDEN'" in b and "\n,p_attribute_01=>'Y'" in b:
            name = re.search(r"\n,p_name=>'(\w+)'", b).group(1)
            if name in returned:
                problems.append('%s: Hidden + Value Protected but a DA sets it (protection violation at submit)' % name)
    return problems
