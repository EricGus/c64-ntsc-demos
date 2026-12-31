import sys,re,collections
for n,hz in (('mp',985248),('mn',1022727)):
    ev=[];L=None
    for l in open(n+'.log',errors='replace'):
        m=re.match(r'#\d+ \(Trace\s+(\w+)\s+(\w+)\)\s+(\d+)/\$\w+,\s*(\d+)',l)
        if m: L=int(m[3]); continue
        if l.startswith('.C:'): p=l.split(); ev.append((int(p[-1]),p[0][3:],L))
    t0=[e for e in ev if e[1] in('eb24',)][0][0] if any(e[1]=='eb24' for e in ev) else 0
    q=[];last=None
    for t,a,l in ev:
        if a in('eb24','eb27','f877','f88d','f0dc') or t<t0: continue
        if a=='ea34':
            if last=='ea34': continue
        last=a; q.append('%s:%.2f'%(a,(t-t0)/hz))
    print(n,' '.join(q[:60]))
    d=[];s=None;mu=[];ms=None
    for t,a,l in ev:
        if a=='f877': s=t
        if a=='f88d' and s: d.append(t-s); s=None
        if a=='eb24': ms=t
        if a=='eb27' and ms: mu.append((t-ms,round((t-t0)/hz,1),l)); ms=None
    print(' star drawings',len(d),'cycles avg',sum(d)//len(d),'max',max(d),' music max',sorted(mu)[-4:])
    b=collections.Counter(l for t,a,l in ev if a=='f2c8' or (a not in('eb24','eb27','f877','f88d','f0dc') and False))
