import re,sys,collections
PC,W=sys.argv[3:5]
f,lo=sys.argv[1],float(sys.argv[2])*1e6; p=None;ys=3;h=collections.Counter();e=None;h2=collections.Counter()
for l in open(f,errors='replace'):
    m=re.match(r'#\d+ .*?(?:store|exec) (\w+)\)\s+(\d+)/\$\w+,\s*(\d+)/',l)
    if m: p=m; continue
    m=re.match(r'\.C:(\w{4}).*?- A:(\w\w).*?SP:(\w\w).*?(\d+)\s*$',l)
    if m and p and int(m[4])>lo:
        ln,cy=int(p[2]),int(p[3])
        if m[1]==PC: e=(ln,cy)
        elif p[1]=='d011': ys=int(m[2],16)&7
        elif m[1]==W and e:
            L=e[0]; bad=lambda x:48<=x<=247 and x%8==ys
            h[(cy if 0 else e[1], 'L bad' if bad(L) else 'L+1 bad' if bad(L+1) else '-', ln-L, cy)]+=1; e=None
    p=None
for k,v in sorted(h.items(),key=lambda x:-x[1])[:36]: print(k,v,end='; ')
print()
