import re,sys
t=open('q/%s.log'%sys.argv[1],errors='replace').read(); lo=float(sys.argv[2])
for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*? (\d+)\n',t):
    if int(m[4])/1e6>=lo: print('%s@%s:%.2f'%(m[1],m[2],int(m[4])/1e6),end=' ')
print()
