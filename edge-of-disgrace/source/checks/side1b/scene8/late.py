import subprocess,glob,sys
w=424;h=253;tot=0;lost={}
for p in sys.argv[1:]:
    raw=subprocess.run(['ffmpeg','-loglevel','error','-pattern_type','glob','-i','fr/%s?????.png'%p,'-f','rawvideo','-pix_fmt','gray','-'],capture_output=True).stdout
    n=len(raw)//w//h
    fr=[{(x,y) for y in range(34,175) for x,c in enumerate(raw[(i*h+y)*w+95:(i*h+y)*w+315]) if c>150} for i in range(n)]
    for i in range(1,n):
        a,b=fr[i-1],fr[i]
        if len(b)>200 and len(a^b)<len(b)*.1:
            tot+=1
            for x,y in b-a: lost[y+22]=lost.get(y+22,0)+1
print('pairs',tot,'dots (pixels) missing in the first of both, by raster line',sorted(lost.items()))
