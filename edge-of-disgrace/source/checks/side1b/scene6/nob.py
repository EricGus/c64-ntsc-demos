# nob.py PREFIX : frames where two colors meet without a black line between them (gap or strip), by column
import sys,glob,collections
from multiprocessing import Pool
from crop import rd
K=(0,0,0)
def j(f):
    R=rd(f)[0]; o=set()
    for y in(70,100,125,150,190):
        r=[tuple(p) for p in R[y]]
        for x in range(1,len(r)):
            if r[x]!=r[x-1] and K not in(r[x],r[x-1]): o.add(x)
    return f[3:-4],tuple(sorted(o))
if __name__=='__main__':
    fs=sorted(glob.glob('fr/%s*.png'%sys.argv[1]))
    with Pool(4) as p: r=p.map(j,fs,chunksize=8)
    b=[(f,o) for f,o in r if o]; print(sys.argv[1],len(fs),'frames,',len(b),'with colors meeting:'); 
    print("  ",[(f,o[:4]) for f,o in b[::max(1,len(b)//14)]]); print("   by column",collections.Counter(x for f,o in b for x in o).most_common(12))
