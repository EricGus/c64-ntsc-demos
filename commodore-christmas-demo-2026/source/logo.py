# logo.py ORIGINAL.d64 IN.d64 OUT.d64 : the drifting Commodore logo (code at $2000-$2B33) for 65-cycle lines
#  Demo file 9 is that code as a stand-alone packed block; another part unpacks it later, so it is patched and packed again.
#  File 10 continues at $2B34 and copies bytes from the code in front of it while unpacking, so it is packed again as well.
#  The side borders open only when the 40-to-38-column write to $D016 is on the same cycle of every line. All delays that
#  make up a 63-cycle line get 2 more cycles; the frame's start is synchronized again and $230A sets where the lines begin.
import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from bflib import *
import bflib
FILE,CONST=9,0x3e
COPY='38a928e535305df05bc9289002a92818e53630508537a62cca8638a9008535a538c919b035aaa52be9001002a900187dd0068d7928bde90669008d7a28a635bd262d65368d7628bd2d2d69008d7728a437b9ffff99ffff8810f7e638e635a535c907d0bb60ea'
def patch(data,const=CONST):
    m=bytearray(data); a=lambda x:x-0x2000
    def put(ad,old,new):
        o,n=bytes.fromhex(old),bytes.fromhex(new); assert len(o)==len(n) and m[a(ad):a(ad)+len(o)]==o,hex(ad); m[a(ad):a(ad)+len(n)]=n
    # line sync before the timer starts: 2 cycles more between its $D012 reads; the delay after it makes room
    s=bytes(m[a(0x214a):a(0x2174)])
    assert s==bytes.fromhex('a00a88d0fd e8ec12d0 ea f003 ea 2424 a00988d0fd eaea e8ec12d0 ea f002 2424 a00a88d0fd e8ec12d0 d000')
    n=bytes.fromhex('a00a88d0fd ea e8ec12d0 ea f003 ea 2424 a00988d0fd eaeaea e8ec12d0 ea f002 2424 a00a88d0fd ea e8ec12d0 d000')
    n+=b'\xea'*(0x31-len(n)); m[a(0x214a):a(0x217b)]=n
    put(0x217b,'a93e','a940')                      # line timer: 65 cycles
    m[a(0x230a)]=const
    put(0x2540,'eaeaeaea','4868243e')              # the delay each line calls: +2 (PHA, PLA, BIT $3E)
    put(0x23fc,'eaeaeaea','4868243e')              # two lines with a delay of their own: +2
    put(0x2475,'eaeaea0400','48680c0000')
    put(0x237b,'ea'*22,'ea'*22)
    body=bytes(m[a(0x2391):a(0x2528)]); k=b'\x9d\x16\xd0'; assert body.count(k)==5
    m[a(0x238c):a(0x2528)]=body.replace(k,b'\xea'+k)   # five badlines: +2; the code starts 5 bytes earlier, in the delay before it
    assert m[a(0x238f)]==0x8d; put(0x2a99,'8d95238e9623','8d90238e9123')     # writes the operand of that first STA
    put(0x2a49,'a9ff','a9c8'); put(0x2ab3,'a9ff','a9c8')                     # hidden sprites: X $1FF is visible on NTSC, $1C8 isn't
    put(0x29e6,'69d8','69e0'); put(0x2b0d,'69e0','69e8')                     # left of the screen: X runs to $1FF on NTSC, not $1F7
    # 16 single stores as a loop, so that the packed file does not grow: other code follows it in memory
    old=''.join('8d%02x298d%02x29'%(0x42+7*i,0x7d+7*i) for i in range(8))
    put(0x28ca,old,'a231 9d4229 9d7d29 cacacacacacaca 10f1'.replace(' ','')+'ea'*31)  # X=49; both; 7 DEX; until below 0
    new=bytes.fromhex(COPY); assert len(new)==0x288a-0x2824 and m[a(0x2824):a(0x2829)]==bytes.fromhex('38a928e535') and m[a(0x2889)]==0x60
    m[a(0x2824):a(0x288a)]=new                      # faster copy to the screen, see logocopy.asm
    return bytes(m)
def unpack_end(c,before=b''):
    # like bflib.unpack, for a block that ends with an end code (gamma value 256); before: what is in memory in front of it
    r=Rd(c,2); out=bytearray(before); items=[]; last=1
    def lit(): k=r.gamma(); out.extend(c[r.p:r.p+k]); r.p+=k; items.append(('L',k))
    lit(); prevlit=True
    while True:
        assert r.p<=len(c)
        if r.bit():
            v=r.gamma()
            if v>=256: return c[0]|c[1]<<8,bytes(out[len(before):]),items,r.p
            lo=r.byte(); last=((v-1)<<7|lo>>1)+1; k=(r.gamma(1) if lo&1 else r.gamma(0))+1; items.append(('N',last,k))
        elif prevlit: k=r.gamma(); items.append(('R',last,k))
        else: lit(); prevlit=True; continue
        for _ in range(k): out.append(out[-last])
        prevlit=False
