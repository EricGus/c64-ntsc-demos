import sys,re
ev=[];h=None
for l in open(sys.argv[1]):
    if l[0]=='#' and 'Trace' in l: h=re.match(r'#\d+ \((\w+)\s+(\w+) (\w+)\)\s+(\d+)/\S+\s+(\d+)/',l)
    elif l[:2]=='.C' and h: ev.append((int(l.split()[-1]),h[3],int(h[4]),l[3:7]))
S=next(e[0] for e in ev if e[1]=='0caf' and e[0]>250e6); A=sys.argv[2]
ev=[e for e in ev if e[0]>=S]; fr=0; last=None; gaps={}; lines={}; sec=[]
for c,a,ln,pc in ev:
    if a in('0caf','0bd7','0b90'): print(a,'%.3fM line %d'%(c/1e6,ln),'gaps',gaps,'draw ends (lines after 250)',sorted(lines.items())[-4:],'n',sum(lines.values())); gaps={}; lines={}; last=None
    if a=='1300': fr+=1
    if a==A:
        k=(ln-250)%263; lines[k]=lines.get(k,0)+1
        if last: gaps[fr-last]=gaps.get(fr-last,0)+1
        last=fr
