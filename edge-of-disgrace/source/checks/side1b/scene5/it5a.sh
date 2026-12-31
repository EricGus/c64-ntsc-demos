# it5a.sh NAME : build, run the box on NTSC, compare one frame of each kind with PAL
python3 -B build1b.py 1b.d64 $1.d64 | tail -1 | grep -o 'free.*'
zsh run.sh ntsc $1.d64 159500 $1 'trace store d011 d011' 'trace store d016 d017' 'trace store d020 d021'
python3 cutlog.py $1.log 150100000
python3 cw.py b5p.log $1.log b5a.sym 6229 6200 6b00 > $1.cw & python3 pr.py b5p.log $1.log b5a.sym 6423 100 6483 > $1.p1 & python3 pr.py b5p.log $1.log b5a.sym 664f 100 > $1.p2 & wait
