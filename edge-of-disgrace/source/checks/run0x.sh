# run0.sh MODEL DISK LIMIT_K NAME [monitor lines...]: from a normal start (LOAD"*",8,1), picture at the end
X=$(print -l /Applications/vice*/bin/x64sc | head -1); H=$PWD; m=$1 d=$2 l=$3 n=$4; shift 4
w=$(mktemp -d $H/w.XXXX); cp $d $w/d.d64; cp 1a.d64 $w/1a.d64; : >$w/m; for a in "$@"; do print -r -- "${a//@W/$w}" >>$w/m; done
timeout 300 $X -default ${=XO} -model $m -warp -drive8truedrive -sounddev dummy -VICIIborders 1 -moncommands $w/m -monlog -monlogname $w/log -limitcycles ${l}000 -exitscreenshot $H/$n.png -autostart $w/d.d64 >/dev/null 2>&1
mv $w/log $n.log 2>/dev/null; rm -r $w
