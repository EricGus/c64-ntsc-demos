"""var.py NAME FROM_M LIMIT_K ADDR[,ADDR...] var=val[,var=val] ... : build variants of part 20, trace them at the same time,
print the raster line/cycle histogram of each address. ADDR may be a label of scene10b.asm or hex."""
import sys, subprocess, re, collections
from repack import *
name, lo, lim, addrs = sys.argv[1], float(sys.argv[2])*1e6, sys.argv[3], sys.argv[4].split(',')
procs = []
for k, v in enumerate(sys.argv[5:]):
    out = '%s%d' % (name, k)
    d = bytearray(open('v12.d64', 'rb').read()); T = table(d)
    subprocess.run(['acme', '-DVAR=1', *['-D'+a for a in v.split(',')], '-f', 'plain', '-o', out+'.bin', '-l', out+'.sym', 'scene10b.asm'], stderr=subprocess.DEVNULL, check=True)
    S = dict(re.findall(r'^\s*(\w+)\s*=\s*\$(\w+)', open(out+'.sym').read(), re.M))
    o = chain(d, *T[0x20])[1]; la = o[0] | o[1] << 8
    f = pack(0xa00, open(out+'.bin', 'rb').read(), la+len(o)-3); replace(d, 0x20, f, []); open(out+'.d64', 'wb').write(d)
    A = [S.get(a, a) for a in addrs]
    procs.append((v, out, dict(zip(A, addrs)), subprocess.Popen(['zsh', 'runs.sh', 'ntsc', out+'.d64', lim, out, *['exec '+a for a in A]], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)))
for v, out, A, p in procs:
    p.wait(); c = collections.defaultdict(collections.Counter); L = open('q/'+out+'.log', errors='replace').read().split('\n')
    for i, l in enumerate(L):
        k = re.search(r'\(Trace\s+exec (\w+)\)\s+(\d+)/\$\w+,\s+(\d+)/', l)
        if k and i+1 < len(L) and L[i+1].startswith('.C') and int(L[i+1].split()[-1]) > lo: c[k[1]][int(k[2]), int(k[3])] += 1
    print(v, {A.get(a, A.get(a.lstrip('0'), a)): c[a].most_common(4) for a in c})
