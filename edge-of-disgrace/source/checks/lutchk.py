import sys
o=open('p20.org','rb').read(); order=o[0xeed-0xa00:0xefd-0xa00]; tab=o[0xecd-0xa00:0xeed-0xa00]
lut=bytes((tab[order[v&15]+p] | tab[order[v>>4]+p]<<4)&255 for p in range(16) for v in range(256))
for f in sys.argv[1:]:
    b=open(f,'rb').read()
    d=[i for i in range(4096) if b[0x8000+i]!=lut[i]]
    c=[(r,h,x) for r in range(25) for h in(0,1) for x in range(3,37) if b[0x4800+r*40+x+h*0x400]!=lut[0xf00+b[0x5800+r*40+x+h*0x400]]]
    print(f,'lut',len(d),[(hex(0x8000+i),hex(b[0x8000+i]),hex(lut[i])) for i in d[:6]],'screen',len(c),c[:8])
