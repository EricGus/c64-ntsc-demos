"""zoom12.bin: divisors for the height of the scroller. PAL: 16 to 128 lines; here 16 to NMAX, so that every size fits an NTSC frame"""
import sys
b=open('p2d.org','rb').read(); T=b[0x2f00-0xa00:0x3000-0xa00]; D=[T[i]|T[128+i]<<8 for i in range(128)]
M=float(sys.argv[1]) if len(sys.argv)>1 else 84; top=max(4096/d for d in D); s=(M-16)/(top-16)
V=[round(4096/(16+max(0,4096/d-16)*s)) for d in D]
open('zoom12.bin','wb').write(bytes(v&255 for v in V)+bytes(v>>8 for v in V))
