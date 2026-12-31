import re,sys
def ev(f):
    E=[]
    for l in open(f,errors='replace'):
        m=re.match(r'\.C:(02f4|0c03).*?(\d+)\s*$',l)
        if m: E.append((int(m[2]),m[1]))
    return sorted(set(E))
n,p=ev(sys.argv[1]),ev(sys.argv[2])
nl=[c for c,a in n if a=='02f4']; pl=[c for c,a in p if a=='02f4']
nm=[c for c,a in n if a=='0c03']; pm=[c for c,a in p if a=='0c03']
print(len(nl),len(pl))
for t in map(float,sys.argv[3:]):
    t*=1e6; i=max(k for k,c in enumerate(nl) if c<=t)
    k=sum(nl[i]<c<=t for c in nm); q=[c for c in pm if c>pl[i]]
    print(t/1e6,'load',i,'calls',k,'-> PAL',q[min(k,len(q)-1)]/1e6)
