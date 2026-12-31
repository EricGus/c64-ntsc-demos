# gen5a.py: writes scene5a_code.asm, the splitter $81AA-$8313 as source with labels, from the original part 0B
# gen5a.py ORG BASE START OUT: the same for the copies in parts 0F and 15 (same code at other addresses)
import subprocess,re,os,sys
A=(sys.argv[1:]+[None]*4)[:4] if len(sys.argv)>1 else ['p0b.org','8000','81aa','scene5a_code.asm']
base=int(A[1],16); b=open(A[0],'rb').read(); m=bytearray(65536); m[base:base+len(b)]=b
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
S=int(A[2],16);O=S-0x81aa;E=S+0x16a
LEN={}
OP={0xea:('nop',1),0x9a:('txs',1),0xe8:('inx',1),0xc8:('iny',1),0xca:('dex',1),0xaa:('tax',1),0x38:('sec',1),0x40:('rti',1),
0xa5:('lda %s',2),0x85:('sta %s',2),0xa4:('ldy %s',2),0xa6:('ldx %s',2),0xa9:('lda #%s',2),0xa2:('ldx #%s',2),0xc9:('cmp #%s',2),0xe9:('sbc #%s',2),
0xad:('lda %s',3),0xae:('ldx %s',3),0xbd:('lda %s,x',3),0xb9:('lda %s,y',3),0xbc:('ldy %s,x',3),0x39:('and %s,y',3),0x8d:('sta %s',3),0x8e:('stx %s',3),0xee:('inc %s',3),0x4c:('jmp %s',3),
0xd0:('bne %s','r'),0xf0:('beq %s','r'),0x90:('bcc %s','r')}
a=S;L=[];T=set()
while a<E:
    o,n=OP[m[a]]
    if n==1: L.append((a,o))
    elif n=='r': t=a+2+(m[a+1]^128)-128; T.add(t); L.append((a,o%('l%04x'%t))); n=2
    elif n==2: L.append((a,o%('$%02x'%m[a+1])))
    else:
        t=m[a+1]|m[a+2]<<8
        if S<=t<E:
            T.add(t); s='l%04x'%t
            if t==0x828e+O: s='l%04x+1'%(0x828d+O); T.add(0x828d+O)
        else: s='$%04x'%t
        if t==0x828e+O: T.discard(t)
        L.append((a,o%s))
    a+=n
ADD={0x81c2:'before',0x8206:'before',0x8237:'before',0x826d:'before',0x82b2:'before'}  # one NOP more: 65 cycles
o=[];i=0
while i<len(L):
    a,s=L[i]
    if a in T: o.append('l%04x'%a)
    if a-O in ADD: o.append(' nop                    ; NTSC')
    if a-O==0x81f0:                                   # 22 NOPs, 44 cycles, in 13 bytes
        o+=[' pha',' pla']*6+[' nop']; i+=22; continue
    o.append(' '+s); i+=1
open(A[3],'w').write('\n'.join(o)+'\n')
