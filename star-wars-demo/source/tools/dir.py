import sys
SP=[21]*17+[19]*7+[18]*6+[17]*10
def off(t,s): return (sum(SP[:t-1])+s)*256
for f in sys.argv[1:]:
    d=open(f,'rb').read(); b=d[off(18,0):][:256]
    print(f,len(d),'name',bytes(c&127 for c in b[0x90:0xab]))
    t,s=18,1; seen=set()
    while t and (t,s) not in seen:
        seen.add((t,s)); x=d[off(t,s):][:256]
        for i in range(0,256,32):
            e=x[i:i+32]
            if e[2]: print('%02x'%e[2],e[3],e[4],bytes(c&127 for c in e[5:21]),e[30]+256*e[31])
        t,s=x[0],x[1]
        if t>40: break
    for t in range(1,41):
        print(t,''.join('.' if len(set(d[off(t,s):off(t,s)+256]))<=2 else '#' for s in range(SP[t-1])),end='  ')
    print()
