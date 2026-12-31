import glob,subprocess,os,re
K=os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts/scan_pal.py')
fs=sorted(glob.glob('snap/pal/a??.bin'))+sorted(glob.glob('snap/pal/b??.bin'))
M=[open(f,'rb').read() for f in fs]; prev=None; seen=set()
logs={}
for n in('l2p','d2'):
    pass
for f,m in zip(fs,M):
    ch=[p for p in range(256) if prev and m[p*256:p*256+256]!=prev[p*256:p*256+256]]
    r=[];
    for p in ch:
        if r and r[-1][1]==p-1: r[-1][1]=p
        else: r.append([p,p])
    out=subprocess.run(['python3','-I',K,f,'0400','ffff'],capture_output=True,text=True).stdout
    hits=[l for l in out.splitlines() if '!!' in l]
    new=[h for h in hits if (h[:5],h[9:45]) not in seen]; seen|={(h[:5],h[9:45]) for h in hits}
    print(os.path.basename(f)[:3],'irq=%02x%02x'%(m[0xffff],m[0xfffe]),'d changed:',' '.join('%02x-%02x'%tuple(x) for x in r))
    for h in new[:14]: print('     ',h[:62])
    if len(new)>14: print('      ...',len(new)-14,'more')
    prev=m
free=[a for a in range(0x100,0x10000) if all(m[a]==M[0][a] for m in M)]
run=[]
for a in free:
    if run and run[-1][1]==a-1: run[-1][1]=a
    else: run.append([a,a])
print('constant >=24:',[('%04x'%a,b-a+1,'%02x'%M[0][a]) for a,b in run if b-a>=23])
