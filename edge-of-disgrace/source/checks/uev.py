import re,sys
t=open('q/%s.log'%sys.argv[1],errors='replace').read(); lo=float(sys.argv[2]); last={}
for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*? (\d+)\n',t):
    c=int(m[4]); 
    if c/1e6>=lo and c-last.get(m[1],0)>200000: print('%s:%.2f'%(m[1],c/1e6),end=' ')
    last[m[1]]=c
print()
