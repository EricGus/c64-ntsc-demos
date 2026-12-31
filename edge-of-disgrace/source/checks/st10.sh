# st10.sh MODEL DISK LIMIT : state changes of scene 10
cd ${WORK:-$PWD}
zsh runs.sh $1 $2 $3 s10$1 "store 1074" "store 11b6" "exec 0a00" "exec 0a03" "exec 0a06" "exec 0a87" "exec 0b4e" "exec 0aac" "exec f606" "exec f609" "store 9f33" >/dev/null 2>&1
grep -E "^\.C" q/s10$1.log | awk '$NF>264000000 && $NF>l+100000 || $NF<l {print $1,$2,$3,$4,$5,$6,$NF; l=$NF}' | cut -c1-70 | grep -vE ".C:(0b4e|0a84|1239)" | head -${4:-40}
