import sys,collections
from ev2 import ev
def tab(f,reg,lo,hi):
    C=collections.Counter()
    for k,a,pc,ln,cy,A,c in ev(f+'.log'):
        if a==reg and lo<=int(pc,16)<=hi: C[(pc,cy)]+=1
    d=collections.defaultdict(list)
    for (pc,cy),n in C.items(): d[pc].append((n,cy))
    return {pc:sorted(v,reverse=True)[:4] for pc,v in d.items()}
if __name__=='__main__':
    f=sys.argv[1]
    for a in sys.argv[2:]:
        r,lo,hi=a.split(':'); t=tab(f,r,int(lo,16),int(hi,16)); print(f,r,{k:t[k] for k in sorted(t)[:8]})
