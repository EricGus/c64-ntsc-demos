import re,sys,collections
for f,pcs in (('w/d1.log',['82e9']),('w/d2.log',['82cb','82e7']),('w/d4.log',['82d8'])):
    p=None;C=collections.defaultdict(list)
    for l in open(f,errors='replace'):
        m=re.match(r'#\d+ .*?\s(\d+)/\$\w+,\s*(\d+)/',l)
        if m: p=int(m[1]); continue
        m=re.match(r'\.C:(\w{4}).*?(\d+)\s*$',l)
        if m and m[1] in pcs: C[m[1]].append((p,int(m[2])//1000))
    for k,v in C.items():
        late=[x for x in v if x[0]<60]; print(f,k,len(v),'late',len(late),late[:12],late[-3:],'range',v[0][1],v[-1][1])
