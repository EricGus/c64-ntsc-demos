# counts faulty frames of the tube: every line must have $D011 on 7-8, $D018 on 12, $D021-$D023 on 62-63; edges constant
import re,sys,collections
s=sys.stdin.read(); F=[];f=None
for a,p,l,c in re.findall(r'(\w{4})@(\w{4}) A\w\w (\d+):(\d+)',s):
    l=int(l);c=int(c)
    if p=='0f34': f=[];F.append(f)
    if f is not None: f.append((a,p,l,c))
B=collections.Counter(); E=collections.Counter(); bad=0
for f in F[1:-1]:
    b=[x for x in f if 60<=x[2]<=184 and x[1] not in('0f34',) and not({'d011':x[3] in(7,8),'d018':x[3]==12}.get(x[0],62<=x[3]<=63))]
    n=sum(60<=x[2]<=184 for x in f)
    e=tuple((x[0],x[2],x[3]) for x in f if x[2]>184); s0=tuple((x[0],x[2],x[3]) for x in f if x[2]<60)
    E[e]+=1; B[s0]+=1
    if b or n<370: bad+=1; print('bad',n,b[:6]) if bad<4 else 0
print('frames',len(F)-2,'faulty',bad,'start shapes',len(B),sorted(B.values()),'end shapes',len(E),sorted(E.values()))
for e in E.most_common(3): print(e)
