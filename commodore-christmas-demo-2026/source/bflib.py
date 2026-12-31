# bflib.py : the demo's disk layout (Bitfire: directory in sector 18/18, all files in one
# contiguous stream over the tracks) and its packed format (ZX0-like, unpacked in place).
SPT=[21]*17+[19]*7+[18]*6+[17]*5
NF=60
def off(t,s): return (sum(SPT[:t-1])+s)*256
def order(t):
    n=SPT[t-1]; il=4 if t<18 else 3
    return [s for k in range(il) for s in range(k,n,il)]
def sectors():
    for t in range(1,36):
        if t!=18:
            for s in order(t): yield t,s
def stream(D): return b''.join(D[off(t,s):off(t,s)+256] for t,s in sectors())
def files(D):
    d=D[off(18,18):off(18,18)+256]; r=[]; pos=0
    for i in range(NF):
        la=(d[4+i]|d[67+i]<<8)+256; ln=(d[130+i]|d[193+i]<<8)+1
        r.append((la,ln,pos)); pos+=ln
    return r
class Rd:
    # bit reader as the unpacker does it: a new bit byte is fetched only inside a gamma code
    def __init__(s,c,p): s.c=c; s.p=p; s.bits=[]
    def byte(s): s.p+=1; return s.c[s.p-1]
    def bit(s):
        if not s.bits:
            b=s.byte(); s.bits=[b>>k&1 for k in range(7,-1,-1)]
        return s.bits.pop(0)
    def gamma(s,first=None):
        # over 255, the low byte is complete after 8 bits, and the high byte starts at 1
        v=1; b=first; low=None
        while True:
            if b is None: b=s.bit()
            if b: return v if low is None else v<<8|low
            v=v<<1|s.bit(); b=None
            if v>255 and low is None: low=v&255; v=1
def unpack(c):
    # -> dest, data, items [('L',n)|('N',offset,n)|('R',offset,n)], length of the raw tail
    dst=c[0]|c[1]<<8; r=Rd(c,2); out=bytearray(); items=[]; last=1; n=len(c); gap=[]
    total=None
    def lit():
        k=r.gamma(); out.extend(c[r.p:r.p+k]); r.p+=k; items.append(('L',k)); assert r.p<=n
    lit(); prevlit=True; end=None
    return_items=items
    while True:
        b=r.bit()
        if b:
            v=r.gamma(); assert v<256,'end code'
            lo=r.byte(); o=((v-1)<<7|lo>>1)+1; last=o
            k=(r.gamma(1) if lo&1 else r.gamma(0))+1; items.append(('N',o,k))
        elif prevlit: k=r.gamma(); items.append(('R',last,k))
        else: lit(); prevlit=True; continue
        assert last<=len(out),(last,len(out))
        for _ in range(k): out.append(out[-last])
        prevlit=False
        yield_end=(r.p,len(out))
        if CHECK[0](r.p,len(out)): break
    tail=n-r.p; out.extend(c[r.p:]); return dst,bytes(out),items,tail
CHECK=[None]
def unpack_file(c,la):
    dst=c[0]|c[1]<<8
    CHECK[0]=lambda p,o: la+p==dst+o     # the unpacker stops when both pointers meet
    return unpack(c)
class Wr:
    def __init__(s): s.o=bytearray(); s.bp=None; s.nb=8
    def byte(s,b): s.o.append(b)
    def bit(s,b):
        if s.nb==8: s.bp=len(s.o); s.o.append(0); s.nb=0
        if b: s.o[s.bp]|=0x80>>s.nb
        s.nb+=1
    def gamma(s,v,first=True):
        # first=False: the first control bit is already stored elsewhere (offset byte, bit 0)
        bs=[int(x) for x in bin(v if v<256 else v>>8)[3:]]
        if v>255: bs=[v>>j&1 for j in range(7,-1,-1)]+bs
        for b in bs:
            if first: s.bit(0)
            first=True; s.bit(b)
        if first: s.bit(1)
def pack(dst,data,items,tail,origin=None):
    w=Wr(); w.byte(dst&255); w.byte(dst>>8); p=0; marks=[]
    for i,it in enumerate(items):
        if it[0]=='L':
            if i: w.bit(0)
            w.gamma(it[1]); w.o+=data[p:p+it[1]]; p+=it[1]
        elif it[0]=='R': w.bit(0); w.gamma(it[2]); p+=it[2]
        else:
            w.bit(1); w.gamma((it[1]-1>>7)+1); lo=(it[1]-1&127)<<1; k=it[2]-1
            w.byte(lo|(k==1)); 
            if k>1: w.gamma(k,False)
            p+=it[2]
        marks.append((len(w.o),p))
    assert len(data)-p==tail,(len(data)-p,tail); w.o+=data[p:]; return bytes(w.o),marks
