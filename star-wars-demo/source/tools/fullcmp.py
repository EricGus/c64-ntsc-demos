import re,sys,math,multiprocessing as mp
PCS={'0f':'B','23':'C','30':'J','0c':'A'}
def load(n):
    hz=985248 if n=='zp' else 1022727; seg=[];reg={};ev=None;jam=0;ld=[];ini=[];f=[];last=None
    for l in open(f'w/hw/fu_{n}.log',errors='replace'):
        m=re.match(r'#\d+ \(Trace\s+(\w+)\s+(\w+)\)',l)
        if m: ev=(m[1],m[2]);continue
        m=re.match(r'\.C:(\w{4})\s+(\w\w).*A:(\w\w).*?(\d+)\s*$',l)
        if not m or not ev: continue
        k,a=ev;ev=None;t=int(m[4])/hz
        if a=='02f4': ld.append(t)
        elif a=='0c00': ini.append(t)
        elif a[0]=='d':
            w=PCS.get(m[1][:2])
            if not w: continue
            if last is None or last[0]!=w or t-last[1]>3 or (ini and last[1]<ini[-1]): seg.append((w,[]));reg={}
            last=(w,t); r=int(a,16)-0xd400; reg[r]=int(m[3],16)
            fr=seg[-1][1]
            if not fr or t-fr[-1][0]>.008: fr.append([t,None])
            fr[-1][1]=tuple(reg.get(v,0)|reg.get(v+1,0)<<8 for v in(0,7,14))
        elif a[:2]=='1f': f.append(round(t,1))
    return n,[s for s in seg if len(s[1])>40],ld,ini,(f[0],f[-1],len(f)) if f else None
if __name__=='__main__':
    with mp.Pool(3) as p: D={r[0]:r for r in p.map(load,['zp','zn','zw'])}
    P=D['zp'][1]
    for n in('zn','zw'):
        S=D[n][1]; print(n,'loads',len(D[n][2]),'segments',len(S),'PAL',len(P),'1f00 writes',D[n][4])
        for a,b in zip(P,S):
            k=min(len(a[1]),len(b[1])); c=sorted(1200*math.log2(y*1022727/(x*985248)) for i in range(k) for x,y in zip(a[1][i][1],b[1][i][1]) if x>40 and y>40)
            ta=a[1][k-1][0]-a[1][0][0]; tb=b[1][k-1][0]-b[1][0][0]
            print('  %s PAL %.1f s len %.1f (%d) | here %.1f len %.1f (%d) | speed %.3f | median %.1f c, within 5c %.1f%%, 8c %.1f%%'%(a[0],a[1][0][0],a[1][-1][0]-a[1][0][0],len(a[1]),b[1][0][0],b[1][-1][0]-b[1][0][0],len(b[1]),ta/tb,c[len(c)//2],100*sum(abs(x)<=5 for x in c)/len(c),100*sum(abs(x)<=8 for x in c)/len(c)))
