import sys
from crop import rd
N={(0,0,0):'blk',(98,145,251):'ltblue'}
for f in sys.argv[1:]:
    R=rd('fr/%s.png'%f)[0]; r=[tuple(p) for p in R[125]]; s=[];a=0
    for x in range(1,len(r)+1):
        if x==len(r) or r[x]!=r[a]: s.append('%d-%d:%s'%(a,x-1,'black' if r[a]==(0,0,0) else '%02x%02x%02x'%r[a])); a=x
    print(f,' '.join(s))
