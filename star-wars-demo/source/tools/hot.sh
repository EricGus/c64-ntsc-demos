#!/bin/zsh
# hot.sh SNAP K : hottest PCs just before K, with IRQ activity
cd ${WORK:-$PWD}
printf 'trace exec 0c03\ntrace store d012\ntrace store fffe\n' > w/ho.mon; ./t.sh $1 $2 w/ho.mon w/ho.log; grep '^.C' w/ho.log | tail -6 | cut -c1-90
printf 'trace store %s\ncommand 1 "dump \\"%s/w/ho.vsf\\""\n' ${3:-d012} $PWD > w/ho.mon; ./t.sh $1 $2 w/ho.mon -
DISK=$D ./s.sh ntsc w/ho.vsf $2 w/all.mon w/ho.t -; python3 -I ram.py w/ho.vsf w/ho.bin; grep '^.C' w/ho.t | tail -20000 | awk '{print substr($1,4)}' | sort | uniq -c | sort -rn | head -16 | awk '{printf "%s x%s  ",$2,$1}'; echo
