#!/bin/zsh
# rebuild, then fresh numbered disk 2 snapshots in snap/g (from flip)
cd ${WORK:-$PWD}; ./chain.sh || exit 1; export D=out/w2.d64
rm -f snap/g/*.vsf; cp snap/n/flip.vsf snap/g/330000.vsf
mg(){ printf 'trace exec 0c03\ntrace exec 02f4\ncommand 1 "dump \\"%s/snap/g/%s.vsf\\""\ncommand 2 "dump \\"%s/snap/g/%s.vsf\\""\n' $PWD $2 $PWD $2 > w/mkh_$2.mon; ./t.sh $1 $2 w/mkh_$2.mon -; }
for x in "flip 345000" "flip 360000" "flip 375000" "flip 390000" "flip 401000" "flip 415000" "flip 429000" "b9 445000"; do mg ${=x} & done; wait
for x in "b9 460000" "b9 475000" "b9 490000" "b9 505000" "b15 525480" "b15 540000" "b17 565000" "b17 580000"; do mg ${=x} & done; wait
for x in "b17 600000" "b17 615000" "b17 630000" "b17 645000" "b17 660000"; do mg ${=x} & done; wait
