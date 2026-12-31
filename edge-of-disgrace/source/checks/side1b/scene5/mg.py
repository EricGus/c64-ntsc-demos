import re,sys
s=open('mf.py').read().replace('mfP.log','mfP2.log').replace('mfN.log',sys.argv[1]); s=s[:s.index('n=min(sp[0]')]
exec(s)
import collections
i,j=sp[-1],sn[-1]
n=min(len(P)-i,len(N)-j); b=0; F=[]
for k in range(n):
    x=[t for t in d(P[i+k][3],N[j+k][3]) if t[2:3]!=':' or t[:2] in('04','05','06','0b','0c','0d','12','13','14','17','18')]
    y=d(P[i+k][3],N[j+k][3])
    if y: b+=1; F.append((k,bool(x),N[j+k][0],y[:5]))
print('calls',n,'different',b,'notes/envelopes',sum(f[1] for f in F))
for f in F[:12]: print(f)
c=[c for c in N[j:] if c[0]>1]; print('few writes',sum(len(q[4])<12 for q in c),'late',sum(q[4][-1][0]>1200 and q[0]<160e6 for q in c))
