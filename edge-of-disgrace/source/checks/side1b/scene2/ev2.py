import re,collections
def ev(f):
    h=None
    for l in open(f,errors='replace'):
        g=re.match(r'#(\d+) \(Trace +(\w+) (\w+)\) +(\d+)/\S+ +(\d+)',l)
        if g: h=g; continue
        if h and l.startswith('.C:'):
            r=re.search(r'A:(\w\w) X:(\w\w) Y:(\w\w)',l); yield h[2],h[3],l[3:7],int(h[4]),int(h[5]),r[1],int(l.split()[-1]); h=None
def show(f,hz,once=()):
    d=collections.defaultdict(list)
    for k,a,pc,ln,cy,A,c in ev(f+'.log'):
        d[pc].append((ln,cy,c))
    for pc in d:
        v=d[pc]; C=collections.Counter((l,c) for l,c,_ in v); L=[l for l,_,_ in v]; g=[b[2]-a[2] for a,b in zip(v,v[1:])]
        print(pc,len(v),'from %.2f to %.2f s'%(v[0][2]/hz,v[-1][2]/hz),'lines %d..%d'%(min(L),max(L)),'top',C.most_common(3),'max gap',max(g or [0]))
