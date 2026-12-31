import re,sys,collections
L=None;k=None;ev=[]
for l in open(sys.argv[1]+'.log',errors='replace'):
    m=re.match(r'#\d+ \(Trace\s+(\w+)\s+(\w+)\)\s+(\d+)/\$\w+,\s*(\d+)',l)
    if m: L=int(m[3]);k=m[2]; continue
    if l.startswith('.C:'): p=l.split(); ev.append((int(p[-1]),p[0][3:],L,k))
c=collections.Counter(); seq=[];bad=[]
f=None;prev=None
for t,a,l,k in ev:
    if k=='f2e8': f=(t,l); 
    if a=='ed0f':
        if prev:
            n=sum(1 for x in ev if 0) ; 
        c['off line %d'%l]+=1
        if f is None or (prev and f[0]<prev): bad.append((t,l))
        else: seq.append((t-f[0])//65)
        prev=t
    if a=='ed0c': c['setup line %d'%l]+=1
    if a=='ed1b': c['250 line %d'%l]+=1
    if a=='d001': pass
print(dict(c)); print('list late',len(bad),bad[:8],'lines to spare, smallest',sorted(seq)[:12])
fr=[t for t,a,l,k in ev if a in('ed1b','ed18')]; print('frames between line-250 interrupts',collections.Counter(round((b-a)/17095,1) for a,b in zip(fr,fr[1:])).most_common(5))
