import subprocess,glob,sys
# size of the star in frames that show it whole: lines and pixels
for p in sys.argv[1:]:
    fs=sorted(glob.glob('fr/%s?????.png'%p))
    pr=subprocess.run(['ffprobe','-v','error','-show_entries','stream=width,height','-of','csv=p=0',fs[0]],capture_output=True,text=True).stdout.split(',')
    w,h=int(pr[0]),int(pr[1])
    raw=subprocess.run(['ffmpeg','-loglevel','error','-pattern_type','glob','-i','fr/%s?????.png'%p,'-f','rawvideo','-pix_fmt','gray','-'],capture_output=True).stdout
    L=[];A=[];flat=0
    for i in range(len(fs)):
        c=[sum(v>60 for v in raw[(i*h+y)*w:(i*h+y+1)*w]) for y in range(h)]
        ys=[y for y in range(h) if c[y]]
        if not ys or ys[0]<3 or ys[-1]>h-4: continue
        L.append(ys[-1]-ys[0]+1);A.append(sum(c)); flat+= c[ys[-1]]>30
    print(p,w,h,'frames',len(fs),'whole star in',len(L),*( ('lines %d-%d'%(min(L),max(L)),'pixels %d-%d avg %d'%(min(A),max(A),sum(A)//len(A)),'wide last line',flat) if L else ()))
