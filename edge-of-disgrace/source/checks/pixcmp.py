"""pixcmp.py PAL.png NTSC.png DY : match the colors by majority, count pixels that differ inside the picture"""
import sys,collections
from px import img
a=img(sys.argv[1]);b=img(sys.argv[2])
def box(I):
    w,h,p=I; bg=p[2][2]; ys=[y for y in range(h) if sum(c!=bg for c in p[y])>100]; xs=[x for x in range(w) if p[ys[len(ys)//2]][x]!=bg]; return ys[0],ys[-1],xs[0],xs[-1]
A,B=box(a),box(b); print('box',A,B)
m=collections.defaultdict(collections.Counter); n=min(A[1]-A[0],B[1]-B[0])+1; w=min(A[3]-A[2],B[3]-B[2])+1
for y in range(n):
    for x in range(w): m[a[2][A[0]+y][A[2]+x]][b[2][B[0]+y][B[2]+x]]+=1
M={k:v.most_common(1)[0][0] for k,v in m.items()}
bad=[(y,x) for y in range(n) for x in range(w) if M[a[2][A[0]+y][A[2]+x]]!=b[2][B[0]+y][B[2]+x]]
print('compared',n*w,'colors',len(M),len(set(M.values())),'different',len(bad),bad[:12])
