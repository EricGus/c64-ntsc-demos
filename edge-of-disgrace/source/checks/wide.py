# wide.py LOG : box, wide phase: per frame the cycles of the check's end, b1-b7 and the number of stretch lines off cycle
import re,sys,collections
S={l.split()[0]:l.split()[2][1:].zfill(4) for l in open(sys.argv[2]) if l.strip()}
F=[];C=collections.Counter()
for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*? (\d+)\n',open('q/%s.log'%sys.argv[1],errors='replace').read()):
    if int(m[4])<76.5e6: continue
    if m[1]==S['bc']: F.append(collections.defaultdict(list))
    if F: F[-1][m[1]].append(int(m[3]))
for f in F: C[(f[S['bc']][0],)+tuple(tuple(sorted(set(f[S['b%d'%i]]))) if len(set(f[S['b%d'%i]]))<3 else 'BAD' for i in range(1,8))]+=1
print(sys.argv[1]); [print('  ',v,*k) for k,v in C.items()]
