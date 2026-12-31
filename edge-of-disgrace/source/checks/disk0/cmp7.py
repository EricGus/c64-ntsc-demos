"""cmp7.py NEW.mem: corrected soundtrack against the original, all 16 tunes"""
import sys,mus7,extras
if __name__=='__main__':
    n=open(sys.argv[1],'rb').read(); a,b,u=mus7.both(n); mus7.report(a,b)
    print('slides outside the table list',[(hex(t),hex(x)) for t,x in u if x>extras.SLIDES.get(t,-1)])
