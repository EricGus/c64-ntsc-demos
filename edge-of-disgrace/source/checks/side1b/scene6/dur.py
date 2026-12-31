# dur.py LOG START END [HIEND] : how long the frame routine takes (raster lines), per state
import sys,re,collections
f,a,b=sys.argv[1:4]; s=None; D=collections.Counter(); first={}; n=0; ev=[]
for l in open(f+'.log'):
    if not l.startswith('.C:'): continue
    pc=l[3:7]; c=int(l.split()[-1])
    if pc in('1e00','1000','1800') and pc not in first: first[pc]=c
    if pc==a:
        if s is not None: ev.append(c)
        s=c; n+=1
    elif pc==b and s is not None: D[(c-s)//1000]+=1; s=None
print(first,'frames',n,'durations in 1000 cycles',sorted(D.items()),'started again before the end',len(ev),ev[:5])
