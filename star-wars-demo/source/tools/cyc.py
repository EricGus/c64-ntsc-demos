import re,sys,collections
f,lo,pc,reg=sys.argv[1],float(sys.argv[2])*1e6,sys.argv[3],sys.argv[4]; p=None;h=collections.Counter();d=collections.defaultdict(collections.Counter)
for l in open(f,errors='replace'):
    m=re.match(r'#\d+ .*?store (\w+)\)\s+(\d+)/\$\w+,\s*(\d+)/',l)
    if m: p=m; continue
    m=re.match(r'\.C:(\w{4}).*?(\d+)\s*$',l)
    if m and p and int(m[2])>lo and m[1]==pc: h[int(p[3])]+=1; d[int(p[2])][int(p[3])]+=1
    p=None
print(f,pc,sorted(h.items())); 
if len(sys.argv)>5: print({k:dict(v) for k,v in sorted(d.items())[:int(sys.argv[5])]})
