"""mus5.py [NEW.mem]: plays the note's tune offline; which commands are used, and comparison with the original"""
import sys,os,math,collections; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU
N=12000
def play(mem):
    m=bytearray(mem); c=CPU(m); cmd=collections.Counter(); fixed=collections.Counter(); r=[]
    def call(a,x=0):
        c.a=x; c.sp=0xfd; c.push(2); c.push(0xff); c.pc=a
        for _ in range(20000):
            p=c.pc
            if p==0x300: return
            if p==0x122b: cmd[c.y//2]+=1
            if p==0x1543: fixed[c.a]+=1
            c.step()
        raise SystemExit('no return')
    call(0x1000)
    for _ in range(N): call(0x10c2); r.append(bytes(m[0xd400:0xd419]))
    return r,cmd,fixed
if __name__=='__main__':
    O=open('m5.mem','rb').read(); a,cmd,fixed=play(O)
    print('commands used',{i:(O[0x1a0c+2*i:0x1a0e+2*i].hex(),n) for i,n in sorted(cmd.items())}); print('fixed high bytes',{hex(k):v for k,v in fixed.items()})
    if len(sys.argv)>1:
        b,_,_=play(open(sys.argv[1],'rb').read()); C=[]; oth=collections.Counter(); 
        for n,(p,q) in enumerate(zip(a,b)):
            for v in (0,7,14):
                x=p[v]|p[v+1]<<8;y=q[v]|q[v+1]<<8
                if x>40 and y and p[v+4]&0xf0: C.append((abs(1200*math.log2(y/x/.9634)),n,v,x,y))
            for j in range(25):
                if j not in(0,1,7,8,14,15) and p[j]!=q[j]: oth[j]+=1
        C.sort(); L=len(C); print('notes',L,'median %.1f 95%% %.1f 99%% %.1f max %.0f cents'%tuple(C[k][0] for k in(L//2,L*95//100,L*99//100,-1)),'other registers',dict(oth),C[-3:])
