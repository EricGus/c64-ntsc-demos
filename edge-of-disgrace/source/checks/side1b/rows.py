import collections,sys
from an1 import ev
# frames whose sprite rows aren't evenly spaced (more than 1 line of variation) or whose number of rows doesn't reach the bottom
for f,hz in(('q1',985248),('n1',1022727)):
    fr=[]; t0=None
    for k,a,pc,ln,cy,c in ev(f+'.log'):
        if pc=='3806': t0=t0 or c; fr.append([c,[],ln])
        elif pc=='003d' and fr: fr[-1][1].append((ln,cy))
    bad=[]
    for c,r,l0 in fr[1:-1]:
        g=[b[0]-a[0] for a,b in zip(r,r[1:])]
        late=[i for i,(l,cy) in enumerate(r) if cy<20]
        if g and (max(g)-min(g)>1 or r[-1][0]<195): bad.append((round((c-t0)/hz,2),c,l0,[l for l,_ in r]))
    print(f,len(fr),'odd',len(bad)); 
    for b in bad[:6]+bad[-6:]: print('  ',b)
    print('  frame starts',collections.Counter(x[2] for x in fr).most_common(5),'gaps',collections.Counter(y[0]-x[0]>1.5*(19656 if f=='q1' else 17095) for x,y in zip(fr,fr[1:])))
