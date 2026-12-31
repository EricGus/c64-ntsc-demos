# outl.py PREFIX : which outline pixels (black) differ from the usual picture, all frames
import sys,glob,collections
from multiprocessing import Pool
from crop import rd
def job(f):
    R=rd(f)[0]; h=len(R); k=lambda p: tuple(p)==(0,0,0)
    o=[]; B=tuple(R[8][8])
    top=next((y for y in range(10,60) if k(R[y][200])),None); bot=next((y for y in range(h-1,150,-1) if k(R[y][200])),None)
    if top is None or bot is None: return f,('no line',top,bot)
    L=next((x for x in range(0,80) if k(R[top][x])),None); Rr=next((x for x in range(423,300,-1) if k(R[top][x])),None)
    miss=[y for y in range(top,bot+1) if not k(R[y][L]) or not k(R[y][Rr])] if L is not None and Rr is not None else ['?']
    edge=sum(1 for y in range(h) for x in list(range(0,(L or 1)))[::3]+list(range((Rr or 422)+1,424))[::3] if tuple(R[y][x])!=B)
    return f,(top,bot,L,Rr,len(miss),edge)
if __name__=='__main__':
    fs=sorted(glob.glob('fr/%s*.png'%sys.argv[1]))
    with Pool(8) as p: r=p.map(job,fs,chunksize=16)
    C=collections.Counter(v for _,v in r)
    for v,n in C.most_common(8): print(n,v,[f[3:-4] for f,w in r if w==v][:4])
