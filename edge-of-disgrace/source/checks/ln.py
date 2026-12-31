"""ln.py LOG PC FROM TO [WHICH] : register writes line by line, around one execution of the store at PC (default: the middle one)"""
import sys
from rd import ev
n,pc,a,b=sys.argv[1],int(sys.argv[2],16),int(sys.argv[3]),int(sys.argv[4]); e=ev('q/%s.log'%n,0); t=[x[0] for x in e if x[3]==pc]
t0=t[int(len(t)*float(sys.argv[5]) if len(sys.argv)>5 else len(t)//2)]; L={}
for x in e:
    if t0-9000<x[0]<t0+17000 and a<=x[1]<=b: L.setdefault(x[1],[]).append('%d:%s=%s'%(x[2],x[4][-2:],x[5][:2] if x[4][:3]=='STA' else x[5].split('%s:'%x[4][2])[1][:2] if x[4][:3] in('STX','STY') else x[4][:3]))
last=None
for l in sorted(L):
    s=' '.join(L[l]); print(l,'same' if s==last else s); last=s
