from sim import *
c,m=boot('p05.bin'); print('init',call(c,0x1500))
P=open('pxpy.bin','rb').read(); print('PX',bytes(m[0xa900:0xa900+408])==P[:408],'PY',bytes(m[0xaf00:0xaf00+376])==P[408:408+376])
print('cols',m[0x3400:0x3426].hex(),'chars',m[0x3700:0x3712].hex(),'end',m[0x3856-9:0x3860].hex())
n,o=boot('/dev/null') if 0 else (None,None)
b=open('u05.bin','rb').read(); open('o05.bin','wb').write(b[2:]); C,M=boot('o05.bin'); call(C,0x1500)
bad=0
for f in range(700):
    r=call(c,0x331f); call(C,0x3248); d=M[0x10]|M[0x11]<<8
    if not isinstance(r,int): print(f,r); break
    bad+=bytes(m[d:d+40])!=bytes(M[d:d+40])
print('frames',f+1,'different rows',bad)
