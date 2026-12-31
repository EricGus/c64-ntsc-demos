#!/bin/zsh
cd ${WORK:-$PWD}; o=$PWD/snap/pal/$1$(printf %02d $2).vsf
T=($(cat w/T${${1/a/1}/b/2})); t=$T[$2]; u=${T[$2+1]:-$((t+2000000))}; g=$(( (u-t)/2 )); (( g>1000000 )) && g=1000000; L=$(( (t+g)/1000 ))
n=$(printf %x $(($2-1))); c=w/par_$1$2.mon; i1=; [[ $n != 0 ]] && i1="ignore 1 $n\n"
printf 'trace exec 02f4\n'"$i1"'command 1 "dump \\"'$o'\\""\n' > $c
if [[ $1 = a ]]; then ./r.sh c64 $L $c w/par_$1$2.log -; else DISK=zip/starwars_s2.d64 ./s.sh c64 snap/pal/flip2.vsf $L $c w/par_$1$2.log -; fi
echo "$1$2 want $t got $(grep '^.C:02f4' w/par_$1$2.log | awk '{printf $NF" "}')"
python3 -I ram.py $o ${o%.vsf}.bin >/dev/null
