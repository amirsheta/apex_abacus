import re
x=open('forms/SPSS/reports/SPSS8415.xml','rb').read().decode('cp1256',errors='replace')
for g in re.finditer(r'<group name="([^"]+)"',x): print('GROUP',g.group(1))
for n in ['v_titformula','r_1formattrigger','r_2formattrigger','f_cntnr_mrkformattrigger','f_cntnr_plus_item_qtyformattri','f_date4_sec1_sec1_sec2formattr','v_port_name_sec1formattrigger']:
    m=re.search(r'<function name="%s"[^>]*>\s*<textSource>\s*<!\[CDATA\[(.*?)\]\]>'%re.escape(n),x,re.S)
    print('==',n, re.sub(r'\s+',' ',m.group(1)) if m else None)
m=re.search(r'name="P_MODULE_NAME"[^>]*',x); print(m.group(0)[:300])
i=x.find('<dataItem name="BL_SEQ22"'); 
for d in re.finditer(r'<group name="([^"]+)"(.*?)</group>',x,re.S): print(d.group(1), re.findall(r'<dataItem name="([^"]+)"',d.group(2)))
