"""model11.py: cycle model of the floor's display routines, with the bus taken by 8 sprites on every line and by the character fetches"""
import sys,os,json
sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
import cpu
IMG=bytearray(open('q/m11b.bin','rb').read()); IMG[0x182b:0x182e]=b'\xea'*3; IMG[0x1837:0x1839]=b'\xb1\xfc'
W1={'STA','STX','STY'}; RMW={'INC','DEC','ASL','LSR','ROL','ROR'}
def sim(rt,start,patch={},CPL=65,S=55,E=10,OFF=0,B0=12,B1=54,H=3,SL=146,limit=9000):
    m=bytearray(IMG)
    for a,v in patch.items(): m[a]=v
    c=cpu.CPU(m); c.sp=0xf0; c.push(0xee); c.push(0xee); c.pc=rt; m[0xd011]=0x1b
    T=[start]; out=[]; cur=[0]
    rl=[0]; c.rhook=lambda a: rl[0] if a==0xd012 else None
    wr=[]; 
    def wh(a,v):
        if 0xd000<=a<=0xd02e: wr.append(a)
        return False
    c.whook=wh
    def busy(t):
        l,x=divmod(t,CPL)
        if (x<E and l<=SL) or (x>=S and l<SL): return None,None
        if x<E: return l*CPL+E-1+1, l*CPL+E-CPL
        if x>=S: return (l+1)*CPL+E, l*CPL+S
        if B0<=x<=B1 and (l&7)==3 and 48<=l<=247: return l*CPL+(CPL+E if B1+1>=S else B1+1), l*CPL+B0
        return None,None
    n=0; sim.seen=[]
    while c.pc!=0xeeef and n<limit:
        n+=1; pc=c.pc; sim.seen.append(pc); op=m[pc]; e=cpu.OPS.get(op); c0=c.cyc; wr.clear(); t0=T[0]
        if m[pc+1]==0x12 and m[pc+2]==0xd0 and op in(0xcc,0xad,0xcd):     # reads the line counter: when does its 4th cycle happen?
            t=T[0]
            for i in range(4):
                while 1:
                    end,beg=busy(t)
                    if end is None: break
                    t=end
                last=t; t+=1
            rl[0]=((last+H)//CPL)&255
        c.step(); k=c.cyc-c0; nm=e[0]
        w=set()
        if nm in W1: w={k-1}
        elif nm=='JSR': w={3,4}
        elif nm in RMW and e[1]!='acc': w={k-2,k-1}
        t=T[0]
        for i in range(k):
            while 1:
                end,beg=busy(t)
                if end is None: break
                if i in w and beg is not None and 0<=t-beg<3: break
                t=end
            last=t; t+=1
        T[0]=t
        for a in wr: out.append((*divmod(last+OFF,CPL),pc,'%04X'%a))
    return out
if __name__=='__main__':
    from rd import ev
    F={int(k):v for k,v in json.load(open('rfn.json')).items()}
    e=ev('q/rfn.log',304e6); st=[x for x in e if x[3]==0x1846][-1]; print('1846 at',st[1:3])
    best=[]
    for so in range(3,12):
        for S in range(53,60):
            for E in range(8,13):
                for B in (12,):
                    a=sim(0x3374,143*65+st[2]+so,{},65,S,E,0,B); b=F[0x3374]
                    if len(a)!=len(b): continue
                    d=[x[0]*65+x[1]-y[0]*65-y[1] for x,y in zip(a,b)]; o=max(set(d),key=d.count); best.append((sum(abs(v-o) for v in d),so,S,E,o,len(b)))
    best.sort(); print(best[:8])
