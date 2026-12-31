import re,sys,collections
def rd(f): return [(a,p,A,int(l),int(c),int(t)) for a,p,A,l,c,t in re.findall(r'(\w{4})@(\w{4}) A(\w\w) (\d+):(\d+) \((\d+)\)',open(f).read())]
f=sys.argv[1]; s=rd(f+'a'); C=collections.defaultdict(collections.Counter)
for a,p,A,l,c,t in s:
    if a=='d020' and p>='4b00' and p<'5300': C[p][c]+=1
print('border writes:',{p:dict(sorted(x.items())) for p,x in C.items()})
b=[(l,A) for a,p,A,l,c,t in s if p=='4e0e' and a=='d020']; print('lower edge lines',[x[0] for x in b])
b=[l for a,p,A,l,c,t in s if p=='4da1' and a=='d020']; print('upper edge lines',b)
s=rd(f+'b'); C=collections.defaultdict(collections.Counter); fr=[]; bad=0
for a,p,A,l,c,t in s:
    if p=='8232': fr.append([])
    if p in('8252','8258','8262'):
        C[p][c]+=1; fr[-1].append((p,l,c,A))
print('line loop:',{p:dict(x) for p,x in C.items()},'frames',len(fr))
for x in fr:
    d=[(l&7,A) for p,l,c,A in x if p=='8258']
    if any((A=='3B')!=(k in(7,0,1)) for k,A in d): bad+=1
print('frames with $D011 pattern off',bad)
s=rd(f+'c'); st=[t for a,p,A,l,c,t in s if p=='85a6']; ov=[]; last=None; er=[]
for a,p,A,l,c,t in s:
    if p=='826a': e=l
    if p=='8279': er.append(((l-e)%263))
fr2=[t for a,p,A,l,c,t in s if p=='826a']
print('pictures',len(st),'frames',len(fr2),'longest from picture end to exit',max(er) if er else 0)
g=collections.Counter(round((b-a)/17.095) for a,b in zip(st,st[1:])); print('frames between steps',dict(g))
