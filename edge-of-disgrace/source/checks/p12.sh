# p12.sh MODEL DISK OUT k... : full-border pictures at the given times
cd ${WORK:-$PWD}; m=$1 d=$2 o=$3; shift 3; l=(); i=0
for k in $@; do VB="-VICIIborders 1" zsh runb.sh $m $d $k $o$k & l+=(q/$o$k.png); (( ++i%7==0 )) && wait; done; wait; zsh ../tile.sh q/$o.png 4 $l
