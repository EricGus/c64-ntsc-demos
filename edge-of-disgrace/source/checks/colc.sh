# colc.sh MODEL DISK FROM_K TO_K : cycle spread of all writes to $D020/$D021, by instruction and value
zsh st.sh $1 $2 $3 $4 "trace store d020 d021" 9999 | tr '|' '\n' | python3 -c "
import sys,re,collections
C=collections.defaultdict(collections.Counter)
for l in sys.stdin:
    m=re.search(r'(d02.)@(\w+) A(..) (\d+):(\d+)',l)
    if m: C[m[2],m[1]][int(m[5])]+=1
print('== $1 $3-$4')
for k in sorted(C): print(' ',*k,sorted(C[k].items()))"
