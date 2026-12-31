import sys,os,collections
from multiprocessing import Pool
from crop import rd
P,a,b=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
def f(k):
    n='fr/%s%04d.png'%(P,k)
    if not os.path.exists(n): return None
    R=rd(n)[0]; bg=R[20][5]
    L=[y for y in range(30,120) if any(p!=bg for p in R[y][0:40])]
    E=[(y,next((x for x in range(len(R[y])-1,0,-1) if R[y][x]!=bg),0)) for y in range(40,115) if R[y][380]!=bg]
    e=collections.Counter(x for y,x in E); return k,L,[t for t in E if t[1]!=len(R[0])-1][:4]
if __name__=='__main__':
    with Pool(8) as p: r=[x for x in p.map(f,range(a,b)) if x]
    bad=[x for x in r if x[1] or x[2]]; print(len(r),len(bad))
    for x in bad[:45]: print(*x)
