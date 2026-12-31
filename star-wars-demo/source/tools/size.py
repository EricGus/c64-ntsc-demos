import build,patches,subprocess,re
s,o=build.raw(1,15)
def pk(o):
    open('w/r','wb').write(o); subprocess.run(['./pk','w/r','%x'%s,'w/p','0'],capture_output=True); return len(open('w/p','rb').read())
base=bytearray(o); print('orig',pk(o))
def app(sel,o=None):
    z=bytearray(o or base)
    for a,old,new in patches.P[(1,15)]:
        old=bytes.fromhex(old) if isinstance(old,str) else old; new=bytes.fromhex(new) if isinstance(new,str) else new
        if sel(a,old,new): z[a-s:a-s+len(new)]=new
    return z
isadc=lambda a,o,n: n[:1]==b'\x5c' or b'\x65\x5c' in n
print('all',pk(app(lambda *x:1)))
print('zero only',pk(app(lambda a,o,n:len(n)>200)))
print('all but adc',pk(app(lambda a,o,n:not isadc(a,o,n))))
c=lambda a,o,n:b'\x83\x5a\x8d' in n
print('all but SAX',pk(app(lambda a,o,n:not c(a,o,n))))
print('misc',pk(app(lambda a,o,n:not c(a,o,n) and not isadc(a,o,n) and len(n)<200)))
print('---')
full=app(lambda *x:1)
def var(name,f):
    z=bytearray(full); f(z); print(name,pk(z))
def restore(lo,hi):
    def f(z): z[lo-s:hi-s]=base[lo-s:hi-s]
    return f
var('unused top original',restore(0x8088,0x8314)); var('unused bottom original',restore(0x9F48,0xA36C))
def both(z): restore(0x8088,0x8314)(z); restore(0x9F48,0xA36C)(z)
var('both',both)
def fillA(z):   # fill top with copies of patched code
    n=0x8314-0x8088; z[0x8088-s:0x8314-s]=z[0x86a0-s:0x86a0-s+n]
var('top copy',fillA)
def bott(z):
    n=0xA00E-0x9F48; z[0x9F48-s:0xA00E-s]=z[0x9C62-s:0x9C62-s+n]
var('bottom copy',bott)
# where is the packed data spent? cost per 1K of the full version vs the original
import bn
def spend(o):
    open('w/r','wb').write(o); subprocess.run(['./pk','w/r','%x'%s,'w/p','0'],capture_output=True); d=open('w/p','rb').read(); e=bn.depack(d); t=e[3]; import collections; c=collections.Counter(); last=0
    for kind,op,n,q in t: c[(s+op)>>10]+=q-last; last=q
    return c
a=spend(base); b=spend(full)
print({hex(k<<10):(a[k],b[k]) for k in sorted(set(a)|set(b))})
