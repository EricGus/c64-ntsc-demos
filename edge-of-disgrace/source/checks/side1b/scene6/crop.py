"""crop.py OUT H FILE:Y0...  : enlarged strips below each other (no PIL needed)"""
import zlib,struct,sys
def rd(f):
    b=open(f,'rb').read(); i=8; d=b''; pal=None
    while i<len(b):
        n,=struct.unpack('>I',b[i:i+4]); t=b[i+4:i+8]; c=b[i+8:i+8+n]; i+=12+n
        if t==b'IHDR': W,H,bd,ct=struct.unpack('>IIBB',c[:10])
        if t==b'PLTE': pal=c
        if t==b'IDAT': d+=c
    d=zlib.decompress(d); B={3:1,2:3,6:4}[ct]; s=(W*bd+7)//8 if ct==3 else W*B; R=[];p=bytes(s);k=0
    for y in range(H):
        ft=d[k]; r=bytearray(d[k+1:k+1+s]); k+=1+s
        for x in range(s):
            a=r[x-B] if x>=B else 0; u=p[x]; c=p[x-B] if x>=B else 0
            r[x]=(r[x]+(0,a,u,(a+u)//2,min((a,u,c),key=lambda q:abs(a+u-c-q)))[ft])&255
        p=bytes(r)
        if ct==3: q=[(r[x*bd//8]>>(8-bd-x*bd%8))&((1<<bd)-1) for x in range(W)]; R.append([pal[3*v:3*v+3] for v in q])
        else: R.append([p[x*B:x*B+3] for x in range(W)])
    return R,W,H
if __name__=='__main__':
    out,h,z,WW=sys.argv[1],int(sys.argv[2]),3,424; rows=[]
    for a in sys.argv[3:]:
        f,y0=a.split(':'); R,W,H=rd(f)
        for y in range(int(y0),int(y0)+h): rows+=[b'\0'+b''.join(q*z for q in R[y])+bytes(3*z*(WW-W))]*z
        rows+=[b'\0'+b'\xff\0\xff'*(WW*z)]*3
    c=lambda t,b:struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b))
    open(out,'wb').write(b'\x89PNG\r\n\x1a\n'+c(b'IHDR',struct.pack('>IIBBBBB',WW*z,len(rows),8,2,0,0,0))+c(b'IDAT',zlib.compress(b''.join(rows)))+c(b'IEND',b''))
