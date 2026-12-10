import re,sys
def q(name):
    x=open('forms/SPSS/reports/%s.xml'%name,encoding='utf-8',errors='replace').read()
    s=re.search(r'<select[^>]*>\s*<!\[CDATA\[(.*?)\]\]>',x,re.S).group(1)
    s=re.sub(r'[ \t]+',' ',s); s=re.sub(r'\n\s*\n+','\n',s); return x,s
x,s=q('SPSS8415'); open('work/SPSS8415/rdf_query.sql','w').write(s)
x2,s2=q('SPSS8412'); open('work/SPSS8415/rdf8412.sql','w').write(s2)
f=re.search(r'cf_cg\$g_det_gformula"[^>]*>\s*<textSource>\s*<!\[CDATA\[(.*?)\]\]>',x,re.S).group(1)
f2=re.search(r'cf_cg\$g_det_gformula"[^>]*>\s*<textSource>\s*<!\[CDATA\[(.*?)\]\]>',x2,re.S).group(1)
print('DETFORMULA same as 8412:', re.sub(r'\s+',' ',f)==re.sub(r'\s+',' ',f2))
print(re.sub(r'\s+',' ',f)[1400:])
fn=lambda y:set(re.findall(r'<function name="([^"]+)"',y))
print('fn only 8415',fn(x)-fn(x2),'only 8412',fn(x2)-fn(x))
