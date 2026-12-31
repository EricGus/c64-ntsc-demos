# plchk.sh MODEL DISK : every $D011 write of the plasma's picture (lines 48-218), faults counted
X=$(print -l /Applications/vice*/bin/x64sc | head -1); D=$PWD; w=$(mktemp -d $D/w.XXXX); cp $2 $w/d.d64; cp n.prg $w/b.prg; print "trace store d011 d011" >$w/m
timeout 112 $X -default -model $1 -warp -drive8truedrive -sounddev dummy -autostartprgmode 1 -8 $w/d.d64 -moncommands $w/m -monlog -monlogname $w/log -limitcycles 75400000 -autostart $w/b.prg >/dev/null 2>&1; echo $1 exit $?
python3 - $w/log <<'P'
import re,sys,collections
F=[];cur=None;last=0
for m in re.finditer(r'\(Trace +store d011\) +(\d+)/\$\w+, +(\d+)/\$\w+\n\.C:(\w+) .*? (\d+)\n',open(sys.argv[1],errors='replace').read()):
    l,c,pc,t=int(m[1]),int(m[2]),m[3],int(m[4])
    if t<57.99e6: continue
    if l==249 or cur is None: cur=[]; F.append(cur)
    cur.append((l,c,pc,t))
last=F[-1][-1][3] if F else 0
F=F[2:-2]; bad=0; pat=collections.Counter(); ex=[]
for f in F:
    v=[(l,c) for l,c,_,_ in f if 48<=l<=219]; pat[len(v)]+=1
    d={}
    for l,c in v: d.setdefault(l,[]).append(c)
    e=[l for l in range(50,216) if len(d.get(l,[]))!=1 or not (55<=d[l][0]<=57 or l==216 and d[l][0]==64)]
    if e: bad+=1; ex.append((f[0][3],[(l,d.get(l)) for l in e[:4]]))
print('frames',len(F),'to',last/1e6,'frames with a wrong line',bad,len(ex),[(round(t/1e6,3),e) for t,e in ex[:9]]); print('writes per frame',pat.most_common(5))
cy=collections.Counter(c for f in F for l,c,_,_ in f if 50<=l<=216); print('cycles',sorted(cy.items()))
P
rm -r $w
