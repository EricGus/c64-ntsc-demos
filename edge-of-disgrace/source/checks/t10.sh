# t10.sh MODEL DISK LIMIT : lead-in cycles of scene 10
cd ${WORK:-$PWD}
S() { grep -E "^\s*$1\b" scene10b.sym | sed -E 's/.*\$([0-9a-f]+).*/\1/'; }
sw=$(S sw); fj=$(S fjmp); G=$(S G)
zsh runs.sh $1 $2 $3 t10$1 "exec $sw" "exec $fj" "exec 0f36" "exec 0fa8" "exec 0f46" "exec 0fc7" "exec 0fd4" "exec $(printf %x $((0x$G+0x94)))" "exec 0a00" "exec 0a03" "exec 0a06" "exec f603" "exec f606" >/dev/null 2>&1
python3 hist.py q/t10$1.log 264.6 400; python3 ev2.py q/t10$1.log 250 $sw $fj 0f36 0fa8 0f46 0fc7 0fd4 $(printf %x $((0x$G+0x94)))
