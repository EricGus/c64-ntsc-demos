"""NTSC versions of the two tunes in scene 6 (parts 13 and 14). Both use the note table of part 01, which is corrected there,
and its wrapper at $9F20 that leaves out one call in six."""
K=0.9634
def scale16(u,l,h):
    v=u[l]|u[h]<<8; v-=(v&0x8000)*2; v=round(v*K)&0xffff; u[l]=v&255; u[h]=v>>8
def tune13(u):                     # $C000: vibrato steps, low bytes $C3E0, high bytes $C3F0. The caller uses $9F20 with $C0 in $9F33
    u=bytearray(u); assert u[:7]==bytes.fromhex('e6fed002e6ffce')
    for i in range(16):
        lo=u[0x3e0+i]; hi=u[0x3f0+(i&7)]; v=round((lo|hi<<8)-(65536 if hi&128 else 0)); u[0x3e0+i]=round(v*K)&255
    return u
def slides(u):                     # indexes into the slide table $98B4 (high, low, frames, next) that are in use
    s=set(u[0x9e3:0xa00]); s={x for x in s if x<0x4c and x%4==0}; done=set()
    while s:
        x=s.pop(); done.add(x); n=u[0x8b7+x]
        if n not in done and n<0x4c: s.add(n)
    return sorted(done)
def tune14(u):
    u=bytearray(u); assert u[:7]==bytes.fromhex('e6fed002e6ffce')
    for x in slides(u): scale16(u,0x8b5+x,0x8b4+x)
    u[0:3]=bytes([0x4c,0x20,0x9f]); return u
def slides2(u,base,tab,lo,hi):     # tables: high, low, frames, next; indexes in use stand at lo..hi
    s={x for x in u[lo-base:hi-base] if x<0x4c and x%4==0}; done=set()
    while s:
        x=s.pop(); done.add(x); n=u[tab-base+3+x]
        if n not in done and n<0x4c: s.add(n)
    return sorted(done)
def tune22(u):                     # $E000, scene 10; called through $9F20 with $E0 in $9F33
    u=bytearray(u); assert u[:7]==bytes.fromhex('e6fed002e6ffce')
    for x in slides2(u,0xe000,0xe46a,0xe4cf,0xe4e0): scale16(u,0x46b+x,0x46a+x)
    return u
def tune24(u):                     # $9000, from scene 10 on
    u=bytearray(u); assert u[:7]==bytes.fromhex('e6fed002e6ffce')
    for x in slides2(u,0x9000,0x9873,0x9936,0x9950): scale16(u,0x874+x,0x873+x)
    u[0:3]=bytes([0x4c,0x20,0x9f]); return u
def tune2e(u):                     # $B100, plays while the next one is loaded to $9000; has its own wrapper behind it, the counter is shared
    u=bytearray(u); assert u[:7]==bytes.fromhex('e6fed002e6ffce') and len(u)==0x8f8
    for x in slides2(u,0xb100,0xb91a,0xb96d,0xb970): scale16(u,0x81b+x,0x81a+x)
    u[0:3]=bytes([0x4c,0xf8,0xb9]); return u+bytes.fromhex('ce3d9f1006a9058d3d9f60e6fed002e6ff4c06b1')
def tune30(u):                     # $9000, from the end of scene 12 on
    u=bytearray(u); assert u[:7]==bytes.fromhex('e6fed002e6ffce')
    for x in slides2(u,0x9000,0x989a,0x9959,0x995f): scale16(u,0x89b+x,0x89a+x)
    u[0:3]=bytes([0x4c,0x20,0x9f]); return u
def tune35(u):                     # $8000, from the end of scene 14 on: own note table $8C3E, own counter $8C29 ($9F3D gets overwritten)
    u=bytearray(u); assert u[:7]==bytes.fromhex('e6fed002e6ffa5') and not any(u[0xc25:0xc3e])
    for x in range(4,0x20,4): scale16(u,0x8d3+x,0x8d2+x)
    for a in range(0xc3e,0xcfe,2): v=round((u[a]|u[a+1]<<8)*K); u[a]=v&255; u[a+1]=v>>8
    u[0:3]=bytes([0x4c,0x2a,0x8c]); u[0xc29:0xc3e]=bytes.fromhex('05ce298c1006a9058d298c60e6fed002e6ff4c0680'); return u
if __name__=='__main__':
    import sys,os,math; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
    from cpu import CPU
    m1=open('m01.bin','rb').read(); print('slides',[(x,open('m14.bin','rb').read()[0x8b4+x:0x8b8+x].hex()) for x in slides(open("m14.bin","rb").read())], open('m14.bin','rb').read()[0x9e3:0xa00].hex())
    for n,base,fix in ((13,0xc000,tune13),(14,0x9000,tune14)):
        o=open('m%d.bin'%n,'rb').read(); f=bytearray(fix(o)); f[:3]=o[:3]; R=[]
        for u,k in ((o,1),(f,K)):
            m=bytearray(65536); m[0x9000:0xa000]=m1
            for a in range(0x9f3e,0x9ffe,2): v=round((m[a]|m[a+1]<<8)*k); m[a]=v&255; m[a+1]=v>>8
            m[base:base+len(u)]=u; c=CPU(m); r=[]
            for _ in range(2500 if n==14 else 1500):
                c.sp=0xfd; c.push(0x02); c.push(0xff); c.pc=base
                for _ in range(20000):
                    if c.pc==0x300: break
                    c.step()
                else: raise SystemExit('no return')
                r.append(bytes(m[0xd400:0xd419]))
            R.append(r)
        C=[];other=0;worst=[]
        for i,(p,q) in enumerate(zip(*R)):
            for v in (0,7,14):
                a=p[v]|p[v+1]<<8;b=q[v]|q[v+1]<<8
                if a>40 and p[v+4]&0xf0: d=1200*math.log2(b/a/K); C.append(abs(d)); worst.append((abs(d),i,v,a,b))
            other+=sum(p[j]!=q[j] for j in range(25) if j not in(0,1,7,8,14,15))
        C.sort(); print(n,'notes',len(C),'median cents off %.2f'%C[len(C)//2],'99%% %.1f'%C[len(C)*99//100],'worst',sorted(worst)[-3:],'other registers differing',other)
