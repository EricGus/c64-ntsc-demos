import sys,glob,collections
from multiprocessing import Pool
from crop import rd
def job(a):
    f,ys=a; R=rd(f)[0]; w=len(R[0]); ref=tuple(R[100][20]); bk=lambda p: tuple(p)==(0,0,0)
    l=tuple(x for x in range(0,24,2) if tuple(R[100][x])!=ref); s=[]
    for y in ys:
        n=[x for x in list(range(0,40))+list(range(w-24,w)) if bk(R[y][x])]
        if n: s.append((y,n[0],n[-1]))
    return f[3:-4],l,tuple(s)
if __name__=='__main__':
    P=sys.argv[1]; ys=[y for r in sys.argv[2:] for y in range(*map(int,r.split('-')))]
    fs=sorted(glob.glob('fr/%s*.png'%P)); fs=fs[::max(1,len(fs)//300)]
    with Pool(4) as p: r=p.map(job,[(f,ys) for f in fs],chunksize=8)
    print(P,len(fs),'left strip in',[a for a,l,s in r if l][:8],[l for a,l,s in r if l][:1])
    for v,n in collections.Counter(s for a,l,s in r).most_common(6): print('  ',n,v)
