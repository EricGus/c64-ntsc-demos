import re,sys
for f in sys.argv[2:]:
    per=int(sys.argv[1]); m=[];L=[]
    for l in open(f,errors='replace'):
        q=re.match(r'\.C:(\w{4}).*?(\d+)\s*$',l)
        if q and int(q[2])>1000: (m if q[1]=='0c03' else L).append(int(q[2]))
    g=[(m[i]//1000,round((m[i+1]-m[i])/per,2)) for i in range(len(m)-1) if m[i+1]-m[i]>1.5*per]
    d=[(m[i]//1000,round((m[i+1]-m[i])/per,2)) for i in range(len(m)-1) if m[i+1]-m[i]<0.5*per]
    print(f,'music calls',len(m),'loads',len(L),'last',L[-1]//1000,'end',m[-1]//1000,'gaps',len(g),g[:25],'double',len(d),d[:6])
