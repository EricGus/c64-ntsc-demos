# static.py in.d64 out.d64 blocks.json... : patch the demo's packed files on the disk
import sys,json,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from bflib import *
D=open(sys.argv[1],'rb').read(); P=[e for f in sys.argv[3:] for e in json.load(open(f))]; st=stream(D); F=files(D); by={}
for e in P: 
    f,a,h=e[:3]; by.setdefault(f,[]).append((int(a,16),bytes.fromhex(h.replace(' ',''))))
done={}; SEG={(e[0],int(e[1],16)) for f in sys.argv[3:] if 'segments' in f for e in json.load(open(f))}
for f,ps in sorted(by.items()):
    la,ln,pos=F[f]; d,o=unpack_file(st[pos:pos+ln],la)[:2]
    for a,b in ps:      # the patch table's segments must sit in empty bytes, not in the demo's code
        if (f,a) in SEG:
            old=o[a-d:a-d+len(b)]; assert len(set(old))==1 and len(old)==len(b), f'segment at ${a:04x} in file {f} overwrites something'
            for a2,b2 in ps: assert (a2,b2)==(a,b) or a2>=a+len(b) or a2+len(b2)<=a, f'segment at ${a:04x} overlaps the patch at ${a2:04x}'
    done[f]=patch_file(st[pos:pos+ln],la,ps); print(f'file {f}: {ln} -> {len(done[f][0])} bytes, loads at ${done[f][1]:04x} (was ${la:04x})')
R,n,o,w=rebuild(D,done); open(sys.argv[2],'wb').write(R); print(f'stream: {o} -> {w} sectors')
