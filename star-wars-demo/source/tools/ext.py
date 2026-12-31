import sys
SP=[21]*17+[19]*7+[18]*6+[17]*10
off=lambda t,s:(sum(SP[:t-1])+s)*256
d=open(sys.argv[1],'rb').read(); x=d[off(18,1):][2:32]; t,s=x[1],x[2]; o=b''
while t:
    b=d[off(t,s):][:256]; print(t,s,end=' '); t,s=b[0],b[1]
    o+=b[2:] if t else b[2:s+1]
print(len(o),'load %04x'%(o[0]+256*o[1])); open(sys.argv[2],'wb').write(o)
