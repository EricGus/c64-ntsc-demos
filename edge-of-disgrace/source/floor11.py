"""floor11.py IN OUT: rebuilds the display code of the checkerboard floor (part 25, $1800-$47BF) with the timing in dp11.json.
Code blocks are moved together, with pauses in front of single instructions. What doesn't fit goes to $1100, carried in rows of
the screens that are empty anyway. Variants of shared subroutines (one or two more NOPs) are made there when the scene starts."""
import sys,os,json
sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
import cpu
LO,HI,BASE=0x2ac8,0x3e0d,0x1800; KEEP=(0x2c26,0x2c56); DST,SRC,CH=0x1100,(0x4200,0x42e0,0x4600,0x46e0),224
LEAF={0x2ac8:0x2b00,0x2b00:0x2b2e,0x2b2e:0x2b5f,0x2b5f:0x2b91,0x2b91:0x2bc4,0x2bc4:0x2bf6,0x2bf6:0x2c26,0x2c56:0x2c7a,0x2c7a:0x2c8f,0x2c8f:0x2c9a}
TAB=(0x28e7,0x28f7); OUTREF=(0x1d2e,0x1df0)
def rebuild(f,sol,org):
    m=bytearray(65536); m[BASE:BASE+len(f)]=f; o=org                  # o: original code, before the older delays
    g=lambda a:o[a-BASE]; L={'imp':1,'acc':1,'abs':3,'abx':3,'aby':3,'ind':3}
    ins=[];a=LO
    while a<HI:
        n=L.get(cpu.OPS[g(a)][1],2); ins.append((a,bytes(g(a+i) for i in range(n)))); a+=n
    assert a==HI,hex(a)
    byt=dict(ins); own={};site={};imm={};slide={}
    order=[x for x,_ in ins]; pos={x:i for i,x in enumerate(order)}
    for k,v in sol:
        if isinstance(k,list):
            if v and v<10: site.setdefault(k[0],{})[k[1]]=v
        elif isinstance(v,list):                                       # raster wait: the LDY/LDX in front of it
            i=pos[k]; ly=lx=None
            for j in range(i-1,max(-1,i-7),-1):
                b=byt[order[j]]
                if b[0]==0xa0 and ly is None: ly=order[j]
                if b[0]==0xa2 and lx is None and v[1] is not None: lx=order[j]
                if ly and (lx or v[1] is None): break
            assert ly and (lx or v[1] is None),hex(k)
            imm[ly]=v[0]
            if v[1] is not None: imm[lx]=v[1]
        elif v>=0x2c00: slide[k]=v
        elif v: own[k]=v
    pause=lambda q:{2:b'\xea',3:b'\x24\xea',4:b'\xea\xea',5:b'\x24\xea\xea',6:b'\x24\xea'*2,7:b'\x24\xea\xea\xea',8:b'\xea'*4,9:b'\x24\xea\xea\xea\xea'}[q]
    fn=lambda a:next(f for f,e in LEAF.items() if f<=a<e)
    # blocks end with RTS or JMP
    blocks=[];cur=[]
    for x,b in ins:
        if KEEP[0]<=x<KEEP[1]: continue
        cur.append(x)
        if b[0] in(0x60,0x4c): blocks.append(('base',cur,own)); cur=[]
    assert not cur
    var={}; use={}; vblocks=[]
    for s,p in site.items():
        k=(fn(min(p)),tuple(sorted(p.items()))); var.setdefault(k,[]).append(s)
    for k,ss in var.items():
        f0=k[0]; vblocks.append((k,[x for x in order if f0<=x<LEAF[f0]],dict(k[1])))
        for s in ss: use[s]=k
    for x in own: assert not any(f<=x<e for f,e in LEAF.items() ) or 0,('pause in the common version',hex(x))
    size=lambda bl:sum(len(byt[x])+(len(pause(bl[2][x])) if bl[2].get(x) else 0) for x in bl[1])
    # extra stores for the animated operands of the variants
    st={}
    for a in range(*OUTREF):
        t=m[a+1]|m[a+2]<<8
        if m[a] in(0x8d,0x8c) and LO<=t<HI:
            w=[k for k in var if k[0]<=t<LEAF[k[0]]]
            if w: st[a]=(t,w)
    start=2+24+2+12+1+2+3+3; extra=start+sum(3+3*len(w)+1 for t,w in st.values())
    space=[[LO,KEEP[0]],[KEEP[1],HI],[DST,DST+4*CH]]
    at0=space[1][0]; space[1][0]+=start                                # the start routine must be outside the moved area
    tl=sum(2+len(v[2])+1+sum(q==4 for q in v[2].values()) for v in vblocks)+2; BL=71+tl; bat=DST; space[2][0]+=BL       # maker of the variants and its table
    # two pieces of the per-frame code move to $1100 too, to win back the time the variants cost
    MV=(0x1d2e,0x1d71); assert all(MV[0]<=a<MV[1] for a in st)
    x1=b'\xa2\xf8'+b'\xe8'.join(b'\x8e'+(0x87f8+i).to_bytes(2,'little') for i in range(8))             # sprite pointers
    x1+=b'\xa9\x94'+b''.join(b'\x8d'+bytes([1+2*i,0xd0]) for i in range(8))+b'\x4c\x66\x18'            # sprite heights, now before line 251
    X1=space[2][0]; X2=X1+len(x1); space[2][0]=X2+MV[1]-MV[0]+3*sum(len(w) for t,w in st.values())+4
    x2end=space[2][0]
    place=[]
    for bl in sorted(blocks,key=size,reverse=True):
        n=size(bl); s=min((s for s in space if s[1]-s[0]>=n),key=lambda s:(s[0]==DST or s[0]<0x1500,s[1]-s[0]-n)); place.append((s[0],bl)); s[0]+=n
    vat=space[2][0]                                                    # variants follow the moved blocks
    for v in vblocks: place.append((vat,v)); vat+=size(v)
    assert vat<=0x1800,hex(vat)
    mp={}                                                             # (version, old address) -> new address
    for at,bl in place:
        for x in bl[1]:
            if bl[2].get(x): mp[(bl[0],x,'p')]=at; at+=len(pause(bl[2][x]))
            for i in range(len(byt[x])): mp[(bl[0],x+i)]=at+i
            at+=len(byt[x])
    def new(t,v='base'): return t if KEEP[0]<=t<KEEP[1] else mp[(v,t)] if v!='base' or (v,t,'p') not in mp else mp[(v,t)]
    entry=lambda t:t if KEEP[0]<=t<KEEP[1] else mp.get(('base',t,'p'),mp[('base',t)])
    out={}
    def put(a,b):
        for i,c in enumerate(b): assert a+i not in out,hex(a+i); out[a+i]=c
    for at,bl in place:
        for x in bl[1]:
            if bl[2].get(x): put(mp[(bl[0],x,'p')],pause(bl[2][x]))
            b=bytearray(byt[x])
            if bl[0]=='base':
                if x in imm: b[1]=imm[x]
                if x in slide: b[1:3]=slide[x].to_bytes(2,'little')
            if len(b)==3:
                t=b[1]|b[2]<<8
                if LO<=t<HI:
                    if b[0] in(0x20,0x4c):
                        if x in use and bl[0]=='base': t=mp.get((use[x],t,'p'),mp[(use[x],t)])
                        else: t=entry(t)
                    else: t=new(t)
                    b[1:3]=t.to_bytes(2,'little')
            put(mp[(bl[0],x)],b)
    # table: address of the original, then lengths; a NOP after each piece but the last (bit 7)
    tb=b''
    for v in vblocks:
        f0=v[0][0]; tb+=mp[('base',f0)].to_bytes(2,'little'); at=f0
        for x,q in sorted(v[2].items()):
            assert q in(2,4); tb+=bytes([x-at]); at=x
            if q==4: tb+=b'\0'
        tb+=bytes([LEAF[f0]-at|0x80])
    tb+=b'\0\0'; assert len(tb)==tl,(len(tb),tl)
    x2=b'\x38'; a=MV[0]                                                # sec: the SBC at $1DA5 counts on it
    while a<MV[1]:
        n=L.get(cpu.OPS[m[a]][1],2); b=bytes(m[a:a+n]); t=b[1]|b[2]<<8 if n==3 else 0
        if b[0] in(0x8d,0x8c) and LO<=t<HI and not KEEP[0]<=t<KEEP[1]:
            for q in [mp[('base',t)]]+[mp[(k,t)] for k in (st[a][1] if a in st else [])]: x2+=b[:1]+q.to_bytes(2,'little')
        else: x2+=b
        a+=n
    assert a==MV[1]; x2+=b'\x4c'+MV[1].to_bytes(2,'little'); assert X2+len(x2)==x2end,(hex(X2+len(x2)),hex(x2end))
    put(X1,x1); put(X2,x2)
    vdst=space[2][0]; c=[]; T=bat+BL-tl; w=lambda a:[a&255,a>>8]
    # x: table index
    c+=[0xa2,0]                                                       #    ldx #0
    nv=len(c); c+=[0xbd,*w(T+1),0xd0,1,0x60]                           # nv lda T+1,x : bne + : rts
    c+=[0x8d,'s2','',0xbd,*w(T),0x8d,'s1','',0xe8,0xe8]                # +  sta s+2 : lda T,x : sta s+1 : inx : inx
    np=len(c); c+=[0xbd,*w(T),0x29,0x7f,0xf0,'z',0xa8]                 # np lda T,x : and #$7f : beq z : tay
    lp=len(c); c+=[0xad,0,0]; sp=lp; c+=[0x20,'em','',0xee,'s1','',0xd0,3,0xee,'s2','',0x88,0xd0,(lp-(len(c)+14))&255]
    z=len(c); c+=[0xbd,*w(T),0xe8,0x0a,0xb0,'nv',0xa9,0xea,0x20,'em','',0x4c,'np','']   # z lda T,x : inx : asl : bcs nv : lda #$ea : jsr em : jmp np
    em=len(c); c+=[0x8d,*w(vdst),0xee,'d1','',0xd0,3,0xee,'d2','',0x60]
    L={'s1':bat+sp+1,'s2':bat+sp+2,'em':bat+em,'np':bat+np,'d1':bat+em+1,'d2':bat+em+2}
    for i,q in enumerate(c):
        if q=='z': c[i]=(z-i-1)&255
        elif q=='nv': c[i]=(nv-i-1)&255
        elif q in L and q!='': c[i],c[i+1]=w(L[q])
    print('maker',len(c),'table',tl); assert len(c)==71,len(c)
    vb={a:q for a,q in out.items() if vdst<=a<0x1800}; out={a:q for a,q in out.items() if a not in vb}
    put(bat,bytes(c)+tb); open('floor11.var','w').write(json.dumps({'%x'%a:q for a,q in vb.items()}))
    assert vdst<=DST+4*CH,hex(vdst)
    for a in range(LO,HI):
        if not KEEP[0]<=a<KEEP[1]: m[a]=out.get(a,0xea)
    for a in range(DST,DST+4*CH): m[SRC[(a-DST)//CH]+(a-DST)%CH]=out.get(a,0)
    # stores into the code from outside
    for a in range(MV[1],OUTREF[1]):
        t=m[a+1]|m[a+2]<<8
        if m[a] in(0x8d,0x8c) and LO<=t<HI and not KEEP[0]<=t<KEEP[1]: m[a+1:a+3]=mp[('base',t)].to_bytes(2,'little')
    assert m[0x1d2b:0x1d2f]==b'\xea'*3+b'\xae' and m[0x185d:0x1866]==bytes.fromhex('a2f88a9d0087e8d0f9') and m[0x1898:0x189d]==bytes.fromhex('a994202429')
    m[0x1d2b:0x1d2e]=b'\x4c'+X2.to_bytes(2,'little'); m[0x185d:0x1860]=b'\x4c'+X1.to_bytes(2,'little'); m[0x1898:0x189b]=b'\x4c\x9e\x18'
    for u,v in((0x1860,0x1866),(0x189b,0x189e),(0x1d2e,0x1d71)): m[u:v]=bytes(v-u)      # no longer used; zeros pack better
    for i in range(16):
        t=entry(m[TAB[0]+i]|m[TAB[1]+i]<<8); m[TAB[0]+i]=t&255; m[TAB[1]+i]=t>>8
    t=entry(m[0x1847]|m[0x1848]<<8); m[0x1847]=t&255; m[0x1848]=t>>8
    assert m[0x1800:0x1803]==b'\x4c\xb5\x18'
    b=bytes([0xa2,CH])
    for i in range(4): b+=b'\xbd'+(SRC[i]-1).to_bytes(2,'little')+b'\x9d'+(DST+i*CH-1).to_bytes(2,'little')
    b+=b'\xa9\0'
    for s in SRC: b+=b'\x9d'+(s-1).to_bytes(2,'little')
    b+=b'\xca\xd0'+bytes([256-(len(b)-2+3)])+b'\x20'+bat.to_bytes(2,'little')+b'\x4c\xb5\x18'; assert len(b)==start,(len(b),start)
    m[at0:at0+start]=b; m[0x1801]=at0&255; m[0x1802]=at0>>8
    print('variants',len(var),'end %x'%vat,'moved code %x'%vdst,'free left',[(hex(s[0]),s[1]-s[0]) for s in space],'entry points',{hex(k):hex(entry(k)) for k in(0x2e00,0x3d1d)})
    return bytes(m[BASE:BASE+len(f)]),{x:entry(x) for x in (0x2e00,0x2ea4,0x2f89,0x306a,0x316d,0x324d,0x32c3,0x3374,0x34d0,0x35f7,0x371c,0x383e,0x397c,0x3c0f,0x3caa,0x3d1d)},{v:k for k,v in mp.items() if len(k)==2}
if __name__=='__main__':
    f=open(sys.argv[1],'rb').read(); r,en,rev=rebuild(f,json.load(open('dp11.json')),open('p25.org','rb').read()); open(sys.argv[2],'wb').write(r)
    json.dump({'entry':en,'rev':{str(k):[str(v[0]) if v[0]=='base' else 'v%x'%v[0][0],v[1]] for k,v in rev.items()}},open('floor11.map','w'))
