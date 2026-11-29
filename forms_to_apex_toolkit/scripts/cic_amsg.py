# -*- coding: utf-8 -*-
"""
cic_amsg.py - texts of Des$Form_errors.MSGGETTEXT (Designer generated code) as the forms really show them
(user review 2026-11-29).

In every converted form Des$Form_errors comes from the attached library CIC_AMSG (forms/COMMON/libraries/CIC_AMSG.pld;
OFGMES only has the English CG$MESSAGE, not Des$Form_errors). Its MsgGetText(p_MsgNo, p_DfltText, p1 .. p4) does NOT
use the English default text when p_MsgNo != 0: Des$Message.get_message -> mess_list(p_MsgNo) gives the Arabic template
with %s place holders, split_string puts p1 .. p4 into them (an unknown number gives NULL). So
    MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'البواخر', 'مانفيست الباخرة')
shows  'لا يمكن حذف  البواخر طالما أن التابع مانفيست الباخرة موجود'  (two spaces after حذف, as in the library).
Des$Form_errors.PUSH(.., 'E') adds 'خطأ : ' in the Forms alert; the APEX notification has no prefix (all converted forms).

  MESSAGES                    {number: Arabic template} read from CIC_AMSG.pld
  msg_get_text(no, default, *p)  the text Forms shows (MsgGetText + get_message + split_string)
  template(no)                the Arabic template with <p1>, <p2> ... for FORMS_APX.CG_MESSAGE / REPLACE calls
  ENGLISH                     {English Designer default: message number}
  fix_code(text)              PL/SQL text with every English default literal on a code line replaced by template(no)
  check(text, sql=True)       English defaults left on code lines (sql) or anywhere (export / Text Message text)
"""
import os, re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIBRARY = os.path.join(ROOT, 'forms', 'COMMON', 'libraries', 'CIC_AMSG.pld')


def _messages():
    text = open(LIBRARY, 'rb').read().decode('cp1256')
    body = text[text.index('procedure mess_list\n('):]
    out = {}
    for no, s in re.findall(r"msgno\s*=\s*'\s*(\d+)'\)\s*then\s*\n\s*str := '((?:[^']|'')*)';", body):
        out[int(no)] = s.replace("''", "'")
    return out


MESSAGES = _messages()

# English defaults of the Designer generator (the p_DfltText of the generated calls) -> message number
ENGLISH = {
    'No row in table <p1>': 3,
    'Cannot update <p1> while dependent <p2> exists': 4,
    'Cannot delete <p1> while dependent <p2> exists': 5,
    'Row exists already with same <p1>': 6,
    'Invalid value for <p1>': 10,
    'This <p1> does not exist': 13,
    'More than one row in table <p1>': 24,
    '<p1> must be entered': 78,
}


def msg_get_text(no, default, *params):
    """Des$Form_errors.MsgGetText of CIC_AMSG"""
    p = [x if x else None for x in params] + [None] * 4
    if no != 0:
        msg = MESSAGES.get(no)
        count = 4
        for i in (3, 2, 1, 0):
            if not p[i]:
                count = i
        if count and msg is not None:
            parts, tmp = [], msg
            for i in range(count):
                j = tmp.find('%s')
                s = tmp[:j] if j >= 0 else ''
                parts.append(s)
                tmp = tmp[len(s + '%s'):]
            msg = ''.join(parts[i] + p[i] for i in range(count)) + tmp
        text = msg
    else:
        text = default
    if text is None:
        return None
    for i, v in enumerate(p[:4], 1):
        text = text.replace('<p%d>' % i, v or '')
    return text


def template(no):
    """Arabic template with <p1>, <p2> ... in the %s places (same result as split_string)"""
    t, i = MESSAGES[no], 0
    while '%s' in t:
        i += 1
        t = t.replace('%s', '<p%d>' % i, 1)
    return t


def fix_code(text):
    out = []
    for line in text.split('\n'):
        code, sep, comment = line.partition('--')
        for english, no in ENGLISH.items():
            code = code.replace("'%s'" % english, "'%s'" % template(no))
        out.append(code + sep + comment)
    return '\n'.join(out)


_PATTERN = re.compile('|'.join(re.escape(e).replace(re.escape('<p1>'), '.+?').replace(re.escape('<p2>'), '.+?')
                               for e in ENGLISH))


def check(text, sql=True):
    problems = []
    for n, line in enumerate(text.split('\n'), 1):
        code = line.split('--')[0] if sql else line
        m = _PATTERN.search(code)
        if m:
            problems.append('line %d: English MSGGETTEXT default "%s" - use the CIC_AMSG text (scripts/cic_amsg.py)'
                            % (n, m.group(0)[:70]))
    return problems


def _unistr(s):
    return re.sub(r"unistr\('((?:[^']|'')*)'\)",
                  lambda m: re.sub(r'\\([0-9A-F]{4})', lambda k: chr(int(k.group(1), 16)), m.group(1)), s)


def check_export(text):
    """Text Messages (create_message) of an APEX export that still carry an English MSGGETTEXT default"""
    problems = []
    for block in text.split('wwv_flow_api.create_message(')[1:]:
        block = block[:block.find('\n);')]
        name = re.search(r"p_name=>'([^']+)'", block).group(1)
        value = _unistr(re.search(r"\n,p_message_text=>(.*)", block).group(1))
        if _PATTERN.search(value):
            problems.append('Text Message %s: English MSGGETTEXT default - use the CIC_AMSG text (scripts/cic_amsg.py)' % name)
    return problems


if __name__ == '__main__':
    import sys
    sys.stdout.reconfigure(encoding='utf-8')
    for no in sorted(MESSAGES):
        print(no, MESSAGES[no])
