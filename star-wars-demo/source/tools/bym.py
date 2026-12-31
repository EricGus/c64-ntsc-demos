import re
SP=[21]*17+[19]*7+[18]*6+[17]*10
off=lambda t,s:(sum(SP[:t-1])+s)*256
D=open('zip/starwars_s1.d64','rb').read()
secs={}
for t in range(1,41):
    for s in range(SP[t-1]): secs[(t,s)]=D[off(t,s):][:256]
blk=[];cur=[]
ev=[]
for l in open('w/by.log',errors='replace'):
    m=re.match(r'\.C:(\w{4}).*A:(\w\w) X:(\w\w) Y:(\w\w)',l)
    if not m: continue
    pc,a,x,y=m[1],int(m[2],16),int(m[3],16),int(m[4],16)
    if pc=='02c6': cur.append((x,a))
    else:
        if pc=='0274' and cur: ev.append(('blk',cur)); cur=[]
        ev.append((pc,'%02x %02x %02x'%(a,x,y)))
if cur: ev.append(('blk',cur))
n=0
for e in ev[:60]:
    if e[0]=='blk':
        b=bytes(v for x,v in e[1]); print('blk',len(b),'X %02x..%02x'%(e[1][0][0],e[1][-1][0]),b[:12].hex(),b[-6:].hex())
        for k,s in secs.items():
            if b[:10] in s: print('   in sector fwd',k,s.index(b[:10]))
            if b[:10][::-1] in s: print('   in sector rev',k,s.index(b[:10][::-1]))
    else: print(*e)
