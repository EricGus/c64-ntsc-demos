#!/bin/zsh
# swap.sh MODEL SNAP DISK1 DISK2 LIMIT_K LOG PNG FRAMES : live swap after FRAMES music calls
X=/Applications/vice-arm64-gtk3-3.10/bin/x64sc; t=$(mktemp -d); trap 'rm -rf $t' EXIT
cp $3 $t/a.d64; cp $4 $t/b.d64
cat > $t/m <<M
undump "${2:A}"
trace exec 0c03
ignore 1 $8
command 1 "attach \"$t/b.d64\" 8 ; delete 1"
trace exec 02f4
M
rm -f $6
timeout 100 $X -8 $t/a.d64 -default -model $1 -warp -drive8truedrive -sounddev dummy ${=XO} -limitcycles ${5}000 -moncommands $t/m -monlog -monlogname ${6:A} -exitscreenshot ${7:A} > $t/out 2>&1
grep -iE 'error|attach' $t/out | tail -4
