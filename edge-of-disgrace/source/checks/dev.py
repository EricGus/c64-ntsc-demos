"""dev.py OUT part=name[:grow[:up]] ... : assembles scene files and puts them into the NTSC quick-start disk (parts scenes 1-12 need are given up for room)"""
import sys,subprocess,os
from repack import *
X=os.environ.get('XD','').split()
d=bytearray(open('dN.d64','rb').read()); T=table(d); keep=(0,1,2,3,4,0x30)+tuple(range(0x31,0x3a))
free=[c for n,t in enumerate(T) if 4<n<0x30 and t[0] and t[0]!=18 for c in chain(d,*t)[0]]; k=set(c for n in keep for c in chain(d,*T[n])[0]); free=[c for c in dict.fromkeys(free) if c not in k]
import io,contextlib
for a in sys.argv[2:]:
    p,n=a.split('='); n=int(p,16); nm,*g=a.split('=')[1].split(':'); g=[int(x,16) for x in g]+[0,0]
    o=chain(d,*T[n])[1]; la,dst,u,_=unpack(o)
    if nm.endswith('.bin'): v=open(nm,'rb').read()
    else:
        open('p%02x.org'%n,'wb').write(open('u%02x.bin'%n,'rb').read()); subprocess.run(['acme',*X,'-l',nm+'.sym',nm+'.asm'],check=True,stderr=subprocess.PIPE); v=open('p%02x.bin'%n,'rb').read()
    b=len(open('u%02x.bin'%n,'rb').read()); assert len(v)==b+g[0],(nm,hex(len(v)),hex(b))
    with contextlib.redirect_stdout(io.StringIO()): r=replace(d,n,pack(dst,v,la+len(o)-3+g[1]),free)
    print(a,'sectors',r,end='; ')
open(sys.argv[1],'wb').write(d); print()
