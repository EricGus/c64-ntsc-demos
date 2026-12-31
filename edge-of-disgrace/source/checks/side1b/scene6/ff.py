# ff.py PREFIX : frames with a light gray block at columns 56..61 in the first lines
import sys,glob
from multiprocessing import Pool
from crop import rd
def job(f):
    R=rd(f)[0]; return f[-9:-4],[y for y in range(29,40) if tuple(R[y][57])==(205,205,205)]
if __name__=='__main__':
    for P in sys.argv[1:]:
        fs=sorted(glob.glob('fr/%s*.png'%P))
        with Pool(6) as p: b=[x for x in p.map(job,fs,chunksize=16) if x[1]]
        print(P,len(fs),'frames, gray blocks in',len(b),b[:4])
