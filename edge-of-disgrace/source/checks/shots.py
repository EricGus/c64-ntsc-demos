"""shots.py MODEL DISK LIMIT_K TRIGGER ADDR PREFIX N1 N2 ... : from the moment TRIGGER is executed; one run; a picture at the Nth time ADDR is executed"""
import sys,subprocess,tempfile,glob,shutil,os
m,d,lim,trg,addr,pre,*ns=sys.argv[1:]; X=glob.glob('/Applications/vice*/bin/x64sc')[0]; H=os.getcwd()+'/'
w=tempfile.mkdtemp(dir=H,prefix='w.')+'/'; shutil.copy(d,w+'d.d64'); shutil.copy('n.prg',w+'b.prg')
for f in glob.glob(H+'q/%s_*.png'%pre): os.remove(f)
t=''
for i,n in enumerate(ns,2): t+='trace exec %s\nignore %d %x\ncommand %d "screenshot \\"%s\\" 2 ; disable %d ; delete %d"\n'%(addr,i,int(n)-1,i,H+'q/%s_%s.png'%(pre,n),i,i)
open(w+'m','w').write('trace exec %s\n'%trg+t+''.join('disable %d\n'%i for i in range(2,len(ns)+2))+'command 1 "enable"\n')
subprocess.run([X,'-default','-model',m,'-warp','-drive8truedrive','-sounddev','dummy','-VICIIborders','1','-autostartprgmode','1','-8',w+'d.d64','-moncommands',w+'m','-monlog','-monlogname',w+'log','-limitcycles',lim+'000','-autostart',w+'b.prg'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=112)
L=open(w+'log',errors='replace').read(); i=L.find('Executing: enable'); print(L[i-150:i+200] if not glob.glob(H+'q/%s_*.png'%pre) else '');shutil.rmtree(w); print(len(glob.glob(H+'q/%s_*.png'%pre)),'pictures')
