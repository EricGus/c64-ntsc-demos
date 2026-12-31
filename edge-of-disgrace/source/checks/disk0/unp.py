from eod import *
for n,l,t in ((5,14371,'note'),(7,27308,'soundtrack')):
    o=open('z%d.prg'%n,'rb').read(); f=open('new_%s.prg'%t,'rb').read(); L=0x10000-(f[0x20]|f[0x21]<<8); tail=len(o)-0x11c-l
    la,dst,u,k=unpack(b'\0\0'+f[len(f)-tail-L:len(f)-tail]); m=open('new_%s.mem'%t,'rb').read(); print(t,'same length',len(o)==len(f),'unpacks right',bytes(u)==m[dst:dst+len(u)],k-2==L)
a=open('n0.d64','rb').read(); b=open('n02.d64','rb').read(); print('sectors changed against test 1:',sum(a[i:i+256]!=b[i:i+256] for i in range(0,len(a),256)),len(a)==len(b))
