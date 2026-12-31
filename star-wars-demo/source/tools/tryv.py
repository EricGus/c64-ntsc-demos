import build,sys,subprocess
def size(n,i,pl,K=0):
    s,o=build.raw(n,i); o=bytearray(o)
    for a,b in pl: b=bytes.fromhex(b); o[a-s:a-s+len(b)]=b
    open('w/ty.r','wb').write(o); return int(subprocess.run(['./pk','w/ty.r','%x'%s,'w/ty.p',str(K)],capture_output=True,text=True).stdout)
if __name__=='__main__':
    L=len(build.FILES[1][20]['data']); print(L,sorted((size(1,20,[(0x7061,'%02x'%v)]),hex(v)) for v in range(0xb0,0xec))[:8])
