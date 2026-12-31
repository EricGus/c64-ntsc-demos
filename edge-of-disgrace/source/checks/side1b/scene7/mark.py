# mark.py Y0 Y1 X1 PREFIX... : frames with light pixels in the left border, below the black line
import sys,glob
from multiprocessing import Pool
from crop import rd
Y0,Y1,X1=map(int,sys.argv[1:4])
def job(f):
    R=rd(f)[0]; o=[]
    for y in range(Y0,Y1):
        ref=R[Y1+40][4]
        xs=[x for x in range(0,X1) if R[y][x]!=ref]
        if xs: o.append((y,xs[0],xs[-1],tuple(R[y][xs[-1]])))
    return f[-8:-4],o
if __name__=='__main__':
    for P in sys.argv[4:]:
        fs=sorted(glob.glob('fr/%s*.png'%P))
        with Pool(6) as p: r=p.map(job,fs,chunksize=16)
        b=[x for x in r if x[1]]; print(P,len(fs),'frames, marks in',len(b)); [print(' ',x) for x in b[::max(1,len(b)//7)]]
