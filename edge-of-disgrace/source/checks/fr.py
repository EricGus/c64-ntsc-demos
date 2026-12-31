"""fr.py LOG FROM_M LINE0 LINE1 [TO_M] : one line per writing instruction: register, value(s), earliest..latest line/cycle, count"""
import sys,collections
from rd import ev
n,t,a,b=sys.argv[1],float(sys.argv[2])*1e6,int(sys.argv[3]),int(sys.argv[4]); T=float(sys.argv[5])*1e6 if len(sys.argv)>5 else 9e18; C={}
for x in ev('q/%s.log'%n,t):
    if a<=x[1]<=b and x[0]<T:
        k=(x[3],x[4][9:].strip(),x[1]); C.setdefault(k,[]).append((x[2],x[5][:2]))
r=sorted((min(v)[0]+k[2]*70,k,v) for k,v in C.items())
print(' | '.join('%d/%d%s %04x %s=%s x%d'%(k[2],min(v)[0],'' if min(v)[0]==max(v)[0] else '..%d'%max(v)[0],k[0],k[1],','.join(sorted({z[1] for z in v})[:3]),len(v)) for _,k,v in r))
