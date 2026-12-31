# lcs.py LOG PCLO PCHI : line/cycle spread per writing instruction and value
import re,collections,sys
lo,hi=int(sys.argv[2],16),int(sys.argv[3],16); C=collections.defaultdict(list); h=None; seen=[]
for l in open(sys.argv[1]+'.log'):
    m=re.match(r'#\d+ .*?(\d+)/\$\w+, *(\d+)/',l)
    if m: h=(int(m[1]),int(m[2])); continue
    m=re.match(r'\.C:(....)  (.*?)\s+- A:(..).*?(\d+)$',l)
    if m and h:
        if m[1] in('e900','1e00','a000') : print(m[1],h,m[4])
        if lo<=int(m[1],16)<hi: C[m[1],m[2][9:].strip()].append((h[0],h[1],m[3]))
for k in sorted(C):
    v=C[k]; cy=[c for _,c,_ in v]; ln=[x for x,_,_ in v]
    print(*k,len(v),'cycles',min(cy),'-',max(cy),'lines',min(ln),'-',max(ln),'first',v[:3],'last',v[-2:])
