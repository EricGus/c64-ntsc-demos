# ramat.sh MODEL DISK LIMIT_K PREFIX ADDR HIT... : $E000-$FFF0 when ADDR runs for the HITth time
m=$1 d=$2 l=$3 o=$4 a=$5; shift 5; A=(); n=1; mkdir -p ram
for h in "$@"; do x=$(printf %d $n); A+=("trace exec $a" "ignore $x $(printf %x $((h-1)))" "command $x \"bsave \\\"$PWD/ram/$o$(printf %05d $h).bin\\\" 0 e000 fff0 ; delete $x\""); n=$((n+1)); done
zsh run.sh $m $d $l ra_$o $A
