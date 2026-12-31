import bn,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
def safe(data,load,start,size):
    """min gap between read pointer and write pointer while decoding in place"""
    s,e,o,t,u=bn.depack(data); return o
def job(a):
    n,i,f=a; s,e,o,t,u=bn.depack(f['data']); p=f'w/rt{n}_{i}'
    open(p+'.raw','wb').write(o); r=subprocess.run(['./pk',p+'.raw','%x'%s,p+'.pk'],capture_output=True,text=True)
    d=open(p+'.pk','rb').read(); ok=False
    try: ok=bn.depack(d)[2]==o
    except Exception as x: ok=repr(x)
    return n,i,'%04x'%s,len(o),u,len(d),len(d)-u,ok,sum(x[0]=='E' for x in t)
if __name__=='__main__':
    J=[(n,i,f) for n in(1,2) for i,f in enumerate(bn.files(n))]
    with ThreadPoolExecutor(8) as ex:
        R=list(ex.map(job,J))
    for r in R: print(*r)
    print('worst',max(r[6] for r in R),'total',sum(r[6] for r in R),'ok',all(r[7] is True for r in R))
