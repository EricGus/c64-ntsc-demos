#!/usr/bin/env python3
"""build.py OUT.prg PATCHFILE... : add a boot-time patcher to the packed original (../Midnight Splashdown.prg).
Patch line: ADDR HEX... # comment. The packed data stays as it is; the patches are applied after unpacking.
The CLI at the unpacker's end becomes a NOP: a pending keyboard interrupt would overwrite $028D, inside the patch table."""
import sys,os,hashlib
O=bytearray(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','Midnight Splashdown.prg'),'rb').read())
if hashlib.sha1(O).hexdigest()!='cda4911c5fca51e644ee4d92d24f1904a3882e7a': sys.exit('not the original this was made for')
def build(patches,base=0x0200,limit=0x0334):
    f=bytearray(O); end=0x801+len(f)-2
    i=f.index(bytes.fromhex('e601babdc95d9dfc00')); j=f.index(bytes.fromhex('c601584c0d08'))
    tab=bytearray()
    for a,b in patches: tab+=bytes([a&255,a>>8,len(b)])+b
    tab+=b'\0\0'                                   # high byte 0 ends the list
    # patcher at base: runs after unpacking, IRQs off, RAM visible as the program expects it ($01 is set to $34 while writing)
    #   zp FB/FC target; reads table with self-modified address
    T=base+0x50
    c=bytearray.fromhex('78a50148a9348501')         # SEI, save $01, all RAM
    L=lambda:base+len(c)
    c+=bytes([0xa2,T&255,0xa0,T>>8])                # X/Y = table
    c+=bytes([0x86,0xfb,0x84,0xfc])
    loop=L()
    c+=bytes([0xa0,0,0xb1,0xfb,0x85,0xfd,0xc8,0xb1,0xfb,0x85,0xfe])   # target
    c+=bytes([0xf0,0]); q=len(c)
    c+=bytes([0xc8,0xb1,0xfb,0xaa])                 # X = length
    c+=bytes([0xa5,0xfb,0x18,0x69,3,0x85,0xfb,0x90,2,0xe6,0xfc])      # table += 3
    c+=bytes([0xa0,0])
    cp=L(); c+=bytes([0xb1,0xfb,0x91,0xfd,0xc8,0xca,0xd0,0xf8])
    c+=bytes([0x98,0x18,0x65,0xfb,0x85,0xfb,0x90,2,0xe6,0xfc])
    c+=bytes([0x4c,loop&255,loop>>8]); c[q-1]=len(c)-q
    c+=bytes([0x68,0x85,0x01,0x4c,0x0d,0x08])
    assert len(c)<=0x50,len(c)
    c+=bytes(0x50-len(c)); c+=tab
    if base+len(c)>limit: sys.exit('patcher too big: ends at %04x, limit %04x'%(base+len(c),limit))
    f[j+2:j+6]=bytes([0xea,0x4c,base&255,base>>8]); f[i:i+3]=bytes([0x4c,end&255,end>>8])
    # install: copy len(c) bytes, keep Y, do what was replaced
    code=end+30; n=len(c); pages=(n+255)//256; ins=bytearray([0xa2,0])
    for p in range(pages): s=code+256*p; d=base+256*p; ins+=bytes([0xbd,s&255,s>>8,0x9d,d&255,d>>8])
    ins+=bytes([0xe8,0xd0,(-(len(ins)-2+3))&255,0xe6,1,0xba,0x4c,(0x801+i-2+3)&255,(0x801+i-2+3)>>8])
    assert len(ins)<=30; ins+=bytes(30-len(ins)); f+=ins+c
    return f
def read(ps):
    r=[]
    for p in ps:
        for l in open(p):
            l=l.split('#')[0].split()
            if l: r.append((int(l[0],16),bytes.fromhex(''.join(l[1:]))))
    return r
if __name__=='__main__': open(sys.argv[1],'wb').write(build(read(sys.argv[2:])))
