# lc.py LOG [MINCYC]: line/cycle histogram per traced address
import re,sys,collections
h=None;c=collections.defaultdict(collections.Counter);mn=int(sys.argv[2]) if len(sys.argv)>2 else 0
for l in open(sys.argv[1],errors='replace'):
    m=re.match(r'#\d+ \(Trace\s+\w+ (\w+)\)\s+(\d+)/\$\w+,\s*(\d+)/',l)
    if m: h=(m[1],int(m[2]),int(m[3]));continue
    m=re.match(r'\.C:(\w+).*?(\d+)\s*$',l)
    if m and h:
        if int(m[2])>=mn: c[h[0]][h[1:]]+=1
        h=None
for a in sorted(c):
    L=sorted({k[0] for k in c[a]}); C=collections.Counter()
    for k,v in c[a].items(): C[k[1]]+=v
    print(a,'n',sum(C.values()),'lines',len(L),L[:3],L[-3:],'cycles',C.most_common(6))
