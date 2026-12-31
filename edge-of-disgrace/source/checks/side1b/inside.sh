# inside.sh MODEL DISK LIMIT_K OUTNAME ADDR HIT... : pictures taken by the monitor when ADDR runs for the HITth time (exact, no exit effects)
m=$1 d=$2 l=$3 o=$4 a=$5; shift 5; A=(); n=1; mkdir -p in1
for h in "$@"; do x=$(printf %x $n); A+=("trace exec $a" "ignore $x $(printf %x $h)" "command $x \"screenshot \\\"$PWD/in1/$o$(printf %02d $n).png\\\" 2 ; delete $x\""); n=$((n+1)); done
zsh run.sh $m $d $l in_$o $A
