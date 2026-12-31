import re,collections
def ev(n):
    r=[];a=None
    for l in open(n+'.log',errors='replace'):
        g=re.match(r'#\d+ \(Trace\s+exec ([0-9a-f]{4})\)\s+(\d+)/',l)
        if g: a,ln=g[1],int(g[2]); continue
        if l.startswith('.C:') and l.split()[-1].isdigit() and a: r.append((a,ln,int(l.split()[-1])))
    return r
if __name__=='__main__':
    for n,w,c,e in(('s_n','ceb0','ceca','cd73'),('s_p','cd73','cd73','cd73'),('n_n','1022','10c2','341b')):
        v=ev(n); k=collections.Counter(x[0] for x in v); print(n,dict(k),'calls per frame %.4f'%(k[c]/max(1,k[w]))); t=[x[2] for x in v if x[0]==w][20:]; d=collections.Counter(round((b-a)/100)*100 for a,b in zip(t,t[1:])); print(' cycles between frames',d.most_common(4),'last end line',max(x[1] for x in v if x[0]==e),'started',v[0][2])
