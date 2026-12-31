# zoom.sh OUT FACTOR file:x:y:w:h ... : enlarged cut-outs side by side
o=$1 f=$2; shift 2; i=0; a=(); g=""; for s in "$@"; do p=(${(s/:/)s}); a+=(-i $p[1]); g+="[$i]crop=${p[4]}:${p[5]}:${p[2]}:${p[3]},scale=iw*${f}:ih*${f}:flags=neighbor[v$i];"; i=$((i+1)); done
j=""; for k in {0..$((i-1))}; do j+="[v$k]"; done; ffmpeg -y -loglevel error $a -filter_complex "$g${j}hstack=$i" $o
