# makes starq.asm: quotients (width*2*4096/67 style) of the original division routine at $2882 for every star width
from eod import *
def make(u):                # u: the 256 widths from part 06, $A700
    lo,hi=min(u),max(u)
    def div(w):
        a=w>>1 if w>=0x54 else w; e=(a<<1)&255; c=a>>7; A=0; d=0
        for _ in range(11):
            A=((A<<1)|c)&255; c=1 if A>=0x43 else 0
            if c: A-=0x43
            e=(e<<1)|c; c=e>>8; e&=255
        for _ in range(8):
            A=(A<<1)&255; c=1 if A>=0x43 else 0
            if c: A-=0x43
            d=((d<<1)|c)&255
        return d,e
    q=[div(w) for w in range(lo,hi+1)]
    open('starq.asm','w').write('QLO=%d\nqd !byte %s\nqe !byte %s\n'%(lo,','.join(str(x[0]) for x in q),','.join(str(x[1]) for x in q)))
    return lo,q
