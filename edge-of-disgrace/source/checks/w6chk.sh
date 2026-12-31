# w6chk.sh MODEL DISK : part 06, line cycles of the $D021 writes, all frames
zsh run.sh $1 $2 58100 w6$1 a1c5 a1dd a12d a591 a231 >/dev/null; python3 - w6$1 <<'P'
import re,sys,collections
C=collections.defaultdict(collections.Counter); T=[]
for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*? (\d+)\n',open('q/%s.log'%sys.argv[1],errors='replace').read()):
    if int(m[4])>52.75e6 and int(m[4])<57.9e6:
        C[m[1]][int(m[3])]+=1
        if m[1]=='a12d': T.append(int(m[4]))
print(sys.argv[1],{a:dict(c.most_common(5)) for a,c in C.items() if a!='a12d'},'frames',len(T),'gaps',collections.Counter(round((y-x)/17095,1) for x,y in zip(T,T[1:])))
P
