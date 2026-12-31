"""late.py MODEL DISK LIMIT_K TRIGGER_ADDR NAME trace... : ordinary run; the traces are switched on when TRIGGER is reached"""
import sys,subprocess,tempfile,glob,shutil
m,d,lim,trg,name,*tr=sys.argv[1:]; X=glob.glob("/Applications/vice*/bin/x64sc")[0]
w=tempfile.mkdtemp(dir='.',prefix='w.'); w=__import__('os').path.abspath(w)+'/'; shutil.copy(d,w+'d.d64'); shutil.copy('n.prg',w+'b.prg')
# one trigger point per trace, since a point runs one command
open(w+'m','w').write(''.join('trace exec %s\n'%trg for _ in tr)+''.join('command %d "trace %s"\n'%(i+1,t) for i,t in enumerate(tr)))
subprocess.run([X,'-default','-model',m,'-warp','-drive8truedrive','-sounddev','dummy','-VICIIborders','1','-autostartprgmode','1','-8',w+'d.d64','-moncommands',w+'m','-monlog','-monlogname',w+'log','-limitcycles',lim+'000','-exitscreenshot',__import__('os').path.abspath('q/'+name+'.png'),'-autostart',w+'b.prg'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=110)
shutil.move(w+'log','q/'+name+'.log'); shutil.rmtree(w)
