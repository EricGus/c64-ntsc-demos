import sys,os,math; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU
from eod import unpack
K=.9634; R=[]
o=b'\0'*0x801+unpack(b'\0\0'+open('z1.prg','rb').read()[0x11c:])[2]
f=open('new0.prg','rb').read(); n=b'\0'*0x801+unpack(b'\0\0'+f[f.index(b'\x80\x01\x08',0x11c-2):])[2] if 0 else None
import re
h=f[0x20]|f[0x21]<<8; s=f[len(f)-(0x10000-h):]; n=b'\0'*0x801+unpack(b'\0\0'+s)[2]
for u,ent in ((o,0xe000),(n,0xe000)):
    m=bytearray(65536); m[:len(u)]=u; c=CPU(m); r=[]; skipped=0; prev=None
    while len(r)<2300:
        c.sp=0xfd; c.push(2); c.push(0xff); c.pc=ent; t0=m[0xfe]
        for _ in range(20000):
            if c.pc==0x300: break
            c.step()
        else: raise SystemExit('no return')
        if m[0xfe]==t0: skipped+=1; continue
        r.append(bytes(m[0xd400:0xd419]))
    R.append(r); print('calls that played nothing',skipped)
C=[];oth=0
for p,q in zip(*R):
    for v in (0,7,14):
        a=p[v]|p[v+1]<<8;b=q[v]|q[v+1]<<8
        if a>40 and p[v+4]&0xf0: C.append(abs(1200*math.log2(b/a/K)))
    oth+=sum(p[j]!=q[j] for j in range(25) if j not in(0,1,7,8,14,15))
C.sort(); print('notes',len(C),'median cents off %.2f 99%% %.1f max %.1f'%(C[len(C)//2],C[len(C)*99//100],C[-1]),'other registers differing',oth)
