# timing of the writes in scene 8: s8t.py LOG FROM_M TO_M
import re,sys
from collections import defaultdict,Counter
D=defaultdict(Counter)
for op,ad,l,c,pc,t in re.findall(r'\(Trace +(\w+) (\w+)\) +(\d+)/\S+ +(\d+)/\S+\n\.C:(\w+) .*? (\d+)\n',open('q/%s.log'%sys.argv[1],errors='replace').read()):
    if float(sys.argv[2])<=int(t)/1e6<float(sys.argv[3]): D[ad,pc][int(l),int(c)]+=1
for k in sorted(D,key=lambda k:min(D[k])):
    v=D[k]; L=sorted({l for l,c in v}); C=sorted({c for l,c in v}); print('%s@%s n%d lines %s cycles %s'%(*k,sum(v.values()),L if len(L)<4 else '%d..%d (%d)'%(L[0],L[-1],len(L)),C))
