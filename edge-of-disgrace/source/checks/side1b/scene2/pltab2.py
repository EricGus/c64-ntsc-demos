"""table for the shorter, exact plasma calculation. Original: 4 sums and 4 lookups for one character. Here: start value v0 (one sum) and a second sum of
two packed tables, PX/PY[k] = w0*d(k) + w1*d(k+1) + w2*d(k+2) + w3*(t[k]&1), d(k) = t[k+1]-t[k], that identifies the three steps and the parity.
TD[second sum] = what to add to T0[v0]. Checked against the original's arithmetic for every x, y and column."""
import pickle,sys
m=open('plmem.bin','rb').read(); w=pickle.load(open('w3.pkl','rb'))[1]
u=open('u05.bin','rb').read(); o=lambda a:u[a-0x1500+2]
def orig(x,y,i):     # the original's instructions, one character, carry set on entry
    k=4*i; c=1
    r=m[0xa700+x+k]+m[0xad00+y+k]+c; v0=r&255; c=r>>8
    def step(a,b,prev,mask):
        nonlocal c
        r=m[a+x+k]+m[b+y+k]+c; c=r>>8; r&=255; s=r&mask; t=s-prev-(1-c); c=int(t>=0); return s,t&255
    s1,t1=step(0xa901,0xaf01,v0,0xfe); s2,t2=step(0xa902,0xb102,s1,0xff); s3,t3=step(0xab03,0xb303,s2,0xfe)
    return v0,(o(0x3e00+v0)+o(0x3f00+t1)+o(0x3f00+t2)+o(0x3f00+t3))&255,c
def pack(b):
    d=lambda k:(m[b+k+1]-m[b+k]+128)%256-128
    return [(w[0]*d(k)+w[1]*d(k+1)+w[2]*d(k+2)+w[3]*(m[b+k]&1))&255 for k in range(256+4*38)],sorted({d(k) for k in range(256+4*38+2)})
(PX,dx),(PY,dy)=pack(0xa700),pack(0xad00)
TD={}; bad=0; over=0; n=0
YS=range(224); 
for i in range(38):
    # x+4i, y+4i are all that counts: 256+148 by 224+148 pairs, each once per i is redundant, so walk the edges only after i=0
    for x in range(256):
        for y in (YS if i==0 else range(220,224)) if x<252 or i==0 else YS:
            v,ch,c=orig(x,y,i); n+=1; over+=m[0xa700+x+4*i]+m[0xad00+y+4*i]+1>255; over+=c!=1
            j=(PX[x+4*i]+PY[y+4*i])&255; t=(ch-o(0x3e00+v))&255
            if TD.setdefault(j,t)!=t: bad+=1
print('checked',n,'conflicts',bad,'carry surprises',over,'entries',len(TD),'steps',dx,dy,'weights',w)
b=bytes(TD.get(j,0) for j in range(256)); open('plasma.tab','wb').write(b)
open('plasma.inc','w').write('W0=%d\nW1=%d\nW2=%d\nW3=%d\n'%tuple(w)); open('pxpy.bin','wb').write(bytes(PX)+bytes(PY))
