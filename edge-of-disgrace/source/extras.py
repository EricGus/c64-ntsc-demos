"""extras.py: music of the soundtrack player and the note on disk 0, for NTSC (pitch and speed). Used by build0.py"""
from eod import *
from repack import pack
K=.9634
def scale(m,l,h,signed=False):
    v=m[l]|m[h]<<8
    if signed and v&0x8000: v-=65536
    if v==0xffff: return
    v=round(v*K)&0xffff; m[l]=v&255; m[h]=v>>8
def put(m,a,old,new):
    o=bytes.fromhex(old); n=bytes.fromhex(new); assert len(o)==len(n) and m[a:a+len(o)]==o,(hex(a),m[a:a+len(o)].hex()); m[a:a+len(n)]=n
# slide tables of the soundtrack's tunes (high, low, frames, next) and the last entry in use, found by playing all of it (mus7.py)
SLIDES={0x0ef9:0x2c,0x2e94:0x48,0x4323:0x1c,0x52fa:0x10,0x5c7a:0x14,0x6bbb:0x0c,0xb38d:0x38,0xc77e:0x30,0xe54d:0x0c,0xeea1:0x28}
def soundtrack(m):
    for a in range(0x83e,0x83e+192,2): scale(m,a,a+1)
    for t,last in SLIDES.items():
        for x in range(0,last+1,4): scale(m,t+x+1,t+x,True)
    for i in range(8): scale(m,0x1a43+i,0x1a4b+i,True)  # vibrato of the second tune, 8 steps
    for v in range(3):                                  # the recorded tune: 792 frames, low bytes $7000/$7400/$7800, high bytes $7C00/$8000/$8400
        for i in range(792): scale(m,0x7000+0x400*v+i,0x7c00+0x400*v+i)
    # $CEB0: every sixth frame without music, bar change and clock. The raster bar stays about as high as with music
    assert not any(m[0xcea2:0xcf00])
    put(m,0xcd56,'200045','4cb0ce')
    code=bytearray(); org=0xceb0
    code+=bytes.fromhex('ceafce')+b'\x10\x00'+bytes.fromhex('a9058dafce')+bytes.fromhex('a264cad0fd')+bytes.fromhex('a9008d20d08d21d04c67cd')
    code[4]=len(code)-5; j=org+len(code); code+=bytes.fromhex('2000454c59cd'); m[org:org+len(code)]=code; m[0xceaf]=5
    put(m,0xcd89,'8d57cd','8d%02x%02x'%((j+1)&255,(j+1)>>8)); put(m,0xcd8f,'8d58cd','8d%02x%02x'%((j+2)&255,(j+2)>>8))
def note(m):
    for a in range(0x16e2,0x16e2+192,2): scale(m,a,a+1)
    # the tune uses only vibrato and envelope commands, no slides (mus5.py), so its command table stays as it is
    # $1021 (unused text field): wrapper that leaves out one call in six, and the frame counter of the picture fades
    assert set(m[0x1021:0x1040])=={0x20}
    c=bytes.fromhex('05 ce2110 1006 a905 8d2110 60 4cc210'.replace(' ','')); f=0x1021+len(c)
    c+=bytes.fromhex('ad2110 c905 f002 e6fd 4c5134'.replace(' ','')); assert len(c)<=31; m[0x1021:0x1021+len(c)]=c
    put(m,0x334d,'200310','202210'); put(m,0x3405,'e6fd205134','20%02x%02xeaea'%(f&255,f>>8))
def fix(f,edit,H=0x11c):
    """f: whole program file. Same length again; the stream still ends where it ended"""
    h=bytearray(f[:H]); p=h[0x20]|h[0x21]<<8; n=0x10000-p; la,dst,u,k=unpack(b'\0\0'+f[H:H+n]); assert k-2==n
    m=bytearray(65536); m[dst:dst+len(u)]=u; edit(m); s=pack(dst,bytes(m[dst:dst+len(u)]),0xffff)[2:]; assert len(s)<=n,(len(s),n)
    q=0x10000-len(s); h[0x20]=q&255; h[0x21]=q>>8; print('packed',len(s),'was',n); return bytes(h)+bytes(n-len(s))+s+f[H+n:],m
