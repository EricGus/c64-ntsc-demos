#!/bin/zsh
# at.sh MODEL MCYC DISK OUT : state near MCYC (last music call): OUT.vsf/OUT.bin, and hot PCs over the next 60k cycles
cd ${WORK:-$PWD}; o=w/$4; rm -f $o.vsf
printf 'trace exec 0c03\ncommand 1 "dump \\"%s/%s.vsf\\""\n' $PWD $o > w/at_$4.mon
[[ $3 = *2.d64 ]] && { DISK=$3 ./s.sh $1 ${SNAP:-snap/pal/flip2.vsf} ${2}000 w/at_$4.mon $o.l -; } || ./r.sh $1 ${2}000 w/at_$4.mon $o.l - $3
c=$(grep '^.C:0c03' $o.l | tail -1 | awk '{print $NF}'); python3 -I ram.py $o.vsf $o.bin; echo "at $c"
printf 'trace exec 0000 ffff\n' > w/at2_$4.mon; DISK=$3 ./s.sh $1 $o.vsf $((c/1000+${N:-60})) w/at2_$4.mon $o.t -
grep '^\.C' $o.t | awk '{print substr($1,4)}' | sort | uniq -c | sort -rn | head -${H:-14} | awk '{printf "%s x%s  ",$2,$1}'; echo
