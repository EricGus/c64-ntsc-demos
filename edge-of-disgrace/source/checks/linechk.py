import sys,glob,struct,zlib
def png(f):
    d=open(f,'rb').read();p=8;z=b'';pal=b''
    while p<len(d):
        n,=struct.unpack('>I',d[p:p+4]);t=d[p+4:p+8];x=d[p+8:p+8+n];p+=12+n
        if t==b'IHDR': w,h,b,c=struct.unpack('>IIBB',x[:10])
        if t==b'PLTE': pal=x
        if t==b'IDAT': z+=x
    r=zlib.decompress(z);bpp={2:3,3:1,6:4,0:1}[c];st=w*bpp*b//8;o=[];pr=bytearray(st);q=0
    for y in range(h):
        f0=r[q];l=bytearray(r[q+1:q+1+st]);q+=1+st
        for i in range(st):
            a=l[i-bpp] if i>=bpp else 0;u=pr[i];cc=pr[i-bpp] if i>=bpp else 0
            if f0==1:l[i]=(l[i]+a)&255
            elif f0==2:l[i]=(l[i]+u)&255
            elif f0==3:l[i]=(l[i]+(a+u)//2)&255
            elif f0==4:
                e=a+u-cc;k=min((abs(e-a),0,a),(abs(e-u),1,u),(abs(e-cc),2,cc))[2];l[i]=(l[i]+k)&255
        pr=l;o.append([sum(pal[3*v:3*v+3])<200 if c==3 else sum(l[bpp*j:bpp*j+3])<200 for j,v in enumerate(l[::bpp])])
    return o
bad=[];n=0
for f in sorted(glob.glob('q/st%s*.png'%sys.argv[1])):
    o=png(f);seg=[];n+=1
    for y,r in enumerate(o):
        x=0
        while x<len(r):
            if r[x]:
                e=x
                while e<len(r) and r[e]:e+=1
                if e-x>=5: seg.append((y,x,e))
                x=e
            else:x+=1
    seg.sort(); hl=[]
    for y,a,b in seg:
        if hl and any(y-h[0]<=h[3] and abs(h[1]-a)<4 for h in hl): [h.__setitem__(3,y-h[0]+1) for h in hl if y-h[0]<=h[3] and abs(h[1]-a)<4]
        else: hl.append([y,a,b,1])
    if len(hl)>5: bad.append((f[-7:-4],hl))
print('pictures',n,'with more than 5 horizontal lines:',len(bad),bad[:4])
