import sys,os; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU,dis
m=bytearray(65536); u=open('p11.bin','rb').read(); m[0xa00:0xa00+len(u)]=u
o=open('q/O12.bin','rb').read(); m[0xa000:0xa600]=o[0xa000:0xa600]
sym={l.split('\t')[0]:int(l.split('$')[1][:4],16) for l in open('scene6b.sym') if '= $' in l}
c=CPU(m)
def call(a,lim=400000,**k):
    c.sp=0xf0; c.push(2); c.push(0xff); c.pc=a; t=c.cyc
    for _ in range(lim):
        if c.pc==0x300: return c.cyc-t
        c.step()
    raise SystemExit('no return pc %04x'%c.pc)
if __name__=='__main__':
    w=[0]*65536
    c.whook=lambda a,v:w.__setitem__(a,1)
    print('gen',call(0xa85)); r=[];s=None
    for a in range(65537):
        if a<65536 and w[a] and s is None: s=a
        if s is not None and (a==65536 or not w[a]): r.append('%04x-%04x'%(s,a-1)); s=None
    print('written',' '.join(r)); c.whook=None
    for x in (0,15,16,75,143,144,159,255):
        print(x,*['%04x'%(m[t+x]|m[t+256+x]<<8) for t in(0xa600,0xaa00,0xa800,0xac00)], m[(m[0xac00+x]|m[0xad00+x]<<8):][:15].hex(' '))
