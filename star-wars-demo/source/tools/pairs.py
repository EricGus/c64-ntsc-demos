import re,collections
fr=[];b=None;ln=collections.Counter();p=None
for l in open('w/z.log',errors='replace'):
    q=re.match(r'#\d+ .*?\)\s+(\d+)/\$\w+,',l)
    if q: p=int(q[1]); continue
    m=re.match(r'\.C:(\w{4}).*?- A:(\w\w).*?(\d+)\s*$',l)
    if not m or int(m[3])<205e6: continue
    if m[1]=='3f8f': b=m[2]; ln[p]+=1
    if m[1]=='3f94': fr.append((b,m[2]))
print(collections.Counter(fr),ln)
