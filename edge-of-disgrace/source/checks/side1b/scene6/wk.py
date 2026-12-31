import sys,re
from ev2 import ev
S={}
for l in open('b6b.sym'):
    p=l.split()
    if len(p)>2 and p[0] in('draw','wl','we','flip','wx','irq2'): S['%04x'%int(p[2][1:],16)]=p[0]
S.update({'0da9':'irq','1960':'spr','0a00':'start','0a84':'end?'})
E=[(S[x[1]],x[6],x[3]) for x in ev(sys.argv[1]) if x[0]=='exec']
t0=[c for n,c,l in E if n=='start'][-1]; E=[x for x in E if x[1]>=t0]
f=-1; fl=[];dr=[];irq=[]
d0=None; T=[]; last=None
for n,c,l in E:
    if n=='irq': irq.append(c)
    if n=='flip': fl.append(c)
    if n=='draw': dr.append(c)
import bisect
gaps=[round((b-a)/17095) for a,b in zip(fl,fl[1:])]
import collections
print('irqs',len(irq),'flips',len(fl),'draws',len(dr),'gaps in frames',collections.Counter(gaps))
# pattern: 1,1,1,1,2 repeating
bad=[]; k=0
for i,g in enumerate(gaps):
    if g==2:
        if k!=4 and i>5: bad.append((round(fl[i]/1e6,2),k))
        k=0
    elif g==1: k+=1
    else: bad.append((round(fl[i]/1e6,2),'gap',g)); k=0
print('uneven places',len(bad),bad[:30])
# end of worker relative to the flip that frees the buffer
we=[c for n,c,l in E if n=='we']; idle=0
print('worker finished',len(we)); 
for a in range(194,240,2):
    w=[c for c in we if a<=c/1e6<a+2]; d=[c-irq[bisect.bisect(irq,c)-1] for c in dr if a<=c/1e6<a+2]
    if d: print(a,'draw starts at max',max(d),'worker ends',len(w),end=' | ')
