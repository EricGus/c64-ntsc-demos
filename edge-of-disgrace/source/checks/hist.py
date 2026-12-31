import re,sys,collections
L=open(sys.argv[1],errors='replace').read().split('\n'); lo=float(sys.argv[2])*1e6; hi=float(sys.argv[3])*1e6; c=collections.defaultdict(collections.Counter)
for i,l in enumerate(L):
    k=re.search(r'\(Trace\s+exec (\w+)\)\s+(\d+)/\$\w+,\s+(\d+)/',l)
    if k and i+1<len(L) and L[i+1].startswith('.C'):
        m=re.match(r'\.C:(\w+).*?(\d+)$',L[i+1]); t=int(m[2])
        if lo<=t<hi: c[m[1]][int(k[2]),int(k[3])]+=1
for a in sorted(c): print(a,len(c[a]),c[a].most_common(5))
