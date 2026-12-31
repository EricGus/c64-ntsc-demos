# trd.sh LIMIT NAME traces... : same traces on PAL (dP) and NTSC (dN) quick-start disks -> q/NAMEp.log, q/NAMEn.log
l=$1 n=$2; shift 2
python3 late.py c64 dP.d64 $l ${TR:-06ee} ${n}p "$@" & python3 late.py ${NM:-ntsc} ${DN:-dN.d64} $l ${TR:-06ee} ${n}n "$@" & wait
