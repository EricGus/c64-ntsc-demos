# finds frames that don't continue the motion of their neighbors: odd.py PREFIX FROM TO [Y0 Y1 X0 X1]
import sys,os
from multiprocessing import Pool
from crop import rd
P=sys.argv[1]; a,b=int(sys.argv[2]),int(sys.argv[3]); 
def load(k):
    f='fr/%s%04d.png'%(P,k)
    if not os.path.exists(f): return None
    R=rd(f)[0]; return [b''.join(r) if not isinstance(r[0],int) else bytes(r) for r in R]
def job(r):
    lo,hi=r; out=[]; p=load(lo)
    for k in range(lo+1,hi):
        q=load(k)
        if p and q:
            best=None
            for s in range(-4,5):
                bad=[y for y in range(6,len(q)-6) if q[y][300:1100:12]!=p[y+s][300:1100:12]]
                if best is None or len(bad)<len(best[1]): best=(s,bad)
            full=[y for y in range(len(q)) if q[y]!=p[y]]
            out.append((k,best[0],len(best[1]),best[1][:3]+best[1][-3:],len(full)))
        if q: p=q
    return out
if __name__=='__main__':
    n=8; st=(b-a+n-1)//n
    with Pool(n) as pool: R=sum(pool.map(job,[(a+i*st-(i>0),min(b,a+(i+1)*st)) for i in range(n)]),[])
    for r in R: print(*r)
