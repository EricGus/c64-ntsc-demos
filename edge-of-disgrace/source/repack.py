import subprocess,os,tempfile
from eod import *
HERE=os.path.dirname(os.path.abspath(__file__))
def pack(dst,data,end):
    """packed file (with load address) whose last byte lands on `end`"""
    t=tempfile.mkdtemp(); open(t+'/i','wb').write(data); subprocess.run([HERE+'/packer',t+'/i',t+'/o'],check=True)
    s=bytes([0x80,dst&255,dst>>8])+open(t+'/o','rb').read(); la=end-len(s)+1
    f=bytes([la&255,la>>8])+s; r=unpack(f); assert r[1]==dst and r[2]==bytes(data),'packer self-check'
    return f
LOW={3:0xb2a9}      # part 3 is loaded while scene 1 runs: it may not start lower than this
def replace(d,part,f,free):
    lo=f[0]|f[1]<<8; print('part',part,'%04x'%lo,'over by %d'%(LOW[part]-lo) if lo<LOW.get(part,0) else 'ok')
    """write packed file f in place of a part; takes more sectors from `free` when needed"""
    T=table(d); c,old=chain(d,*T[part]); n=(len(f)+253)//254; c=c[:n]
    while len(c)<n: c.append(free.pop(0))
    for i,(t,s) in enumerate(c):
        k=f[i*254:i*254+254]; h=bytes(c[i+1]) if i+1<n else bytes([0,len(k)+1]); d[off(t,s):off(t,s)+256]=(h+k).ljust(256,b'\0')
    return n,len(old)
if __name__=='__main__':
    import time
    d=open('1a.d64','rb').read(); T=table(d)
    for i in (0,1,2,5,0x14,0x21):
        o=chain(d,*T[i])[1]; la,dst,u,_=unpack(o); t=time.time(); f=pack(dst,u,la+len(o)-3); print('%02X'%i,len(o),'->',len(f),'%.1fs'%(time.time()-t))
