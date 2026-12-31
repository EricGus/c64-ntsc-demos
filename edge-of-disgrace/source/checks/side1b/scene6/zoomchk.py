# zoomchk.py PREFIX : zoomer pictures: gray block at the left, black lines above and below, side lines
import sys,glob,collections
from multiprocessing import Pool
from crop import rd
def job(f):
    R=rd(f)[0]; k=lambda p: tuple(p)==(0,0,0); w=424
    g=[y for y in range(29,45) if tuple(R[y][57])!=tuple(R[60][20])]
    full=tuple(y for y in range(253) if all(k(R[y][x]) for x in range(0,w,8)))
    part=tuple(y for y in list(range(20,28))+list(range(238,250)) if y not in full and any(k(R[y][x]) for x in list(range(0,56,5))+list(range(385,424,5))))
    side=sum(1 for y in range(32,236) if tuple(R[y][20])!=tuple(R[60][20]) or tuple(R[y][400])!=tuple(R[60][20]))
    return f,(len(g),full,part,side)
if __name__=='__main__':
    fs=sorted(glob.glob('fr/%s[0-9]*.png'%sys.argv[1]))
    with Pool(8) as p: r=p.map(job,fs,chunksize=16)
    C=collections.Counter(v for _,v in r)
    for v,n in C.most_common(14): print(n,v,[f[3:-4] for f,x in r if x==v][:3])
