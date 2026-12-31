import sys,glob,collections
from multiprocessing import Pool
from crop import rd
def j(f):
    R=rd(f)[0]; w=len(R[0]); o=[]
    for y in(60,100,140,200):
        r=[tuple(p) for p in R[y]]; s=[(0,r[0])]
        for x in range(1,w):
            if r[x]!=r[x-1]: s.append((x,r[x]))
        o.append(tuple(x for x,_ in s[1:]))
    return f[3:-4],o[1],len(set(o))
if __name__=='__main__':
    fs=sorted(glob.glob('fr/%s*.png'%sys.argv[1]))
    with Pool(6) as p: r=p.map(j,fs,chunksize=8)
    last=None
    for f,o,n in r:
        if (o,n)!=last: print(f,o[:14],'lines alike' if n==1 else 'lines differ')
        last=(o,n)
