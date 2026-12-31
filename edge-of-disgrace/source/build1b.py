"""build1b.py ORIGINAL-1b.d64 OUT.d64 : side 1b of Edge of Disgrace for NTSC. Needs acme, ./packer, b1b.bin (loader, unpacked)"""
import subprocess,sys,os
from repack import *
from tunes import slides2,scale16
import repack; repack.LOW={}
DEF=dict(K3=0x34,N3=3,D0=1,D1=3,D2=2,D3=2)      # delays, found by comparing with PAL
K=0.9634; TLO=0x9f3e
def notes(u,o,n=96):
    for i in range(n): a=o+2*i; v=round((u[a]|u[a+1]<<8)*K); u[a]=v&255; u[a+1]=v>>8
def build(src,out):
    d=bytearray(open(src,'rb').read()); T=table(d); used=set(c for t in T if t[0] and t[0]!=18 for c in chain(d,*t)[0])
    free=[(35,s) for s in range(17) if (35,s) not in used]; log=[]
    def get(n): o=chain(d,*T[n])[1]; la,dst,u,_=unpack(o); return bytearray(u),dst,la+len(o)-3
    def put(n,u,dst,end): f=pack(dst,bytes(u),end); log.append(('%02X'%n,)+replace(d,n,f,free))
    def asm(n,name,grow=0,move=None):
        u,dst,end=get(n)
        if n==28:                                        # table of products: pages A1-AC are moved to D0-DB
            for lo,hi in ((0x15f0,0x176f),(0x17d8,0x1ad2),(0x1ad3,0x1cd3)):
                for a in range(lo+2-dst,hi-dst):
                    if u[a-2] in (0xbd,0xb9,0xbc,0xbe) and u[a-1]==0 and 0xa1<=u[a]<=0xac: u[a]+=0x2f
        open('p%02x.org'%n,'wb').write(u)
        if n==8: open('p08init.bin','wb').write(u[0xd0b-0x900:0xd9a-0x900])
        subprocess.run(['acme','--maxerrors','3','-l',name+'.sym',*['-D%s=%d'%x for x in DEF.items()],name+'.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p%02x.bin'%n,'rb').read()
        g=len(v)-len(u) if grow is None else grow; assert len(v)==len(u)+g,(name,len(v),len(u)); put(n,v,dst,end+(g if move is None else move))
    for n in(0x0e,0x0f,0x10,0x11,0x14,0x17,0x1a,0x1c): u,dst,end=get(n); open('u%02x.bin'%n,'wb').write(bytes([dst&255,dst>>8])+u)      # for mksrc.py
    # part 01: tune. Wrapper at $9F20 leaves out one call in six; notes and slides for the NTSC clock
    u,dst,end=get(1); assert u[:7]==bytes.fromhex('e6fed002e6ffce') and not any(u[0xf20:0xf3e])
    u[0:3]=bytes([0x4c,0x20,0x9f]); u[0xf20:0xf3e]=bytes.fromhex('ce3d9f1006a9058d3d9f60e6fed002e6ff4c069000000000000000000005')
    notes(u,TLO-dst)
    for x in slides2(u,0x9000,0x986d,0x9970,0x9977): scale16(u,0x86e+x,0x86d+x)
    put(1,u,dst,end)
    asm(0,'b0'); asm(2,'b1a')
    # scene 2: opening box, plasma, closing box
    asm(4,'b2a'); asm(5,'b2b'); asm(7,'b2c')
    # scene 3: tiled picture
    asm(8,'b3',grow=77,move=0)       # packed at the top of memory: its end can't move
    # scene 4: box, big picture. b4a's labels are used by b4b
    asm(9,'b4a',grow=0x80,move=0); asm(10,'b4b')
    # tunes 0C ($E800, plays while the next one loads over $9F20), 0D and 19 ($9000): shared counter $9F3D and note table $9F3E, wrappers behind them
    for n,base,tab,lo,hi in ((12,0xe800,0xec1a,0,0),(13,0x9000,0x989e,0x9979,0x999d),(25,0x9000,0x98b1,0x99c8,0x99cf)):
        u,dst,end=get(n); assert u[:7]==bytes.fromhex('e6fed002e6ffce') and dst==base
        for x in (range(4,0x1c,4) if n==12 else slides2(u,base,tab,lo,hi)): scale16(u,tab-base+1+x,tab-base+x)
        w=base+len(u); u[0:3]=bytes([0x4c,w&255,w>>8]); u+=bytes.fromhex('ce3d9f1006a9058d3d9f60e6fed002e6ff4c06')+bytes([base>>8]); put(n,u,dst,end)
    # scene 5: box, zoomer with balls (sources made by mksrc.py)
    for c in ('ed5a','ed5b'): subprocess.run([sys.executable,'-B','mksrc.py',c],check=True)
    asm(14,'b5a'); asm(15,'b5b')
    # scene 6: box
    subprocess.run([sys.executable,'-B','mksrc.py','ed10'],check=True); asm(16,'b6a')
    # scene 6: zoomer
    subprocess.run([sys.executable,'-B','mksrc.py','ed11'],check=True); asm(17,'b6b')
    # scene 7: falling box
    subprocess.run([sys.executable,'-B','mksrc.py','ed14'],check=True); asm(20,'b7a'); asm(22,'b7c')
    # scene 8: green box shakes, falls
    subprocess.run([sys.executable,'-B','mksrc.py','ed17'],check=True); asm(23,"b8a",grow=None,move=0)
    subprocess.run([sys.executable,'-B','mksrc.py','ed1a'],check=True); asm(26,'b8b')
    # scene 8: dot figures
    asm(28,'b8c')
    # scene 9: fade, small stars, big star and closing picture
    asm(29,'b9d'); asm(30,'b9e'); asm(31,'b9f')
    # tune 15 ($1800, plays while tune 19 is loaded): slides and the detuned second voice. Its counter is in part 16
    u,dst,end=get(21); assert u[:7]==bytes.fromhex('e6fed002e6ffce') and u[0x286:0x288]==b'\x69\x30'
    for x in (4,8,12): scale16(u,0x54e+x,0x54d+x)
    u[0x287]=0x2e; put(21,u,dst,end)
    # boot file: unpacked, with the NTSC loader
    subprocess.run([sys.executable,'mkboot1b.py'],check=True); f=open('n.prg','rb').read()
    i=next(off(18,1)+k for k in range(0,256,32) if d[off(18,1)+k+2]==0xc2 and (d[off(18,1)+k+3],d[off(18,1)+k+4])==(18,2))
    c,_=chain(d,18,2); n=(len(f)+253)//254
    while len(c)<n: c.append(free.pop(0))
    for k,(t,s) in enumerate(c):
        x=f[k*254:k*254+254]; h=bytes(c[k+1]) if k+1<n else bytes([0,len(x)+1]); d[off(t,s):off(t,s)+256]=(h+x).ljust(256,b'\0')
    d[i+30]=n; log.append(('boot',n))
    print([(n,len(chain(d,*T[n])[1])%254) for n in range(32) if n!=3])
    open(out,'wb').write(d); print(log,'free sectors left',len(free))
if __name__=='__main__': build(sys.argv[1],sys.argv[2])
