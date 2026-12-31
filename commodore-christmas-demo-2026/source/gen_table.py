import sys,json,os
# gen_table.py patches.json out.bin segments.json
# Lays the patch table out in RAM gaps: an entry for load k sits in a gap that the demo does not
# touch from the install point up to load k (PAL VICE memory maps per loader call, maps/mNNN.txt;
# window k = from load k-1 to load k, window 1 starts at the install). The staging part (written
# by install into the gaps, as "load 1" entries) goes to out.bin.
P=json.load(open(sys.argv[1]))
COL=os.path.join(os.path.dirname(os.path.abspath(__file__)),'maps')+'/'
ms=[set(int(x,16) for x in open(COL+f'm{k:03d}.txt').read().split()) for k in range(1,64)]
EXCL=[(0x146d,0x147b),(0x117c,0x1188),(0x1676,0x1684),(0x0000,0x0400),(0x0c00,0x0c8f),(0x10ce,0x1120),(0xc840,0xd000),(0xd000,0xe000),(0xfff8,0x10000)]
# The music ($0C00-$1FFF) runs at 60 calls a second on NTSC and the parts take longer, so by a given
# load the song is further on than on PAL: only gaps it never touches in the whole PAL run are safe.
MUSIC=(0x0c00,0x2000)
# In the music area, also leave out what the player touches over the whole (looping) song: the
# player run alone in a 6502 emulator for 150000 calls from the PAL state at load 1
# (maps/music_player_150k.txt), which also counts operand bytes.
PLAYER=set(int(x,16) for x in open(COL+'music_player_150k.txt').read().split())
UM=set().union(*ms)
def free_until(k,minlen):
    u=set().union(*ms[:k]); r=[];st=None
    for i in range(0x0400,0x10001):
        fr=i<0x10000 and i not in u and not any(a<=i<b for a,b in EXCL) and not (MUSIC[0]<=i<MUSIC[1] and i in PLAYER)
        if fr and st is None: st=i
        if not fr and st is not None:
            # VICE's memory map marks an executed instruction's opcode byte only: the 2 bytes after
            # a touched byte may be its operand, so a gap starts 2 bytes later
            st+=2
            if i-st>=minlen: r.append((st,i))
            st=None
    # Page 1 between the part 5/6 hooks ($0120-$01BB) and the stack, which in the PAL run comes
    # no lower than $01DE before load 44 (6 bytes kept free for deeper NTSC nesting)
    if k<=43: r.append((0x01bc,0x01d8))
    return r
# "resident": {load: address}: the entries of that load sit in a segment inside one of the demo's own
# files (put there by static.py), in bytes the part does not use. The main table only holds a jump to it.
RES={int(k):int(v,16) for k,v in P.get('resident',{}).items()}
raw=[]
for e in P['entries']:
    idx=e[0]; kind=e[1]; addr=int(e[2],16); data=bytes.fromhex(e[3].replace(' ',''))
    assert 1<=len(data)<=127 and idx>=2
    raw.append((idx,kind,addr,data))
raw.sort(key=lambda x:x[0])
seg={k:sorted([r for r in raw if r[0]==k],key=lambda r:r[3][:1] in (b"\x20",b"\x4c")) for k in RES}
raw=[r for r in raw if r[0] not in RES]+[(k,'j',a,b'') for k,a in RES.items()]
raw.sort(key=lambda x:x[0]); RET={}
def mk(idx,kind,addr,data): return bytes([idx,addr&255,addr>>8,(0x80 if kind=='c' else 0)|len(data)])+data
FU={}
def fu(k):
    if k not in FU: FU[k]=free_until(k,1)
    return FU[k]
def expiry(s1,s2,need):
    # the last load up to which s1..s2 stays free
    k=need
    while k<63 and any(a<=s1 and s2<=b for a,b in fu(k+1)): k+=1
    return k
