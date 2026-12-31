from ev2 import ev
import math
K=.96339
def calls(f):
    o=[];c=None;R=[0]*25
    for x in ev(f):
        pc=int(x[2],16)
        if x[1] in('9000','e800'):
            if c: c[3]=tuple(R); o.append(c)
            c=[x[6],x[3],x[1],None,[]]
        elif x[1][:2]=='d4' and pc>=0x9000:
            R[int(x[1],16)-0xd400]=int(x[5],16)
            if c: c[4].append((x[6]-c[0],x[1][2:],int(x[5],16),x[2]))
    return [c for c in o if c[4]]
P,N=calls('mfP.log'),calls('mfN.log')
def sw(L): return [i for i in range(1,len(L)) if L[i][2]!=L[i-1][2]]
sp,sn=sw(P),sw(N); print(len(P),len(N),sp,[P[i][0] for i in sp],sn,[N[i][0] for i in sn])
f=lambda a,r:a[r]|a[r+1]<<8
def d(a,b,pw=False):
    o=[]
    for r in range(25):
        if r in(0,7,14):
            x,y=f(a,r),f(b,r)
            if x>60 or y>60:
                c=1200*math.log2(max(y,1)/max(x,1)/K)
                if abs(c)>9: o.append('v%d %04x/%04x %+.0fc w%02x'%(r//7,x,y,c,a[r+4]))
        elif r in(1,8,15): pass
        elif a[r]!=b[r]: o.append('%02x:%02x/%02x'%(r,a[r],b[r]))
    return o
def seg(i,j,n,nm):
    b=0
    for k in range(n):
        x=d(P[i+k][3],N[j+k][3])
        if x: 
            b+=1
            if b<9: print(' ',nm,k,P[i+k][0],N[j+k][0],x[:6])
    print(nm,n,'calls, different',b)
n=min(sp[0],sn[0]); seg(sp[0]-n,sn[0]-n,n,'old'); 
seg(sp[0],sn[0],min(sp[1]-sp[0],sn[1]-sn[0]),'0C'); n=min(len(P)-sp[1],len(N)-sn[1]); seg(sp[1],sn[1],n,'0D')
# split registers in the zoomer
import collections
C=collections.Counter()
for c in N:
    if c[0]<160.5e6: continue
    w=c[4]
    for a,b in zip(w,w[1:]):
        if b[0]-a[0]>400: C[(a[1],b[1],(b[0]-a[0])//50*50)]+=1
print(C.most_common(20))
