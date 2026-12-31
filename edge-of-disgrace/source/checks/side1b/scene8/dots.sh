# dots.sh MODEL DISK NAME: pacing of the dot figures
B=$(grep -c . /dev/null); a=$(printf %x $((0x$(awk '/^exit\t/{gsub(/\$/,"",$3);print $3}' b8c.sym)-4)))
zsh run.sh $1 $2 308000 $3 "trace exec 1300" "trace exec $a" "trace exec 0ba0" "trace exec 0caf" "trace exec 1dfa" "trace store 9f3d" "trace exec c003" "trace exec 0bd7" "trace exec 0b90" "trace store d020"
python3 -B dots.py $3.log $a
