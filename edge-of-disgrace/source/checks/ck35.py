import sys,os,math; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU
K=.9634; R=[]
o=open('u35.bin','rb').read(); f=bytearray(open('p35.bin','rb').read()); f[:3]=o[:3]
for u in (o,f):
    m=bytearray(65536); m[0x8000:0x8000+len(u)]=u; m[0xff]=0x58; m[0xfe]=0x28; c=CPU(m); r=[]
    for _ in range(3200):
        c.sp=0xfd; c.push(2); c.push(255); c.pc=0x8000
        for _ in range(20000):
            if c.pc==0x300: break
            c.step()
        else: raise SystemExit('no return')
        r.append(bytes(m[0xd400:0xd419]))
    R.append(r)
C=[];oth=0
for i,(p,q) in enumerate(zip(*R)):
    for v in (0,7,14):
        a=p[v]|p[v+1]<<8;b=q[v]|q[v+1]<<8
        if a>40 and p[v+4]&0xf0: C.append((abs(1200*math.log2(max(b,1)/a/K)),i,v,a,b))
    oth+=sum(p[j]!=q[j] for j in range(25) if j not in(0,1,7,8,14,15))
C.sort(); print('values',len(C),'median cents',round(C[len(C)//2][0],2),'99%',round(C[len(C)*99//100][0],1),'worst',C[-4:],'other registers differ',oth)
