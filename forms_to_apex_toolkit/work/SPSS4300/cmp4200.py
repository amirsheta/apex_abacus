import re
def load(p):
    t=open(p).read(); parts=re.split(r'\n===== (.+?) =====\n',t)[1:]
    return {h:re.sub(r'\s+',' ',b).strip() for h,b in zip(parts[::2],parts[1::2])}
a=load('code_dump.txt'); b=load('../SPSS4200/code_dump.txt')
c=load('../SPSS4140/code_dump.txt') if __import__('os').path.exists('../SPSS4140/code_dump.txt') else {}
bodies=set(b.values())|set(c.values())
o=open('biz_new.txt','w')
t=open('biz.txt').read(); parts=re.split(r'\n===== (.+?) =====\n',t)[1:]
n=0
for h,body in zip(parts[::2],parts[1::2]):
    if 'SAME AS' in h: continue
    k=re.sub(r'\s+',' ',body).strip()
    if k in bodies: continue
    n+=1; o.write(f"\n===== {h} =====\n{body}\n")
print(n)
