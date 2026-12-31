"""off.py NEW.mem TUNE...: where notes above 30 Hz are more than 20 cents off, grouped, with the code that wrote them"""
import sys,mus7,math,collections
from cpu import CPU
def run(a):
    mem,idx=a; m=bytearray(mem); m[0xd0:0xee]=mus7.O[0xce4e:0xce6c]; c=CPU(m); W={}
    def wh(a,v):
        if 0xd400<=a<0xd415: W[a]=c.pc
    c.whook=wh; r=[]
    for i in idx:
        m[0xfe]=mus7.T[i]&255; m[0xff]=mus7.T[i]>>8
        for n in range(mus7.T[i+1]-mus7.T[i]):
            c.sp=0xfd; c.push(2); c.push(0xff); c.pc=mus7.A[i]; W.clear()
            while c.pc!=0x300: c.step()
            r.append((i,n,bytes(m[0xd400:0xd419]),dict(W)))
    return r
def go(a):
    new,i=a; idx=[8,10] if i==10 else [i]; p=run((mus7.O,idx)); q=run((new,idx)); C=collections.OrderedDict(); tot=0
    for (t,n,a,_),(_,_,b,w) in zip(p,q):
        if t!=i: continue
        for v in(0,7,14):
            x=a[v]|a[v+1]<<8; y=b[v]|b[v+1]<<8
            if a[v+4]&0xf0 and x>500: 
                tot+=1; e=1200*math.log2(max(y,1)/x/.9634)
                if abs(e)>20: C.setdefault((v//7,a[v+4],w.get(0xd401+v,0)),[]).append((n,x,y,round(e)))
    return i,tot,C
if __name__=='__main__':
    new=open(sys.argv[1],'rb').read()
    with mus7.Pool(6) as P:
        for i,tot,C in P.imap(go,[(new,int(t)) for t in sys.argv[2:]]):
            print('tune',i,'notes',tot)
            for k,l in C.items(): print('   voice %d wave %02X written $%04X: %d times,'%(k[0],k[1],k[2],len(l)),l[:4],'worst',max(l,key=lambda z:abs(z[3])))
