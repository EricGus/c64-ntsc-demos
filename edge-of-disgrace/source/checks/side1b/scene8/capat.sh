# capn.sh MODEL DISK LIMIT_K PREFIX FROM TO STEP : picture at music calls FROM..TO (decimal), every STEP
AT=${AT:-9000}; m=$1 d=$2 l=$3 o=$4; A=(); n=1
for ((h=$5;h<$6;h+=$7)); do x=$(printf %d $n); A+=("trace exec $AT" "ignore $x $(printf %x $((h-1)))" "command $x \"screenshot \\\"$PWD/fr/$o$(printf %05d $h).png\\\" 2 ; delete $x\""); n=$((n+1)); done
zsh run.sh $m $d $l cn_$o$5 $A; : > cn_$o$5.log
