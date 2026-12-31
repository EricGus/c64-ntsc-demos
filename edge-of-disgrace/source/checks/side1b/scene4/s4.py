import sys,collections
from ev2 import ev
f,hz,fr=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
E=[x for x in ev(f+'.log')]; i=[k for k,x in enumerate(E) if x[2]=='0800'][-1]; j=next(k for k,x in enumerate(E) if k>i and x[2]=='f206'); E=E[i:j]
print(f,'from %.2f to %.2f s, frames %.1f'%(E[0][6]/hz,E[-1][6]/hz,(E[-1][6]-E[0][6])/fr),collections.Counter(x[2] for x in E if x[0]=='exec'))
for p in('082d','0949','0981','0aae','0ab3','0abc','0b0b'):
    v=[x for x in E if x[2]==p]; L=collections.Counter(x[3] for x in v); print(p,'lines',sorted(L.items())[:6],'...',sorted(L.items())[-8:])
