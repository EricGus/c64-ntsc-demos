#!/bin/zsh
# snaps.sh DIR : fresh disk 1 snapshots from boot, every 10M
cd ${WORK:-$PWD}; mkdir -p $1; rm -f $1/*.vsf(N)
n=0; for c in {330..10..10}; do k=${c}000; printf 'trace exec 0c03\ntrace exec 02f4\ncommand 1 "dump \\"%s/%s/%s.vsf\\""\ncommand 2 "dump \\"%s/%s/%s.vsf\\""\n' $PWD $1 $k $PWD $1 $k > w/mkg_$k.mon
./r.sh ntsc $k w/mkg_$k.mon - - out/w1.d64 & n=$((n+1)); (( n%8==0 )) && wait; done; wait; ls $1 | wc -l
