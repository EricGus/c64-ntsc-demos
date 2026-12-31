"""fr.py MODEL D0 D1 LIMIT_K PREFIX ADDR N... : pictures (one run) each time ADDR runs for the Nth time after the opening has started ($E900)"""
import sys,subprocess,os,glob
m,a,b,lim,p,adr,*N=sys.argv[1:]; H=os.getcwd(); ex=[]
for f in glob.glob(p+'_*.png'): os.remove(f)
for i,n in enumerate(N,3): ex+=['trace exec %s'%adr,'ignore %d %x'%(i,int(n)-1),'command %d "screenshot \\"%s/%s_%s.png\\" 2 ; disable %d"'%(i,H,p,n,i)]
q=['trace exec e900']+ex+['disable %d'%i for i in range(3,len(N)+3)]+['command 2 "%s"'%' ; '.join('enable %d'%i for i in range(3,len(N)+3))]
subprocess.run([sys.executable,'sw.py',m,a,b,lim,p+'x','0209']+q); print(p,len(glob.glob(p+'_*.png')))
