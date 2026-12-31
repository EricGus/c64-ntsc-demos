import sys,glob
from crop import rd
# which frames have a strip at the left edge, and on which lines
for f in sorted(glob.glob('fr/j96[6-9]*.png')):
    R=rd(f)[0]; ref=tuple(R[100][20])
    L=[y for y in range(len(R)) if tuple(R[y][2])!=tuple(R[y][20])]
    if L: print(f[3:-4],'lines',L[0],'-',L[-1],len(L),'color',tuple(R[L[len(L)//2]][2]),'ref',ref,'width',next(x for x in range(60) if tuple(R[L[len(L)//2]][x])==ref))
