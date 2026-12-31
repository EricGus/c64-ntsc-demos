"""Start files: correct the drive code after it is unpacked. The loader marked the directory sector as wanted BEFORE two
warm-up reads of any passing sector. If one of them was that sector, the mark was lost and the drive waited forever.
An Ultimate 64 stops its disk with the motor, so it hit this every time at "flip disk". Now: warm-up first, then the mark."""
OLD=bytes.fromhex('f623a912855ba90420810420 0801'.replace(' ','')); NEW=bytes.fromhex('a912855ba904208104e63520 0801'.replace(' ',''))
SP=[21]*17+[19]*7+[18]*6+[17]*10
off=lambda t,s:(sum(SP[:t-1])+s)*256
ADR={1:0x16b9+4,2:0x16b9+4}    # where the routine lies in the unpacked start program
STUB=0x0334                  # tape buffer: free until the program runs
def patch(img,n):
    t,s=18,2; ch=[]; f=b''
    while t: ch.append((t,s)); o=off(t,s); nt,ns=img[o],img[o+1]; f+=bytes(img[o+2:o+256] if nt else img[o+2:o+ns+1]); t,s=nt,ns
    f=bytearray(f); assert f[7:11]==b'2078'; end=0x801+len(f)-2
    j=f.find(bytes.fromhex('c6015885984c')); assert j>0; go=bytes(f[j+6:j+8])      # end of the unpacker: JMP to the program
    f[j+6:j+8]=bytes([STUB&255,STUB>>8])
    a=ADR[n]
    run=bytes([0x48,0x8a,0x48,0xa2,len(NEW)-1,0xbd,0,0,0x9d,a&255,a>>8,0xca,0x10,0xf7,0x68,0xaa,0x68,0x4c])+go
    d=STUB+len(run); run=run[:6]+bytes([d&255,d>>8])+run[8:]+NEW
    app=bytes([0xa2,len(run)-1,0xbd,(end+12)&255,(end+12)>>8,0x9d,STUB&255,STUB>>8,0xca,0x10,0xf7,0x4c,0x1e,0x08])
    app=bytearray(app); src=end+len(app); app[3:5]=bytes([src&255,src>>8]); f+=app+run
    f[7:11]=b'%4d'%end; assert 1000<=end<=9999
    room=254*len(ch); assert room-254<len(f)<=room,(len(f),room)
    for k,(t,s) in enumerate(ch):
        o=off(t,s); c=f[k*254:k*254+254]; img[o+2:o+2+len(c)]=c
        if k==len(ch)-1: img[o+1]=len(c)+1
    print('start file %d: %d bytes, drive code at %04x'%(n,len(f),a))
