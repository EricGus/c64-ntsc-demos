# runs PAL's drawing code and the NTSC version with two buffers step by step and compares color and screen byte of all 128 lines
import sys,os; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU
sym={l.split('\t')[0]:int(l.split('$')[1][:4],16) for l in open('scene6b.sym') if '= $' in l}
o=open('q/O12.bin','rb').read()
def mk(u):
    m=bytearray(65536); m[0xa00:0xa00+len(u)]=u; m[0xa000:0xa600]=o[0xa000:0xa600]; return m,CPU(m)
def call(c,a):
    c.sp=0xf0; c.push(2); c.push(0xff); c.pc=a; t=c.cyc
    while c.pc!=0x300: c.step()
    return c.cyc-t
mp,cp=mk(open('p11.org','rb').read()); mn,cn=mk(open('p11.bin','rb').read())
call(cp,0xa85); call(cn,0xa85); call(cn,sym['gen1'])
PE=0x1829
total=0
for k,(dr) in enumerate((0x1be4,0x1c45,0x1d0e)):
    for m,c in ((mp,cp),(mn,cn)):               # shading tables of this set, faded in
        for i in range(6): m[0xa+i]=mp[0x1b4e+[0,1,6,7,12,13][i]+2*k]
        for i in range(0xae00,0xb100): m[i]=0xf0|(2,2,6)[k]
        for e in range(32): m[0x19e1]=e; call(c,0x1acf)
        m[0x19de]=(2,2,6)[k]
    bad=0; diff=0; ex=[]; col=0; off={}
    for s in range(256):
        for m in (mp,mn): m[0x1e]=s; m[0x1f]=(-2*s)&255
        cp.a=0xf0|mp[0x19de]
        # PAL: clear, then draw
        for n in range(128): mp[0xf65+17*n]=cp.a
        call(cp,dr)
        D,dj=((0xfa0,'draw0'),(sym['D1'],'draw1'))[s&1]; mn[0x1ea7]=sym[dj]&255; mn[0x1ea8]=sym[dj]>>8
        cn.a=0xf0|mn[0x19de]; call(cn,sym['C0'] if D==0xfa0 else sym['C1']); call(cn,dr)
        a=[(mp[0xf65+17*n],mp[0xf65+17*n+9]) for n in range(128)]; b=[(mn[D+1+17*n],mn[D+10+17*n]) for n in range(128)]
        f=lambda v:min(v,255-v)
        # rows v and 255-v hold the same pattern; the row byte only matters where the line isn't empty
        d=[n for n in range(128) if a[n][0]!=b[n][0] or (a[n][0]!=(0xf0|mp[0x19de]) and f(a[n][1])!=f(b[n][1]))]
        total+=128; col+=sum(a[n][0]!=b[n][0] for n in range(128))
        for n in d: off[f(a[n][1])-f(b[n][1])]=off.get(f(a[n][1])-f(b[n][1]),0)+1
        diff+=len(d); bad+=bool(d)
        if d and len(ex)<3: ex.append((s,d[:6],[(a[n],b[n]) for n in d[:3]]))
    print('set',k+1,'steps with a difference',bad,'lines',diff,'of',256*128,'colors',col,'row offsets',off,ex)
