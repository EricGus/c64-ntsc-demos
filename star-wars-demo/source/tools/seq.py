import re,sys
f,a,b=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); P=[];p=None
for l in open(f,errors='replace'):
    m=re.match(r'#\d+ .*?(?:store|exec) (\w+)\)\s+(\d+)/\$\w+,\s*(\d+)/',l)
    if m: p=m; continue
    m=re.match(r'\.C:(\w{4}).*?SP:(\w\w).*?(\d+)\s*$',l)
    if m and p: P.append((int(m[3]),m[1],int(p[2]),int(p[3]),m[2])); p=None
c=[x[0] for x in P if x[1]=='0c03']; print([c[i]//1000 for i in range(len(c)-1) if 25000<c[i+1]-c[i]<60000 and c[i]>500e6])
for x in P:
    if a*1000<x[0]<b*1000: print(*x[1:],end=' | ')
print()
