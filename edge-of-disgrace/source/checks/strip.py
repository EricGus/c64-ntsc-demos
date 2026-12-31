"""strip.py OUT FACTOR Y H file... : the same band of several pictures, one under the other"""
import sys,subprocess
o,f,y,h,*fs=sys.argv[1:]; a=[]
for x in fs: a+=['-i',x.split(':')[0]]
g=''.join('[%d]crop=iw:%s:0:%s,scale=iw*%s:ih*%s:flags=neighbor,pad=%d:ih+4:0:0:red[v%d];'%(i,h,x.split(':')[1] if ':' in x else y,f,f,424*int(f),i) for i,x in enumerate(fs))
subprocess.run(['ffmpeg','-y','-loglevel','error']+a+['-filter_complex',g+''.join('[v%d]'%i for i in range(len(fs)))+'vstack=%d'%len(fs),o],check=True)
