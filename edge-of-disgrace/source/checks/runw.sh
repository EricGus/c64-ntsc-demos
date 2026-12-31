# runt.sh MODEL DISK LIMIT_K NAME [trace...] : ordinary run, long time limit
X=$(print -l /Applications/vice*/bin/x64sc | head -1); D=${WORK:-$PWD}; cd $D; m=$1 d=$2 l=$3 n=$4; shift 4
w=$(mktemp -d $D/w.XXXX); cp $d $w/d.d64; cp ${BOOT:-n.prg} $w/b.prg; : >$w/m; for a in "$@"; do print "trace $a" >>$w/m; done
timeout 560 $X -default -model $m -warp -drive8truedrive -drive8rpm ${RPM:-30000} -sounddev dummy -VICIIborders 1 -autostartprgmode 1 -8 $w/d.d64 -moncommands $w/m -monlog -monlogname $w/log -limitcycles ${l}000 -exitscreenshot $D/q/$n.png -autostart $w/b.prg >/dev/null 2>&1
mv $w/log q/$n.log 2>/dev/null; rm -r $w
