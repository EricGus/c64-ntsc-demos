import sys,re,collections
f,t,ad=sys.argv[1],float(sys.argv[2]),sys.argv[3:]
D=collections.defaultdict(collections.Counter); C=collections.defaultdict(collections.Counter); cyc=None
for l in open(f):
    m=re.match(r'#\d+ .*?/\$\w+,\s*(\d+)/',l)
    if m: cyc=int(m[1]); continue
    m=re.match(r'\.C:(\w{4})  10 (\w\w) .* (\d+)\s*$',l)
    if m and int(m[3])>t*1e6: D[m[1]][int(m[2],16)]+=1; C[m[1]][cyc]+=1
for a in sorted(D): print(a,'slide',dict(sorted(D[a].items())),'cycle',dict(sorted(C[a].items())))
