import re,sys,collections
for n in sys.argv[1:]:
    E=[(m[1],int(m[2]),int(m[3]),int(m[4])) for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*? (\d+)\n',open('q/%s.log'%n,errors='replace').read())]
    for a in ('b2a4','a26b','a28d','a347','a432','a3a5','a300'):
        L=[e for e in E if e[0]==a]; 
        if a in('b2a4','a26b'): print(n,a,len(L),'inside the picture:',[(e[1],e[3]) for e in L if 55<e[1]<226][:8],'latest before it',max([e[1] for e in L if e[1]<=55] or [0]))
        else: print(n,a,len(L),collections.Counter((e[1],e[2]) if a in('a28d','a347') else e[1] for e in L).most_common(4))
