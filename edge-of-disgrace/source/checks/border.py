# border.py NAMES...: rows whose left or right border isn't one color, or differs left/right (tearing, dashes)
import sys,glob; sys.path.insert(0,'.'); from png import load
for n in sys.argv[1:]:
    tot=0;out=[]
    for f in sorted(glob.glob('q/st%s[0-9][0-9][0-9].png'%n)):
        im=[[tuple(p[:3]) for p in r] for r in load(f)]; w=len(im[0]); bad=[]
        for y,r in enumerate(im):
            L=set(r[:30]);R=set(r[w-28:])
            if len(L)>1 or len(R)>1 or L!=R: bad.append((y,len(L),len(R)))
        tot+=1; 
        if bad: out.append((f[-7:-4],bad[:4]))
    print(n,'pictures',tot,'with odd border rows',len(out),out[:8])
