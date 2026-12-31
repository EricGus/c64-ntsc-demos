# r7n.sh DISK LIMIT : zoomer timing on NTSC only
N=(); for a in 0cba 0cee 0d10 0a8d 0abe 0aef 0c45 0c65 0a06 0cae; do N+=("trace exec $(python3 -c "import st;print(st.m('b5b.sym')[0x$a])")"); done
zsh run.sh ntsc $1 $2 n7 $N 'trace store dc0e dc0e' 'trace store d011 d011' 'trace store d020 d021'; python3 cutlog.py n7.log 161000000
