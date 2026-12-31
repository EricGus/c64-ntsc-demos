#!/bin/zsh
# build.sh ORIGINAL.d64 OUT.d64 : globe, sphere -> patch table -> demo files -> boot file -> disk
#   needs acme and python3. maps/ holds the PAL VICE memory maps per loader call and the music
#   player map that gen_table.py uses to place the table; it is unpacked from maps.tar.gz.
#   patches_base.json: all patches ([load, w(rite)/c(heck), address, bytes]); "resident" loads keep
#   their entries inside one of the demo's own files. wsync.asm is the source of the $2020/$2064
#   entries of load 61 (assemble it and paste the bytes if you change it).
set -e
IN=${1:A}; OUT=${2:A}; cd "${0:A:h}"
[[ -d maps ]] || tar xzf maps.tar.gz
python3 -I mkglobe.py patches_base.json patches.json globe.json 0x159 0x2d
python3 -I mksphere.py patches.json sphere.json
python3 -I gen_table.py patches.json table0.bin segments.json
python3 -I music.py "$IN" music.json
python3 -I opening.py "$IN" opening.json
python3 -I static.py "$IN" static0.d64 static.json music.json opening.json globe.json sphere.json segments.json
python3 -I logo.py "$IN" static0.d64 static.d64
acme -l ntscfix.lbl ntscfix.asm 2>&1 | grep -v 'reaches $1FBA' || true
[[ ntscfix.prg -nt table0.bin ]] || { echo "boot file older than table"; exit 1; }
rm -f "$OUT"; python3 -I mkdisk.py static.d64 ntscfix.prg "$OUT"
