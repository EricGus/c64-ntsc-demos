# box6.py FILES : window of part 06: are the two bottom and two top lines complete, and nothing outside?
import sys
from png import load
K=(0,0,0)
for f in sys.argv[1:]:
    R=load('q/%s.png'%f); w=len(R[0]); rows=[y for y in range(len(R)) if sum(p==K for p in R[y])>200]
    holes=[(y,x) for y in rows for x in range(38,346) if R[y][x]!=K]
    out=[(y,x) for y in rows for x in list(range(38))+list(range(346,w)) if R[y][x]!=R[y][0] or R[y][x]==K]
    print(f,'lines',rows,'holes',len(holes),holes[:2],'outside',len(out),out[:2])
