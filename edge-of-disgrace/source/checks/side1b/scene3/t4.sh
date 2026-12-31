T=('trace exec 0a42' 'trace exec 0a8b' 'trace store d011 d011' 'trace exec 09db' 'trace exec 09de' 'trace exec 09e1' 'trace exec 09e4' 'trace exec 0900' 'trace exec 0a2b' 'trace exec 0bbe' 'trace exec 0bc6' 'trace exec f200')
( zsh run.sh ${2:-ntsc} $1 113000 r1 $T ) & for k in 87000 89000 93000 98000 103000; do zsh run.sh ${2:-ntsc} $1 $k k$k & done; wait; zsh ../tile.sh y.png 3 k87000.png k89000.png k93000.png k98000.png k103000.png r1.png
python3 s3.py r1 1022727 80 | cut -c1-700
