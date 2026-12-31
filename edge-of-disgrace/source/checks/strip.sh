# strip.sh MODEL DISK START_CYCLES STEP N NAME COLS
X=$(print -l /Applications/vice*/bin/x64sc | head -1); D=$PWD; l=(); i=0
while ((i<$5)); do for j in {1..7}; do ((i<$5)) || break; c=$(( $3 + i*$4 )); f=$D/q/st$6$(printf %03d $i).png
 (w=$(mktemp -d $D/w.XXXX); cp $2 $w/d.d64; cp n.prg $w/b.prg; timeout 100 $X -default -model $1 -warp -drive8truedrive -sounddev dummy -autostartprgmode 1 -8 $w/d.d64 -limitcycles $c -exitscreenshot $f -autostart $w/b.prg >/dev/null 2>&1; rm -r $w)& l+=($f); ((i++)); done; wait; done
zsh ../tile.sh q/ST$6.png $7 $l
