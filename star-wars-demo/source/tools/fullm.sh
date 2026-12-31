#!/bin/zsh
# full.sh TAG DISK1 DISK2 LIMIT_K HEXCALLS options... : cold start, eject, insert disk 2 ~4 s later
X=/Applications/vice-arm64-gtk3-3.10/bin/x64sc; t=$(mktemp -d); trap 'rm -rf $t' EXIT; g=$1
cp $2 $t/a.d64; cp $3 $t/b.d64
print "trace exec 0c03\nignore 1 $5\ncommand 1 \"detach 8 ; delete 1\"\ntrace exec 02f4\ntrace exec 0c03\nignore 3 $(printf %x $((0x$5+240)))\ncommand 3 \"attach \\\\\"$t/b.d64\\\\\" 8 ; delete 3\"\n$(cat $EX)" > $t/m
rm -f w/hw/fu_$g.log; l=$4; shift 5
timeout 400 $X -default -warp -sounddev dummy -autostartprgmode 1 "$@" -limitcycles ${l}000 -moncommands $t/m -monlog -monlogname $PWD/w/hw/fu_$g.log -exitscreenshot $PWD/w/hw/fu_$g.png -autostart $t/a.d64 >/dev/null 2>&1; echo "$g exit $?"
