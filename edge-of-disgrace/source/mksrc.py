"""mksrc.py CONFIG : writes NAME.asm = the original code of a part with labels, plus the NTSC changes listed in CONFIG.py (ED)"""
import sys,os,re
sys.path.insert(0,os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts'))
from cpu import dis
import importlib
C=importlib.import_module(sys.argv[1])
from_=C
b=open(C.PART,'rb').read()[2:]; B=C.BASE
mem=bytearray(65539); mem[B:B+len(b)]=b
# regions in output order: (kind, lo, hi) or literal text
CODE,DATA,ED,ORDER,HEAD,ZP,ZPR=C.CODE,C.DATA,C.ED,C.ORDER,C.HEAD,C.ZP,C.ZPR
SLIDE=getattr(C,'SLIDE',{})
ins={}
for lo,hi in CODE:
    a=lo
    while a<hi: t,n=dis(mem,a); ins[a]=(t,n); a+=n
    assert a==hi,hex(a)
own=lambda a: any(lo<=a<hi for lo,hi in CODE+DATA)
refs=set(ins)
def lab(a):
    if any(lo<=a<hi for lo,hi in DATA): refs.add(a); return 'L%04x'%a
    s=a
    while s not in ins: s-=1
    refs.add(s); return 'L%04x'%s+('+%d'%(a-s) if a>s else '')
def conv(a):
    t,n=ins[a]; m=t.split(' ')[0].lower(); o=t[len(m):].strip()
    if o=='A': return m
    if ZPR[0]<=a<ZPR[1] and o in ZP: o=ZP[o]; return m+' '+o
    g=re.search(r'\$([0-9A-F]{4})',o)
    if g:
        v=int(g[1],16)
        if own(v): o=o.replace(g[0],lab(v))
        elif v<256: m+='+2'
    return m+' '+o.lower().replace('l','L') if 'L' in o else m+' '+o.lower()
SM=set()                     # instructions whose operand the program changes: insertions go before their label
for a in ins:
    g=re.search(r'\$([0-9A-F]{4})',ins[a][0])
    if g and own(int(g[1],16)) and int(g[1],16) not in ins:
        s=int(g[1],16)
        while s not in ins and s>B: s-=1
        SM.add(s)
def code(lo,hi,ed):
    r=[]; a=lo
    while a<hi:
        t,n=ins[a]
        e=ed.get(a)
        if e is not None and e[0]=='=':                 # replace, up to address
            r.append((a,e[2])); a=e[1]; continue
        if e is not None and e[0]=='<' and (e[1][:5]=='!fill' or a in SM): r+=[(None,e[1]),(a,conv(a))]
        elif e is not None and e[0]=='<': r.append((a,e[1])); r.append((None,conv(a)))
        else: r.append((a,conv(a)))
        if mem[a]==0x10 and mem[a+1]==0: r.append((None,'!if >* != >(*+%d) { !error "slide crosses a page ", * }'%SLIDE.get(a,13)))
        a+=n
    return r
out=[]
for x in ORDER:
    if isinstance(x,str): out.append((None,x)); continue
    lo,hi=x
    if (lo,hi) in CODE or any(l<=lo and hi<=h for l,h in CODE): out+=code(lo,hi,ED)
    else: out.append(('d',lo,hi))
for g in re.findall(r'L([0-9a-f]{4})',HEAD): refs.add(int(g,16))
for x in out:
    if x[0]!='d':
        for g in re.findall(r'L([0-9a-f]{4})',x[1]): refs.add(int(g,16))
OPN=set('lda ldx ldy sta stx sty jmp jsr bne beq bcc bcs bpl bmi and ora eor adc sbc cmp cpx cpy inc dec bit asl lsr rol ror'.split())
f=open(C.NAME+'.asm','w'); f.write(HEAD)
for x in out:
    if x[0]=='d':
        lo,hi=x[1:]; c=sorted(set([lo,hi]+[r for r in refs if lo<=r<hi]))
        for p,q in zip(c,c[1:]):
            f.write('L%04x'%p+'\n')
            for i in range(p,q,24): f.write('\t!byte '+','.join('$%02x'%v for v in mem[i:min(q,i+24)])+'\n')
    else:
        a,t=x
        if a is not None and a in refs: f.write('L%04x\n'%a)
        M='nop sei cli clc sec rts rti pha pla tax tay txa tya tsx txs inx iny dex dey asl lsr rol ror brk'.split()
        f.write('\n'.join(('\t'+l) if l and l[0] not in ' \t' and (l.split()[0] in M or not re.match(r'^[\w.+-]+(\s|$)',l) or l.split()[0] in OPN) else l for l in t.split('\n'))+('\t; %04x'%a if a and '\n' not in t else '')+'\n')
f.close()
