# color spans along one line of pictures: spans.py Y FILE...
import sys
from crop import rd
y=int(sys.argv[1])
for f in sys.argv[2:]:
    R=rd(f)[0]; r=R[y]; out=[]; s=0
    for x in range(1,len(r)+1):
        if x==len(r) or r[x]!=r[s]: out.append('%d-%d:%s'%(s,x-1,r[s].hex()[:6])); s=x
    print(f[-10:-4],len(r),len(R),' '.join(out)[:300])
