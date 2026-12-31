import emu,music,math,collections,multiprocessing as mp
def one(a):
    f,P=a; N=music.TUNES[f][3]; n=emu.LEN[f]
    a,_=emu.run(f,(),n); b,W=emu.run(f,P,n if not N else n*N//(N-1)+2); d=emu.SH.get(f,0)
    pat=collections.Counter(sum(x is not None for x in b[i:i+N]) for i in range(0,len(b)-N,N)) if N else 'every call'
    b=[x for x in b if x]; k=min(len(a),len(b)); cents=[]; oth=0; worst=[]
    for i in range(k):
        for v in(0,7,14):
            x=a[i][v]|a[i][v+1]<<8; y=b[i][v]|b[i][v+1]<<8
            if x and y:
                c=1200*math.log2(y/(x*music.R)); 
                if a[i][v+4]&0xf0 and a[i][v+4]&0x80==0: cents.append(c); 
                if abs(c)>8 and a[i][v+4]&0x80==0: worst.append((i,v//7,x,y,round(c,1)))
            elif x!=y: oth+=1
        oth+=any(a[i][r]!=b[i][r] for r in range(25) if r not in(0,1,7,8,14,15))
    code=set(range(0,0)); 
    for x,o,nw in P:
        if len(nw)>=5: code|=set(range(x+d,x+d+len(nw)))
    ov=sorted(hex(x) for x in code&W)
    z=sorted(cents); return f,N,'calls compared',k,'cents min %.1f 1%% %.1f median %.2f 99%% %.1f max %.1f'%(z[0],z[len(z)//100],z[len(z)//2],z[-len(z)//100],z[-1]),'within 5c: %.2f%%'%(100*sum(abs(c)<=5 for c in z)/len(z)),'other registers differ in',oth,'played per N',pat,'writes into new code',ov,'off by >8c',len(worst),worst[:4]
if __name__=='__main__':
    with mp.Pool(5) as p:
        for r in p.imap(one,[x for x in music.patches().items() if x[0] in music.TUNES]): print(*r,flush=True)
