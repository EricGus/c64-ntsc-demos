# s4chk.sh MODEL DISK : scene 4, all plasma frames: line and cycle of the first line, of every 10th line and of the end must never vary
A=(); for n in {0..15}; do A+=($(printf %04x $((0x1127+350*n)))); done; A+=($(printf %04x $((0x1127+35*144))))
zsh run.sh $1 $2 90200 s4$1 $A
python3 - s4$1 $A <<'P'
import re,sys,collections
C=collections.defaultdict(collections.Counter)
for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*? (\d+)\n',open('q/%s.log'%sys.argv[1],errors='replace').read()):
    if int(m[4])>78.2e6: C[m[1]][int(m[2]),int(m[3])]+=1
tot=sum(C['1127'].values()); bad=sum(sum(c.values())-max(c.values()) for c in C.values())
print(sys.argv[1],'frames',tot,'faults',bad,'places',[(a,c.most_common(2)) for a,c in sorted(C.items())][::8])
P
