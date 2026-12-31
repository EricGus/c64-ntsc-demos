# psweep.py DISK OUTDIR FROM TO STEP(M) NF : same on PAL, original disks, snapshots snap/pal/aNN|bNN|fl.. chosen by their clock
import sys,os,subprocess,pickle,json,concurrent.futures as cf
disk,out=sys.argv[1:3]; a,b,st=map(float,sys.argv[3:6]); nf=int(sys.argv[6]); pre=sys.argv[7]
L=pickle.load(open('w/tp.pkl','rb'))[0]; PH=(L[0]-L[1]*63-L[2]+300*63)%19656
ck=json.load(open('w/palclk.json')); os.makedirs(out,exist_ok=True); [os.remove(out+'/'+f) for f in os.listdir(out)]
def go(t):
    s=max((v,k) for k,v in ck.items() if v<t-100000 and k.startswith(pre))[1]
    subprocess.run(['./sx.sh','c64','snap/pal/%s.vsf'%s,str(t),'w/nil.mon','-','%s/%09d.png'%(out,t)],env=dict(os.environ,DISK=disk))
T=[];x=a
while x<b:
    t=int(x*1e6); t+=(PH-t)%19656; T+=[t+19656*i for i in range(nf)]; x+=st
with cf.ThreadPoolExecutor(8) as e: list(e.map(go,T))
fs=sorted(os.listdir(out))
for i in range(0,len(fs),24):
    o='%s_%d.png'%(out,i//24); subprocess.run(['zsh','../ai/sheet.sh',o,'6']+[out+'/'+f for f in fs[i:i+24]]); subprocess.run(['sips','-Z','1500',o],capture_output=True); print(o,fs[i],fs[min(i+23,len(fs)-1)])
