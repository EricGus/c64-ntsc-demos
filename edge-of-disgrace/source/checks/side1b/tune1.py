import sys,os,math; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU
from eod import *
def part(f):
    d=open(f,'rb').read(); T=table(d); return bytes(unpack(chain(d,*T[1])[1])[2])
R=[]; o,f=part('1b.d64'),part('v1.d64'); print([hex(0x9000+i) for i in range(len(o)) if o[i]!=f[i]][:60])
f=bytearray(f); f[:3]=o[:3]
for u in (o,f):
    m=bytearray(65536); m[0x9000:0x9000+len(u)]=u; c=CPU(m); r=[]
    for _ in range(9000):
        c.sp=0xfd; c.push(0x02); c.push(0xff); c.pc=0x9000
        for _ in range(20000):
            if c.pc==0x300: break
            c.step()
        r.append(bytes(m[0xd400:0xd419]))
    R.append(r)
cents=[]; diff=0
for a,b in zip(*R):
    for i in range(25):
        if i%7<2 and i<21: continue
        diff+=a[i]!=b[i]
    for v in(0,7,14):
        x=a[v]|a[v+1]<<8; y=b[v]|b[v+1]<<8
        if x>60 and y: cents.append((1200*math.log2(y/x*1022727/985248),x))
z=sorted(c for c,x in cents); print('other registers different',diff,'cents median %.2f 1%% %.1f 99%% %.1f min %.1f max %.1f'%(z[len(z)//2],z[len(z)//100],z[len(z)*99//100],z[0],z[-1]))
import collections
k=collections.Counter(); n=0
for i,(a,b) in enumerate(zip(*R)):
    for v in(0,7,14):
        x=a[v]|a[v+1]<<8; y=b[v]|b[v+1]<<8
        if x>60 and y and abs(1200*math.log2(y/x*1022727/985248))>3: k[(v//7,x,y,'%02x'%a[v+4])]+=1; n+=1
print(n,k.most_common(12))
