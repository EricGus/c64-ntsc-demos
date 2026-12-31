import re
def ev(f):
    h=None
    for l in open(f,errors='replace'):
        g=re.match(r'#(\d+) \(Trace +(\w+) (\w+)\) +(\d+)/\S+ +(\d+)',l)
        if g: h=g; continue
        if h and l.startswith('.C:'):
            r=re.search(r'A:(\w\w) X:(\w\w)',l); yield h[2],h[3],l[3:7],int(h[4]),int(h[5]),r[1],int(l.split()[-1]); h=None
def frames(f):
    fr=[]
    for k,a,pc,ln,cy,A,c in ev(f):
        if pc=='3806': fr.append((c,[]))
        elif fr: fr[-1][1].append((ln,cy,a,A))
    return fr
if __name__=='__main__':
    n=frames('tn.log'); p=frames('tp.log'); print(len(n),len(p))
    for t,F,i in(('NTSC 1501 broken',n,1500),('NTSC 1502 good',n,1501),('NTSC 1504',n,1503),('NTSC 1505 broken',n,1504),('PAL',p,1200)):
        print(t,F[i][0]); print('  ',' '.join('%d.%d:%s=%s'%(l,c,a[2:],A) for l,c,a,A in F[i][1]))
