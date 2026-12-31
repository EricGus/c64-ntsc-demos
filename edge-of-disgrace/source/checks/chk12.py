"""chk12.py NAME LO: every scroller frame: jitter, calculation finished in time, frames without a new picture"""
import sys,collections
from rd import ev
e=ev('q/%s.log'%sys.argv[1],float(sys.argv[2])); K=[i for i,x in enumerate(e) if x[3]==0xf0e]; bad=0;late=0;skip=0;worst=-99999;H=collections.Counter();A=collections.Counter();S=collections.Counter();ns=[];mm=0
for a,b in zip(K,K[1:]):
    s=e[a]; seg=e[a:b]; T=e[b][0]-s[0]; A[e[a+1][2]]+=1
    end=[x for x in seg if x[3]==int(open('sp.txt').read(),16)]; c=[x for x in seg if x[3]==0x1077]; d=[x for x in seg if x[3]==0x2f00]
    n=(end[0][0]-s[0])//65 if end else 0; ns.append(n)
    if c: worst=max(worst,c[0][0]-s[0]-T); H[n//10*10]+=1
    else: skip+=1
    if d and end: mm=max(mm,d[0][0]-end[0][0])
    for x in seg[2:]:
        if 'D016' in x[4] and x[3]<0x1015: S[(x[2],x[4][9:12])]+=1
print(sys.argv[1],'frames',len(K),'sizes',min(ns),max(ns),'cycle after jitter fix',dict(A),'without a new picture',skip,'= 1 in %.2f'%(len(K)/max(1,skip)),'closest finish before next',-worst,'longest music',mm); print('D016',S.most_common(8))
