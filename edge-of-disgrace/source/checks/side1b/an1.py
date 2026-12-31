import re,collections
def ev(f):
    h=None
    for l in open(f,errors='replace'):
        g=re.match(r'#(\d+) \(Trace +(\w+) (\w+)\) +(\d+)/\S+ +(\d+)',l)
        if g: h=g; continue
        if h and l.startswith('.C:'): yield h[2],int(h[3],16),l[3:7],int(h[4]),int(h[5]),int(l.split()[-1]); h=None
if __name__=='__main__':
    for f,hz in (('q1',985248),('n1',1022727)):
        d=collections.defaultdict(list); L=[]; s=None
        for k,a,pc,ln,cy,c in ev(f+'.log'):
            d[pc].append((c,ln))
            if pc=='3806': s=(c,ln)
            if pc=='385d' and s: L.append((c-s[0],s[1],ln)); s=None
        t0=d['3806'][0][0]; T=lambda p:[round((x[0]-t0)/hz,2) for x in d[p]]
        print(f,'start',round(t0/hz,2),'frames',len(L),'longest',max(L),'ends at',collections.Counter(x[2] for x in L).most_common()[-3:]); print(' decoded',T('4149')); print(' shown  ',T('4153')); print(' first row line',min(x[1] for x in d['003d']), 'scene 2',T('0a00'))
