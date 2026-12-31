# win.sh PC CYCLE : zero page accesses in the first 150k cycles after a script step
zsh run0x.sh ntsc n15.d64 $(( $3/1000 + 150 )) zpw/$1 "trace exec $1" 'trace load 0002 00ff' 'trace store 0002 00ff' 'disable 2' 'disable 3' 'command 1 "enable 2 ; enable 3"'
