# wk.sh DISK NAME MODEL : timing of the zoomer's worker
P=(); for a in 0da9 $(awk '$1~/^(draw|wl|we|flip|irq2|wx)$/{print substr($3,2)}' b6b.sym) 1960 0a00 0a84; do P+=("trace exec $a"); done; zsh run.sh $3 $1 239500 $2 $P; python3 cutlog.py $2.log 193400000
