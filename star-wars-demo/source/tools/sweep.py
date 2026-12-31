# sweep.py SNAPDIR DISK OUTDIR FROM TO STEP(M) [NFRAMES] : pictures at exact frame ends (line 11 after wrap)
import sys,os,subprocess,concurrent.futures as cf
d,disk,out=sys.argv[1:4]; a,b,st=map(float,sys.argv[4:7]); nf=int(sys.argv[7]) if len(sys.argv)>7 else 2
os.makedirs(out,exist_ok=True); [os.remove(out+'/'+f) for f in os.listdir(out)]
sn=sorted(int(f[:-4]) for f in os.listdir(d) if f[:-4].isdigit()); PH=(215960623+20*65)%17095
def go(t):
    s=max(x for x in sn if x*1000<t-100000); subprocess.run(['./sx.sh','ntsc','%s/%d.vsf'%(d,s),str(t),'w/nil.mon','-','%s/%09d.png'%(out,t)],env=dict(os.environ,DISK=disk))
T=[]; x=a
while x<b:
    t=int(x*1e6); t+= (PH-t)%17095; T+=[t+17095*i for i in range(nf)]; x+=st
with cf.ThreadPoolExecutor(8) as e: list(e.map(go,T))
fs=[f for f in sorted(os.listdir(out))]; print(len(fs))
for i in range(0,len(fs),24):
    o='%s_%d.png'%(out,i//24); subprocess.run(['zsh','../ai/sheet.sh',o,'6']+[out+'/'+f for f in fs[i:i+24]]); subprocess.run(['sips','-Z','1500',o],capture_output=True); print(o,fs[i],fs[min(i+23,len(fs)-1)])
