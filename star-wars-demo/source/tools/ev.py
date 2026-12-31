# ev.py LOG FIRSTADDR BEFORE AFTER : print events around the first hit of an address
import re,sys
ev=[];h=None
for l in open(sys.argv[1],errors='replace'):
    m=re.match(r'#\d+ \(Trace\s+(\w+) (\w+)\)\s+(\d+)/',l)
    if m: h=(m[3]);continue
    m=re.match(r'\.C:(\w+)  (.{8})  (.{12}).*?A:(\w\w) X:(\w\w) Y:(\w\w) SP:(\w\w).*?(\d+)\s*$',l)
    if m and h: ev.append((m[1],m[3].strip(),'A'+m[4],'SP'+m[7],h,int(m[8])));h=None
j=[i for i,e in enumerate(ev) if e[0]==sys.argv[2]]
if not j: print('never; last:',*ev[-12:],sep='\n')
else:
    for e in ev[max(0,j[0]-int(sys.argv[3])):j[0]+int(sys.argv[4])]: print(*e)
