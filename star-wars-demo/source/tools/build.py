"""build.py OUTPREFIX : apply patches.py to both disks. Files keep their exact place and size."""
import bn,subprocess,sys,os,tempfile,hashlib,pickle
SP=[21]*17+[19]*7+[18]*6+[17]*10
off=lambda t,s:(sum(SP[:t-1])+s)*256
SRC='zip/starwars_s%d.d64'; SHA={1:'2b7f956a6f369c0dc69737982c37671ffc7706b8',2:'601c7ebb5f113203fb64978e06a1bfd959576123'}
def raw(n,i): s,e,o,t,u=bn.depack(FILES[n][i]['data']); return s,o
def loadfiles():
    p='w/files.pkl'
    if not os.path.exists(p): pickle.dump({n:bn.files(n) for n in(1,2)},open(p,'wb'))
    return pickle.load(open(p,'rb'))
FILES=loadfiles()
def gap(d,load):
    """smallest distance between the next unread packed byte and the write position, over all steps but the last"""
    s,e,o,t,u=bn.depack(d); g=1<<30
    for kind,op,n,q in t[:-1]:
        r=q+n if kind=='L' else q          # read position after this token
        g=min(g,(load+r)-(s+op+n))
    return g
def build(prefix,P):
    for n in(1,2):
        img=bytearray(open(SRC%n,'rb').read()); assert hashlib.sha1(img).hexdigest()==SHA[n]
        for (dn,i),pl in sorted(P.items()):
            if dn!=n: continue
            f=FILES[n][i]; s,o=raw(n,i); o=bytearray(o)
            for a,old,new in pl:
                old=bytes.fromhex(old) if isinstance(old,str) else old; new=bytes.fromhex(new) if isinstance(new,str) else new
                assert old is None or len(old)==len(new),hex(a); k=a-s
                assert old is None or o[k:k+len(old)]==old,'%d/%d %04x has %s'%(n,i,a,o[k:k+len(new)].hex())
                assert 0<=k and k+len(new)<=len(o); o[k:k+len(new)]=new
            L=len(f['data']); g0=gap(f['data'],f['ad'])
            tail=f['data'][bn.depack(f['data'])[4]:]   # raw bytes after the stream: they load straight to their final place
            cap=256*len(f['b']); best=None
            with tempfile.TemporaryDirectory() as td:
                open(td+'/r','wb').write(o)
                for K in range(0,250):     # K: no matches in the first K bytes: lengthens a stream that would overtake itself
                    r=subprocess.run(['./pk',td+'/r','%x'%s,td+'/p',str(K)],capture_output=True)
                    if r.returncode: continue
                    d=open(td+'/p','rb').read(); L2=max(L,len(d)+len(tail)); ad=f['ad']-(L2-L)   # grown files keep their end address
                    g=gap(d,ad)
                    if L2<=cap and g>=min(1,g0): best=1; break
                    if len(d)+len(tail)>cap: break
            assert best,'%d/%d does not fit: len %d cap %d gap %d (orig %d, gap %d)'%(n,i,len(d),cap,g,L,g0)
            assert bn.depack(d)[2]==bytes(o); u=len(d); d=d+bytes(L2-u-len(tail))+tail; assert len(d)==L2
            print('%d/%d %04x: %d patches, size %d->%d, gap %d (orig %d) K %d'%(n,i,s,len(pl),L,L2,g,g0,K))
            S=[b[2][0][0] for b in f['b']]; assert all(b[2][0][1]==0 for b in f['b'])
            for k in range(0,L2,256): c=d[k:k+256]; img[off(*S[k//256]):off(*S[k//256])+len(c)]=c
            if L2!=L:
                q=off(18,18); e=bytes([f['ad']&255,f['ad']>>8,(L-1)&255,(L-1)>>8]); h=[k for k in range(0,250,6) if img[q+k+2:q+k+6]==e and img[q+k]==S[0][0]]; assert len(h)==1,h
                img[q+h[0]+2:q+h[0]+6]=bytes([ad&255,ad>>8,(L2-1)&255,(L2-1)>>8])
        import bootfix; bootfix.patch(img,n)
        open(f'{prefix}{n}.d64','wb').write(img)
if __name__=='__main__':
    import patches; build(sys.argv[1],patches.P)
