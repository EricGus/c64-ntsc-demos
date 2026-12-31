import re,sys
L=open(sys.argv[1],errors='replace').read().split('\n'); lo=float(sys.argv[2])*1e6; skip=sys.argv[3:]; o=[]
for i,l in enumerate(L):
    k=re.search(r'\(Trace\s+exec (\w+)\)',l)
    if k and k[1] not in skip and i+1<len(L) and L[i+1].split() and L[i+1].split()[-1].isdigit():
        t=int(L[i+1].split()[-1])
        if t>lo: o.append(f'{k[1]} {t/1e6:.2f}')
print(sys.argv[1],len(o),'; '.join(o[:60]))