def safe(dst,data,packed,marks):
    # in-place check: the write pointer may not pass the read pointer; it meets it only at the end
    la=dst+len(data)-len(packed)
    for i,(rp,wp) in enumerate(marks):
        last=i==len(marks)-1
        if (dst+wp>=la+rp) != last: return i
        if last and dst+wp!=la+rp: return i
    return None
def rematch(data,p,n):
    # a run whose old match no longer holds: other matches where a long one exists, else literals
    r=[]; e=p+n
    while p<e:
        best=(0,0)
        if e-p>=4:
            for q in range(p-1,max(-1,p-32641),-1):
                if data[q]!=data[p]: continue
                k=1
                while p+k<e and data[q+k]==data[p+k]: k+=1
                if k>best[0]: best=(k,p-q)
                if p+k==e: break
        if best[0]>=4: r.append((best[1],best[0])); p+=best[0]
        else: r.append((None,1)); p+=1
    return r
def reencode(old_items,data,total):
    # The original parse, re-checked against the patched data: a match keeps the parts that still
    # hold, changed bytes become literals. Then rebuilt into a legal item sequence.
    p=0; seg=[]          # (offset or None, length)
    for it in old_items:
        if it[0]=='L': seg.append((None,it[1])); p+=it[1]; continue
        o,k=it[1],it[2]; j=0; new=[]
        while j<k:
            good=data[p+j]==data[p+j-o]; e=j
            while e<k and (data[p+e]==data[p+e-o])==good: e+=1
            if good: new.append((o,e-j))
            else: new+=rematch(data,p+j,e-j)
            j=e
        if len(new)>1:                       # a broken match: one search over the whole run may do better
            alt=rematch(data,p,k)
            if len(alt)<len(new): new=alt
        seg+=new
        p+=k
    while True:
        m=[]
        for o,k in seg:
            if o is None and m and m[-1][0] is None: m[-1]=(None,m[-1][1]+k)
            else: m.append((o,k))
        out=[]; last=1; prevlit=False; bad=None
        for i,(o,k) in enumerate(m):
            if o is None: out.append(('L',k)); prevlit=True
            elif prevlit and o==last: out.append(('R',o,k)); prevlit=False
            elif k>=2: out.append(('N',o,k)); last=o; prevlit=False
            else: bad=i; break
        if bad is None: return out
        m[bad]=(None,m[bad][1]); seg=m
def patch_file(c,la,patches):
    # -> (new packed bytes, new load address); patches: [(addr,bytes)]
    dst,data,items,tail=unpack_file(c,la); new=bytearray(data)
    for a,b in patches:
        assert dst<=a and a+len(b)<=dst+len(data),hex(a); new[a-dst:a-dst+len(b)]=b
    new=bytes(new); it=reencode(items,new,len(new)-tail)
    p,marks=pack(dst,new,it,tail); s=safe(dst,new,p,marks)
    assert s is None,f'in-place unpacking would overrun at item {s} of {len(marks)}'
    nla=dst+len(new)-len(p); chk=unpack_file(p,nla); assert chk[1]==new
    return p,nla
def rebuild(D,patched):
    # patched: {file: (packed,la)} -> new disk image with the stream, directory and BAM updated
    D=bytearray(D); st=stream(D); F=files(D); d=off(18,18); out=bytearray(); secs=list(sectors())
    for i,(la,ln,pos) in enumerate(F):
        c=st[pos:pos+ln]
        if i in patched:
            c,la=patched[i]; l=la-256; D[d+4+i]=l&255; D[d+67+i]=l>>8; n=len(c)-1; D[d+130+i]=n&255; D[d+193+i]=n>>8
        out+=c
    oldn=(F[-1][2]+F[-1][1]+255)//256; newn=(len(out)+255)//256
    b=off(18,0)
    for t,s in secs[oldn:newn]:
        e=b+4*t; assert D[e+1+s//8]>>(s%8)&1,f'sector {t}/{s} is in use'
        D[e+1+s//8]&=~(1<<(s%8)); D[e]-=1
    out+=st[len(out):oldn*256] if newn==oldn else bytes(newn*256-len(out))
    for k in range(newn): t,s=secs[k]; D[off(t,s):off(t,s)+256]=out[k*256:k*256+256]
    assert files(D)[-1][2]+files(D)[-1][1]<=newn*256
    return bytes(D),len(out),oldn,newn
