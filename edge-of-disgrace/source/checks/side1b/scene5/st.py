import sys,collections
from ev2 import ev
def m(sym):
    import re
    return {int(g[1],16):g[2].zfill(4) for l in open(sym) for g in [re.match(r'\s*L([0-9a-f]{4})\s*=\s*\$([0-9a-f]+)',l)] if g}
if __name__=='__main__':
    f,sym=sys.argv[1:3]; S=m(sym) if sym!='-' else None
    for a in sys.argv[3:]:
        pc=S[int(a,16)] if S else a
        v=[x for x in ev(f) if x[2]==pc]; print(a,'=',pc,len(v),collections.Counter(x[4] for x in v).most_common(12))
