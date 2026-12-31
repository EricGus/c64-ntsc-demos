# dots.py FILES : anything left or right of the window (x<38 or x>=346) that isn't the row's border color
import sys
from png import load
for f in sys.argv[1:]:
    R=load(f); w=len(R[0]); o=[(y,x,'%02x%02x%02x'%R[y][x]) for y in range(len(R)) for x in list(range(1,38))+list(range(346,w)) if R[y][x]!=R[y][0]]
    print(f[2:],len(o),o[:5])
