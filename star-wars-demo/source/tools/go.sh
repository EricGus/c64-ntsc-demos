#!/bin/zsh
# go.sh : trace load chain on NTSC for w1, compare with PAL
cd ${WORK:-$PWD}; ./r.sh ${1:-ntsc} ${2:-330000} w/l2.mon w/l3n.log - out/w1.d64
paste <(grep '^.C:02f4' w/l2p.log | awk '{print $NF}') <(grep '^.C:02f4' w/l3n.log | awk '{print $NF}') | awk '{print NR,$0}' | tail -20
