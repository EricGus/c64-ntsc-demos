#!/bin/zsh
cd ${WORK:-$PWD}; unset D
python3 build.py out/w > w/build.txt 2>w/err.txt || { tail -1 w/err.txt; rm -f w/s2.png; exit 1; }
grep -E '1/15 ' w/build.txt
printf 'trace exec 0c03\ncommand 1 "dump \\"%s/snap/n/s14.vsf\\""\n' $PWD > w/mk.mon; ./r.sh ntsc 86000 w/mk.mon - - out/w1.d64
(for c in 93000 97000 102000 107000 112000 118000; do ./t.sh s14 $c w/nil.mon - w/m_$c.png & done; wait); zsh ../ai/sheet.sh w/s2.png 3 w/m_{93000,97000,102000,107000,112000,118000}.png
