# every row must get its upper colors back between two displays: s8c.py LOG
import re,sys
W=[32]*6+[22,24,24,24,16,16]; a=[0x2125]
for w in W:
    for h in 0,1: a.append(a[-1]+4+12*w)
C=[0xf400]
for w in W: C.append(C[-1]+4+6*w)
nxt={a[2*r+1]-1:r for r in range(12)}; cs={C[r]:r for r in range(12)}; cs.update({C[r+1]-1:r for r in range(12)})
ok=[True]*12; row=0; bad=[]; n=0; step=[0]*12; st=False
for p,l,c in re.findall(r'\(Trace +exec (\w+)\) +(\d+)/.*?\n\.C:.*? (\d+)\n',open('q/%s.log'%sys.argv[1],errors='replace').read()):
    p=int(p,16); c=int(c)
    if c<184e6: continue
    if p==0x3fb8: st=True
    if p==0x20b2: st=False
    if p==0x1800: row=0
    elif p==0x1835:
        if row<12:
            if st:
                n+=1
                if not ok[row]: bad.append((c//1000,row))
            ok[row]=False
        row+=1
    elif p in nxt: ok[nxt[p]]=True; step[nxt[p]]+=1
    elif p in cs: ok[cs[p]]=True
print('rows shown',n,'with wrong upper colors',len(bad),bad[:20]); print('steps per row',step)
