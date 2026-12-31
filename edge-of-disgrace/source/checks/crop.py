# crop.py OUT ZOOM X0 X1 Y0 Y1 files... : enlarged crops side by side vertically, PNG
import sys,zlib,struct; sys.path.insert(0,'.'); import png
o,z,x0,x1,y0,y1=sys.argv[1],*map(int,sys.argv[2:7]); rows=[]
for f in sys.argv[7:]:
    R=png.load(f)
    for y in range(y0,min(y1,len(R))):
        r=b''.join(bytes(R[y][x][:3])*z for x in range(x0,x1)); rows+= [r]*z
    rows+=[b'\x80'*((x1-x0)*z*3)]*4
w=(x1-x0)*z; d=zlib.compress(b''.join(b'\0'+r for r in rows))
c=lambda t,b: struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
open(o,'wb').write(b'\x89PNG\r\n\x1a\n'+c(b'IHDR',struct.pack('>IIBBBBB',w,len(rows),8,2,0,0,0))+c(b'IDAT',d)+c(b'IEND',b''))
