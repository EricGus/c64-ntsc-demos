#!/bin/zsh
# s.sh MODEL SNAP LIMIT_K MONFILE LOG|- PNG|-  : run from a snapshot
X=/Applications/vice-arm64-gtk3-3.10/bin/x64sc; t=$(mktemp -d); trap 'rm -rf $t' EXIT
cp ${DISK:-zip/starwars_s1.d64} $t/a.d64; print "undump \"${2:A}\"" > $t/m; [[ $4 != - ]] && cat $4 >> $t/m
a=(-8 $t/a.d64 -default -model $1 -warp -drive8truedrive -sounddev dummy -limitcycles ${3}000 -moncommands $t/m)
[[ $5 != - ]] && { rm -f $5; a+=(-monlog -monlogname ${5:A}); }
[[ $6 != - ]] && a+=(-exitscreenshot ${6:A})
timeout 110 $X $a >$t/out 2>&1; true; true
