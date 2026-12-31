# st.sh MODEL DISK FROM_K TO_K "monitor traces" N : raw list of traced writes
X=$(print -l /Applications/vice*/bin/x64sc | head -1); D=$PWD; w=$(mktemp -d $D/w.XXXX); cp $2 $w/d.d64; cp n.prg $w/b.prg; print -r -- "$5" | tr '|' '\n' >$w/m
timeout 100 $X -default -model $1 -warp -drive8truedrive -sounddev dummy -autostartprgmode 1 -8 $w/d.d64 -moncommands $w/m -monlog -monlogname $w/log -limitcycles ${4}000 -autostart $w/b.prg >/dev/null 2>&1
python3 - $w/log $3 $6 "${7:-True}" <<'P'
import re,sys
f,a,n=sys.argv[1:4]; a=int(a)*1000; o=[]
for m in re.finditer(r'\(Trace +(\w+) (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n\.C:(\w+) .*?A:(..) X:(..) Y:(..).*? (\d+)\n',open(f,errors='replace').read()):
    if int(m[9])>a and (len(sys.argv)<5 or eval(sys.argv[4],{'l':int(m[3]),'pc':m[5]})): o.append('%s@%s A%s %s:%s (%.0f)'%(m[2],m[5],m[6],m[3],m[4],int(m[9])/1000))
print(len(o)); print(' | '.join(o[:int(n)]))
P
rm -r $w
