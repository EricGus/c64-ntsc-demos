import sys,json
# dumptab.py table0.bin segments.json : simulate install's table pass, then walk the table as the engine does
st=open(sys.argv[1],'rb').read(); mem={}
i=0; ptr=None
while i<len(st):
    idx,lo,hi,n=st[i:i+4]; a=lo|hi<<8
    if n==0: ptr=a; break
    for k in range(n): mem[a+k]=st[i+4+k]
    i+=4+n
for f,a,h in json.load(open(sys.argv[2])):   # the segments inside the demo's files
    for k,b in enumerate(bytes.fromhex(h)): mem[int(a,16)+k]=b
def rd(p): return mem[p]
for cnt in range(2,70):
    while True:
        idx=rd(ptr)
        if idx!=cnt: break
        a=rd(ptr+1)|rd(ptr+2)<<8; n=rd(ptr+3)
        if n==0: print(f'  load {cnt}: jump -> {a:04x}'); ptr=a; continue
        k=n&0x7f; d=bytes(rd(ptr+4+j) for j in range(k))
        print(f'  load {cnt}: {"check" if n&0x80 else "write"} {a:04x} {d.hex()}  (entry at {ptr:04x})'); ptr+=4+k
print('end marker at',hex(ptr),hex(rd(ptr)))
