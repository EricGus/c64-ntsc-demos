import st,sys
from ev2 import ev
R={v:k for k,v in st.m('b5b.sym').items()}
def fr(f,m,skip):
    v=[(('%04x'%m.get(x[2],0) if m else x[2]),x[3],x[4],x[5]) for x in ev(f)]; I=[i for i,x in enumerate(v) if x[0]=='0cae']; i=I[skip]; return v[i:i+330]
k=int(sys.argv[1]); a,b=fr('p7.log',None,k),fr('n7.log',R,k)
for x,y in zip(a,b):
    if x[1]<66 or x[1]>248: print('%s %3d/%-2d %s  |  %s %3d/%-2d %s'%(x+y),'' if x[:1]==y[:1] else '<<')
