# pos.sh MODEL DISK LIMIT NAME : music position ($ff/$fe) at each step of the main script
A=(); n=1; for a in 04d6 04dc 04e9 04ec 04ef 04f7 04fa 0502 0505 050c 050f 0517 051f 0522 052f 053b 053e 0546 0549 0551 0554 055b 0563 0566 056e 0571 0578 0580 059b 05aa 05ad 05b4 05b7 05c5 05c8 05da 05dd; do A+=("trace exec $a" "command $n \"m 00fe 00ff\""); n=$((n+1)); done
zsh run.sh $1 $2 $3 $4 $A
