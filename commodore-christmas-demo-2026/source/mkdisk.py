import sys
src,prg,out=sys.argv[1:4]
img=bytearray(open(src,'rb').read()); data=open(prg,'rb').read()
spt=[21]*17+[19]*7+[18]*6+[17]*5
def off(t,s): return (sum(spt[:t-1])+s)*256
B=off(18,0)
def isfree(t,s):
    e=img[B+4*t:B+4*t+4]; return (e[1]|e[2]<<8|e[3]<<16)>>s&1
def alloc(t,s):
    e=B+4*t; bits=img[e+1]|img[e+2]<<8|img[e+3]<<16
    assert bits>>s&1; bits&=~(1<<s); img[e]-=1; img[e+1]=bits&255; img[e+2]=bits>>8&255; img[e+3]=bits>>16&255
# the original packed boot file is not used any more (the new one holds its unpacked contents):
# free its sectors, unless static.py's longer stream already took them (never: checked)
o=off(18,1); ot,os_=img[o+3],img[o+4]; nold=0
while ot:
    assert not isfree(ot,os_) and ot>=18
    e=B+4*ot; img[e]+=1; img[e+1+os_//8]|=1<<(os_%8); p=off(ot,os_); nt,ns=img[p],img[p+1]
    img[p:p+256]=bytes(256); ot,os_=nt,ns; nold+=1
# pick free sectors, high tracks first, interleave 10; track 18 (free, all-zero
# sectors next to the directory) only as the last resort
need=(len(data)+253)//254; chain=[]
for t in (35,34,33,32,31,30,18):
    s=0; tried=0; n=spt[t-1]
    while len(chain)<need and tried<n:
        if isfree(t,s) and (t,s) not in chain and (t!=18 or not any(img[off(t,s):off(t,s)+256])): chain.append((t,s)); s=(s+10)%n; tried=0
        else: s=(s+1)%n; tried+=1
    if len(chain)==need: break
assert len(chain)==need, "not enough free sectors"
for t,s in chain: alloc(t,s)
for i,(t,s) in enumerate(chain):
    part=data[i*254:(i+1)*254]; o=off(t,s); sec=bytearray(256)
    if i+1<len(chain): sec[0],sec[1]=chain[i+1]
    else: sec[0],sec[1]=0,len(part)+1
    sec[2:2+len(part)]=part; img[o:o+256]=sec
d=off(18,1)   # first directory entry
oldts=(img[d+3],img[d+4]); img[d+3],img[d+4]=chain[0]
open(out,'wb').write(img)
print(f"new boot file: {len(data)} bytes, {need} blocks, chain starts {chain[0]}, {nold} blocks of the old one freed")
