import subprocess,sys,glob
# outline of the star per picture: gaps and jumps between neighboring lines
bad=0;n=0
for pre in sys.argv[1:]:
    fs=sorted(glob.glob('fr/%s[0-9][0-9][0-9][0-9][0-9].png'%pre))
    raw=subprocess.run(['ffmpeg','-loglevel','error','-pattern_type','glob','-i','fr/%s[0-9][0-9][0-9][0-9][0-9].png'%pre,'-f','rawvideo','-pix_fmt','gray','-'],capture_output=True).stdout
    w=424;h=len(raw)//len(fs)//w
    for i,f in enumerate(fs):
        on=[]
        for y in range(h):
            r=raw[(i*h+y)*w:(i*h+y+1)*w]; on.append(sum(c>40 for c in r))
        ys=[y for y in range(h) if on[y]]; n+=1
        if not ys: continue
        gap=[y for y in range(ys[0],ys[-1]) if not on[y]]
        j=[(y,on[y-1],on[y]) for y in range(ys[0]+1,ys[-1]+1) if on[y] and on[y-1] and abs(on[y]-on[y-1])>24]
        k=[y for a,y in zip(j,[q[0] for q in j[1:]]) if y-a[0]<12]
        if gap or k: bad+=1; print(f,ys[0],ys[-1],'gaps',gap[:4],'jumps',j[:5])
print(n,'pictures, suspicious',bad)
