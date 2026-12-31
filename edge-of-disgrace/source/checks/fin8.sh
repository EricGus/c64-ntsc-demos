# fin8.sh MODEL DISK FROM_K TO_K FRAME_ENTRY : raster line at which each plasma update is finished
zsh run.sh $1 $2 $4 f$1$3 1800 182f; python3 - q/f$1$3.log $3 <<'P'
import re,sys
from collections import Counter
fr=[]
for p,l,c in re.findall(r'\(Trace +exec (\w+)\) +(\d+)/.*?\n\.C:.*? (\d+)\n',open(sys.argv[1],errors='replace').read()):
    if int(c)<int(sys.argv[2])*1000: continue
    if p=='1800': fr.append(None)
    elif fr: fr[-1]=int(l)
fr=fr[:-1]; n=len(fr)
print('frames',n,'not finished in time',sum(x is None for x in fr)); C=Counter('%d'%(x//10*10) if x is not None else 'none' for x in fr); print(sorted(C.items(),key=lambda t:(len(t[0]),t[0])))
P
