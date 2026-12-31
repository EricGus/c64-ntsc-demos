# lists the self-modified slide branches of the zoomer: address in the original -> address now
import re
S=[];src=open('b5b.asm').read().split('\n')
sym={}
for l in open('b5b.sym'):
    m=re.match(r'\s*(\w+)\s*=\s*\$([0-9a-f]+)',l)
    if m: sym[m[1]]=int(m[2],16)
for i,l in enumerate(src):
    m=re.match(r'\s*sta (L\w+)\+1\b',l)
    if m and any('bpl' in x for x in src[i+1:i+4]): S.append((m[1],sym.get(m[1])))
print(' '.join('%s:%x'%(a,b) for a,b in S if b))
