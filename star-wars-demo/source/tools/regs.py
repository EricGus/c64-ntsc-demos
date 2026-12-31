import re,sys,collections
f,lo=sys.argv[1],float(sys.argv[2])*1e6; p=None;h=collections.defaultdict(collections.Counter)
for l in open(f,errors='replace'):
    m=re.match(r'#\d+ .*?store (\w+)\)\s+(\d+)/\$\w+,\s*(\d+)/',l)
    if m: p=m; continue
    m=re.match(r'\.C:(\w{4})\s+((?:\w\w )+)\s*(\S+ \S+).*?- A:(\w\w) X:(\w\w) Y:(\w\w).*?(\d+)\s*$',l)
    if m and p and int(m[7])>lo: h[(m[1],m[3])][(int(p[2]),m[4])]+=1; p=None
for k,v in sorted(h.items(),key=lambda x:-sum(x[1].values()))[:40]: print(k,sum(v.values()),v.most_common(4))
