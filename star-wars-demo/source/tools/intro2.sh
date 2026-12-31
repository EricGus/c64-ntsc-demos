#!/bin/zsh
# intro2.sh TAG DISK KCYC... : pictures of the intro
X=/Applications/vice-arm64-gtk3-3.10/bin/x64sc; g=$1; d=$2; shift 2
for k in $@; do ( t=$(mktemp -d); cp $d $t/a.d64; rm -f w/hw/$g.$k.log
 timeout 60 $X -default -model ntsc -warp -drive8truedrive -sounddev dummy -autostartprgmode 1 -limitcycles ${k}000 -moncommands w/hw/intro.mon -monlog -monlogname $PWD/w/hw/$g.$k.log -exitscreenshot $PWD/w/hw/$g.$k.png -autostart $t/a.d64 >/dev/null 2>&1; rm -rf "${t:?}" ) & done; wait
