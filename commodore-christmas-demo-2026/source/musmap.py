import sys; import os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from cpu import CPU
# musmap.py dump calls out.txt : run the music player (JSR $0C03) 'calls' times, list touched $0C00-$1FFF
mem=bytearray(open(sys.argv[1],'rb').read()); N=int(sys.argv[2])
t=set()
c=CPU(mem)
def rh(a):
    if 0xc00<=a<0x2000: t.add(a)
    if 0xd000<=a<0xe000: return 0
    return None
def wh(a,v):
    if 0xc00<=a<0x2000: t.add(a)
    return 0xd000<=a<0xe000
c.rhook=rh; c.whook=wh
for k in range(N):
    c.sp=0xff; c.push(0xff); c.push(0xfe)      # return to $FFFF
    c.pc=0x0c03; n=0
    while c.pc!=0xffff:
        c.step(); n+=1
        if n>200000: raise SystemExit(f'call {k}: no return')
open(sys.argv[3],'w').write(' '.join('%x'%a for a in sorted(t)))
print('calls',N,'touched',len(t))
