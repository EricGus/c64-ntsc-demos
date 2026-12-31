# da.py BIN(with load address)|DUMP LO HI [bytes per data run]: compact listing, zero runs skipped
import sys,os
sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import dis
b=open(sys.argv[1],'rb').read(); m=bytearray(65539)
if len(b)==65536: m[:65536]=b
else: lo=b[0]|b[1]<<8; m[lo:lo+len(b)-2]=b[2:]
a=int(sys.argv[2],16); h=int(sys.argv[3],16); r=[]
while a<h:
    if m[a]==0 and not any(m[a:a+6]):
        s=a
        while a<h and m[a]==0: a+=1
        r.append('%04X zeros to %04X'%(s,a)); continue
    t,n=dis(m,a); r.append('%04X %s'%(a,t)); a+=n
print(' | '.join(r))
