"""cw.py PALLOG NTSCLOG SYM STARTPC FIRSTPC : writes of frames with the same box position, NTSC against PAL.
STARTPC = original address of a write that starts each frame; frames are paired by the lines of their colour writes"""
import sys,re,collections
from ev2 import ev
S={int(g[2],16):int(g[1],16) for l in open(sys.argv[3]) for g in [re.match(r'\s*L([0-9a-f]{4})\s*=\s*\$([0-9a-f]+)',l)] if g}
start=int(sys.argv[4],16); lo,hi=int(sys.argv[5],16),int(sys.argv[6],16)
def frames(f,m):
    F=[];c=None
    for k,r,pc,ln,cy,a,t in ev(f):
        if k!='store': continue
        p=int(pc,16); p=m.get(p,None) if m else p
        if p is None or not lo<=p<hi: continue
        if p==start: c=[]; F.append((t,c))
        if c is not None: c.append((p,r,ln,cy,a))
    return F
P=frames(sys.argv[1],None); N=frames(sys.argv[2],S)
print('frames',len(P),len(N))
key=lambda c: tuple((p,ln) for p,r,ln,cy,a in c if r=='d020')
D={}
for t,c in P: D.setdefault(key(c),c)
A=collections.defaultdict(collections.Counter); hit=0; ln2=collections.Counter()
for t,c in N:
    q=D.get(key(c))
    if not q: continue
    hit+=1
    i=0
    if len(q)!=len(c): ln2[(len(q),len(c))]+=1
    for x,y in zip(q,c):
        if x[0]!=y[0]: ln2['order']+=1; break
        A[(y[0],y[1])][(y[2]-x[2],x[3],y[3])]+=1
print('paired',hit,'odd',dict(ln2))
for k in sorted(A): print('%04x %s'%k,' '.join('%+d:%d>%d x%d'%(a+(n,)) for a,n in A[k].most_common(7)))
