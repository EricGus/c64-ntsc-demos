# prof.py TRACE [N]: exclusive/inclusive cycles per subroutine (JSR/IRQ), from an all-instruction trace
import sys,re,collections
inc=collections.Counter();exc=collections.Counter();cnt=collections.Counter()
rows=[]
for l in open(sys.argv[1],errors='replace'):
    m=re.match(r'\.C:(\w{4})  (\w\w).*?SP:(\w\w).*?(\d+)\s*$',l)
    if m: rows.append((int(m[1],16),int(m[2],16),int(m[3],16),int(m[4])))
L=rows[-1][3]; rows=[r for r in rows if L-r[3]<2000000]
st=[('main',256)]
irq={}
for (a,o,s,c),(a2,o2,s2,c2) in zip(rows,rows[1:]):
    # entering
    while len(st)>1 and s>st[-1][1]: st.pop()
    d=c2-c
    exc[st[-1][0]]+=d
    for n in {x[0] for x in st}: inc[n]+=d
    if o==0x20 and s2==s-2: st.append(('%04x'%a2,s2)); cnt['%04x'%a2]+=1
    elif s2<=s-3 and o not in(0x20,): st.append(('irq%04x'%a2,s2)); cnt['irq%04x'%a2]+=1
T=rows[-1][3]-rows[0][3]; fr=T/float(sys.argv[2])
print('frames %.2f'%fr)
for n,v in inc.most_common(34): print('%-9s n/f %5.2f incl/f %7.0f excl/f %7.0f'%(n,cnt[n]/fr,v/fr,exc[n]/fr))
