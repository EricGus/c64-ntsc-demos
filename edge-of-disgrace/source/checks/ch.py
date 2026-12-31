import re,sys
E=[(m[1],int(m[2]),int(m[3]),int(m[4])) for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*? (\d+)\n',open('q/%s.log'%sys.argv[1],errors='replace').read()) if int(m[4])>float(sys.argv[2])*1e6]
print(' '.join('%s@%d:%d'%x[:3] for x in E if x[0]!='81aa')[:int(sys.argv[3])].replace('815e','\n815e'))
