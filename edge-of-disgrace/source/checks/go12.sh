cd ${WORK:-$PWD}
rm -f b1.d64; python3 build.py 1a.d64 b1.d64 | tail -1 | tail -c 20; [ -f b1.d64 ] || exit 1
python3 shots.py ntsc b1.d64 355000 0674 b928 mn 40 50 61 62 63 66 80 100 & python3 shots.py ntsc b1.d64 356000 06b9 0efb sr 1 2 3 8 & python3 late.py ntsc b1.d64 356000 0674 a1 "exec b717" "exec b70a" "exec 0ad1" "exec b928" "exec 0efb" & wait
