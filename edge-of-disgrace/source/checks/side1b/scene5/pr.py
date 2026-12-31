"""pr.py PALLOG NTSCLOG SYM KIND NTH : one frame of each, side by side (first 34 and last 14 writes), KIND = original pc that must occur in the frame"""
import sys,re
from ev2 import ev
S={int(g[2],16):int(g[1],16) for l in open(sys.argv[3]) for g in [re.match(r'\s*L([0-9a-f]{4})\s*=\s*\$([0-9a-f]+)',l)] if g}
kind=int(sys.argv[4],16); nth=int(sys.argv[5])
def fr(f,m):
    c=None;n=0
    for k,r,pc,ln,cy,a,t in ev(f):
        p=int(pc,16); p=m.get(p,0) if m else p
        if p==0x6229:
            if c and any(x[0]==kind for x in c):
                n+=1
                if n==nth: return c
            c=[]
        if c is not None and p: c.append((p,r,ln,cy,a))
P,N=fr(sys.argv[1],None),fr(sys.argv[2],S); print(len(P),len(N))
f=lambda x:'%04x %s=%s %3d:%-2d'%(x[0],x[1],x[4],x[2],x[3])
def out(p,q): print('\n'.join(f(a)+'  | '+f(b) for a,b in zip(p,q)))
out(P[:34],N[:34]); print('...'); out(P[-14:],N[-14:])
if len(sys.argv)>6:
    q=int(sys.argv[6],16); i=next(i for i,x in enumerate(P) if x[0]==q); j=next(i for i,x in enumerate(N) if x[0]==q); print('around',sys.argv[6]); out(P[i-5:i+14],N[j-5:j+14])
