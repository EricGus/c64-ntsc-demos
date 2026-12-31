# cmpmusic.py ORIGINAL.d64 NEW.d64 : plays the tune of both disks in a 6502 emulator, 20000 calls, and compares every
# note with PAL (after the clock difference) and every other SID register. Takes about 15 seconds.
import sys,os,math,collections; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import cpu; from bflib import *
def tune(p):
    D=open(p,'rb').read(); st=stream(D); la,ln,pos=files(D)[4]; r=unpack_file(st[pos:pos+ln],la)
    m=bytearray(65536); m[r[0]:r[0]+len(r[1])]=r[1]; m[0x1fa4:0x1fa7]=b'\xea'*3; c=cpu.CPU(m); return c
def call(c,a):
    c.a=c.x=c.y=0;c.sp=0xf0;c.push(0xff);c.push(0xfe);c.pc=a
    while c.pc!=0xffff: c.step()
o=tune(sys.argv[1]); n=tune(sys.argv[2])
call(o,0x1fa7); call(n,0x1fa7); print('play vector',n.m[0xc03:0xc06].hex())
R=985248/1022727; C=collections.Counter(); bad=collections.Counter(); other=0; k=0; skips=[]
for i in range(20000):
    call(o,0x0c03)
    while True:
        n.cyc=0; call(n,0x0c03); k+=1
        if n.cyc>60: break
        skips.append(k)
    for v in(0,7,14):
        a=o.m[0xd400+v]|o.m[0xd401+v]<<8; b=n.m[0xd400+v]|n.m[0xd401+v]<<8
        if a<64: continue
        c=1200*math.log2(max(b,1)/(a*R)); C[round(c)]+=1
        if abs(c)>15: bad[(v//7,a,b)]+=1
    for r in range(25):
        if r%7<2 and r<21: continue
        if o.m[0xd400+r]!=n.m[0xd400+r]: other+=1
print('calls',i+1,'skipped',len(skips),'spacing',set(b-a for a,b in zip(skips,skips[1:])))
T=sum(C.values()); print('within 5 cents %.2f%%, 15 cents %.2f%%'%(100*sum(v for c,v in C.items() if abs(c)<=5)/T,100*sum(v for c,v in C.items() if abs(c)<=15)/T),'worst',min(C),max(C)); print('other registers differ',other); print(bad.most_common(10))
