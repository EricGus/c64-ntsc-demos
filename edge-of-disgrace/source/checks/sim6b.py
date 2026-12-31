from sim6 import *
call(0xa85); W1=sym['W1'];D1=sym['D1']; dj=0x1ea6
ok={}
for r in (0x1be4,0x1c45,0x1d0e):
    m[0x1e]=m[0x1f]=0; T=[]
    for i in range(520):
        d=sym['draw1'] if i&1 else sym['draw0']; m[dj+1]=d&255; m[dj+2]=d>>8
        snap=bytes(m)
        try: T.append(call(r))
        except SystemExit as e: print('%04x step %d'%(r,i),e,'zp',m[0x10:0x28].hex(' ')); break
        D=D1 if i&1 else 0xfa0; C=0x3913 if i&1 else 0x1815
        ch=[a for a in range(0x300,65536) if m[a]!=snap[a]]
        bad=[a for a in ch if a not in(0x280c,0xeec0,0x307d,0xf581) and not (D<=a<D+2176 and (a-D)%17 in(1,10)) and not a in(sym.get('dummy'),) and not 0x1ea5<=a<0x1f9c]
        if bad: print('%04x step %d writes'%(r,i),['%04x'%a for a in bad[:8]]); break
    print('%04x'%r,len(T),'max cycles',max(T or [0]),'mean',sum(T)//max(1,len(T)))
