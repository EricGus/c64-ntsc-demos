# heavy.py TRACE : split at $0c03; exclusive cycles per subroutine in the frame with least idle vs. median same-type frame
import sys,re,collections
rows=[]
for l in open(sys.argv[1],errors='replace'):
    m=re.match(r'\.C:(\w{4})  (\w\w).*?SP:(\w\w).*?(\d+)\s*$',l)
    if m: rows.append((int(m[1],16),int(m[2],16),int(m[3],16),int(m[4])))
L=rows[-1][3]; rows=[r for r in rows if L-r[3]<3000000]
st=[('main',256)];F=[collections.Counter()]
for (a,o,s,c),(a2,o2,s2,c2) in zip(rows,rows[1:]):
    while len(st)>1 and s>st[-1][1]: st.pop()
    if a==0x0c03: F.append(collections.Counter())
    n=st[-1][0]
    if 0x800<=a<=0x815:n='IDLE'
    F[-1][n]+=c2-c
    if o==0x20 and s2==s-2: st.append(('%04x'%a2,s2))
    elif s2<=s-3: st.append(('irq%04x'%a2,s2))
F=F[1:-1]
F=[f for f in F if f['5a5c']>100]
F.sort(key=lambda f:f['IDLE'])
h=F[0]; m=F[len(F)//2]
for i in range(3): print('low idle',F[i]['IDLE'])
print('heavy idle',h['IDLE'],'median idle',m['IDLE'])
d={k:h[k]-m[k] for k in set(h)|set(m)}
for k,v in sorted(d.items(),key=lambda x:-abs(x[1]))[:12]: print(k,v,'(heavy %d, median %d)'%(h[k],m[k]))
