#!/bin/zsh
# d2.sh TAG MODEL DISK LIMIT_M : start disk 2 by itself
X=/Applications/vice-arm64-gtk3-3.10/bin/x64sc; t=$(mktemp -d); trap 'rm -rf $t' EXIT; cp $3 $t/a.d64; rm -f w/hw/d2_$1.log
timeout 110 $X -default -model $2 -warp -drive8truedrive -sounddev dummy -autostartprgmode 1 -limitcycles ${4}000000 -moncommands w/hw/ld.mon -monlog -monlogname $PWD/w/hw/d2_$1.log -exitscreenshot $PWD/w/hw/d2_$1.png -autostart $t/a.d64 >/dev/null 2>&1
echo "$1 exit $? loads: $(grep -a '^.C:02f4' w/hw/d2_$1.log | awk '{printf "%.1f ",$NF/1e6}')"
