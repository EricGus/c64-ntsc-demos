import sys,os,re,random
sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU
def orig(f,T,s):
    a=f; bits=[]
    for i in range(152): a+=s; bits.append(a>>8); a&=255
    r=[]
    for n in range(38):
        c=bits[4*n:4*n+4]; r.append((T,c[0]*4+c[1]*2+c[2])); T=(T+sum(c))&255
    return r
S={}
for l in open('b5b.sym'):
    g=re.match(r'\s*(\S+)\s*=\s*\$([0-9a-f]+)',l)
    if g: S[g[1]]=int(g[2],16)
if __name__=='__main__':
    print({k:hex(S[k]) for k in('gen','mktab','work2','tabs')})
    b=open('p0f.bin','rb').read(); mem=bytearray(65536); mem[0x800:0x800+len(b)]=b
    def call(c,a):
        c.sp=0xfd; c.push(0xff); c.push(0xfe); c.pc=a; t=c.cyc
        
        while c.pc!=0xffff:
            c.step(); assert c.cyc-t<60000,'runs away'
        return c.cyc-t
    c=CPU(mem); mem[0x4f]=0
    for i in range(256): mem[0x2b00+i]=(i%30)*8
    print('gen',call(c,S['gen']),'cycles')
    random.seed(1); bad=0; T=[];W=[]; N=0
    for s in range(1,256):
        for f in random.sample(range(256),16)+[0,255]:
            f&=252
            t0=random.randint(0x50,0x7f)-0
            slot=N%4; N+=1
            mem[S['wr']]=slot; mem[S['rd']]=slot; mem[S['cnt']]=1
            mem[0x22]=s
            for n,v in(('r10',1),('r11',2),('r12',3),('r20',f),('r21',t0&255),('rs',s),('rend',0)): mem[S[n]+slot]=v
            T.append(call(c,S['mktab'])); W.append(call(c,S['work2']))
            want=[((x%30)*8)|p for x,p in orig(f,t0,s)]
            if t0+152*s/256+1>255: continue
            got=list(mem[0x2c01:0x2c01+38])
            if got!=want: bad+=1; 
            if got!=want and bad<4: print('BAD s',s,'f',f,'slot',slot,[i for i in range(38) if got[i]!=want[i]][:6])
    print('cases',N,'wrong',bad,'table cycles',min(T),sum(T)//len(T),max(T),'draw',min(W),max(W))
