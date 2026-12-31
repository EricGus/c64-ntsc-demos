#!/bin/zsh
# smp.sh TAG DISK MODEL LIMIT_K : trace every sample interrupt of disk 1
t=$(mktemp -d); trap 'rm -rf $t' EXIT; cp $2 $t/a.d64
print "trace exec 0080\ntrace exec 02f4" > $t/m; rm -f w/hw/smp_$1.log
timeout 110 /Applications/vice-arm64-gtk3-3.10/bin/x64sc -default -warp -sounddev dummy -autostartprgmode 1 -model $3 -drive8truedrive -limitcycles ${4}000 -moncommands $t/m -monlog -monlogname $PWD/w/hw/smp_$1.log -autostart $t/a.d64 >/dev/null 2>&1; echo $1 $?
