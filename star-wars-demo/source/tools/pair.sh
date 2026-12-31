#!/bin/zsh
# pair.sh N : RAM of PAL and NTSC at the N-th vortex frame
cd ${WORK:-$PWD}
a=($(python3 -c "
import pickle;p,n=pickle.load(open('w/frames.pkl','rb'));print(p[$1]//1000+3,n[$1]//1000+3)"))
printf 'trace exec 9fb6\ncommand 1 "dump \\"%s/w/P'$1'.vsf\\""\n' $PWD > w/P$1.m; printf 'trace exec 9fb6\ncommand 1 "dump \\"%s/w/N'$1'.vsf\\""\n' $PWD > w/N$1.m
DISK=zip/starwars_s2.d64 ./s.sh c64 snap/pal/fl15.vsf $a[1] w/P$1.m - - & D=out/w2.d64 ./t.sh b15 $a[2] w/N$1.m - & wait
python3 -I ram.py w/P$1.vsf w/P$1.bin >/dev/null; python3 -I ram.py w/N$1.vsf w/N$1.bin>/dev/null
python3 - $1 <<'P'
import sys
a=open(f'w/P{sys.argv[1]}.bin','rb').read();b=open(f'w/N{sys.argv[1]}.bin','rb').read()
d=[i for i in range(65536) if a[i]!=b[i] and not 0x100<=i<0x200]
import collections; c=collections.Counter(i>>8 for i in d)
print(sys.argv[1],'diffs',len(d),' '.join('%02x:%d'%k for k in sorted(c.items()))[:600]); print('  low',[('%04x'%i,'%02x/%02x'%(a[i],b[i])) for i in d[:24]])
P
