# fr.sh MODEL DISK START STEP N OUT : pictures one frame apart, full border
cd ${WORK:-$PWD}; l=()
for ((i=0;i<$5;i++)); do k=$(($3+i*$4)); n=$6_$k; l+=(q/$n.png); VB="-VICIIborders 1" zsh runb.sh $1 $2 $k $n & (( i%8==7 )) && wait; done; wait
zsh ../tile.sh q/$6.png 4 $l
