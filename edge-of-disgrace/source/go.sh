# go.sh OUT : build, stop on error, then profile + pictures of the zoomer
o=$1; python3 -B build1b.py 1b.d64 $o.d64 > go.txt 2>go.err || { acme --maxerrors 6 ${A:-b6b}.asm 2>&1 | grep -v Warn; tail -1 go.err; exit 1; }
tail -1 go.txt | tail -c 30
