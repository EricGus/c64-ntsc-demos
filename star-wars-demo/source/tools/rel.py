import re,sys,collections
f,lo=sys.argv[1],float(sys.argv[2])*1e6; p=None;d12=None;h=collections.Counter()
for l in open(f,errors='replace'):
    m=re.match(r'#\d+ .*?store (\w+)\)\s+(\d+)/\$\w+,\s*(\d+)/',l)
    if m: p=m; continue
    m=re.match(r'\.C:(\w{4}).*?- A:(\w\w).*?(\d+)\s*$',l)
    if m and p and int(m[3])>lo:
        if m[1]in('80c8','8127','8307'): d12=int(m[2],16)
        if m[1]=='8077' and d12: h[(int(p[2])-d12-(1 if False else 0),int(p[3]),'bad' if d12%8==3 else 'bad+1' if (d12+1)%8==3 else '')]+=1
    p=None
for k,v in sorted(h.items(),key=lambda x:(x[0][0],x[0][1])): print(k,v,end='; ')
print()
