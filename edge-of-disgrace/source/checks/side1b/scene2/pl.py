import sys,os,collections; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU
m=bytearray(65536)
for p in ('05','06'):
    b=open('u%s.bin'%p,'rb').read(); a=b[0]|b[1]<<8; m[a:a+len(b)-2]=b[2:]
c=CPU(m); 
def call(a,A=0,lim=3000000):
    c.a=A; c.sp=0xfd; c.push(2); c.push(0xff); c.pc=a
    for i in range(lim):
        if c.pc==0x300: return i
        c.step()
m[1]=0x35
print('init steps',call(0x1500)); open('plmem.bin','wb').write(bytes(m))
if __name__=='__main__':
    # map: value v0 of a column -> character written
    F=collections.defaultdict(collections.Counter)
    print('prologue end',m[0x328c:0x3294].hex(),'pass 2 ptr',m[0x3a23:0x3a40].hex(), 'end',m[0x3c70:0x3c7b].hex())
    print('first columns',m[0x3291:0x3291+51].hex()); print('second column',m[0x3291+51:0x3291+102].hex()); print('p2',m[0x3a3e:0x3a3e+30].hex())
    for n in range(300):
        call(0x3248); x=m[0x327a]; y=m[0x3283]; d=m[0x10]|m[0x11]<<8
        for i in range(38):
            q=0x3291+51*i; A1=m[q+1]|m[q+2]<<8; A2=m[q+4]|m[q+5]<<8
            v=(m[A1+x]+m[A2+y])&255; F[v][m[d+1+i]]+=1
    amb=sum(1 for v in F if len(F[v])>1); print('values',len(F),'ambiguous',amb,[(v,dict(F[v])) for v in sorted(F)[:6]])
    maj=sum(max(z.values()) for z in F.values()); tot=sum(sum(z.values()) for z in F.values()); print('agree',maj/tot, 'dest',hex(d),'0e',m[0x0e])
