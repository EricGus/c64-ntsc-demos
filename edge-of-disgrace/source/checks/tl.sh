# order of work per frame of the outline
zsh st.sh $1 $2 $3 $4 "trace exec 8204|trace exec 8565|trace exec 85a5|trace exec 8294|trace exec 8429|trace exec 8bfa|trace exec 826a|trace exec 85dd" 99999 | tail -1 | python3 -c "
import re,sys
N={'8204':'\nIRQ','8565':'erase','85a5':'draw','8294':'end','8429':'move','8bfa':'done','826a':'pic-end','85dd':'OUT'}
o='';d=0;n=0
for a,p,A,l,c,t in re.findall(r'(\w{4})@(\w{4}) A(\w\w) (\d+):(\d+) \((\d+)\)',sys.stdin.read()):
    if p=='8565': d=1;n+=1
    if p=='8294': d=0
    if p=='8204' and d: o+=' !!INTERRUPTED'
    o+='%s %s  '%(N[p],l)
print(o); print('steps',n,'interrupted',o.count('!!'))"
