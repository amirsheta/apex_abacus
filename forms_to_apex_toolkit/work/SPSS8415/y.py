import re
x=open('forms/SPSS/reports/SPSS8415.xml','rb').read().decode('cp1256',errors='replace')
i=x.find('<layout'); L=x[i:]
for m in re.finditer(r'<(field|text|frame|repeatingFrame)\b([^>]*)>(.*?)(?=<(?:field|text|frame|repeatingFrame)\b|</frame>|</repeatingFrame>)',L,re.S):
    a=m.group(2); nm=re.search(r'name="([^"]*)"',a); src=re.search(r'source="([^"]*)"',a)
    g=re.search(r'<geometryInfo x="([^"]*)" y="([^"]*)"',m.group(3))
    s=''.join(re.findall(r'<!\[CDATA\[(.*?)\]\]>',m.group(3),re.S)).strip().replace('\n',' ')
    print(m.group(1)[:5], nm and nm.group(1), src and src.group(1), g and g.groups(), s[:120])
