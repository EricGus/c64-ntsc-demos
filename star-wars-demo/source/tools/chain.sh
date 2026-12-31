#!/bin/zsh
# rebuild + fresh disk 2 snapshots (b9, b15, b17), stops at first failure
cd ${WORK:-$PWD}; export D=out/w2.d64
python3 build.py out/w > w/build.txt || exit 1
printf 'trace exec 0c03\ncommand 1 "dump \\"%s/snap/n/b9.vsf\\""\n' $PWD > w/mk9.mon
./t.sh flip 429000 w/mk9.mon - ; ./t.sh b9 525500 w/mk15.mon - ; ./t.sh b15 551000 w/mk17.mon -
