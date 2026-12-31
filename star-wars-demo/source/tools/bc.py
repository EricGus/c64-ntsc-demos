# bc.py LOG : per line, cycle at which the STX/SAX $D016 store is logged (last full frames)
import re,sys,collections
L=open(sys.argv[1],errors='replace').read().splitlines(); ev=[];p=None
for l in L:
    m=re.match(r'#\d+ .*?\s(\d+)/\$\w+,\s*(\d+)/',l)
    if m: p=(int(m[1]),int(m[2])); continue
    m=re.match(r'\.C:(\w{4})\s+((?:\w\w )+)',l)
    if m and p: ev.append((int(l.split()[-1]),int(m[1],16),m[2][:2],p))
end=ev[-1][0]; per=int(sys.argv[2]); h=collections.defaultdict(collections.Counter)
for c,a,o,(ln,cy) in ev:
    if c>end-10*per and 0x8000<=a<0xa400 and o in('8E','83','8D') : h[(o,cy)][ln]+=1
for k,v in sorted(h.items(),key=lambda x:-sum(x[1].values()))[:14]: print(k,sum(v.values()),'lines',sorted(v)[:14])
