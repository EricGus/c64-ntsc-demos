# left8.py PREFIX : frames with an edge in columns 4-12 that is there on all four lines (a strip at the left)
import sys,glob
from multiprocessing import Pool
from edge import j
if __name__=='__main__':
    fs=sorted(glob.glob('fr/%s*.png'%sys.argv[1]))
    with Pool(5) as p: r=p.map(j,fs,chunksize=8)
    b=[f for f,o,n in r if n==1 and any(4<=x<=12 for x in o)]
    print(sys.argv[1],len(fs),'frames, strip in',len(b),b[:4],b[-2:])
