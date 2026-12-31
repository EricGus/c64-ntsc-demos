#!/bin/zsh
# nf.sh MCYC*1000 : trace one trooper frame on NTSC into w/tn.pkl
cd ${WORK:-$PWD}
printf 'trace exec 8000\ncommand 1 "dump \\"%s/w/tr2.vsf\\""\n' $PWD > w/mk8.mon; ./t.sh s14 $1 w/mk8.mon -
DISK=out/w1.d64 ./s.sh ntsc w/tr2.vsf $(($1+45)) w/all.mon w/tn.log -
python3 - <<'P'
import re,pickle
L=[];p=None
for l in open('w/tn.log',errors='replace'):
    m=re.match(r'#\d+ .*?\s(\d+)/\$\w+,\s*(\d+)/',l)
    if m: p=(int(m[1]),int(m[2])); continue
    m=re.match(r'\.C:(\w{4})\s+((?:\w\w ){1,3})\s*(.*?)\s+- .*?(\d+)\s*$',l)
    if m and p: L.append((int(m[4]),p[0],p[1],int(m[1],16),m[2].strip(),m[3]))
i=next(k for k,x in enumerate(L) if x[3]==0x8000); pickle.dump(L[i:],open('w/tn.pkl','wb'))
P
