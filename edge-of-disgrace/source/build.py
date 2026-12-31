import subprocess,sys,re,os
EXTRA=os.environ.get('XD','').split()
from repack import *
def zpmove(b,base,lo,hi,mp):
    """renumber zero page operands in b between lo and hi (straight code only)"""
    L2={0x85,0xa5,0x65,0xe5,0x06,0x26,0x66,0x46,0x05,0x45,0x86,0x84,0xa6,0xa4}; L1={0x0a,0x2a,0x4a,0x18,0x38,0x60,0xca,0xaa,0xe8,0x88}
    p=lo
    while p<=hi:
        o=b[p-base]
        if o in L1:p+=1
        elif o in L2:
            if b[p-base+1] in mp:b[p-base+1]=mp[b[p-base+1]]
            p+=2
        elif o in (0xa9,0x69,0xe9,0xc9,0xd0,0xf0,0x90,0xb0):p+=2
        elif o in (0xad,0x8d,0xae,0xbd,0xee,0x2c,0x20,0x4c):p+=3
        else: raise SystemExit('zpmove %04x: %02x'%(p,o))
def build(src,out,tl):
    d=bytearray(open(src,'rb').read()); T=table(d)
    used=set(c for t in T if t[0] and t[0]!=18 for c in chain(d,*t)[0]); free=[(35,s) for s in range(17) if (35,s) not in used]
    def get(n): o=chain(d,*T[n])[1]; la,dst,u,_=unpack(o); return bytearray(u),dst,la+len(o)-3
    log=[]
    def put(n,u,dst,end): f=pack(dst,bytes(u),end); log.append((n,)+replace(d,n,f,free))
    # part 1: music. wrapper: one call in six is skipped; notes 65 cents lower
    u,dst,end=get(1); w=0x9f20-dst
    assert u[:7]==bytes.fromhex('e6fed002e6ffce') and not any(u[0x9f12-dst:0x9f3e-dst])
    u[0:3]=bytes([0x4c,0x20,0x9f]); u[w:w+0x1e]=bytes.fromhex('ce3d9f1006a9058d3d9f60e6fed002e6ff4c069000000000000000000005'); 
    u[0x9f12-dst:0x9f1e-dst]=bytes.fromhex('ad0ddd4c7ba3a5194a4cc4af')          # ends of scene 1's nmi2 and present
    K=0.9634
    for a in range(0x9f3e,0x9ffe,2):
        v=round((u[a-dst]|u[a-dst+1]<<8)*K); u[a-dst]=v&255;u[a-dst+1]=v>>8
    for i in range(8):                                  # slide steps, signed: low bytes at 9913, high bytes at 991B
        l,h=0x9913+i-dst,0x991b+i-dst; v=u[l]|u[h]<<8; v-=(v&0x8000)*2; v=round(v*K)&0xffff; u[l]=v&255; u[h]=v>>8
    put(1,u,dst,end)
    # part 2: checkerboard zoomer
    u,dst,end=get(2); sh={0x20+i:0x78+i for i in range(8)}; sh.update({0x28:0x76,0x29:0x77})
    zpmove(u,dst,0xa755,0xa826,sh); zpmove(u,dst,0xa828,0xa86f,sh); open('p02.org','wb').write(u)
    subprocess.run(["acme","--maxerrors","3",'-DTL=%d'%tl,*EXTRA,'-l','scene1.sym','scene1.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p02.bin','rb').read(); assert len(v)==len(u),(len(v),len(u)); put(2,v,dst,end)
    # part 3: shrinking box and zoomer with the hand
    u,dst,end=get(3); sh={0x20+i:0x88+i for i in range(10)}
    zpmove(u,dst,0x2c65,0x2d36,sh); zpmove(u,dst,0x2d38,0x2d7f,sh)
    open('p03.org','wb').write(u)
    subprocess.run(["acme","--maxerrors","3",*EXTRA,'-l','scene2.sym','scene2.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p03.bin','rb').read(); assert len(v)==len(u)+128,(len(v),len(u)); put(3,v[:-128],dst,end)
    # part 4: tables; the free 128 bytes behind it hold more of scene 2's code
    u,dst,end=get(4); assert dst+len(u)==0x8f80; 
    for l,h in ((0x8200,0x8300),(0x8a00,0x8b00)):          # heights of hand and star: 160 lines instead of 196
        for i in range(256): x=round((u[l-dst+i]|u[h-dst+i]<<8)*160/196); u[l-dst+i]=x&255; u[h-dst+i]=x>>8
    # the box starts on the checkerboard's edges (8 lines lower, 13 lines further down) and glides to its place in 14 steps
    top=bytes.fromhex('37 37 36 36 35 35 34 34 33 33 33 32 32'); assert u[0x8f2c-dst]==0x32
    for i,y in enumerate(top): u[0x8f20-dst+i]=y; u[0x8f40-dst+i]=0xef-i-y
    put(4,u+v[-128:],dst,end)
    # part 6: closing and opening window with the star; all vertical positions moved to a window of 166 lines
    u,dst,end=get(6); assert dst==0xa000; u=bytearray(u); old=bytes(u); W=lambda a:slice(a-dst,a-dst+256)
    fy=lambda y: round(0x33+(y-0x33)*164/196)
    u[W(0xaa00)]=bytes(fy(y) for y in old[W(0xaa00)]); u[W(0xab00)]=bytes(min(fy(y),0xda) for y in old[W(0xab00)])
    u[W(0xa800)]=bytes(0 if y in (0x33,0xd6) or 0x88<=y<0x9a else 3 for y in range(256))
    u[W(0xa900)]=bytes(6 if y<0x34 or y>=0xd7 else 0 if y in (0x34,0x35,0xd5,0xd6) else 3 for y in range(256))
    ac=bytearray(256)
    for y in range(256):
        if old[0xac00-dst+y]:
            for z in range(fy(y),fy(y+1)+1): ac[z]=old[0xac00-dst+y]
    u[W(0xac00)]=ac
    open('p06.org','wb').write(u)
    subprocess.run(["acme","--maxerrors","3",*EXTRA,'-l','scene3a.sym','scene3a.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p06.bin','rb').read(); assert len(v)==len(u),(len(v),len(u)); put(6,v,dst,end)
    # part 7: plasma with the star
    import starq; starq.make(old[W(0xa700)])
    u,dst,end=get(7); open('p07.org','wb').write(u)
    subprocess.run(["acme","--maxerrors","3",*EXTRA,'-l','scene3b.sym','scene3b.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p07.bin','rb').read(); assert len(v)==len(u),(len(v),len(u))
    subprocess.run(['acme','--maxerrors','3',*EXTRA,'-l','scene4c.sym','scene4c.asm'],check=True,stderr=subprocess.DEVNULL); x=open('p07x.bin','rb').read(); assert len(x)==256 and dst==0xa00
    put(7,x+v,0x900,end)          # with the wide phase of the next scene's box in front
    # part 8: box between the plasmas; part 9: full-width plasma
    u,dst,end=get(8); T8=[48+round((t-47)*0.8) for t in u[0x8ee0-dst:0x8f60-dst]]; u[0x8ee0-dst:0x8f60-dst]=bytes(T8); open('p08.org','wb').write(u)
    subprocess.run(["acme","--maxerrors","3",*EXTRA,'-l','scene4a.sym','scene4a.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p08.bin','rb').read(); assert len(v)==len(u); put(8,v,dst,end)
    u,dst,end=get(9); open('p09.org','wb').write(u)
    subprocess.run(["acme","--maxerrors","3",*EXTRA,'-l','scene4b.sym','scene4b.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p09.bin','rb').read(); assert len(v)==len(u),(len(v),len(u)); put(9,v,dst,end)
    # part 0B: turning block; part 0E: cloth
    u,dst,end=get(0xb); t=0x8700-dst
    for i in range(0x40): u[t+i]=round(110+(u[t+i]-110)*(201-110)/(247-110)) if u[t+i]>110 else u[t+i]   # starts with the height of the NTSC plasma
    open('p0b.org','wb').write(u); subprocess.run([sys.executable,'gen5a.py'],check=True)
    subprocess.run(["acme","--maxerrors","3",*EXTRA,'-l','scene5a.sym','scene5a.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p0b.bin','rb').read(); assert len(v)==len(u),(len(v),len(u)); put(0xb,v,dst,end)
    u,dst,end=get(0xe); open('p0e.org','wb').write(u)
    subprocess.run(["acme","--maxerrors","3",*EXTRA,'-l','scene5b.sym','scene5b.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p0e.bin','rb').read(); assert len(v)==len(u),(len(v),len(u)); put(0xe,v,dst,end)
    u,dst,end=get(0xd); open('p0d.org','wb').write(u)
    subprocess.run(["acme",'scene5c.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p0d.bin','rb').read(); assert len(v)==len(u),(len(v),len(u)); put(0xd,v,dst,end)
    # scene 6: parts 0F, 10, 11, 15; tunes in parts 13 and 14
    import tunes
    def asm(n,name,org,binf,grow=0,up=0):
        u,dst,end=get(n); open(org,'wb').write(u)
        if name in('scene6a','scene6d'): subprocess.run([sys.executable,'gen5a.py',org,'%x'%dst,{'scene6a':'aa4c','scene6d':'b24c'}[name],name+'_code.asm'],check=True)
        subprocess.run(["acme","--maxerrors","3",*EXTRA,'-l',name+'.sym',name+'.asm'],check=True,stderr=subprocess.DEVNULL); v=open(binf,'rb').read(); assert len(v)==len(u)+grow,(name,len(v),len(u)); put(n,v,dst,end+up)
    # the tunes, parts 13 and 14, travel in part 11; their sectors are free now
    for n,f in ((0x13,tunes.tune13),(0x14,tunes.tune14)): open('p%x.bin'%n,'wb').write(f(get(n)[0])); free[:0]=chain(d,*T[n])[0]
    asm(0xf,'scene6a','p0f.org','p0f.bin'); asm(0x10,'scene6c','p10.org','p10.bin'); asm(0x11,'scene6b','p11.org','p11.bin',0x200)
    asm(0x15,'scene6d','p15.org','p15.bin')
    # scene 7: part 16, and part 17 (the outline, up to $8BFF)
    asm(0x16,'scene7a','p16.org','p16.bin'); asm(0x17,'scene7b','p17.org','p17.bin',0x4e0)
    # scene 8: part 18 (opening) and part 19 (plasma)
    asm(0x18,'scene8a','p18.org','p18.bin'); open('p19.org','wb').write(get(0x19)[0]); subprocess.run([sys.executable,'gen8.py'],check=True); asm(0x19,'scene8b','p19.org','p19.bin')
    # scene 9: part 1A (wipe in), 1C (plasma), 1D (wipe out), 1E (outline)
    asm(0x1a,'scene9a','p1a.org','p1a.bin'); asm(0x1c,'scene9c','p1c.org','p1c.bin',0x80); asm(0x1d,'scene9d','p1d.org','p1d.bin',0x10); asm(0x1e,'scene9e','p1e.org','p1e.bin',0x530)
    # scene 10: part 1F (lines), 20 (two pictures), tunes in parts 22 and 24
    asm(0x1f,'scene10a','p1f.org','p1f.bin')
    for n in (0x26,0x28,0x34,0x07,0x0c):                     # unchanged, packed tighter
        u,dst,end=get(n); c=chain(d,*T[n])[0]; put(n,u,dst,end); free[:0]=c[log[-1][1]:]
    for n in (0x25,0x23,0x21):                          # mostly pictures, packed tighter: their last sectors become free
        u,dst,end=get(n); c=chain(d,*T[n])[0]
        if n==0x25:                                     # scene 11: checkerboard floor
            open('p25.org','wb').write(u); subprocess.run(['acme','-l','scene11.sym','scene11.asm'],check=True,stderr=subprocess.DEVNULL); subprocess.run([sys.executable,'floor11.py','p25.bin','p25x.bin'],check=True); v=open('p25x.bin','rb').read(); assert len(v)==len(u); u=v
        put(n,u,dst,end); free[:0]=c[log[-1][1]:]
    asm(0x2c,'scene12a','p2c.org','p2c.bin')              # scene 12: lines, then logo and scroller
    open('p2d.org','wb').write(get(0x2d)[0]); subprocess.run([sys.executable,'gen12.py'],check=True); asm(0x2d,'scene12b','p2d.org','p2d.bin')
    open('p2f.org','wb').write(get(0x2f)[0]); subprocess.run([sys.executable,'gen12c.py'],check=True); asm(0x2f,'scene12c','p2f.org','p2f.bin')
    u,dst,end=get(0x2e); put(0x2e,tunes.tune2e(u),dst,end)
    for n,f in ((0x22,tunes.tune22),(0x24,tunes.tune24),(0x30,tunes.tune30)): u,dst,end=get(n); put(n,f(u),dst,end)
    u,dst,end=get(0x2b); assert u[0x10ad-dst:0x10b2-dst]==bytes.fromhex('a9008d12d0'); u[0x10ae-dst]=16   # before scene 12: line 0 was missed when the music took long
    c=chain(d,*T[0x2b])[0]; put(0x2b,u,dst,end); free[:0]=c[log[-1][1]:]
    # scenes 13-15: textures in the window (31, 32), solids (33) with their tune (35), bars (36), face (37), rotating face (38), eye with FLIP DISK (39)
    def scene(n,name,grow=0):
        u,dst,end=get(n); c=chain(d,*T[n])[0]; open('p%02x.org'%n,'wb').write(u)
        if n==0x38: subprocess.run([sys.executable,'gen16.py','p38.org','p38.gen'],check=True)
        subprocess.run(['acme',*EXTRA,'-l',name+'.sym',name+'.asm'],check=True,stderr=subprocess.DEVNULL); v=open('p%02x.bin'%n,'rb').read()
        assert len(v)==len(u)+grow,(name,len(v),len(u)); put(n,v,dst,end); free[:0]=c[log[-1][1]:]
    u,dst,end=get(0x35); c=chain(d,*T[0x35])[0]; put(0x35,tunes.tune35(u),dst,end); free[:0]=c[log[-1][1]:]
    for a in ((0x31,'scene13a'),(0x32,'scene13b'),(0x33,'scene14a'),(0x36,'scene15a',0x40),(0x37,'scene15b'),(0x38,'scene16a'),(0x39,'scene17a')): scene(*a)
    asm(0x20,'scene10b','p20.org','p20.bin',0x1c0,0x1c0)   # unpacks onto itself: the packed file moves up with the end
    # part 0, the script: parts 13 and 14 and the change to the interim tune are done by part 11 itself
    t2=int(re.search(r'^tune2\t= \$(\w+)',open('scene6b.sym').read(),re.M)[1],16)
    u,dst,end=get(0); a=0x566-dst; assert u[a:a+27]==bytes.fromhex('a913200002a0b0a215208107a9c020060aa915200002a914200002')
    u[a:a+27]=bytes.fromhex('a915200002')+bytes([0x20,t2&255,t2>>8])+b'\xea'*19; put(0,u,dst,end)
    # boot file: unpacked, with the NTSC loader
    subprocess.run([sys.executable,'mkboot.py'],check=True); f=open('n.prg','rb').read()
    i=next(off(18,1)+k for k in range(0,256,32) if d[off(18,1)+k+2]==0xc2 and (d[off(18,1)+k+3],d[off(18,1)+k+4])==(18,2))
    c,_=chain(d,18,2); n=(len(f)+253)//254
    while len(c)<n: c.append(free.pop(0))
    for k,(t,s) in enumerate(c):
        x=f[k*254:k*254+254]; h=bytes(c[k+1]) if k+1<n else bytes([0,len(x)+1]); d[off(t,s):off(t,s)+256]=(h+x).ljust(256,b'\0')
    d[i+30]=n; log.append(('boot',n))
    open(out,'wb').write(d); print('parts (number, sectors, old size):',log,'free left',len(free)); return d
if __name__=='__main__': build(sys.argv[1],sys.argv[2],int(sys.argv[3],0) if len(sys.argv)>3 else 11376-65*6)
