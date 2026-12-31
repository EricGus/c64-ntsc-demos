"""sw.py MODEL DISK0 DISK1 LIMIT_K NAME TRIGGER [monitor lines] : puts DISK1 into the drive the first time TRIGGER runs"""
import sys,subprocess,tempfile,glob,shutil,os
m,d,d1,lim,name,trg,*ex=sys.argv[1:]; xo=os.environ.get('XO','').split(); X=glob.glob('/Applications/vice*/bin/x64sc')[0]; H=os.getcwd()+'/'
w=tempfile.mkdtemp(dir=H,prefix='w.')+'/'; shutil.copy(d,w+'d.d64'); shutil.copy(d1,w+'e.d64')
open(w+'m','w').write(('trace exec %s\nignore 1 '+os.environ.get('IG','0')+'\ncommand 1 "attach \\"%s\\" 8 ; disable 1 ; delete 1"\n')%(trg,w+'e.d64')+''.join(x+'\n' for x in ex))
subprocess.run([X,'-default',*xo,'-model',m,'-warp','-drive8truedrive','-sounddev','dummy','-VICIIborders','1','-moncommands',w+'m','-monlog','-monlogname',w+'log','-limitcycles',lim+'000','-exitscreenshot',H+name+'.png','-autostart',w+'d.d64'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=400)
shutil.copy(w+'log',name+'.log'); shutil.rmtree(w)
