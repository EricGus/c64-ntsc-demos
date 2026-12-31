"""s10chk.py LOG FROM_M : register writes by program address, with the raster positions seen; margin of the picture interrupt"""
import re,sys,collections
S=dict(re.findall(r'^\s*(\w+)\s*=\s*\$(\w+)',open('scene10b.sym').read(),re.M)); G=int(S['G'],16); end=int(S['line0'],16)-1
c=collections.defaultdict(collections.Counter); prev=None; pt=None; last=None; margin=[]; lo=float(sys.argv[2])*1e6
for l in open(sys.argv[1],errors='replace'):
    k=re.search(r'\(Trace\s+(\w+) (\w+)\)\s+(\d+)/\$\w+,\s+(\d+)/',l)
    if k: prev=k; continue
    if prev and l.startswith('.C'):
        t=int(l.split()[-1]); a=int(l[3:7],16)
        if t>lo and t!=pt or a!=last:
            if t>lo:
                ln,cy=int(prev[3]),int(prev[4])
                if a==end: e=t
                elif a==0xf36:
                    if 'e' in globals(): margin.append((t-e,t))
                elif G<=a<G+8100:
                    o=(a-G)%324; r=(a-G)//324; c['row+%x'%o][(ln-8*r,cy)]+=1
                else: c['%04x %s'%(a,l[14:26].strip())][(ln,cy)]+=1
        pt,last=t,a; prev=None
for k in sorted(c): print(k,sum(c[k].values()),'first/last',min(c[k]),max(c[k]),'most',c[k].most_common(3))
print('margin',sorted(margin)[:3])
