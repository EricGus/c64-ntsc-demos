D=${1:-b1.d64}; T=("exec 0674" "exec 06ee" "exec 06f1" "exec 06fe" "exec 070e" "exec 0711" "exec 071d" "exec 0722" "exec 072a" "exec 0735" "exec 073b" "exec 0741" "exec 0749" "exec 074f" "exec 0752")
zsh runw.sh ntsc $D 640000 wa $T & zsh runw.sh newntsc $D 640000 wb $T & RPM=29700 zsh runw.sh ntsc $D 640000 wc $T & RPM=30300 zsh runw.sh ntsc $D 640000 wd $T & zsh runw.sh c64 1a.d64 640000 we $T & wait
for n in wa wb wc wd we; do echo $n $(grep -a '^.C' q/$n.log | awk '{print substr($1,4)":"int($NF/1e5)/10}'); done
zsh ../tile.sh q/tw.png 5 q/w{a,b,c,d,e}.png
