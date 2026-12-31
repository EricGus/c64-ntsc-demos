# cmp5.py : compares the cloth window of NTSC frames with PAL frames, colors as ranks of brightness-coded classes
import glob,sys,collections
sys.path.insert(0,'.'); from png import load
def cls(p):
    r=load(p); return r
def rows(p):
    r=load(p); return [tuple(tuple(x[:3]) if not isinstance(x,int) else x for x in q) for q in r]
P={f:rows(f) for f in sorted(glob.glob('q/st%s*.png'%sys.argv[1]))}; N={f:rows(f) for f in sorted(glob.glob('q/st%s*.png'%sys.argv[2]))}
def norm(row):  # color -> order of palette by first appearance over the window is done by caller
    return row
def key(win):
    # map by nearest palette class: hue bucket
    o=[]
    for q in win:
        for c in q:
            r,g,b=c; o.append((r>g+40)-(g>r+40)+3*((b>r+40)-(r>b+40))+20*((r+g+b)//160))
    return o
for y in (16,): pass
f=next(iter(P)); print(len(P[f]),len(P[f][0]),len(N[next(iter(N))]))
def find(im):  # first full black row pair
    d=[i for i,q in enumerate(im) if all(sum(c)<60 for c in q[60:300])]
    return d
print([find(x) for x in list(P.values())[:2]],[find(x) for x in list(N.values())[:2]])
def bits(im,y0):  # pixel differs from the most common color of the window
    c=collections.Counter(x for q in im[y0:y0+120] for x in q); b=c.most_common(1)[0][0]
    return [[x!=b for x in q] for q in im[y0:y0+120]]
PB={f:bits(x,find(x)[0]+4) for f,x in P.items() if find(x)}; NB={f:bits(x,find(x)[0]+4) for f,x in N.items() if find(x)}
R=[]
for n,a in NB.items():
    best=min((sum(p!=q for u,v in zip(a,b) for p,q in zip(u,v)),f) for f,b in PB.items()); print(n[-7:-4],best[0],best[1][-7:-4], sum(map(sum,a)),end=" | ")
print()
for n,a in NB.items():
    d,f=min((sum(p!=q for u,v in zip(a,b) for p,q in zip(u,v)),f) for f,b in PB.items())
    if 0<d<400:
        b=PB[f]; L=collections.Counter(); X=collections.Counter()
        for y,(u,v) in enumerate(zip(a,b)):
            for x,(p,q) in enumerate(zip(u,v)):
                if p!=q: L[y]+=1; X[x//32*32]+=1
        print(n[-7:-4],f[-7:-4],d,'rows',sorted(L.items())[:20],'cols',sorted(X.items()))
