import sys,math,re,collections; sys.path.insert(0,'w/hw'); import fullcmp,multiprocessing as mp
R=1022727/985248
def ok(x,y): return all((p<=40 and q<=40) or (p and q and abs(1200*math.log2(q*R/p))<=6) for p,q in zip(x,y))
def al(q):
    n,k,a,b=q; off=0; good=tot=0; sh=[]; bad=[]
    for i in range(0,len(b)-25,25):
        def sc(o): return sum(ok(a[i+j+o][1],b[i+j][1]) for j in range(25) if 0<=i+j+o<len(a))
        s=sc(off)
        if s<23:
            o=max(range(off-60,off+61),key=lambda z:(sc(z),-abs(z-off)))
            if sc(o)>s+3: off=o;s=sc(o);sh.append((round(b[i][0],1),o))
        if i+off+25>=len(a): break
        good+=s;tot+=25
        if s<20: bad.append((round(b[i][0],1),s))
    return n,k,'match %.2f%% of %d frames'%(100*good/tot,tot),'shifts',sh[:8],'poor',bad[:10],len(bad)
if __name__=='__main__':
    with mp.Pool(5) as p:
        D={r[0]:r for r in p.map(fullcmp.load,['zp','zn','zw'])}
        for r in p.imap(al,[(n,k,D['zp'][1][k][1],D[n][1][k][1]) for n in('zn','zw') for k in range(10)]): print(*r)
