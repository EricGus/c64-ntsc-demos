import sys,io,contextlib
with contextlib.redirect_stdout(io.StringIO()):
    from pl import *
import pickle,time,random
T0=bytes(m[0x3e00:0x3f00]); P=[[(b>>s)&3 for b in m[0x4000+c*8:0x4000+c*8+8] for s in(6,4,2,0)] for c in range(256)]
E=[[sum(x!=y for x,y in zip(P[a],P[b]))/32 for b in range(256)] for a in range(256)]
digs=[a+b+c for a in(0,9,18) for b in(0,3,6) for c in(0,1,2)]
s=lambda v:(v+128)%256-128
obs=collections.Counter()
for n in range(700):
    call(0x3248); x=m[0x327a]; y=m[0x3283]; d=m[0x10]|m[0x11]<<8
    for i in range(38):
        k=4*i; a=[m[t+x+k] for t in(0xa700,0xa901,0xa902,0xab03)]; b=[m[t+y+k] for t in(0xad00,0xaf01,0xb102,0xb303)]
        c0=a[0]+b[0]>>8; c1=a[1]+b[1]+c0>>8
        obs[(tuple(s(a[c+1]-a[c])+s(b[c+1]-b[c]) for c in range(3)),(a[0]&1)+(b[0]&1),c0,c1,(a[0]+b[0]+1)&255,m[d+1+i])]+=1
tot=sum(obs.values()); pickle.dump(obs,open('obs3.pkl','wb'))
def group(key):
    S=collections.defaultdict(collections.Counter)
    for (D,g,c0,c1,v,ch),n in obs.items(): S[key(D,g,c0,c1,v)][(T0[v],ch)]+=n
    return {k:[sum(n*E[min(b+d,255)][ch] for (b,ch),n in z.items()) for d in digs] for k,z in S.items()}
lim=lambda G:(round(sum(min(c) for c in G.values())/tot,4),len(G))
print('D,g',lim(group(lambda D,g,c0,c1,v:(D,g)))); print('+c0',lim(group(lambda D,g,c0,c1,v:(D,g,c0)))); print('+c0,c1',lim(group(lambda D,g,c0,c1,v:(D,g,c0,c1)))); print('D,v&1,c0,c1',lim(group(lambda D,g,c0,c1,v:(D,v&1,c0,c1)))); print('D,v&15',lim(group(lambda D,g,c0,c1,v:(D,v&15))));print('D,v&1,c',lim(group(lambda D,g,c0,c1,v:(D,v&1,c0))))
C=group(lambda D,g,c0,c1,v:(D,g,c0))
def val(w):
    B={}
    for (D,g,c0),c in C.items():
        i=(D[0]*w[0]+D[1]*w[1]+D[2]*w[2]+g*w[3]+c0)&255
        B[i]=[a+b for a,b in zip(B[i],c)] if i in B else c
    return sum(min(c) for c in B.values())/tot
random.seed(5); t=time.time(); best=(9,)
while time.time()-t<25 and best[0]>1e-9:
    w=[random.randrange(256) for _ in range(4)] if best[0]==9 or random.random()<.5 else [x if random.random()<.6 else random.randrange(256) for x in best[1]]
    e=val(w)
    if e<best[0]: best=(e,w)
print('one table',best); pickle.dump(best,open('w3.pkl','wb'))
