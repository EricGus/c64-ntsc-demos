# corner.py NAMES : is the frame's black line complete? prints rows of the frame lines that aren't fully black, x = 38..346
import sys
from png import load
for f in sys.argv[1:]:
    R=load('q/%s.png'%f); w=len(R[0]); K=(0,0,0)
    rows=[y for y in range(len(R)) if sum(p==K for p in R[y])>w*.6]
    if not rows: print(f,'no frame'); continue
    y0,y1=rows[0],rows[-1]; bad=[(y,x) for y in rows for x in range(38,346) if R[y][x]!=K]+[(y,x) for y in range(y0,y1+1) for x in (38,39,344,345) if R[y][x]!=K]
    out=[(y,x) for y in range(len(R)) for x in list(range(0,38))+list(range(346,w)) if R[y][x]!=R[y][0]]
    print(f,'frame lines',rows,'holes',len(bad),bad[:4],'dots outside',len(out),out[:4])
