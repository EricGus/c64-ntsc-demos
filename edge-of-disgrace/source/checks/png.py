import zlib,struct
def load(f):
    b=open(f,'rb').read(); i=8; d=b''; pal=None
    while i<len(b):
        n,=struct.unpack('>I',b[i:i+4]); t=b[i+4:i+8]; c=b[i+8:i+8+n]; i+=12+n
        if t==b'IHDR': w,h,bd,ct=struct.unpack('>IIBB',c[:10])
        if t==b'PLTE': pal=[tuple(c[k:k+3]) for k in range(0,n,3)]
        if t==b'IDAT': d+=c
    d=zlib.decompress(d); ch={0:1,2:3,3:1,6:4}[ct]; assert bd==8; s=w*ch; p=bytearray(s); R=[]
    for y in range(h):
        q=y*(s+1); ft=d[q]; r=bytearray(d[q+1:q+1+s])
        for x in range(s):
            a=r[x-ch] if x>=ch else 0; u=p[x]; c=p[x-ch] if x>=ch else 0
            if ft==1: r[x]=(r[x]+a)&255
            elif ft==2: r[x]=(r[x]+u)&255
            elif ft==3: r[x]=(r[x]+(a+u)//2)&255
            elif ft==4:
                e=a+u-c; pa,pb,pc=abs(e-a),abs(e-u),abs(e-c); r[x]=(r[x]+(a if pa<=pb and pa<=pc else u if pb<=pc else c))&255
        p=r; R.append([pal[v] for v in r] if pal else [tuple(r[x*ch:x*ch+3]) for x in range(w)])
    return R
