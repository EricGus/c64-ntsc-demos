# rdump.sh MODEL DISK KCYC ADDR OUT : 64K RAM at the last hit of ADDR before KCYC, same boot as run.sh
X=$(print -l /Applications/vice*/bin/x64sc | head -1); D=${WORK:-$PWD}; cd $D
w=$(mktemp -d $D/w.XXXX); cp $2 $w/d.d64; cp n.prg $w/b.prg
printf 'bank ram\ntrace exec %s\ncommand 1 "bsave \\"%s\\" 0 0000 ffff"\n' $4 $w/o.bin >$w/m
timeout 100 $X -default -model $1 -warp -drive8truedrive -sounddev dummy -autostartprgmode 1 -8 $w/d.d64 -moncommands $w/m -monlog -monlogname $w/log -limitcycles ${3}000 -autostart $w/b.prg >/dev/null 2>&1
mv $w/o.bin $5; rm -r $w; ls -l $5 | awk '{print $5}'
