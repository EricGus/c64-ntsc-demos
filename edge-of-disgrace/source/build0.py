"""build0.py ORIGINAL-0.d64 OUT.d64: NTSC version of the opening on disk 0"""
import sys,subprocess
from eod import *
from repack import pack
from tunes import scale16
d=bytearray(open(sys.argv[1],'rb').read()); c,f=chain(d,1,0); H=0x11c
u=bytearray(unpack(b'\0\0'+f[H:])[2]); assert len(u)==0xfeff-0x800
B=[]
for fill in (0,255):                                               # bytes that are the same with both fill values are defined
    open('t.asm','w').write(open('disk0.asm').read().replace('!initmem 0','!initmem %d'%fill))
    subprocess.run(['acme','-f','plain','-o','t%d.bin'%fill,'-l','disk0.sym','t.asm'],check=True); B.append(open('t%d.bin'%fill,'rb').read())
n=0
for i,(p,q) in enumerate(zip(*B)):
    if p==q: u[0xbc8-0x801+i]=p; n+=1
print('bytes patched',n)
E=lambda a:a-0x801
for x in range(4,0x30,4): scale16(u,E(0xe5fa)+x,E(0xe5f9)+x)       # slides
for a in range(0xe820,0xe8e0,2):                                   # notes
    v=round((u[E(a)]|u[E(a+1)]<<8)*.9634); u[E(a)]=v&255; u[E(a+1)]=v>>8
for a in (0xea30,0xea32): v=round((u[E(a)]|u[E(a+1)]<<8)*1.117); u[E(a)]=v&255; u[E(a+1)]=v>>8   # turning speed: 15 drawings a second, not 16.7
v=round((u[E(0xf895)]|u[E(0xf896)]<<8)*1.117); u[E(0xf895)]=v&255; u[E(0xf896)]=v>>8
s=pack(0x801,bytes(u),0xffff)[2:]; print('packed',len(s),'was',len(f)-H)
# the unpacker copies whole pages from the file to the end of memory: same place for the stream's end
h=bytearray(f[:H]); old=len(f)-H; delta=old-len(s); assert delta>=0
la=int.from_bytes(h[0x21:0x23],'little')
g=h+bytes(delta)+s                                                 # stream ends where it ended before
z=h.find(bytes([(0x10000-old)&255,(0x10000-old)>>8])); print('pointer at',hex(z)); h2=0x10000-len(s); g[z]=h2&255; g[z+1]=h2>>8
for i,(t,sec) in enumerate(c): k=g[i*254:i*254+254]; d[off(t,sec)+2:off(t,sec)+2+len(k)]=k
import extras
for (t0,s0),edit in (((7,17),extras.note),((10,11),extras.soundtrack)):
    c,f=chain(d,t0,s0); g,m=extras.fix(f,edit); assert len(g)==len(f); open('new_%s.prg'%edit.__name__,'wb').write(g); open('new_%s.mem'%edit.__name__,'wb').write(m)
    for i,(t,sec) in enumerate(c): k=g[i*254:i*254+254]; d[off(t,sec)+2:off(t,sec)+2+len(k)]=k
open(sys.argv[2],'wb').write(d); open('new0.prg','wb').write(g)
