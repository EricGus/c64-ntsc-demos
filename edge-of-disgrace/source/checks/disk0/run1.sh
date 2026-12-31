# run1.sh MODEL DISK FILENAME LIMIT_K NAME [monitor lines...]: start one program of a disk by name
X=$(print -l /Applications/vice*/bin/x64sc | head -1); H=$PWD; m=$1 d=$2 f=$3 l=$4 n=$5; shift 5
w=$(mktemp -d $H/w.XXXX); cp $d $w/d.d64; print -l -- "$@" >$w/m
timeout 560 $X -default -model $m -warp -drive8truedrive -sounddev dummy -VICIIborders 1 -moncommands $w/m -monlog -monlogname $w/log -limitcycles ${l}000 -exitscreenshot $H/$n.png -autostart "$w/d.d64:$f" >/dev/null 2>&1
mv $w/log $n.log; rm -r $w
