# late4.sh MODEL DISK LIMIT NAME : plasma of scene 4: start and end of the calculation, late ones, jitter of the picture start
g(){ awk -v n=$1 '$1==n{print substr($3,2)}' ${SY:-scene4b.sym}; }
F=$(g frame); K=$(g skip); T=$(g still)
zsh run.sh $1 $2 $3 $4 $F $(g calc) 3b0b $K $T 1127 2bd0
python3 - $4 $F $K $T $(g calc) <<'P'
import re,sys,collections
n,F,K,T,CA=sys.argv[1:]; run=False; late=0; C=collections.Counter; st=C();en=C();j=C();N=C();dur=[]
for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*? (\d+)\n',open('q/%s.log'%n,errors='replace').read()):
    a,l,c,t=m[1],int(m[2]),int(m[3]),int(m[4])
    if t<77.9e6: continue
    N[a]+=1
    if a=='1127': j[(l,c)]+=1
    if a==CA: run=True; st[l]+=1; t0=t
    if a=='3b0b' and run: run=False; en[l]+=1; dur.append(t-t0)
    if a==F and run: late+=1; run=False
print(n,'frames',N['1127'],'calculations',N[CA],'still',N[T],'skipped',N[K],'running into the picture',late,'length',min(dur),max(dur)); print(' start',sorted(st.items())); print(' end',sorted(en.items())); print(' first line',dict(j))
P
