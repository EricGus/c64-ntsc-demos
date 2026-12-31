( zsh run.sh ntsc $1 56300 x1n 'trace store d021 d021' 'trace store d017 d017' ) & ( zsh run.sh ntsc $1 60000 x2n 'trace store d011 d011' 'trace store d018 d018' ) & ( zsh run.sh ntsc $1 80000 x5n 'trace store d021 d021' 'trace store d017 d017' ) & wait
python3 w.py x1n d021:0b00:0cff d017:0b00:0cff; python3 w.py x5n d021:8100:84ff d017:8100:84ff;  python3 w.py x2n d018:3270:32ff d011:3270:32ff