FIRST=raw[0][0]
GAPS=[(a,b,expiry(a,b,FIRST)) for a,b in fu(FIRST) if b-a>=6]   # (start, end, free until load); a gap under 9 bytes only takes the last entry and END
def layout(gaps,ents):
    # Fill the gaps in the given order with the entries in the given order. Each gap ends with a
    # jump to the next one (4 bytes, tagged with the idx of the entry before it, so the engine
    # follows it in the same call), or with the END marker (1 byte, in a gap free until 63).
    # An entry that does not fit is split, if what is left of the gap holds a part of it.
    img={}; ret={}; frags=[]; gi=0; ents=list(ents); prev=1
    if not gaps: return None
    g=gaps[0]; pos=g[0]; first=g[0]
    def nextgap():
        nonlocal gi,g,pos
        gi+=1
        if gi>=len(gaps): return False
        ng=gaps[gi]
        for k,bb in enumerate(bytes([prev,ng[0]&255,ng[0]>>8,0])): img[pos+k]=bb
        frags.append((g[0],pos+4)); g=ng; pos=ng[0]; return True
    i=0
    while i<len(ents):
        idx,kind,addr,data=ents[i]
        last=i==len(ents)-1 and g[2]>=63
        room=g[1]-pos-(1 if last else 4)  # keep room for the jump (or, after the last entry, END)
        if g[2]<idx or room<5:
            if not nextgap(): return None
            continue
        if kind=='j':
            if room<4:
                if not nextgap(): return None
                continue
            for k,bb in enumerate(mk(idx,kind,addr,data)): img[pos+k]=bb
            pos+=4; prev=idx; ret[idx]=pos; i+=1; continue
        if 4+len(data)<=room: part=data
        elif last: part=data[:room-4-3]  # split: the rest goes on after a jump
        else: part=data[:room-4]
        if not part:
            if not nextgap(): return None
            continue
        for k,bb in enumerate(mk(idx,kind,addr,part)): img[pos+k]=bb
        pos+=4+len(part); prev=idx
        if len(part)<len(data): ents[i]=(idx,kind,addr+len(part),data[len(part):])
        else: i+=1
    while g[2]<63 or g[1]-pos<1:
        if not nextgap(): return None
    img[pos]=0xff; frags.append((g[0],pos+1))
    return img,frags,first,ret
def orders(seed):
    # entry order: by idx; within an idx, the checks first, the writes in any order
    import random
    R=random.Random(seed)
    for t in range(4000):
        gs=sorted(GAPS,key=lambda x:x[0]-x[1]) if t==0 else R.sample(GAPS,len(GAPS))
        es=[]
        for idx in sorted(set(r[0] for r in raw)):
            grp=[r for r in raw if r[0]==idx]
            ch=[r for r in grp if r[1]=='c']; wr=[r for r in grp if r[1]!='c']
            if t: R.shuffle(wr)
            # hooks (a JSR/JMP written over code) after the other writes of their load: an IRQ
            # between the two could otherwise call a helper that is not there yet
            wr.sort(key=lambda r:r[3][:1] in (b"\x20",b"\x4c"))
            es+=ch+wr
        yield gs,es
best=None
for gs,es in orders(1):
    res=layout(gs,es)
    if res:
        used=sum(b-a for a,b in res[1]); n=len(res[1])
        if best is None or (n,used)<best[0]: best=((n,used),res)
assert best, 'the patch table does not fit in the free gaps'
img,frags,first,ret=best[1]
st=bytearray()
for a,b in frags:
    data=bytes(img[x] for x in range(a,b))
    for o in range(0,len(data),127):
        ch=data[o:o+127]; ad=a+o
        st+=bytes([1,ad&255,ad>>8,len(ch)])+ch
st+=bytes([1,first&255,first>>8,0])
open(sys.argv[2],'wb').write(st)
print('gaps:',' '.join(f'{a:04x}-{b:04x}' for a,b in frags)); print('staging table',len(st),'bytes')
out=[]
for k,a in RES.items():
    b=b''.join(mk(*r) for r in seg[k])+bytes([k,ret[k]&255,ret[k]>>8,0])   # and back to the main table
    if str(k) in P.get('resident2',{}):   # a second segment, for entries that do not fit in the first
        a2=int(P['resident2'][str(k)][0],16); n=P['resident2'][str(k)][1]; ent=[mk(*r) for r in seg[k]]
        b1=b''.join(ent[:n])+bytes([k,a2&255,a2>>8,0]); b=b''.join(ent[n:])+b[-4:]
        out.append([P['resident_file'][str(k)],f'{a:04x}',b1.hex()]); print(f'segment for load {k}: {a:04x}-{a+len(b1):04x}'); a=a2
    out.append([P['resident_file'][str(k)],f'{a:04x}',b.hex()]); print(f'segment for load {k}: {a:04x}-{a+len(b):04x}, back to {ret[k]:04x}')
json.dump(out,open(sys.argv[3],'w'))
