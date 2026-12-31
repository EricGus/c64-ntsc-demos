import re,sys,collections
S=dict(re.findall(r'^\s*(\w+)\s*=\s*\$(\w+)',open('scene10b.sym').read(),re.M))
a0=int(S['common'],16)+12; end=int(S['line0'],16)-1
if sys.argv[1]=='addr': print('%x'%a0,'%x'%end,S['topirq'][-3:],S['step2'],S['kreq'],'%x'%(a0+4)); sys.exit()
L=open(sys.argv[1],errors='replace').read().split('\n'); lo=float(sys.argv[2])*1e6;hi=float(sys.argv[3])*1e6
ev=[]
for i,l in enumerate(L):
    k=re.search(r'\(Trace\s+exec (\w+)\)\s+(\d+)/\$\w+,\s+(\d+)/',l)
    if k and i+1<len(L) and L[i+1].startswith('.C'):
        t=int(L[i+1].split()[-1])
        if lo<t<hi: ev.append((int(k[1],16),t,int(k[2])))
open_=None; nest=0; rows=[]
for a,t,l in ev:
    if a==a0:
        if open_: nest+=1; print('NESTED at',t/1e6) if nest<6 else 0
        open_=(t,l)
    elif a==end and open_: rows.append((t-open_[0],l,open_[0])); open_=None
print('frames',len(rows),'nested',nest)
t0=ev[0][1] if ev else 0
g=collections.defaultdict(list)
for d,l,t in rows: g[int((t-t0)//5e5)].append((d,l))
for k in sorted(g): print('%.1f'%((t0+k*5e5)/1e6),'n',len(g[k]),'max',max(g[k]),end=' | ')
print()
