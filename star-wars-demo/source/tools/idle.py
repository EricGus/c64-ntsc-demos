# idle.py TRACE CYC: per frame (cut at music call $0c03) cycles in the idle loop, plus calls of heavy routines
import sys,re
F=[];cur=None;prev=None
for l in open(sys.argv[1],errors='replace'):
    m=re.match(r'\.C:(\w{4})  (\w\w).*?A:(\w\w).*?SP:(\w\w).*?(\d+)\s*$',l)
    if not m: continue
    a=int(m[1],16);c=int(m[5])
    if prev and 0<c-prev[1]<100 and cur is not None and 0x800<=prev[0]<=0x815: cur['idle']+=c-prev[1]
    if a==0x0c03:
        if cur: F.append(cur)
        cur={'t':c,'idle':0,'sp':m[4],'n':{},'v':''}
    if cur is not None:
        if a in(0x5a5c,0x5c69,0x5f00,0x5b0b,0x5405): cur['n'][m[1]]=cur['n'].get(m[1],0)+1
        if a==0x5857: cur['v']=m[3]
    prev=(a,c)
for f in F: print(f['t'],'idle',f['idle'],'sp',f['sp'],f['v'],' '.join(k+'x%d'%v for k,v in sorted(f['n'].items())))
