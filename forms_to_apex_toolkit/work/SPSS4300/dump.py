import sys, xml.etree.ElementTree as ET, html
ns={'f':'http://xmlns.oracle.com/Forms'}
fm=ET.parse(sys.argv[1]).getroot().find('f:FormModule',ns)
def U(s): return html.unescape(html.unescape(s or '')).replace('\r','')
out=open(sys.argv[2],'w')
for t in fm.findall('f:Trigger',ns): out.write(f"\n===== FORM.{t.get('Name')} =====\n{U(t.get('TriggerText'))}\n")
for b in fm.findall('f:Block',ns):
    for t in b.findall('f:Trigger',ns): out.write(f"\n===== {b.get('Name')}.{t.get('Name')} =====\n{U(t.get('TriggerText'))}\n")
    for it in b.findall('f:Item',ns):
        for t in it.findall('f:Trigger',ns): out.write(f"\n===== {b.get('Name')}.{it.get('Name')}.{t.get('Name')} =====\n{U(t.get('TriggerText'))}\n")
for p in fm.findall('f:ProgramUnit',ns): out.write(f"\n===== PU {p.get('Name')} =====\n{U(p.get('ProgramUnitText'))}\n")
