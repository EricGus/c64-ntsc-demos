"""music.py : v2 music. Every tune: notes at the PAL pitch (the SID runs at 1022727 instead of 985248 Hz).
Where the scene allows it: play rate close to PAL by skipping every Nth call (59.83 calls a second on NTSC, 50.12 on PAL).
  N=6: 49.86 (tunes that are faded or cut at a scene change)   N=8: 52.35, N=9: 53.18 (tunes with an ending that must still fit)
  N=0: pitch only (opening tune and the two jingles: their last note is timed to the scene)"""
import math,re,collections,build
R=985248/1022727
TUNES={ # file: (player, load address, run address, N)
 (1,0):('B',0xC00,0xC00,0),    # intro poster
 (1,13):('C',0x2000,0x2000,0), # jingle after it
 (1,14):('B',0xC00,0xC00,6),   # troopers ... Falcon
 (1,26):('B',0x5000,0xC00,6),  # briefing
 (1,33):('A',0xC00,0xC00,6),   # record cover, flip disk
 (2,1):('A',0x3000,0x3000,0),  # jingle
 (2,0):('A',0xC00,0xC00,6),    # cantina
 (2,8):('A',0xC00,0xC00,9),    # after the cantina
 (2,14):('B',0xC00,0xC00,8),   # plasma, tunnel, vortex
 (2,25):('A',0xC00,0xC00,6)}   # credits
FREE26=0x1F00                  # empty end of the briefing tune's file, copied along with it
def patches():
    out={}
    for f,(kind,load,run,N) in TUNES.items():
        s,o=build.raw(*f); o=bytes(o); d=run-load; p=[]
        g=lambda a,n=1:o[a-d-s:a-d-s+n]; w=lambda a:int.from_bytes(g(a,2),'little')
        def put(a,new,old=None):
            new=bytes(new); cur=g(a,len(new)); assert old is None or cur==bytes(old),(f,hex(a),cur.hex()); p.append((a-d,cur,new))
        def scale16(lo,hi,ks):
            for k in ks:
                v=round((g(lo+k)[0]|g(hi+k)[0]<<8)*R); put(lo+k,[v&255]); put(hi+k,[v>>8])
        if kind=='A':
            c=o[load-s:load-s+0x700]; u=lambda z:int.from_bytes(z,'little')
            def one(p,gap): 
                z={(u(x[1]),u(x[2])) for x in re.finditer(p,c,re.S) if u(x[2])-u(x[1])==gap}; assert len(z)==1,(f,z); return z.pop()
            L,H=one(rb'\xb9(..)\x9d..\x9d..\xb9(..)\x9d',96); SL,SH=one(rb'\xb9(..)\x9d..\xb9(..)\x9d',16)
            V=u(re.search(rb'\x4a\x9d..\xb9(..)\x0a\x3e',c,re.S)[1])-1; assert SL-V==32,f
            scale16(L,H,range(96)); scale16(SL,SH,[k for k in range(16) if g(SH+k)[0]<0x50])   # $5500: "at once", not a slide
            for k in range(1,32,2): put(V+k,[round(g(V+k)[0]*R)])                               # pairs: speed, depth
            if N:
                assert run==0xC00
                put(0xC94,bytes.fromhex('ce9f0c1007a9%02x8d9f0c60%02x20e60ca203bd900c9d15d4ca10f7ea'%(N-1,N-1)),
                    bytes.fromhex('20e60cad900c8d15d4ad910c8d16d4ad920c8d17d4ad930c8d18d4'))
        else:
            m=next(m for m in re.finditer(rb'\xb9(..)\x9d(..)\xb9(..)\x9d(..)',o,re.S) if (lambda x:x[3]==x[1]+1 and 0<x[2]-x[0]<97)([int.from_bytes(z,'little') for z in m.groups()]))
            L,H=[int.from_bytes(m[k],'little') for k in(1,3)]
            ks=[k for k in range(96) if (lambda v:v and abs(12*math.log2(v/278)-k)<.1)(g(L+k)[0]|g(H+k)[0]<<8)]; assert ks==list(range(ks[0],ks[-1]+1)) and len(ks)>70
            if L+ks[-1]+1<H+ks[0]: ks.append(ks[-1]+1)                 # last note: clipped to 16 bits
            assert L+ks[-1]+1==H+ks[0],(f,hex(L),ks[0],ks[-1],hex(H)); scale16(L,H,ks)
            import emu; l,r=emu.tab(f); C=collections.Counter(); emu.run(f,(),emu.LEN[f],(l,2*r-l+1,C)); rd=collections.defaultdict(set)
            for (a,pc),n in C.items(): rd[a].add(pc)
            for k in range(1,r-l+1):                                     # speed table: vibrato, slide, or tempo (from a run of the player)
                ops={g(pc)[0] for pc in rd[l+k]} if l+k<=r else set(); por=any(g(pc+3,2)==b'\x85\xff' for pc in rd[l+k])
                if l+k==r: por,ops=False,ops-{0xB9}                       # that byte is also R's unused entry 0
                if 0xD9 in ops: put(r+k,[round(g(r+k)[0]*R)])
                elif por: 
                    v=round((g(r+k)[0]|g(l+k)[0]<<8)*R); put(r+k,[v&255]); 
                    if g(l+k)[0]!=v>>8: put(l+k,[v>>8])
            if N:
                I,P=w(run+1),w(run+4)
                if f==(1,26):
                    Z=FREE26; put(Z,bytes([0xCE,(Z+14)&255,Z>>8,0x30,3,0x4C,P&255,P>>8,0xA9,N-1,0x8D,(Z+14)&255,Z>>8,0x60,N-1]),bytes(15)); put(run+4,[Z&255,Z>>8])
                else:
                    S=int.from_bytes(re.search(rb'\xbd(..)\x9d\x05\xd4',o,re.S)[1],'little'); g1,g2,g3=S+2,S+9,S+16
                    assert P==I+8 and g3+5==L+ks[0],(f,hex(S))
                    init=g(I,4); assert init[0]==0x8D and init[3]==0x60
                    put(g1,bytes([N-1,0x8D,g1&255,g1>>8,0x60]),bytes(5)); put(g2,init+b'\0',bytes(5)); put(g3,bytes([0xA9,N-1,0xD0,(g1+1-(g3+4))&255,0]),bytes(5))
                    put(I,bytes([0xCE,g1&255,g1>>8,0x10,3,0x4C,g3&255,g3>>8])); put(run+1,[g2&255,g2>>8]); put(run+4,[I&255,I>>8])
        out[f]=p
    # speech samples in the poster and briefing parts: 130 cycles a sample (two per line, as 126 is on PAL)
    out[(1,23)]=[(0xE507,bytes.fromhex('a97d8d04dd'),bytes.fromhex('a9818d04dd'))]
    return out
def apply(P):
    import copy; P=copy.deepcopy(P)
    for f,p in patches().items():
        a={x+i for x,old,new in p for i in range(len(new))}
        for x,old,new in P.get(f,[]): 
            n=len(new)//2 if isinstance(new,str) else len(new); assert not a&set(range(x,x+n)),(f,hex(x))
        P.setdefault(f,[]).extend(p)
    return P
if __name__=='__main__':
    import patches as pt,sys; build.build(sys.argv[1],apply(pt.P))
