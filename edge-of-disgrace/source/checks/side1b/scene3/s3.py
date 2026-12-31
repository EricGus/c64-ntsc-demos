import sys,collections; from ev2 import ev
f,hz,t0=sys.argv[1],float(sys.argv[2]),float(sys.argv[3]); E=[x for x in ev(f+'.log') if x[6]/hz>t0]
for p in('0a42','0a8b'): print(p,sorted(collections.Counter((x[5],x[3],x[4]) for x in E if x[2]==p).items())[:12])
for p in('0a76','0a9f','0922','095e'): print(p,collections.Counter((x[3] if p!='0922' else 0,x[4]) for x in E if x[2]==p).most_common(6))
for p in('09db','09e1','09e4'): print(p,'lines',sorted(collections.Counter(x[3] for x in E if x[2]==p).items()))
for p in('0900','0bbe','0bc6','f200'): print(p,[(x[3],round(x[6]/hz,2)) for x in E if x[2]==p][:3],end=' ')
B=[x for x in E if x[2]=='0a2b']; g=[b[6]-a[6] for a,b in zip(B,B[1:])]; print('\nframes',len(B),'gaps',min(g or [0]),max(g or [0]))