def pack_end(dst,data,items):
    w=Wr(); w.byte(dst&255); w.byte(dst>>8); p=0
    for i,it in enumerate(items):
        if it[0]=='L':
            if i: w.bit(0)
            w.gamma(it[1]); w.o+=data[p:p+it[1]]; p+=it[1]
        elif it[0]=='R': w.bit(0); w.gamma(it[2]); p+=it[2]
        else:
            w.bit(1); w.gamma((it[1]-1>>7)+1); lo=(it[1]-1&127)<<1; k=it[2]-1; w.byte(lo|(k==1))
            if k>1: w.gamma(k,False)
            p+=it[2]
    assert p==len(data); w.bit(1); w.gamma(256); return bytes(w.o)
def glen(v): return 2*(v.bit_length()-1)+1 if v<256 else 0
def parse(d,start=0,K=24,run=48,maxoff=8192):
    # d[:start] is what is in memory already
    # shortest encoding (in bits) by dynamic programming over (position, last item was a literal run, last offset kept per state)
    n=len(d); INF=1<<30
    from collections import defaultdict
    # state at p: L[p]=(cost,lastoff,back) after literals; M[p]=dict lastoff->(cost,back) after a match, pruned to the cheapest few
    M=[dict() for _ in range(n+1)]; L=[dict() for _ in range(n+1)]
    idx=defaultdict(list)
    def prune(t):
        return dict(sorted(t.items(),key=lambda x:x[1][0])[:K])
    def rel(T,p,o,c,bk):
        x=T[p].get(o)
        if x is None or c<x[0]: T[p][o]=(c,bk)
    for q in range(start): idx[d[q]].append(q)
    for k in range(1,min(n-start,255)+1): rel(L,start+k,1,glen(k)+8*k,(None,0,1,('L',k)))
    for p in range(start+1,n):
        idx[d[p-1]].append(p-1)
        M[p]=prune(M[p]); L[p]=prune(L[p]); best=min([x for x in M[p].items()]+[x for x in L[p].items()],key=lambda x:x[1][0],default=None)
        if best is None: continue
        if M[p]:
            for o,(c,_) in M[p].items():
                for k in range(1,min(n-p,run)+1): rel(L,p+k,o,c+1+glen(k)+8*k,('M',p,o,('L',k)))
        for o,(c,_) in L[p].items():
            if o<=p:
                k=0
                while p+k<n and k<255 and d[p+k]==d[p+k-o]:
                    k+=1; rel(M,p+k,o,c+1+glen(k),('L',p,o,('R',o,k)))
        bo,(bc,_)=best; bt='M' if best[0] in M[p] and M[p][bo][0]==bc else 'L'
        for q in reversed(idx[d[p]]):
            o=p-q
            if o>maxoff: break
            k=1
            while p+k<n and k<255 and d[p+k]==d[q+k]: k+=1
            ob=1+glen((o-1>>7)+1)+8
            for j in range(2,k+1): rel(M,p+j,o,bc+ob+max(0,glen(j-1)-1),(bt,p,bo,('N',o,j)))
    T,(o,(c,bk))=min([('M',x) for x in M[n].items()]+[('L',x) for x in L[n].items()],key=lambda t:t[1][1][0])
    items=[]; p=n
    while True:
        items.append(bk[3])
        if bk[0] is None: break
        p,T,o=bk[1],bk[0],bk[2]; bk=(M if T=='M' else L)[p][o][1]
    return items[::-1]
if __name__=='__main__':
    O=open(sys.argv[1],'rb').read(); st=stream(O); la,ln,pos=files(O)[FILE]; c=st[pos:pos+ln]; dst,data,items,used=unpack_end(c)
    assert dst==0x2000 and len(data)==0xb34 and pack_end(dst,data,items)==c[:used]
    new=patch(data); p=pack_end(dst,new,parse(new)); assert unpack_end(p)[:2]==(dst,new)
    la2,ln2,pos2=files(O)[FILE+1]; c2=st[pos2:pos2+ln2]; d2,rest,it2,used2=unpack_end(c2,data); assert d2==dst+len(data) and pack_end(d2,rest,it2)==c2[:used2]
    # two BMIs in it are not needed, the unsigned compares after them catch the same values; as NOPs they pack smaller
    rest=bytearray(rest)
    for x,o in ((0x2b95,'3024c919b020'),(0x2ba2,'3017c928b013')): assert rest[x-d2:x-d2+6]==bytes.fromhex(o); rest[x-d2:x-d2+2]=b'\xea\xea'
    rest=bytes(rest); q=pack_end(d2,rest,parse(new+rest,len(new),200,40)); assert unpack_end(q,new)[:2]==(d2,rest)
    print(f'logo: file {FILE} {ln} -> {len(p)} bytes, file {FILE+1} {ln2} -> {len(q)} bytes (used {used2})'); assert len(p)<=ln and len(q)<=used2
    p+=bytes(ln-len(p)); q+=bytes(used2-len(q))+c2[used2:]
    D=open(sys.argv[2],'rb').read(); R,n,o,w=rebuild(D,{FILE:(p,la),FILE+1:(q,la2)}); open(sys.argv[3],'wb').write(R); print(f'stream: {o} -> {w} sectors')
