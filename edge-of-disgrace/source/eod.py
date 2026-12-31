"""Edge of Disgrace: disk files and packer format"""
import sys
NS=lambda t:21 if t<18 else 19 if t<25 else 18 if t<31 else 17
off=lambda t,s:(sum(NS(x) for x in range(1,t))+s)*256
TAB=[4,2,2,2,5,2,2,3]
def table(d): b=d[off(18,6):off(18,6)+256]; return [(b[i],b[i+1]) for i in range(0,256,2)]
def chain(d,t,s):
    c=[];o=b''
    while True:
        k=d[off(t,s):off(t,s)+256]; c.append((t,s)); o+=k[2:] if k[0] else k[2:k[1]+1]
        if not k[0]: return c,o
        t,s=k[0],k[1]; assert len(c)<700
def unpack(o):
    """o: file incl. load address. Returns load address, target, data, bytes used"""
    la=o[0]|o[1]<<8; p=o[2:]; bits=p[0]; dst=p[1]|p[2]<<8; i=3; out=bytearray(); st=[bits,i]
    def bit():
        b=st[0]<<1; c=b>>8; b&=255
        if b==0: v=p[st[1]]; st[1]+=1; c2=v>>7; b=(v<<1|1)&255; c=c2
        st[0]=b; return c
    first=True; typ=bit()
    while True:
        n=1
        while bit():
            n=n*2+bit()
            if n>=128: break
        if not typ:
            out+=p[st[1]:st[1]+n]; st[1]+=n
            if n==255: typ=bit()
            else: typ=1
            continue
        n+=1
        if n==256: break
        x=int(n>=3); x=x*2+bit(); x=x*2+bit(); d=0
        while True:
            for _ in range(TAB[x]): d=d*2+bit()
            q=x&3; x-=1
            if q==0: break
            d+=1
        for _ in range(n): out.append(out[-d])
        typ=bit()
    return la,dst,bytes(out),st[1]+2
if __name__=='__main__':
    for n in sys.argv[1:]:
        d=open(n,'rb').read(); used=set(); tot=0
        for i,(t,s) in enumerate(table(d)):
            if not t: break
            c,o=chain(d,t,s); used|=set(c)
            try: la,dst,u,k=unpack(o); print('%02X %2d/%-2d %3d blocks  packed at %04X-%04X  -> %04X-%04X %s'%(i,t,s,len(c),la,la+len(o)-3,dst,dst+len(u)-1,'' if k==len(o) else 'used %d of %d'%(k,len(o))))
            except Exception as e: print('%02X'%i,t,s,len(c),hex(o[0]|o[1]<<8),len(o),'ERR',repr(e)[:80])
        print(n,'sectors used',len(used),'free',sorted((t,s) for t in range(1,36) if t!=18 for s in range(NS(t)) if (t,s) not in used))
