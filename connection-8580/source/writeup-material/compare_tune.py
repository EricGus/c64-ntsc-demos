# usage: compare_tune.py SKILL_SCRIPTS_FOLDER  (needs 64K dumps e0.bin = PAL original, f0.bin = NTSC fix, both at $0811)
import sys,math,collections; sys.path.insert(0,sys.argv[1]); import tune
A=tune.run('e0.bin',0x1000,0x1003,9200); B=tune.run('f0.bin',0x1000,0x1003,9200)
print('registers that differ',sorted(collections.Counter(r for a,b in zip(A,B) for r in range(25) if a[r]!=b[r] and r not in(0,1,7,8,14,15)).items()))
pw=[]; 
for i,(a,b) in enumerate(zip(A,B)):
    for v in(0,7,14):
        x=(a[v+2]|a[v+3]<<8)&4095; y=(b[v+2]|b[v+3]<<8)&4095
        if a[v+4]&0x40 and a[v+4]&1: pw.append((min(abs(x-y),4096-abs(x-y)),i,v,x,y))
pw.sort(reverse=True); print('pulse width, gated pulse: worst',pw[:4],'median',pw[len(pw)//2][0],'of 4096; >64:',sum(p[0]>64 for p in pw),'of',len(pw))
bad=[]
for i,(a,b) in enumerate(zip(A,B)):
    for v in(0,7,14):
        x=a[v]|a[v+1]<<8; y=b[v]|b[v+1]<<8
        if x>40 and y>40 and a[v+4]&0x70:
            c=1200*math.log2(y*1022727/(x*985248))
            if abs(c)>6: bad.append((round(c),i,v//7+1,hex(x),hex(y),hex(a[v+4])))
print(len(bad),'off by >6 cents;',collections.Counter(b[0] for b in bad).most_common(12))
w=max(bad); i,v=w[1],(w[2]-1)*7; print(w)
for j in list(range(i-3,i+4))+list(range(1735,1741)): print(j,[(hex(z[j][q]|z[j][q+1]<<8),hex(z[j][q+4])) for z in(A,B) for q in ((v,) if j<1700 or j>1741 else (0,))])
