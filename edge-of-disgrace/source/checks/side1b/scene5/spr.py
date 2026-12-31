import sys
from ev2 import ev
f,pc=sys.argv[1:3]; R={}; n=0; want=set(map(int,sys.argv[3:]))
for x in ev(f):
    if x[0]=='store': R[x[1]]=x[5]
    elif x[2]==pc:
        n+=1
        if n in want: print(n,' '.join('%s=%s'%(k[-2:] if k[0]=='d' else k,R[k]) for k in sorted(R)))
