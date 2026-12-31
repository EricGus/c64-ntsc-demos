import sys; from ev2 import ev
f,p,t0=sys.argv[1],sys.argv[2],float(sys.argv[3]); hz,fr=1022727,17095
E=[x for x in ev(f+'.log') if x[6]/hz>t0]; M=[x[6] for x in E if x[2]==p]; print(f,'music calls',len(M),'odd gaps',[(round(a/hz,2),round((b-a)/fr,2)) for a,b in zip(M,M[1:]) if abs((b-a)/fr-1)>.3][:12], 'frames',sum(x[2]=='0a2b' for x in E),[round(x[6]/hz,2) for x in E if x[2] in('0900','f200')][-2:], 'late ends',max([x[3] for x in E if x[2]=='09e1' and x[3]<200] or [0]))
