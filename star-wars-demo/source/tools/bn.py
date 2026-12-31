import pickle
TAB=bytes([0xDF,0xFB,0x80,0xEF,0xFD,0x80,0xF0])
def depack(src,p=0,dst=None):
    """returns (start,end,out bytes,tokens,used). tokens: (kind,outpos,len,off)"""
    s0=p; d=src[p]|src[p+1]<<8; end=src[p+2]|src[p+3]<<8; p+=4; start=d; mem={} ; out=bytearray(); tok=[]
    cur=[0,0] # bitbuf, count
    def bit():
        nonlocal p
        if cur[1]==0: cur[0]=src[p]; cur[1]=8; p+=1
        cur[1]-=1; return cur[0]>>cur[1]&1
    needtype=True
    while True:
        lit = bit() if needtype else 0
        needtype=True
        if lit:
            n=1
            while bit(): n=n*2+bit()
            q=p
            out+=src[p:p+n]; tok.append(('L',len(out)-n,n,q)); p+=n
            if n<256: needtype=False; continue
        else:
            n=1
            if bit():
                while True:
                    n=n*2+bit()
                    if bit(): break
            if n==256: tok.append(('E',len(out),0,0)); break
            c=0 if n==1 else 1
            y=(c<<2)|(bit()<<1); y|=bit()
            if y==0: a=0
            else:
                a=TAB[y-1]
                while True:
                    hi=a>>7; a=(a<<1|bit())&255
                    if not hi: break
            if y and a&0x80: o=0xff00|a
            else:
                o=((a^0xff)<<8)|src[p]; p+=1
            o-=0x10000
            i=len(out)+o
            if i<0: raise ValueError('bad offset at %d'%len(out))
            for k in range(n+1): out.append(out[i+k])
            tok.append(('M',len(out)-n-1,n+1,p))
        if (start+len(out))&0xffff==end: break
    return start,end,bytes(out),tok,p-s0
def files(n):
    """list of dict(call,ad,data,pos) per contiguous packed image"""
    B=pickle.load(open(f'w/blk{n}.pkl','rb')); F=[]
    # group into contiguous address runs, in load order by call
    import itertools
    seq=[]; 
    order=lambda ts:(ts[0][0],ts[0][1],ts[1])
    bs=[]
    for c,ad,b,loc in B:
        bs.append((c,ad,b,loc))
    # sort by disk position in file stream: track, then interleave handled via address
    fl=[]
    for c,ad,b,loc in bs:
        for f in fl[-3:]:
            if f['c']==c and any(abs(ad+len(b)-a)<1 or abs(a+l-ad)<1 for a,l in f['r']) : f['r'].append((ad,len(b))); f['b'].append((ad,b,loc)); break
        else: fl.append(dict(c=c,r=[(ad,len(b))],b=[(ad,b,loc)]))
    # merge touching
    ch=True
    while ch:
        ch=False
        for i in range(len(fl)):
            for j in range(i+1,len(fl)):
                if fl[i]['c']==fl[j]['c'] and any(a+l==c2 or c2+l2==a for a,l in fl[i]['r'] for c2,l2 in fl[j]['r']):
                    fl[i]['r']+=fl[j]['r']; fl[i]['b']+=fl[j]['b']; del fl[j]; ch=True; break
            if ch: break
    for f in fl:
        f['b'].sort(key=lambda x:x[0]); f['ad']=f['b'][0][0]; f['data']=b''.join(x[1] for x in f['b'])
        f['gap']=any(x[0]+len(x[1])!=y[0] for x,y in zip(f['b'],f['b'][1:]))
    return fl
if __name__=='__main__':
    for n in(1,2):
        for i,f in enumerate(files(n)):
            un=sum(1 for b in f['b'] if not b[2]); r=''
            try:
                s,e,o,t,u=depack(f['data']); r='-> %04x-%04x used %d'%(s,e,u)
            except Exception as x: r='ERR %r'%x
            print(n,i,'call',f['c'],'at %04x len %d'%(f['ad'],len(f['data'])),'gap' if f['gap'] else '','unm',un,f['b'][0][2][:1],r)
