# s9chk.sh DISK : scene 9, every $D011/$D020 write (line, cycle) and the outline's frames, both NTSC models
cd ${WORK:-$PWD}
for m in ntsc newntsc; do zsh runs.sh $m $1 259000 st$m "exec 3562" "exec 3571" "exec 4169" "exec 4178" "exec 0e3d" "exec 1268" "exec aeac" "exec aed3" "exec aef9" "exec 41f1" "exec 35ea" "exec 3616" "exec 421d" "exec 127a" "exec b800" >/dev/null 2>&1 & done; wait
python3 s9chk.py
