# zrun.sh DISK NAME [MODEL] [LIMIT]: queue statistics of the zoomer
read W W2 WX <<<$(python3 sy.py b5b.sym work work2 wx)
zsh run.sh ${3:-ntsc} $1 ${4:-189500} $2 "trace exec $W" "trace exec $W2" "trace exec $WX" 'trace store 000e 000e' 'trace exec 0a03' 'trace exec a000' 'trace store 9f3d 9f3d'
python3 zq.py $2.log
