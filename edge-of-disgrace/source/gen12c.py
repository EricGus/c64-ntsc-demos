"""p2f.tab: edges of the closing band. Starts at the edges of the NTSC scroller (19 lines further in than on PAL) and joins PAL's path
within 32 steps; the lower edge stops at line 259"""
import math
o=open('p2f.org','rb').read(); a=[];b=[]
for i in range(96):
    g=19*(1+math.cos(math.pi*min(i,32)/32))/2
    t=o[i]; u=o[0x60+i]; u+=256 if u<0x80 else 0
    a.append(round(t+g)); b.append(min(259,round(u-g))&255)
open('p2f.tab','wb').write(bytes(a+b))
