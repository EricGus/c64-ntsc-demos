"""emu.py : run every tune's player offline. use: log how speed-table entries are used. cmp: original vs. patched."""
import sys,os,re,math,collections,multiprocessing as mp
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import cpu,build
SH={(1,26):0xC00-0x5000}; BASE={(1,13):0x2000,(2,1):0x3000}
LEN={(1,0):2500,(1,13):160,(1,14):5800,(1,26):2150,(1,33):8000,(2,1):400,(2,0):3500,(2,8):5700,(2,14):5600,(2,25):6000}
def mem(f,pl=()):
    s,o=build.raw(*f); m=bytearray(65536); o=bytearray(o)
    for a,old,new in pl: o[a-s:a-s+len(new)]=new
    d=SH.get(f,0); o=o[:0x10000-s-d]; m[s+d:s+d+len(o)]=o; return m
def run(f,pl,n,log=None):
    """-> list per call: SID registers after the call, or None if the player skipped it; set of written addresses"""
    c=cpu.CPU(mem(f,pl)); m=c.m; b=BASE.get(f,0xC00); hit=[0]; W=set()
    def wh(a,v):
        if a>=0xd400 and a<0xd419: hit[0]+=1
        elif not 0x100<=a<0x200: W.add(a)
    c.whook=wh
    if log is not None:
        def rh(a):
            if log[0]<=a<log[1]: log[2][(a,(c.pc-3)&0xffff)]+=1
        c.rhook=rh
    def call(a,A=0):
        c.a=A;c.x=c.y=0;c.sp=0xf0;c.push(0xff);c.push(0xfe);c.pc=a;k=0
        while c.pc!=0xffff:
            c.step();k+=1
            assert k<20000,(f,hex(c.pc))
    call(b); out=[]
    for i in range(n):
        hit[0]=0; call(b+3); out.append(bytes(m[0xd400:0xd419]) if hit[0] else None)
    return out,W
def tab(f):
    m=mem(f);b=BASE.get(f,0xC00);c=bytes(m[b:b+0x700]);u=lambda z:int.from_bytes(z,'little')
    r=u(re.search(rb'\xb9(..)\x85\xfe\x4c',c,re.S)[1]); l=max(x for x in(u(q[1]) for q in re.finditer(rb'\xb9(..)\x85\xff',c,re.S)) if 0<r-x<30); return l,r
def use(f):
    l,r=tab(f);C=collections.Counter();run(f,(),LEN[f],(l,2*r-l+1,C));m=mem(f)
    d=collections.defaultdict(dict)
    for (a,pc),n in sorted(C.items()): d[('L',a-l) if a<=r and a-l<=r-l and a!=r+0 or a<r else ('R',a-r)][hex(pc)]=n
    return f,'L %04x R %04x n %d'%(l,r,r-l),{k[0]+str(k[1])+'=%02x'%m[(l if k[0]=='L' else r)+k[1]]:v for k,v in d.items()}
if __name__=='__main__' and sys.argv[1]=='use':
    with mp.Pool(5) as p:
        for x in p.imap(use,[(1,0),(1,13),(1,14),(1,26),(2,14)]): print(*x,sep='\n   ')
