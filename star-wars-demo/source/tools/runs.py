import emu,music,math,multiprocessing as mp
def one(q):
    f,P=q;N=music.TUNES[f][3];n=emu.LEN[f];a,_=emu.run(f,(),n);b,_=emu.run(f,P,n if not N else n*N//(N-1)+2);b=[x for x in b if x];r=[]
    for v in(0,7,14):
        cur=None
        for i in range(12,min(len(a),len(b))):
            x=a[i][v]|a[i][v+1]<<8;y=b[i][v]|b[i][v+1]<<8;c=1200*math.log2(y/(x*music.R)) if x and y else 0;w=a[i][v+4]
            if abs(c)>6 and w&0x70:
                if cur and i-cur[2]<=2: cur[2]=i;cur[4]=max(cur[4],abs(c));cur[6]=x
                else: cur=[v//7,i,i,hex(w),abs(c),x,x];r.append(cur)
    return f,[(c[0],c[1],c[2]-c[1]+1,c[3],round(c[4]),c[5],c[6]) for c in r]
if __name__=='__main__':
    P=music.patches()
    with mp.Pool(5) as p:
        for f,r in p.imap(one,[(f,P[f]) for f in((1,0),(1,13),(1,14),(1,26),(1,33),(2,1),(2,8))]): print(f,len(r),'runs (voice, frame, frames, wave, worst cents, freq from, to):',sorted(r,key=lambda z:-z[2])[:9])
