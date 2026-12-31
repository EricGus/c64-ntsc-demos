import sys,st
from ev2 import ev
S=st.m('b5b.sym'); inv={v:'%04x'%k for k,v in S.items()}
v=[x for x in ev(sys.argv[1]) if x[6]>float(sys.argv[2])]
i=[k for k,x in enumerate(v) if inv.get(x[2])=='0d6a']
k=int(sys.argv[3]) if len(sys.argv)>3 else -2
print(len(i),v[i[k]][6])
print(' '.join('%s@%s=%s:%d/%d'%(x[1],inv.get(x[2],x[2]+'*'),x[5],x[3],x[4]) for x in v[i[k]:i[k+1] if k+1 else None]))
