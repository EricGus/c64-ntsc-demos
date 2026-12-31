"""cmpl.py LOGP LOGN PCP PCN FROM TO : write cycles of every line, PAL against NTSC, over all frames; prints lines whose sets differ"""
import sys
from rd import ev
def g(n,pc,a,b):
    e=ev('q/%s.log'%n,0); t=[x[0] for x in e if x[3]==pc]; F=t[len(t)//4]; T=t[-3]; L={}
    for x in e:
        if F<x[0]<T and a<=x[1]<=b:
            r=x[4].split('$')[-1][-4:]; L.setdefault(x[1],{}).setdefault((x[4][:3],r),set()).add(x[2])
    return L
p=g(sys.argv[1],int(sys.argv[3],16),int(sys.argv[5]),int(sys.argv[6])); n=g(sys.argv[2],int(sys.argv[4],16),int(sys.argv[5]),int(sys.argv[6])); same=0
f=lambda d:' '.join('%s%s:%s'%(k[0][2],k[1][-2:] if k[1][:2]=='D0' else k[1],','.join(map(str,sorted(v)))) for k,v in sorted(d.items(),key=lambda z:min(z[1])))
for l in sorted(set(p)|set(n)):
    if p.get(l)==n.get(l): same+=1
    else: print(l,'P',f(p.get(l,{})),'| N',f(n.get(l,{})))
print('identical lines',same)
