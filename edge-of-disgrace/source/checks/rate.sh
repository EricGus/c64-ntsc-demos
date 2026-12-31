cd ${WORK:-$PWD}
P=$(awk '/^\tpresent/{print $3}' scene1.sym| tr -d '$')
zsh run.sh ntsc $1 28500 $2 a300 a347 b2a4 0200
python3 - $2 <<'P'
import re,sys,collections
E=[(m[1],int(m[2]),int(m[3]),m[4],int(m[5])) for m in re.finditer(r'\(Trace +exec (\w+)\) +(\d+)/\$\w+, +(\d+)/\$\w+\n.*?SP:(\w\w) \S+ +(\d+)',open(f'q/{sys.argv[1]}.log',errors='replace').read())]
s='';n=0
for e in E:
    if e[0]=='b2a4': n+=1
    if e[0]=='a347': s+=str(n); n=0
s=s[3:]; print('new pictures per frame:',s[:200]); m=s[:700]; print('frames',len(m),'pictures',sum(map(int,m)),'= %.1f a second'%(sum(map(int,m))/len(m)*59.826))
print('longest wait',max(len(x) for x in re.findall('0+',m))+1,'frames; latest line at which one was finished',max(e[1] for e in E if e[0]=='b2a4' and e[1]<215),'lowest SP',min(e[3] for e in E if e[0]=='a300'))
P
