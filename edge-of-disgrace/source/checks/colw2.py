# colw2.py FILE : counts writes by pc/register: line&7 relation and cycle
import sys,re,collections
C=collections.defaultdict(collections.Counter)
for l in open(sys.argv[1]).read().split('|'):
    m=re.search(r'(d\w+)@(\w+) A(..) (\d+):(\d+)',l)
    if m: C[m[2],m[1]][int(m[5])]+=1
for k in sorted(C): print(' ',*k,sum(C[k].values()),sorted(C[k].items())[:16])
