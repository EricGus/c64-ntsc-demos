"""Edge of Disgrace, scene 8: shifts between row index and column offsets of the plasma that avoid page crossings.
Writes scene8s.inc (24 half rows for each of the 4 plasmas)."""
W=[32]*6+[22,24,24,24,16,16]; P=[0x52,0x53,0x54,0x55,0x6a,0x6b]+list(range(0x72,0x78))+list(range(0x7a,0x80))+list(range(0x0a,0x10))
import sys
b=bytes(0x1400)+open('p19.org','rb').read(); S=b[0x4a00:0x4b00]
prm=[bytes(x&255 for x in b[0x16ae+8*i:0x16ae+8*i+8]) for i in range(5)]
def LY(p):
    p=list(p); g=0;h=0;c6=c7=c8=c9=0;L=[];Y=[]
    for i in range(24):
        w=W[i//2]; s0=0 if i<12 else 10
        row=[]
        for x in range(s0+w):
            if x>=s0: row.append((S[c6]+S[c8])&255)
            c6=(c6+p[0])&255; c8=(c8+p[1])&255
        L.append(row); c7=(c7+p[2])&255; c6=c7; c9=(c9+p[3])&255; c8=c9
    c6=c7=c8=c9=0
    for i in range(24):
        r=[]
        for x in range(256):
            r.append((S[c6]+S[c8])&255); c6=(c6+p[4])&255; c8=(c8+p[5])&255
        Y.append(r); c7=(c7+p[6])&255; c6=c7; c9=(c9+p[7])&255; c8=c9
    return L,Y
out=[]
for k in range(4):
    L,Y=LY(prm[k]); C=[]
    for i in range(24):
        c=[]
        for m in range(0,256,8):
            l=sorted((x-m)&255 for x in L[i]); cnt=[sum(1 for x in l if x+y>255)*2 for y in range(256)]
            c.append([cnt[(y+m)&255] for y in Y[i]])
        C.append(c)
    add=lambda rows:[sum(v) for v in zip(*rows)]; st=lambda t:(max(t),sum(t)/256)
    T0=add([c[0] for c in C]); m=[min(range(32),key=lambda j:sum(c[j])) for c in C]; T1=add([C[i][m[i]] for i in range(24)])
    cur=T1; imp=True
    while imp:
        imp=False
        for i in range(24):
            for j in range(32):
                t=[p-q+r for p,q,r in zip(cur,C[i][m[i]],C[i][j])]
                if st(t)<st(cur): cur=t;m[i]=j;imp=True
    print(k,prm[k].hex(),'now %d/%d'%st(T0),'shift %d/%d'%st(T1),'balanced %d/%d'%st(cur),[8*x for x in m])
    out.append(' !byte '+','.join('$%02x'%(8*x) for x in m))
open('scene8s.inc','w').write('\n'.join(out)+'\n')
