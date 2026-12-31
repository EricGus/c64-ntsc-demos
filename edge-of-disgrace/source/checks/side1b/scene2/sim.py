import sys,os; sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import CPU
def boot(p5):
    m=bytearray(65536)
    for f,off in((p5,0x1500),('u06.bin',None)):
        b=open(f,'rb').read()
        if off is None: off=b[0]|b[1]<<8; b=b[2:]
        m[off:off+len(b)]=b
    m[1]=0x35; return CPU(m),m
def call(c,a,lim=4000000):
    c.a=0; c.sp=0xfd; c.push(2); c.push(0xff); c.pc=a
    for i in range(lim):
        if c.pc==0x300: return i
        c.step()
    return 'no return, pc %04x'%c.pc
