"""zpa.py : pointers used for writing (or jumping) whose bytes the scene had not set itself. Uses steps.txt and zpw/*.log"""
import re,os
W={}                       # zp byte -> (step index, pc) of last store seen
for k,l in enumerate(open('steps.txt')):
    pc,tgt,cy=l.split(); f='zpw/%s.log'%pc
    if not os.path.exists(f): continue
    L=open(f,errors='replace').read().split('\n'); on=False; rep={}
    if os.path.getsize(f)<5000: print(pc,'EMPTY'); continue
    for a,b in zip(L,L[1:]):
        g=re.match(r'#\d+ \(Trace\s+(\w+)\s+(\w+)\)',a)
        if not g or not b.startswith('.C:'): continue
        if g[1]=='exec': on=True; continue
        if not on: continue
        z=int(g[2],16); op=b[9:11]
        if g[1]=='store': W[z]=(k,b[3:7]); continue
        if op in('91','81','6C') and z==int(b[12:14],16):
            for q in(z,z+1):
                if W.get(q,(-1,''))[0]!=k: rep.setdefault((b[3:7],'%02X'%q),W.get(q))
    if rep: print(pc,'JSR $'+tgt,{'%s ptr %s'%x:(None if v is None else '%s@%s'%(open('steps.txt').read().split('\n')[v[0]][:9],v[1])) for x,v in rep.items()})
