b=bytearray(open('b1b.bin','rb').read()); o=0x800
def p(a,old,new):
    old=bytes.fromhex(old); new=bytes.fromhex(new); assert b[a+o:a+o+len(old)]==old and len(old)==len(new),hex(a); b[a+o:a+o+len(new)]=new
p(0x3c8,'a208','2400'); p(0x3d3,'ea','08'); p(0x3de,'ea','28'); p(0x3ec,'8df803','9df003')
p(0x3fc,'90cc','90ca')
pr=bytes.fromhex('01080b0800009e32303631000000')+bytes.fromhex('4c0009'); pr+=bytes(0x900-0x801-(len(pr)-2))+b[0x900:0xd00]; open('n.prg','wb').write(pr)
