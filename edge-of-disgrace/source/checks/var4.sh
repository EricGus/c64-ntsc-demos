# var4.sh "parts" SYM LIMIT TRIGGER "values" traces... : one disk and trace per value of SYM
rm -f d_[0-9]*.d64; p=$1 s=$2 l=$3 t=$4 v=(${=5}); shift 5
for c in $v; do XD="-D$s=$c" python3 dev.py d_$c.d64 ${=p} >/dev/null || exit 1; done
for c in $v; do python3 late.py ${NM:-ntsc} d_$c.d64 $l $t v_$c "$@" & done; wait
