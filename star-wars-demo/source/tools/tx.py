import re,sys,pickle
SP=[21]*17+[19]*7+[18]*6+[17]*10
off=lambda t,s:(sum(SP[:t-1])+s)*256
def run(n):
    D=open(f'zip/starwars_s{n}.d64','rb').read()
    secs={(t,s):D[off(t,s):][:256] for t in range(1,41) for s in range(SP[t-1])}
    calls=0; blks=[]; cur=None
    for l in open(f'w/tx{n}.log',errors='replace'):
        if l.startswith('.C:02f4'): calls+=1
        m=re.match(r'\.C:02c6\s+9D (\w\w) (\w\w).*A:(\w\w) X:(\w\w)',l)
        if not m: continue
        ad=(int(m[1],16)+256*int(m[2],16)+int(m[4],16))&0xffff; v=int(m[3],16)
        if cur is None or lastx==0 or ad!=cur[1]-1:
            cur=[calls,ad,bytearray()]; blks.append(cur)
        cur[1]=ad; cur[2].append(v); lastx=int(m[4],16)
    out=[]
    for c,ad,b in blks:
        b=bytes(b[::-1]); 
        loc=[(k,s.index(b)) for k,s in secs.items() if b in s] if len(b)>3 else []
        out.append((c,ad,b,loc))
    pickle.dump(out,open(f'w/blk{n}.pkl','wb')); return out
for n in (1,2):
    o=run(n); print('disk',n,len(o),'blocks', 'unmatched',sum(1 for x in o if not x[3]),'multi',sum(len(x[3])>1 for x in o))
    for c,ad,b,loc in o[:14]: print(c,'%04x'%ad,len(b),loc[:2],b[:3].hex())
