import sys,collections
from ev2 import ev
from sy import sy
wo,w2,wx=sy('b5b.sym','work','work2','wx')
v=[x for x in ev(sys.argv[1]) if x[6]>160e6]
f=u=d=c=0; st=None; m=None; E=[]
for x in v:
    if x[1]=='9f3d': m=x[5]
    elif x[2]==wo: st=x
    elif x[2]==w2: d+=1; c+=(m=='05' and st is not None); st=None
    elif x[2]==wx:
        E.append(x[3] if x[3]<100 else x[3]-263)
        if st:
            if m=='05': f+=1
            else: u+=1; print('empty at',x[6])
            st=None
print('drawn',d,'frozen',f,'caught up in pause',c,'other',u,'latest end of work: line',max(E),collections.Counter(E).most_common(3))
print([(x[1],x[3],x[5],x[6]) for x in v if x[1]=='000e' or x[2] in('0a03','a000')][-14:])
