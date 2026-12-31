import sys,struct
d=open(sys.argv[1],'rb').read(); i=d.find(b'C64MEM\0'); 
hdr=i+16+2+4  # name16, ver2, size4
o=d[hdr+4:hdr+4+65536]; open(sys.argv[2],'wb').write(o); print(sys.argv[2],len(o),'01=%02x'%o[1])
