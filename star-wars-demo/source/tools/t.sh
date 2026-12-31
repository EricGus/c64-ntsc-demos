#!/bin/zsh
# t.sh SNAP LIMITK MON LOG : run NTSC from snapshot with patched disk
cd ${WORK:-$PWD}; DISK=${D:-out/w1.d64} ./s.sh ${M:-ntsc} snap/n/$1.vsf $2 $3 $4 ${5:--}
