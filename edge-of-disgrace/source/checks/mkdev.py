"""mkdev.py IN OUT : test disk whose script starts at scene 13 (never delivered)"""
import sys
from repack import *
d=bytearray(open(sys.argv[1],'rb').read()); T=table(d); c,o=chain(d,*T[0]); la,dst,u,_=unpack(o); u=bytearray(u); g=lambda a:a-dst
used=set(x for t in T if t[0] and t[0]!=18 for x in chain(d,*t)[0]); free=[(35,s) for s in range(17) if (35,s) not in used]
assert u[g(0x4ca):g(0x4d5)]==bytes.fromhex('a90085fe85ffa9208d5a04')
L=lambda n: bytes([0xa9,n,0x20,0,2])
code=L(0x30)+bytes.fromhex('a99885fea94585ffa9208d5a04')+L(0x31)+bytes([0x4c,0xee,0x06])
u[g(0x4ca):g(0x6ee)]=code.ljust(0x6ee-0x4ca,b'\0')
f=pack(dst,bytes(u),la+len(o)-3); replace(d,0,f,free); open(sys.argv[2],'wb').write(d)
