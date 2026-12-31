# reg.sh : scenes 1-12 on b1.d64 against test 13b, five pictures per trigger, at the same count of music calls
G=("0a00 9f20 80000 r1 5 100 400 900 1400" "4b03 9f20 200000 r2 5 100 300 600 900" "0800 9f20 262000 r3 20 200 500 900 1300" "0a06 9f20 300000 r4 20 200 500 800 900" "0674 9f20 345000 r5 100 500 1000 1500 2000" "b300 9f20 385000 r6 50 300 600 1000 1500")
for d in b1 o13b; do for g in $G; do a=(${=g}); python3 shotsl.py ntsc $d.d64 $a[3] $a[1] $a[2] $a[4]$d ${a[5,-1]} & done; wait; done
for f in q/r?b1_*.png; do g=${f/b1_/o13b_}; cmp -s $f $g && echo "$f same" || echo "$f DIFFERENT"; done
