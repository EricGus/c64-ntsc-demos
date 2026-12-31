# late.sh MODEL DISK NAME : does the plasma's calculation end before the next picture?
S=$(awk '$1=="start"{print substr($3,2)}' scene3b.sym); zsh run.sh $1 $2 ${4:-75000} $3 $S 27e5 1e11 28a6
python3 - $3 $S <<'P'
import re,sys,collections
E=[(m[1],int(m[2]),int(m[5])) for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*?SP:(\w\w) \S+ +(\d+)',open('q/%s.log'%sys.argv[1],errors='replace').read()) if int(m[5])>57.8e6]
late=0;n=0;c=collections.Counter();run=False;L=[]
for a,l,t in E:
    if a=='1e11': run=True; n+=1; t0=t
    if a=='27e5' and run: run=False; c[l]+=1; L.append(t-t0)
    if a==sys.argv[2] and run: late+=1
print(sys.argv[1],'calculations',n,'still running when the picture starts',late,'end lines',sorted(c.items()))
P
