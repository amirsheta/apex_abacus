# -*- coding: utf-8 -*-
"""cic_amsg_docs.py - replace filled-in English MSGGETTEXT defaults (APEX texts described in docs / spec builders) by the
CIC_AMSG Arabic text (scripts/cic_amsg.py). Templates with <p1> (quotes of the Forms code) are left as they are.
Usage: python3 -I scripts/cic_amsg_docs.py <file> ...   (prints the number of replacements per file)"""
import re, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cic_amsg
LBL = r"([^<>|`'\"\n]+?)"
RULES = [
    (re.compile(r"Cannot delete " + LBL + r" while dependent " + LBL + r" exists"), lambda m: cic_amsg.msg_get_text(5, '', m.group(1).strip(), m.group(2).strip())),
    (re.compile(r"Row exists already with same " + LBL + r"(?=\s*['\"`|)\n]|$)"), lambda m: cic_amsg.msg_get_text(6, '', m.group(1).strip())),
    (re.compile(r"This " + LBL + r" does not exist"), lambda m: cic_amsg.msg_get_text(13, '', m.group(1).strip())),
    (re.compile(r"More than one row in table " + LBL + r"(?=\s*['\"`|)\n]|$)"), lambda m: cic_amsg.msg_get_text(24, '', m.group(1).strip())),
    (re.compile(r"No row in table " + LBL + r"(?=\s*['\"`|)\n]|$)"), lambda m: cic_amsg.msg_get_text(3, '', m.group(1).strip())),
]
def fix(text):
    n = 0
    for rx, f in RULES:
        text, k = rx.subn(lambda m: m.group(0) if '<p' in m.group(0) else f(m), text)
        n += k
    return text, n
if __name__ == '__main__':
    for p in sys.argv[1:]:
        t = open(p, encoding='utf-8').read()
        new, n = fix(t)
        if new != t:
            open(p, 'w', encoding='utf-8', newline='\n').write(new)
        print(p, n if new != t else 0)
