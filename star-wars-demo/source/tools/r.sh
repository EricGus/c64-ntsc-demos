#!/bin/zsh
# r.sh MODEL LIMIT_KCYCLES MONFILE LOG|- PNG|- [disk]  : generic headless run; ends by itself
X=/Applications/vice-arm64-gtk3-3.10/bin/x64sc; t=$(mktemp -d); trap 'rm -rf $t' EXIT
d=${6:-zip/starwars_s1.d64}; cp $d $t/a.d64
a=(-default -model $1 -warp -drive8truedrive -sounddev dummy -autostartprgmode 1 -limitcycles ${2}000 -moncommands ${3/#%-/w/nil.mon})
[[ $4 != - ]] && { rm -f $4; a+=(-monlog -monlogname ${4:A}); }
[[ $5 != - ]] && a+=(-exitscreenshot ${5:A})
timeout 110 $X $a -autostart $t/a.d64 >$t/out 2>&1; tail -3 $t/out | grep -i error; true
