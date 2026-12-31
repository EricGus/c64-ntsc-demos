"""mus7.py: plays all tunes of the soundtrack offline, original and corrected, and compares them. Also used by build7."""
import sys,os,re,math,collections; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU
from multiprocessing import Pool
K=.9634
O=open('m7.mem','rb').read()
T=[O[0xcdf9+i]|O[0xce0a+i]<<8 for i in range(17)]; A=[O[0xce1b+i]|O[0xce2c+i]<<8 for i in range(17)]
SL={}
for g in re.finditer(rb'\x18\x7d(..)\x8d..\xad..\x7d(..)\x8d',O,re.S): SL[g.start()+1]=(int.from_bytes(g[1],'little'),int.from_bytes(g[2],'little'))
def play(a):
    mem,idx=a; m=bytearray(mem); m[0xd0:0xee]=O[0xce4e:0xce6c]; c=CPU(m); out={}; used=set()   # $CE4E: pointers of the recorded tune (9); fr=collections.Counter()
    for i in idx:
        m[0xfe]=T[i]&255; m[0xff]=T[i]>>8; r=[]
        for _ in range(T[i+1]-T[i]):
            c.sp=0xfd; c.push(2); c.push(0xff); c.pc=A[i]
            for _ in range(20000):
                p=c.pc
                if p==0x300: break
                if p in SL: used.add((SL[p][1],c.x))
                c.step()
            else: raise SystemExit('no return %x'%A[i])
            r.append(bytes(m[0xd400:0xd419]))
        out[i]=r
    return out,used
JOBS=[[i] for i in range(16) if i not in(8,10)]+[[8,10]]
def both(new):
    with Pool(8) as p: R=p.map(play,[(O,j) for j in JOBS]+[(new,j) for j in JOBS],chunksize=1)
    a={};b={};u=set()
    for k,(o,us) in enumerate(R): (a if k<len(JOBS) else b).update(o); u|=us if k<len(JOBS) else set()
    return a,b,u
def report(a,b):
    for i in range(16):
        C=[];oth=0
        for n,(p,q) in enumerate(zip(a[i],b[i])):
            for v in (0,7,14):
                x=p[v]|p[v+1]<<8;y=q[v]|q[v+1]<<8
                if x>40 and y and p[v+4]&0xf0: C.append((abs(1200*math.log2(y/x/K)),n,v,x,y))
            oth+=sum(p[j]!=q[j] for j in range(25) if j not in(0,1,7,8,14,15))
        C.sort(); print('tune %2d $%04X calls %5d notes %5d median %.1f  95%% %.1f  99%% %.1f  max %.0f cents, other registers %d'%(i,A[i],len(a[i]),len(C),C[len(C)//2][0],C[len(C)*95//100][0],C[len(C)*99//100][0],C[-1][0],oth),[c[1:] for c in C[-2:]] if C[len(C)*99//100][0]>25 else '')
def notes(m):
    for i in range(96):
        a=0x83e+2*i; v=m[a]|m[a+1]<<8
        if v>=0xffff: continue
        v=round(v*K); m[a]=v&255; m[a+1]=v>>8
if __name__=='__main__':
    print('table end',O[0x83e+180:0x83e+200].hex(' '))
    n=bytearray(O); notes(n); a,b,u=both(n); print('slides used',sorted((hex(t),hex(x)) for t,x in u)); report(a,b)
    for t,x in u:
        v=n[t+x]<<8|n[t+1+x]; v-=(v&0x8000)*2; v=round(v*K)&0xffff; n[t+x]=v>>8; n[t+1+x]=v&255
    open('n7a.mem','wb').write(n); print('with slides'); a,b,_=both(n); report(a,b)
