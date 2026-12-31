from an1 import ev
for f,hz in(('bp',985248),('bn',1022727)):
    E=[(pc,c/hz) for k,a,pc,ln,cy,c in ev(f+'.log')]; dec=[t for p,t in E if p=='4149']; shown=[t for p,t in E if p=='4153']; b=[t for p,t in E if p=='4193']
    print(f,'picture gaps',[round(y-x,2) for x,y in zip(shown,shown[1:])],'waiting for zoom',[round(s-d,2) for d,s in zip(dec,shown)])
    for a,z in list(zip(dec,dec[1:]))[1:9]:
        q=[t for t in b if a<t<z]; print('  ',len(q),'blocks',[round(1000*(y-x)) for x,y in zip([a]+q,q)])
