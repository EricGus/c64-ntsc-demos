# boxchk.py LOG... : every border write (traced at its STX $D016) in every frame; anything not on cycle 52 is a fault
import re,sys,collections
for n in sys.argv[1:]:
    E=[(m[1],int(m[2]),int(m[3]),int(m[4])) for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*? (\d+)\n',open('q/%s.log'%n,errors='replace').read()) if int(m[4])>30.9e6]
    bad=[e for e in E if e[2]!=52]; print(n,'writes',len(E),'not on 52:',len(bad),'columns',sorted(collections.Counter(e[2] for e in E).items())[:20],'by address',dict(collections.Counter(e[0] for e in bad)))
