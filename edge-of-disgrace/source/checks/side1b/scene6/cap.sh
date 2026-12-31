# cap.sh MODEL DISK LIMIT_K PREFIX ADDR FROM TO : every frame as fr/PREFIXnnnn.png
m=$1 d=$2 l=$3 o=$4 a=$5; A=(); n=1
for ((h=$6;h<$7;h++)); do x=$(printf %d $n); A+=("trace exec $a" "ignore $x $(printf %x $h)" "command $x \"screenshot \\\"$PWD/fr/$o$(printf %04d $h).png\\\" 2 ; delete $x\""); n=$((n+1)); done
zsh run.sh $m $d $l fr_$o$6 $A; : > fr_$o$6.log
