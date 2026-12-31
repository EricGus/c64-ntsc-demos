import re,sys,collections
def rd(f): return [(a,p,A,int(l),int(c),int(t)) for a,p,A,l,c,t in re.findall(r'(\w{4})@(\w{4}) A(\w\w) (\d+):(\d+) \((\d+)\)',open(f).read())]
f=sys.argv[1]; C=collections.defaultdict(collections.Counter); fr=[]
for a,p,A,l,c,t in rd(f+'b'):
    if p=='8232': fr.append([])
    if fr and p in('8252','8258','8262'): C[p][c]+=1; fr[-1].append((p,l,A))
print({p:dict(x) for p,x in C.items()},'frames',len(fr),'pattern off',sum(any((A=='3B')!=((l&7) in(7,0,1)) for p,l,A in x if p=='8258') for x in fr))
s=rd(f+'c'); st=[t for a,p,A,l,c,t in s if p=='85a5']; miss=sum(p=='822c' for a,p,*r in s)
g=collections.Counter(round((b-a)/17.095) for a,b in zip(st,st[1:])); print('steps',len(st),'frames',sum(p=='8204' for a,p,*r in s),'frames between steps',dict(g),'missed second interrupt',miss)
# step end (sline) must come before next 8204
w=[];top=None
for i,(a,p,A,l,c,t) in enumerate(s):
    if p=='8294':
        n=[x for x in s[i+1:i+6] if x[1]=='8204']
        if n: w.append((n[0][5]-t)*1000//65)
print('lines left before next picture, least',sorted(w)[:6])
print([(p,A,t) for a,p,A,l,c,t in s if a=='000f' or p=='ea00'])
