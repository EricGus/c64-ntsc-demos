# wl.py LOG C0 [N] : register writes per line of the frame(s) starting after cycle C0
import sys,re
c0=int(sys.argv[2]); n=int(sys.argv[3]) if len(sys.argv)>3 else 1; L=open(sys.argv[1]); last=-1; fr=-1; row=[]; out=[]
h=None
for l in L:
    if l[0]=='#' and 'Trace' in l:
        g=re.match(r'#\d+ \((\w+)\s+(\w+) (\w+)\)\s+(\d+)/\S+\s+(\d+)/',l)
        if not g: continue
        h=(g[2][0]+g[3][-2:],int(g[4]),int(g[5]))
    elif l[:2]=='.C' and h:
        cy=int(l.split()[-1]);
        if cy<c0: continue
        if h[1]<last: fr+=1
        if fr>=n: break
        if fr>=0:
            if not out or out[-1][0]!=h[1]: out.append((h[1],[]))
            a=re.search(r'A:(..)',l)[1]; out[-1][1].append('%s@%d=%s'%(h[0][1:],h[2],a))
        last=h[1]
p=None;k=0
for a,b in out+[(None,[])]:
    s=' '.join(b)
    if s==p: k+=1; continue
    if p is not None: print(st,'x%d'%k,p)
    p=s; st=a; k=1
