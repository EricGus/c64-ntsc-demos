import re,sys
from collections import defaultdict
h=None;S=defaultdict(list)
for l in open(sys.argv[1],errors='replace'):
    m=re.match(r'#\d+ \(Trace\s+\w+ (\w+)\)\s+(\d+)/\$\w+,\s*(\d+)/',l)
    if m: h=(m[1],int(m[2])); continue
    if l.startswith('.C') and h: S[h[0]].append(h[1]); h=None
for k,v in S.items(): 
    v2=sorted(v); print(k,'n',len(v),'min',v2[0],'med',v2[len(v)//2],'max',v2[-1])
