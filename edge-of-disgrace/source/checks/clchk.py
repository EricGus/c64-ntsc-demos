# clchk.py FILE : cloth window, writes of $D011/$D018/$DD00 per frame: line/cycle signature
import re,sys,collections
S=collections.Counter(); fr=[]; cur=None; last=0
for x in open(sys.argv[1]).read().split(' | '):
    m=re.search(r'(d011|d018|dd00)@(\w+) A(..) (\d+):(\d+) \((\d+)\)',x)
    if not m: continue
    l,c,t=int(m[4]),int(m[5]),int(m[6])
    if not 100<=l<=240: continue
    if cur is None or l<cur[-1][1] or (l==cur[-1][1] and t-last>8): cur=[]; fr.append(cur)
    last=t; cur.append((m[1],l,c))
for f in fr: S[tuple(f)]+=1
print('frames',len(fr),'patterns',len(S))
for k,n in S.most_common(6): print(n,len(k),k[:9],k[-9:])
Q=collections.Counter()
for k,n in S.items():
    for r,l,c in k:
        if 107<=l<=233: Q[r,l&7,c]+=n
print(sorted(Q.items())[:60])
